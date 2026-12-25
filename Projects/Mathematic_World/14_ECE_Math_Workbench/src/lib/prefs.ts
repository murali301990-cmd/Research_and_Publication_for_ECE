"use client";

import { useSyncExternalStore } from "react";

/** A UI setting kept in localStorage and shared by every component that uses it. */
export interface Pref<T> {
  get: () => T;
  set: (value: T) => void;
  subscribe: (cb: () => void) => () => void;
  fallback: T;
}

export function createPref<T>(key: string, fallback: T, parse: (raw: string | null) => T): Pref<T> {
  const subs = new Set<() => void>();
  let seen: string | null | undefined;
  let value = fallback;
  return {
    fallback,
    get() {
      let raw: string | null = null;
      try {
        raw = localStorage.getItem(key);
      } catch {}
      // Same stored text → same object, so useSyncExternalStore sees a stable snapshot.
      if (raw !== seen) {
        seen = raw;
        value = parse(raw);
      }
      return value;
    },
    set(v) {
      try {
        localStorage.setItem(key, typeof v === "string" ? v : JSON.stringify(v));
      } catch {}
      subs.forEach((f) => f());
    },
    subscribe(cb) {
      subs.add(cb);
      return () => {
        subs.delete(cb);
      };
    },
  };
}

export const usePref = <T,>(p: Pref<T>): T => useSyncExternalStore(p.subscribe, p.get, () => p.fallback);

/* ---------- sidebar ---------- */
export type SidebarMode = "open" | "rail";
/** Until the user picks a mode, windows too narrow for sidebar, math panel and lab start with the rail. */
export const sidebarPref = createPref<SidebarMode>("wb.sidebar", "open", (raw) => (raw === "open" || raw === "rail" ? raw : window.innerWidth < 1200 ? "rail" : "open"));

/* ---------- math panel width (px) ---------- */
export const PANEL_MIN = 260;
export const PANEL_MAX = 520;
export const PANEL_DEFAULT = 360;
export const clampPanel = (w: number) => Math.round(Math.min(PANEL_MAX, Math.max(PANEL_MIN, w)));
export const panelPref = createPref<number>("wb.panel", PANEL_DEFAULT, (raw) => (raw && Number.isFinite(Number(raw)) ? clampPanel(Number(raw)) : PANEL_DEFAULT));

/* ---------- simulation zoom (CSS zoom inside the sandbox page) ---------- */
export const ZOOMS = [0.5, 0.67, 0.8, 0.9, 1, 1.1, 1.25, 1.5, 1.75, 2, 2.5];
export const zoomPref = createPref<number>("wb.zoom", 1, (raw) => (ZOOMS.includes(Number(raw)) ? Number(raw) : 1));
export const stepZoom = (z: number, dir: 1 | -1) => ZOOMS[Math.min(ZOOMS.length - 1, Math.max(0, ZOOMS.indexOf(z) + dir))];

/* ---------- favourite / reviewed marks, kept separately for each project ---------- */
export type MarkKind = "fav" | "done";
export type Marks = Record<MarkKind, string[]>;
const NO_MARKS: Marks = { fav: [], done: [] };
const strings = (v: unknown) => (Array.isArray(v) ? v.filter((x): x is string => typeof x === "string") : []);
const markPrefs = new Map<string, Pref<Marks>>();
export function marksPref(project: string | null): Pref<Marks> {
  const key = `wb.marks.${project ?? ""}`;
  let p = markPrefs.get(key);
  if (!p) {
    p = createPref<Marks>(key, NO_MARKS, (raw) => {
      try {
        const m = JSON.parse(raw ?? "null") as Partial<Marks> | null;
        return m ? { fav: strings(m.fav), done: strings(m.done) } : NO_MARKS;
      } catch {
        return NO_MARKS;
      }
    });
    markPrefs.set(key, p);
  }
  return p;
}
export function toggleMark(project: string, kind: MarkKind, path: string) {
  const p = marksPref(project);
  const m = p.get();
  p.set({ ...m, [kind]: m[kind].includes(path) ? m[kind].filter((x) => x !== path) : [...m[kind], path] });
}
