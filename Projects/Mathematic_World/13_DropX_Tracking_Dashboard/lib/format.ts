import type { FeedEvent, FileEntry, GitCommit } from "@/types/workspace";

export function timeAgo(ts: number, now = Date.now()): string {
  const s = Math.max(0, Math.round((now - ts) / 1000));
  if (s < 10) return "just now";
  if (s < 60) return `${s}s ago`;
  const m = Math.round(s / 60);
  if (m < 60) return `${m}m ago`;
  const h = Math.round(m / 60);
  if (h < 24) return `${h}h ago`;
  const d = Math.round(h / 24);
  if (d < 30) return `${d}d ago`;
  return new Date(ts).toLocaleDateString("en", { year: "numeric", month: "short", day: "numeric" });
}

export function formatBytes(n?: number): string {
  if (n === undefined) return "";
  if (n < 1024) return `${n} B`;
  if (n < 1024 * 1024) return `${(n / 1024).toFixed(1)} KB`;
  return `${(n / 1024 / 1024).toFixed(1)} MB`;
}

export const assetUrl = (p: string) => `/api/workspace/asset?path=${encodeURIComponent(p)}`;

export type FeedFilter = "all" | "ideas" | "sims" | "ecadlab" | "notes" | "sandboxes" | "agents";

export interface FeedItem extends FeedEvent {
  source: "live" | "scan" | "git";
}

/** Live events first-class, recently touched files as history, git commits merged by date. */
export function buildFeed(live: FeedEvent[], recentFiles: FileEntry[], log: GitCommit[]): FeedItem[] {
  const items: FeedItem[] = live.map((e) => ({ ...e, source: e.type === "git_update" ? "git" : "live" }));
  const livePaths = new Set(live.filter((e) => e.path).map((e) => e.path));
  for (const f of recentFiles) {
    if (livePaths.has(f.path)) continue;
    items.push({
      id: `scan:${f.path}:${f.mtime}`,
      type: "file_modified",
      ts: f.mtime,
      path: f.path,
      kind: f.kind,
      domain: f.domain,
      size: f.size,
      source: "scan",
    });
  }
  for (const c of log) {
    items.push({
      id: `git:${c.hash}`,
      type: "git_update",
      ts: new Date(c.date).getTime() || 0,
      commit: c,
      source: "git",
    });
  }
  return items.sort((a, b) => b.ts - a.ts);
}

export function matchesFilter(item: FeedItem, filter: FeedFilter): boolean {
  const d = item.domain;
  switch (filter) {
    case "all":
      return true;
    case "ideas":
      return item.type !== "git_update" && (item.kind === "idea" || item.type === "file_added");
    case "sims":
      return d === "02";
    case "ecadlab":
      return d === "03" || d === "04" || d === "05" || d === "06";
    case "notes":
      return d === "07" || d === "01";
    case "sandboxes":
      return d === "08";
    case "agents":
      return d === "09";
  }
}
