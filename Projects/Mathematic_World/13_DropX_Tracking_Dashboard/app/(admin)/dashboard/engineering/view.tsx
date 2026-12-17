"use client";

import { useWorkspace } from "@/components/dashboard/workspace-provider";
import { PageHeader } from "@/components/layout/page-header";
import { Badge, Card, CardContent, CardDescription, CardHeader, CardTitle, EmptyState, Input } from "@/components/ui";
import { assetUrl, formatBytes, timeAgo } from "@/lib/format";
import { useApi } from "@/lib/use-api";
import { Waveform } from "@/components/dashboard/waveform";
import { cn } from "@/lib/utils";
import type { EngineeringData, ListedFile } from "@/types/workspace";
import { AlertTriangle, Lock, Search } from "lucide-react";
import { useMemo, useState } from "react";

const TABS = [
  { id: "datasheets", label: "Datasheets (01)" },
  { id: "sims", label: "Simulations (02)" },
  { id: "hardware", label: "ECAD & Releases (03/04)" },
  { id: "lab", label: "Firmware & Lab (05/06)" },
] as const;
type Tab = (typeof TABS)[number]["id"];

function FileList({ files, empty = "Nothing indexed yet." }: { files: ListedFile[]; empty?: string }) {
  if (files.length === 0) return <p className="text-sm text-muted-foreground">{empty}</p>;
  return (
    <ul className="max-h-80 divide-y divide-border overflow-y-auto">
      {files.map((f) => (
        <li key={f.path} className="flex items-center gap-2 py-1.5 text-xs">
          <Badge variant="outline" className="shrink-0">{f.project}</Badge>
          <span className="min-w-0 flex-1 truncate font-mono" title={f.path}>{f.name}</span>
          <span className="shrink-0 text-muted-foreground">{formatBytes(f.size)}</span>
          <span className="hidden shrink-0 text-muted-foreground sm:inline">{timeAgo(f.mtime)}</span>
        </li>
      ))}
    </ul>
  );
}


export function EngineeringView() {
  const { data, error } = useApi<EngineeringData>("/api/workspace/engineering");
  const { index } = useWorkspace();
  const [tab, setTab] = useState<Tab>("datasheets");
  const [q, setQ] = useState("");
  const [csvPath, setCsvPath] = useState<string | null>(null);

  const needle = q.trim().toLowerCase();
  const sheets = useMemo(() => {
    if (!data) return [];
    return Object.entries(data.datasheets).map(([cat, files]) => [cat, files.filter((f) => !needle || f.path.toLowerCase().includes(needle))] as const);
  }, [data, needle]);

  return (
    <div className="space-y-6">
      <PageHeader title="Simulations & Hardware" description="Datasheets, Simulink/MATLAB models, ECAD projects, locked releases, firmware and lab captures. Everything here is read-only." />
      {error && <EmptyState title="Could not load the index" description={error} />}
      <div className="flex flex-wrap gap-2" role="tablist">
        {TABS.map((t) => (
          <button key={t.id} role="tab" aria-selected={tab === t.id} onClick={() => setTab(t.id)} className={cn("rounded-full border px-3.5 py-1.5 text-xs font-medium", tab === t.id ? "border-primary bg-primary text-primary-foreground" : "border-border text-muted-foreground hover:text-foreground")}>
            {t.label}
          </button>
        ))}
      </div>

      {tab === "datasheets" && (
        <div className="space-y-4">
          <Input icon={<Search className="h-4 w-4" />} placeholder="Search datasheets, app notes, standards…" value={q} onChange={(e) => setQ(e.target.value)} aria-label="Search datasheets" />
          {sheets.length === 0 ? (
            <EmptyState title="No datasheets indexed" description="PDFs placed in a Datasheets_and_References folder appear here (grouped by ICs_and_Controllers, Passives_and_Magnetics, App_Notes_and_Standards…)." />
          ) : (
            <div className="grid gap-4 lg:grid-cols-2">
              {sheets.map(([cat, files]) => (
                <Card key={cat}>
                  <CardHeader><CardTitle>{cat.replace(/_/g, " ")}</CardTitle><CardDescription>{files.length} file(s)</CardDescription></CardHeader>
                  <CardContent><FileList files={files} empty="No match." /></CardContent>
                </Card>
              ))}
            </div>
          )}
        </div>
      )}

      {tab === "sims" && data && (
        <div className="grid gap-4 lg:grid-cols-3">
          <Card className="lg:col-span-2">
            <CardHeader><CardTitle>Models &amp; scripts</CardTitle><CardDescription>.slx · .m · .opj · .py (newest first)</CardDescription></CardHeader>
            <CardContent><FileList files={data.sims.files} /></CardContent>
          </Card>
          <Card>
            <CardHeader>
              <CardTitle className="flex items-center gap-2"><AlertTriangle className="h-4 w-4 text-warning" />Unpaired .slx</CardTitle>
              <CardDescription>No matching &lt;name&gt;.m / _init.m script</CardDescription>
            </CardHeader>
            <CardContent>
              {data.sims.unpaired.length === 0 ? <p className="text-sm text-success">Every model has an init script.</p> : (
                <ul className="max-h-80 space-y-1 overflow-y-auto font-mono text-xs">
                  {data.sims.unpaired.map((p) => <li key={p} className="truncate" title={p}>{p.split("/").pop()}</li>)}
                </ul>
              )}
            </CardContent>
          </Card>
        </div>
      )}

      {tab === "hardware" && data && (
        <div className="grid gap-4 lg:grid-cols-2">
          <Card>
            <CardHeader><CardTitle>KiCad projects</CardTitle><CardDescription>{data.ecad.projects.length} .kicad_pro</CardDescription></CardHeader>
            <CardContent><FileList files={data.ecad.projects} empty="No KiCad projects yet." /></CardContent>
          </Card>
          <Card>
            <CardHeader><CardTitle className="flex items-center gap-2"><Lock className="h-4 w-4" />Manufacturing releases</CardTitle><CardDescription>Rev*/ folders are LOCKED — the dashboard never writes here</CardDescription></CardHeader>
            <CardContent className="space-y-4">
              {data.releases.length === 0 ? <p className="text-sm text-muted-foreground">No Rev* releases yet.</p> : data.releases.map((r) => (
                <div key={r.path}>
                  <p className="flex items-center gap-2 text-sm font-semibold"><Badge variant="destructive">LOCKED</Badge>{r.project} · {r.rev}</p>
                  <FileList files={r.files} />
                </div>
              ))}
            </CardContent>
          </Card>
        </div>
      )}

      {tab === "lab" && data && (
        <div className="grid gap-4 lg:grid-cols-2">
          <Card>
            <CardHeader><CardTitle>Firmware &amp; embedded</CardTitle><CardDescription>{data.firmware.length} file(s)</CardDescription></CardHeader>
            <CardContent><FileList files={data.firmware} empty="No firmware files yet." /></CardContent>
          </Card>
          <Card>
            <CardHeader><CardTitle>Raw scope CSVs</CardTitle><CardDescription>Select one to preview the waveform</CardDescription></CardHeader>
            <CardContent className="space-y-3">
              {data.lab.csv.length === 0 ? <p className="text-sm text-muted-foreground">No CSV captures yet.</p> : (
                <ul className="max-h-40 divide-y divide-border overflow-y-auto">
                  {data.lab.csv.map((f) => (
                    <li key={f.path}>
                      <button onClick={() => setCsvPath(f.path)} className={cn("flex w-full items-center gap-2 py-1.5 text-left text-xs hover:bg-muted/60", csvPath === f.path && "bg-primary/5")}>
                        <span className="min-w-0 flex-1 truncate font-mono">{f.name}</span><span className="text-muted-foreground">{formatBytes(f.size)}</span>
                      </button>
                    </li>
                  ))}
                </ul>
              )}
              {csvPath && <Waveform path={csvPath} />}
            </CardContent>
          </Card>
          <Card className="lg:col-span-2">
            <CardHeader><CardTitle>Thermal captures &amp; images</CardTitle><CardDescription>{data.lab.thermal.length} image(s)</CardDescription></CardHeader>
            <CardContent>
              {data.lab.thermal.length === 0 ? <p className="text-sm text-muted-foreground">No thermal captures yet.</p> : (
                <div className="grid grid-cols-2 gap-3 sm:grid-cols-4 lg:grid-cols-6">
                  {data.lab.thermal.slice(0, 24).map((f) => (
                    <figure key={f.path}>
                      {/* eslint-disable-next-line @next/next/no-img-element -- local API asset */}
                      <img src={assetUrl(f.path)} alt={f.name} loading="lazy" className="aspect-video w-full rounded-md border border-border object-cover" />
                      <figcaption className="truncate pt-1 text-xs text-muted-foreground">{f.name}</figcaption>
                    </figure>
                  ))}
                </div>
              )}
            </CardContent>
          </Card>
        </div>
      )}
      {!data && !error && <p className="text-sm text-muted-foreground">Indexing… {index ? "" : "(connecting)"}</p>}
    </div>
  );
}
