// Project-confined file access. Every path here is resolved inside Projects/<project>/<allowed folder>/
// and checked again after symlinks are resolved, so a request can never step into another project.
import { promises as fs } from "node:fs";
import path from "node:path";
import type { FileEntry, FolderGroup } from "@/lib/types";
import { HIDDEN_FOLDERS, VIEW_FOLDERS } from "@/lib/views";
import { projectDir, SKIP_DIRS } from "./workspace";
import { HttpError } from "./projects";

const MAX_FILES_PER_FOLDER = 4000;

/** Clean a client-supplied relative path; null if it tries to leave its folder. */
export function cleanRel(rel: string): string | null {
  if (!rel || rel.includes("\0") || rel.includes("\\") || path.posix.isAbsolute(rel) || /^[a-zA-Z]:/.test(rel)) return null;
  const segs = rel.split("/");
  if (segs.some((s) => s === "" || s === "." || s === "..")) return null;
  return segs.join("/");
}

/**
 * Resolve `rel` (relative to Projects/<project>/) to an absolute path. The first segment must be
 * one of the folders the views read; hidden folders and anything outside the project are refused.
 */
export async function resolveInProject(project: string, rel: string, allowed: string[] = VIEW_FOLDERS): Promise<string> {
  const clean = cleanRel(rel);
  const top = clean?.split("/")[0];
  if (!clean || !top || !allowed.includes(top) || HIDDEN_FOLDERS.includes(top)) throw new HttpError(403, "Path is outside this project's views");
  const base = projectDir(project);
  const abs = path.join(/*turbopackIgnore: true*/ base, ...clean.split("/"));
  try {
    const [real, realBase] = await Promise.all([fs.realpath(abs), fs.realpath(base)]);
    if (!real.startsWith(realBase + path.sep)) throw new HttpError(403, "Path is outside this project");
    return real;
  } catch (e) {
    if (e instanceof HttpError) throw e;
    throw new HttpError(404, "Not found");
  }
}

interface WalkOpts {
  exts?: Set<string>;
  skip?: Set<string>;
  max?: number;
}

/** List files under Projects/<project>/<folder>/ (folder must already be an allowed view folder). */
export async function listFolder(project: string, folder: string, opts: WalkOpts = {}): Promise<FolderGroup> {
  const root = path.join(/*turbopackIgnore: true*/ projectDir(project), folder);
  const max = opts.max ?? MAX_FILES_PER_FOLDER;
  const files: FileEntry[] = [];
  let total = 0;
  const exists = await fs
    .stat(root)
    .then((s) => s.isDirectory())
    .catch(() => false);
  if (!exists) return { folder, exists: false, files, total: 0, truncated: false };
  const realRoot = await fs.realpath(root).catch(() => root);

  const stack: string[] = [""];
  while (stack.length) {
    const sub = stack.pop()!;
    const dir = sub ? path.join(/*turbopackIgnore: true*/ root, ...sub.split("/")) : root;
    let entries: import("node:fs").Dirent[];
    try {
      entries = await fs.readdir(dir, { withFileTypes: true });
    } catch {
      continue;
    }
    for (const e of entries) {
      if (e.name.startsWith(".")) continue;
      const relSub = sub ? `${sub}/${e.name}` : e.name;
      let isDir = e.isDirectory();
      let isFile = e.isFile();
      if (!isDir && !isFile && e.isSymbolicLink()) {
        // OneDrive "online-only" placeholders are reparse points that Node's Dirent reports as symlinks.
        // Accept them only when their real path stays inside the listed folder (never follow a link out).
        const full = path.join(/*turbopackIgnore: true*/ dir, e.name);
        const real = await fs.realpath(full).catch(() => null);
        const rel = real ? path.relative(realRoot, real) : "..";
        if (rel && !rel.startsWith("..") && !path.isAbsolute(rel)) {
          const st = await fs.stat(full).catch(() => null);
          isDir = !!st?.isDirectory();
          isFile = !!st?.isFile();
        }
      }
      if (isDir) {
        if (!SKIP_DIRS.has(e.name) && !opts.skip?.has(e.name)) stack.push(relSub);
        continue;
      }
      if (!isFile) continue;
      const ext = path.extname(e.name).toLowerCase();
      if (opts.exts && !opts.exts.has(ext)) continue;
      total++;
      if (files.length >= max) continue;
      const st = await fs.stat(path.join(/*turbopackIgnore: true*/ dir, e.name)).catch(() => null);
      if (!st) continue;
      files.push({ path: `${folder}/${relSub}`, name: e.name, folder, sub, ext, size: st.size, mtime: st.mtimeMs });
    }
  }
  files.sort((a, b) => b.mtime - a.mtime);
  return { folder, exists: true, files, total, truncated: total > files.length };
}
