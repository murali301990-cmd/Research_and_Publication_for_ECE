"use client";

import { FileViewer } from "@/components/dashboard/file-viewer";
import { TopicDialog } from "@/components/dashboard/topic-dialog";
import { useWorkspace } from "@/components/dashboard/workspace-provider";
import { PageHeader } from "@/components/layout/page-header";
import { Badge, Button, Card, CardContent, EmptyState, Skeleton } from "@/components/ui";
import { assetUrl, timeAgo } from "@/lib/format";
import { cn } from "@/lib/utils";
import { BookOpen, ImageIcon, MessageSquareText } from "lucide-react";
import { useMemo, useState } from "react";

function StudyNotes() {
  const { index } = useWorkspace();
  const [open, setOpen] = useState<string | null>(null);
  const [q, setQ] = useState("");
  const notes = useMemo(
    () => (index?.notes ?? []).filter((f) => !q || f.path.toLowerCase().includes(q.toLowerCase())),
    [index, q],
  );
  return (
    <Card>
      <CardContent className="space-y-3 pt-5">
        <input
          value={q}
          onChange={(e) => setQ(e.target.value)}
          placeholder="Filter notes, derivations, LaTeX drafts, manuscripts…"
          aria-label="Filter notes"
          className="h-9 w-full rounded-lg border border-input bg-transparent px-3 text-sm"
        />
        {notes.length === 0 ? (
          <p className="text-sm text-muted-foreground">No notes found in Study_and_Important_Notes folders.</p>
        ) : (
          <ul className="max-h-[32rem] divide-y divide-border overflow-y-auto">
            {notes.map((f) => {
              const name = f.path.split("/").pop() ?? f.path;
              const important = /^IMPORTANT_/i.test(name);
              const kind = /\.tex$/i.test(name) ? "LaTeX" : /\.pdf$/i.test(name) ? "PDF" : /\.md$/i.test(name) ? "Markdown" : "Text";
              return (
                <li key={f.path} className="flex items-center gap-3 py-2">
                  <BookOpen className="h-4 w-4 shrink-0 text-muted-foreground" />
                  <span className="min-w-0 flex-1">
                    <span className="block truncate text-sm">{name}</span>
                    <span className="block truncate font-mono text-xs text-muted-foreground">{f.path}</span>
                  </span>
                  {important && <Badge variant="warning">IMPORTANT</Badge>}
                  <Badge variant="outline">{kind}</Badge>
                  <span className="hidden text-xs text-muted-foreground sm:inline">{timeAgo(f.mtime)}</span>
                  {kind !== "PDF" && <Button size="sm" variant="outline" onClick={() => setOpen(f.path)}>Preview</Button>}
                </li>
              );
            })}
          </ul>
        )}
      </CardContent>
      {open && <FileViewer path={open} onClose={() => setOpen(null)} />}
    </Card>
  );
}

export function SandboxesView() {
  const { index, loading } = useWorkspace();
  const [openId, setOpenId] = useState<string | null>(null);
  const [section, setSection] = useState<"sandboxes" | "notes">("sandboxes");
  const open = index?.topics.find((t) => t.id === openId) ?? null;

  return (
    <div className="space-y-6">
      <PageHeader title="Study, Manuscripts & Sandboxes" description="Study notes and manuscripts (07) and the Math_Animation_Examples topic cards with style images and Claude Code prompts (08)." />
      <div className="flex gap-2" role="tablist">
        {([["sandboxes", "Math Animation Examples (08)"], ["notes", "Study & Manuscripts (07)"]] as const).map(([id, label]) => (
          <button key={id} role="tab" aria-selected={section === id} onClick={() => setSection(id)} className={cn("rounded-full border px-3.5 py-1.5 text-xs font-medium", section === id ? "border-primary bg-primary text-primary-foreground" : "border-border text-muted-foreground hover:text-foreground")}>
            {label}
          </button>
        ))}
      </div>
      {section === "notes" ? <StudyNotes /> : loading && !index ? (
        <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">{Array.from({ length: 3 }).map((_, i) => <Skeleton key={i} className="h-72" />)}</div>
      ) : !index || index.topics.length === 0 ? (
        <EmptyState icon={<ImageIcon className="h-8 w-8" />} title="No topic folders yet" description="Create a folder inside 08_Interactive_Sandboxes/Math_Animation_Examples — it appears here automatically." />
      ) : (
        <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
          {index.topics.map((t) => (
            <Card key={t.id} className="overflow-hidden">
              <button onClick={() => setOpenId(t.id)} className="block w-full text-left focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring" aria-label={`Open ${t.name}`}>
                {t.images.length ? (
                  <div className="grid grid-cols-3 gap-px bg-border">
                    {t.images.slice(0, 6).map((img) => (
                      // eslint-disable-next-line @next/next/no-img-element -- local API asset
                      <img key={img.path} src={assetUrl(img.path)} alt="" loading="lazy" className="aspect-video w-full object-cover" />
                    ))}
                  </div>
                ) : (
                  <div className="flex aspect-[3/1] items-center justify-center bg-muted text-muted-foreground"><ImageIcon className="h-8 w-8" /></div>
                )}
              </button>
              <CardContent className="space-y-3 pt-4">
                <div className="flex items-start justify-between gap-2">
                  <h3 className="min-w-0 break-words text-sm font-semibold">{t.name}</h3>
                  <Badge variant={t.status === "live" ? "success" : "warning"}>{t.status === "live" ? "Sandbox live" : "Idea only"}</Badge>
                </div>
                <p className="flex flex-wrap items-center gap-x-3 gap-y-1 text-xs text-muted-foreground">
                  <span className="inline-flex items-center gap-1"><ImageIcon className="h-3.5 w-3.5" />{t.images.length} images</span>
                  <span className="inline-flex items-center gap-1"><MessageSquareText className="h-3.5 w-3.5" />{t.promptCount} prompts</span>
                  <span>{timeAgo(t.lastModified)}</span>
                </p>
                {t.sandboxes.length > 0 && (
                  <ul className="space-y-0.5 text-xs text-muted-foreground">
                    {t.sandboxes.slice(0, 3).map((s) => <li key={s.path} className="truncate font-mono">{s.name}</li>)}
                  </ul>
                )}
                <Button size="sm" variant="outline" onClick={() => setOpenId(t.id)}>View images &amp; prompts</Button>
              </CardContent>
            </Card>
          ))}
        </div>
      )}
      {open && <TopicDialog key={open.id} topic={open} onClose={() => setOpenId(null)} />}
    </div>
  );
}
