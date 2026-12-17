import { app, BrowserWindow, dialog, Menu, nativeImage, shell, Tray } from 'electron'
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import path from 'node:path'
import { startServer, type RunningServer } from '../server/app'

// --- persistent config in userData (never touched by the reinstall script) -------------
const configFile = () => path.join(app.getPath('userData'), 'config.json')
function loadConfig(): { workspace?: string } {
  try {
    return JSON.parse(readFileSync(configFile(), 'utf8'))
  } catch {
    return {}
  }
}
function saveConfig(c: { workspace?: string }) {
  mkdirSync(path.dirname(configFile()), { recursive: true })
  writeFileSync(configFile(), JSON.stringify(c, null, 2))
}

let win: BrowserWindow | null = null
let tray: Tray | null = null
let server: RunningServer | null = null
let quitting = false

const distDir = path.join(__dirname, '..', 'dist') // inside app.asar when packaged
const iconPath = path.join(__dirname, '..', 'build', 'icon.png')

async function launchServer(workspace: string) {
  await server?.close()
  server = await startServer({ root: workspace, port: 0, distDir })
  // lets scripts / smoke tests discover the ephemeral port without any network probing
  writeFileSync(path.join(app.getPath('userData'), 'server.json'), JSON.stringify({ port: server.port, workspace, git: server.gitRoot }))
}

async function pickWorkspace(): Promise<string | null> {
  const r = await dialog.showOpenDialog({
    title: 'Select workspace folder to track',
    properties: ['openDirectory'],
    defaultPath: loadConfig().workspace,
  })
  if (r.canceled || !r.filePaths[0]) return null
  saveConfig({ ...loadConfig(), workspace: r.filePaths[0] })
  return r.filePaths[0]
}

function showWindow() {
  if (!server) return
  if (!win || win.isDestroyed()) {
    win = new BrowserWindow({
      width: 1280,
      height: 820,
      backgroundColor: '#020617',
      icon: iconPath,
      autoHideMenuBar: true,
      webPreferences: { contextIsolation: true, nodeIntegration: false, sandbox: true },
    })
    const origin = server.url
    win.webContents.setWindowOpenHandler(({ url }) => {
      if (url.startsWith(origin)) void shell.openExternal(url) // sandbox html opens in the default browser
      return { action: 'deny' }
    })
    win.webContents.on('will-navigate', (e, url) => {
      if (!url.startsWith(origin)) e.preventDefault()
    })
    win.on('close', (e) => {
      if (!quitting) {
        e.preventDefault()
        win?.hide() // keep watching from the tray
      }
    })
    void win.loadURL(origin)
  } else {
    win.show()
    win.focus()
  }
}

async function switchWorkspace() {
  const ws = await pickWorkspace()
  if (!ws) return
  await launchServer(ws)
  if (win && !win.isDestroyed()) void win.loadURL(server!.url)
  showWindow()
}

function createTray() {
  tray = new Tray(nativeImage.createFromPath(iconPath).resize({ width: 16, height: 16 }))
  tray.setToolTip('Tracking Dashboard')
  tray.setContextMenu(
    Menu.buildFromTemplate([
      { label: 'Open Dashboard', click: showWindow },
      { label: 'Select Workspace Folder…', click: () => void switchWorkspace() },
      { type: 'separator' },
      { label: 'Quit', click: () => app.quit() },
    ]),
  )
  tray.on('click', showWindow)
}

if (!app.requestSingleInstanceLock()) {
  app.quit()
} else {
  app.on('second-instance', showWindow)
  app.on('before-quit', () => {
    quitting = true
  })
  app.on('window-all-closed', () => {
    /* stay alive in the tray */
  })
  app.on('will-quit', () => void server?.close())

  void app.whenReady().then(async () => {
    Menu.setApplicationMenu(null)
    let ws = process.env.DASHBOARD_WORKSPACE || loadConfig().workspace
    if (!ws || !existsSync(ws)) ws = (await pickWorkspace()) ?? undefined
    if (!ws) return app.quit()
    await launchServer(ws)
    createTray()
    showWindow()
  })
}
