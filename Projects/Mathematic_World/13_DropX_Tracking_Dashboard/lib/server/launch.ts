// "Open in Desktop App" / "Folder" when the dashboard runs in a browser (the Electron build uses
// shell.openPath / shell.showItemInFolder instead). Local machine only; same guardrails either way.
import { spawn } from "node:child_process";
import { promises as fs } from "node:fs";
import path from "node:path";
import { resolveSafe } from "./files";

export const BLOCKED_LAUNCH_EXT = new Set([
  ".exe", ".bat", ".cmd", ".ps1", ".vbs", ".vbe", ".js", ".jse", ".wsf", ".wsh", ".hta",
  ".msi", ".msp", ".scr", ".reg", ".com", ".lnk", ".url", ".pif", ".cpl", ".jar",
]);

export async function launch(rel: string, mode: "open" | "reveal"): Promise<{ ok: boolean; error?: string; status: number }> {
  const abs = await resolveSafe(rel);
  if (!abs) return { ok: false, error: "Path is outside the workspace or missing", status: 404 };
  const st = await fs.stat(abs).catch(() => null);
  if (!st) return { ok: false, error: "Missing", status: 404 };
  if (mode === "open" && st.isFile() && BLOCKED_LAUNCH_EXT.has(path.extname(abs).toLowerCase())) {
    return { ok: false, error: `Blocked by Security Guardrail: ${path.extname(abs)} files are not launched from the dashboard.`, status: 403 };
  }
  if (process.platform !== "win32") return { ok: false, error: "Opening files is only wired for Windows", status: 501 };
  // explorer.exe opens a file with its default handler, a folder in Explorer, and /select, highlights a file.
  const args = mode === "reveal" && st.isFile() ? [`/select,${abs}`] : [abs];
  const child = spawn("explorer.exe", args, { detached: true, stdio: "ignore", windowsHide: false });
  child.on("error", () => {});
  child.unref();
  return { ok: true, status: 200 };
}
