"use client";

import { FileViewer } from "@/components/dashboard/file-viewer";
import { TopicDialog } from "@/components/dashboard/topic-dialog";
import { Waveform } from "@/components/dashboard/waveform";
import { useWorkspace } from "@/components/dashboard/workspace-provider";
import { Badge, Button, Card, CardContent, EmptyState } from "@/components/ui";
import { openInDesktop, postJson, showInFolder } from "@/lib/client";
import { assetUrl, formatBytes, timeAgo } from "@/lib/format";
import { cn } from "@/lib/utils";
import type { WbFile, WbFolderFiles, WbProject } from "@/types/workbench";
import {
  AlertTriangle,
  CheckCircle2,
  Circle,
  ExternalLink,
  Eye,
  FileText,
  FolderOpen,
  ImageIcon,
  Lightbulb,
  Lock,
  MonitorPlay,
  Search,
} from "lucide-react";
import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { toast } from "sonner";
import { useJson } from "./panels";
import { useWorkbench } from "./workbench-provider";

const TEXT_PREVIEW = new Set([".md", ".txt", ".m", ".py", ".json", ".csv", ".tex", ".ts", ".tsx", ".js", ".yml", ".yaml", ".log", ".cir", ".net", ".sp"]);
const PAGE = 240;

async function act(p: Promise<{ ok?: boolean; error?: string }>) {
  const r = await p;
  if (r.error || r.ok === false) toast.error(r.error ?? "Could not open");
}

// ---------------------------------------------------------------- Project & Sub-Project TOC card
function TocCard({ project }: { project: WbProject }) {
  const { toggleSub, setFolder, folders } = useWorkbench();
  const count = (ref?: string) => folders.find((f) => f.name === ref)?.files;
  return (
    <Card>
      <CardContent className="space-y-4 pt-5">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <h2 className="text-base font-semibold">
            {project.name} <span className="font-normal text-muted-foreground">({project.rev})</span>
          </h2>
          <Badge variant={project.done === project.total && project.total ? "success" : "default"}>
            {project.done} / {project.total} Sub-Chapters Complete
          </Badge>
        </div>
        {project.chapters.length === 0 ? (
          <p className="text-sm text-muted-foreground">No chapters in EE_Projects_TOC.json for this project yet.</p>
        ) : (
          <div className="grid gap-3 md:grid-cols-2">
            {project.chapters.map((c, ci) => (
              <div key={ci} className="rounded-lg border border-border p-3">
                <p className="text-2xs font-semibold uppercase tracking-widest text-primary">{c.num}</p>
                <p className="text-sm font-medium">{c.title}</p>
                <ul className="mt-2 space-y-1">
                  {c.subchapters.map((s) => {
                    const n = count(s.folderRef);
                    return (
                      <li key={s.id} className="flex items-start gap-2 text-xs">
                        <button
                          onClick={() => void toggleSub(ci, s.id)}
                          aria-pressed={s.done}
                          aria-label={`${s.done ? "Mark not done" : "Mark done"}: ${s.title}`}
                          className="mt-px shrink-0 rounded-full focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
                        >
                          {s.done ? <CheckCircle2 className="h-4 w-4 text-success" /> : <Circle className="h-4 w-4 text-muted-foreground hover:text-primary" />}
                        </button>
                        <span className={cn("min-w-0 flex-1", s.done && "text-muted-foreground")}>{s.title}</span>
                        {s.folderRef && (
                          <button
                            onClick={() => setFolder(s.folderRef!)}
                            title={`${s.folderRef}${n !== undefined ? ` · ${n} files` : ""}`}
                            className="shrink-0 rounded bg-primary/10 px-1.5 py-px font-mono text-2xs font-semibold text-primary hover:bg-primary/20"
                          >
                            {s.folderRef.slice(0, 2)}
                            {n !== undefined && <span className="ml-1 font-sans font-normal opacity-80">{n}</span>}
                          </button>
                        )}
                      </li>
                    );
                  })}
                </ul>
              </div>
            ))}
          </div>
        )}
      </CardContent>
    </Card>
  );
}

// ---------------------------------------------------------------- 00: live feed + quick idea
function LiveAndIdeas() {
  const { events, index } = useWorkspace();
  const [title, setTitle] = useState("");
  const [type, setType] = useState("Research idea");
  const [body, setBody] = useState("");
  const [busy, setBusy] = useState(false);
  const recent = events.filter((e) => e.type !== "git_update" || e.commit).slice(0, 8);
  return (
    <div className="grid gap-4 lg:grid-cols-2">
      <Card>
        <CardContent className="space-y-2 pt-5">
          <div className="flex items-center justify-between">
            <h3 className="text-sm font-semibold">Live Changes Feed</h3>
            <Link href="/dashboard/changes" className="text-xs text-primary hover:underline">All changes →</Link>
          </div>
          {recent.length === 0 ? (
            <p className="text-xs text-muted-foreground">No changes since the dashboard started. Save any file in the workspace and it appears here within ~0.5 s.</p>
          ) : (
            <ul className="divide-y divide-border text-xs">
              {recent.map((e) => (
                <li key={e.id} className="flex items-center gap-2 py-1.5">
                  <Badge variant={e.type === "file_removed" ? "destructive" : e.type === "file_added" ? "success" : e.type === "git_update" ? "info" : "secondary"}>
                    {e.type.replace("file_", "").replace("_update", "")}
                  </Badge>
                  <span className="min-w-0 flex-1 truncate font-mono" title={e.path}>{e.path ?? e.commit?.subject}</span>
                  {e.locked && <Lock className="h-3.5 w-3.5 text-destructive" aria-label="locked release" />}
                  <span className="shrink-0 text-muted-foreground">{timeAgo(e.ts)}</span>
                </li>
              ))}
            </ul>
          )}
        </CardContent>
      </Card>
      <Card>
        <CardContent className="pt-5">
          <form
            className="space-y-2"
            onSubmit={async (e) => {
              e.preventDefault();
              setBusy(true);
              const r = await postJson<{ ok?: boolean }>("/api/ideas", { title, type, topic: "", body });
              setBusy(false);
              if (r.error) toast.error(r.error);
              else {
                toast.success(`Appended to ${index?.ideasLog ?? "IDEAS_LOG.md"}`);
                setTitle("");
                setBody("");
              }
            }}
          >
            <h3 className="flex items-center gap-1.5 text-sm font-semibold"><Lightbulb className="h-4 w-4 text-warning" /> Quick Idea Capture</h3>
            <div className="flex gap-2">
              <input value={title} onChange={(e) => setTitle(e.target.value)} placeholder="Idea title" aria-label="Idea title" className="h-9 min-w-0 flex-1 rounded-lg border border-input bg-transparent px-3 text-sm" />
              <select value={type} onChange={(e) => setType(e.target.value)} aria-label="Idea type" className="h-9 rounded-lg border border-input bg-transparent px-2 text-sm">
                {["Research idea", "Sandbox topic", "Simulation task", "Note"].map((t) => <option key={t}>{t}</option>)}
              </select>
            </div>
            <textarea value={body} onChange={(e) => setBody(e.target.value)} placeholder="Details (Markdown)" aria-label="Idea details" rows={3} className="w-full rounded-lg border border-input bg-transparent px-3 py-2 text-sm" />
            <div className="flex items-center justify-between">
              <span className="text-2xs text-muted-foreground">Appends to {index?.ideasLog ?? "00_Project_Management/IDEAS_LOG.md"}</span>
              <Button type="submit" size="sm" disabled={busy || !title.trim()}>{busy ? "Saving…" : "Append idea"}</Button>
            </div>
          </form>
        </CardContent>
      </Card>
    </div>
  );
}

// ---------------------------------------------------------------- 08/09 sandboxes
function SandboxSection({ files }: { files: WbFile[] }) {
  const { index } = useWorkspace();
  const [openId, setOpenId] = useState<string | null>(null);
  const topic = index?.topics.find((t) => t.id === openId) ?? null;
  const html = files.filter((f) => f.ext === ".html" || f.ext === ".htm");
  return (
    <Card>
      <CardContent className="space-y-4 pt-5">
        <div className="flex items-center justify-between gap-2">
          <h3 className="text-sm font-semibold">Math_Animation_Examples · style gallery & prompts</h3>
          <Link href="/dashboard/sandboxes/live" className="inline-flex items-center gap-1 text-xs text-primary hover:underline"><MonitorPlay className="h-3.5 w-3.5" /> Live Sandbox Runner</Link>
        </div>
        {!index?.topics.length ? (
          <p className="text-xs text-muted-foreground">No topic folders in 08_Interactive_Sandboxes/Math_Animation_Examples yet.</p>
        ) : (
          <div className="grid gap-3 sm:grid-cols-2 xl:grid-cols-3">
            {index.topics.map((t) => (
              <button key={t.id} onClick={() => setOpenId(t.id)} className="overflow-hidden rounded-lg border border-border text-left hover:border-primary/40 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring">
                {t.images.length ? (
                  <div className="grid grid-cols-5 gap-px bg-border">
                    {t.images.slice(0, 5).map((img) => (
                      // eslint-disable-next-line @next/next/no-img-element -- local API asset
                      <img key={img.path} src={assetUrl(img.path)} alt="" loading="lazy" className="aspect-square w-full object-cover" />
                    ))}
                  </div>
                ) : (
                  <div className="flex h-16 items-center justify-center bg-muted text-muted-foreground"><ImageIcon className="h-5 w-5" /></div>
                )}
                <span className="block px-3 py-2">
                  <span className="block truncate text-sm font-medium">{t.name}</span>
                  <span className="text-2xs text-muted-foreground">{t.images.length} styles · {t.promptCount} prompts — click for lightbox & Copy Prompt</span>
                </span>
              </button>
            ))}
          </div>
        )}
        {html.length > 0 && (
          <div>
            <p className="mb-1.5 text-xs font-medium text-muted-foreground">{html.length} HTML sandbox(es) in this folder</p>
            <div className="flex flex-wrap gap-1.5">
              {html.slice(0, 40).map((f) => (
                <Link key={f.path} href={`/dashboard/sandboxes/live?path=${encodeURIComponent(f.path)}`} className="inline-flex items-center gap-1 rounded-full border border-border px-2.5 py-1 text-xs hover:border-primary/40 hover:text-primary">
                  <MonitorPlay className="h-3 w-3" />{f.name}
                </Link>
              ))}
            </div>
          </div>
        )}
      </CardContent>
      {topic && <TopicDialog key={topic.id} topic={topic} onClose={() => setOpenId(null)} />}
    </Card>
  );
}

// ---------------------------------------------------------------- 02 slx pairing
function SlxSection({ data }: { data: WbFolderFiles }) {
  const missing = data.slx.filter((p) => !p.m).length;
  if (!data.slx.length) return null;
  return (
    <Card>
      <CardContent className="space-y-2 pt-5">
        <div className="flex items-center justify-between">
          <h3 className="text-sm font-semibold">Simulink models ↔ init scripts</h3>
          <Badge variant={missing ? "warning" : "success"}>{missing ? `${missing} of ${data.slx.length} unpaired` : `all ${data.slx.length} paired`}</Badge>
        </div>
        <ul className="max-h-72 divide-y divide-border overflow-y-auto text-xs">
          {data.slx.map((p) => (
            <li key={p.slx} className="flex items-center gap-2 py-1.5">
              {p.m ? <CheckCircle2 className="h-3.5 w-3.5 shrink-0 text-success" /> : <AlertTriangle className="h-3.5 w-3.5 shrink-0 text-warning" />}
              <span className="min-w-0 flex-1 truncate font-mono" title={p.slx}>{p.slx.slice(data.base.length + 1)}</span>
              <span className={cn("max-w-[45%] truncate font-mono", p.m ? "text-muted-foreground" : "text-warning")} title={p.m ?? undefined}>
                {p.m ? `↔ ${p.m.split("/").pop()}` : "no .m / _init.m / init_.m"}
              </span>
            </li>
          ))}
        </ul>
      </CardContent>
    </Card>
  );
}

// ---------------------------------------------------------------- 06/07 waveforms
function WaveSection({ files }: { files: WbFile[] }) {
  const csv = files.filter((f) => f.ext === ".csv");
  const [sel, setSel] = useState<string | null>(null);
  const cur = sel ?? csv[0]?.path ?? null;
  if (!csv.length) return null;
  return (
    <Card>
      <CardContent className="space-y-3 pt-5">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <h3 className="text-sm font-semibold">Raw scope captures · read-only waveform preview</h3>
          <select value={cur ?? ""} onChange={(e) => setSel(e.target.value)} aria-label="CSV capture" className="h-8 max-w-full rounded-lg border border-input bg-transparent px-2 text-xs">
            {csv.map((f) => <option key={f.path} value={f.path}>{f.sub === "Root" ? f.name : `${f.sub}/${f.name}`}</option>)}
          </select>
        </div>
        {cur && <Waveform path={cur} />}
      </CardContent>
    </Card>
  );
}

// ---------------------------------------------------------------- disk file cards
function FileCard({ f, onPreview }: { f: WbFile; onPreview: (p: string) => void }) {
  const isHtml = f.ext === ".html" || f.ext === ".htm";
  return (
    <div className="flex flex-col rounded-lg border border-border bg-card p-3 transition-colors hover:border-primary/30">
      <div className="flex items-center justify-between gap-2 text-2xs">
        <span className="truncate rounded bg-muted px-1.5 py-px text-muted-foreground" title={f.sub}>{f.sub}</span>
        <span className="flex shrink-0 items-center gap-1 text-muted-foreground">
          {f.locked && <Lock className="h-3 w-3 text-destructive" aria-label="locked release (read-only)" />}
          {formatBytes(f.size)}
        </span>
      </div>
      <p className="mt-2 line-clamp-2 break-all text-sm font-medium" title={f.path}>{f.name}</p>
      <p className="text-2xs text-muted-foreground">{timeAgo(f.mtime)}</p>
      <div className="mt-auto flex flex-wrap gap-1.5 pt-3">
        <Button size="sm" variant="outline" className="h-7 px-2 text-2xs" onClick={() => void act(openInDesktop(f.path))}>
          <ExternalLink className="h-3 w-3" /> Open in Desktop App
        </Button>
        <Button size="sm" variant="ghost" className="h-7 px-2 text-2xs" onClick={() => void act(showInFolder(f.path))}>
          <FolderOpen className="h-3 w-3" /> Folder
        </Button>
        {isHtml && (
          <Link href={`/dashboard/sandboxes/live?path=${encodeURIComponent(f.path)}`} className="inline-flex h-7 items-center gap-1 rounded-lg px-2 text-2xs font-medium text-primary hover:bg-primary/10">
            <MonitorPlay className="h-3 w-3" /> Run live
          </Link>
        )}
        {TEXT_PREVIEW.has(f.ext) && (
          <Button size="sm" variant="ghost" className="h-7 px-2 text-2xs" onClick={() => onPreview(f.path)}>
            <Eye className="h-3 w-3" /> Preview
          </Button>
        )}
      </div>
    </div>
  );
}

export function WorkbenchView() {
  const { project, folder, folders } = useWorkbench();
  const [q, setQ] = useState("");
  const [limit, setLimit] = useState(PAGE);
  const [preview, setPreview] = useState<string | null>(null);
  const name = project?.name ?? "";
  const { data } = useJson<WbFolderFiles>(name ? `/api/workbench/files?project=${encodeURIComponent(name)}&folder=${encodeURIComponent(folder)}` : null);
  const files = useMemo(() => (data && data.base.endsWith(folder) ? data.files : []), [data, folder]);
  const meta = folders.find((f) => f.name === folder);

  // new folder or project: clear the filter and paging
  useEffect(() => {
    const t = setTimeout(() => {
      setQ("");
      setLimit(PAGE);
    }, 0);
    return () => clearTimeout(t);
  }, [folder, name]);

  const shown = useMemo(() => {
    const needle = q.trim().toLowerCase();
    return needle ? files.filter((f) => f.path.toLowerCase().includes(needle)) : files;
  }, [files, q]);

  if (!project) {
    return <EmptyState icon={<FileText className="h-8 w-8" />} title="No projects" description="EE_Projects_TOC.json has no projects yet. Use + New in the sidebar." />;
  }

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center gap-3">
        <div className="relative min-w-[16rem] flex-1">
          <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
          <input
            value={q}
            onChange={(e) => setQ(e.target.value)}
            placeholder="Filter files in this folder..."
            aria-label="Filter files in this folder"
            className="h-10 w-full rounded-lg border border-input bg-card pl-9 pr-3 text-sm"
          />
        </div>
        <span className="text-xs text-muted-foreground">
          {meta?.base ?? folder} · {q ? `${shown.length} of ` : ""}{files.length} files{data?.truncated ? " (first 3000)" : ""}
        </span>
        {meta?.exists && (
          <Button size="sm" variant="outline" onClick={() => void act(openInDesktop(meta.base))}>
            <FolderOpen className="h-3.5 w-3.5" /> Open folder
          </Button>
        )}
      </div>

      {folder === "00_Project_Management" && (
        <>
          <TocCard project={project} />
          <LiveAndIdeas />
        </>
      )}
      {/Interactive_Sandboxes$/.test(folder) && <SandboxSection files={files} />}
      {data && /Simulations_and_Calculations$/.test(folder) && <SlxSection data={data} />}
      {/(Oscilloscope|Lab_Testing)/.test(folder) && <WaveSection files={files} />}

      {meta && !meta.exists ? (
        <EmptyState icon={<FolderOpen className="h-8 w-8" />} title={`${meta.base} does not exist yet`} description="Create it on disk and it appears here automatically." />
      ) : !data ? (
        <p className="text-sm text-muted-foreground">Loading files…</p>
      ) : shown.length === 0 ? (
        <EmptyState icon={<FileText className="h-8 w-8" />} title={q ? "No files match the filter" : "This folder is empty"} description={q ? "Try a shorter filter." : "Files you add on disk show up here live."} />
      ) : (
        <>
          <div className="grid gap-3 sm:grid-cols-2 xl:grid-cols-3 2xl:grid-cols-4">
            {shown.slice(0, limit).map((f) => <FileCard key={f.path} f={f} onPreview={setPreview} />)}
          </div>
          {shown.length > limit && (
            <div className="text-center">
              <Button variant="outline" size="sm" onClick={() => setLimit((n) => n + PAGE)}>Show {Math.min(PAGE, shown.length - limit)} more of {shown.length - limit}</Button>
            </div>
          )}
        </>
      )}
      {preview && <FileViewer path={preview} onClose={() => setPreview(null)} />}
    </div>
  );
}
