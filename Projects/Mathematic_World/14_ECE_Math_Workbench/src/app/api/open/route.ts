import { spawn } from "node:child_process";
import path from "node:path";
import { resolveInProject } from "@/lib/server/files";
import { HttpError, requireProject } from "@/lib/server/projects";
import { assertWrite, handle, jsonBody, str } from "@/lib/server/http";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

// Never launch executables or scripts from the dashboard.
const BLOCKED = new Set([".exe", ".bat", ".cmd", ".ps1", ".vbs", ".vbe", ".js", ".jse", ".wsf", ".wsh", ".hta", ".msi", ".msp", ".scr", ".reg", ".com", ".lnk", ".url", ".pif", ".cpl", ".jar"]);

/** POST /api/open {project, path, reveal?} — open a project file in its desktop app, or show it in Explorer. */
export function POST(request: Request) {
  return handle(async () => {
    assertWrite(request);
    const b = await jsonBody(request);
    const project = await requireProject(str(b.project, 80));
    const abs = await resolveInProject(project.name, str(b.path, 1000));
    const reveal = b.reveal === true;
    if (process.platform !== "win32") throw new HttpError(501, "Opening files is only wired for Windows");
    if (!reveal && BLOCKED.has(path.extname(abs).toLowerCase())) throw new HttpError(403, `Blocked: ${path.extname(abs)} files are not launched from the dashboard`);
    const child = spawn(/*turbopackIgnore: true*/ "explorer.exe", reveal ? [`/select,${abs}`] : [abs], { detached: true, stdio: "ignore", windowsHide: false });
    child.on("error", () => {});
    child.unref();
    return { ok: true };
  });
}
