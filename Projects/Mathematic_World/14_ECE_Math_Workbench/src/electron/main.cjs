// Desktop shell: runs the standalone Next server on 127.0.0.1 (a fixed port, see APP_PORT) and shows it in a window.
// Dev:       npm run build && npm run desktop
// Installer: npm run build:exe  (release/ECE-Math-Workbench-Setup.exe)
const { app, BrowserWindow, dialog, shell } = require("electron");
const { spawn } = require("node:child_process");
const fs = require("node:fs");
const path = require("node:path");
const net = require("node:net");

const TOC_REL = path.join("00_Project_Management", "EE_Projects_TOC.json");
const APP_DIR = path.resolve(__dirname, "..", "..");
const SERVER = app.isPackaged
  ? path.join(process.resourcesPath, "standalone", "server.js")
  : path.join(APP_DIR, ".next", "standalone", "server.js");
let server = null;
let win = null;

const SEED = "Workspace_Seed";
const isWorkspace = (dir) => !!dir && fs.existsSync(path.join(dir, TOC_REL));
const configFile = () => path.join(app.getPath("userData"), "config.json");
const legacySettingsFile = () => path.join(app.getPath("userData"), "settings.json");
const readJson = (f) => {
  try {
    return JSON.parse(fs.readFileSync(f, "utf8").replace(/^\uFEFF/, ""));
  } catch {
    return {};
  }
};
const saveWorkspace = (dir) => {
  fs.mkdirSync(app.getPath("userData"), { recursive: true });
  fs.writeFileSync(configFile(), JSON.stringify({ ...readJson(configFile()), workspacePath: dir }, null, 2));
};

/** Workspace_Seed folders this copy of the app can see: next to the portable .exe, next to the installed .exe, inside resources/. */
function seedCandidates() {
  const dirs = [process.env.PORTABLE_EXECUTABLE_DIR, path.dirname(process.execPath), app.isPackaged ? process.resourcesPath : null];
  return dirs.filter(Boolean).map((d) => path.join(d, SEED));
}

/**
 * WORKBENCH_WORKSPACE (dev override) > saved config.json workspacePath > bundled Workspace_Seed
 * > dev layout (unpackaged only) > ask: pick a folder, or use the bundled seed.
 * No path from the build machine is ever baked in.
 */
async function resolveWorkspace() {
  const saved = readJson(configFile()).workspacePath || readJson(legacySettingsFile()).workspace;
  const seed = seedCandidates().find(isWorkspace);
  const candidates = [process.env.WORKBENCH_WORKSPACE, saved, seed, app.isPackaged ? null : path.resolve(APP_DIR, "..", "..", "..")];
  const found = candidates.find(isWorkspace);
  if (found) {
    if (found !== saved && found !== process.env.WORKBENCH_WORKSPACE) saveWorkspace(found);
    return found;
  }
  for (;;) {
    const buttons = ["Select workspace folder…", ...(seed ? ["Use Bundled Workspace"] : []), "Quit"];
    const { response } = await dialog.showMessageBox({
      type: "question",
      title: "ECE & Math Workbench",
      message: "Select Research_and_Publication_for_ECE Workspace Folder",
      detail: `The workbench needs the folder that contains ${TOC_REL}.` + (seed ? `\n\nA bundled workspace was found:\n${seed}` : ""),
      buttons,
      defaultId: 0,
      cancelId: buttons.length - 1,
      noLink: true,
    });
    const choice = buttons[response];
    if (choice === "Quit") return null;
    if (choice === "Use Bundled Workspace") {
      saveWorkspace(seed);
      return seed;
    }
    const pick = await dialog.showOpenDialog({ title: "Select Research_and_Publication_for_ECE Workspace Folder", properties: ["openDirectory"] });
    const dir = pick.filePaths[0];
    if (!dir) continue;
    if (isWorkspace(dir)) {
      saveWorkspace(dir);
      return dir;
    }
    await dialog.showMessageBox({ type: "warning", title: "ECE & Math Workbench", message: `That folder has no ${TOC_REL}.`, buttons: ["OK"] });
  }
}

/** The same port on every start: the browser keeps favorites, reviewed marks and layout per address, port included. */
const APP_PORT = 43020;

/** Resolves with `port` (0 = any free one) if it can be used. */
const tryPort = (port) =>
  new Promise((resolve, reject) => {
    const s = net.createServer();
    s.once("error", reject);
    s.listen(port, "127.0.0.1", () => {
      const { port: got } = s.address();
      s.close(() => resolve(got));
    });
  });

async function pickPort() {
  // Right after a restart the previous server may still be closing, so give it about 2 s.
  for (let i = 0; i < 20; i++) {
    try {
      return await tryPort(APP_PORT);
    } catch {
      await new Promise((r) => setTimeout(r, 100));
    }
  }
  return tryPort(0); // taken by another program: the app still works, but starts without the saved settings
}

const waitFor = (port, tries = 200) =>
  new Promise((resolve, reject) => {
    const attempt = (n) => {
      const sock = net.connect(port, "127.0.0.1");
      sock.once("connect", () => (sock.end(), resolve()));
      sock.once("error", () => (n <= 0 ? reject(new Error("The workbench server did not start.")) : setTimeout(() => attempt(n - 1), 50)));
    };
    attempt(tries);
  });

async function start() {
  const workspace = await resolveWorkspace();
  if (!workspace) return app.quit();
  if (!fs.existsSync(SERVER)) {
    dialog.showErrorBox("ECE & Math Workbench", `Server bundle missing:\n${SERVER}\nRun npm run build first.`);
    return app.quit();
  }
  const port = await pickPort();
  server = spawn(process.execPath, [SERVER], {
    cwd: path.dirname(SERVER),
    env: { ...process.env, ELECTRON_RUN_AS_NODE: "1", NODE_ENV: "production", PORT: String(port), HOSTNAME: "127.0.0.1", WORKBENCH_WORKSPACE: workspace },
    stdio: "ignore",
    windowsHide: true,
  });
  await waitFor(port);

  const origin = `http://127.0.0.1:${port}`;
  win = new BrowserWindow({
    width: 1440,
    height: 900,
    minWidth: 960,
    minHeight: 640,
    show: false,
    backgroundColor: "#0f172a",
    title: "ECE & Math Workbench",
    autoHideMenuBar: true,
    webPreferences: { contextIsolation: true, nodeIntegration: false, sandbox: true },
  });
  win.once("ready-to-show", () => win.show());
  win.webContents.setWindowOpenHandler(() => ({ action: "deny" }));
  win.webContents.on("will-navigate", (e, url) => {
    if (new URL(url).origin === origin) return;
    e.preventDefault();
    if (/^https?:/.test(url)) void shell.openExternal(url);
  });
  await win.loadURL(origin); // "/" redirects to the default view
}

if (!app.requestSingleInstanceLock()) {
  app.quit();
} else {
  app.on("second-instance", () => {
    if (!win) return;
    if (win.isMinimized()) win.restore();
    win.focus();
  });
  app.whenReady().then(start).catch((e) => {
    dialog.showErrorBox("ECE & Math Workbench", String(e && e.message ? e.message : e));
    app.quit();
  });
  app.on("window-all-closed", () => app.quit());
  app.on("quit", () => server && server.kill());
}
