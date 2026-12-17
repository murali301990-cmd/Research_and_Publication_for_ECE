"use client";

import { LiveBadge } from "@/components/dashboard/live-badge";
import { useWorkspace } from "@/components/dashboard/workspace-provider";
import { Drawer } from "@/components/workbench/drawer";
import { EvalsPanel, FlowPanel, PluginsPanel, ProcessesPanel, RagPanel, SecurityPanel, TokensPanel, useJson } from "@/components/workbench/panels";
import { useSimTelemetry } from "@/components/workbench/sim-telemetry";
import { useWorkbench } from "@/components/workbench/workbench-provider";
import { postJson } from "@/lib/client";
import { cn } from "@/lib/utils";
import { useAppDispatch, useAppSelector } from "@/store/hooks";
import { setSidebarOpen, toggleCollapse } from "@/store/slices/sidebar-slice";
import type { WbEvals, WbPlugins, WbProcesses, WbSecurity, WbTokens } from "@/types/workbench";
import {
  Activity,
  ChevronRight,
  Coins,
  Database,
  FlaskConical,
  Menu,
  Moon,
  PanelLeftClose,
  PanelLeftOpen,
  Plug,
  Puzzle,
  RefreshCw,
  Shield,
  Sun,
  Workflow,
} from "lucide-react";
import { useTheme } from "next-themes";
import { usePathname } from "next/navigation";
import { useState } from "react";
import { toast } from "sonner";

type DrawerId = "processes" | "tokens" | "plugins" | "evals" | "security" | "flow" | "rag" | "connectors";

const TITLES: Record<DrawerId, [string, string]> = {
  processes: ["Background Processes", "Dashboard jobs and EE/AI software running on this PC"],
  tokens: ["Token Usage & Limit", "Per-project agent token log (shared with the Python workbench)"],
  plugins: ["Task Plugins & MCP", "MCP servers, agent skills and project plugins"],
  evals: ["Evals & Serving", "RAG evals, local model serving and checklists"],
  security: ["Security & Guardrails", "Workspace Rule Linter, policies and Rev* locks"],
  flow: ["How It Flows", "Folder workflow and live-update architecture"],
  rag: ["RAG Lab", "Datasheet & textbook RAG index and query"],
  connectors: ["Connectors", "Active MCP / tool connectors"],
};

function Pill({ icon: Icon, label, value, tone = "default", onClick }: { icon: typeof Activity; label: string; value?: React.ReactNode; tone?: "default" | "good" | "warn" | "bad"; onClick: () => void }) {
  return (
    <button
      onClick={onClick}
      className="inline-flex h-7 shrink-0 items-center gap-1.5 rounded-full border border-border bg-background px-2.5 text-[11px] font-medium text-muted-foreground transition-colors hover:border-primary/40 hover:text-foreground"
    >
      <Icon className="h-3.5 w-3.5" />
      {label}
      {value !== undefined && (
        <span
          className={cn(
            "rounded-full px-1.5 py-px text-2xs font-semibold tabular-nums",
            tone === "good" && "bg-success/10 text-success",
            tone === "warn" && "bg-warning/10 text-warning",
            tone === "bad" && "bg-destructive/10 text-destructive",
            tone === "default" && "bg-primary/10 text-primary",
          )}
        >
          {value}
        </span>
      )}
    </button>
  );
}

function SimBadge() {
  const { telemetry } = useSimTelemetry();
  if (!telemetry) return null;
  const entries = Object.entries(telemetry.values).slice(0, 3);
  return (
    <span
      className={cn(
        "hidden items-center gap-2 rounded-full border px-2.5 py-1 text-[11px] font-medium xl:inline-flex",
        telemetry.error ? "border-destructive/40 text-destructive" : telemetry.truth ? (telemetry.truth.ok ? "border-success/40 text-success" : "border-warning/40 text-warning") : "border-border text-muted-foreground",
      )}
      title={`Live sandbox: ${telemetry.source}`}
    >
      <span className="max-w-[9rem] truncate">{telemetry.source}</span>
      {telemetry.error ? <span>error</span> : telemetry.truth && <span className="font-semibold">{telemetry.truth.label}</span>}
      {entries.map(([k, v]) => <span key={k} className="tabular-nums text-muted-foreground">{k}={Number.isInteger(v) ? v : v.toFixed(2)}</span>)}
    </span>
  );
}

export function Header() {
  const dispatch = useAppDispatch();
  const { isCollapsed } = useAppSelector((state) => state.sidebar);
  const { resolvedTheme, setTheme } = useTheme();
  const pathname = usePathname();
  const { refresh, connected } = useWorkspace();
  const { project, folder } = useWorkbench();
  const [open, setOpen] = useState<DrawerId | null>(null);
  const [syncing, setSyncing] = useState(false);
  const name = encodeURIComponent(project?.name ?? "");

  const procs = useJson<WbProcesses>("/api/workbench/processes", 10_000).data;
  const tokens = useJson<WbTokens>(project ? `/api/workbench/tokens?project=${name}` : null).data;
  const plugins = useJson<WbPlugins>(project ? `/api/workbench/plugins?project=${name}` : null).data;
  const evals = useJson<WbEvals>(project ? `/api/workbench/evals?project=${name}` : null).data;
  const security = useJson<WbSecurity>(project ? `/api/workbench/security?project=${name}` : null).data;

  const pct = project && project.total ? Math.round((project.done / project.total) * 100) : 0;
  const tokenPct = tokens?.limitTokens ? Math.round((tokens.usedTokens / tokens.limitTokens) * 100) : null;
  const evalsPassed = evals?.rags.filter((r) => r.lastEval?.passed).length ?? 0;
  const lockedEdits = security?.lint.find((l) => l.rule === "locked-release-modified")?.count ?? 0;
  const iconBtn = "flex h-8 w-8 items-center justify-center rounded-lg border border-border/80 bg-background text-muted-foreground transition-colors hover:border-primary/30 hover:text-primary";
  const onWorkbench = pathname === "/dashboard";

  async function syncDisk() {
    setSyncing(true);
    const r = await postJson<{ files: number; ms: number }>("/api/workspace/rescan", {});
    await refresh();
    setSyncing(false);
    if (r.error) toast.error(`Sync failed: ${r.error}`);
    else toast.success(`Disk synced · ${r.files.toLocaleString()} files in ${(r.ms / 1000).toFixed(1)} s`);
  }

  return (
    <header className="sticky top-0 z-30 border-b border-border/80 bg-card/95 px-4 backdrop-blur supports-[backdrop-filter]:bg-card/85 lg:px-5">
      <div className="flex h-[52px] items-center gap-3">
        <button onClick={() => dispatch(setSidebarOpen(true))} className={cn(iconBtn, "lg:hidden")} aria-label="Open sidebar"><Menu className="h-4 w-4" /></button>
        <button onClick={() => dispatch(toggleCollapse())} className={cn(iconBtn, "hidden lg:flex")} aria-label={isCollapsed ? "Expand sidebar" : "Collapse sidebar"}>
          {isCollapsed ? <PanelLeftOpen className="h-4 w-4" /> : <PanelLeftClose className="h-4 w-4" />}
        </button>
        <nav aria-label="Breadcrumb" className="flex min-w-0 flex-1 items-center gap-1 text-sm">
          <span className="hidden shrink-0 text-muted-foreground md:inline">Research &amp; Publication for ECE</span>
          <ChevronRight className="hidden h-3.5 w-3.5 shrink-0 text-muted-foreground md:inline" />
          <span className="truncate font-semibold">{project?.name ?? "…"}</span>
          {onWorkbench && (
            <>
              <ChevronRight className="h-3.5 w-3.5 shrink-0 text-muted-foreground" />
              <span className="truncate text-muted-foreground">{folder}</span>
            </>
          )}
          {project && (
            <span className="ml-2 shrink-0 rounded-full bg-success/10 px-2 py-0.5 text-[11px] font-semibold text-success" title={`${project.done} of ${project.total} sub-chapters complete`}>
              TOC {pct}%
            </span>
          )}
        </nav>
        <SimBadge />
        <button onClick={() => setTheme(resolvedTheme === "dark" ? "light" : "dark")} className={iconBtn} aria-label="Toggle theme">
          <Sun className="hidden h-4 w-4 dark:block" />
          <Moon className="h-4 w-4 dark:hidden" />
        </button>
        <LiveBadge />
      </div>
      <div className="flex items-center gap-1.5 overflow-x-auto pb-2.5 [scrollbar-width:none]">
        <Pill icon={Activity} label="Background Processes" value={procs?.running ?? "…"} tone="good" onClick={() => setOpen("processes")} />
        <Pill icon={Coins} label="Token Usage & Limit" value={tokenPct !== null ? `${tokenPct}%` : tokens ? "not logged" : "…"} tone={tokenPct !== null && tokenPct > 90 ? "bad" : tokenPct !== null && tokenPct > 70 ? "warn" : "default"} onClick={() => setOpen("tokens")} />
        <Pill icon={Puzzle} label="Task Plugins & MCP" value={plugins ? `${plugins.mcp.length} MCP · ${plugins.skills.length} skills` : "…"} onClick={() => setOpen("plugins")} />
        <Pill icon={FlaskConical} label="Evals & Serving" value={evals ? `${evalsPassed}/${evals.rags.length} evals${evals.ollama.reachable ? " · Ollama" : ""}` : "…"} tone={evals && evalsPassed === evals.rags.length ? "good" : "warn"} onClick={() => setOpen("evals")} />
        <Pill icon={Shield} label="Security & Guardrails" value={security ? (lockedEdits ? `${lockedEdits} lock alerts` : `${security.lintTotal} lint`) : "…"} tone={lockedEdits ? "bad" : security?.lintTotal ? "warn" : "good"} onClick={() => setOpen("security")} />
        <span className="mx-1 h-5 w-px shrink-0 bg-border" aria-hidden />
        <Pill icon={Workflow} label="How It Flows" onClick={() => setOpen("flow")} />
        <Pill icon={Database} label="RAG Lab" onClick={() => setOpen("rag")} />
        <Pill icon={Plug} label="Connectors" value={plugins?.mcp.length ?? "…"} onClick={() => setOpen("connectors")} />
        <button
          onClick={() => void syncDisk()}
          disabled={syncing}
          className="inline-flex h-7 shrink-0 items-center gap-1.5 rounded-full border border-border bg-background px-2.5 text-[11px] font-medium text-muted-foreground hover:border-primary/40 hover:text-foreground disabled:opacity-60"
          title={connected ? "Auto-sync is live (chokidar → SSE). Click to force a full rescan." : "Auto-sync reconnecting. Click to rescan now."}
        >
          <RefreshCw className={cn("h-3.5 w-3.5", syncing && "animate-spin")} />
          {syncing ? "Syncing…" : "Sync Disk"}
          <span className={cn("h-1.5 w-1.5 rounded-full", connected ? "bg-success" : "bg-warning")} aria-label={connected ? "auto-sync live" : "auto-sync reconnecting"} />
        </button>
      </div>
      {open && (
        <Drawer title={TITLES[open][0]} subtitle={TITLES[open][1]} onClose={() => setOpen(null)} wide={open === "rag"}>
          {open === "processes" && <ProcessesPanel />}
          {open === "tokens" && <TokensPanel />}
          {open === "plugins" && <PluginsPanel />}
          {open === "connectors" && <PluginsPanel connectorsOnly />}
          {open === "evals" && <EvalsPanel />}
          {open === "security" && <SecurityPanel />}
          {open === "flow" && <FlowPanel />}
          {open === "rag" && <RagPanel />}
        </Drawer>
      )}
    </header>
  );
}
