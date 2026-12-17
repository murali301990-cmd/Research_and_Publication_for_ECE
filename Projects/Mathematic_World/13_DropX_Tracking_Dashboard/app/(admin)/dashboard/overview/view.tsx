"use client";

import { KindBadge, TypeBadge } from "@/components/dashboard/kind-badge";
import { LiveBadge } from "@/components/dashboard/live-badge";
import { useWorkspace } from "@/components/dashboard/workspace-provider";
import { PageHeader } from "@/components/layout/page-header";
import { AnimatedCounter, Card, CardContent, CardDescription, CardHeader, CardTitle, EmptyState, Skeleton } from "@/components/ui";
import { buildFeed, timeAgo } from "@/lib/format";
import { axisTick, tooltipProps } from "@/lib/chart-theme";
import { cn } from "@/lib/utils";
import { Boxes, FileText, FlaskConical, GitCommit, Radio, ShieldAlert, ShieldCheck } from "lucide-react";
import Link from "next/link";
import { useMemo, useState } from "react";
import { Area, AreaChart, CartesianGrid, Legend, ResponsiveContainer, Tooltip, XAxis, YAxis } from "recharts";
import { toast } from "sonner";

const SERIES: { key: string; label: string; color: string }[] = [
  { key: "d00", label: "00 Project", color: "var(--chart-1)" },
  { key: "d01", label: "01 Datasheets", color: "var(--chart-2)" },
  { key: "d02", label: "02 Simulations", color: "var(--chart-3)" },
  { key: "d03", label: "03 ECAD", color: "var(--chart-4)" },
  { key: "d04", label: "04 Manufacturing", color: "var(--chart-5)" },
  { key: "d05", label: "05 Firmware", color: "var(--chart-6)" },
  { key: "d06", label: "06 Lab", color: "var(--chart-7)" },
  { key: "d07", label: "07 Notes", color: "#14b8a6" },
  { key: "d08", label: "08 Sandboxes", color: "#f97316" },
  { key: "d09", label: "09 AI Agents", color: "#a855f7" },
  { key: "dxx", label: "Other", color: "var(--chart-muted)" },
];

export function OverviewView() {
  const { index, events, loading, error, connected, refresh } = useWorkspace();
  const [busy, setBusy] = useState(false);

  const feed = useMemo(
    () => (index ? buildFeed(events, index.recentFiles, index.git.log).slice(0, 8) : []),
    [events, index],
  );
  const activeSeries = useMemo(
    () => (index ? SERIES.filter((s) => index.activity.some((p) => Number(p[s.key]) > 0)) : []),
    [index],
  );

  async function toggleArchive(next: boolean) {
    setBusy(true);
    try {
      const res = await fetch("/api/workspace/settings", {
        method: "POST",
        headers: { "Content-Type": "application/json", "x-workbench": "1" },
        body: JSON.stringify({ includeArchive: next }),
      });
      if (!res.ok) throw new Error();
      toast.success(next ? "99_Archive is now watched" : "99_Archive is ignored again");
      await refresh();
    } catch {
      toast.error("Could not change the archive setting");
    } finally {
      setBusy(false);
    }
  }

  const s = index?.summary;
  const gitCount = index?.git.available ? index.git.status.length : 0;
  const kpis = s
    ? [
        { label: "Active Modules", value: s.activeModules, suffix: ` / ${s.totalModules}`, icon: Boxes, href: "/dashboard/project-toc", hint: "domains 00–09 with files" },
        { label: "Papers · Notes · Sims", value: s.notes + s.simulations, icon: FileText, href: "/dashboard/engineering", hint: `${s.notes} notes · ${s.simulations} simulation files` },
        { label: "Sandboxes & Prompts", value: s.sandboxFiles + s.totalPrompts, icon: FlaskConical, href: "/dashboard/sandboxes", hint: `${s.sandboxFiles} sandboxes · ${s.totalPrompts} prompts · ${s.styleImages} images` },
        { label: "Recent Changes", value: s.recentChanges + gitCount, icon: GitCommit, href: "/dashboard/changes", hint: index?.git.available ? `${s.recentChanges} files (24 h) · ${gitCount} uncommitted` : `${s.recentChanges} files touched in 24 h` },
      ]
    : [];

  return (
    <div className="space-y-6">
      <PageHeader title="Overview" description="Live picture of the Research_and_Publication_for_ECE workspace — updates itself as files change." actions={<LiveBadge />} />

      {error && !index && <EmptyState title="Could not load the workspace" description={error} />}

      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-5">
        {loading && !index
          ? Array.from({ length: 5 }).map((_, i) => <Skeleton key={i} className="h-28" />)
          : (
            <>
              {kpis.map((k) => (
                <Link key={k.label} href={k.href} className="group">
                  <Card className="h-full transition-colors group-hover:border-primary/40">
                    <CardContent className="flex items-center gap-4 pt-5">
                      <span className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl bg-primary/10 text-primary"><k.icon className="h-5 w-5" /></span>
                      <div className="min-w-0">
                        <p className="text-2xl font-semibold leading-none tabular-nums"><AnimatedCounter value={k.value} duration={700} />{k.suffix && <span className="text-base text-muted-foreground">{k.suffix}</span>}</p>
                        <p className="mt-1.5 text-sm font-medium">{k.label}</p>
                        <p className="truncate text-xs text-muted-foreground" title={k.hint}>{k.hint}</p>
                      </div>
                    </CardContent>
                  </Card>
                </Link>
              ))}
              <Card className="h-full">
                <CardContent className="flex items-center gap-4 pt-5">
                  <span className={cn("flex h-11 w-11 shrink-0 items-center justify-center rounded-xl", connected ? "bg-success/10 text-success" : "bg-warning/10 text-warning")}><Radio className="h-5 w-5" /></span>
                  <div className="min-w-0">
                    <p className={cn("text-2xl font-semibold leading-none", connected ? "text-success" : "text-warning")}>{connected ? "LIVE" : "OFFLINE"}</p>
                    <p className="mt-1.5 text-sm font-medium">Live Watcher</p>
                    <p className="truncate text-xs text-muted-foreground">{s ? `${s.totalFiles.toLocaleString()} files indexed` : ""}</p>
                  </div>
                </CardContent>
              </Card>
            </>
          )}
      </div>

      <div className="grid gap-4 lg:grid-cols-3">
        <Card className="lg:col-span-2">
          <CardHeader>
            <CardTitle>Activity timeline</CardTitle>
            <CardDescription>Files modified per day across domains 00–09, last 14 days</CardDescription>
          </CardHeader>
          <CardContent>
            <div className="h-80" role="img" aria-label="Stacked area chart of files modified per day by workspace domain">
              {index ? (
                <ResponsiveContainer width="100%" height="100%">
                  <AreaChart data={index.activity} margin={{ left: -16, right: 8, top: 8 }}>
                    <CartesianGrid stroke="var(--border)" strokeDasharray="3 3" vertical={false} />
                    <XAxis dataKey="label" tick={axisTick} tickLine={false} axisLine={false} interval="preserveStartEnd" />
                    <YAxis tick={axisTick} tickLine={false} axisLine={false} allowDecimals={false} />
                    <Tooltip {...tooltipProps} />
                    <Legend iconType="circle" wrapperStyle={{ fontSize: 11 }} />
                    {activeSeries.map((sr) => (
                      <Area key={sr.key} type="monotone" dataKey={sr.key} name={sr.label} stackId="a" stroke={sr.color} fill={sr.color} fillOpacity={0.25} />
                    ))}
                  </AreaChart>
                </ResponsiveContainer>
              ) : (
                <Skeleton className="h-full w-full" />
              )}
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              {index && index.summary.lintTotal === 0 ? <ShieldCheck className="h-4 w-4 text-success" /> : <ShieldAlert className="h-4 w-4 text-warning" />}
              Health &amp; rule compliance
            </CardTitle>
            <CardDescription>
              <Link href="/dashboard/changes" className="text-primary hover:underline">Open the Rule Linter</Link>
            </CardDescription>
          </CardHeader>
          <CardContent className="space-y-3 text-sm">
            {!index ? <Skeleton className="h-40" /> : (
              <>
                <ul className="space-y-1.5">
                  {(["locked-release-modified", "unpaired-slx", "filename-space"] as const).map((r) => {
                    const n = index.lint.filter((f) => f.rule === r).length;
                    const label = { "locked-release-modified": "LOCKED release edits (24 h)", "unpaired-slx": ".slx without init .m", "filename-space": "File names with spaces" }[r];
                    return (
                      <li key={r} className="flex items-center justify-between">
                        <span>{label}</span>
                        <span className={cn("font-semibold tabular-nums", n ? (r === "locked-release-modified" ? "text-destructive" : "text-warning") : "text-success")}>{n}</span>
                      </li>
                    );
                  })}
                </ul>
                <ul className="space-y-1 border-t border-border pt-3 text-xs">
                  {index.domains.filter((d) => d.id !== "xx").map((d) => (
                    <li key={d.id} className="flex items-center justify-between gap-2">
                      <span className={cn("truncate", d.files === 0 && "text-muted-foreground")}>{d.id} · {d.label}</span>
                      <span className="tabular-nums text-muted-foreground">{d.files}</span>
                    </li>
                  ))}
                </ul>
                <p className="text-xs text-muted-foreground">Git: {index.git.available ? `${index.git.log.length} recent commits` : index.git.reason}</p>
                {index.summary.truncated && <p className="text-xs text-warning">Scan capped at {index.summary.totalFiles.toLocaleString()} files.</p>}
                <label className="flex items-center gap-2 border-t border-border pt-3 text-xs">
                  <input type="checkbox" checked={index.includeArchive} disabled={busy} onChange={(e) => void toggleArchive(e.target.checked)} />
                  Watch 99_Archive too
                </label>
              </>
            )}
          </CardContent>
        </Card>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Latest activity</CardTitle>
          <CardDescription><Link href="/dashboard/changes" className="text-primary hover:underline">Open the full Live Changes feed</Link></CardDescription>
        </CardHeader>
        <CardContent>
          {feed.length === 0 ? <p className="text-sm text-muted-foreground">No activity yet.</p> : (
            <ul className="divide-y divide-border">
              {feed.map((e) => (
                <li key={e.id} className="flex items-center gap-3 py-2 text-sm">
                  <TypeBadge type={e.type} />
                  {e.kind && <KindBadge kind={e.kind} />}
                  <span className="min-w-0 flex-1 truncate font-mono text-xs">{e.path ?? e.commit?.subject}</span>
                  <span className="shrink-0 text-xs text-muted-foreground">{timeAgo(e.ts)}</span>
                </li>
              ))}
            </ul>
          )}
        </CardContent>
      </Card>
    </div>
  );
}
