import { promises as fs } from "node:fs";
import path from "node:path";
import type { FileKind } from "@/types/workspace";
import { ARCHIVE_DIR_RE, getConfig, IGNORED_DIRS } from "./config";

const IMAGE_EXT = new Set([".jpg", ".jpeg", ".png", ".gif", ".webp"]);
const CODE_EXT = new Set([".ts", ".tsx", ".js", ".jsx", ".mjs", ".py", ".css", ".ps1", ".bat"]);
export const TEXT_EXT = new Set([
  ".md",
  ".txt",
  ".json",
  ".html",
  ".htm",
  ".csv",
  ".tex",
  ".yml",
  ".yaml",
  ".svg",
  ...CODE_EXT,
]);

export const IMAGE_MIME: Record<string, string> = {
  ".jpg": "image/jpeg",
  ".jpeg": "image/jpeg",
  ".png": "image/png",
  ".gif": "image/gif",
  ".webp": "image/webp",
};

export const toPosix = (p: string) => p.split(path.sep).join("/");

export function isIgnoredPath(p: string): boolean {
  const { includeArchive } = getConfig();
  return toPosix(p)
    .split("/")
    .some((seg) => IGNORED_DIRS.has(seg) || (!includeArchive && ARCHIVE_DIR_RE.test(seg)));
}

export function classifyFile(relPath: string): FileKind {
  const base = path.posix.basename(toPosix(relPath));
  const ext = path.posix.extname(base).toLowerCase();
  if (/^IDEAS_LOG\.md$/i.test(base)) return "idea";
  if (/^Claude_Code_Prompts?[\w.-]*\.md$/i.test(base)) return "prompt";
  if (IMAGE_EXT.has(ext)) return "image";
  if (ext === ".slx" || ext === ".m" || ext === ".opj" || ext === ".mdl" || ext === ".mlx") return "sim";
  if (/^\.(kicad_pro|kicad_sch|kicad_pcb|sch|brd|gbr|drl)$/.test(ext)) return "ecad";
  if (ext === ".pdf") return "pdf";
  if (ext === ".csv") return "csv";
  if (ext === ".html" || ext === ".htm") return "sandbox";
  if (ext === ".md" || ext === ".txt") return "doc";
  if (CODE_EXT.has(ext)) return "code";
  if (ext === ".json") return "data";
  return "other";
}

/** "01_02_Equalities" -> "1.2"; "..._L1.2_..." -> "1.2"; "ch1_2_x" -> "1.2". */
export function lessonKey(name: string): string | undefined {
  let m = /^(\d+)_(\d+)_/.exec(name);
  if (m) return `${Number(m[1])}.${Number(m[2])}`;
  m = /^ch(\d+)_(\d+)(?:_|$)/i.exec(name);
  if (m) return `${Number(m[1])}.${Number(m[2])}`;
  m = /(?:^|[_-])L(\d+)\.(\d+)/.exec(name);
  if (m) return `${Number(m[1])}.${Number(m[2])}`;
  return undefined;
}

/**
 * Resolves a workspace-relative path to an absolute one, or null if it escapes
 * the watched folders (path traversal, symlink escape, ignored dirs, absolute paths).
 */
export async function resolveSafe(rel: string): Promise<string | null> {
  if (!rel || rel.includes("\0") || path.isAbsolute(rel) || /^[a-zA-Z]:/.test(rel)) return null;
  const { root } = getConfig();
  const posix = toPosix(path.posix.normalize(rel.replace(/\\/g, "/")));
  if (posix.startsWith("..") || isIgnoredPath(posix)) return null;
  const abs = path.resolve(root, posix);
  if (abs !== root && !abs.startsWith(root + path.sep)) return null;
  try {
    const [real, realRoot] = await Promise.all([fs.realpath(abs), fs.realpath(root)]);
    if (real !== realRoot && !real.startsWith(realRoot + path.sep)) return null;
    return real;
  } catch {
    return null;
  }
}
