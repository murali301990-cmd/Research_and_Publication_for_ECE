// Live values of the running sandbox, kept outside React. wb.report payloads arrive up to 15 times a second while
// a lab plays, but usually only the numbers move: those are written straight into the existing table cells, and React
// (with KaTeX) renders again only when a parameter name, an equation or a step really changes.
import type { SandboxTelemetry } from "./types";

/** What React renders. Every list keeps its identity while its content is unchanged. */
export interface PanelView {
  active: boolean;
  title?: string;
  names: string[];
  equations: string[];
  steps: string[];
  derivation: string[];
  errors: string[];
  roles: string[];
}

const EMPTY: PanelView = { active: false, names: [], equations: [], steps: [], derivation: [], errors: [], roles: [] };
/** At most ~15 DOM updates a second. */
export const FRAME_MS = 66;

export const sameList = (a: string[], b: string[]) => a === b || (a.length === b.length && a.every((v, i) => v === b[i]));
const keep = (old: string[], next: string[]) => (sameList(old, next) ? old : next);
const textOf = (v: unknown): string => (typeof v === "string" ? v : typeof v === "object" && v !== null ? Object.values(v).join(" · ") : String(v));
const lines = (v: unknown) => (Array.isArray(v) ? v.map(textOf) : []);
const formulas = (v: unknown) => (Array.isArray(v) ? v.map((q) => (typeof q === "string" ? q : JSON.stringify(q))) : []);
export const formatValue = (v: unknown) => (typeof v === "number" ? String(+v.toPrecision(6)) : String(v));

/** The next view for a payload; returns `old` itself when nothing but parameter values changed. */
export function nextView(old: PanelView, t: SandboxTelemetry): PanelView {
  const names = keep(old.names, Object.keys(t.params ?? {}));
  const equations = keep(old.equations, formulas(t.equations));
  const steps = keep(old.steps, lines(t.steps));
  const derivation = keep(old.derivation, lines(t.derivation));
  const same = old.active && old.title === t.title && names === old.names && equations === old.equations && steps === old.steps && derivation === old.derivation;
  return same ? old : { ...old, active: true, title: t.title, names, equations, steps, derivation };
}

export class TelemetryStore {
  private view: PanelView = EMPTY;
  private values: string[] = [];
  private cells: Text[] = [];
  private pending: SandboxTelemetry | null = null;
  private raf = 0;
  private timer: ReturnType<typeof setTimeout> | undefined;
  private last = 0;
  private subs = new Set<() => void>();

  subscribe = (cb: () => void) => {
    this.subs.add(cb);
    return () => {
      this.subs.delete(cb);
    };
  };
  getView = () => this.view;
  getServerView = () => EMPTY;

  /** A new sandbox (or a reset): drop everything that belongs to the previous one. */
  reset() {
    cancelAnimationFrame(this.raf);
    clearTimeout(this.timer);
    this.raf = 0;
    this.timer = undefined;
    this.pending = null;
    this.last = 0;
    this.values = [];
    this.set(EMPTY);
  }

  /** Queue a payload. Only the newest one is drawn, on an animation frame, at most every FRAME_MS. */
  push(t: SandboxTelemetry) {
    this.pending = t;
    if (this.raf || this.timer) return;
    const wait = FRAME_MS - (performance.now() - this.last);
    const frame = () => {
      this.timer = undefined;
      this.raf = requestAnimationFrame(this.flush);
    };
    if (wait > 0) this.timer = setTimeout(frame, wait);
    else frame();
  }

  addError(message: string) {
    this.set({ ...this.view, errors: [...this.view.errors, message].slice(-8) });
  }
  setRoles(roles: string[]) {
    const next = keep(this.view.roles, roles);
    if (next !== this.view.roles) this.set({ ...this.view, roles: next });
  }

  /** The table hands over its value cells after each render; from then on values are written in place. */
  bindCells(cells: HTMLElement[]) {
    this.cells = cells.map((c) => {
      if (c.firstChild instanceof Text) return c.firstChild;
      const t = document.createTextNode("");
      c.replaceChildren(t);
      return t;
    });
    this.writeValues();
  }

  private flush = () => {
    this.raf = 0;
    const t = this.pending;
    if (!t) return;
    this.pending = null;
    this.last = performance.now();
    this.values = Object.values(t.params ?? {}).map(formatValue);
    const next = nextView(this.view, t);
    const sameNames = next.names === this.view.names;
    this.set(next);
    if (sameNames) this.writeValues(); // otherwise the new table binds its cells and writes them
  };
  private writeValues() {
    for (let i = 0; i < this.cells.length; i++) {
      const v = this.values[i] ?? "";
      if (this.cells[i].data !== v) this.cells[i].data = v;
    }
  }
  private set(v: PanelView) {
    if (v === this.view) return;
    this.view = v;
    this.subs.forEach((f) => f());
  }
}
