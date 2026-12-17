import { promises as fs } from "node:fs";
import path from "node:path";
import type {
  AgentComponent,
  CsvPreview,
  EngineeringData,
  FileEntry,
  ListedFile,
  TocData,
  TocProject,
} from "@/types/workspace";
import { getConfig } from "./config";
import { isLocked } from "./domains";
import { getScan } from "./workspace";

/** First path segment under Projects/ (or "workspace" for top-level files). */
function projectOf(rel: string): string {
  const parts = rel.split("/");
  return parts[0] === "Projects" && parts.length > 2 ? parts[1] : "workspace";
}

const listed = (f: FileEntry): ListedFile => ({
  path: f.path,
  name: path.posix.basename(f.path),
  size: f.size,
  mtime: f.mtime,
  project: projectOf(f.path),
});

const newest = (a: FileEntry, b: FileEntry) => b.mtime - a.mtime;
const CAP = 400;

export async function buildEngineering(): Promise<EngineeringData> {
  const { files } = await getScan();
  const by = (d: string) => files.filter((f) => f.domain === d).sort(newest);

  // 01: group by the folder directly under the datasheets root (ICs_and_Controllers, ...)
  const datasheets: Record<string, ListedFile[]> = {};
  for (const f of by("01")) {
    if (f.kind === "other" && !/\.(pdf|md|txt|html)$/i.test(f.path)) continue;
    const parts = f.path.split("/");
    const idx = parts.findIndex((p) => /Datasheets_and_References$/i.test(p));
    const cat = parts.length - idx > 2 ? parts[idx + 1] : "Uncategorised";
    (datasheets[cat] ??= []);
    if (datasheets[cat].length < CAP) datasheets[cat].push(listed(f));
  }

  const simFiles = by("02").filter((f) => /\.(slx|m|opj|py|mlx|mdl)$/i.test(f.path));
  const mSet = new Set(simFiles.filter((f) => f.path.endsWith(".m")).map((f) => f.path));
  const unpaired = simFiles
    .filter((f) => f.path.endsWith(".slx"))
    .filter((f) => {
      const dir = path.posix.dirname(f.path);
      const base = path.posix.basename(f.path, ".slx");
      return ![dir, path.posix.dirname(dir), path.posix.join(dir, "scripts"), path.posix.join(path.posix.dirname(dir), "scripts")].some(
        (d) => [`${base}.m`, `${base}_init.m`, `init_${base}.m`].some((n) => mSet.has(path.posix.join(d, n))),
      );
    })
    .map((f) => f.path);

  const ecadAll = by("03");
  const mfg = by("04");
  const releases = new Map<string, { project: string; rev: string; path: string; files: ListedFile[] }>();
  for (const f of mfg) {
    const m = /^(.*\/\d*_?Manufacturing_Outputs\/(Rev[^/]*))\//i.exec(f.path);
    if (!m || !isLocked(f.path)) continue;
    const r = releases.get(m[1]) ?? { project: projectOf(f.path), rev: m[2], path: m[1], files: [] };
    if (r.files.length < CAP) r.files.push(listed(f));
    releases.set(m[1], r);
  }

  const lab = by("06");
  return {
    datasheets,
    sims: { files: simFiles.slice(0, CAP).map(listed), unpaired },
    ecad: {
      projects: ecadAll.filter((f) => /\.kicad_pro$/i.test(f.path)).map(listed),
      files: ecadAll.filter((f) => f.kind === "ecad" || f.kind === "pdf").slice(0, CAP).map(listed),
    },
    releases: [...releases.values()],
    firmware: by("05").slice(0, CAP).map(listed),
    lab: {
      csv: lab.filter((f) => f.kind === "csv").slice(0, CAP).map(listed),
      thermal: lab.filter((f) => f.kind === "image").slice(0, CAP).map(listed),
      other: lab.filter((f) => f.kind !== "csv" && f.kind !== "image").slice(0, CAP).map(listed),
    },
  };
}

export async function buildToc(): Promise<TocData> {
  const { root } = getConfig();
  const { files } = await getScan();
  const markdown = files
    .filter((f) => /TOC.*\.md$/i.test(path.posix.basename(f.path)))
    .map((f) => ({ path: f.path, mtime: f.mtime }))
    .sort((a, b) => a.path.localeCompare(b.path));
  const jsonRel = "00_Project_Management/EE_Projects_TOC.json";
  try {
    const raw = JSON.parse(await fs.readFile(path.join(root, jsonRel), "utf8")) as unknown;
    const arr = Array.isArray(raw) ? raw : [];
    const projects: TocProject[] = arr.map((p: Record<string, unknown>, i) => {
      const chapters = (Array.isArray(p.chapters) ? p.chapters : []).map((c: Record<string, unknown>) => ({
        num: String(c.num ?? ""),
        title: String(c.title ?? ""),
        subchapters: (Array.isArray(c.subchapters) ? c.subchapters : []).map((s: Record<string, unknown>) => ({
          id: String(s.id ?? ""),
          title: String(s.title ?? ""),
          folderRef: typeof s.folderRef === "string" ? s.folderRef : undefined,
          done: s.done === true,
        })),
      }));
      const subs = chapters.flatMap((c) => c.subchapters);
      return {
        id: String(p.id ?? `project-${i}`),
        name: String(p.name ?? `Project ${i + 1}`),
        rev: typeof p.rev === "string" ? p.rev : undefined,
        chapters,
        done: subs.filter((s) => s.done).length,
        total: subs.length,
      };
    });
    return { jsonPath: jsonRel, projects, markdown };
  } catch (err) {
    return { jsonPath: null, projects: [], markdown, error: err instanceof Error ? err.message : "Could not read the TOC JSON" };
  }
}

export async function buildAgents(): Promise<AgentComponent[]> {
  const { root } = getConfig();
  const { files } = await getScan();
  const out: AgentComponent[] = [];
  let sniffed = 0;
  for (const f of files.filter((x) => x.domain === "09").sort(newest).slice(0, 600)) {
    const lower = f.path.toLowerCase();
    let category: AgentComponent["category"] = "Other";
    if (/eval/.test(lower)) category = "Evals";
    else if (/(^|[/_-])mcp/.test(lower)) category = "MCP server";
    else if (/langgraph|agent/.test(lower) && /\.py$/.test(lower)) category = "LangGraph agent";
    else if (/rag|datasheet/.test(lower)) category = "Datasheet RAG";
    else if (/(fastapi|api|backend|server)/.test(lower) && /\.py$/.test(lower)) category = "FastAPI backend";
    if (category === "Other" && /\.py$/.test(lower) && sniffed < 150) {
      sniffed++;
      try {
        const head = (await fs.readFile(path.join(root, f.path), "utf8")).slice(0, 4000);
        if (/fastapi/i.test(head)) category = "FastAPI backend";
        else if (/langgraph/i.test(head)) category = "LangGraph agent";
        else if (/\bmcp\b/i.test(head)) category = "MCP server";
      } catch {
        /* unreadable */
      }
    }
    out.push({ category, file: listed(f) });
  }
  return out;
}

const MAX_CSV_BYTES = 5 * 1024 * 1024;
const MAX_POINTS = 800;

/** Read-only CSV header + downsampled numeric rows for the waveform previewer. */
export async function readCsv(abs: string, rel: string): Promise<CsvPreview> {
  const fh = await fs.open(abs, "r");
  let text: string;
  let truncated = false;
  try {
    const st = await fh.stat();
    const buf = Buffer.alloc(Math.min(st.size, MAX_CSV_BYTES));
    await fh.read(buf, 0, buf.length, 0);
    truncated = st.size > MAX_CSV_BYTES;
    text = buf.toString("utf8");
  } finally {
    await fh.close();
  }
  const lines = text.split(/\r?\n/).filter((l) => l.trim());
  const delim = [",", ";", "\t"].sort((a, b) => lines[0].split(b).length - lines[0].split(a).length)[0];
  const isNum = (s: string) => s.trim() !== "" && Number.isFinite(Number(s));
  // oscilloscope exports often have metadata lines first: header = last non-numeric line before the data
  let start = lines.findIndex((l) => l.split(delim).filter(isNum).length >= Math.max(2, l.split(delim).length - 1));
  if (start < 0) start = 1;
  const header = start > 0 ? lines[start - 1].split(delim).map((c) => c.trim()) : [];
  const first = (lines[start] ?? "").split(delim);
  const columns = first.map((_, i) => header[i] || `col${i + 1}`);
  const data = lines.slice(start).map((l) => l.split(delim).map(Number));
  const step = Math.max(1, Math.ceil(data.length / MAX_POINTS));
  const rows = data.filter((_, i) => i % step === 0).map((r) => r.map((v) => (Number.isFinite(v) ? v : 0)));
  return { path: rel, columns, rows, totalRows: data.length, truncated };
}
