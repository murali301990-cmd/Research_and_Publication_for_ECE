"use client";

import { axisTick, chartColors, tooltipProps } from "@/lib/chart-theme";
import type { CsvPreview } from "@/types/workspace";
import { useEffect, useMemo, useState } from "react";
import { CartesianGrid, Line, LineChart, ResponsiveContainer, Tooltip, XAxis, YAxis } from "recharts";

/** Read-only Recharts preview of a raw scope CSV (the file is never written). */
export function Waveform({ path }: { path: string }) {
  const [state, setState] = useState<{ path: string; csv?: CsvPreview; error?: string } | null>(null);
  useEffect(() => {
    let cancelled = false;
    fetch(`/api/workspace/csv?path=${encodeURIComponent(path)}`)
      .then((r) => r.json())
      .then((j) => !cancelled && setState(j.error ? { path, error: j.error } : { path, csv: j }))
      .catch(() => !cancelled && setState({ path, error: "Could not read the CSV" }));
    return () => {
      cancelled = true;
    };
  }, [path]);
  const cur = state?.path === path ? state : null;
  const csv = cur?.csv;
  const data = useMemo(
    () => csv?.rows.map((r) => Object.fromEntries(r.map((v, i) => [`c${i}`, v]))) ?? [],
    [csv],
  );
  if (!cur) return <p className="text-sm text-muted-foreground">Loading waveform…</p>;
  if (!csv) return <p className="text-sm text-muted-foreground">{cur.error}</p>;
  const palette = [chartColors.primary, chartColors.violet, chartColors.success, chartColors.warning];
  return (
    <div className="space-y-2">
      <p className="text-xs text-muted-foreground">
        {csv.totalRows} rows · x = {csv.columns[0]} · read-only preview{csv.truncated ? " (first 5 MB)" : ""}
      </p>
      <div className="h-64" role="img" aria-label={`Waveform preview of ${path}`}>
        <ResponsiveContainer width="100%" height="100%">
          <LineChart data={data} margin={{ left: -8, right: 8, top: 8 }}>
            <CartesianGrid stroke="var(--border)" strokeDasharray="3 3" />
            <XAxis dataKey="c0" tick={axisTick} tickLine={false} type="number" domain={["dataMin", "dataMax"]} />
            <YAxis tick={axisTick} tickLine={false} axisLine={false} />
            <Tooltip {...tooltipProps} />
            {csv.columns.slice(1, 5).map((c, i) => (
              <Line key={c + i} dataKey={`c${i + 1}`} name={c} stroke={palette[i % palette.length]} dot={false} strokeWidth={1.5} isAnimationActive={false} />
            ))}
          </LineChart>
        </ResponsiveContainer>
      </div>
      <p className="text-xs text-muted-foreground">Channels: {csv.columns.slice(1, 5).join(", ") || "—"}</p>
    </div>
  );
}
