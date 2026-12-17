// Workbench data model (ported from ee_desktop_app.Api): projects live in the master TOC,
// 00_Project_Management is shared at the workspace root, 01–99 live in Projects/<name>/.
import { promises as fs, statSync, type Dirent } from "node:fs";
import path from "node:path";
import type { WbFile, WbFolder, WbProject, WbSlxPair } from "@/types/workbench";
import { ARCHIVE_DIR_RE, getConfig, IGNORED_DIRS } from "./config";
import { isLocked } from "./domains";
import { toPosix } from "./files";
import { getScan } from "./workspace";

export const TOC_REL = "00_Project_Management/EE_Projects_TOC.json";
export const SHARED_FOLDER = "00_Project_Management";
export const PROJECT_SUBFOLDERS = [
  "01_Datasheets_and_References",
  "02_Simulations_and_Calculations",
  "03_Hardware_Design_ECAD",
  "04_Manufacturing_Outputs",
  "05_Firmware_and_Embedded",
  "06_Digital_Oscilloscope_CRO",
  "07_Lab_Testing_and_Verification",
  "08_Study_and_Important_Notes",
  "09_Interactive_Sandboxes",
  "10_AI_Agents_and_Automation",
  "99_Archive",
];
const FOLDER_RE = /^\d{2}_[A-Za-z0-9_\-]+$/;
const PROJECT_NAME_RE = /^[A-Za-z0-9][A-Za-z0-9_\-]{1,63}$/;
const MAX_FOLDER_FILES = 3000;

type Raw = Record<string, unknown>;

export async function readTocRaw(): Promise<Raw[]> {
  const { root } = getConfig();
  const raw = JSON.parse(await fs.readFile(path.join(root, TOC_REL), "utf8")) as unknown;
  if (!Array.isArray(raw)) throw new Error("EE_Projects_TOC.json is not a list of projects");
  return raw as Raw[];
}

/** Atomic write so a crash or the Python workbench reading at the same time never sees half a file. */
async function writeTocRaw(projects: Raw[]) {
  const { root } = getConfig();
  const file = path.join(root, TOC_REL);
  const tmp = `${file}.${process.pid}.tmp`;
  await fs.writeFile(tmp, JSON.stringify(projects, null, 2) + "\n", "utf8");
  await fs.rename(tmp, file);
}

function normalize(p: Raw, i: number, root: string): WbProject {
  const chapters = (Array.isArray(p.chapters) ? p.chapters : []).map((c: Raw) => ({
    num: String(c.num ?? ""),
    title: String(c.title ?? ""),
    subchapters: (Array.isArray(c.subchapters) ? c.subchapters : []).map((s: Raw) => ({
      id: String(s.id ?? ""),
      title: String(s.title ?? ""),
      folderRef: typeof s.folderRef === "string" ? s.folderRef : undefined,
      done: s.done === true,
    })),
  }));
  const subs = chapters.flatMap((c) => c.subchapters);
  const name = String(p.name ?? `Project_${i + 1}`);
  return {
    id: String(p.id ?? `project-${i}`),
    name,
    rev: typeof p.rev === "string" ? p.rev : "RevA",
    chapters,
    done: subs.filter((s) => s.done).length,
    total: subs.length,
    hasFolder: PROJECT_NAME_RE.test(name) && dirExists(path.join(root, "Projects", name)),
  };
}

const dirCache = new Map<string, boolean>();
function dirExists(abs: string): boolean {
  if (!dirCache.has(abs)) {
    try {
      dirCache.set(abs, statSync(abs).isDirectory());
    } catch {
      dirCache.set(abs, false);
    }
  }
  return dirCache.get(abs)!;
}

export async function listProjects(): Promise<{ projects: WbProject[]; error?: string }> {
  dirCache.clear();
  const { root } = getConfig();
  try {
    return { projects: (await readTocRaw()).map((p, i) => normalize(p, i, root)) };
  } catch (err) {
    return { projects: [], error: err instanceof Error ? err.message : "Could not read the TOC" };
  }
}

/** `+ New`: scaffold Projects/<name>/01–99 and append a starter chapter (same as the Python workbench). */
export async function addProject(input: string): Promise<{ ok: true; project: WbProject } | { ok: false; error: string }> {
  const name = input.trim().split(/\s+/).join("_");
  if (!PROJECT_NAME_RE.test(name)) {
    return { ok: false, error: "Use 2–64 letters, digits, _ or - (spaces become _)." };
  }
  const projects = await readTocRaw();
  if (projects.some((p) => String(p.name).toLowerCase() === name.toLowerCase())) {
    return { ok: false, error: `A project named ${name} already exists.` };
  }
  const { root } = getConfig();
  for (const sub of PROJECT_SUBFOLDERS) {
    await fs.mkdir(path.join(root, "Projects", name, sub), { recursive: true });
  }
  const raw: Raw = {
    id: `proj_${Math.floor(Date.now() / 1000)}`,
    name,
    rev: "RevA",
    chapters: [
      {
        num: "Chapter 1",
        title: "Specs, Datasheets & Simulation",
        subchapters: [
          { id: "1.1", title: "1.1 System Requirements & Reference PDFs", folderRef: "01_Datasheets_and_References", done: false },
          { id: "1.2", title: "1.2 Steady-State SPICE / Simulink Model", folderRef: "02_Simulations_and_Calculations", done: false },
        ],
      },
    ],
  };
  projects.push(raw);
  await writeTocRaw(projects);
  dirCache.clear();
  return { ok: true, project: normalize(raw, projects.length - 1, root) };
}

export async function toggleSubchapter(projectId: string, chIdx: number, subId: string): Promise<WbProject | null> {
  const projects = await readTocRaw();
  const p = projects.find((x) => String(x.id) === projectId);
  const chapters = p && Array.isArray(p.chapters) ? (p.chapters as Raw[]) : [];
  const ch = chapters[chIdx];
  const subs = ch && Array.isArray(ch.subchapters) ? (ch.subchapters as Raw[]) : [];
  const s = subs.find((x) => String(x.id) === subId);
  if (!p || !s) return null;
  s.done = s.done !== true;
  await writeTocRaw(projects);
  return normalize(p, projects.indexOf(p), getConfig().root);
}

/** Workspace-relative base of a folder: 00_Project_Management is shared, the rest belong to the project. */
export function folderBase(project: string, folder: string): string | null {
  if (!FOLDER_RE.test(folder)) return null;
  if (folder === SHARED_FOLDER) return SHARED_FOLDER;
  if (!PROJECT_NAME_RE.test(project)) return null;
  return `Projects/${project}/${folder}`;
}

async function walkFolder(abs: string, root: string, out: { path: string; size: number; mtime: number }[]) {
  let entries: Dirent[];
  try {
    entries = await fs.readdir(abs, { withFileTypes: true });
  } catch {
    return;
  }
  const files = entries.filter((e) => e.isFile() && !/^(desktop\.ini|thumbs\.db)$/i.test(e.name));
  const stats = await Promise.all(files.map((e) => fs.stat(path.join(abs, e.name)).catch(() => null)));
  files.forEach((e, i) => {
    const st = stats[i];
    if (st && out.length < MAX_FOLDER_FILES) {
      out.push({ path: toPosix(path.relative(root, path.join(abs, e.name))), size: st.size, mtime: st.mtimeMs });
    }
  });
  for (const d of entries.filter((e) => e.isDirectory() && !IGNORED_DIRS.has(e.name))) {
    if (out.length >= MAX_FOLDER_FILES) return;
    await walkFolder(path.join(abs, d.name), root, out);
  }
}

/** Files of a folder. The live scan index covers everything except archives, which are walked on demand. */
async function folderEntries(base: string): Promise<{ path: string; size: number; mtime: number }[]> {
  const { root, includeArchive } = getConfig();
  const archived = base.split("/").some((seg) => ARCHIVE_DIR_RE.test(seg));
  if (archived && !includeArchive) {
    const out: { path: string; size: number; mtime: number }[] = [];
    await walkFolder(path.join(root, base), root, out);
    return out;
  }
  const prefix = base + "/";
  const { files } = await getScan();
  return files.filter((f) => f.path.startsWith(prefix));
}

export async function listFolders(project: string): Promise<{ folders: WbFolder[]; total: number }> {
  const { root } = getConfig();
  let discovered: string[] = [];
  if (PROJECT_NAME_RE.test(project)) {
    try {
      discovered = (await fs.readdir(path.join(root, "Projects", project), { withFileTypes: true }))
        .filter((e) => e.isDirectory() && FOLDER_RE.test(e.name) && e.name !== SHARED_FOLDER)
        .map((e) => e.name);
    } catch {
      /* project folder missing */
    }
  }
  const names = [SHARED_FOLDER, ...new Set([...PROJECT_SUBFOLDERS, ...discovered])].sort();
  const folders = await Promise.all(
    names.map(async (name): Promise<WbFolder> => {
      const base = folderBase(project, name)!;
      const exists = dirExists(path.join(/*turbopackIgnore: true*/ root, base));
      const entries = exists ? await folderEntries(base) : [];
      return {
        name,
        base,
        exists,
        files: entries.length,
        shared: name === SHARED_FOLDER,
        lastModified: entries.reduce((m, f) => Math.max(m, f.mtime), 0),
      };
    }),
  );
  dirCache.clear();
  return { folders, total: folders.reduce((n, f) => n + f.files, 0) };
}

function slxPairs(files: WbFile[]): WbSlxPair[] {
  const m = new Map(files.filter((f) => f.ext === ".m").map((f) => [f.path, f]));
  return files
    .filter((f) => f.ext === ".slx")
    .map((f) => {
      const dir = path.posix.dirname(f.path);
      const base = path.posix.basename(f.path, ".slx");
      const dirs = [dir, path.posix.dirname(dir), path.posix.join(dir, "scripts"), path.posix.join(path.posix.dirname(dir), "scripts")];
      const names = [`${base}.m`, `${base}_init.m`, `init_${base}.m`];
      const hit = dirs.flatMap((d) => names.map((n) => path.posix.join(d, n))).find((p) => m.has(p));
      return { slx: f.path, m: hit ?? null };
    });
}

export async function listFolderFiles(project: string, folder: string) {
  const base = folderBase(project, folder);
  if (!base) return null;
  const entries = await folderEntries(base);
  const files: WbFile[] = entries
    .map((f) => {
      const rel = f.path.slice(base.length + 1);
      const name = path.posix.basename(rel);
      const sub = path.posix.dirname(rel);
      return {
        path: f.path,
        name,
        sub: sub === "." ? "Root" : sub,
        ext: path.posix.extname(name).toLowerCase(),
        size: f.size,
        mtime: f.mtime,
        locked: isLocked(f.path),
      };
    })
    .sort((a, b) => (a.sub === b.sub ? a.name.localeCompare(b.name) : a.sub === "Root" ? -1 : b.sub === "Root" ? 1 : a.sub.localeCompare(b.sub)));
  return {
    base,
    files,
    truncated: entries.length >= MAX_FOLDER_FILES,
    slx: /Simulations_and_Calculations$/.test(folder) ? slxPairs(files) : [],
  };
}
