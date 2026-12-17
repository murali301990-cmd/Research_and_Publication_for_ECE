import { existsSync } from "node:fs";
import path from "node:path";

export const IGNORED_DIRS = new Set([
  "node_modules",
  ".next",
  ".git",
  "__pycache__",
  ".venv",
  "venv",
  ".mypy_cache",
  ".pytest_cache",
  "dist",
  "dist-electron",
  "release",
]);

export const ARCHIVE_DIR_RE = /^(\d+_)?Archive$/i;
export const TOPICS_DIR = "08_Interactive_Sandboxes/Math_Animation_Examples";
export const MAX_FILES = 60_000;

function findWorkspaceRoot(): string {
  const env = process.env.DASHBOARD_WORKSPACE;
  if (env && existsSync(env)) return path.resolve(/*turbopackIgnore: true*/ env);
  // Dev: this app lives inside the workspace, so walk up to the folder holding the master TOC
  // (projects have their own 00_Project_Management, so that name alone is not enough).
  let dir = process.cwd();
  for (let i = 0; i < 8; i++) {
    if (existsSync(path.join(/*turbopackIgnore: true*/ dir, "00_Project_Management", "EE_Projects_TOC.json"))) return dir;
    const parent = path.dirname(dir);
    if (parent === dir) break;
    dir = parent;
  }
  return path.resolve(/*turbopackIgnore: true*/ process.cwd());
}

export interface DashboardConfig {
  root: string;
  watchDirs: string[]; // relative, posix; the whole workspace root
  ideasLog: string; // relative, posix
  includeArchive: boolean;
}

let cached: DashboardConfig | null = null;

export function getConfig(): DashboardConfig {
  if (cached) return cached;
  cached = {
    root: findWorkspaceRoot(),
    watchDirs: ["."],
    ideasLog: process.env.DASHBOARD_IDEAS_LOG ?? "00_Project_Management/IDEAS_LOG.md",
    includeArchive: process.env.DASHBOARD_INCLUDE_ARCHIVE === "1",
  };
  return cached;
}

export function setIncludeArchive(v: boolean) {
  getConfig().includeArchive = v;
}
