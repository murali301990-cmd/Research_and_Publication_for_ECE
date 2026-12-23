// One chokidar watcher per project, shared by every SSE client of that project and closed shortly
// after the last client leaves. It only watches that project's view folders, so events can never
// carry another project's paths.
import { watch, type FSWatcher } from "chokidar";
import path from "node:path";
import type { WatchEvent } from "@/lib/types";
import { VIEW_FOLDERS } from "@/lib/views";
import { projectDir } from "./workspace";

/** Watched folders: the view folders minus the dashboard internals (constant self-churn). */
const WATCHED = VIEW_FOLDERS.filter((f) => f !== "13_DropX_Tracking_Dashboard");
const IGNORED_RE = /[\\/](?:\.[^\\/]+|node_modules|\.next|\.git|__pycache__|\.venv|venv|dist|release|Dist_Portable_Package|\.turbo|\.cache|13_DropX_Tracking_Dashboard|14_ECE_Math_Workbench|_Tool_Reference|_Archive)(?:[\\/]|$)/;
const SELF_WRITE_MS = 1500;
const IDLE_CLOSE_MS = 30_000;

type Listener = (e: WatchEvent) => void;
interface Entry {
  watcher: FSWatcher;
  listeners: Set<Listener>;
  closeTimer: ReturnType<typeof setTimeout> | null;
}
interface Hub {
  entries: Map<string, Entry>;
  selfWrites: Map<string, number>; // "<project>/<rel>" -> expiry
}

const g = globalThis as unknown as { __wbWatchHub?: Hub };
const hub: Hub = (g.__wbWatchHub ??= { entries: new Map(), selfWrites: new Map() });

/** Suppress the watcher event our own write will cause (e.g. appending a quick idea). */
export function markSelfWrite(project: string, rel: string) {
  hub.selfWrites.set(`${project}/${rel}`, Date.now() + SELF_WRITE_MS);
}

function isSelfWrite(project: string, rel: string): boolean {
  const key = `${project}/${rel}`;
  const until = hub.selfWrites.get(key);
  if (!until) return false;
  if (Date.now() > until) {
    hub.selfWrites.delete(key);
    return false;
  }
  return true;
}

function start(project: string): Entry {
  const base = projectDir(project);
  const watcher = watch(
    WATCHED.map((f) => path.join(/*turbopackIgnore: true*/ base, f)),
    {
      ignoreInitial: true,
      depth: 6,
      ignorePermissionErrors: true,
      ignored: IGNORED_RE,
      awaitWriteFinish: { stabilityThreshold: 120, pollInterval: 40 },
    },
  );
  const entry: Entry = { watcher, listeners: new Set(), closeTimer: null };
  const emit = (kind: WatchEvent["kind"], abs: string) => {
    const rel = path.relative(base, abs).split(path.sep).join("/");
    if (rel.startsWith("..") || isSelfWrite(project, rel)) return;
    const e: WatchEvent = { kind, path: rel, folder: rel.split("/")[0], ts: Date.now() };
    for (const l of entry.listeners) l(e);
  };
  watcher.on("add", (p) => emit("add", p));
  watcher.on("change", (p) => emit("change", p));
  watcher.on("unlink", (p) => emit("unlink", p));
  watcher.on("error", () => {});
  return entry;
}

export function subscribe(project: string, listener: Listener): () => void {
  let entry = hub.entries.get(project);
  if (!entry) {
    entry = start(project);
    hub.entries.set(project, entry);
  }
  if (entry.closeTimer) {
    clearTimeout(entry.closeTimer);
    entry.closeTimer = null;
  }
  entry.listeners.add(listener);
  const e = entry;
  return () => {
    e.listeners.delete(listener);
    if (e.listeners.size === 0 && !e.closeTimer) {
      e.closeTimer = setTimeout(() => {
        if (e.listeners.size === 0) {
          void e.watcher.close();
          hub.entries.delete(project);
        }
      }, IDLE_CLOSE_MS);
    }
  };
}

export function watcherStats() {
  return [...hub.entries].map(([project, e]) => ({ project, clients: e.listeners.size }));
}
