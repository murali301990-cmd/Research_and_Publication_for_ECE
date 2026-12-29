"use client";

import { FileBrowser, ViewTitle } from "@/components/file-browser";
import { useProject } from "@/components/project-provider";
import { postJson } from "@/lib/client";
import { Lightbulb } from "lucide-react";
import { useState } from "react";

export default function IdeasPage() {
  const { project } = useProject();
  const [title, setTitle] = useState("");
  const [body, setBody] = useState("");
  const [msg, setMsg] = useState<{ ok: boolean; text: string } | null>(null);
  const [busy, setBusy] = useState(false);

  return (
    <>
      <ViewTitle title="Study Guides" sub={`Finished guides, books and flash cards of ${project ?? "…"} (PDF and HTML)`} />
      <details className="mb-4 rounded-xl border border-slate-200 bg-white">
        <summary className="cursor-pointer px-4 py-2.5 text-sm font-medium text-slate-700">
          <Lightbulb className="mr-2 inline h-4 w-4 text-amber-500" aria-hidden />
          Write down a new idea
        </summary>
        <form
          className="space-y-2 border-t border-slate-100 p-4"
          onSubmit={async (e) => {
            e.preventDefault();
            if (!project) return;
            setBusy(true);
            setMsg(null);
            try {
              const r = await postJson<{ path: string }>("/api/notes", { project, title, body });
              setMsg({ ok: true, text: `Saved to ${r.path}` });
              setTitle("");
              setBody("");
            } catch (err) {
              setMsg({ ok: false, text: (err as Error).message });
            } finally {
              setBusy(false);
            }
          }}
        >
          <input
            value={title}
            onChange={(e) => setTitle(e.target.value)}
            placeholder="Title"
            aria-label="Idea title"
            className="h-9 w-full rounded-md border border-slate-300 px-3 text-sm outline-none focus:border-indigo-500"
          />
          <textarea
            value={body}
            onChange={(e) => setBody(e.target.value)}
            placeholder="Details, equations ($V = IR$), links to files…"
            aria-label="Idea details"
            rows={4}
            className="w-full rounded-md border border-slate-300 px-3 py-2 text-sm outline-none focus:border-indigo-500"
          />
          <div className="flex items-center gap-3">
            <button disabled={busy || !title.trim() || !project} className="h-8 rounded-md bg-indigo-600 px-3 text-sm font-medium text-white disabled:opacity-50">
              {busy ? "Saving…" : "Save to archive (Quick_Ideas.md)"}
            </button>
            {msg && <span className={msg.ok ? "text-xs text-emerald-700" : "text-xs text-red-600"}>{msg.text}</span>}
          </div>
        </form>
      </details>
      <FileBrowser view="ideas" emptyHint="No finished study guides in this project yet." />
    </>
  );
}
