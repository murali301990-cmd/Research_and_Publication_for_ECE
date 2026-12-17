import { promises as fs, type Dirent } from "node:fs";
import path from "node:path";
import type {
  ActivityPoint,
  DomainId,
  DomainSummary,
  FileEntry,
  IdeaEntry,
  LintFinding,
  Prompt,
  PromptFile,
  Sandbox,
  Topic,
  WorkspaceIndex,
} from "@/types/workspace";
import { ARCHIVE_DIR_RE, getConfig, IGNORED_DIRS, MAX_FILES, TOPICS_DIR } from "./config";
import { DOMAIN_LABELS, domainOf, isLocked } from "./domains";
import { classifyFile, lessonKey, toPosix } from "./files";
import { readGitState } from "./git";
import { parseIdeasLog, parsePrompts } from "./prompts";

const DAY = 86_400_000;

interface Scan {
  files: FileEntry[];
  truncated: boolean;
  at: number;
}
let scanCache: Scan | null = null;
let scanning: Promise<Scan> | null = null;

/** Full rescan on the next request (used when the archive toggle changes). */
export function invalidateScan() {
  scanCache = null;
}

/** Incremental update from a watcher event, so live changes never wait for a full rescan. */
export function applyChange(rel: string, type: "file_added" | "file_modified" | "file_removed", size?: number) {
  if (!scanCache) return;
  const files = scanCache.files.filter((f) => f.path !== rel);
  if (type !== "file_removed") {
    files.push({ path: rel, kind: classifyFile(rel), domain: domainOf(rel), size: size ?? 0, mtime: Date.now() });
  }
  scanCache = { ...scanCache, files };
}

async function walk(abs: string, root: string, out: FileEntry[], includeArchive: boolean): Promise<boolean> {
  let entries: Dirent[];
  try {
    entries = await fs.readdir(abs, { withFileTypes: true });
  } catch {
    return false;
  }
  // stat the files of one folder in parallel (OneDrive folders are slow per call)
  const fileEntries = entries.filter((e) => e.isFile());
  const stats = await Promise.all(
    fileEntries.map((e) => fs.stat(path.join(abs, e.name)).catch(() => null)),
  );
  fileEntries.forEach((e, i) => {
    const st = stats[i];
    if (!st || out.length >= MAX_FILES) return;
    const rel = toPosix(path.relative(root, path.join(abs, e.name)));
    out.push({ path: rel, kind: classifyFile(rel), domain: domainOf(rel), size: st.size, mtime: st.mtimeMs });
  });
  if (out.length >= MAX_FILES) return true;
  const dirs = entries.filter(
    (e) => e.isDirectory() && !IGNORED_DIRS.has(e.name) && (includeArchive || !ARCHIVE_DIR_RE.test(e.name)),
  );
  for (const d of dirs) {
    if (await walk(path.join(abs, d.name), root, out, includeArchive)) return true;
  }
  return false;
}

export async function getScan(): Promise<Scan> {
  if (scanCache && Date.now() - scanCache.at < 5 * 60_000) return scanCache; // watcher keeps it fresh in between
  if (!scanning) {
    scanning = (async () => {
      const { root, includeArchive } = getConfig();
      const files: FileEntry[] = [];
      const truncated = await walk(root, root, files, includeArchive);
      scanCache = { files, truncated, at: Date.now() };
      return scanCache;
    })().finally(() => {
      scanning = null;
    });
  }
  return scanning;
}

function findSandboxes(files: FileEntry[]): Sandbox[] {
  const out: Sandbox[] = [];
  for (const f of files) {
    if (f.kind !== "sandbox" || f.domain !== "08") continue;
    const parts = f.path.split("/");
    if (parts.includes("vendor") || parts.includes("build") || parts.includes("public")) continue;
    const name = parts[parts.length - 1];
    out.push({ path: f.path, name, mtime: f.mtime, key: lessonKey(name) });
  }
  return out;
}

function groupTopics(files: FileEntry[], promptsByFile: Map<string, Prompt[]>, sandboxes: Sandbox[]): Topic[] {
  const dirs = new Map<string, FileEntry[]>();
  const prefix = TOPICS_DIR + "/";
  for (const f of files) {
    if (!f.path.startsWith(prefix)) continue;
    const first = f.path.slice(prefix.length).split("/");
    if (first.length < 2) continue;
    const dir = prefix + first[0];
    if (!dirs.has(dir)) dirs.set(dir, []);
    dirs.get(dir)!.push(f);
  }
  const topics: Topic[] = [];
  for (const [dir, list] of dirs) {
    const name = path.posix.basename(dir);
    const key = lessonKey(name);
    const images = list.filter((f) => f.kind === "image").sort((a, b) => a.path.localeCompare(b.path));
    const promptFiles: PromptFile[] = list
      .filter((f) => f.kind === "prompt")
      .sort((a, b) => a.path.localeCompare(b.path))
      .map((f) => ({ path: f.path, mtime: f.mtime, prompts: promptsByFile.get(f.path) ?? [] }));
    const matched = key ? sandboxes.filter((s) => s.key === key) : [];
    topics.push({
      id: dir,
      name,
      key,
      images,
      promptFiles,
      promptCount: promptFiles.reduce((n, p) => n + p.prompts.length, 0),
      lastModified: Math.max(0, ...list.map((f) => f.mtime)),
      sandboxes: matched,
      status: matched.length ? "live" : "idea",
    });
  }
  return topics.sort((a, b) => a.name.localeCompare(b.name));
}

const DOMAIN_ORDER: DomainId[] = ["00", "01", "02", "03", "04", "05", "06", "07", "08", "09", "99", "xx"];

function buildActivity(files: FileEntry[], now: number, days = 14): ActivityPoint[] {
  const start = new Date(now);
  start.setHours(0, 0, 0, 0);
  const pad = (n: number) => String(n).padStart(2, "0");
  const points: ActivityPoint[] = [];
  for (let i = days - 1; i >= 0; i--) {
    const d = new Date(start.getTime() - i * DAY);
    const p: ActivityPoint = {
      day: `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`,
      label: d.toLocaleDateString("en", { month: "short", day: "numeric" }),
      total: 0,
    };
    for (const id of DOMAIN_ORDER) p[`d${id}`] = 0;
    points.push(p);
  }
  const t0 = start.getTime() - (days - 1) * DAY;
  for (const f of files) {
    if (f.mtime < t0) continue;
    const p = points[Math.min(days - 1, Math.floor((f.mtime - t0) / DAY))];
    if (!p) continue;
    (p[`d${f.domain}`] as number)++;
    p.total++;
  }
  return points;
}

const MAX_LINT_PER_RULE = 150;

/** Workspace Rule Linter: spaces in filenames, .slx without an init .m, edits inside locked releases. */
export function lintFiles(
  files: FileEntry[],
  now: number,
): { findings: LintFinding[]; total: number; perRule: Record<string, number> } {
  const findings: LintFinding[] = [];
  let total = 0;
  const perRule = new Map<string, number>();
  const add = (f: LintFinding) => {
    total++;
    const n = perRule.get(f.rule) ?? 0;
    perRule.set(f.rule, n + 1);
    if (n < MAX_LINT_PER_RULE) findings.push(f);
  };
  const mFiles = new Set(files.filter((f) => f.path.endsWith(".m")).map((f) => f.path));
  const hasInit = (slx: string) => {
    const dir = path.posix.dirname(slx);
    const base = path.posix.basename(slx, ".slx");
    const dirs = [dir, path.posix.dirname(dir), path.posix.join(dir, "scripts"), path.posix.join(path.posix.dirname(dir), "scripts")];
    return dirs.some((d) => [`${base}.m`, `${base}_init.m`, `init_${base}.m`].some((n) => mFiles.has(path.posix.join(d, n))));
  };
  for (const f of files) {
    const name = path.posix.basename(f.path);
    if (/\s/.test(name)) {
      add({ rule: "filename-space", severity: "warning", path: f.path, message: "File name contains spaces — use underscores." });
    }
    if (f.path.endsWith(".slx") && !hasInit(f.path)) {
      add({ rule: "unpaired-slx", severity: "warning", path: f.path, message: "Simulink model has no paired .m init script." });
    }
    if (isLocked(f.path) && now - f.mtime < DAY) {
      add({ rule: "locked-release-modified", severity: "error", path: f.path, message: "Modified in the last 24 h inside a LOCKED manufacturing release." });
    }
  }
  return { findings, total, perRule: Object.fromEntries(perRule) };
}

export async function buildIndex(): Promise<WorkspaceIndex> {
  const { root, ideasLog, includeArchive } = getConfig();
  const { files, truncated } = await getScan();
  const now = Date.now();

  const promptsByFile = new Map<string, Prompt[]>();
  for (const f of files.filter((x) => x.kind === "prompt" && x.path.startsWith(TOPICS_DIR + "/"))) {
    try {
      promptsByFile.set(f.path, parsePrompts(await fs.readFile(path.join(root, f.path), "utf8")));
    } catch {
      promptsByFile.set(f.path, []);
    }
  }
  let ideas: IdeaEntry[] = [];
  try {
    ideas = parseIdeasLog(await fs.readFile(path.join(root, ideasLog), "utf8"));
  } catch {
    /* no log yet */
  }
  const sandboxes = findSandboxes(files);
  const topics = groupTopics(files, promptsByFile, sandboxes);
  const git = await readGitState();
  const { findings, total: lintTotal } = lintFiles(files, now);

  const domains: DomainSummary[] = DOMAIN_ORDER.map((id) => {
    const list = files.filter((f) => f.domain === id);
    return { id, label: DOMAIN_LABELS[id], files: list.length, lastModified: Math.max(0, ...list.map((f) => f.mtime)) };
  });
  const recentFiles = [...files].sort((a, b) => b.mtime - a.mtime).slice(0, 80);

  return {
    topics,
    sandboxes,
    ideas,
    recentFiles,
    notes: files
      .filter((f) => f.domain === "07" && /\.(md|tex|txt|pdf)$/i.test(f.path))
      .sort((a, b) => Number(/IMPORTANT_/i.test(b.path)) - Number(/IMPORTANT_/i.test(a.path)) || b.mtime - a.mtime)
      .slice(0, 500),
    activity: buildActivity(files, now),
    git,
    domains,
    lint: findings,
    summary: {
      activeModules: domains.filter((d) => d.id <= "09" && d.id !== "xx" && d.files > 0).length,
      totalModules: 10,
      totalTopics: topics.length,
      styleImages: topics.reduce((n, t) => n + t.images.length, 0),
      totalPrompts: topics.reduce((n, t) => n + t.promptCount, 0),
      notes: files.filter((f) => f.domain === "07" && /\.(md|tex|txt|pdf)$/i.test(f.path)).length,
      simulations: files.filter((f) => f.kind === "sim").length,
      sandboxFiles: sandboxes.length,
      recentChanges: files.filter((f) => now - f.mtime < DAY).length,
      totalFiles: files.length,
      truncated,
      lintTotal,
      lastUpdated: Math.max(0, ...files.map((f) => f.mtime)),
    },
    watchDirs: [path.basename(root)],
    ideasLog,
    includeArchive,
    generatedAt: now,
  };
}
