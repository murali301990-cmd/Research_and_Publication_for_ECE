import { promises as fs } from "node:fs";
import path from "node:path";
import { HttpError, requireProject } from "@/lib/server/projects";
import { assertWrite, handle, jsonBody, str } from "@/lib/server/http";
import { invalidateCounts } from "@/lib/server/view-data";
import { markSelfWrite } from "@/lib/server/watcher";
import { projectDir } from "@/lib/server/workspace";
import { NOTES_ARCHIVE_FOLDER, NOTES_FOLDER } from "@/lib/views";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const IDEAS_FILE = "Quick_Ideas.md";

/** POST /api/notes {project,title,body} — append to Projects/<project>/08_Study_and_Important_Notes/_Archive/Quick_Ideas.md (hidden archive) */
export function POST(request: Request) {
  return handle(async () => {
    assertWrite(request);
    const b = await jsonBody(request);
    const project = await requireProject(str(b.project, 80));
    const title = str(b.title, 200).trim().replace(/[\r\n]+/g, " ");
    const body = str(b.body, 20_000).trim();
    if (!title) throw new HttpError(400, "A title is required");
    const dir = path.join(projectDir(project.name), NOTES_FOLDER, NOTES_ARCHIVE_FOLDER);
    await fs.mkdir(dir, { recursive: true });
    const file = path.join(dir, IDEAS_FILE);
    const exists = await fs.stat(file).then(() => true, () => false);
    const d = new Date();
    const pad = (n: number) => String(n).padStart(2, "0");
    const stamp = `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}`;
    const head = exists ? "" : `# Quick Ideas — ${project.name}\n\nCaptured from the ECE & Math Workbench.\n`;
    const rel = `${NOTES_FOLDER}/${NOTES_ARCHIVE_FOLDER}/${IDEAS_FILE}`;
    markSelfWrite(project.name, rel);
    await fs.appendFile(file, `${head}\n## ${stamp} — ${title}\n\n${body || "_(no details)_"}\n`, "utf8");
    invalidateCounts(project.name);
    return { ok: true, path: rel };
  });
}
