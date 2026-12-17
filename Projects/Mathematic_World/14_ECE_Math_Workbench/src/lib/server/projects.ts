// Project registry = the entries of 00_Project_Management/EE_Projects_TOC.json. Folders under
// Projects/ that are not in the TOC (old or inactive projects) are never listed or served.
import { existsSync, promises as fs } from "node:fs";
import path from "node:path";
import type { Chapter, Project, ProjectStatus } from "@/lib/types";
import { NEW_PROJECT_FOLDERS } from "@/lib/views";
import { PROJECT_NAME_RE, projectDir, TOC_REL, workspaceRoot } from "./workspace";

type Raw = Record<string, unknown>;

export class HttpError extends Error {
  constructor(
    public status: number,
    message: string,
  ) {
    super(message);
  }
}

const tocPath = () => path.join(/*turbopackIgnore: true*/ workspaceRoot(), TOC_REL);

async function readToc(): Promise<Raw[]> {
  const raw = JSON.parse(await fs.readFile(tocPath(), "utf8")) as unknown;
  if (!Array.isArray(raw)) throw new Error("EE_Projects_TOC.json is not a list of projects");
  return raw as Raw[];
}

// Serialize writes so two quick clicks can't interleave read-modify-write.
let queue: Promise<unknown> = Promise.resolve();
function mutateToc<T>(fn: (toc: Raw[]) => T): Promise<T> {
  const run = queue.then(async () => {
    const toc = await readToc();
    const out = fn(toc);
    const file = tocPath();
    const tmp = `${file}.${process.pid}.tmp`;
    await fs.writeFile(tmp, JSON.stringify(toc, null, 2) + "\n", "utf8");
    await fs.rename(tmp, file);
    return out;
  });
  queue = run.catch(() => undefined);
  return run;
}

function normalize(p: Raw): Project {
  const chapters: Chapter[] = (Array.isArray(p.chapters) ? (p.chapters as Raw[]) : []).map((c) => ({
    num: String(c.num ?? ""),
    title: String(c.title ?? ""),
    subchapters: (Array.isArray(c.subchapters) ? (c.subchapters as Raw[]) : []).map((s) => ({
      id: String(s.id ?? ""),
      title: String(s.title ?? ""),
      folderRef: typeof s.folderRef === "string" ? s.folderRef : undefined,
      done: s.done === true,
    })),
  }));
  const subs = chapters.flatMap((c) => c.subchapters);
  const name = String(p.name ?? "");
  return {
    id: String(p.id ?? name),
    name,
    rev: String(p.rev ?? "RevA"),
    status: p.status === "completed" ? "completed" : "active",
    chapters,
    done: subs.filter((s) => s.done).length,
    total: subs.length,
    onDisk: PROJECT_NAME_RE.test(name) && existsSync(projectDir(name)),
  };
}

export async function listProjects(): Promise<Project[]> {
  return (await readToc()).map(normalize).filter((p) => PROJECT_NAME_RE.test(p.name));
}

/** The isolation gate: a project-scoped request must name a project registered in the TOC. */
export async function requireProject(name: string | null | undefined): Promise<Project> {
  if (!name || !PROJECT_NAME_RE.test(name)) throw new HttpError(400, "A valid ?project= is required");
  const project = (await listProjects()).find((p) => p.name === name);
  if (!project) throw new HttpError(404, `Unknown project: ${name}`);
  return project;
}

export async function addProject(input: string): Promise<Project> {
  const name = input.trim().replace(/\s+/g, "_");
  if (!PROJECT_NAME_RE.test(name)) throw new HttpError(400, "Use 2–64 letters, digits, _ or - (spaces become _)");
  const created = await mutateToc((toc) => {
    if (toc.some((p) => String(p.name).toLowerCase() === name.toLowerCase())) throw new HttpError(409, `${name} already exists`);
    const entry: Raw = {
      id: `proj_${Date.now()}`,
      name,
      rev: "RevA",
      status: "active",
      chapters: [
        {
          num: "Chapter 1",
          title: "Specs, References & Simulation",
          subchapters: [
            { id: "1.1", title: "1.1 Requirements & Reference PDFs", folderRef: "01_Datasheets_and_References", done: false },
            { id: "1.2", title: "1.2 Calculations & Simulation", folderRef: "02_Simulations_and_Calculations", done: false },
            { id: "1.3", title: "1.3 Interactive Sandbox", folderRef: "09_Interactive_Sandboxes", done: false },
          ],
        },
      ],
    };
    toc.push(entry);
    return entry;
  });
  for (const f of NEW_PROJECT_FOLDERS) await fs.mkdir(path.join(projectDir(name), f), { recursive: true });
  return normalize(created);
}

export async function setStatus(name: string, status: ProjectStatus): Promise<Project> {
  await requireProject(name);
  return mutateToc((toc) => {
    const p = toc.find((x) => x.name === name)!;
    p.status = status;
    return normalize(p);
  });
}

export async function toggleSub(name: string, chIdx: number, subId: string): Promise<Project> {
  await requireProject(name);
  return mutateToc((toc) => {
    const p = toc.find((x) => x.name === name)!;
    const ch = (p.chapters as Raw[] | undefined)?.[chIdx];
    const sub = (ch?.subchapters as Raw[] | undefined)?.find((s) => s.id === subId);
    if (!sub) throw new HttpError(404, "Sub-chapter not found");
    sub.done = sub.done !== true;
    return normalize(p);
  });
}
