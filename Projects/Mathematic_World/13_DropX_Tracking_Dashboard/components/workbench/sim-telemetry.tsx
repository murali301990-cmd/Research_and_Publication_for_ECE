"use client";

import { createContext, useCallback, useContext, useMemo, useState } from "react";

/** Live state a running sandbox reports (postMessage from an iframe or React sim state). */
export interface SimTelemetry {
  source: string;
  values: Record<string, number>;
  truth?: { label: string; ok: boolean };
  error?: string;
  ts: number;
}

interface Ctx {
  telemetry: SimTelemetry | null;
  history: { ts: number; [k: string]: number }[];
  publish: (t: Omit<SimTelemetry, "ts">) => void;
  clear: () => void;
}
const SimCtx = createContext<Ctx | null>(null);
const MAX_HISTORY = 240;

export function SimTelemetryProvider({ children }: { children: React.ReactNode }) {
  const [telemetry, setTelemetry] = useState<SimTelemetry | null>(null);
  const [history, setHistory] = useState<Ctx["history"]>([]);
  const publish = useCallback((t: Omit<SimTelemetry, "ts">) => {
    const ts = Date.now();
    setTelemetry((prev) => {
      if (prev && prev.source !== t.source) setHistory([]);
      return { ...t, ts };
    });
    setHistory((h) => [...h, { ts, ...t.values }].slice(-MAX_HISTORY));
  }, []);
  const clear = useCallback(() => {
    setTelemetry(null);
    setHistory([]);
  }, []);
  const value = useMemo(() => ({ telemetry, history, publish, clear }), [telemetry, history, publish, clear]);
  return <SimCtx.Provider value={value}>{children}</SimCtx.Provider>;
}

export function useSimTelemetry(): Ctx {
  const v = useContext(SimCtx);
  if (!v) throw new Error("useSimTelemetry must be used inside <SimTelemetryProvider>");
  return v;
}
