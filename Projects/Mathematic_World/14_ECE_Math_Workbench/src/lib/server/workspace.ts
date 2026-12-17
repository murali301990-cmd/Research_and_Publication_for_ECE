import { existsSync } from "node:fs";
import path from "node:path";

export const TOC_REL = "00_Project_Management/EE_Projects_TOC.json";

/** Directories never walked or watched. */
export const SKIP_DIRS = new Set(["node_modules", ".next", ".git", "__pycache__", ".venv", "venv", "dist", "release", "Dist_Portable_Package", ".turbo", ".cache"]);

function findRoot(): string {
  const env = process.env.WORKBENCH_WORKSPACE;
  if (env && existsSync(path.join(/*turbopackIgnore: true*/ env, TOC_REL))) return path.resolve(/*turbopackIgnore: true*/ env);
  // This app lives inside the workspace (Projects/Mathematic_World/14_...), so walk up to the master TOC.
  let dir = process.cwd();
  for (let i = 0; i < 8; i++) {
    if (existsSync(path.join(/*turbopackIgnore: true*/ dir, TOC_REL))) return dir;
    const up = path.dirname(dir);
    if (up === dir) break;
    dir = up;
  }
  throw new Error(`Workspace not found: set WORKBENCH_WORKSPACE to the folder that holds ${TOC_REL}`);
}

let cached: string | null = null;
export function workspaceRoot(): string {
  if (!cached) cached = findRoot();
  return cached;
}

export const PROJECT_NAME_RE = /^[A-Za-z0-9][A-Za-z0-9_-]{1,63}$/;

/** Absolute Projects/<name>/ (name must already be validated). */
export function projectDir(name: string): string {
  return path.join(/*turbopackIgnore: true*/ workspaceRoot(), "Projects", name);
}
