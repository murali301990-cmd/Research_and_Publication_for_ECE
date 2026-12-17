// Electron wrapper: runs the Next.js standalone server (with the chokidar watcher inside it)
// on an ephemeral 127.0.0.1 port and shows it in a window. Closing the window hides it to the tray.
const { app, BrowserWindow, dialog, ipcMain, Menu, nativeImage, shell, Tray } = require("electron");
const { spawn } = require("node:child_process");
const fs = require("node:fs");
const http = require("node:http");
const net = require("node:net");
const path = require("node:path");

const configFile = () => path.join(app.getPath("userData"), "config.json");
function loadConfig() {
  try {
    return JSON.parse(fs.readFileSync(configFile(), "utf8"));
  } catch {
    return {};
  }
}
function saveConfig(c) {
  fs.mkdirSync(path.dirname(configFile()), { recursive: true });
  fs.writeFileSync(configFile(), JSON.stringify(c, null, 2));
}

const iconPath = path.join(__dirname, "icon.png");
const serverDir = app.isPackaged
  ? path.join(process.resourcesPath, "standalone")
  : path.join(__dirname, "..", ".next", "standalone");

let win = null;
let tray = null;
let child = null;
let origin = "";
let quitting = false;
let workspaceRoot = "";

// Same guardrails as the server: inside the workspace, no launching of executables/scripts.
const BLOCKED_EXT = new Set([".exe", ".bat", ".cmd", ".ps1", ".vbs", ".vbe", ".js", ".jse", ".wsf", ".wsh", ".hta",
  ".msi", ".msp", ".scr", ".reg", ".com", ".lnk", ".url", ".pif", ".cpl", ".jar"]);

function resolveInWorkspace(rel) {
  if (!workspaceRoot || typeof rel !== "string" || !rel || rel.includes("\0") || path.isAbsolute(rel) || /^[a-zA-Z]:/.test(rel)) return null;
  const abs = path.resolve(workspaceRoot, rel);
  try {
    const real = fs.realpathSync(abs);
    const root = fs.realpathSync(workspaceRoot);
    if (real !== root && !real.startsWith(root + path.sep)) return null;
    return real;
  } catch {
    return null;
  }
}

function fromDashboard(event) {
  try {
    return !!origin && new URL(event.senderFrame.url).origin === origin;
  } catch {
    return false;
  }
}

ipcMain.handle("wb:openPath", async (event, rel) => {
  if (!fromDashboard(event)) return { ok: false, error: "not allowed" };
  const abs = resolveInWorkspace(rel);
  if (!abs) return { ok: false, error: "Path is outside the workspace or missing" };
  if (fs.statSync(abs).isFile() && BLOCKED_EXT.has(path.extname(abs).toLowerCase())) {
    return { ok: false, error: `Blocked by Security Guardrail: ${path.extname(abs)} files are not launched from the dashboard.` };
  }
  const err = await shell.openPath(abs);
  return err ? { ok: false, error: err } : { ok: true };
});

ipcMain.handle("wb:showItemInFolder", (event, rel) => {
  if (!fromDashboard(event)) return { ok: false, error: "not allowed" };
  const abs = resolveInWorkspace(rel);
  if (!abs) return { ok: false, error: "Path is outside the workspace or missing" };
  shell.showItemInFolder(abs);
  return { ok: true };
});

const sameOrigin = (url, o) => {
  try {
    return !!o && new URL(url).origin === o;
  } catch {
    return false;
  }
};
// Sandboxes are served on their own origin (see lib/sandbox-origin.ts in the app).
const sandboxOrigin = () => origin.replace("//127.0.0.1:", "//sandbox.localhost:");

// "Open in New Window" for the live sandbox runner: dashboard pages or sandbox files only.
ipcMain.handle("wb:openWindow", (event, target) => {
  if (!fromDashboard(event) || typeof target !== "string") return { ok: false, error: "not allowed" };
  let url;
  if (target.startsWith("/") && !target.startsWith("//")) url = origin + target;
  else if (sameOrigin(target, sandboxOrigin()) && new URL(target).pathname.startsWith("/api/sandbox/")) url = target;
  else return { ok: false, error: "not allowed" };
  const dashboardPage = sameOrigin(url, origin);
  const allowed = dashboardPage ? origin : sandboxOrigin();
  const w = new BrowserWindow({
    width: 1100,
    height: 760,
    icon: iconPath,
    autoHideMenuBar: true,
    // the native bridge only for dashboard pages, never for sandbox code
    webPreferences: { contextIsolation: true, nodeIntegration: false, sandbox: true, ...(dashboardPage ? { preload: path.join(__dirname, "preload.cjs") } : {}) },
  });
  w.webContents.setWindowOpenHandler(() => ({ action: "deny" }));
  w.webContents.on("will-navigate", (e, next) => {
    if (!sameOrigin(next, allowed)) e.preventDefault();
  });
  void w.loadURL(url);
  return { ok: true };
});

function freePort() {
  return new Promise((resolve, reject) => {
    const srv = net.createServer();
    srv.once("error", reject);
    srv.listen(0, "127.0.0.1", () => {
      const { port } = srv.address();
      srv.close(() => resolve(port));
    });
  });
}

function waitReady(port, timeoutMs = 30000) {
  const deadline = Date.now() + timeoutMs;
  return new Promise((resolve, reject) => {
    const probe = () => {
      const req = http.get({ host: "127.0.0.1", port, path: "/api/ideas", timeout: 1500 }, (res) => {
        res.resume();
        resolve();
      });
      req.on("error", retry);
      req.on("timeout", () => req.destroy());
    };
    const retry = () => (Date.now() > deadline ? reject(new Error("server did not start")) : setTimeout(probe, 250));
    probe();
  });
}

async function launchServer(workspace) {
  stopServer();
  const serverJs = path.join(serverDir, "server.js");
  if (!fs.existsSync(serverJs)) throw new Error(`Missing ${serverJs}. Run "npm run build" first.`);
  const port = await freePort();
  child = spawn(process.execPath, [serverJs], {
    cwd: serverDir,
    windowsHide: true,
    env: {
      ...process.env,
      ELECTRON_RUN_AS_NODE: "1",
      NODE_ENV: "production",
      PORT: String(port),
      HOSTNAME: "127.0.0.1",
      DASHBOARD_WORKSPACE: workspace,
    },
    stdio: "ignore",
  });
  child.on("exit", () => (child = null));
  await waitReady(port);
  origin = `http://127.0.0.1:${port}`;
  workspaceRoot = workspace;
  fs.writeFileSync(path.join(app.getPath("userData"), "server.json"), JSON.stringify({ port, workspace }));
}

function stopServer() {
  if (child) {
    child.kill();
    child = null;
  }
}

async function pickWorkspace() {
  const r = await dialog.showOpenDialog({
    title: "Select the workspace folder to track",
    properties: ["openDirectory"],
    defaultPath: loadConfig().workspace,
  });
  if (r.canceled || !r.filePaths[0]) return null;
  saveConfig({ ...loadConfig(), workspace: r.filePaths[0] });
  return r.filePaths[0];
}

function showWindow() {
  if (!origin) return;
  if (!win || win.isDestroyed()) {
    win = new BrowserWindow({
      width: 1360,
      height: 860,
      icon: iconPath,
      autoHideMenuBar: true,
      webPreferences: { contextIsolation: true, nodeIntegration: false, sandbox: true, preload: path.join(__dirname, "preload.cjs") },
    });
    win.webContents.setWindowOpenHandler(() => ({ action: "deny" }));
    win.webContents.on("will-navigate", (e, url) => {
      if (!sameOrigin(url, origin)) {
        e.preventDefault();
        if (/^https?:/.test(url)) void shell.openExternal(url);
      }
    });
    win.on("close", (e) => {
      if (!quitting) {
        e.preventDefault();
        win.hide(); // keep watching from the tray
      }
    });
    void win.loadURL(origin + "/dashboard");
  } else {
    win.show();
    win.focus();
  }
}

async function switchWorkspace() {
  const ws = await pickWorkspace();
  if (!ws) return;
  await launchServer(ws);
  if (win && !win.isDestroyed()) void win.loadURL(origin + "/dashboard");
  showWindow();
}

function createTray() {
  tray = new Tray(nativeImage.createFromPath(iconPath).resize({ width: 16, height: 16 }));
  tray.setToolTip("Workspace Dashboard");
  tray.setContextMenu(
    Menu.buildFromTemplate([
      { label: "Open Dashboard", click: showWindow },
      { label: "Select Workspace Folder…", click: () => void switchWorkspace() },
      { type: "separator" },
      { label: "Quit", click: () => app.quit() },
    ]),
  );
  tray.on("click", showWindow);
}

if (!app.requestSingleInstanceLock()) {
  app.quit();
} else {
  app.on("second-instance", showWindow);
  app.on("before-quit", () => {
    quitting = true;
  });
  app.on("window-all-closed", () => {
    /* stay alive in the tray */
  });
  app.on("will-quit", stopServer);

  void app.whenReady().then(async () => {
    Menu.setApplicationMenu(null);
    let ws = process.env.DASHBOARD_WORKSPACE || loadConfig().workspace;
    if (!ws || !fs.existsSync(ws)) ws = (await pickWorkspace()) || undefined;
    if (!ws) return app.quit();
    try {
      await launchServer(ws);
    } catch (err) {
      dialog.showErrorBox("Dashboard could not start", String(err && err.message ? err.message : err));
      return app.quit();
    }
    createTray();
    showWindow();
  });
}
