import type { ComponentType } from "react";

export interface SimProps<P> {
  params: P;
  setParams: (p: P) => void;
  /** Virtual seconds from the runner clock (Play/Pause/Step/Speed/Reset act on it). */
  time: number;
  onTelemetry: (values: Record<string, number>, truth?: { label: string; ok: boolean }) => void;
}

export interface SimDef<P = Record<string, unknown>> {
  id: string; // e.g. "1.2"
  key: string; // lesson key used to match sandboxes and Math_Animation_Examples topics
  title: string;
  description: string;
  defaults: P;
  Component: ComponentType<SimProps<P>>;
}
