"use client";

import { useProject } from "@/components/project-provider";
import { formatBytes, postJson, timeAgo, useJson } from "@/lib/client";
import type { FileEntry, FilesResponse } from "@/lib/types";
import { cn } from "@/lib/utils";
import type { ViewId } from "@/lib/views";
import { ExternalLink, Eye, FileText, FolderOpen, Search, X } from "lucide-react";
import { useMemo, useState } from "react";

const PREVIEW = new Set([".md", ".txt", ".json", ".csv", ".m", ".py", ".tex", ".html", ".htm", ".js", ".ts", ".svg", ".cir", ".net", ".sp", ".asc", ".yml", ".yaml", ".log", ".css", ".r", ".jl"]);
const PAGE = 300;

export function TextPreview({ path, onClose }: { path: string; onClose: () => void }) {
  const { project } = useProject();
  const { data, error } = useJson<{ text: string; truncated: boolean; size: number }>(
    project ? `/api/file?project=${encodeURIComponent(project)}&path=${encodeURIComponent(path)}` : null,
  );
  return (
    <div className="fixed inset-0 z-40 flex justify-end bg-slate-900/30" onClick={onClose} role="dialog" aria-modal aria-label={`Preview of ${path}`}>
      <div className="flex h-full w-full max-w-3xl flex-col bg-white shadow-xl" onClick={(e) => e.stopPropagation()}>
        <div className="flex items-center gap-2 border-b border-slate-200 px-4 py-3">
          <FileText className="h-4 w-4 text-slate-400" />
          <p className="min-w-0 flex-1 truncate font-mono text-xs text-slate-700" title={path}>
            {path}
          </p>
          <button onClick={onClose} aria-label="Close preview" className="rounded p-1 text-slate-500 hover:bg-slate-100">
            <X className="h-4 w-4" />
          </button>
        </div>
        <pre className="min-h-0 flex-1 overflow-auto whitespace-pre-wrap break-words p-4 font-mono text-xs leading-relaxed text-slate-800">
          {error ? `Could not load: ${error}` : data ? data.text + (data.truncated ? "\n\n… (first 256 KB)" : "") : "Loading…"}
        </pre>
      </div>
    </div>
  );
}

export function FileRow({ f, onPreview }: { f: FileEntry; onPreview?: (p: string) => void }) {
  const { project } = useProject();
  const [msg, setMsg] = useState<string | null>(null);
  const open = async (reveal: boolean) => {
    setMsg(null);
    try {
      await postJson("/api/open", { project, path: f.path, reveal });
    } catch (e) {
      setMsg((e as Error).message);
    }
  };
  const btn = "inline-flex h-7 items-center gap-1 rounded-md px-2 text-xs text-slate-600 hover:bg-slate-100";
  return (
    <li className="flex items-center gap-3 px-3 py-2 hover:bg-slate-50">
      <span className="w-12 shrink-0 rounded bg-slate-100 px-1.5 py-0.5 text-center font-mono text-[10px] uppercase text-slate-500">{f.ext.slice(1) || "file"}</span>
      <span className="min-w-0 flex-1">
        <span className="block truncate text-sm text-slate-800" title={f.path}>
          {f.name}
        </span>
        <span className="block truncate text-[11px] text-slate-500">
          {f.sub || "(folder root)"} · {formatBytes(f.size)} · {timeAgo(f.mtime)}
          {msg && <span className="ml-2 text-red-600">{msg}</span>}
        </span>
      </span>
      {onPreview && PREVIEW.has(f.ext) && (
        <button className={btn} onClick={() => onPreview(f.path)}>
          <Eye className="h-3.5 w-3.5" /> Preview
        </button>
      )}
      <button className={btn} onClick={() => void open(false)}>
        <ExternalLink className="h-3.5 w-3.5" /> Open
      </button>
      <button className={btn} onClick={() => void open(true)} aria-label={`Show ${f.name} in folder`}>
        <FolderOpen className="h-3.5 w-3.5" />
      </button>
    </li>
  );
}

/** Folder groups of one view for the active project, with a filter box. */
export function FileBrowser({ view, archive = false, emptyHint }: { view: ViewId; archive?: boolean; emptyHint?: string }) {
  // Study guides are read in order (001, 002, … with each PDF next to its HTML), and previewing their HTML would only show code.
  const study = view === "ideas";
  const { project, version } = useProject();
  const [q, setQ] = useState("");
  const [limit, setLimit] = useState(PAGE);
  const [preview, setPreview] = useState<string | null>(null);
  const url = project ? `/api/files?project=${encodeURIComponent(project)}&view=${view}${archive ? "&archive=1" : ""}` : null;
  const { data, error, loading } = useJson<FilesResponse>(url, version);

  const groups = useMemo(() => {
    const needle = q.trim().toLowerCase();
    return (data?.groups ?? []).map((g) => {
      const shown = needle ? g.files.filter((f) => f.path.toLowerCase().includes(needle)) : g.files;
      return { ...g, shown: study ? [...shown].sort((a, b) => a.name.localeCompare(b.name, "en", { numeric: true })) : shown };
    });
  }, [data, q, study]);

  return (
    <div className="space-y-4">
      <div className="relative">
        <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
        <input
          value={q}
          onChange={(e) => {
            setQ(e.target.value);
            setLimit(PAGE);
          }}
          placeholder="Filter files in this view…"
          aria-label="Filter files in this view"
          className="h-10 w-full rounded-lg border border-slate-300 bg-white pl-9 pr-3 text-sm outline-none focus:border-indigo-500"
        />
      </div>
      {error && <p className="text-sm text-red-600">{error}</p>}
      {loading && <p className="text-sm text-slate-500">Loading…</p>}
      {groups.map((g) => (
        <section key={g.folder} className="overflow-hidden rounded-xl border border-slate-200 bg-white">
          <header className="flex items-center gap-2 border-b border-slate-100 px-3 py-2.5">
            <FolderOpen className="h-4 w-4 text-indigo-500" />
            <h3 className="min-w-0 flex-1 truncate font-mono text-sm font-semibold text-slate-800">{g.folder}</h3>
            <span className={cn("rounded-full px-2 py-0.5 text-[11px]", g.exists ? "bg-slate-100 text-slate-600" : "bg-amber-50 text-amber-700")}>
              {g.exists ? `${q ? `${g.shown.length} of ` : ""}${g.total} files${g.truncated ? " (newest 4000 listed)" : ""}` : "folder not created"}
            </span>
          </header>
          {g.exists && g.shown.length === 0 ? (
            <p className="px-3 py-4 text-sm text-slate-500">{q ? "No files match the filter." : (emptyHint ?? "This folder is empty.")}</p>
          ) : (
            <ul className="divide-y divide-slate-100">
              {g.shown.slice(0, limit).map((f) => (
                <FileRow key={f.path} f={f} onPreview={study ? undefined : setPreview} />
              ))}
            </ul>
          )}
          {g.shown.length > limit && (
            <div className="border-t border-slate-100 p-2 text-center">
              <button onClick={() => setLimit((n) => n + PAGE)} className="rounded-md px-3 py-1 text-xs font-medium text-indigo-600 hover:bg-indigo-50">
                Show {Math.min(PAGE, g.shown.length - limit)} more of {g.shown.length - limit}
              </button>
            </div>
          )}
        </section>
      ))}
      {preview && <TextPreview path={preview} onClose={() => setPreview(null)} />}
    </div>
  );
}

export function ViewTitle({ title, sub }: { title: string; sub: string }) {
  return (
    <div className="mb-4">
      <h1 className="text-xl font-semibold text-slate-900">{title}</h1>
      <p className="text-sm text-slate-500">{sub}</p>
    </div>
  );
}
