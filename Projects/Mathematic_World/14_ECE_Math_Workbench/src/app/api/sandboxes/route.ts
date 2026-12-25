import { createHash } from "node:crypto";
import { promises as fs } from "node:fs";
import type { NextRequest } from "next/server";
import { resolveInProject } from "@/lib/server/files";
import { requireProject } from "@/lib/server/projects";
import { handle } from "@/lib/server/http";
import { viewGroups } from "@/lib/server/view-data";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

function decodeEntities(s: string): string {
  return s
    .replace(/&amp;/g, "&")
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'");
}

/** Titles already read, keyed by project/path and valid for one mtime. */
const titles = new Map<string, { mtime: number; title: string | undefined }>();
async function htmlTitle(project: string, rel: string, mtime: number): Promise<string | undefined> {
  const key = `${project}/${rel}`;
  const hit = titles.get(key);
  if (hit?.mtime === mtime) return hit.title;
  const title = await readHtmlTitle(project, rel);
  titles.set(key, { mtime, title });
  return title;
}

async function readHtmlTitle(project: string, rel: string): Promise<string | undefined> {
  try {
    const abs = await resolveInProject(project, rel);
    const fh = await fs.open(abs, "r");
    try {
      const buf = Buffer.alloc(1024);
      const { bytesRead } = await fh.read(buf, 0, buf.length, 0);
      const head = buf.subarray(0, bytesRead).toString("utf8");
      const m = /<title[^>]*>([\s\S]*?)<\/title>/i.exec(head);
      const title = m ? decodeEntities(m[1].replace(/\s+/g, " ").trim()) : "";
      return title || undefined;
    } finally {
      await fh.close();
    }
  } catch {
    return undefined;
  }
}

interface IndexEntry {
  serial?: string;
  orig_ch?: number;
  category?: string;
  filename?: string;
  rel_path?: string;
  display_title?: string;
}

interface IndexCategory {
  range: string;
  name: string;
  count: number;
}

interface SandboxIndex {
  categories?: IndexCategory[];
  sandboxes?: IndexEntry[];
}

async function readSandboxIndex(project: string): Promise<{ categories: IndexCategory[]; byPath: Map<string, IndexEntry>; byName: Map<string, IndexEntry> }> {
  const byPath = new Map<string, IndexEntry>();
  const byName = new Map<string, IndexEntry>();
  try {
    const abs = await resolveInProject(project, INDEX_REL);
    const raw = JSON.parse(await fs.readFile(abs, "utf8")) as SandboxIndex;
    const entries = Array.isArray(raw?.sandboxes) ? raw.sandboxes : [];
    for (const e of entries) {
      if (e.rel_path) byPath.set(e.rel_path.replace(/\\/g, "/"), e);
      if (e.filename) byName.set(e.filename.toLowerCase(), e);
    }
    const categories = Array.isArray(raw?.categories) ? raw.categories : [];
    return { categories, byPath, byName };
  } catch {
    return { categories: [], byPath, byName };
  }
}

const INDEX_REL = "00_Project_Management/sandboxes_index.json";

/** Changes whenever a sandbox is added, removed, renamed or saved, or the project's index changes. */
async function listStamp(project: string, files: { path: string; mtime: number }[], exists: boolean): Promise<string> {
  const index = await resolveInProject(project, INDEX_REL)
    .then((abs) => fs.stat(abs))
    .then((s) => s.mtimeMs)
    .catch(() => 0);
  const h = createHash("sha1").update(`v1|${exists}|${index}`);
  for (const f of [...files].sort((a, b) => (a.path < b.path ? -1 : 1))) h.update(`|${f.path}:${f.mtime}`);
  return h.digest("hex").slice(0, 16);
}

/**
 * GET /api/sandboxes?project=[&stamp=] — .html/.js/.svg in Projects/<project>/09_Interactive_Sandboxes only.
 * With the stamp of a list the client already has, answers `{ unchanged: true }` while nothing changed.
 */
export function GET(request: NextRequest) {
  return handle(async () => {
    const project = await requireProject(request.nextUrl.searchParams.get("project"));
    const [group] = await viewGroups(project.name, "sandbox");
    const stamp = await listStamp(project.name, group.files, group.exists);
    if (request.nextUrl.searchParams.get("stamp") === stamp) return { project: project.name, unchanged: true };
    const index = await readSandboxIndex(project.name);
    const sandboxes = await Promise.all(
      group.files.map(async (f) => {
        const meta = index.byPath.get(f.path) ?? index.byName.get(f.name.toLowerCase());
        const title = f.ext === ".html" || f.ext === ".htm" ? await htmlTitle(project.name, f.path, f.mtime) : undefined;
        return {
          path: f.path,
          name: f.name,
          title: title ?? meta?.display_title,
          serial: meta?.serial,
          origCh: meta?.orig_ch,
          category: meta?.category,
          sub: f.sub,
          ext: f.ext,
          mtime: f.mtime,
        };
      }),
    );
    sandboxes.sort((a, b) => {
      if (a.serial && b.serial) {
        const diff = Number(a.serial) - Number(b.serial);
        if (diff !== 0) return diff;
      } else if (a.serial) return -1;
      else if (b.serial) return 1;
      return (a.title ?? a.name).localeCompare(b.title ?? b.name, undefined, { numeric: true, sensitivity: "base" });
    });
    return { project: project.name, stamp, exists: group.exists, categories: index.categories, sandboxes };
  });
}
