"use client";

/** POST JSON to a dashboard route; mutating routes require the x-workbench header. */
export async function postJson<T>(url: string, data: unknown): Promise<T & { error?: string }> {
  const res = await fetch(url, {
    method: "POST",
    headers: { "content-type": "application/json", "x-workbench": "1" },
    body: JSON.stringify(data),
  });
  const j = (await res.json().catch(() => ({}))) as T & { error?: string };
  if (!res.ok && !j.error) (j as { error?: string }).error = `HTTP ${res.status}`;
  return j;
}

interface NativeBridge {
  openPath(rel: string): Promise<{ ok: boolean; error?: string }>;
  showItemInFolder(rel: string): Promise<{ ok: boolean; error?: string }>;
  openWindow(url: string): Promise<{ ok: boolean; error?: string }>;
}

/** Electron preload bridge (window.workbenchNative); undefined in a normal browser. */
export function native(): NativeBridge | undefined {
  return typeof window === "undefined" ? undefined : (window as unknown as { workbenchNative?: NativeBridge }).workbenchNative;
}

/** "Open in Desktop App": Electron shell.openPath, or the local server's explorer.exe fallback. */
export async function openInDesktop(rel: string) {
  const n = native();
  if (n) return n.openPath(rel);
  return postJson<{ ok: boolean }>("/api/workbench/open", { path: rel, mode: "open" });
}

/** "Folder": Electron shell.showItemInFolder, or explorer.exe /select, on the local server. */
export async function showInFolder(rel: string) {
  const n = native();
  if (n) return n.showItemInFolder(rel);
  return postJson<{ ok: boolean }>("/api/workbench/open", { path: rel, mode: "reveal" });
}
