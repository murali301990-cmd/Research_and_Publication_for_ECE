import chokidar, { type FSWatcher } from "chokidar";
import { EventEmitter } from "node:events";
import { statSync } from "node:fs";
import path from "node:path";
import type { ChangeType, FeedEvent, WatchStatus } from "@/types/workspace";
import { getConfig } from "./config";
import { domainOf, isLocked } from "./domains";
import { classifyFile, isIgnoredPath, toPosix } from "./files";
import { applyChange, getScan, invalidateScan } from "./workspace";
import { gitFingerprint, gitRoot, readGitState } from "./git";

const BUFFER_SIZE = 200;
const DEBOUNCE_MS = 80;
const GIT_POLL_MS = 5000;

interface Hub {
  emitter: EventEmitter;
  buffer: FeedEvent[];
  watcher: FSWatcher;
  gitTimer: NodeJS.Timeout | null;
  status: WatchStatus;
  clients: number; // open SSE connections
  startedAt: number;
}

// Survives Next.js dev hot reloads so one watcher serves every request.
const g = globalThis as unknown as { __dashboardHub?: Hub };

let seq = 0;
const nextId = () => `${Date.now().toString(36)}-${(seq++).toString(36)}`;

/** Editors fire several events per save; collapse them (added + modified stays "added"). */
export function mergeType(prev: ChangeType | undefined, next: ChangeType): ChangeType {
  if (!prev) return next;
  if (prev === "file_added" && next === "file_modified") return "file_added";
  return next;
}

function publish(hub: Hub, e: FeedEvent) {
  if (e.path && e.type !== "git_update") applyChange(e.path, e.type, e.size);
  hub.buffer.push(e);
  if (hub.buffer.length > BUFFER_SIZE) hub.buffer.shift();
  hub.emitter.emit("event", e);
}

function createHub(): Hub {
  const { root, watchDirs } = getConfig();
  const emitter = new EventEmitter();
  emitter.setMaxListeners(100);
  const abs = watchDirs.map((d) => path.resolve(root, d));
  const pending = new Map<string, { type: ChangeType; timer: NodeJS.Timeout }>();

  const watcher = chokidar.watch(abs, {
    ignoreInitial: true,
    ignored: (p: string) => isIgnoredPath(path.relative(root, p)),
    awaitWriteFinish: { stabilityThreshold: 60, pollInterval: 25 },
  });

  const hub: Hub = {
    emitter,
    buffer: [],
    watcher,
    gitTimer: null,
    clients: 0,
    startedAt: Date.now(),
    status: { watching: true, dirs: watchDirs, gitAvailable: gitRoot() !== null },
  };

  const queue = (type: ChangeType, full: string) => {
    const rel = toPosix(path.relative(root, full));
    if (isIgnoredPath(rel)) return;
    const prev = pending.get(rel);
    if (prev) clearTimeout(prev.timer);
    const merged = mergeType(prev?.type, type);
    const timer = setTimeout(() => {
      pending.delete(rel);
      let size: number | undefined;
      if (merged !== "file_removed") {
        try {
          size = statSync(full).size;
        } catch {
          /* already gone */
        }
      }
      publish(hub, {
        id: nextId(),
        type: merged,
        path: rel,
        kind: classifyFile(rel),
        domain: domainOf(rel),
        locked: isLocked(rel),
        ts: Date.now(),
        size,
      });
    }, DEBOUNCE_MS);
    pending.set(rel, { type: merged, timer });
  };

  watcher.on("add", (p) => queue("file_added", p));
  watcher.on("change", (p) => queue("file_modified", p));
  watcher.on("unlink", (p) => queue("file_removed", p));
  watcher.on("error", (err) => console.error("[dashboard watcher]", err));

  // git has no push channel, so poll a cheap fingerprint and emit git_update when it moves.
  if (hub.status.gitAvailable) {
    let last: string | null = null;
    let busy = false;
    hub.gitTimer = setInterval(async () => {
      if (busy) return;
      busy = true;
      try {
        const fp = await gitFingerprint();
        if (fp !== null && last !== null && fp !== last) {
          const { log } = await readGitState();
          publish(hub, { id: nextId(), type: "git_update", ts: Date.now(), commit: log[0] });
        }
        if (fp !== null) last = fp;
      } finally {
        busy = false;
      }
    }, GIT_POLL_MS);
    hub.gitTimer.unref?.();
  }
  return hub;
}

/** Used when the archive toggle changes: drop the watcher so the next call rebuilds it. */
export async function resetHub() {
  const hub = g.__dashboardHub;
  g.__dashboardHub = undefined;
  if (hub) {
    if (hub.gitTimer) clearInterval(hub.gitTimer);
    await hub.watcher.close();
  }
  invalidateScan();
  return getHub();
}

export function getHub(): Hub {
  if (!g.__dashboardHub) {
    g.__dashboardHub = createHub();
    void getScan(); // warm the index so the first page load is fast
  }
  return g.__dashboardHub;
}
