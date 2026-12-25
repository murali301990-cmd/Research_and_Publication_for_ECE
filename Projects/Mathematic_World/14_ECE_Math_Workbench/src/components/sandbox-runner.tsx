"use client";

import { LiveBadge } from "@/components/header";
import { MathPanel } from "@/components/math-panel";
import { useProject } from "@/components/project-provider";
import { ALL, applyFilter, filterLabel, MarkButton, SandboxNavigator, type NavFilter } from "@/components/sandbox-navigator";
import { SplitDivider } from "@/components/split-divider";
import { DEFAULT_PRESET, isPresetId, PRESET_IDS, PRESETS, type PresetId, type RoleKey } from "@/lib/animation-colors";
import { createPref, marksPref, panelPref, stepZoom, usePref, ZOOMS, zoomPref } from "@/lib/prefs";
import { useSandboxList } from "@/lib/sandbox-list";
import { SANDBOX_HOST } from "@/lib/sandbox-origin";
import { plainTitle, type SandboxItem } from "@/lib/sandbox-search";
import { TelemetryStore } from "@/lib/telemetry-store";
import type { SandboxTelemetry } from "@/lib/types";
import { cn } from "@/lib/utils";
import { SANDBOX_FOLDER } from "@/lib/views";
import { ChevronDown, ChevronLeft, ChevronRight, Expand, Palette, Pause, Play, RotateCcw, Shrink, ZoomIn, ZoomOut } from "lucide-react";
import { useCallback, useEffect, useMemo, useRef, useState, useSyncExternalStore, type RefObject } from "react";

interface BridgeMsg extends SandboxTelemetry {
  __wb?: number;
  type?: "ready" | "error" | "clock" | "telemetry" | "escape" | "find" | "palette" | "legend" | "zoom";
  id?: string;
  initial?: boolean;
  roles?: string[];
  message?: string;
  file?: string;
  line?: number;
  col?: number;
  paused?: boolean;
}

const RELOAD_EXT = /\.(html?|js|mjs|svg|css|json)$/i;
const noop = () => () => {};
const dirOf = (p: string) => p.slice(0, p.lastIndexOf("/") + 1);

/** The sandbox origin for this page (sandbox.localhost on the same port), or "" when not served from loopback. */
function useSandboxOrigin(): string {
  return useSyncExternalStore(
    noop,
    () => {
      const { hostname, port, protocol } = window.location;
      const loopback = hostname === "127.0.0.1" || hostname === "localhost" || hostname === "[::1]";
      return loopback && protocol === "http:" ? `http://${SANDBOX_HOST}${port ? `:${port}` : ""}` : "";
    },
    () => "",
  );
}

/* Semantic colour palette (src/lib/animation-colors.ts), shared by every sandbox and remembered for the app. */
const palettePref = createPref<PresetId>("wb.palette", DEFAULT_PRESET, (raw) => (isPresetId(raw) ? raw : DEFAULT_PRESET));

interface Run {
  key: string;
  src: string;
  title: string;
}

/**
 * Runs one sandbox at a time. Before the next page loads, the old one pauses itself and goes to about:blank, so its
 * animation loop, canvas and audio contexts are gone first; then a fresh frame is mounted. The bridge does this in the
 * sandbox: a frame emptied from out here would end the sandbox process, and starting a new one costs about 80 ms.
 */
function SandboxFrame({ run, frame, empty }: { run: Run | null; frame: RefObject<HTMLIFrameElement | null>; empty: string }) {
  const [shown, setShown] = useState<Run | null>(run);
  useEffect(() => {
    if (shown?.key === run?.key && shown?.src === run?.src) return;
    const swap = () => setShown(run);
    const el = frame.current;
    if (!shown || !el?.contentWindow) {
      const t = setTimeout(swap, 0);
      return () => clearTimeout(t);
    }
    el.addEventListener("load", swap, { once: true });
    el.contentWindow.postMessage({ __wbCtl: "unload" }, "*");
    // No answer (still loading, or stuck in a loop): empty the frame from here, and never wait longer than 300 ms.
    const force = setTimeout(() => el.contentWindow?.location.replace("about:blank"), 100);
    const giveUp = setTimeout(swap, 300);
    return () => {
      el.removeEventListener("load", swap);
      clearTimeout(force);
      clearTimeout(giveUp);
    };
  }, [run, shown, frame]);

  if (!shown) return <p className="p-6 text-sm text-slate-500">{empty}</p>;
  return (
    <iframe
      key={shown.key}
      ref={frame}
      data-run={shown.key}
      src={shown.src}
      title={shown.title}
      sandbox="allow-scripts allow-same-origin allow-forms allow-modals allow-pointer-lock"
      allow="fullscreen"
      className="absolute inset-0 h-full w-full border-0"
    />
  );
}

const typing = (t: EventTarget | null) => t instanceof HTMLElement && (t.isContentEditable || /^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName));
const tool = "inline-flex h-7 shrink-0 items-center justify-center gap-1 rounded-md border border-slate-300 bg-white px-1.5 text-xs font-medium text-slate-700 hover:bg-slate-100 disabled:opacity-40";
/** Button text that disappears when the bar gets narrow (the icon and its label stay). */
const wide = "hidden @6xl:inline";

export function SandboxRunner() {
  const { project, current, onEvent } = useProject();
  const origin = useSandboxOrigin();
  const { data, error } = useSandboxList(project, onEvent);
  const list = useMemo(() => data?.sandboxes ?? [], [data]);
  const categories = useMemo(() => data?.categories ?? [], [data]);
  const marks = usePref(marksPref(project));

  const [filterState, setFilterState] = useState<{ project: string | null; value: NavFilter }>({ project: null, value: ALL });
  const filter = filterState.project === project ? filterState.value : ALL;
  const steps = useMemo(() => applyFilter(list, filter, marks), [list, filter, marks]);

  const [chosen, setChosen] = useState<{ project: string | null; path: string } | null>(null);
  const selected = useMemo<SandboxItem | null>(() => {
    const want = chosen?.project === project ? chosen?.path : project ? localStorage.getItem(`wb.sandbox.${project}`) : null;
    return list.find((s) => s.path === want) ?? list[0] ?? null;
  }, [chosen, project, list]);

  const [frameKey, setFrameKey] = useState(0);
  const [reloads, setReloads] = useState(0);
  const [paused, setPaused] = useState(false);
  const [finder, setFinder] = useState<{ left: number } | null>(null);
  // Fullscreen is the runner's own mode (fixed overlay over the whole window), so it works even where the
  // host ignores the Fullscreen API (embedded panes, some Electron setups); native fullscreen is added on top
  // when the host allows it.
  const [full, setFull] = useState(false);
  const palette = usePref(palettePref);
  const zoom = usePref(zoomPref);
  const panel = usePref(panelPref);
  const [store] = useState(() => new TelemetryStore());

  const iframe = useRef<HTMLIFrameElement>(null);
  const root = useRef<HTMLDivElement>(null);
  const picker = useRef<HTMLButtonElement>(null);

  const runKey = `${project ?? ""}/${selected?.path ?? ""}#${frameKey}`;
  const run = useMemo<Run | null>(() => {
    if (!selected || !project) return null;
    const rel = selected.path.slice(SANDBOX_FOLDER.length + 1).split("/").map(encodeURIComponent).join("/");
    const wrap = selected.ext === ".js" || selected.ext === ".svg" ? "?wrap=1" : "";
    return { key: runKey, src: `${origin}/api/sandbox/${encodeURIComponent(project)}/${rel}${wrap}`, title: selected.name };
  }, [selected, project, origin, runKey]);

  const reload = useCallback(() => {
    setPaused(false);
    setFrameKey((k) => k + 1);
  }, []);
  const selectSandbox = useCallback(
    (path: string) => {
      if (!project) return;
      localStorage.setItem(`wb.sandbox.${project}`, path);
      setChosen({ project, path });
      setPaused(false);
    },
    [project],
  );

  // Prev / Next walk the serial order, within the filter picked in the finder. A sandbox outside that filter
  // steps to its nearest neighbour inside it.
  const [prev, next, position] = useMemo(() => {
    const at = steps.findIndex((s) => s.path === selected?.path);
    if (at >= 0) return [steps[at - 1], steps[at + 1], at + 1];
    const order = new Map(list.map((s, i) => [s.path, i]));
    const here = selected ? order.get(selected.path)! : -1;
    return [steps.findLast((s) => order.get(s.path)! < here), steps.find((s) => order.get(s.path)! > here), 0];
  }, [steps, selected, list]);

  const openFinder = useCallback(() => {
    const a = root.current?.getBoundingClientRect(), b = picker.current?.getBoundingClientRect();
    setFinder({ left: a && b ? Math.round(b.left - a.left) : 8 });
  }, []);
  const closeFinder = useCallback(() => {
    setFinder(null);
    picker.current?.focus();
  }, []);

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      const find = (e.ctrlKey || e.metaKey) && !e.altKey && !e.shiftKey && e.key.toLowerCase() === "k";
      if (!find && (e.key !== "/" || e.ctrlKey || e.metaKey || e.altKey || typing(e.target))) return;
      e.preventDefault();
      openFinder();
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [openFinder]);

  // Hot reload: any html/js/svg/css change in the selected sandbox's folder (shared assets included).
  useEffect(() => {
    if (!selected) return;
    const dir = dirOf(selected.path);
    return onEvent((e) => {
      if (e.path && e.kind !== "unlink" && e.path.startsWith(dir) && RELOAD_EXT.test(e.path)) {
        setReloads((n) => n + 1);
        reload();
      }
    });
  }, [selected, onEvent, reload]);

  useEffect(() => store.reset(), [store, runKey]);

  // Bridge messages from the current frame only; a frame that is being emptied is ignored.
  useEffect(() => {
    const onMsg = (e: MessageEvent) => {
      const el = iframe.current;
      if (!el || e.source !== el.contentWindow || el.dataset.run !== runKey) return;
      const m = e.data as BridgeMsg;
      if (!m || typeof m !== "object" || m.__wb !== 1) return;
      const post = (msg: object) => el.contentWindow?.postMessage(msg, "*");
      switch (m.type) {
        case "telemetry":
          store.push({ title: m.title, params: m.params, equations: m.equations, steps: m.steps, derivation: m.derivation });
          break;
        case "clock":
          setPaused(!!m.paused);
          break;
        case "ready":
          // A fresh page always runs. The runner owns the palette and the zoom: answer the start-up announcement.
          setPaused(false);
          post({ __wbCtl: "palette", id: palettePref.get() });
          post({ __wbCtl: "zoom", z: zoomPref.get() });
          break;
        case "palette":
          if (m.initial) post({ __wbCtl: "palette", id: palettePref.get() });
          else if (isPresetId(m.id) && m.id !== palettePref.get()) palettePref.set(m.id);
          break;
        case "legend":
          if (Array.isArray(m.roles)) store.setRoles(m.roles);
          break;
        case "escape":
          if (!document.fullscreenElement) setFull(false);
          break;
        case "find":
          openFinder();
          break;
        case "error":
          store.addError(`${m.message}${m.file ? ` (${m.file}${m.line ? `:${m.line}:${m.col}` : ""})` : ""}`);
      }
    };
    window.addEventListener("message", onMsg);
    return () => window.removeEventListener("message", onMsg);
  }, [runKey, store, openFinder]);

  const send = useCallback((msg: object) => iframe.current?.contentWindow?.postMessage(msg, "*"), []);
  // Zoom or palette picked in the bar → the running sandbox.
  useEffect(() => send({ __wbCtl: "zoom", z: zoom }), [zoom, send]);
  useEffect(() => send({ __wbCtl: "palette", id: palette }), [palette, send]);
  const highlight = useCallback((role: RoleKey | null) => send({ __wbCtl: "highlight", role }), [send]);

  const toggleFull = useCallback(() => {
    if (full) {
      setFull(false);
      if (document.fullscreenElement) void document.exitFullscreen().catch(() => {});
    } else {
      setFull(true);
      root.current?.requestFullscreen?.().catch(() => {});
    }
  }, [full]);
  useEffect(() => {
    if (!full) return;
    let native = false;
    const onChange = () => {
      if (document.fullscreenElement === root.current) native = true;
      else if (native) setFull(false); // left native fullscreen (Esc / F11) -> leave the overlay too
    };
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape" && !e.defaultPrevented && !document.fullscreenElement) setFull(false);
    };
    document.addEventListener("fullscreenchange", onChange);
    window.addEventListener("keydown", onKey);
    return () => {
      document.removeEventListener("fullscreenchange", onChange);
      window.removeEventListener("keydown", onKey);
    };
  }, [full]);

  if (error) return <p className="p-5 text-sm text-red-600">{error}</p>;
  const scope = filterLabel(filter);

  return (
    <div ref={root} style={{ "--panel": `${panel}px` } as React.CSSProperties} className={cn("runner flex flex-col bg-slate-100", full ? "fixed inset-0 z-50 h-screen w-screen" : "relative h-full")}>
      {/* The single 40 px bar: breadcrumb · navigator · palette, zoom, playback */}
      <div role="toolbar" aria-label="Sandbox controls" className="@container h-10 shrink-0 border-b border-slate-200 bg-white">
        <div className="flex h-full min-w-0 items-center gap-1.5 px-2">
          <nav aria-label="Breadcrumb" className="hidden min-w-0 shrink items-center gap-1 text-xs text-slate-500 @3xl:flex @3xl:max-w-44 @7xl:max-w-80">
            <span className="truncate font-semibold text-slate-700" title={`Research & Publication for ECE › ${project ?? "—"} › Live Sandbox Runner`}>
              {project?.replace(/_/g, " ") ?? "—"}
            </span>
            {current?.status === "completed" && <span className="shrink-0 rounded-full bg-slate-100 px-1.5 text-[11px] font-medium text-slate-600">Completed</span>}
            <ChevronRight className="h-3.5 w-3.5 shrink-0" aria-hidden />
          </nav>
          <button type="button" className={tool} disabled={!prev} onClick={() => prev && selectSandbox(prev.path)} aria-label="Previous sandbox" title={prev ? `Previous: ${prev.title ?? prev.name}` : "First sandbox"}>
            <ChevronLeft className="h-4 w-4" />
            <span className={wide}>Prev</span>
          </button>
          <button
            ref={picker}
            type="button"
            onClick={() => (finder ? closeFinder() : openFinder())}
            aria-haspopup="dialog"
            aria-expanded={!!finder}
            aria-label={selected ? `Find a sandbox. Current: ${selected.title ?? selected.name}` : "Find a sandbox"}
            title="Find a sandbox (Ctrl+K or /)"
            className="flex h-7 min-w-0 max-w-xl flex-1 items-center gap-2 rounded-md border border-slate-300 bg-slate-50 px-2 text-left text-[13px] hover:border-slate-400 hover:bg-white"
          >
            {selected?.serial && <span className="shrink-0 font-mono text-xs font-bold tabular-nums text-indigo-700">{selected.serial}</span>}
            <span className="min-w-0 flex-1 truncate font-semibold text-slate-900">{selected ? plainTitle(selected) : data ? `No sandboxes in ${SANDBOX_FOLDER}` : "Loading…"}</span>
            {scope && <span className="hidden max-w-32 shrink-0 truncate rounded-full bg-indigo-100 px-2 text-[11px] font-medium leading-5 text-indigo-800 @2xl:inline">{scope}</span>}
            {steps.length > 0 && (
              <span className="hidden shrink-0 font-mono text-[11px] tabular-nums text-slate-500 @xl:inline">
                {position || "–"}/{steps.length}
              </span>
            )}
            <ChevronDown className="h-3.5 w-3.5 shrink-0 text-slate-500" aria-hidden />
          </button>
          <button type="button" className={tool} disabled={!next} onClick={() => next && selectSandbox(next.path)} aria-label="Next sandbox" title={next ? `Next: ${next.title ?? next.name}` : "Last sandbox"}>
            <span className={wide}>Next</span>
            <ChevronRight className="h-4 w-4" />
          </button>
          {project && selected && (
            <span className="hidden shrink-0 items-center @lg:flex">
              <MarkButton project={project} item={selected} kind="fav" className="h-7 w-6" />
              <MarkButton project={project} item={selected} kind="done" className="h-7 w-6" />
            </span>
          )}
          <LiveBadge compact reloads={reloads} className="ml-auto" />
          <label className={cn(tool, "relative hidden cursor-pointer @xl:inline-flex")} title={`Colour palette: ${PRESETS[palette].label}`}>
            <Palette className="h-3.5 w-3.5" aria-hidden />
            <select
              aria-label="Colour palette"
              value={palette}
              onChange={(e) => isPresetId(e.target.value) && palettePref.set(e.target.value)}
              className="absolute inset-0 w-full cursor-pointer opacity-0 @7xl:static @7xl:w-auto @7xl:bg-transparent @7xl:opacity-100"
            >
              {PRESET_IDS.map((id) => (
                <option key={id} value={id}>
                  {PRESETS[id].label}
                </option>
              ))}
            </select>
          </label>
          <div className="hidden shrink-0 items-center @lg:inline-flex" role="group" aria-label="Zoom the simulation">
            <button type="button" className={cn(tool, "rounded-r-none")} disabled={!selected || zoom <= ZOOMS[0]} onClick={() => zoomPref.set(stepZoom(zoom, -1))} aria-label="Zoom out" title="Zoom out">
              <ZoomOut className="h-3.5 w-3.5" />
            </button>
            <button type="button" className={cn(tool, "-ml-px w-11 rounded-none px-0 tabular-nums")} disabled={!selected} onClick={() => zoomPref.set(1)} title="Reset zoom to 100%">
              {Math.round(zoom * 100)}%
            </button>
            <button type="button" className={cn(tool, "-ml-px rounded-l-none")} disabled={!selected || zoom >= ZOOMS[ZOOMS.length - 1]} onClick={() => zoomPref.set(stepZoom(zoom, 1))} aria-label="Zoom in" title="Zoom in">
              <ZoomIn className="h-3.5 w-3.5" />
            </button>
          </div>
          <button type="button" className={cn(tool, "@6xl:w-20")} disabled={!selected} onClick={() => send({ __wbCtl: paused ? "play" : "pause" })} aria-label={paused ? "Resume" : "Pause"} title={paused ? "Resume" : "Pause"}>
            {paused ? <Play className="h-3.5 w-3.5" /> : <Pause className="h-3.5 w-3.5" />}
            <span className={wide}>{paused ? "Resume" : "Pause"}</span>
          </button>
          <button type="button" className={tool} disabled={!selected} onClick={reload} aria-label="Reset" title="Reset (reload the sandbox)">
            <RotateCcw className="h-3.5 w-3.5" />
            <span className={wide}>Reset</span>
          </button>
          <button type="button" className={tool} disabled={!selected} onClick={toggleFull} aria-pressed={full} aria-label={full ? "Exit fullscreen" : "Fullscreen"} title={full ? "Exit fullscreen (Esc)" : "Fullscreen"}>
            {full ? <Shrink className="h-3.5 w-3.5" /> : <Expand className="h-3.5 w-3.5" />}
            <span className={wide}>{full ? "Exit" : "Fullscreen"}</span>
          </button>
        </div>
      </div>

      {finder && project && (
        <SandboxNavigator
          project={project}
          list={list}
          categories={categories}
          selected={selected}
          filter={filter}
          onFilter={(value) => setFilterState({ project, value })}
          onPick={(path) => {
            selectSandbox(path);
            closeFinder();
          }}
          onClose={closeFinder}
          left={finder.left}
        />
      )}

      {/* Sandbox right, math panel left on wide screens; stacked (sandbox first) on narrow ones */}
      <div className="flex min-h-0 flex-1 flex-col gap-1.5 p-1.5 lg:flex-row-reverse lg:gap-0">
        <div className="relative min-h-0 flex-[72] overflow-hidden rounded-lg border border-slate-200 bg-white lg:min-w-0 lg:flex-1">
          <SandboxFrame run={run} frame={iframe} empty={!data ? "" : data.exists ? "Pick a sandbox (.html, .js or .svg) to run it here." : `This project has no ${SANDBOX_FOLDER} folder yet.`} />
        </div>
        <SplitDivider className="hidden lg:flex" />
        <div className="min-h-0 min-w-0 flex-[28] lg:w-(--panel) lg:max-w-[50%] lg:flex-none">
          <MathPanel store={store} runKey={runKey} project={project} selected={selected} palette={palette} onHighlight={highlight} />
        </div>
      </div>
    </div>
  );
}
