"use client";

import { useProject } from "@/components/project-provider";
import { cn } from "@/lib/utils";
import { DEFAULT_VIEW_HREF, VIEWS } from "@/lib/views";
import { ChevronRight } from "lucide-react";
import { usePathname } from "next/navigation";

/** File-watcher state. `compact` (the runner's 40 px bar) shows only the dot, plus how often the sandbox reloaded itself. */
export function LiveBadge({ compact, reloads = 0, className }: { compact?: boolean; reloads?: number; className?: string }) {
  const { connected, lastEvent } = useProject();
  if (compact) {
    const text = connected ? "Watcher live: a saved sandbox reloads by itself" : "Connecting to the file watcher…";
    return (
      <span className={cn("inline-flex shrink-0 items-center gap-1 px-1 text-[11px] tabular-nums text-slate-500", className)} title={lastEvent?.path ? `${text}. Last change: ${lastEvent.path}` : text}>
        <span className={cn("h-2 w-2 rounded-full", connected ? "bg-emerald-500" : "bg-amber-500")} role="img" aria-label={text} />
        {reloads > 0 && <span title={`Reloaded ${reloads} times after a file change`}>×{reloads}</span>}
      </span>
    );
  }
  return (
    <span
      className={cn(
        "inline-flex items-center gap-1.5 rounded-full border px-2.5 py-1 text-xs font-semibold",
        connected ? "border-emerald-300 bg-emerald-50 text-emerald-700" : "border-amber-300 bg-amber-50 text-amber-700",
      )}
      title={lastEvent?.path ? `Last change: ${lastEvent.path}` : "Watching this project's folders for changes"}
    >
      <span className={cn("h-2 w-2 rounded-full", connected ? "animate-pulse bg-emerald-500" : "bg-amber-500")} />
      {connected ? "Watcher live" : "Connecting…"}
    </span>
  );
}

/** Page frame right of the sidebar. The sandbox runner brings its own 40 px bar and uses the whole area. */
export function PageFrame({ children }: { children: React.ReactNode }) {
  const runner = usePathname() === DEFAULT_VIEW_HREF;
  return (
    <div className="flex min-w-0 flex-1 flex-col">
      {!runner && <Header />}
      <main className={cn("min-h-0 flex-1", runner ? "overflow-hidden" : "overflow-y-auto bg-slate-50/40 p-5")}>{children}</main>
    </div>
  );
}

function Header() {
  const { project, current } = useProject();
  const pathname = usePathname();
  const view = VIEWS.find((v) => pathname.startsWith(v.href));
  return (
    <header className="flex h-14 shrink-0 items-center gap-3 border-b border-slate-200 bg-white px-5">
      <nav aria-label="Breadcrumb" className="flex min-w-0 items-center gap-1 text-sm text-slate-500">
        <span className="hidden truncate sm:inline">Research &amp; Publication for ECE</span>
        <ChevronRight className="hidden h-4 w-4 shrink-0 sm:inline" />
        <span className="truncate font-semibold text-slate-900">{project ?? "—"}</span>
        {view && (
          <>
            <ChevronRight className="h-4 w-4 shrink-0" />
            <span className="truncate">{view.label}</span>
          </>
        )}
      </nav>
      {current?.status === "completed" && <span className="rounded-full bg-slate-100 px-2 py-0.5 text-xs font-medium text-slate-600">Completed</span>}
      <div className="ml-auto">
        <LiveBadge />
      </div>
    </header>
  );
}
