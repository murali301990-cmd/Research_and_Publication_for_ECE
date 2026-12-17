"use client";

// Topic 1.2 — Equalities, Inequalities, Arithmetic Operations & Absolute Value.
// Three number-line panels driven by the runner's virtual clock:
//   A  the relation a ⋄ r            (truth badge)
//   B  apply (op k) to both sides   (× or ÷ by a negative flips the inequality, animated)
//   C  |x − a| ⋄ k on a shaded band  (distance bracket grows from a to x)
import { cn } from "@/lib/utils";
import { useEffect, useMemo, useRef } from "react";
import type { SimProps } from "./types";

export type Rel = "=" | "<" | "≤" | ">" | "≥";
export type Op = "+" | "−" | "×" | "÷";
export interface EqParams {
  a: number;
  r: number;
  x: number;
  k: number;
  rel: Rel;
  op: Op;
  style: keyof typeof STYLES;
}

export const EQ_DEFAULTS: EqParams = { a: -2, r: 3, x: 4.5, k: -2, rel: "<", op: "×", style: "chalkboard" };

const STYLES = {
  chalkboard: { bg: "#1f2d24", fg: "#f4f1e8", grid: "#3d5446", a: "#7dd3fc", r: "#fdba74", band: "rgba(134,239,172,0.22)", ok: "#86efac", bad: "#fca5a5", font: "Georgia, 'Times New Roman', serif" },
  blueprint: { bg: "#0b3d91", fg: "#e0ecff", grid: "#3b66b5", a: "#ffffff", r: "#ffd166", band: "rgba(255,255,255,0.18)", ok: "#9effa9", bad: "#ff9e9e", font: "'Cascadia Code', Consolas, monospace" },
  paper: { bg: "#fbfaf6", fg: "#1f2328", grid: "#d9d4c7", a: "#2563eb", r: "#ea580c", band: "rgba(22,163,74,0.15)", ok: "#15803d", bad: "#b91c1c", font: "system-ui, 'Segoe UI', sans-serif" },
  neon: { bg: "#0b0b12", fg: "#e5e7ff", grid: "#25254a", a: "#22d3ee", r: "#f472b6", band: "rgba(168,85,247,0.25)", ok: "#4ade80", bad: "#fb7185", font: "system-ui, 'Segoe UI', sans-serif" },
} as const;

const EPS = 1e-9;
export function holds(l: number, rel: Rel, rr: number): boolean {
  switch (rel) {
    case "=": return Math.abs(l - rr) < EPS;
    case "<": return l < rr - EPS;
    case "≤": return l <= rr + EPS;
    case ">": return l > rr + EPS;
    case "≥": return l >= rr - EPS;
  }
}
export function flip(rel: Rel): Rel {
  return rel === "<" ? ">" : rel === ">" ? "<" : rel === "≤" ? "≥" : rel === "≥" ? "≤" : "=";
}
export function apply(v: number, op: Op, k: number): number | null {
  switch (op) {
    case "+": return v + k;
    case "−": return v - k;
    case "×": return v * k;
    case "÷": return Math.abs(k) < EPS ? null : v / k;
  }
}
const fmt = (v: number) => (Number.isInteger(v) ? String(v) : v.toFixed(2).replace(/0+$/, "").replace(/\.$/, ""));
const ease = (t: number) => (t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2);

/** Derived state shared by the canvas, the readouts and the runner's telemetry. */
export function evaluate(p: EqParams) {
  const lhs = apply(p.a, p.op, p.k);
  const rhs = apply(p.r, p.op, p.k);
  const flips = (p.op === "×" || p.op === "÷") && p.k < -EPS && p.rel !== "=";
  const relAfter = flips ? flip(p.rel) : p.rel;
  const dist = Math.abs(p.x - p.a);
  return {
    before: holds(p.a, p.rel, p.r),
    lhs,
    rhs,
    flips,
    relAfter,
    after: lhs !== null && rhs !== null ? holds(lhs, relAfter, rhs) : null,
    keptIfNotFlipped: lhs !== null && rhs !== null ? holds(lhs, p.rel, rhs) : null,
    dist,
    absHolds: holds(dist, p.rel, p.k),
  };
}

function Slider({ id, label, value, min, max, step, onChange }: { id: string; label: string; value: number; min: number; max: number; step: number; onChange: (v: number) => void }) {
  return (
    <label htmlFor={id} className="flex items-center gap-2 text-xs">
      <span className="w-4 font-mono font-semibold">{label}</span>
      <input id={id} type="range" min={min} max={max} step={step} value={value} onChange={(e) => onChange(Number(e.target.value))} className="min-w-0 flex-1 accent-[var(--primary)]" />
      <span className="w-10 text-right font-mono tabular-nums">{fmt(value)}</span>
    </label>
  );
}

function Choice<T extends string>({ label, options, value, onChange }: { label: string; options: readonly T[]; value: T; onChange: (v: T) => void }) {
  return (
    <div className="flex items-center gap-1.5 text-xs" role="radiogroup" aria-label={label}>
      <span className="mr-0.5 shrink-0 text-muted-foreground">{label}</span>
      {options.map((o) => (
        <button
          key={o}
          role="radio"
          aria-checked={value === o}
          onClick={() => onChange(o)}
          className={cn("h-7 min-w-7 rounded-md border px-1.5 font-mono text-sm", value === o ? "border-primary bg-primary text-primary-foreground" : "border-border hover:border-primary/40")}
        >
          {o}
        </button>
      ))}
    </div>
  );
}

export function EqualitiesSim({ params: p, setParams, time, onTelemetry }: SimProps<EqParams>) {
  const canvas = useRef<HTMLCanvasElement>(null);
  const wrap = useRef<HTMLDivElement>(null);
  const ev = useMemo(() => evaluate(p), [p]);
  const set = (patch: Partial<EqParams>) => setParams({ ...p, ...patch });

  // telemetry for the header badge and the live chart (the runner throttles it)
  useEffect(() => {
    onTelemetry(
      { a: p.a, r: p.r, x: p.x, k: p.k, lhs: ev.lhs ?? NaN, rhs: ev.rhs ?? NaN, dist: ev.dist },
      { label: `${fmt(p.a)} ${p.rel} ${fmt(p.r)}`, ok: ev.before },
    );
  }, [p, ev, onTelemetry]);

  useEffect(() => {
    const c = canvas.current;
    const box = wrap.current;
    if (!c || !box) return;
    const W = box.clientWidth;
    const H = 430;
    const dpr = window.devicePixelRatio || 1;
    if (c.width !== Math.round(W * dpr) || c.height !== Math.round(H * dpr)) {
      c.width = Math.round(W * dpr);
      c.height = Math.round(H * dpr);
      c.style.width = `${W}px`;
      c.style.height = `${H}px`;
    }
    const g = c.getContext("2d");
    if (!g) return;
    const s = STYLES[p.style];
    g.setTransform(dpr, 0, 0, dpr, 0, 0);
    g.fillStyle = s.bg;
    g.fillRect(0, 0, W, H);

    // phase of a 4 s loop: hold, animate the operation, hold
    const cycle = time % 4;
    const q = ease(Math.min(1, Math.max(0, (cycle - 0.6) / 1.8)));

    const span = 12;
    const pad = 36;
    const X = (v: number) => pad + ((Math.max(-span, Math.min(span, v)) + span) / (2 * span)) * (W - 2 * pad);
    const line = (y: number) => {
      g.strokeStyle = s.grid;
      g.lineWidth = 1;
      g.beginPath();
      g.moveTo(pad - 10, y);
      g.lineTo(W - pad + 10, y);
      g.stroke();
      g.fillStyle = s.fg;
      g.font = `11px ${s.font}`;
      g.textAlign = "center";
      for (let v = -span; v <= span; v += 2) {
        g.beginPath();
        g.moveTo(X(v), y - (v === 0 ? 6 : 3));
        g.lineTo(X(v), y + (v === 0 ? 6 : 3));
        g.stroke();
        g.fillText(String(v), X(v), y + 18);
      }
    };
    const dot = (v: number, y: number, color: string, label: string) => {
      g.fillStyle = color;
      g.beginPath();
      g.arc(X(v), y, 7, 0, Math.PI * 2);
      g.fill();
      g.font = `bold 13px ${s.font}`;
      g.textAlign = "center";
      g.fillText(label, X(v), y - 14);
    };
    const title = (t: string, y: number) => {
      g.fillStyle = s.fg;
      g.globalAlpha = 0.75;
      g.font = `12px ${s.font}`;
      g.textAlign = "left";
      g.fillText(t, 12, y);
      g.globalAlpha = 1;
    };
    const verdict = (text: string, ok: boolean | null, y: number) => {
      g.font = `bold 15px ${s.font}`;
      g.textAlign = "right";
      g.fillStyle = ok === null ? s.fg : ok ? s.ok : s.bad;
      g.fillText(`${text}  ${ok === null ? "undefined" : ok ? "✓ true" : "✗ false"}`, W - 12, y);
    };

    // A — relation
    title("A · relation", 22);
    line(70);
    dot(p.a, 70, s.a, `a=${fmt(p.a)}`);
    dot(p.r, 70, s.r, `r=${fmt(p.r)}`);
    verdict(`${fmt(p.a)} ${p.rel} ${fmt(p.r)}`, ev.before, 22);

    // B — same operation on both sides
    title(`B · apply ${p.op} ${fmt(p.k)} to both sides`, 128);
    line(180);
    if (ev.lhs === null || ev.rhs === null) {
      g.fillStyle = s.bad;
      g.font = `bold 14px ${s.font}`;
      g.textAlign = "center";
      g.fillText("÷ 0 is undefined — choose k ≠ 0", W / 2, 160);
    } else {
      const la = p.a + (ev.lhs - p.a) * q;
      const lr = p.r + (ev.rhs - p.r) * q;
      dot(la, 180, s.a, q > 0.98 ? `a${p.op}k=${fmt(ev.lhs)}` : fmt(la));
      dot(lr, 180, s.r, q > 0.98 ? `r${p.op}k=${fmt(ev.rhs)}` : fmt(lr));
      // the relation symbol turns over halfway through when the inequality must flip
      const cx = W / 2;
      const turn = ev.flips ? Math.max(0, Math.min(1, (q - 0.4) / 0.4)) : 0;
      g.save();
      g.translate(cx, 222);
      g.scale(Math.cos(Math.PI * turn) || 0.001, 1);
      g.font = `bold 28px ${s.font}`;
      g.textAlign = "center";
      g.fillStyle = ev.flips && turn > 0 ? s.r : s.fg;
      g.fillText(p.rel, 0, 0);
      g.restore();
      if (ev.flips) {
        g.font = `12px ${s.font}`;
        g.textAlign = "center";
        g.fillStyle = s.r;
        g.globalAlpha = Math.min(1, q * 1.5);
        g.fillText(`${p.op} by a negative number flips the sign:  ${p.rel}  becomes  ${ev.relAfter}`, cx, 246);
        g.globalAlpha = 1;
      }
      verdict(`${fmt(ev.lhs)} ${ev.relAfter} ${fmt(ev.rhs)}`, q > 0.98 ? ev.after : ev.before, 128);
    }

    // C — absolute value as distance
    const k = p.k;
    title(`C · |x − a| ${p.rel} k  (distance from a)`, 286);
    if (k >= 0) {
      g.fillStyle = s.band;
      g.fillRect(X(p.a - k), 316, X(p.a + k) - X(p.a - k), 28);
    }
    line(330);
    dot(p.a, 330, s.a, "a");
    dot(p.x, 330, s.fg, `x=${fmt(p.x)}`);
    const grow = ease(Math.min(1, ((time * 0.7) % 2) / 1.2));
    const xe = p.a + (p.x - p.a) * grow;
    g.strokeStyle = s.r;
    g.lineWidth = 3;
    g.beginPath();
    g.moveTo(X(p.a), 362);
    g.lineTo(X(xe), 362);
    g.stroke();
    g.font = `bold 13px ${s.font}`;
    g.textAlign = "center";
    g.fillStyle = s.r;
    g.fillText(`|x − a| = ${fmt(ev.dist * grow)}`, (X(p.a) + X(xe)) / 2, 382);
    g.fillStyle = s.fg;
    g.globalAlpha = 0.7;
    g.font = `12px ${s.font}`;
    g.fillText(k >= 0 ? `band: ${fmt(p.a - k)} ≤ x ≤ ${fmt(p.a + k)}  ·  |x| = ${fmt(Math.abs(p.x))}` : `k < 0: no x has |x − a| ≤ k  ·  |x| = ${fmt(Math.abs(p.x))}`, W / 2, 412);
    g.globalAlpha = 1;
    verdict(`${fmt(ev.dist)} ${p.rel} ${fmt(k)}`, ev.absHolds, 286);
  }, [p, ev, time]);

  return (
    <div className="space-y-3">
      <div className="grid gap-x-6 gap-y-1.5 rounded-lg border border-border p-3 sm:grid-cols-2">
        <Slider id="sim-a" label="a" value={p.a} min={-10} max={10} step={0.5} onChange={(a) => set({ a })} />
        <Slider id="sim-r" label="r" value={p.r} min={-10} max={10} step={0.5} onChange={(r) => set({ r })} />
        <Slider id="sim-x" label="x" value={p.x} min={-10} max={10} step={0.5} onChange={(x) => set({ x })} />
        <Slider id="sim-k" label="k" value={p.k} min={-5} max={5} step={0.5} onChange={(k) => set({ k })} />
        <div className="flex flex-wrap items-center gap-x-5 gap-y-1.5 sm:col-span-2">
          <Choice label="relation" options={["=", "<", "≤", ">", "≥"] as const} value={p.rel} onChange={(rel) => set({ rel })} />
          <Choice label="operation" options={["+", "−", "×", "÷"] as const} value={p.op} onChange={(op) => set({ op })} />
        </div>
        <label className="flex items-center gap-2 text-xs sm:col-span-2">
          <span className="text-muted-foreground">style preset</span>
          <select value={p.style} onChange={(e) => set({ style: e.target.value as EqParams["style"] })} className="h-7 rounded-md border border-border bg-transparent px-2">
            {Object.keys(STYLES).map((k) => <option key={k} value={k}>{k}</option>)}
          </select>
        </label>
      </div>
      <div ref={wrap} className="overflow-hidden rounded-lg border border-border">
        <canvas ref={canvas} role="img" aria-label={`a ${p.rel} r is ${ev.before}; after ${p.op} ${p.k}: ${ev.after}; |x − a| ${p.rel} k is ${ev.absHolds}`} />
      </div>
    </div>
  );
}
