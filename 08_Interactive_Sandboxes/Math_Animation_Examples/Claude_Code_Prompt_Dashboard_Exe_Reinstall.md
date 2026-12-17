# Claude Code Project Prompt — Package Auto-Updating Dashboard as Windows `.exe` + Clean Reinstall

```text
Package the Auto-Updating Project, Idea & Change-Tracking Dashboard into a standalone Windows desktop `.exe` application (Electron + Vite + React + TypeScript + electron-builder) with a one-command clean reinstall script.

1. Desktop Packaging (Electron + electron-builder):
   - Wrap the React + Vite frontend and the Node.js `chokidar` + `git` watcher backend inside an Electron main process (IPC or local WebSocket on an ephemeral free port, zero external network dependencies).
   - Add a Windows System Tray icon with "Open Dashboard", "Select Workspace Folder", and "Quit" actions, plus persistent workspace path config saved in `app.getPath('userData')`.
   - Configure `electron-builder` for Windows:
     - `nsis` installer (`Dashboard-Setup.exe`) with `oneClick: false`, `allowToChangeInstallationDirectory: true`, and desktop/Start Menu shortcuts.
     - `portable` standalone executable (`Dashboard-Portable.exe`) so it can also run without installation.

2. Clean Reinstall & Rebuild Automation (`scripts/reinstall_dashboard.ps1` + `npm run reinstall:exe`):
   - Gracefully stop any running `Dashboard.exe` / Electron process if active.
   - Clean previous build artifacts (`dist/`, `dist-electron/`, `release/`, `node_modules/.vite`) without touching user workspace files or `userData` settings.
   - Run `npm ci` (or `npm install`) to ensure clean dependencies.
   - Run `npm run build` and `npx electron-builder --win --x64` to generate fresh `Dashboard-Setup.exe` and `Dashboard-Portable.exe` in `release/`.
   - Automatically launch `release/Dashboard-Setup.exe` (or silently reinstall with `/S` flag when `-Silent` is passed) so the latest version is immediately installed and ready.

3. Verification & Quality:
   - Keep the app lean (no bloat, no splash-screen delays, no telemetry).
   - Verify production asset paths (`file://` / `asar` packaging) so thumbnails, markdown prompt previews, and `git` commands work inside the compiled `.exe`.
   - Include a concise `README.md` documenting `npm run dev`, `npm run build:exe`, and `npm run reinstall:exe`.
```
