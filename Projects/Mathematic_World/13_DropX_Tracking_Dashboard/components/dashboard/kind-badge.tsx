import { Badge } from "@/components/ui";
import type { FeedEventType, FileKind } from "@/types/workspace";

const kindVariant: Record<FileKind, "default" | "secondary" | "success" | "warning" | "info" | "outline"> = {
  idea: "warning",
  prompt: "info",
  image: "success",
  sandbox: "default",
  doc: "secondary",
  code: "outline",
  data: "outline",
  sim: "default",
  ecad: "info",
  pdf: "secondary",
  csv: "success",
  other: "outline",
};

export function KindBadge({ kind }: { kind?: FileKind }) {
  const k = kind ?? "other";
  return <Badge variant={kindVariant[k]}>{k}</Badge>;
}

const typeMeta: Record<FeedEventType, { label: string; variant: "success" | "info" | "destructive" | "secondary" }> = {
  file_added: { label: "Added", variant: "success" },
  file_modified: { label: "Edited", variant: "info" },
  file_removed: { label: "Deleted", variant: "destructive" },
  git_update: { label: "Git", variant: "secondary" },
};

export function TypeBadge({ type }: { type: FeedEventType }) {
  const m = typeMeta[type];
  return <Badge variant={m.variant}>{m.label}</Badge>;
}
