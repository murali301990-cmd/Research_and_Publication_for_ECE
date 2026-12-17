"use client";

import { KindBadge, TypeBadge } from "@/components/dashboard/kind-badge";
import { LiveBadge } from "@/components/dashboard/live-badge";
import { useWorkspace } from "@/components/dashboard/workspace-provider";
import { PageHeader } from "@/components/layout/page-header";
import { Card, CardContent, CardDescription, CardHeader, CardTitle, EmptyState } from "@/components/ui";
import { assetUrl, buildFeed, formatBytes, matchesFilter, timeAgo, type FeedFilter, type FeedItem } from "@/lib/format";
import { cn } from "@/lib/utils";
import { AlertTriangle, GitCommit, Lock, ShieldCheck } from "lucide-react";
import type { LintFinding } from "@/types/workspace";
import { useEffect, useMemo, useState } from "react";

const FILTERS: { id: FeedFilter; label: string }[] = [
  { id: "all", label: "All" },
  { id: "ideas", label: "New Ideas" },
  { id: "sims", label: "Simulations" },
  { id: "ecadlab", label: "ECAD/Lab" },
  { id: "notes", label: "Notes/Papers" },
  { id: "sandboxes", label: "Sandboxes" },
  { id: "agents", label: "AI Agents" },
];

interface Preview {
  text?: string;
  truncated?: boolean;
  diff?: string;
  diffAvailable?: boolean;
  error?: string;
}

function PreviewPane({ item }: { item: FeedItem | null }) {
  const [state, setState] = useState<{ key: string; data: Preview } | null>(null);
  const path = item?.path;
  const removed = item?.type === "file_removed";
  const isImage = item?.kind === "image";
  const key = path ? `${path}:${item?.ts}:${item?.type}` : "";

  useEffect(() => {
    if (!path || removed || isImage) return;
    let cancelled = false;
    const q = encodeURIComponent(path);
    (async () => {
      const [file, diff] = await Promise.all([
        fetch(`/api/workspace/file?path=${q}`).then((r) => r.json()).catch(() => ({ error: "Preview failed" })),
        fetch(`/api/workspace/diff?path=${q}`).then((r) => r.json()).catch(() => ({ available: false })),
      ]);
      if (cancelled) return;
      setState({
        key,
        data: {
          text: file.text,
          truncated: file.truncated,
          error: file.error,
          diff: diff.diff,
          diffAvailable: diff.available,
        },
      });
    })();
    return () => {
      cancelled = true;
    };
  }, [path, removed, isImage, key]);

  if (!item) return <p className="text-sm text-muted-foreground">Select an entry to preview the file or its diff.</p>;
  if (item.commit) {
    return (
      <div className="space-y-1 text-sm">
        <p className="font-medium">{item.commit.subject}</p>
        <p className="font-mono text-xs text-muted-foreground">{item.commit.hash} · {new Date(item.commit.date).toLocaleString()}</p>
      </div>
    );
  }
  if (!path) return null;
  const data = state?.key === key ? state.data : null;
  return (
    <div className="space-y-3">
      <p className="break-all font-mono text-xs">{path}</p>
      {removed ? (
        <p className="text-sm text-muted-foreground">This file was deleted, so there is nothing to preview.</p>
      ) : isImage ? (
        // eslint-disable-next-line @next/next/no-img-element -- local API asset
        <img src={`${assetUrl(path)}&t=${item.ts}`} alt={path} className="max-h-80 rounded-lg border border-border object-contain" />
      ) : !data ? (
        <p className="text-sm text-muted-foreground">Loading preview…</p>
      ) : (
        <>
          {data.diffAvailable && data.diff ? (
            <pre className="max-h-72 overflow-auto rounded-md bg-muted p-3 font-mono text-xs leading-relaxed">
              {data.diff.split("\n").map((l, i) => (
                <span key={i} className={cn("block", l.startsWith("+") && !l.startsWith("+++") && "text-success", l.startsWith("-") && !l.startsWith("---") && "text-destructive")}>{l || " "}</span>
              ))}
            </pre>
          ) : (
            <p className="text-xs text-muted-foreground">{data.diffAvailable ? "No uncommitted diff." : "Diff unavailable — the workspace is not a git repository."}</p>
          )}
          {data.error ? (
            <p className="text-sm text-muted-foreground">{data.error}</p>
          ) : (
            <pre className="max-h-96 overflow-auto whitespace-pre-wrap rounded-md bg-muted p-3 font-mono text-xs leading-relaxed">
              {data.text}
              {data.truncated ? "\n… preview truncated …" : ""}
            </pre>
          )}
        </>
      )}
    </div>
  );
}

export function ChangesView() {
  const { index, events } = useWorkspace();
  const [filter, setFilter] = useState<FeedFilter>("all");
  const [selectedId, setSelectedId] = useState<string | null>(null);

  const feed = useMemo(
    () => (index ? buildFeed(events, index.recentFiles, index.git.log) : []),
    [events, index],
  );
  const visible = useMemo(() => feed.filter((i) => matchesFilter(i, filter)), [feed, filter]);
  const counts = useMemo(
    () => Object.fromEntries(FILTERS.map((f) => [f.id, feed.filter((i) => matchesFilter(i, f.id)).length])) as Record<FeedFilter, number>,
    [feed],
  );
  const selected = feed.find((i) => i.id === selectedId) ?? null;

  return (
    <div className="space-y-6">
      <PageHeader
        title="Live Changes"
        description="Every file created, edited or deleted across 00–09 as it happens, the latest 50 git commits, and the workspace rule linter."
        actions={<LiveBadge />}
      />

      <div className="flex flex-wrap gap-2" role="group" aria-label="Filter changes">
        {FILTERS.map((f) => (
          <button
            key={f.id}
            onClick={() => setFilter(f.id)}
            aria-pressed={filter === f.id}
            className={cn(
              "rounded-full border px-3.5 py-1.5 text-xs font-medium transition-colors",
              filter === f.id ? "border-primary bg-primary text-primary-foreground" : "border-border text-muted-foreground hover:border-primary/40 hover:text-foreground",
            )}
          >
            {f.label} <span className="opacity-70">{counts[f.id]}</span>
          </button>
        ))}
      </div>

      <div className="grid gap-4 xl:grid-cols-5">
        <Card className="xl:col-span-3">
          <CardHeader>
            <CardTitle>Change feed</CardTitle>
            <CardDescription>
              {index?.git.available ? "Includes git commits" : index ? "Git: workspace root is not a repository — file changes only" : "Loading…"}
            </CardDescription>
          </CardHeader>
          <CardContent>
            {visible.length === 0 ? (
              <EmptyState title="Nothing here yet" description="Create, edit or delete a file in a watched folder and it shows up instantly." />
            ) : (
              <ul className="max-h-[36rem] divide-y divide-border overflow-y-auto" aria-live="polite">
                {visible.map((item) => (
                  <li key={item.id}>
                    <button
                      onClick={() => setSelectedId(item.id)}
                      aria-current={selectedId === item.id}
                      className={cn("flex w-full items-center gap-2.5 px-2 py-2 text-left text-sm transition-colors hover:bg-muted/60", selectedId === item.id && "bg-primary/5")}
                    >
                      {item.commit ? <GitCommit className="h-4 w-4 shrink-0 text-muted-foreground" /> : <TypeBadge type={item.type} />}
                      {item.kind && <KindBadge kind={item.kind} />}
                      <span className="min-w-0 flex-1 truncate font-mono text-xs">{item.path ?? `${item.commit?.hash ?? ""} ${item.commit?.subject ?? "git update"}`}</span>
                      <span className="hidden shrink-0 text-xs text-muted-foreground sm:inline">{formatBytes(item.size)}</span>
                      <span className="shrink-0 text-xs text-muted-foreground">{timeAgo(item.ts)}</span>
                    </button>
                  </li>
                ))}
              </ul>
            )}
          </CardContent>
        </Card>

        <Card className="xl:col-span-2">
          <CardHeader>
            <CardTitle>Preview &amp; diff</CardTitle>
            <CardDescription>Inline view of the selected entry</CardDescription>
          </CardHeader>
          <CardContent>
            <PreviewPane item={selected} />
          </CardContent>
        </Card>
      </div>

      <RuleGuard />
    </div>
  );
}

const RULE_LABEL: Record<LintFinding["rule"], string> = {
  "filename-space": "Spaces in file name",
  "unpaired-slx": "Unpaired .slx",
  "locked-release-modified": "LOCKED release modified",
};

function RuleGuard() {
  const { index, events } = useWorkspace();
  const [rule, setRule] = useState<LintFinding["rule"] | "all">("all");
  const live: LintFinding[] = events
    .filter((e) => e.locked && e.path)
    .map((e) => ({
      rule: "locked-release-modified",
      severity: "error",
      path: e.path!,
      message: `${e.type.replace("file_", "")} ${timeAgo(e.ts)} inside a LOCKED Rev*/ release (live).`,
    }));
  const all = [...live, ...(index?.lint ?? [])];
  const shown = all.filter((f) => rule === "all" || f.rule === rule);
  const count = (r: LintFinding["rule"]) => all.filter((f) => f.rule === r).length;
  return (
    <Card>
      <CardHeader>
        <CardTitle className="flex items-center gap-2">
          {all.length ? <AlertTriangle className="h-4 w-4 text-warning" /> : <ShieldCheck className="h-4 w-4 text-success" />}
          Workspace Rule Linter
        </CardTitle>
        <CardDescription>
          {index ? `${index.summary.lintTotal + live.length} finding(s)` : "Checking…"} · filenames with spaces, .slx without a paired .m init script, any change inside 04_Manufacturing_Outputs/Rev*/
        </CardDescription>
      </CardHeader>
      <CardContent className="space-y-3">
        <div className="flex flex-wrap gap-2">
          {(["all", "locked-release-modified", "unpaired-slx", "filename-space"] as const).map((r) => (
            <button key={r} onClick={() => setRule(r)} aria-pressed={rule === r} className={cn("rounded-full border px-3 py-1 text-xs", rule === r ? "border-primary bg-primary text-primary-foreground" : "border-border text-muted-foreground hover:text-foreground")}>
              {r === "all" ? `All ${all.length}` : `${RULE_LABEL[r]} ${count(r)}`}
            </button>
          ))}
        </div>
        {shown.length === 0 ? (
          <p className="text-sm text-success">No rule violations.</p>
        ) : (
          <ul className="max-h-80 divide-y divide-border overflow-y-auto">
            {shown.map((f, i) => (
              <li key={f.path + f.rule + i} className="flex items-start gap-2 py-1.5 text-xs">
                {f.rule === "locked-release-modified" ? <Lock className="mt-0.5 h-3.5 w-3.5 shrink-0 text-destructive" /> : <AlertTriangle className="mt-0.5 h-3.5 w-3.5 shrink-0 text-warning" />}
                <span className="min-w-0 flex-1">
                  <span className="block truncate font-mono" title={f.path}>{f.path}</span>
                  <span className="text-muted-foreground">{f.message}</span>
                </span>
              </li>
            ))}
          </ul>
        )}
      </CardContent>
    </Card>
  );
}
