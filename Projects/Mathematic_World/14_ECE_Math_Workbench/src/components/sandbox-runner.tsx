"use client";

import { LiveBadge } from "@/components/header";
import { Equation, extractEquations, MathText } from "@/components/math";
import { useProject } from "@/components/project-provider";
import { DEFAULT_PRESET, isPresetId, PRESET_IDS, PRESETS, ROLE_META, type PresetId, type RoleKey } from "@/lib/animation-colors";
import { useJson } from "@/lib/client";
import { SANDBOX_HOST } from "@/lib/sandbox-origin";
import type { SandboxTelemetry } from "@/lib/types";
import { cn } from "@/lib/utils";
import { SANDBOX_FOLDER } from "@/lib/views";
import { AlertTriangle, Expand, Palette, Pause, Play, RotateCcw, Shrink, Sigma, ZoomIn, ZoomOut } from "lucide-react";
import { useCallback, useEffect, useMemo, useRef, useState, useSyncExternalStore } from "react";

interface SandboxItem {
  path: string;
  name: string;
  sub: string;
  ext: string;
  mtime: number;
}

interface BridgeMsg extends SandboxTelemetry {
  __wb?: number;
  type?: "ready" | "error" | "clock" | "telemetry" | "escape" | "palette" | "legend" | "zoom";
  z?: number;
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

const dirOf = (p: string) => p.slice(0, p.lastIndexOf("/") + 1);

/* Semantic colour palette (src/lib/animation-colors.ts), shared by every sandbox and remembered per app. */
const PAL_KEY = "wb.palette";
const palSubs = new Set<() => void>();
function usePalette(): PresetId {
  return useSyncExternalStore(
    (cb) => {
      palSubs.add(cb);
      return () => palSubs.delete(cb);
    },
    () => {
      const v = localStorage.getItem(PAL_KEY);
      return isPresetId(v) ? v : DEFAULT_PRESET;
    },
    () => DEFAULT_PRESET,
  );
}
function setPalette(id: PresetId) {
  localStorage.setItem(PAL_KEY, id);
  palSubs.forEach((f) => f());
}
/* Simulation zoom (CSS zoom inside the sandbox page), remembered for the app. */
const ZOOM_KEY = "wb.zoom";
const ZOOMS = [0.5, 0.67, 0.8, 0.9, 1, 1.1, 1.25, 1.5, 1.75, 2, 2.5];
const zoomSubs = new Set<() => void>();
function useZoom(): number {
  return useSyncExternalStore(
    (cb) => {
      zoomSubs.add(cb);
      return () => zoomSubs.delete(cb);
    },
    () => {
      const v = Number(localStorage.getItem(ZOOM_KEY));
      return ZOOMS.includes(v) ? v : 1;
    },
    () => 1,
  );
}
function setZoom(z: number) {
  localStorage.setItem(ZOOM_KEY, String(z));
  zoomSubs.forEach((f) => f());
}
const stepZoom = (z: number, dir: 1 | -1) => {
  const i = ZOOMS.indexOf(z);
  return ZOOMS[Math.min(ZOOMS.length - 1, Math.max(0, (i < 0 ? ZOOMS.indexOf(1) : i) + dir))];
};

const swatch = (palette: PresetId, k: RoleKey) => {
  const r = PRESETS[palette].roles, m = ROLE_META[k];
  if (m.gradient) return `linear-gradient(90deg, ${r[k]}, ${r[m.gradient]})`;
  return m.dashed ? `repeating-linear-gradient(90deg, ${r[k]} 0 5px, transparent 5px 8px)` : r[k];
};

export function SandboxRunner() {
  const { project, onEvent } = useProject();
  const origin = useSandboxOrigin();
  const { data, error } = useJson<{ sandboxes: SandboxItem[]; exists: boolean }>(project ? `/api/sandboxes?project=${encodeURIComponent(project)}` : null);
  const list = useMemo(() => data?.sandboxes ?? [], [data]);

  const [chosen, setChosen] = useState<{ project: string | null; path: string } | null>(null);
  const selected = useMemo(() => {
    const want = chosen?.project === project ? chosen?.path : project ? localStorage.getItem(`wb.sandbox.${project}`) : null;
    return list.find((s) => s.path === want) ?? list[0] ?? null;
  }, [chosen, project, list]);

  const [frameKey, setFrameKey] = useState(0);
  const [reloads, setReloads] = useState(0);
  const [paused, setPaused] = useState(false);
  const [telemetry, setTelemetry] = useState<{ key: string; t: SandboxTelemetry | null; errors: string[] }>({ key: "", t: null, errors: [] });
  const iframe = useRef<HTMLIFrameElement>(null);
  const root = useRef<HTMLDivElement>(null);
  // Fullscreen is the runner's own mode (fixed overlay over the whole window), so it works even where the
  // host ignores the Fullscreen API (embedded panes, some Electron setups); native fullscreen is added on top
  // when the host allows it.
  const [full, setFull] = useState(false);
  const palette = usePalette();
  const zoom = useZoom();
  const [legend, setLegend] = useState<{ key: string; roles: RoleKey[] }>({ key: "", roles: [] });
  const [pinned, setPinned] = useState<RoleKey | null>(null);

  const runKey = `${selected?.path ?? ""}#${frameKey}`;
  const live = telemetry.key === runKey ? telemetry : { key: runKey, t: null, errors: [] as string[] };

  const reload = useCallback(() => {
    setPaused(false);
    setFrameKey((k) => k + 1);
  }, []);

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

  // Bridge messages from the current frame only.
  useEffect(() => {
    const onMsg = (e: MessageEvent) => {
      if (!iframe.current || e.source !== iframe.current.contentWindow) return;
      const m = e.data as BridgeMsg;
      if (!m || typeof m !== "object" || m.__wb !== 1) return;
      if (m.type === "clock") setPaused(!!m.paused);
      // The runner owns the palette: answer the sandbox's start-up announcement, adopt a change made inside it.
      if (m.type === "ready" || (m.type === "palette" && m.initial)) iframe.current.contentWindow?.postMessage({ __wbCtl: "palette", id: palette }, "*");
      if (m.type === "ready") iframe.current.contentWindow?.postMessage({ __wbCtl: "zoom", z: zoom }, "*");
      if (m.type === "palette" && !m.initial && isPresetId(m.id) && m.id !== palette) setPalette(m.id);
      if (m.type === "legend" && Array.isArray(m.roles)) setLegend({ key: runKey, roles: m.roles.filter((r): r is RoleKey => r in ROLE_META && ROLE_META[r as RoleKey].legend) });
      if (m.type === "escape" && !document.fullscreenElement) setFull(false);
      if (m.type === "telemetry")
        setTelemetry((cur) => {
          const base = cur.key === runKey ? cur : { key: runKey, t: null, errors: [] };
          return { ...base, t: { title: m.title, params: m.params, equations: m.equations, steps: m.steps, derivation: m.derivation } };
        });
      if (m.type === "error") {
        const where = m.file ? ` (${m.file}${m.line ? `:${m.line}:${m.col}` : ""})` : "";
        setTelemetry((cur) => {
          const base = cur.key === runKey ? cur : { key: runKey, t: null, errors: [] };
          return { ...base, errors: [...base.errors, `${m.message}${where}`].slice(-8) };
        });
      }
    };
    window.addEventListener("message", onMsg);
    return () => window.removeEventListener("message", onMsg);
  }, [runKey, palette, zoom]);

  // Zoom picked in the toolbar → the running sandbox.
  useEffect(() => {
    iframe.current?.contentWindow?.postMessage({ __wbCtl: "zoom", z: zoom }, "*");
  }, [zoom, runKey]);

  // Palette picked in the toolbar → the running sandbox.
  useEffect(() => {
    iframe.current?.contentWindow?.postMessage({ __wbCtl: "palette", id: palette }, "*");
  }, [palette, runKey]);

  const highlight = (role: RoleKey | null) => iframe.current?.contentWindow?.postMessage({ __wbCtl: "highlight", role }, "*");
  const liveRoles = legend.key === runKey ? legend.roles : [];

  const src = useMemo(() => {
    if (!selected || !project) return null;
    const rel = selected.path.slice(SANDBOX_FOLDER.length + 1).split("/").map(encodeURIComponent).join("/");
    const wrap = selected.ext === ".js" || selected.ext === ".svg" ? "?wrap=1" : "";
    return `${origin}/api/sandbox/${encodeURIComponent(project)}/${rel}${wrap}`;
  }, [selected, project, origin]);

  // Fallback equations: read the sandbox source when it sends no telemetry.
  const { data: source } = useJson<{ text: string }>(
    selected && project && !live.t && (selected.ext === ".html" || selected.ext === ".htm")
      ? `/api/file?project=${encodeURIComponent(project)}&path=${encodeURIComponent(selected.path)}`
      : null,
    frameKey,
  );
  const fallbackEq = useMemo(() => (source ? extractEquations(source.text) : []), [source]);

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
      if (e.key === "Escape" && !document.fullscreenElement) setFull(false);
    };
    document.addEventListener("fullscreenchange", onChange);
    window.addEventListener("keydown", onKey);
    return () => {
      document.removeEventListener("fullscreenchange", onChange);
      window.removeEventListener("keydown", onKey);
    };
  }, [full]);

  const send = (ctl: "pause" | "play") => iframe.current?.contentWindow?.postMessage({ __wbCtl: ctl }, "*");
  const toolBtn = "inline-flex h-8 items-center gap-1.5 rounded-md border border-slate-300 bg-white px-2.5 text-xs font-medium text-slate-700 hover:bg-slate-50 disabled:opacity-40";

  if (error) return <p className="text-sm text-red-600">{error}</p>;

  return (
    <div
      ref={root}
      className={cn("flex flex-col gap-3 lg:flex-row-reverse", full ? "fixed inset-0 z-50 h-screen w-screen bg-slate-100 p-3" : "h-full min-h-[560px]")}
    >
      {/* Simulation: right side on wide screens (top on narrow ones) */}
      <div className="flex min-h-0 flex-[72] flex-col overflow-hidden rounded-xl border border-slate-200 bg-white lg:min-w-0 lg:flex-[64]">
        <div className="flex flex-wrap items-center gap-2 border-b border-slate-200 px-3 py-2">
          <select
            aria-label="Sandbox"
            value={selected?.path ?? ""}
            onChange={(e) => {
              if (!project) return;
              localStorage.setItem(`wb.sandbox.${project}`, e.target.value);
              setChosen({ project, path: e.target.value });
              setPaused(false);
            }}
            className="h-8 min-w-[16rem] max-w-full flex-1 rounded-md border border-slate-300 bg-white px-2 text-sm sm:flex-none"
          >
            {list.length === 0 && <option value="">No sandboxes in {SANDBOX_FOLDER}</option>}
            {list.map((s) => (
              <option key={s.path} value={s.path}>
                {s.path.slice(SANDBOX_FOLDER.length + 1)}
              </option>
            ))}
          </select>
          <LiveBadge />
          {reloads > 0 && <span className="text-[11px] text-slate-500">auto-reloaded ×{reloads}</span>}
          <div className="ml-auto flex items-center gap-1.5">
            <label className={cn(toolBtn, "cursor-pointer pr-1")} title="Semantic colour palette for every sandbox">
              <Palette className="h-3.5 w-3.5" />
              <select
                aria-label="Colour palette"
                value={palette}
                onChange={(e) => isPresetId(e.target.value) && setPalette(e.target.value)}
                className="h-7 cursor-pointer bg-transparent text-xs font-medium outline-none"
              >
                {PRESET_IDS.map((id) => (
                  <option key={id} value={id}>
                    {PRESETS[id].label}
                  </option>
                ))}
              </select>
            </label>
            <div className="inline-flex items-center" role="group" aria-label="Zoom the simulation">
              <button className={cn(toolBtn, "rounded-r-none px-2")} disabled={!selected || zoom <= ZOOMS[0]} onClick={() => setZoom(stepZoom(zoom, -1))} title="Zoom out">
                <ZoomOut className="h-3.5 w-3.5" />
              </button>
              <button className={cn(toolBtn, "-ml-px w-14 justify-center rounded-none px-1 tabular-nums")} disabled={!selected} onClick={() => setZoom(1)} title="Reset zoom to 100%">
                {Math.round(zoom * 100)}%
              </button>
              <button
                className={cn(toolBtn, "-ml-px rounded-l-none px-2")}
                disabled={!selected || zoom >= ZOOMS[ZOOMS.length - 1]}
                onClick={() => setZoom(stepZoom(zoom, 1))}
                title="Zoom in"
              >
                <ZoomIn className="h-3.5 w-3.5" />
              </button>
            </div>
            <button className={toolBtn} disabled={!selected} onClick={() => send(paused ? "play" : "pause")}>
              {paused ? <Play className="h-3.5 w-3.5" /> : <Pause className="h-3.5 w-3.5" />}
              {paused ? "Resume" : "Pause"}
            </button>
            <button className={toolBtn} disabled={!selected} onClick={reload}>
              <RotateCcw className="h-3.5 w-3.5" /> Reset
            </button>
            <button className={toolBtn} disabled={!selected} onClick={toggleFull} aria-pressed={full} title={full ? "Exit fullscreen (Esc)" : "Fullscreen"}>
              {full ? <Shrink className="h-3.5 w-3.5" /> : <Expand className="h-3.5 w-3.5" />}
              {full ? "Exit fullscreen" : "Fullscreen"}
            </button>
          </div>
        </div>
        <div className="relative min-h-0 flex-1 bg-white">
          {src ? (
            <iframe
              key={runKey}
              ref={iframe}
              src={src}
              title={selected?.name ?? "sandbox"}
              sandbox="allow-scripts allow-same-origin allow-forms allow-modals allow-pointer-lock"
              allow="fullscreen"
              className="absolute inset-0 h-full w-full border-0"
            />
          ) : (
            <p className="p-6 text-sm text-slate-500">
              {data && !data.exists ? `This project has no ${SANDBOX_FOLDER} folder yet.` : "Pick a sandbox (.html, .js or .svg) to run it here."}
            </p>
          )}
        </div>
      </div>

      {/* Telemetry: left side on wide screens (below on narrow ones) */}
      <section
        className="min-h-0 flex-[28] overflow-y-auto rounded-xl border border-slate-200 bg-white p-4 lg:min-w-0 lg:flex-[36]"
        aria-label="Equations, parameters and steps"
      >
        <div className="mb-2 flex items-center gap-2">
          <Sigma className="h-4 w-4 text-indigo-500" />
          <h2 className="text-sm font-semibold text-slate-800">{live.t?.title ?? selected?.name ?? "Math panel"}</h2>
          <span
            className={cn(
              "ml-auto inline-flex items-center gap-1.5 rounded-full px-2 py-0.5 text-[11px] font-medium",
              live.t ? "bg-emerald-50 text-emerald-700" : "bg-slate-100 text-slate-500",
            )}
          >
            {live.t && <span className="h-1.5 w-1.5 animate-pulse rounded-full bg-emerald-500" aria-hidden />}
            {live.t ? "telemetry active" : "no telemetry"}
          </span>
        </div>
        {liveRoles.length > 0 && (
          <div className="mb-3 flex flex-wrap items-center gap-1.5" role="group" aria-label="Colour key">
            <span className="text-[11px] font-semibold uppercase tracking-widest text-slate-500">Colour key</span>
            {liveRoles.map((k) => (
              <button
                key={k}
                type="button"
                aria-pressed={pinned === k}
                title={`${ROLE_META[k].label} — hover to highlight in the sandbox, click to pin`}
                onMouseEnter={() => highlight(k)}
                onMouseLeave={() => highlight(pinned)}
                onClick={() => {
                  const next = pinned === k ? null : k;
                  setPinned(next);
                  highlight(next);
                }}
                className={cn(
                  "inline-flex items-center gap-1.5 rounded-full border px-2 py-0.5 text-[11px] font-medium text-slate-700",
                  pinned === k ? "border-slate-700 bg-slate-100" : "border-slate-300 bg-white hover:border-slate-500",
                )}
              >
                <span className="inline-block h-2 w-4 rounded" style={{ background: swatch(palette, k) }} />
                {ROLE_META[k].label}
                {ROLE_META[k].symbol && <span className="text-slate-500">{ROLE_META[k].symbol}</span>}
              </button>
            ))}
          </div>
        )}
        {live.errors.length > 0 && (
          <ul className="mb-3 space-y-1 rounded-lg border border-red-200 bg-red-50 p-2 text-xs text-red-700">
            {live.errors.map((e, i) => (
              <li key={i} className="flex gap-1.5">
                <AlertTriangle className="mt-0.5 h-3.5 w-3.5 shrink-0" /> {e}
              </li>
            ))}
          </ul>
        )}
        {live.t ? (
          <div className="grid grid-cols-[minmax(0,1fr)] gap-5 [&>*]:min-w-0">
            <div>
              <p className="mb-1 text-[11px] font-semibold uppercase tracking-widest text-slate-500">Parameters</p>
              {live.t.params && Object.keys(live.t.params).length ? (
                <table className="w-full text-sm">
                  <tbody>
                    {Object.entries(live.t.params).map(([k, v]) => (
                      <tr key={k} className="border-b border-slate-100 last:border-0">
                        <td className="py-1 pr-3 font-mono text-slate-600">{k}</td>
                        <td className="py-1 text-right font-mono tabular-nums text-slate-900">{typeof v === "number" ? +v.toPrecision(6) : String(v)}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              ) : (
                <p className="text-xs text-slate-400">—</p>
              )}
            </div>
            <div>
              <p className="mb-1 text-[11px] font-semibold uppercase tracking-widest text-slate-500">Equations</p>
              {live.t.equations?.length ? (
                <div className="overflow-x-auto">
                  {live.t.equations.map((q, i) => (
                    <Equation key={i} tex={q} />
                  ))}
                </div>
              ) : (
                <p className="text-xs text-slate-400">—</p>
              )}
            </div>
            <div>
              <p className="mb-1 text-[11px] font-semibold uppercase tracking-widest text-slate-500">Step by step</p>
              {live.t.steps?.length ? (
                <ol className="list-decimal space-y-1 pl-5 text-sm text-slate-800">
                  {live.t.steps.map((s, i) => (
                    <li key={i}>
                      <MathText text={s} />
                    </li>
                  ))}
                </ol>
              ) : (
                <p className="text-xs text-slate-400">—</p>
              )}
            </div>
            {live.t.derivation?.length ? (
              <div>
                <p className="mb-1 text-[11px] font-semibold uppercase tracking-widest text-slate-500">Derived equations, every step</p>
                <ol className="list-decimal space-y-1 pl-5 text-sm text-slate-800">
                  {live.t.derivation.map((s, i) => (
                    <li key={i}>
                      <MathText text={s} />
                    </li>
                  ))}
                </ol>
              </div>
            ) : null}
          </div>
        ) : fallbackEq.length ? (
          <>
            <p className="mb-1 text-xs text-slate-500">This sandbox sends no live values; equations found in its source:</p>
            <div className="grid gap-x-6 md:grid-cols-2">
              {fallbackEq.map((q, i) => (
                <Equation key={i} tex={q} />
              ))}
            </div>
          </>
        ) : (
          <p className="text-sm text-slate-500">
            {selected ? (
              <>
                This sandbox doesn&apos;t report telemetry. Add <code className="rounded bg-slate-100 px-1 text-xs">wb.report({"{ params, equations, steps }"})</code> to stream
                live values here (see docs/SANDBOX_API.md).
              </>
            ) : (
              "Equations, live parameters and step-by-step calculations appear here."
            )}
          </p>
        )}
      </section>
    </div>
  );
}
