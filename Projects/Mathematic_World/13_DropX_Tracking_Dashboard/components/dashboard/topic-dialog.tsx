"use client";

import { Lightbox } from "@/components/dashboard/lightbox";
import { Button } from "@/components/ui";
import { assetUrl, timeAgo } from "@/lib/format";
import { cn } from "@/lib/utils";
import type { Topic } from "@/types/workspace";
import { Check, Copy, X } from "lucide-react";
import { useEffect, useState } from "react";
import { toast } from "sonner";

export async function copyText(text: string): Promise<boolean> {
  try {
    await navigator.clipboard.writeText(text);
    return true;
  } catch {
    // clipboard API can be unavailable on plain-http origins; fall back to a hidden textarea
    const ta = document.createElement("textarea");
    ta.value = text;
    ta.style.position = "fixed";
    ta.style.opacity = "0";
    document.body.appendChild(ta);
    ta.select();
    const ok = document.execCommand("copy");
    ta.remove();
    return ok;
  }
}

export function CopyPromptButton({ text }: { text: string }) {
  const [done, setDone] = useState(false);
  return (
    <Button
      size="sm"
      variant="outline"
      onClick={async () => {
        if (await copyText(text)) {
          setDone(true);
          toast.success("Prompt copied");
          setTimeout(() => setDone(false), 1500);
        } else toast.error("Copy failed");
      }}
    >
      {done ? <Check className="h-3.5 w-3.5" /> : <Copy className="h-3.5 w-3.5" />}
      {done ? "Copied" : "Copy Prompt"}
    </Button>
  );
}

export function TopicDialog({ topic, onClose }: { topic: Topic; onClose: () => void }) {
  const [tab, setTab] = useState<"images" | "prompts">(topic.images.length ? "images" : "prompts");
  const [box, setBox] = useState<number | null>(null);
  const images = topic.images.map((f) => ({ path: f.path, name: f.path.split("/").pop() ?? f.path }));

  useEffect(() => {
    if (box !== null) return;
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && onClose();
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [box, onClose]);

  return (
    <div role="dialog" aria-modal="true" aria-label={topic.name} className="fixed inset-0 z-[60] flex items-center justify-center bg-black/60 p-4" onClick={onClose}>
      <div className="flex max-h-[90vh] w-full max-w-5xl flex-col overflow-hidden rounded-xl border border-border bg-card shadow-dropdown" onClick={(e) => e.stopPropagation()}>
        <div className="flex items-start justify-between gap-3 border-b border-border p-4">
          <div className="min-w-0">
            <h2 className="truncate text-base font-semibold">{topic.name}</h2>
            <p className="mt-0.5 text-xs text-muted-foreground">
              {topic.images.length} images · {topic.promptCount} prompts · updated {timeAgo(topic.lastModified)}
            </p>
          </div>
          <Button variant="ghost" size="icon-sm" aria-label="Close" onClick={onClose}><X className="h-4 w-4" /></Button>
        </div>
        <div className="flex gap-1 border-b border-border px-4 pt-2" role="tablist">
          {(["images", "prompts"] as const).map((t) => (
            <button
              key={t}
              role="tab"
              aria-selected={tab === t}
              onClick={() => setTab(t)}
              className={cn("rounded-t-md border-b-2 px-3 py-2 text-sm font-medium capitalize", tab === t ? "border-primary text-primary" : "border-transparent text-muted-foreground hover:text-foreground")}
            >
              {t} ({t === "images" ? topic.images.length : topic.promptCount})
            </button>
          ))}
        </div>
        <div className="overflow-y-auto p-4">
          {tab === "images" ? (
            images.length === 0 ? (
              <p className="text-sm text-muted-foreground">No style images in this folder yet.</p>
            ) : (
              <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-5">
                {images.map((img, i) => (
                  <button key={img.path} onClick={() => setBox(i)} className="group overflow-hidden rounded-lg border border-border text-left focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring">
                    {/* eslint-disable-next-line @next/next/no-img-element -- local API asset */}
                    <img src={assetUrl(img.path)} alt={img.name} loading="lazy" className="aspect-video w-full object-cover transition-transform group-hover:scale-105" />
                    <span className="block truncate px-2 py-1.5 text-xs text-muted-foreground">{img.name.replace(/\.\w+$/, "")}</span>
                  </button>
                ))}
              </div>
            )
          ) : topic.promptFiles.length === 0 ? (
            <p className="text-sm text-muted-foreground">No Claude_Code_Prompts_*.md file in this folder.</p>
          ) : (
            <div className="space-y-6">
              {topic.promptFiles.map((pf) => (
                <section key={pf.path} className="space-y-3">
                  <p className="font-mono text-xs text-muted-foreground">{pf.path.split("/").pop()} · {pf.prompts.length} prompts</p>
                  {pf.prompts.map((p) => (
                    <article key={p.n} className="rounded-lg border border-border p-3">
                      <div className="flex items-center justify-between gap-2">
                        <h3 className="min-w-0 truncate text-sm font-semibold">
                          Prompt {p.n}{p.title ? ` — ${p.title}` : ""}
                        </h3>
                        <CopyPromptButton text={p.text} />
                      </div>
                      {p.image && <p className="mt-1 text-xs text-muted-foreground">Reference image: <code>{p.image}</code></p>}
                      <pre className="mt-2 max-h-56 overflow-auto whitespace-pre-wrap rounded-md bg-muted p-3 font-mono text-xs leading-relaxed">{p.text}</pre>
                    </article>
                  ))}
                </section>
              ))}
            </div>
          )}
        </div>
      </div>
      {box !== null && <Lightbox images={images} index={box} onIndex={setBox} onClose={() => setBox(null)} />}
    </div>
  );
}

