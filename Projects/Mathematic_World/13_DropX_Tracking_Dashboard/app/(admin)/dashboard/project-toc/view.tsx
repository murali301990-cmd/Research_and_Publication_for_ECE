"use client";

import { FileViewer } from "@/components/dashboard/file-viewer";
import { PageHeader } from "@/components/layout/page-header";
import { Badge, Button, Card, CardContent, CardDescription, CardHeader, CardTitle, EmptyState } from "@/components/ui";
import { timeAgo } from "@/lib/format";
import { useApi } from "@/lib/use-api";
import type { TocData } from "@/types/workspace";
import { CheckCircle2, Circle, FileText } from "lucide-react";
import { useState } from "react";

export function TocView() {
  const { data, error } = useApi<TocData>("/api/workspace/toc");
  const [open, setOpen] = useState<string | null>(null);

  return (
    <div className="space-y-6">
      <PageHeader title="Project & TOC" description="Chapters, publication progress and milestones from EE_Projects_TOC.json and the *_TOC*.md files." />
      {error && <EmptyState title="Could not load the TOC" description={error} />}
      {data?.error && <EmptyState title="EE_Projects_TOC.json is unreadable" description={data.error} />}

      <div className="grid gap-4 lg:grid-cols-2">
        {data?.projects.map((p) => {
          const pct = p.total ? Math.round((p.done / p.total) * 100) : 0;
          return (
            <Card key={p.id}>
              <CardHeader>
                <div className="flex items-center justify-between gap-2">
                  <CardTitle>{p.name.replace(/_/g, " ")}</CardTitle>
                  {p.rev && <Badge variant="outline">{p.rev}</Badge>}
                </div>
                <CardDescription>{p.done}/{p.total} sub-chapters complete · {pct}%</CardDescription>
                <div className="mt-2 h-2 overflow-hidden rounded-full bg-muted" role="progressbar" aria-valuenow={pct} aria-valuemin={0} aria-valuemax={100} aria-label={`${p.name} progress`}>
                  <div className="h-full bg-primary transition-all" style={{ width: `${pct}%` }} />
                </div>
              </CardHeader>
              <CardContent className="space-y-4">
                {p.chapters.map((c) => (
                  <div key={c.num + c.title}>
                    <p className="text-sm font-semibold">{c.num} · {c.title}</p>
                    <ul className="mt-1.5 space-y-1">
                      {c.subchapters.map((s) => (
                        <li key={s.id} className="flex items-start gap-2 text-sm">
                          {s.done ? <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-success" aria-label="done" /> : <Circle className="mt-0.5 h-4 w-4 shrink-0 text-muted-foreground" aria-label="open" />}
                          <span className="min-w-0 flex-1">
                            {s.title}
                            {s.folderRef && <span className="ml-2 font-mono text-xs text-muted-foreground">{s.folderRef}</span>}
                          </span>
                        </li>
                      ))}
                    </ul>
                  </div>
                ))}
              </CardContent>
            </Card>
          );
        })}
      </div>

      <Card>
        <CardHeader>
          <CardTitle>TOC Markdown files</CardTitle>
          <CardDescription>Opens a rendered preview</CardDescription>
        </CardHeader>
        <CardContent>
          {!data || data.markdown.length === 0 ? (
            <p className="text-sm text-muted-foreground">No *_TOC*.md files found.</p>
          ) : (
            <ul className="divide-y divide-border">
              {data.markdown.map((m) => (
                <li key={m.path} className="flex items-center gap-3 py-2">
                  <FileText className="h-4 w-4 text-muted-foreground" />
                  <span className="min-w-0 flex-1 truncate font-mono text-xs">{m.path}</span>
                  <span className="text-xs text-muted-foreground">{timeAgo(m.mtime)}</span>
                  <Button size="sm" variant="outline" onClick={() => setOpen(m.path)}>Preview</Button>
                </li>
              ))}
            </ul>
          )}
        </CardContent>
      </Card>
      {open && <FileViewer path={open} onClose={() => setOpen(null)} />}
    </div>
  );
}
