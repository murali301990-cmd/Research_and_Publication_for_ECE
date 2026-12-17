"use client";

import { Badge, Button } from "@/components/ui";
import { useWorkspace } from "@/components/dashboard/workspace-provider";
import { postJson } from "@/lib/client";
import { timeAgo } from "@/lib/format";
import { cn } from "@/lib/utils";
import type { WbChecklistItem, WbEvals, WbPlugins, WbProcesses, WbRagSearch, WbRagStatus, WbSecurity, WbTokens } from "@/types/workbench";
import { ArrowDown, CheckCircle2, Circle, Lock, ShieldAlert, ShieldCheck } from "lucide-react";
import { useEffect, useState } from "react";
import { useWorkbench } from "./workbench-provider";

const fmt = (n: number) => n.toLocaleString();

function Section({ title, children, note }: { title: string; children: React.ReactNode; note?: React.ReactNode }) {
  return (
    <section className="space-y-2">
      <div className="flex items-baseline justify-between gap-2">
        <h3 className="text-xs font-semibold uppercase tracking-wider text-muted-foreground">{title}</h3>
        {note && <span className="text-2xs text-muted-foreground">{note}</span>}
      </div>
      {children}
    </section>
  );
}
const Empty = ({ children }: { children: React.ReactNode }) => <p className="rounded-lg border border-dashed border-border p-3 text-xs text-muted-foreground">{children}</p>;

function Checklist({ items }: { items: WbChecklistItem[] }) {
  const done = items.filter((i) => i.done).length;
  return (
    <div className="space-y-1">
      <div className="h-1.5 overflow-hidden rounded-full bg-muted">
        <div className="h-full bg-success" style={{ width: `${items.length ? (done / items.length) * 100 : 0}%` }} />
      </div>
      <p className="text-2xs text-muted-foreground">{done} / {items.length} complete</p>
      <ul className="divide-y divide-border rounded-lg border border-border">
        {items.map((i) => (
          <li key={i.id} className="flex items-start gap-2 px-3 py-2 text-xs">
            {i.done ? <CheckCircle2 className="mt-0.5 h-3.5 w-3.5 shrink-0 text-success" /> : <Circle className="mt-0.5 h-3.5 w-3.5 shrink-0 text-muted-foreground" />}
            <span className="min-w-0">
              <span className="font-medium">{i.id} {i.topic}</span>
              <span className="block text-muted-foreground">{i.detail}</span>
            </span>
          </li>
        ))}
      </ul>
    </div>
  );
}

/** Fetch a workbench endpoint and refetch whenever the workspace index changes. */
function useJson<T>(url: string | null, pollMs?: number) {
  const { index } = useWorkspace();
  const stamp = index?.generatedAt ?? 0;
  const [data, setData] = useState<T | null>(null);
  const [tick, setTick] = useState(0);
  useEffect(() => {
    if (!url) return;
    let cancelled = false;
    fetch(url, { cache: "no-store" })
      .then((r) => r.json())
      .then((j: T) => !cancelled && setData(j))
      .catch(() => {});
    return () => {
      cancelled = true;
    };
  }, [url, stamp, tick]);
  useEffect(() => {
    if (!pollMs) return;
    const t = setInterval(() => setTick((n) => n + 1), pollMs);
    return () => clearInterval(t);
  }, [pollMs]);
  return { data, reload: () => setTick((n) => n + 1) };
}
export { useJson };

// ---------------------------------------------------------------- Background Processes
export function ProcessesPanel() {
  const { data } = useJson<WbProcesses>("/api/workbench/processes", 3000);
  if (!data) return <p className="text-sm text-muted-foreground">Sampling…</p>;
  return (
    <div className="space-y-6">
      <Section title="Dashboard jobs" note={`sampled ${new Date(data.sampledAt).toLocaleTimeString()}`}>
        <ul className="divide-y divide-border rounded-lg border border-border">
          {data.jobs.map((j) => (
            <li key={j.name} className="flex items-center gap-3 px-3 py-2 text-sm">
              <span className={cn("h-2 w-2 shrink-0 rounded-full", j.running ? "bg-success" : "bg-muted-foreground/40")} />
              <span className="min-w-0 flex-1">
                <span className="font-medium">{j.name}</span>
                <span className="block truncate text-xs text-muted-foreground">{j.detail}</span>
              </span>
              <Badge variant={j.running ? "success" : "outline"}>{j.running ? "running" : "idle"}</Badge>
            </li>
          ))}
        </ul>
      </Section>
      <Section title="EE & AI software running on this PC" note="tasklist, refreshes every 3 s">
        {data.error && <Empty>Could not read the process list: {data.error}</Empty>}
        {data.software.length === 0 ? (
          <Empty>None of MATLAB, LTspice, PSpice, KiCad, Acrobat, Excel, Word, VS Code, Python or Ollama is running.</Empty>
        ) : (
          <table className="w-full text-sm">
            <thead className="text-left text-xs text-muted-foreground">
              <tr><th className="py-1 font-medium">Software</th><th className="font-medium">Category</th><th className="text-right font-medium">Inst.</th><th className="text-right font-medium">RAM</th></tr>
            </thead>
            <tbody className="divide-y divide-border">
              {data.software.map((s) => (
                <tr key={s.software}>
                  <td className="py-1.5 font-medium">{s.software}</td>
                  <td className="text-xs text-muted-foreground">{s.category}</td>
                  <td className="text-right tabular-nums">{s.instances}</td>
                  <td className="text-right tabular-nums">{fmt(Math.round(s.ramMb))} MB</td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </Section>
    </div>
  );
}

// ---------------------------------------------------------------- Token Usage & Limit
export function TokensPanel() {
  const { project } = useWorkbench();
  const name = project?.name ?? "";
  const { data, reload } = useJson<WbTokens>(name ? `/api/workbench/tokens?project=${encodeURIComponent(name)}` : null);
  const [form, setForm] = useState({ agent: "Claude Code", query: "", input: "", output: "", limit: "" });
  const [msg, setMsg] = useState<string | null>(null);
  if (!data) return <p className="text-sm text-muted-foreground">Loading…</p>;
  const pct = data.limitTokens ? Math.min(100, (data.usedTokens / data.limitTokens) * 100) : null;
  return (
    <div className="space-y-6">
      <Section title={`Usage — ${data.project}`} note={data.source ?? "nothing logged yet"}>
        <div className="rounded-lg border border-border p-4">
          <p className="text-2xl font-semibold tabular-nums">{fmt(data.usedTokens)}<span className="ml-1 text-sm font-normal text-muted-foreground">/ {data.limitTokens ? fmt(data.limitTokens) : "no limit set"} tokens</span></p>
          {pct !== null && (
            <div className="mt-2 h-2 overflow-hidden rounded-full bg-muted">
              <div className={cn("h-full", pct > 90 ? "bg-destructive" : pct > 70 ? "bg-warning" : "bg-primary")} style={{ width: `${pct}%` }} />
            </div>
          )}
          <p className="mt-2 text-xs text-muted-foreground">Counts come only from what is logged below or by the Python workbench; agents do not report usage here on their own.</p>
        </div>
      </Section>
      {data.agents.length > 0 && (
        <Section title="By agent">
          <ul className="space-y-1.5">
            {data.agents.map((a) => (
              <li key={a.agent} className="text-xs">
                <div className="flex justify-between"><span className="font-medium">{a.agent}</span><span className="tabular-nums text-muted-foreground">{fmt(a.total)} · {a.searches} queries</span></div>
                <div className="mt-0.5 h-1.5 overflow-hidden rounded-full bg-muted"><div className="h-full bg-primary" style={{ width: `${data.usedTokens ? (a.total / data.usedTokens) * 100 : 0}%` }} /></div>
              </li>
            ))}
          </ul>
        </Section>
      )}
      <Section title="Log a query">
        <form
          className="grid grid-cols-2 gap-2"
          onSubmit={async (e) => {
            e.preventDefault();
            const r = await postJson<WbTokens>("/api/workbench/tokens", {
              project: name,
              agent: form.agent,
              query: form.query,
              input: Number(form.input) || 0,
              output: Number(form.output) || 0,
              limit: Number(form.limit) || undefined,
            });
            setMsg(r.error ?? "Logged.");
            if (!r.error) {
              setForm((f) => ({ ...f, query: "", input: "", output: "" }));
              reload();
            }
          }}
        >
          <select aria-label="Agent" value={form.agent} onChange={(e) => setForm({ ...form, agent: e.target.value })} className="col-span-2 h-9 rounded-lg border border-input bg-transparent px-2 text-sm">
            {["Claude Code", "Claude", "Google Antigravity", "Gemini CLI", "Cursor", "GitHub Copilot", "OpenAI Codex", "Local Ollama"].map((a) => <option key={a}>{a}</option>)}
          </select>
          <input aria-label="Query or task" placeholder="Query or task" value={form.query} onChange={(e) => setForm({ ...form, query: e.target.value })} className="col-span-2 h-9 rounded-lg border border-input bg-transparent px-3 text-sm" />
          <input aria-label="Input tokens" inputMode="numeric" placeholder="Input tokens" value={form.input} onChange={(e) => setForm({ ...form, input: e.target.value })} className="h-9 rounded-lg border border-input bg-transparent px-3 text-sm" />
          <input aria-label="Output tokens" inputMode="numeric" placeholder="Output tokens" value={form.output} onChange={(e) => setForm({ ...form, output: e.target.value })} className="h-9 rounded-lg border border-input bg-transparent px-3 text-sm" />
          <input aria-label="Token limit (optional)" inputMode="numeric" placeholder="New limit (optional)" value={form.limit} onChange={(e) => setForm({ ...form, limit: e.target.value })} className="h-9 rounded-lg border border-input bg-transparent px-3 text-sm" />
          <Button type="submit" size="sm" className="h-9">Log tokens</Button>
          {msg && <p className="col-span-2 text-xs text-muted-foreground" role="status">{msg}</p>}
        </form>
      </Section>
      {data.searches.length > 0 && (
        <Section title="History">
          <ul className="divide-y divide-border rounded-lg border border-border text-xs">
            {data.searches.slice(0, 50).map((s, i) => (
              <li key={i} className="flex gap-3 px-3 py-2">
                <span className="w-28 shrink-0 text-muted-foreground">{s.timestamp}</span>
                <span className="min-w-0 flex-1"><span className="font-medium">{s.agent}</span><span className="block truncate text-muted-foreground">{s.searchQuery}</span></span>
                <span className="shrink-0 tabular-nums">{fmt(s.totalTokens)}</span>
              </li>
            ))}
          </ul>
        </Section>
      )}
    </div>
  );
}

// ---------------------------------------------------------------- Task Plugins & MCP / Connectors
export function PluginsPanel({ connectorsOnly = false }: { connectorsOnly?: boolean }) {
  const { project } = useWorkbench();
  const { data } = useJson<WbPlugins>(`/api/workbench/plugins?project=${encodeURIComponent(project?.name ?? "")}`);
  if (!data) return <p className="text-sm text-muted-foreground">Loading…</p>;
  return (
    <div className="space-y-6">
      <Section title="MCP servers / connectors" note=".mcp.json">
        {data.mcp.length === 0 ? <Empty>No MCP servers configured in .mcp.json.</Empty> : (
          <ul className="divide-y divide-border rounded-lg border border-border">
            {data.mcp.map((s) => (
              <li key={s.scope + s.id} className="px-3 py-2 text-sm">
                <div className="flex items-center gap-2">
                  <span className="font-medium">{s.id}</span>
                  <Badge variant="outline">{s.scope}</Badge>
                  {s.scriptFound === false && <Badge variant="warning">script missing</Badge>}
                  {s.scriptFound === true && <Badge variant="success">script found</Badge>}
                </div>
                <code className="mt-0.5 block truncate text-2xs text-muted-foreground" title={s.command}>{s.command}</code>
              </li>
            ))}
          </ul>
        )}
      </Section>
      {!connectorsOnly && (
        <>
          <Section title="Agent skills" note=".claude/skills + .ai/skills">
            <div className="flex flex-wrap gap-1.5">
              {data.skills.map((s) => <Badge key={s.name} variant="secondary" title={s.path}>{s.name}</Badge>)}
              {data.skills.length === 0 && <Empty>No skills found.</Empty>}
            </div>
          </Section>
          <Section title={`Project plugins — ${project?.name ?? ""}`} note={data.pluginSource ?? "no active_plugins.json"}>
            {data.plugins.length === 0 ? <Empty>This project has no active_plugins.json yet (the Python workbench creates it when you save its plugin list).</Empty> : (
              <ul className="divide-y divide-border rounded-lg border border-border">
                {data.plugins.map((p) => (
                  <li key={p.id} className="flex items-center gap-2 px-3 py-2 text-sm">
                    <span className={cn("h-2 w-2 rounded-full", p.enabled ? "bg-success" : "bg-muted-foreground/40")} />
                    <span className="min-w-0 flex-1 truncate">{p.name}</span>
                    <Badge variant="outline">{p.type}</Badge>
                  </li>
                ))}
              </ul>
            )}
          </Section>
          <p className="text-xs text-muted-foreground">Claude plugin manifest (.claude-plugin/plugin.json): {data.claudePlugin ? "present" : "not found"}.</p>
        </>
      )}
    </div>
  );
}

// ---------------------------------------------------------------- Evals & Serving
function RagCard({ r }: { r: WbRagStatus }) {
  return (
    <div className="rounded-lg border border-border p-3 text-xs">
      <div className="flex items-center justify-between gap-2">
        <span className="text-sm font-medium">{r.title}</span>
        {r.lastEval ? <Badge variant={r.lastEval.passed ? "success" : "destructive"}>{r.lastEval.passed ? "eval passed" : "eval failed"}</Badge> : <Badge variant="outline">no eval yet</Badge>}
      </div>
      <p className="mt-1 text-muted-foreground">{r.folder} · {fmt(r.filesIndexed)} files · {fmt(r.chunks)} chunks · indexed {r.lastIndexed ? timeAgo(r.lastIndexed) : "never"}</p>
      {r.lastEval?.metrics && (
        <div className="mt-2 flex flex-wrap gap-1.5">
          {Object.entries(r.lastEval.metrics).map(([k, v]) => <Badge key={k} variant="secondary">{k} {v.toFixed(3)}</Badge>)}
        </div>
      )}
      {r.lastEval?.ran_at && <p className="mt-1 text-2xs text-muted-foreground">last run {r.lastEval.ran_at}{r.lastEval.seconds ? ` · ${r.lastEval.seconds}s` : ""}</p>}
    </div>
  );
}

export function EvalsPanel() {
  const { project } = useWorkbench();
  const { data } = useJson<WbEvals>(`/api/workbench/evals?project=${encodeURIComponent(project?.name ?? "")}`);
  if (!data) return <p className="text-sm text-muted-foreground">Loading…</p>;
  return (
    <div className="space-y-6">
      <Section title="Local model serving">
        <div className="flex items-center gap-2 rounded-lg border border-border p-3 text-sm">
          <span className={cn("h-2 w-2 rounded-full", data.ollama.reachable ? "bg-success" : "bg-muted-foreground/40")} />
          Ollama on 127.0.0.1:11434 — {data.ollama.reachable ? `${data.ollama.models.length} model(s): ${data.ollama.models.join(", ") || "none pulled"}` : "not running"}
        </div>
      </Section>
      <Section title="RAG evals">
        <div className="space-y-2">{data.rags.map((r) => <RagCard key={r.id} r={r} />)}</div>
      </Section>
      <Section title="08 Evals checklist" note={data.stateSource ?? "no evals_and_serving_state.json for this project"}>
        {data.evals.length ? <Checklist items={data.evals} /> : <Empty>No evals checklist saved for {project?.name}.</Empty>}
      </Section>
      <Section title="10 Fine-tuning & serving checklist">
        {data.serving.length ? <Checklist items={data.serving} /> : <Empty>No serving checklist saved for {project?.name}.</Empty>}
      </Section>
    </div>
  );
}

// ---------------------------------------------------------------- Security & Guardrails
const RULE_LABEL: Record<string, string> = {
  "filename-space": "Spaces in filenames",
  "unpaired-slx": ".slx without paired .m",
  "locked-release-modified": "Edits inside 04 Rev*/ (24 h)",
};

export function SecurityPanel() {
  const { project } = useWorkbench();
  const { data } = useJson<WbSecurity>(`/api/workbench/security?project=${encodeURIComponent(project?.name ?? "")}`);
  if (!data) return <p className="text-sm text-muted-foreground">Loading…</p>;
  return (
    <div className="space-y-6">
      <Section title="Active policies">
        <ul className="space-y-2">
          {data.policies.map((p) => (
            <li key={p.name} className="flex gap-2 rounded-lg border border-border p-3 text-xs">
              {p.status === "ENFORCED" ? <ShieldCheck className="h-4 w-4 shrink-0 text-success" /> : <ShieldAlert className="h-4 w-4 shrink-0 text-warning" />}
              <span><span className="text-sm font-medium">{p.name}</span> <Badge variant={p.status === "ENFORCED" ? "success" : "warning"}>{p.status}</Badge><span className="mt-0.5 block text-muted-foreground">{p.detail}</span></span>
            </li>
          ))}
        </ul>
      </Section>
      <Section title="Workspace Rule Linter" note={`${fmt(data.lintTotal)} finding(s), whole workspace`}>
        <div className="grid grid-cols-3 gap-2">
          {data.lint.map((l) => (
            <div key={l.rule} className={cn("rounded-lg border p-3", l.count ? (l.rule === "locked-release-modified" ? "border-destructive/40" : "border-warning/40") : "border-border")}>
              <p className="text-xl font-semibold tabular-nums">{fmt(l.count)}</p>
              <p className="text-2xs text-muted-foreground">{RULE_LABEL[l.rule] ?? l.rule}</p>
            </div>
          ))}
        </div>
        <a href="/dashboard/changes" className="inline-block text-xs text-primary hover:underline">See every finding in Live Changes & Rules →</a>
      </Section>
      <Section title={`04_Manufacturing_Outputs locks — ${project?.name ?? ""}`}>
        {data.releases.length === 0 ? <Empty>No Rev*/ release folders in this project yet.</Empty> : (
          <ul className="divide-y divide-border rounded-lg border border-border">
            {data.releases.map((r) => (
              <li key={r.path} className="flex items-center gap-2 px-3 py-2 text-xs">
                <Lock className="h-3.5 w-3.5 text-muted-foreground" />
                <span className="min-w-0 flex-1 truncate font-mono">{r.path}</span>
                <span className="text-muted-foreground">{r.files} files</span>
                <Badge variant={r.recentlyModified ? "destructive" : "success"}>{r.recentlyModified ? `${r.recentlyModified} edited <24 h` : "LOCKED"}</Badge>
              </li>
            ))}
          </ul>
        )}
      </Section>
      <Section title="Guardrails checklist" note={data.checklistSource ?? "no security_guardrails_state.json for this project"}>
        {data.checklist.length ? <Checklist items={data.checklist} /> : <Empty>No guardrails checklist saved for {project?.name}.</Empty>}
      </Section>
    </div>
  );
}

// ---------------------------------------------------------------- How It Flows
const FLOW: { id: string; title: string; detail: string }[] = [
  { id: "00", title: "Project Management", detail: "EE_Projects_TOC.json chapters, IDEAS_LOG.md, study plan (shared at the workspace root)" },
  { id: "01", title: "Datasheets & References", detail: "IC datasheets, passives/magnetics, app notes & standards → indexed by the RAGs" },
  { id: "02", title: "Simulations & Calculations", detail: "Simulink .slx paired with .m init scripts, SPICE, Python/MATLAB calcs" },
  { id: "03", title: "Hardware Design ECAD", detail: "KiCad schematics & PCB" },
  { id: "04", title: "Manufacturing Outputs", detail: "Rev*/ releases — read-only once released" },
  { id: "05", title: "Firmware & Embedded", detail: "Controller code for the hardware" },
  { id: "06/07", title: "Scope & Lab Verification", detail: "Raw scope CSV and thermal captures — read-only, previewed as waveforms" },
  { id: "08", title: "Study & Important Notes", detail: "IMPORTANT_*.md, LaTeX and manuscripts" },
  { id: "09", title: "Interactive Sandboxes", detail: "HTML/Canvas labs, Math_Animation_Examples — run live in the Sandbox Runner" },
  { id: "10", title: "AI Agents & Automation", detail: "RAG, MCP servers, LangGraph agents, evals & guardrails" },
  { id: "99", title: "Archive", detail: "Retired material; watched only when the archive toggle is on" },
];

export function FlowPanel() {
  return (
    <div className="space-y-5">
      <div className="rounded-lg border border-border bg-muted/40 p-3 text-xs leading-relaxed text-muted-foreground">
        <p className="font-medium text-foreground">How the dashboard stays live</p>
        Disk → <b>chokidar</b> watcher (whole workspace, ignores node_modules/.next/.git/__pycache__) → incremental index → <b>SSE /api/watch</b> → toasts, sidebar counts, TOC and file cards refresh within ~0.5 s.
        Open in Desktop App / Folder use Electron <code>shell</code> in the .exe and <code>explorer.exe</code> in a browser.
      </div>
      <ol className="space-y-0">
        {FLOW.map((s, i) => (
          <li key={s.id}>
            <div className="flex gap-3 rounded-lg border border-border p-3">
              <span className="flex h-8 w-11 shrink-0 items-center justify-center rounded-md bg-primary/10 font-mono text-xs font-semibold text-primary">{s.id}</span>
              <span><span className="text-sm font-medium">{s.title}</span><span className="block text-xs text-muted-foreground">{s.detail}</span></span>
            </div>
            {i < FLOW.length - 1 && <ArrowDown className="mx-auto my-0.5 h-3.5 w-3.5 text-muted-foreground" aria-hidden />}
          </li>
        ))}
      </ol>
    </div>
  );
}

// ---------------------------------------------------------------- RAG Lab
export function RagPanel() {
  const { data } = useJson<{ rags: WbRagStatus[] }>("/api/workbench/rag");
  const [rag, setRag] = useState<"ee" | "math">("ee");
  const [query, setQuery] = useState("");
  const [filter, setFilter] = useState("");
  const [busy, setBusy] = useState(false);
  const [result, setResult] = useState<WbRagSearch | null>(null);
  const cur = data?.rags.find((r) => r.id === rag);
  return (
    <div className="space-y-5">
      <div className="grid gap-2 sm:grid-cols-2">{data?.rags.map((r) => <RagCard key={r.id} r={r} />)}</div>
      <form
        className="space-y-2"
        onSubmit={async (e) => {
          e.preventDefault();
          setBusy(true);
          setResult(null);
          setResult(await postJson<WbRagSearch>("/api/workbench/rag", { rag, query, k: 6, filter }));
          setBusy(false);
        }}
      >
        <div className="flex gap-2">
          <select aria-label="RAG index" value={rag} onChange={(e) => { setRag(e.target.value as "ee" | "math"); setFilter(""); }} className="h-9 rounded-lg border border-input bg-transparent px-2 text-sm">
            <option value="ee">EE / Power Electronics</option>
            <option value="math">Mathematics</option>
          </select>
          {cur && cur.filterValues.length > 0 && (
            <select aria-label={`Filter by ${cur.filterName}`} value={filter} onChange={(e) => setFilter(e.target.value)} className="h-9 min-w-0 flex-1 rounded-lg border border-input bg-transparent px-2 text-sm">
              <option value="">All {cur.filterName}s</option>
              {cur.filterValues.map((v) => <option key={v} value={v}>{v}</option>)}
            </select>
          )}
        </div>
        <div className="flex gap-2">
          <input value={query} onChange={(e) => setQuery(e.target.value)} placeholder="Ask the datasheet / textbook index…" aria-label="RAG query" className="h-9 min-w-0 flex-1 rounded-lg border border-input bg-transparent px-3 text-sm" />
          <Button type="submit" size="sm" className="h-9" disabled={busy || !query.trim()}>{busy ? "Searching…" : "Search"}</Button>
        </div>
        <p className="text-2xs text-muted-foreground">Runs the workspace&apos;s own ee_rag_bridge.py in a local Python process (hybrid BM25 + dense). The first query loads the embedding model and can take a while.</p>
      </form>
      {result && !result.ok && <Empty>{result.error}</Empty>}
      {result?.ok && (
        <Section title={`${result.hits?.length ?? 0} hits`} note={result.total_ms ? `${result.total_ms} ms` : undefined}>
          <ul className="space-y-2">
            {result.hits?.map((h, i) => (
              <li key={i} className="rounded-lg border border-border p-3 text-xs">
                <div className="flex items-center justify-between gap-2"><span className="font-medium">{h.citation}</span><span className="tabular-nums text-muted-foreground">{Number(h.score).toFixed(3)}</span></div>
                {h.section && <p className="text-muted-foreground">{h.section}</p>}
                <p className="mt-1 line-clamp-5 whitespace-pre-wrap">{h.text}</p>
                {h.verify && (
                  <p className="mt-1 text-2xs text-muted-foreground">
                    Verification: {typeof h.verify.summary === "string" ? h.verify.summary : JSON.stringify(h.verify.summary)}
                  </p>
                )}
              </li>
            ))}
          </ul>
        </Section>
      )}
    </div>
  );
}
