"use client";

import { useProject } from "@/components/project-provider";
import { useJson } from "@/lib/client";
import { sidebarPref, usePref } from "@/lib/prefs";
import type { SummaryResponse } from "@/lib/types";
import { cn } from "@/lib/utils";
import { SIDEBAR_VIEWS, type ViewId } from "@/lib/views";
import { BookOpenCheck, ChevronsLeft, ChevronsRight, Cpu, FolderKanban, Lightbulb, MonitorPlay, Plus, Settings, Sigma, X } from "lucide-react";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { useState } from "react";

const ICONS: Record<ViewId, typeof FolderKanban> = {
  workbench: FolderKanban,
  toc: BookOpenCheck,
  simulations: Cpu,
  ideas: Lightbulb,
  sandbox: MonitorPlay,
  settings: Settings,
};

function NewProject({ onDone }: { onDone: () => void }) {
  const { addProject } = useProject();
  const [name, setName] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  return (
    <form
      className="mt-2 space-y-1.5 rounded-lg border border-slate-200 bg-white p-2"
      onSubmit={async (e) => {
        e.preventDefault();
        setBusy(true);
        setError(null);
        try {
          await addProject(name);
          onDone();
        } catch (err) {
          setError((err as Error).message);
        } finally {
          setBusy(false);
        }
      }}
    >
      <input
        autoFocus
        value={name}
        onChange={(e) => setName(e.target.value)}
        placeholder="New_Project_Name"
        aria-label="New project name"
        className="h-8 w-full rounded-md border border-slate-300 px-2 text-sm outline-none focus:border-indigo-500"
      />
      <p className="text-[11px] leading-snug text-slate-500">Adds it to EE_Projects_TOC.json and creates its folders under Projects/.</p>
      {error && <p className="text-[11px] text-red-600">{error}</p>}
      <div className="flex justify-end gap-1.5">
        <button type="button" onClick={onDone} className="h-7 rounded-md px-2 text-xs text-slate-600 hover:bg-slate-100">
          Cancel
        </button>
        <button disabled={busy || name.trim().length < 2} className="h-7 rounded-md bg-indigo-600 px-2.5 text-xs font-medium text-white disabled:opacity-50">
          {busy ? "Creating…" : "Create"}
        </button>
      </div>
    </form>
  );
}

/** "Power_Supply_…" → "PS", for the collapsed rail. */
const initials = (name: string) =>
  name
    .split(/[_-]+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((w) => w[0].toUpperCase())
    .join("");

export function Sidebar() {
  const { projects, projectsError, project, setProject, showCompleted, setShowCompleted, version } = useProject();
  const pathname = usePathname();
  const rail = usePref(sidebarPref) === "rail";
  const [adding, setAdding] = useState(false);
  const { data: summary } = useJson<SummaryResponse>(project ? `/api/summary?project=${encodeURIComponent(project)}` : null, version);
  const shown = projects.filter((p) => (showCompleted ? p.status === "completed" : p.status === "active"));
  const completedCount = projects.filter((p) => p.status === "completed").length;

  if (rail)
    return (
      <aside className="flex w-12 shrink-0 flex-col items-center gap-3 border-r border-slate-200 bg-slate-50 py-1.5">
        <button
          onClick={() => sidebarPref.set("open")}
          aria-label="Expand the sidebar"
          aria-expanded={false}
          title="Expand the sidebar"
          className="flex h-7 w-9 shrink-0 items-center justify-center rounded-md text-slate-500 hover:bg-slate-200/70 hover:text-slate-900"
        >
          <ChevronsRight className="h-4 w-4" />
        </button>
        <nav className="flex min-h-0 flex-1 flex-col items-center gap-3 overflow-y-auto" aria-label="Projects and views">
          <ul className="space-y-1">
            {shown.map((p) => (
              <li key={p.id}>
                <button
                  onClick={() => setProject(p.name)}
                  aria-current={p.name === project}
                  aria-label={p.name}
                  title={`${p.name} · ${p.done}/${p.total}`}
                  className={cn(
                    "flex h-9 w-9 items-center justify-center rounded-lg text-xs font-bold",
                    p.name === project ? "bg-indigo-600 text-white" : "text-slate-600 hover:bg-slate-200/70",
                  )}
                >
                  {initials(p.name)}
                </button>
              </li>
            ))}
          </ul>
          <ul className="space-y-1 border-t border-slate-200 pt-3">
            {SIDEBAR_VIEWS.map((v) => {
              const Icon = ICONS[v.id];
              const active = pathname === v.href;
              const count = summary?.counts[v.id];
              return (
                <li key={v.id}>
                  <Link
                    href={v.href}
                    aria-label={count === undefined ? v.label : `${v.label}, ${count}`}
                    title={count === undefined ? v.label : `${v.label} (${count})`}
                    aria-current={active ? "page" : undefined}
                    className={cn("flex h-9 w-9 items-center justify-center rounded-lg", active ? "bg-white text-indigo-600 shadow-sm ring-1 ring-slate-200" : "text-slate-500 hover:bg-slate-200/70")}
                  >
                    <Icon className="h-4 w-4" />
                  </Link>
                </li>
              );
            })}
          </ul>
        </nav>
      </aside>
    );

  return (
    <aside className="flex w-64 shrink-0 flex-col border-r border-slate-200 bg-slate-50">
      <div className="flex items-center gap-2.5 py-4 pl-4 pr-2">
        <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-indigo-600 text-white">
          <Sigma className="h-5 w-5" aria-hidden />
        </span>
        <div className="min-w-0 flex-1">
          <p className="truncate text-[15px] font-bold leading-tight text-slate-900">ECE &amp; Math</p>
          <p className="text-[11px] font-semibold uppercase tracking-widest text-slate-500">Workbench</p>
        </div>
        <button
          onClick={() => sidebarPref.set("rail")}
          aria-label="Collapse the sidebar"
          aria-expanded
          title="Collapse the sidebar"
          className="flex h-8 w-8 shrink-0 items-center justify-center rounded-md text-slate-500 hover:bg-slate-200/70 hover:text-slate-900"
        >
          <ChevronsLeft className="h-4 w-4" />
        </button>
      </div>

      <nav className="flex-1 space-y-5 overflow-y-auto px-3 pb-4">
        <section>
          <div className="mb-1.5 flex items-center justify-between px-1">
            <h2 className="text-[11px] font-bold uppercase tracking-widest text-slate-500">1. Select project</h2>
            <button onClick={() => setAdding((v) => !v)} className="inline-flex items-center gap-0.5 rounded px-1.5 py-0.5 text-xs font-medium text-indigo-600 hover:bg-indigo-50">
              {adding ? <X className="h-3 w-3" /> : <Plus className="h-3 w-3" />}
              {adding ? "Close" : "New"}
            </button>
          </div>
          {adding && <NewProject onDone={() => setAdding(false)} />}
          <div className="mt-1.5 flex rounded-lg bg-slate-200/70 p-0.5 text-xs font-medium" role="tablist" aria-label="Project status filter">
            {[false, true].map((c) => (
              <button
                key={String(c)}
                role="tab"
                aria-selected={showCompleted === c}
                onClick={() => setShowCompleted(c)}
                className={cn("flex-1 rounded-md py-1", showCompleted === c ? "bg-white text-slate-900 shadow-sm" : "text-slate-500 hover:text-slate-700")}
              >
                {c ? `Completed${completedCount ? ` (${completedCount})` : ""}` : "Active"}
              </button>
            ))}
          </div>
          {projectsError && <p className="mt-2 px-1 text-xs text-red-600">{projectsError}</p>}
          <ul className="mt-1.5 space-y-0.5">
            {shown.map((p) => (
              <li key={p.id}>
                <button
                  onClick={() => setProject(p.name)}
                  aria-current={p.name === project}
                  className={cn(
                    "w-full rounded-lg px-2.5 py-2 text-left text-sm",
                    p.name === project ? "bg-indigo-600/10 font-semibold text-indigo-700" : "text-slate-700 hover:bg-slate-200/60",
                  )}
                >
                  <span className="block truncate">{p.name}</span>
                  <span className="mt-1 flex items-center gap-2 text-[11px] font-normal text-slate-500">
                    <span className="h-1 flex-1 overflow-hidden rounded-full bg-slate-200">
                      <span className="block h-full rounded-full bg-indigo-500" style={{ width: `${p.total ? (100 * p.done) / p.total : 0}%` }} />
                    </span>
                    {p.done}/{p.total} · {p.rev}
                    {!p.onDisk && <span className="text-amber-600">no folder</span>}
                  </span>
                </button>
              </li>
            ))}
            {shown.length === 0 && !projectsError && (
              <li className="px-2.5 py-2 text-xs text-slate-500">{showCompleted ? "No completed projects yet." : "No active projects."}</li>
            )}
          </ul>
        </section>

        <section>
          <h2 className="mb-1.5 px-1 text-[11px] font-bold uppercase tracking-widest text-slate-500">2. Views</h2>
          <ul className="space-y-0.5">
            {SIDEBAR_VIEWS.map((v) => {
              const Icon = ICONS[v.id];
              const active = pathname === v.href;
              const count = summary?.counts[v.id];
              return (
                <li key={v.id}>
                  <Link
                    href={v.href}
                    title={`${v.blurb} — ${v.folders.join(", ")}`}
                    aria-current={active ? "page" : undefined}
                    className={cn(
                      "flex items-center gap-2.5 rounded-lg px-2.5 py-2 text-sm",
                      active ? "bg-white font-semibold text-slate-900 shadow-sm ring-1 ring-slate-200" : "text-slate-600 hover:bg-slate-200/60",
                    )}
                  >
                    <Icon className={cn("h-4 w-4 shrink-0", active ? "text-indigo-600" : "text-slate-400")} />
                    <span className="flex-1 truncate">{v.label}</span>
                    {count !== undefined && <span className="rounded-full bg-slate-200/80 px-1.5 text-[11px] tabular-nums text-slate-600">{count}</span>}
                  </Link>
                </li>
              );
            })}
          </ul>
        </section>
      </nav>
    </aside>
  );
}
