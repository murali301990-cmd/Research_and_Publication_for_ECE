"use client";

import { ViewTitle } from "@/components/file-browser";
import { useProject } from "@/components/project-provider";
import { cn } from "@/lib/utils";
import { CheckCircle2, Circle, Trophy } from "lucide-react";
import { useState } from "react";

export default function TocPage() {
  const { current, toggleSub, setStatus } = useProject();
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState<string | null>(null);
  if (!current) return <p className="text-sm text-slate-500">Select a project.</p>;

  const pct = current.total ? Math.round((100 * current.done) / current.total) : 0;
  const done = current.chapters.flatMap((c) => c.subchapters.filter((s) => s.done).map((s) => ({ ...s, chapter: c.title })));
  const run = async (key: string, fn: () => Promise<void>) => {
    setBusy(key);
    setError(null);
    try {
      await fn();
    } catch (e) {
      setError((e as Error).message);
    } finally {
      setBusy(null);
    }
  };

  return (
    <>
      <ViewTitle title="Project & TOC" sub={`${current.name} · ${current.rev} · from 00_Project_Management/EE_Projects_TOC.json`} />
      {error && <p className="mb-3 text-sm text-red-600">{error}</p>}
      <div className="grid gap-4 lg:grid-cols-3">
        <section className="rounded-xl border border-slate-200 bg-white p-5">
          <p className="text-xs font-semibold uppercase tracking-widest text-slate-500">Status</p>
          <p className={cn("mt-2 text-2xl font-semibold", current.status === "completed" ? "text-emerald-600" : "text-indigo-600")}>
            {current.status === "completed" ? "Completed" : "Active"}
          </p>
          <button
            disabled={busy === "status"}
            onClick={() => void run("status", () => setStatus(current.status === "completed" ? "active" : "completed"))}
            className="mt-3 rounded-md border border-slate-300 px-3 py-1.5 text-xs font-medium text-slate-700 hover:bg-slate-50 disabled:opacity-50"
          >
            {current.status === "completed" ? "Reopen as active" : "Mark project completed"}
          </button>
          <p className="mt-5 text-xs font-semibold uppercase tracking-widest text-slate-500">TOC progress</p>
          <p className="mt-2 text-3xl font-semibold tabular-nums text-slate-900">{pct}%</p>
          <div className="mt-2 h-2 overflow-hidden rounded-full bg-slate-100">
            <div className="h-full rounded-full bg-indigo-500" style={{ width: `${pct}%` }} />
          </div>
          <p className="mt-1 text-xs text-slate-500">
            {current.done} of {current.total} sub-chapters done
          </p>
        </section>

        <section className="rounded-xl border border-slate-200 bg-white p-5 lg:col-span-2">
          <p className="mb-3 flex items-center gap-2 text-sm font-semibold text-slate-800">
            <Trophy className="h-4 w-4 text-amber-500" /> Completed milestones
          </p>
          {done.length === 0 ? (
            <p className="text-sm text-slate-500">No milestones completed yet — tick sub-chapters below as you finish them.</p>
          ) : (
            <ul className="space-y-1.5">
              {done.map((s) => (
                <li key={s.id} className="flex items-start gap-2 text-sm">
                  <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-emerald-500" />
                  <span className="text-slate-800">{s.title}</span>
                  <span className="ml-auto shrink-0 text-xs text-slate-400">{s.chapter}</span>
                </li>
              ))}
            </ul>
          )}
        </section>
      </div>

      <section className="mt-4 rounded-xl border border-slate-200 bg-white p-5">
        <p className="mb-3 text-sm font-semibold text-slate-800">Table of contents</p>
        <div className="space-y-4">
          {current.chapters.map((ch, chIdx) => {
            const n = ch.subchapters.filter((s) => s.done).length;
            return (
              <div key={`${ch.num}-${chIdx}`}>
                <p className="text-sm font-semibold text-slate-700">
                  {ch.num} — {ch.title}
                  <span className="ml-2 text-xs font-normal text-slate-400">
                    {n}/{ch.subchapters.length}
                  </span>
                </p>
                <ul className="mt-1.5 space-y-0.5">
                  {ch.subchapters.map((s) => (
                    <li key={s.id}>
                      <button
                        disabled={busy === s.id}
                        onClick={() => void run(s.id, () => toggleSub(chIdx, s.id))}
                        className="flex w-full items-center gap-2 rounded-md px-2 py-1.5 text-left text-sm hover:bg-slate-50 disabled:opacity-50"
                        aria-pressed={s.done}
                      >
                        {s.done ? <CheckCircle2 className="h-4 w-4 shrink-0 text-emerald-500" /> : <Circle className="h-4 w-4 shrink-0 text-slate-300" />}
                        <span className={cn("flex-1", s.done ? "text-slate-500 line-through" : "text-slate-800")}>{s.title}</span>
                        {s.folderRef && <span className="font-mono text-[11px] text-slate-400">{s.folderRef}</span>}
                      </button>
                    </li>
                  ))}
                </ul>
              </div>
            );
          })}
        </div>
      </section>
    </>
  );
}
