"use client";

import { CopyPromptButton } from "@/components/dashboard/topic-dialog";
import { useWorkspace } from "@/components/dashboard/workspace-provider";
import { useSimTelemetry } from "@/components/workbench/sim-telemetry";
import { Badge, Button } from "@/components/ui";
import { axisTick, chartColors, tooltipProps } from "@/lib/chart-theme";
import { native } from "@/lib/client";
import { SANDBOX_HOST } from "@/lib/sandbox-origin";
import { findSim, SIMS } from "@/lib/sims/registry";
import { cn } from "@/lib/utils";
import type { SandboxInfo, SandboxMessage } from "@/types/sandbox";
import {
  AlertTriangle,
  Columns2,
  ExternalLink,
  Maximize2,
  Pause,
  Play,
  RotateCcw,
  Rows2,
  SkipForward,
  SquareSplitHorizontal,
  X,
} from "lucide-react";
import { Component, useCallback, useEffect, useMemo, useRef, useState, useSyncExternalStore, type ReactNode } from "react";
import { CartesianGrid, Line, LineChart, ResponsiveContainer, Tooltip, XAxis, YAxis } from "recharts";
import { toast } from "sonner";

export type Selection = { kind: "html"; path: string } | { kind: "sim"; id: string };
type Split = "off" | "side" | "bottom";
type PaneTab = "prompt" | "source" | "params" | "telemetry" | "console";
interface RunError {
  id: number;
  message: string;
  where?: string;
  stack?: string;
  kind: "error" | "blocked";
}

const SPEEDS = [0.5, 1, 2] as const;
const HOT_EXT = /\.(html?|js|mjs|css|json|svg|png|jpe?g|gif|webp|glb|gltf|wasm)$/i;
const encodePath = (p: string) => p.split("/").map(encodeURIComponent).join("/");
const noSubscribe = () => () => {};
/** Absolute URL of a sandbox on the sandbox origin ("" during server render). */
function useSandboxUrl(): (p: string) => string {
  const origin = useSyncExternalStore(noSubscribe, () => `${location.protocol}//${SANDBOX_HOST}${location.port ? `:${location.port}` : ""}`, () => "");
  return useCallback((p: string) => (origin ? `${origin}/api/sandbox/${encodePath(p)}` : ""), [origin]);
}
const dirOf = (p: string) => p.slice(0, p.lastIndexOf("/") + 1);

/** Keeps a crashing React sim from taking the dashboard down. */
class SimBoundary extends Component<{ children: ReactNode; onError: (e: Error) => void; resetKey: string }, { error: Error | null }> {
  state = { error: null as Error | null };
  static getDerivedStateFromError(error: Error) {
    return { error };
  }
  componentDidCatch(error: Error) {
    this.props.onError(error);
  }
  componentDidUpdate(prev: { resetKey: string }) {
    if (prev.resetKey !== this.props.resetKey && this.state.error) this.setState({ error: null });
  }
  render() {
    if (this.state.error) return <p className="p-6 text-sm text-destructive">The simulation stopped: {this.state.error.message}. Press Reset to try again.</p>;
    return this.props.children;
  }
}

function useSandboxList() {
  const { index } = useWorkspace();
  const stamp = index?.generatedAt ?? 0;
  const [list, setList] = useState<SandboxInfo[]>([]);
  useEffect(() => {
    let cancelled = false;
    fetch("/api/sandboxes", { cache: "no-store" })
      .then((r) => r.json())
      .then((j: { sandboxes: SandboxInfo[] }) => !cancelled && setList(j.sandboxes))
      .catch(() => {});
    return () => {
      cancelled = true;
    };
  }, [stamp]);
  return list;
}

function TelemetryChart() {
  const { history, telemetry } = useSimTelemetry();
  const keys = Object.keys(telemetry?.values ?? {}).slice(0, 4);
  const palette = [chartColors.primary, chartColors.warning, chartColors.success, chartColors.violet];
  if (!telemetry || history.length < 2) return <p className="text-xs text-muted-foreground">No telemetry yet. React sims report automatically; HTML sandboxes can call <code>wbTelemetry({"{"} name: value {"}"}, {"{"} label, ok {"}"})</code>.</p>;
  const t0 = history[0].ts;
  const data = history.map((h) => ({ ...h, t: (h.ts - t0) / 1000 }));
  return (
    <div className="space-y-2">
      {telemetry.truth && <Badge variant={telemetry.truth.ok ? "success" : "warning"}>{telemetry.truth.label} · {telemetry.truth.ok ? "true" : "false"}</Badge>}
      <div className="h-56" role="img" aria-label="Live telemetry plot">
        <ResponsiveContainer width="100%" height="100%">
          <LineChart data={data} margin={{ left: -12, right: 8, top: 8 }}>
            <CartesianGrid stroke="var(--border)" strokeDasharray="3 3" />
            <XAxis dataKey="t" type="number" domain={["dataMin", "dataMax"]} tick={axisTick} tickFormatter={(v: number) => `${v.toFixed(0)}s`} />
            <YAxis tick={axisTick} axisLine={false} tickLine={false} />
            <Tooltip {...tooltipProps} />
            {keys.map((k, i) => <Line key={k} dataKey={k} stroke={palette[i]} dot={false} strokeWidth={1.5} isAnimationActive={false} />)}
          </LineChart>
        </ResponsiveContainer>
      </div>
    </div>
  );
}

export function SandboxRunner({ initial, compact = false }: { initial: Selection | null; compact?: boolean }) {
  const list = useSandboxList();
  const { index, events, connected } = useWorkspace();
  const { publish, clear, telemetry } = useSimTelemetry();
  const [sel, setSel] = useState<Selection | null>(initial);
  const [reloadKey, setReloadKey] = useState(0);
  const [playing, setPlaying] = useState(true);
  const [speed, setSpeed] = useState<(typeof SPEEDS)[number]>(1);
  const [split, setSplit] = useState<Split>(compact ? "off" : "side");
  const [tab, setTab] = useState<PaneTab>("prompt");
  const [errors, setErrors] = useState<RunError[]>([]);
  const [logs, setLogs] = useState<{ level: string; text: string }[]>([]);
  const [ready, setReady] = useState(false);
  const [source, setSource] = useState<{ path: string; text: string } | null>(null);
  const [simTime, setSimTime] = useState(0);
  const [simParams, setSimParams] = useState<Record<string, unknown> | null>(null);
  const frame = useRef<HTMLIFrameElement>(null);
  const sandboxUrl = useSandboxUrl();
  const shell = useRef<HTMLDivElement>(null);
  const lastEvent = useRef<string | null>(events[0]?.id ?? null);
  const lastPublish = useRef(0);
  const errSeq = useRef(0);

  // default selection: the 1.2 sim
  useEffect(() => {
    if (sel) return;
    const t = setTimeout(() => setSel({ kind: "sim", id: SIMS[0].id }), 0);
    return () => clearTimeout(t);
  }, [sel]);

  const selKey = sel ? (sel.kind === "html" ? `html:${sel.path}` : `sim:${sel.id}`) : "";
  const sim = sel?.kind === "sim" ? findSim(sel.id) : null;
  const html = useMemo<SandboxInfo | null>(
    () => (sel?.kind === "html" ? list.find((s) => s.path === sel.path) ?? { path: sel.path, name: sel.path.split("/").pop() ?? sel.path, project: "", mtime: 0, size: 0 } : null),
    [sel, list],
  );
  const lessonKey = sim?.key ?? html?.key;
  const topic = useMemo(() => index?.topics.find((t) => lessonKey && t.key === lessonKey) ?? null, [index, lessonKey]);
  const params = simParams ?? (sim?.defaults as Record<string, unknown> | undefined) ?? null;

  // a new selection starts clean
  useEffect(() => {
    const t = setTimeout(() => {
      setErrors([]);
      setLogs([]);
      setReady(false);
      setSimTime(0);
      setSimParams(null);
      setPlaying(true);
      setSpeed(1);
      clear();
    }, 0);
    return () => clearTimeout(t);
  }, [selKey, clear]);
  useEffect(() => () => clear(), [clear]);

  const pushError = useCallback((e: Omit<RunError, "id">) => {
    setErrors((prev) => (prev.some((p) => p.message === e.message && p.where === e.where) ? prev : [...prev, { ...e, id: ++errSeq.current }].slice(-6)));
  }, []);

  // Throttled, but the latest sample always lands (trailing publish).
  const latest = useRef<{ values: Record<string, number>; truth?: { label: string; ok: boolean } } | null>(null);
  const trailing = useRef<ReturnType<typeof setTimeout> | null>(null);
  const srcName = sim?.title ?? html?.name ?? "sandbox";
  const flush = useCallback(() => {
    trailing.current = null;
    if (!latest.current) return;
    lastPublish.current = Date.now();
    publish({ source: srcName, ...latest.current });
  }, [publish, srcName]);
  const report = useCallback(
    (values: Record<string, number>, truth?: { label: string; ok: boolean }) => {
      latest.current = { values, truth };
      const wait = 120 - (Date.now() - lastPublish.current);
      if (wait <= 0) flush();
      else if (!trailing.current) trailing.current = setTimeout(flush, wait);
    },
    [flush],
  );
  useEffect(() => () => {
    if (trailing.current) clearTimeout(trailing.current);
  }, []);
  useEffect(() => {
    latest.current = null;
  }, [selKey]);
  // strip chart: hold the last sample while running so the plot advances with time
  useEffect(() => {
    if (!playing) return;
    const id = setInterval(() => latest.current && flush(), 500);
    return () => clearInterval(id);
  }, [playing, flush]);

  // Engine A: messages from the injected bridge (only from our own iframe)
  useEffect(() => {
    const onMsg = (e: MessageEvent) => {
      if (!frame.current || e.source !== frame.current.contentWindow) return;
      const m = e.data as SandboxMessage;
      if (!m || m.__wbSandbox !== 1) return;
      switch (m.type) {
        case "ready":
          setReady(true);
          frame.current.contentWindow?.postMessage({ __wbCtl: "speed", value: speed }, "*");
          if (!playing) frame.current.contentWindow?.postMessage({ __wbCtl: "pause" }, "*");
          break;
        case "error":
          pushError({ kind: "error", message: m.message, where: m.line ? `${(m.source ?? "").split("/").pop() || "inline"}:${m.line}:${m.col ?? 0}` : undefined, stack: m.stack });
          break;
        case "blocked":
          pushError({ kind: "blocked", message: m.message });
          break;
        case "console":
          setLogs((prev) => [...prev, { level: m.level, text: m.text }].slice(-200));
          break;
        case "telemetry":
          if (m.values && typeof m.values === "object") report(m.values, m.truth);
          break;
      }
    };
    window.addEventListener("message", onMsg);
    return () => window.removeEventListener("message", onMsg);
  }, [speed, playing, pushError, report]);

  // hot reload: the watcher reports a save of the sandbox or an asset next to it
  useEffect(() => {
    if (!events.length || events[0].id === lastEvent.current) return;
    const fresh: typeof events = [];
    for (const e of events) {
      if (e.id === lastEvent.current) break;
      fresh.push(e);
    }
    lastEvent.current = events[0].id;
    if (sel?.kind !== "html") return;
    const dir = dirOf(sel.path);
    const hit = fresh.find((e) => e.path && e.type !== "file_removed" && (e.path === sel.path || (e.path.startsWith(dir) && HOT_EXT.test(e.path))));
    if (hit) {
      const t = setTimeout(() => {
        setReloadKey((k) => k + 1);
        setErrors([]);
        setReady(false);
        toast(`Hot-reloaded · ${hit.path!.split("/").pop()}`, { duration: 2000 });
      }, 0);
      return () => clearTimeout(t);
    }
  }, [events, sel]);

  // Engine B: virtual clock for React sims
  useEffect(() => {
    if (sel?.kind !== "sim" || !playing) return;
    let raf = 0;
    let last = performance.now();
    const loop = (now: number) => {
      setSimTime((t) => t + ((now - last) / 1000) * speed);
      last = now;
      raf = requestAnimationFrame(loop);
    };
    raf = requestAnimationFrame(loop);
    return () => cancelAnimationFrame(raf);
  }, [sel, playing, speed]);

  // split-pane source text
  useEffect(() => {
    if (tab !== "source" || sel?.kind !== "html") return;
    let cancelled = false;
    fetch(`/api/workspace/file?path=${encodeURIComponent(sel.path)}`)
      .then((r) => r.json())
      .then((j: { text?: string; error?: string; truncated?: boolean }) => !cancelled && setSource({ path: sel.path, text: j.text ? j.text + (j.truncated ? "\n… (first 120 KB)" : "") : j.error ?? "" }))
      .catch(() => {});
    return () => {
      cancelled = true;
    };
  }, [tab, sel, reloadKey]);

  const ctl = (c: string, value?: number) => frame.current?.contentWindow?.postMessage({ __wbCtl: c, value }, "*");
  const togglePlay = () => {
    const next = !playing;
    setPlaying(next);
    if (sel?.kind === "html") ctl(next ? "play" : "pause");
  };
  const step = () => {
    setPlaying(false);
    if (sel?.kind === "html") ctl("step");
    else setSimTime((t) => t + 1 / 15);
  };
  const reset = () => {
    setErrors([]);
    setPlaying(true);
    if (sel?.kind === "html") {
      setReady(false);
      setReloadKey((k) => k + 1);
    } else {
      setSimTime(0);
      setSimParams(null);
    }
  };
  const cycleSpeed = () => {
    const next = SPEEDS[(SPEEDS.indexOf(speed) + 1) % SPEEDS.length];
    setSpeed(next);
    if (sel?.kind === "html") ctl("speed", next);
  };
  const popOut = async () => {
    if (!sel) return;
    const url = sel.kind === "html" ? sandboxUrl(sel.path) : `/dashboard/sandboxes/live?sim=${encodeURIComponent(sel.id)}`;
    const n = native();
    if (n) {
      const r = await n.openWindow(url);
      if (!r.ok) toast.error(r.error ?? "Could not open a window");
    } else window.open(url, "_blank", "noopener");
  };

  const grouped = useMemo(() => {
    const m = new Map<string, SandboxInfo[]>();
    for (const s of list) m.set(s.project, [...(m.get(s.project) ?? []), s]);
    return [...m];
  }, [list]);

  const btn = "inline-flex h-8 items-center gap-1.5 rounded-lg border border-border bg-background px-2.5 text-xs font-medium hover:border-primary/40 disabled:opacity-50";
  const SimComp = sim?.Component;

  const live = (
    <div className="relative min-h-[420px] flex-1 overflow-auto rounded-lg border border-border bg-background">
      {errors.length > 0 && (
        <div className="sticky top-0 z-10 space-y-1 p-2" role="alert">
          {errors.map((e) => (
            <div key={e.id} className={cn("flex items-start gap-2 rounded-md border px-3 py-2 text-xs shadow-sm", e.kind === "blocked" ? "border-warning/40 bg-warning/10" : "border-destructive/40 bg-destructive/10")}>
              <AlertTriangle className={cn("mt-0.5 h-3.5 w-3.5 shrink-0", e.kind === "blocked" ? "text-warning" : "text-destructive")} />
              <span className="min-w-0 flex-1">
                <span className="font-medium">{e.message}</span>
                {e.where && <span className="ml-2 font-mono text-muted-foreground">{e.where}</span>}
                {e.stack && <details className="mt-1"><summary className="cursor-pointer text-muted-foreground">stack</summary><pre className="whitespace-pre-wrap font-mono text-2xs">{e.stack}</pre></details>}
              </span>
              <button aria-label="Dismiss" onClick={() => setErrors((p) => p.filter((x) => x.id !== e.id))} className="text-muted-foreground hover:text-foreground"><X className="h-3.5 w-3.5" /></button>
            </div>
          ))}
        </div>
      )}
      {sel?.kind === "html" && sandboxUrl(sel.path) && (
        <iframe
          key={`${sel.path}#${reloadKey}`}
          ref={frame}
          src={sandboxUrl(sel.path)}
          title={html?.name ?? "Sandbox"}
          sandbox="allow-scripts allow-same-origin"
          className="h-full min-h-[560px] w-full bg-white"
        />
      )}
      {sim && SimComp && params && (
        <div className="p-3">
          <SimBoundary resetKey={`${selKey}${simParams ? "" : "#d"}`} onError={(e) => pushError({ kind: "error", message: e.message, stack: e.stack })}>
            <SimComp params={params} setParams={(p) => setSimParams(p as Record<string, unknown>)} time={simTime} onTelemetry={report} />
          </SimBoundary>
        </div>
      )}
      {!sel && <p className="p-6 text-sm text-muted-foreground">Pick a sandbox or a simulation.</p>}
    </div>
  );

  const pane = (
    <div className={cn("flex min-h-0 flex-col rounded-lg border border-border", split === "side" ? "w-full lg:w-[38%]" : "max-h-[420px] w-full")}>
      <div className="flex flex-wrap gap-1 border-b border-border p-1.5" role="tablist">
        {(["prompt", sel?.kind === "html" ? "source" : "params", "telemetry", "console"] as PaneTab[]).map((t) => (
          <button key={t} role="tab" aria-selected={tab === t} onClick={() => setTab(t)} className={cn("rounded-md px-2.5 py-1 text-xs font-medium capitalize", tab === t ? "bg-primary/10 text-primary" : "text-muted-foreground hover:text-foreground")}>
            {t}{t === "console" && logs.length ? ` (${logs.length})` : ""}
          </button>
        ))}
      </div>
      <div className="min-h-0 flex-1 overflow-auto p-3 text-xs">
        {tab === "prompt" &&
          (topic && topic.promptFiles.length ? (
            <div className="space-y-3">
              <p className="text-muted-foreground">{topic.name} · {topic.promptCount} prompt(s)</p>
              {topic.promptFiles.flatMap((pf) => pf.prompts.map((p) => (
                <article key={`${pf.path}#${p.n}`} className="rounded-md border border-border p-2">
                  <div className="flex items-center justify-between gap-2"><span className="font-semibold">Prompt {p.n}{p.title ? ` — ${p.title}` : ""}</span><CopyPromptButton text={p.text} /></div>
                  <pre className="mt-1.5 max-h-48 overflow-auto whitespace-pre-wrap rounded bg-muted p-2 font-mono text-2xs">{p.text}</pre>
                </article>
              )))}
            </div>
          ) : (
            <p className="text-muted-foreground">No Claude_Code_Prompts_*.md for lesson {lessonKey ?? "(no lesson key)"} in Math_Animation_Examples.</p>
          ))}
        {tab === "source" && <pre className="whitespace-pre-wrap break-all font-mono text-2xs">{source?.path === (sel?.kind === "html" ? sel.path : "") ? source.text : "Loading…"}</pre>}
        {tab === "params" && <pre className="font-mono text-2xs">{JSON.stringify({ ...params, time: Number(simTime.toFixed(2)), playing, speed }, null, 2)}</pre>}
        {tab === "telemetry" && <TelemetryChart />}
        {tab === "console" &&
          (logs.length === 0 ? <p className="text-muted-foreground">Console output from the sandbox appears here.</p> : (
            <ul className="space-y-0.5 font-mono text-2xs">
              {logs.map((l, i) => <li key={i} className={cn(l.level === "error" && "text-destructive", l.level === "warn" && "text-warning")}>{l.text}</li>)}
            </ul>
          ))}
      </div>
    </div>
  );

  return (
    <div ref={shell} className="flex flex-col gap-3 bg-background">
      <div className="flex flex-wrap items-center gap-2">
        <select
          aria-label="Topic or sandbox"
          value={selKey}
          onChange={(e) => {
            const v = e.target.value;
            setSel(v.startsWith("sim:") ? { kind: "sim", id: v.slice(4) } : { kind: "html", path: v.slice(5) });
          }}
          className="h-8 min-w-[14rem] max-w-full flex-1 rounded-lg border border-input bg-transparent px-2 text-xs sm:max-w-md"
        >
          <optgroup label="Native React / Canvas simulations">
            {SIMS.map((s) => <option key={s.id} value={`sim:${s.id}`}>{s.title}</option>)}
          </optgroup>
          {grouped.map(([proj, items]) => (
            <optgroup key={proj} label={`HTML sandboxes · ${proj}`}>
              {items.map((s) => <option key={s.path} value={`html:${s.path}`}>{s.name}</option>)}
            </optgroup>
          ))}
          {sel?.kind === "html" && !list.some((s) => s.path === sel.path) && <option value={selKey}>{sel.path}</option>}
        </select>
        <span className={cn("inline-flex items-center gap-1.5 rounded-full border px-2.5 py-1 text-2xs font-semibold", connected ? "border-success/40 text-success" : "border-warning/40 text-warning")} title="Saving the sandbox or a file next to it reloads it automatically">
          <span className={cn("h-1.5 w-1.5 rounded-full", connected ? "animate-pulse bg-success" : "bg-warning")} />
          {connected ? "Live · Auto-Reload" : "Reconnecting"}
        </span>
        {sel?.kind === "html" && !ready && errors.length === 0 && <span className="text-2xs text-muted-foreground">loading…</span>}
        {telemetry?.truth && <Badge variant={telemetry.truth.ok ? "success" : "warning"}>{telemetry.truth.label}: {telemetry.truth.ok ? "true" : "false"}</Badge>}
        <div className="ml-auto flex flex-wrap items-center gap-1.5">
          <button className={btn} onClick={togglePlay} aria-label={playing ? "Pause" : "Play"}>{playing ? <Pause className="h-3.5 w-3.5" /> : <Play className="h-3.5 w-3.5" />}{playing ? "Pause" : "Play"}</button>
          <button className={btn} onClick={step} aria-label="Step one frame"><SkipForward className="h-3.5 w-3.5" />Step</button>
          <button className={btn} onClick={reset} aria-label="Reset"><RotateCcw className="h-3.5 w-3.5" />Reset</button>
          <button className={cn(btn, "w-14 justify-center tabular-nums")} onClick={cycleSpeed} aria-label={`Speed ${speed}x, click to change`}>{speed}x</button>
          {!compact && (
            <button className={btn} onClick={() => setSplit(split === "off" ? "side" : split === "side" ? "bottom" : "off")} aria-label="Change split view" title="Split view: off → side → bottom">
              {split === "off" ? <SquareSplitHorizontal className="h-3.5 w-3.5" /> : split === "side" ? <Columns2 className="h-3.5 w-3.5" /> : <Rows2 className="h-3.5 w-3.5" />}
              Split
            </button>
          )}
          <button className={btn} onClick={() => (document.fullscreenElement ? void document.exitFullscreen() : void shell.current?.requestFullscreen())} aria-label="Fullscreen"><Maximize2 className="h-3.5 w-3.5" /></button>
          <button className={btn} onClick={() => void popOut()} aria-label="Open in new window"><ExternalLink className="h-3.5 w-3.5" /></button>
        </div>
      </div>
      {sim && <p className="text-xs text-muted-foreground">{sim.description}</p>}
      {split === "off" ? live : (
        <div className={cn("flex gap-3", split === "side" ? "flex-col lg:flex-row" : "flex-col")}>
          {live}
          {pane}
        </div>
      )}
      {sel?.kind === "html" && (
        <p className="text-2xs text-muted-foreground">
          Runs offline in an isolated origin; Play/Pause/Step/Speed drive the sandbox&apos;s requestAnimationFrame and performance.now clock (setInterval pauses too).
          <Button variant="link" size="sm" className="h-auto px-1 py-0 text-2xs" onClick={() => setReloadKey((k) => k + 1)}>Reload now</Button>
        </p>
      )}
    </div>
  );
}
