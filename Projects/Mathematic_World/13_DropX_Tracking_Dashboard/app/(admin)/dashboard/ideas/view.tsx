"use client";

import { useWorkspace } from "@/components/dashboard/workspace-provider";
import { PageHeader } from "@/components/layout/page-header";
import { Button, Card, CardContent, CardDescription, CardHeader, CardTitle, Input, Select, Textarea } from "@/components/ui";
import { Lightbulb, Send } from "lucide-react";
import { useState } from "react";
import { toast } from "sonner";

export function IdeasView() {
  const { index, refresh } = useWorkspace();
  const [title, setTitle] = useState("");
  const [topic, setTopic] = useState("");
  const [type, setType] = useState("Research idea");
  const [body, setBody] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | undefined>();

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    if (!title.trim()) {
      setError("Give the idea a short title.");
      return;
    }
    setError(undefined);
    setBusy(true);
    try {
      const res = await fetch("/api/ideas", {
        method: "POST",
        headers: { "Content-Type": "application/json", "x-workbench": "1" },
        body: JSON.stringify({ title, type, topic, body }),
      });
      const data = (await res.json()) as { error?: string; path?: string };
      if (!res.ok) throw new Error(data.error ?? "Could not save the idea.");
      toast.success(`Logged to ${data.path}`);
      setTitle("");
      setTopic("");
      setBody("");
      void refresh();
    } catch (err) {
      toast.error(err instanceof Error ? err.message : "Could not save the idea.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="space-y-6">
      <PageHeader
        title="Idea & Note Capture"
        description={`Appends a dated entry to ${index?.ideasLog ?? "IDEAS_LOG.md"} — the watcher picks it up immediately.`}
      />
      <div className="grid gap-4 lg:grid-cols-5">
        <Card className="lg:col-span-3">
          <CardHeader>
            <CardTitle>New research idea, sandbox topic or simulation task</CardTitle>
            <CardDescription>One line is enough; add notes if you want the context kept.</CardDescription>
          </CardHeader>
          <CardContent>
            <form onSubmit={submit} className="space-y-4" noValidate>
              <Input label="Title" value={title} onChange={(e) => setTitle(e.target.value)} placeholder="e.g. Animate the epsilon-delta limit definition" maxLength={200} error={error} required />
              <Select label="Type" value={type} onChange={(e) => setType(e.target.value)}>
                {["Research idea", "Sandbox topic", "Simulation task", "Note"].map((t) => <option key={t}>{t}</option>)}
              </Select>
              <Input
                label="Topic / chapter"
                value={topic}
                onChange={(e) => setTopic(e.target.value)}
                placeholder="e.g. Ch1 · 1.3 Exponents"
                maxLength={200}
                list="topic-options"
              />
              <datalist id="topic-options">
                {index?.topics.map((t) => <option key={t.id} value={t.name} />)}
              </datalist>
              <Textarea label="Notes" value={body} onChange={(e) => setBody(e.target.value)} rows={6} maxLength={10000} placeholder="Visual style, interactions, formulas to show…" />
              <Button type="submit" isLoading={busy}>
                <Send className="h-4 w-4" /> Log idea
              </Button>
            </form>
          </CardContent>
        </Card>

        <Card className="lg:col-span-2">
          <CardHeader>
            <CardTitle>Logged ideas</CardTitle>
            <CardDescription>{index ? `${index.ideas.length} in the log, newest first` : "Loading…"}</CardDescription>
          </CardHeader>
          <CardContent>
            {!index || index.ideas.length === 0 ? (
              <p className="flex items-center gap-2 text-sm text-muted-foreground">
                <Lightbulb className="h-4 w-4" /> Nothing logged yet.
              </p>
            ) : (
              <ul className="max-h-[28rem] space-y-3 overflow-y-auto pr-1">
                {index.ideas.map((i, n) => (
                  <li key={`${i.date}-${n}`} className="rounded-lg border border-border p-3">
                    <p className="text-sm font-medium">{i.title}</p>
                    <p className="mt-0.5 text-xs text-muted-foreground">
                      {i.date}{i.type ? ` · ${i.type}` : ""}{i.topic ? ` · ${i.topic}` : ""}
                    </p>
                    {i.body && <p className="mt-2 whitespace-pre-wrap text-xs text-muted-foreground">{i.body}</p>}
                  </li>
                ))}
              </ul>
            )}
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
