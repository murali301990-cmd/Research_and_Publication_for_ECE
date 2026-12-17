"use client";

import { Markdown } from "@/components/dashboard/markdown";
import { Button } from "@/components/ui";
import { X } from "lucide-react";
import { useEffect, useState } from "react";

interface FilePayload {
  text?: string;
  truncated?: boolean;
  error?: string;
}

/** Modal read-only viewer: renders .md as Markdown, everything else as preformatted text. */
export function FileViewer({ path, onClose }: { path: string; onClose: () => void }) {
  const [state, setState] = useState<{ path: string; data: FilePayload } | null>(null);

  useEffect(() => {
    let cancelled = false;
    fetch(`/api/workspace/file?path=${encodeURIComponent(path)}`)
      .then((r) => r.json())
      .catch(() => ({ error: "Could not load the file" }))
      .then((data: FilePayload) => !cancelled && setState({ path, data }));
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && onClose();
    window.addEventListener("keydown", onKey);
    return () => {
      cancelled = true;
      window.removeEventListener("keydown", onKey);
    };
  }, [path, onClose]);

  const data = state?.path === path ? state.data : null;
  return (
    <div role="dialog" aria-modal="true" aria-label={path} className="fixed inset-0 z-[60] flex items-center justify-center bg-black/60 p-4" onClick={onClose}>
      <div className="flex max-h-[90vh] w-full max-w-4xl flex-col overflow-hidden rounded-xl border border-border bg-card shadow-dropdown" onClick={(e) => e.stopPropagation()}>
        <div className="flex items-center justify-between gap-3 border-b border-border p-3">
          <p className="min-w-0 truncate font-mono text-xs">{path}</p>
          <Button variant="ghost" size="icon-sm" aria-label="Close" onClick={onClose}><X className="h-4 w-4" /></Button>
        </div>
        <div className="overflow-y-auto p-4">
          {!data ? (
            <p className="text-sm text-muted-foreground">Loading…</p>
          ) : data.error ? (
            <p className="text-sm text-muted-foreground">{data.error}</p>
          ) : /\.md$/i.test(path) ? (
            <Markdown source={(data.text ?? "") + (data.truncated ? "\n\n… preview truncated …" : "")} />
          ) : (
            <pre className="whitespace-pre-wrap font-mono text-xs leading-relaxed">{data.text}{data.truncated ? "\n… preview truncated …" : ""}</pre>
          )}
        </div>
      </div>
    </div>
  );
}
