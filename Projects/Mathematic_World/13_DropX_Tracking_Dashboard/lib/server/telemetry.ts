// Header pills of the Workbench: background jobs, token log, MCP/skills, evals & serving,
// security guardrails and RAG status. Everything is read from local files or 127.0.0.1 only;
// a missing state file shows as "nothing logged yet", never as sample numbers.
import { execFile } from "node:child_process";
import { promises as fs } from "node:fs";
import path from "node:path";
import type {
  WbChecklistItem,
  WbEvals,
  WbMcpServer,
  WbPlugins,
  WbProcesses,
  WbRagStatus,
  WbSecurity,
  WbTokenEntry,
  WbTokens,
} from "@/types/workbench";
import { getConfig } from "./config";
import { getHub } from "./watcher";
import { getScan, lintFiles } from "./workspace";
import { ragWorkerAlive } from "./rag-worker";

type Raw = Record<string, unknown>;
const PROJECT_NAME_RE = /^[A-Za-z0-9][A-Za-z0-9_\-]{1,63}$/;

async function readJson(rel: string): Promise<unknown | undefined> {
  try {
    return JSON.parse(await fs.readFile(path.join(getConfig().root, rel), "utf8"));
  } catch {
    return undefined;
  }
}
async function exists(rel: string) {
  try {
    await fs.access(path.join(getConfig().root, rel));
    return true;
  } catch {
    return false;
  }
}
const aiDir = (project: string) => `Projects/${project}/10_AI_Agents_and_Automation`;
export const validProject = (p: string) => PROJECT_NAME_RE.test(p);

// ---------------------------------------------------------------- background processes
const SOFTWARE: Record<string, [string, string]> = {
  "matlab.exe": ["MATLAB / Simulink", "Simulation & Control"],
  "ltspice.exe": ["LTspice", "SPICE Circuit Sim"],
  "xvii.exe": ["LTspice XVII", "SPICE Circuit Sim"],
  "capture.exe": ["PSpice / OrCAD Capture", "SPICE Circuit Sim"],
  "pspice.exe": ["PSpice Simulator", "SPICE Circuit Sim"],
  "kicad.exe": ["KiCad EDA", "ECAD Schematic & PCB"],
  "eeschema.exe": ["KiCad Schematic", "ECAD Schematic & PCB"],
  "pcbnew.exe": ["KiCad PCB Editor", "ECAD Schematic & PCB"],
  "acrobat.exe": ["Adobe Acrobat", "Datasheets & IEEE PDFs"],
  "acrord32.exe": ["Adobe Acrobat Reader", "Datasheets & IEEE PDFs"],
  "excel.exe": ["Microsoft Excel", "BOM & Calculations"],
  "winword.exe": ["Microsoft Word", "Reports & Docs"],
  "python.exe": ["Python / AI Backend", "RAG, MCP & Evals"],
  "pythonw.exe": ["Python Workbench", "PyWebView App"],
  "code.exe": ["VS Code", "Code & Firmware"],
  "ollama.exe": ["Ollama Local LLM", "Local model serving"],
};

let procCache: { at: number; data: WbProcesses } | null = null;

function tasklist(): Promise<{ image: string; memKb: number }[]> {
  if (process.platform !== "win32") return Promise.resolve([]);
  return new Promise((resolve, reject) => {
    execFile("tasklist", ["/fo", "csv", "/nh"], { windowsHide: true, timeout: 4000, maxBuffer: 4 << 20 }, (err, out) => {
      if (err) return reject(err);
      const rows = out
        .split(/\r?\n/)
        .map((line) => line.match(/"([^"]*)"/g)?.map((c) => c.slice(1, -1)) ?? [])
        .filter((c) => c.length >= 5)
        .map((c) => ({ image: c[0].toLowerCase(), memKb: Number(c[4].replace(/[^\d]/g, "")) || 0 }));
      resolve(rows);
    });
  });
}

export async function readProcesses(): Promise<WbProcesses> {
  if (procCache && Date.now() - procCache.at < 2500) return procCache.data;
  const hub = getHub();
  const jobs = [
    { name: "chokidar watcher", detail: `whole workspace · since ${new Date(hub.startedAt).toLocaleTimeString()}`, running: hub.status.watching },
    { name: "SSE live stream", detail: `${hub.clients} open connection(s) on /api/watch`, running: hub.clients > 0 },
    { name: "git poller", detail: hub.status.gitAvailable ? "every 5 s" : "workspace root is not a git repository", running: hub.gitTimer !== null },
    { name: "RAG search worker", detail: "python ee_rag_bridge (starts on first RAG Lab query)", running: ragWorkerAlive() },
  ];
  let error: string | undefined;
  const grouped = new Map<string, { software: string; category: string; instances: number; ramMb: number }>();
  try {
    for (const p of await tasklist()) {
      const sw = SOFTWARE[p.image];
      if (!sw) continue;
      const g = grouped.get(sw[0]) ?? { software: sw[0], category: sw[1], instances: 0, ramMb: 0 };
      g.instances++;
      g.ramMb = Math.round((g.ramMb + p.memKb / 1024) * 10) / 10;
      grouped.set(sw[0], g);
    }
  } catch (err) {
    error = err instanceof Error ? err.message : "tasklist failed";
  }
  const software = [...grouped.values()].sort((a, b) => b.ramMb - a.ramMb);
  const data: WbProcesses = {
    jobs,
    software,
    running: jobs.filter((j) => j.running).length + software.reduce((n, s) => n + s.instances, 0),
    sampledAt: Date.now(),
    error,
  };
  procCache = { at: Date.now(), data };
  return data;
}

// ---------------------------------------------------------------- tokens
const num = (v: unknown) => (typeof v === "number" && Number.isFinite(v) ? v : Number(v) || 0);

export async function readTokens(project: string): Promise<WbTokens> {
  const rel = `${aiDir(project)}/agent_token_usage.json`;
  const data = (await readJson(rel)) as Raw | undefined;
  if (data && Array.isArray(data.searches)) {
    const searches: WbTokenEntry[] = (data.searches as Raw[]).map((s) => ({
      timestamp: String(s.timestamp ?? ""),
      agent: String(s.agent ?? "Other"),
      searchQuery: String(s.searchQuery ?? ""),
      inputTokens: num(s.inputTokens),
      outputTokens: num(s.outputTokens),
      totalTokens: num(s.totalTokens) || num(s.inputTokens) + num(s.outputTokens),
    }));
    const by = new Map<string, { agent: string; total: number; searches: number }>();
    for (const s of searches) {
      const a = by.get(s.agent) ?? { agent: s.agent, total: 0, searches: 0 };
      a.total += s.totalTokens;
      a.searches++;
      by.set(s.agent, a);
    }
    return {
      project,
      source: rel,
      limitTokens: num(data.limitTokens) || null,
      usedTokens: searches.reduce((n, s) => n + s.totalTokens, 0),
      agents: [...by.values()].sort((a, b) => b.total - a.total),
      searches,
    };
  }
  // fall back to the workspace-wide log the Python workbench keeps
  const wsRel = "00_Project_Management/AI_Token_Usage_Log.json";
  const ws = (await readJson(wsRel)) as Raw | undefined;
  if (ws && Array.isArray(ws.sessions)) {
    const searches: WbTokenEntry[] = (ws.sessions as Raw[]).map((s) => ({
      timestamp: String(s.date ?? ""),
      agent: String(s.model ?? "Other"),
      searchQuery: String(s.task ?? ""),
      inputTokens: 0,
      outputTokens: 0,
      totalTokens: num(s.tokens),
    }));
    return {
      project,
      source: wsRel,
      limitTokens: num(ws.limitTokens) || null,
      usedTokens: num(ws.usedTokens) || searches.reduce((n, s) => n + s.totalTokens, 0),
      agents: [],
      searches,
    };
  }
  return { project, source: null, limitTokens: null, usedTokens: 0, agents: [], searches: [] };
}

/** Same file format as ee_desktop_app.log_agent_search_tokens, so both apps share one log. */
export async function logTokens(project: string, entry: { agent: string; query: string; input: number; output: number; limit?: number }) {
  const rel = `${aiDir(project)}/agent_token_usage.json`;
  const abs = path.join(getConfig().root, rel);
  const prev = ((await readJson(rel)) as Raw | undefined) ?? {};
  const searches = Array.isArray(prev.searches) ? (prev.searches as Raw[]) : [];
  const now = new Date();
  const pad = (n: number) => String(n).padStart(2, "0");
  const input = Math.max(0, Math.round(entry.input));
  const output = Math.max(0, Math.round(entry.output));
  if (input + output > 0) {
    searches.unshift({
      timestamp: `${now.getFullYear()}-${pad(now.getMonth() + 1)}-${pad(now.getDate())} ${pad(now.getHours())}:${pad(now.getMinutes())}`,
      agent: entry.agent,
      searchQuery: entry.query.trim() || "ECE Design Query",
      inputTokens: input,
      outputTokens: output,
      totalTokens: input + output,
    });
  }
  const payload = {
    limitTokens: entry.limit && entry.limit > 0 ? Math.round(entry.limit) : num(prev.limitTokens) || 1_000_000,
    agents: Array.isArray(prev.agents) ? prev.agents : [],
    searches,
  };
  await fs.mkdir(path.dirname(abs), { recursive: true });
  await fs.writeFile(abs, JSON.stringify(payload, null, 2) + "\n", "utf8");
  return readTokens(project);
}

// ---------------------------------------------------------------- MCP, skills, plugins
async function mcpFrom(rel: string, scope: WbMcpServer["scope"]): Promise<WbMcpServer[]> {
  const j = (await readJson(rel)) as { mcpServers?: Record<string, { command?: string; args?: string[] }> } | undefined;
  const servers = j?.mcpServers ?? {};
  const { root } = getConfig();
  return Promise.all(
    Object.entries(servers).map(async ([id, s]) => {
      const args = Array.isArray(s.args) ? s.args.map(String) : [];
      const script = args.find((a) => /\.(py|js|mjs|cjs)$/i.test(a));
      let scriptFound: boolean | null = null;
      if (script) {
        const abs = path.isAbsolute(script) ? script : path.join(root, path.dirname(rel), script);
        scriptFound = await fs.access(abs).then(() => true, () => false);
      }
      return { id, command: [s.command ?? "", ...args].join(" ").trim(), scope, scriptFound };
    }),
  );
}

export async function readPlugins(project: string): Promise<WbPlugins> {
  const { root } = getConfig();
  const mcp = [...(await mcpFrom(".mcp.json", "workspace")), ...(validProject(project) ? await mcpFrom(`Projects/${project}/.mcp.json`, "project") : [])];
  const skills = new Map<string, string>();
  for (const dir of [".claude/skills", ".ai/skills"]) {
    try {
      for (const e of await fs.readdir(path.join(/*turbopackIgnore: true*/ root, dir), { withFileTypes: true })) {
        if (e.isDirectory() && !skills.has(e.name) && (await exists(`${dir}/${e.name}/SKILL.md`))) skills.set(e.name, `${dir}/${e.name}/SKILL.md`);
      }
    } catch {
      /* no skills folder */
    }
  }
  const pluginRel = validProject(project) ? `${aiDir(project)}/active_plugins.json` : null;
  const list = pluginRel ? ((await readJson(pluginRel)) as Raw[] | undefined) : undefined;
  return {
    mcp,
    skills: [...skills].map(([name, p]) => ({ name, path: p })).sort((a, b) => a.name.localeCompare(b.name)),
    plugins: Array.isArray(list)
      ? list.map((p) => ({ id: String(p.id ?? ""), type: String(p.type ?? ""), name: String(p.name ?? p.id ?? ""), enabled: p.enabled === true }))
      : [],
    pluginSource: Array.isArray(list) ? pluginRel : null,
    claudePlugin: await exists(".claude-plugin/plugin.json"),
  };
}

// ---------------------------------------------------------------- evals, serving, RAG status
function checklist(v: unknown, detailKey: string): WbChecklistItem[] {
  return Array.isArray(v)
    ? (v as Raw[]).map((i) => ({ id: String(i.id ?? ""), topic: String(i.topic ?? ""), detail: String(i[detailKey] ?? ""), done: i.done === true }))
    : [];
}

async function countLines(abs: string): Promise<number> {
  try {
    const buf = await fs.readFile(abs);
    let n = 0;
    for (let i = 0; i < buf.length; i++) if (buf[i] === 10) n++;
    return n;
  } catch {
    return 0;
  }
}
async function countFiles(abs: string): Promise<number> {
  try {
    const entries = await fs.readdir(abs, { withFileTypes: true, recursive: true });
    return entries.filter((e) => e.isFile()).length;
  } catch {
    return 0;
  }
}

const RAGS = [
  { id: "math" as const, dir: "Projects/math_rag", title: "Mathematics RAG", filter: "topic" },
  { id: "ee" as const, dir: "Projects/ee_pe_rag", title: "Electrical & Power Electronics RAG", filter: "topology" },
];

let ragCache: { at: number; data: WbRagStatus[] } | null = null;

/** chunks.jsonl can be large, so the status is cached for 30 s (pills refresh on every live change). */
export async function readRagStatus(): Promise<WbRagStatus[]> {
  if (ragCache && Date.now() - ragCache.at < 30_000) return ragCache.data;
  const data = await computeRagStatus();
  ragCache = { at: Date.now(), data };
  return data;
}

async function computeRagStatus(): Promise<WbRagStatus[]> {
  const { root } = getConfig();
  return Promise.all(
    RAGS.map(async (r) => {
      const abs = path.join(/*turbopackIgnore: true*/ root, r.dir);
      const manifest = (await readJson(`${r.dir}/db/manifest.json`)) as unknown;
      const chunksStat = await fs.stat(path.join(abs, "chunks.jsonl")).catch(() => null);
      let filterValues: string[] = [];
      try {
        const ingest = await fs.readFile(path.join(abs, "ingest.py"), "utf8");
        const block = ingest.match(/^(?:TOPICS|TOPOLOGIES)\s*=\s*\{([\s\S]*?)^\}/m);
        if (block) filterValues = [...block[1].matchAll(/^\s*"(\w+)"\s*:/gm)].map((m) => m[1]);
      } catch {
        /* no ingest.py */
      }
      return {
        id: r.id,
        title: r.title,
        folder: r.dir,
        exists: await exists(r.dir),
        filesIndexed: manifest && typeof manifest === "object" ? Object.keys(manifest as object).length : 0,
        chunks: chunksStat ? await countLines(path.join(abs, "chunks.jsonl")) : 0,
        dataFiles: await countFiles(path.join(abs, "data")),
        lastIndexed: chunksStat?.mtimeMs ?? null,
        filterName: r.filter,
        filterValues,
        lastEval: ((await readJson(`${r.dir}/eval_last.json`)) as WbRagStatus["lastEval"]) ?? null,
      };
    }),
  );
}

async function probeOllama(): Promise<WbEvals["ollama"]> {
  try {
    const res = await fetch("http://127.0.0.1:11434/api/tags", { signal: AbortSignal.timeout(800) });
    const j = (await res.json()) as { models?: { name?: string }[] };
    return { reachable: res.ok, models: (j.models ?? []).map((m) => String(m.name ?? "")).filter(Boolean) };
  } catch {
    return { reachable: false, models: [] };
  }
}

export async function readEvals(project: string): Promise<WbEvals> {
  const rel = validProject(project) ? `${aiDir(project)}/evals_and_serving_state.json` : null;
  const state = rel ? ((await readJson(rel)) as Raw | undefined) : undefined;
  const [rags, ollama] = await Promise.all([readRagStatus(), probeOllama()]);
  return {
    stateSource: state ? rel : null,
    evals: checklist(state?.evals_08, "ee_map"),
    serving: checklist(state?.serving_10, "ee_map"),
    rags,
    ollama,
  };
}

// ---------------------------------------------------------------- security & guardrails
export async function readSecurity(project: string): Promise<WbSecurity> {
  const { files } = await getScan();
  const { total, perRule } = lintFiles(files, Date.now());
  const releases: WbSecurity["releases"] = [];
  if (validProject(project)) {
    const base = `Projects/${project}/04_Manufacturing_Outputs/`;
    const byRev = new Map<string, { files: number; recent: number }>();
    for (const f of files) {
      if (!f.path.startsWith(base)) continue;
      const rev = f.path.slice(base.length).split("/")[0];
      if (!/^Rev/i.test(rev) || f.path.slice(base.length).indexOf("/") < 0) continue;
      const r = byRev.get(rev) ?? { files: 0, recent: 0 };
      r.files++;
      if (Date.now() - f.mtime < 86_400_000) r.recent++;
      byRev.set(rev, r);
    }
    for (const [rev, r] of byRev) releases.push({ path: base + rev, files: r.files, recentlyModified: r.recent });
  }
  const rel = validProject(project) ? `${aiDir(project)}/security_guardrails_state.json` : null;
  const state = rel ? ((await readJson(rel)) as Raw | undefined) : undefined;
  const lintRules = ["filename-space", "unpaired-slx", "locked-release-modified"];
  return {
    policies: [
      { name: "Workspace Boundary Lock", status: "ENFORCED", detail: "Every file API resolves paths inside the workspace root (no .., drive letters or symlink escapes)." },
      { name: "Executable Launch Blocklist", status: "ENFORCED", detail: "Open in Desktop App refuses .exe .bat .cmd .ps1 .vbs .js .hta .msi .scr .reg .com .lnk." },
      { name: "Manufacturing Rev* Protection", status: releases.some((r) => r.recentlyModified > 0) ? "WARN" : "ENFORCED", detail: "The dashboard never writes to 04_Manufacturing_Outputs/Rev*/ or 06 raw captures; edits there in the last 24 h are flagged." },
    ],
    lint: lintRules.map((rule) => ({ rule, count: perRule[rule] ?? 0 })),
    lintTotal: total,
    releases,
    checklist: checklist(state?.items, "detail"),
    checklistSource: state ? rel : null,
  };
}
