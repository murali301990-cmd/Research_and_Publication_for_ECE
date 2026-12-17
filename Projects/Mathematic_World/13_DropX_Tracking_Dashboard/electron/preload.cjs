// Narrow native bridge for the dashboard page: paths are workspace-relative and re-validated in main.
const { contextBridge, ipcRenderer } = require("electron");

contextBridge.exposeInMainWorld("workbenchNative", {
  openPath: (rel) => ipcRenderer.invoke("wb:openPath", String(rel)),
  showItemInFolder: (rel) => ipcRenderer.invoke("wb:showItemInFolder", String(rel)),
  openWindow: (urlPath) => ipcRenderer.invoke("wb:openWindow", String(urlPath)),
});
