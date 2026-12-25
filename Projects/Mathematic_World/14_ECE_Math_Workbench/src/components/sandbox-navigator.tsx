"use client";

import { marksPref, toggleMark, usePref, type MarkKind } from "@/lib/prefs";
import { plainTitle, searchSandboxes, TOPICS, type SandboxCategory, type SandboxItem, type TopicId } from "@/lib/sandbox-search";
import { cn } from "@/lib/utils";
import { Circle, CircleCheck, Search, Star } from "lucide-react";
import { useEffect, useId, useMemo, useRef, useState } from "react";

/** Which part of the list is shown and stepped through: everything, a topic pill, a category or a mark. */
export type NavFilter = { kind: "all" } | { kind: "topic"; id: TopicId } | { kind: "category"; name: string } | { kind: MarkKind };
export const ALL: NavFilter = { kind: "all" };

const MARK = {
  fav: { label: "Favorites", add: "Add to favorites", remove: "Remove from favorites", Icon: Star, IconOn: Star, on: "fill-amber-400 text-amber-500", mark: "★" },
  done: { label: "Reviewed", add: "Mark as reviewed", remove: "Mark as not reviewed", Icon: Circle, IconOn: CircleCheck, on: "text-emerald-600", mark: "✓" },
} as const;

export const shortCategory = (name: string) => name.replace(/^Category \d+:\s*/, "");
export function filterLabel(f: NavFilter): string | null {
  if (f.kind === "topic") return TOPICS.find((t) => t.id === f.id)?.label ?? null;
  if (f.kind === "category") return shortCategory(f.name);
  return f.kind === "all" ? null : MARK[f.kind].label;
}
export function applyFilter(list: SandboxItem[], f: NavFilter, marks: Record<MarkKind, string[]>): SandboxItem[] {
  if (f.kind === "all") return list;
  if (f.kind === "topic") return list.filter(TOPICS.find((t) => t.id === f.id)!.test);
  if (f.kind === "category") return list.filter((s) => s.category === f.name);
  const set = new Set(marks[f.kind]);
  return list.filter((s) => set.has(s.path));
}

export function MarkButton({ project, item, kind, className, tabIndex }: { project: string; item: SandboxItem; kind: MarkKind; className?: string; tabIndex?: number }) {
  const on = usePref(marksPref(project))[kind].includes(item.path);
  const m = MARK[kind];
  const Icon = on ? m.IconOn : m.Icon;
  return (
    <button
      type="button"
      tabIndex={tabIndex}
      aria-pressed={on}
      aria-label={on ? m.remove : m.add}
      title={on ? m.remove : m.add}
      onClick={(e) => {
        e.stopPropagation();
        toggleMark(project, kind, item.path);
      }}
      className={cn("inline-flex shrink-0 items-center justify-center rounded text-slate-400 hover:text-slate-700", className)}
    >
      <Icon className={cn("h-4 w-4", on && m.on)} />
    </button>
  );
}

/** The finder: search box, filter pills and the serial list. Rendered only while open. */
export function SandboxNavigator({ project, list, categories, selected, filter, onFilter, onPick, onClose, left }: {
  project: string;
  list: SandboxItem[];
  categories: SandboxCategory[];
  selected: SandboxItem | null;
  filter: NavFilter;
  onFilter: (f: NavFilter) => void;
  onPick: (path: string) => void;
  onClose: () => void;
  left: number;
}) {
  const id = useId();
  const marks = usePref(marksPref(project));
  const [query, setQuery] = useState("");
  const input = useRef<HTMLInputElement>(null);
  const box = useRef<HTMLDivElement>(null);

  const inFilter = useMemo(() => applyFilter(list, filter, marks), [list, filter, marks]);
  const results = useMemo(() => searchSandboxes(inFilter, query), [inFilter, query]);
  // Category headings only while browsing in serial order; a search is ranked, best match first.
  const groups = useMemo(() => {
    if (query.trim() || !categories.length) return [{ head: null as string | null, items: results }];
    const known = new Set(categories.map((c) => c.name));
    return [
      ...categories.map((c) => ({ head: `${c.range} · ${shortCategory(c.name)}` as string | null, items: results.filter((s) => s.category === c.name) })),
      { head: "Other sandboxes" as string | null, items: results.filter((s) => !known.has(s.category ?? "")) },
    ].filter((g) => g.items.length);
  }, [results, categories, query]);
  const flat = useMemo(() => groups.flatMap((g) => g.items), [groups]);

  const [cursor, setCursor] = useState<string | null>(selected?.path ?? null);
  const at = Math.max(0, flat.findIndex((s) => s.path === cursor));
  const rowId = (i: number) => `${id}-${i}`;
  const pills = useMemo(
    () => (categories.length ? TOPICS.map((t) => ({ id: t.id, label: t.label, n: list.filter(t.test).length })).filter((t) => t.n) : []),
    [list, categories],
  );

  useEffect(() => input.current?.focus(), []);
  useEffect(() => {
    box.current?.querySelector('[aria-selected="true"]')?.scrollIntoView({ block: "nearest" });
  }, [at, flat]);

  const choose = (f: NavFilter) => {
    onFilter(f);
    input.current?.focus();
  };
  const pill = (on: boolean) =>
    cn("inline-flex h-6 items-center gap-1 rounded-full border px-2.5 text-xs font-medium", on ? "border-indigo-600 bg-indigo-600 text-white" : "border-slate-300 bg-white text-slate-700 hover:border-slate-500");

  return (
    <>
      <div className="absolute inset-0 z-30" onPointerDown={onClose} aria-hidden />
      <div
        role="dialog"
        aria-label="Find a sandbox"
        style={{ left: `min(${left}px, max(0.5rem, 100% - 38.5rem))` }}
        className="absolute top-10 z-40 flex max-h-[min(40rem,calc(100%-3rem))] w-[min(38rem,calc(100%-1rem))] flex-col overflow-hidden rounded-b-xl border border-slate-300 bg-white shadow-xl"
        onKeyDown={(e) => {
          if (e.key === "Escape") {
            e.preventDefault();
            e.stopPropagation();
            onClose();
          }
        }}
      >
        <div className="relative border-b border-slate-200">
          <Search className="pointer-events-none absolute left-3 top-3 h-4 w-4 text-slate-400" aria-hidden />
          <input
            ref={input}
            type="text"
            role="combobox"
            aria-expanded
            aria-controls={`${id}-list`}
            aria-activedescendant={flat.length ? rowId(at) : undefined}
            aria-label="Search sandboxes"
            autoComplete="off"
            spellCheck={false}
            value={query}
            placeholder={categories.length ? "Serial, circuit or topology: 077, snubber, type 3…" : "Search by title or file name…"}
            onChange={(e) => {
              setQuery(e.target.value);
              setCursor(null);
            }}
            onKeyDown={(e) => {
              const step = { ArrowDown: 1, ArrowUp: -1, PageDown: 10, PageUp: -10 }[e.key];
              if (step && flat.length) {
                e.preventDefault();
                setCursor(flat[Math.min(flat.length - 1, Math.max(0, at + step))].path);
              } else if (e.key === "Enter" && flat[at]) {
                e.preventDefault();
                onPick(flat[at].path);
              }
            }}
            className="h-10 w-full bg-transparent pl-9 pr-24 text-sm text-slate-900 outline-none placeholder:text-slate-500"
          />
          <span className="absolute right-3 top-3 font-mono text-xs tabular-nums text-slate-500" role="status">
            {flat.length === list.length ? list.length : `${flat.length} of ${list.length}`}
          </span>
        </div>
        <div className="flex flex-wrap items-center gap-1.5 border-b border-slate-200 bg-slate-50 px-3 py-2" role="group" aria-label="Filter">
          <button type="button" aria-pressed={filter.kind === "all"} onClick={() => choose(ALL)} className={pill(filter.kind === "all")}>
            All ({list.length})
          </button>
          {pills.map((t) => {
            const on = filter.kind === "topic" && filter.id === t.id;
            return (
              <button key={t.id} type="button" aria-pressed={on} onClick={() => choose(on ? ALL : { kind: "topic", id: t.id })} className={pill(on)}>
                {t.label} <span className={on ? "text-indigo-100" : "text-slate-500"}>{t.n}</span>
              </button>
            );
          })}
          {(["fav", "done"] as const).map((k) => {
            const on = filter.kind === k;
            return (
              <button key={k} type="button" aria-pressed={on} onClick={() => choose(on ? ALL : { kind: k })} className={pill(on)}>
                {MARK[k].mark} {MARK[k].label} <span className={on ? "text-indigo-100" : "text-slate-500"}>{applyFilter(list, { kind: k }, marks).length}</span>
              </button>
            );
          })}
          {categories.length > 0 && (
            <select
              aria-label="Filter by category"
              value={filter.kind === "category" ? filter.name : ""}
              onChange={(e) => choose(e.target.value ? { kind: "category", name: e.target.value } : ALL)}
              className={cn("h-6 w-44 rounded-full border px-2 text-xs font-medium", filter.kind === "category" ? "border-indigo-600 bg-indigo-50 text-indigo-700" : "border-slate-300 bg-white text-slate-700")}
            >
              <option value="">All {categories.length} categories</option>
              {categories.map((c) => (
                <option key={c.name} value={c.name}>
                  {c.range} · {shortCategory(c.name)} ({c.count})
                </option>
              ))}
            </select>
          )}
        </div>
        <div ref={box} id={`${id}-list`} role="listbox" aria-label="Sandboxes" className="min-h-0 flex-1 overflow-y-auto pb-1">
          {groups.map((g, gi) => {
            const first = groups.slice(0, gi).reduce((n, x) => n + x.items.length, 0);
            return (
              <div key={g.head ?? "results"} role="group" aria-label={g.head ?? "Results"}>
                {g.head && <p className="sticky top-0 z-10 truncate bg-white/95 px-3 pb-1 pt-2 text-[11px] font-semibold text-slate-500">{g.head}</p>}
                {g.items.map((s, k) => {
                  const i = first + k;
                  return (
                    <div
                      key={s.path}
                      id={rowId(i)}
                      role="option"
                      aria-selected={i === at}
                      aria-current={s.path === selected?.path || undefined}
                      onClick={() => onPick(s.path)}
                      onMouseMove={() => i !== at && setCursor(s.path)}
                      className={cn("flex cursor-pointer items-center gap-2.5 px-3 py-1.5 text-sm", i === at ? "bg-indigo-50" : "", s.path === selected?.path ? "font-semibold text-indigo-700" : "text-slate-800")}
                    >
                      {s.serial && <span className="w-7 shrink-0 font-mono text-xs font-semibold tabular-nums text-indigo-600">{s.serial}</span>}
                      <span className="min-w-0 flex-1 truncate" title={plainTitle(s)}>
                        {plainTitle(s)}
                      </span>
                      {s.origCh !== undefined && <span className="shrink-0 font-mono text-[11px] font-normal tabular-nums text-slate-500">#{s.origCh}</span>}
                      <MarkButton project={project} item={s} kind="done" tabIndex={-1} className="h-5 w-5" />
                      <MarkButton project={project} item={s} kind="fav" tabIndex={-1} className="h-5 w-5" />
                    </div>
                  );
                })}
              </div>
            );
          })}
          {flat.length === 0 && (
            <p className="px-3 py-6 text-center text-sm text-slate-600">
              {query.trim()
                ? `No sandbox matches “${query.trim()}”${filterLabel(filter) ? ` in ${filterLabel(filter)}` : ""}.`
                : filter.kind === "fav"
                  ? "No favorites yet. Click the star next to a sandbox to add it."
                  : filter.kind === "done"
                    ? "Nothing reviewed yet. Click the circle next to a sandbox when you have studied it."
                    : "No sandboxes here."}
            </p>
          )}
        </div>
        <p className="border-t border-slate-200 bg-slate-50 px-3 py-1 text-[11px] text-slate-500">↑ ↓ choose · Enter open · Esc close · Ctrl+K or / opens this from anywhere</p>
      </div>
    </>
  );
}
