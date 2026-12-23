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
    const abs = await resolveInProject(project, "00_Project_Management/sandboxes_index.json");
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

/** GET /api/sandboxes?project= — .html/.js/.svg in Projects/<project>/09_Interactive_Sandboxes only. */
export function GET(request: NextRequest) {
  return handle(async () => {
    const project = await requireProject(request.nextUrl.searchParams.get("project"));
    const [[group], index] = await Promise.all([viewGroups(project.name, "sandbox"), readSandboxIndex(project.name)]);
    const sandboxes = await Promise.all(
      group.files.map(async (f) => {
        const meta = index.byPath.get(f.path) ?? index.byName.get(f.name.toLowerCase());
        const htmlTitle = f.ext === ".html" || f.ext === ".htm" ? await readHtmlTitle(project.name, f.path) : undefined;
        return {
          path: f.path,
          name: f.name,
          title: htmlTitle ?? meta?.display_title,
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
    return { project: project.name, exists: group.exists, categories: index.categories, sandboxes };
  });
}
