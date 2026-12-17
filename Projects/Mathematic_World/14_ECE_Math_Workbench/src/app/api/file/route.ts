import { promises as fs } from "node:fs";
import path from "node:path";
import type { NextRequest } from "next/server";
import { resolveInProject } from "@/lib/server/files";
import { HttpError, requireProject } from "@/lib/server/projects";
import { handle } from "@/lib/server/http";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const TEXT = new Set([".md", ".txt", ".json", ".csv", ".m", ".py", ".ipynb", ".tex", ".html", ".htm", ".js", ".ts", ".svg", ".cir", ".net", ".sp", ".asc", ".yml", ".yaml", ".log", ".css", ".r", ".jl"]);
const MAX = 256 * 1024;

/** GET /api/file?project=&path= — text preview of one file inside the project's view folders. */
export function GET(request: NextRequest) {
  return handle(async () => {
    const sp = request.nextUrl.searchParams;
    const project = await requireProject(sp.get("project"));
    const rel = sp.get("path") ?? "";
    if (!TEXT.has(path.extname(rel).toLowerCase())) throw new HttpError(415, "No text preview for this file type");
    const abs = await resolveInProject(project.name, rel);
    const st = await fs.stat(abs);
    const fh = await fs.open(abs, "r");
    try {
      const buf = Buffer.alloc(Math.min(st.size, MAX));
      await fh.read(buf, 0, buf.length, 0);
      return { project: project.name, path: rel, size: st.size, mtime: st.mtimeMs, truncated: st.size > MAX, text: buf.toString("utf8") };
    } finally {
      await fh.close();
    }
  });
}
