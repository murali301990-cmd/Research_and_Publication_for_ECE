"use client";

import { PageHeader } from "@/components/layout/page-header";
import { Badge, Card, CardContent, CardDescription, CardHeader, CardTitle, EmptyState } from "@/components/ui";
import { formatBytes, timeAgo } from "@/lib/format";
import { useApi } from "@/lib/use-api";
import type { AgentComponent } from "@/types/workspace";

const ORDER: AgentComponent["category"][] = ["FastAPI backend", "Datasheet RAG", "LangGraph agent", "MCP server", "Evals", "Other"];

export function AgentsView() {
  const { data, error } = useApi<AgentComponent[]>("/api/workspace/agents");
  return (
    <div className="space-y-6">
      <PageHeader title="AI Agents & Automation" description="Everything under the AI_Agents_and_Automation folders, grouped by role." />
      {error && <EmptyState title="Could not load agents" description={error} />}
      {data && data.length === 0 && (
        <EmptyState title="No agent code yet" description="Files placed in an AI_Agents_and_Automation folder are indexed here automatically." />
      )}
      <div className="grid gap-4 lg:grid-cols-2">
        {ORDER.map((cat) => {
          const items = data?.filter((a) => a.category === cat) ?? [];
          if (items.length === 0) return null;
          return (
            <Card key={cat}>
              <CardHeader>
                <CardTitle>{cat}</CardTitle>
                <CardDescription>{items.length} file(s)</CardDescription>
              </CardHeader>
              <CardContent>
                <ul className="max-h-72 divide-y divide-border overflow-y-auto">
                  {items.slice(0, 100).map((a) => (
                    <li key={a.file.path} className="flex items-center gap-2 py-1.5 text-xs">
                      <Badge variant="outline">{a.file.project}</Badge>
                      <span className="min-w-0 flex-1 truncate font-mono" title={a.file.path}>{a.file.name}</span>
                      <span className="text-muted-foreground">{formatBytes(a.file.size)}</span>
                      <span className="text-muted-foreground">{timeAgo(a.file.mtime)}</span>
                    </li>
                  ))}
                </ul>
              </CardContent>
            </Card>
          );
        })}
      </div>
    </div>
  );
}
