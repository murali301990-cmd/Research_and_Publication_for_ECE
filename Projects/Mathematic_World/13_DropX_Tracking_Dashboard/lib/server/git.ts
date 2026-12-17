import { execFile } from "node:child_process";
import { existsSync } from "node:fs";
import path from "node:path";
import type { GitState } from "@/types/workspace";
import { getConfig } from "./config";

/** Only the workspace root itself counts: a repo further up the tree would flood the feed. */
export function gitRoot(): string | null {
  const { root } = getConfig();
  return existsSync(path.join(root, ".git")) ? root : null;
}

function git(cwd: string, args: string[]): Promise<string> {
  return new Promise((resolve, reject) => {
    execFile(
      "git",
      args,
      { cwd, maxBuffer: 8 * 1024 * 1024, timeout: 8000, windowsHide: true },
      (err, stdout) => (err ? reject(err) : resolve(stdout)),
    );
  });
}

export function parseStatus(out: string): GitState["status"] {
  return out
    .split("\n")
    .filter((l) => l.length > 3)
    .map((l) => ({ code: l.slice(0, 2).trim() || "?", path: l.slice(3).replace(/^"|"$/g, "") }));
}

export function parseLog(out: string): GitState["log"] {
  return out
    .split("\n")
    .filter(Boolean)
    .map((l) => {
      const [hash, date, ...rest] = l.split("\x1f");
      return { hash, date, subject: rest.join(" ") };
    });
}

export async function readGitState(): Promise<GitState> {
  const root = gitRoot();
  if (!root) {
    return { available: false, reason: "The workspace root is not a git repository.", status: [], log: [] };
  }
  try {
    const [status, log] = await Promise.all([
      git(root, ["status", "--porcelain"]),
      git(root, ["log", "-n", "50", "--pretty=format:%h%x1f%aI%x1f%s"]).catch(() => ""),
    ]);
    return { available: true, root, status: parseStatus(status), log: parseLog(log) };
  } catch {
    return { available: false, root, reason: "git is not available on PATH.", status: [], log: [] };
  }
}

/** Cheap fingerprint (HEAD + porcelain status) used to detect git_update. */
export async function gitFingerprint(): Promise<string | null> {
  const root = gitRoot();
  if (!root) return null;
  try {
    const [head, status] = await Promise.all([
      git(root, ["rev-parse", "HEAD"]).catch(() => "none"),
      git(root, ["status", "--porcelain"]),
    ]);
    return `${head.trim()}|${status}`;
  } catch {
    return null;
  }
}

export async function readDiff(relFromRoot: string): Promise<string | null> {
  const root = gitRoot();
  if (!root) return null;
  try {
    const d = await git(root, ["diff", "HEAD", "--", relFromRoot]);
    return d.length > 200_000 ? d.slice(0, 200_000) + "\n… diff truncated …" : d;
  } catch {
    return null;
  }
}
