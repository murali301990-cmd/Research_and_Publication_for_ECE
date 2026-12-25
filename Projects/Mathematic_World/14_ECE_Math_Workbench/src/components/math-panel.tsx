"use client";

import { Equation, extractEquations, MathText } from "@/components/math";
import { PRESETS, ROLE_META, type PresetId, type RoleKey } from "@/lib/animation-colors";
import { useJson } from "@/lib/client";
import { plainTitle, type SandboxItem } from "@/lib/sandbox-search";
import type { TelemetryStore } from "@/lib/telemetry-store";
import { cn } from "@/lib/utils";
import { AlertTriangle, Sigma } from "lucide-react";
import { memo, useEffect, useLayoutEffect, useMemo, useRef, useState, useSyncExternalStore } from "react";

const HEADING = "mb-1 text-[11px] font-semibold uppercase tracking-widest text-slate-500";
const None = () => <p className="text-xs text-slate-400">—</p>;

const swatch = (palette: PresetId, k: RoleKey) => {
  const r = PRESETS[palette].roles, m = ROLE_META[k];
  if (m.gradient) return `linear-gradient(90deg, ${r[k]}, ${r[m.gradient]})`;
  return m.dashed ? `repeating-linear-gradient(90deg, ${r[k]} 0 5px, transparent 5px 8px)` : r[k];
};

/** Renders only when the parameter names change; the store writes the numbers into the value cells directly. */
const ParamTable = memo(function ParamTable({ names, store }: { names: string[]; store: TelemetryStore }) {
  const body = useRef<HTMLTableSectionElement>(null);
  useLayoutEffect(() => {
    store.bindCells([...(body.current?.querySelectorAll<HTMLElement>("[data-value]") ?? [])]);
    return () => store.bindCells([]);
  }, [names, store]);
  if (!names.length) return <None />;
  return (
    <table className="w-full text-sm">
      <tbody ref={body}>
        {names.map((k) => (
          <tr key={k} className="border-b border-slate-100 last:border-0">
            <td className="py-1 pr-3 font-mono text-slate-600">{k}</td>
            <td data-value className="py-1 text-right font-mono tabular-nums text-slate-900" />
          </tr>
        ))}
      </tbody>
    </table>
  );
});

const Equations = memo(function Equations({ items }: { items: string[] }) {
  if (!items.length) return <None />;
  return (
    <div className="overflow-x-auto">
      {items.map((q, i) => (
        <Equation key={i} tex={q} />
      ))}
    </div>
  );
});

const Lines = memo(function Lines({ items }: { items: string[] }) {
  if (!items.length) return <None />;
  return (
    <ol className="list-decimal space-y-1 pl-5 text-sm text-slate-800">
      {items.map((s, i) => (
        <li key={i}>
          <MathText text={s} />
        </li>
      ))}
    </ol>
  );
});

function ColourKey({ roles, palette, onHighlight }: { roles: string[]; palette: PresetId; onHighlight: (role: RoleKey | null) => void }) {
  const [pinned, setPinned] = useState<RoleKey | null>(null);
  const shown = roles.filter((r): r is RoleKey => r in ROLE_META && ROLE_META[r as RoleKey].legend);
  if (!shown.length) return null;
  return (
    <div className="mb-3 flex flex-wrap items-center gap-1.5" role="group" aria-label="Colour key">
      <span className="text-[11px] font-semibold uppercase tracking-widest text-slate-500">Colour key</span>
      {shown.map((k) => (
        <button
          key={k}
          type="button"
          aria-pressed={pinned === k}
          title={`${ROLE_META[k].label} — hover to highlight in the sandbox, click to pin`}
          onMouseEnter={() => onHighlight(k)}
          onMouseLeave={() => onHighlight(pinned)}
          onClick={() => {
            const next = pinned === k ? null : k;
            setPinned(next);
            onHighlight(next);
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
  );
}

/** Equations from the sandbox's own source, for the few sandboxes that never call wb.report. */
function Fallback({ project, selected }: { project: string | null; selected: SandboxItem | null }) {
  // Most sandboxes report within a few frames, so the source is fetched only when nothing has arrived by then.
  const [waited, setWaited] = useState(false);
  useEffect(() => {
    const t = setTimeout(() => setWaited(true), 500);
    return () => clearTimeout(t);
  }, []);
  const html = selected?.ext === ".html" || selected?.ext === ".htm";
  const { data: source } = useJson<{ text: string }>(
    waited && project && selected && html ? `/api/file?project=${encodeURIComponent(project)}&path=${encodeURIComponent(selected.path)}` : null,
  );
  const equations = useMemo(() => (source ? extractEquations(source.text) : []), [source]);
  if (equations.length)
    return (
      <>
        <p className="mb-1 text-xs text-slate-500">This sandbox sends no live values; equations found in its source:</p>
        <Equations items={equations} />
      </>
    );
  if (!selected) return <p className="text-sm text-slate-500">Equations, live parameters and step-by-step calculations appear here.</p>;
  if (!waited) return null;
  return (
    <p className="text-sm text-slate-500">
      This sandbox doesn&apos;t report telemetry. Add <code className="rounded bg-slate-100 px-1 text-xs">wb.report({"{ params, equations, steps }"})</code> to stream live
      values here (see docs/SANDBOX_API.md).
    </p>
  );
}

/** Everything a sandbox sends with wb.report. Listens to the store itself, so telemetry never re-renders the runner. */
export function MathPanel({ store, runKey, project, selected, palette, onHighlight }: {
  store: TelemetryStore;
  runKey: string;
  project: string | null;
  selected: SandboxItem | null;
  palette: PresetId;
  onHighlight: (role: RoleKey | null) => void;
}) {
  const v = useSyncExternalStore(store.subscribe, store.getView, store.getServerView);
  return (
    <section className="h-full overflow-y-auto rounded-lg border border-slate-200 bg-white p-3" aria-label="Equations, parameters and steps">
      <div className="mb-2 flex items-start gap-2">
        {selected?.serial ? (
          <span className="mt-px inline-flex shrink-0 items-center gap-1 rounded-md border border-indigo-200 bg-indigo-50 px-1.5 py-0.5 font-mono text-[11px] font-semibold tabular-nums text-indigo-700">
            {selected.serial}
            {selected.origCh !== undefined && <span className="font-normal text-indigo-500">#{selected.origCh}</span>}
          </span>
        ) : (
          <Sigma className="mt-0.5 h-4 w-4 shrink-0 text-indigo-500" aria-hidden />
        )}
        <h2 className="min-w-0 flex-1 text-sm font-semibold leading-snug text-slate-800">
          {v.title ? v.title.replace(/^\d{3}\.\s+/, "") : selected ? plainTitle(selected) : "Math panel"}
        </h2>
        <span
          className={cn("mt-1.5 h-2 w-2 shrink-0 rounded-full", v.active ? "bg-emerald-500" : "bg-slate-300")}
          role="img"
          aria-label={v.active ? "telemetry active" : "no telemetry"}
          title={v.active ? "Telemetry active" : "No telemetry"}
        />
      </div>
      {selected?.category && <p className="mb-2.5 text-[11px] font-medium text-slate-500">{selected.category}</p>}
      <ColourKey key={`legend ${runKey}`} roles={v.roles} palette={palette} onHighlight={onHighlight} />
      {v.errors.length > 0 && (
        <ul className="mb-3 space-y-1 rounded-lg border border-red-200 bg-red-50 p-2 text-xs text-red-700">
          {v.errors.map((e, i) => (
            <li key={i} className="flex gap-1.5">
              <AlertTriangle className="mt-0.5 h-3.5 w-3.5 shrink-0" /> {e}
            </li>
          ))}
        </ul>
      )}
      {v.active ? (
        <div className="grid grid-cols-[minmax(0,1fr)] gap-5 [&>*]:min-w-0">
          <div>
            <p className={HEADING}>Parameters</p>
            <ParamTable names={v.names} store={store} />
          </div>
          <div>
            <p className={HEADING}>Equations</p>
            <Equations items={v.equations} />
          </div>
          <div>
            <p className={HEADING}>Step by step</p>
            <Lines items={v.steps} />
          </div>
          {v.derivation.length > 0 && (
            <div>
              <p className={HEADING}>Derived equations, every step</p>
              <Lines items={v.derivation} />
            </div>
          )}
        </div>
      ) : (
        <Fallback key={`fallback ${runKey}`} project={project} selected={selected} />
      )}
    </section>
  );
}
