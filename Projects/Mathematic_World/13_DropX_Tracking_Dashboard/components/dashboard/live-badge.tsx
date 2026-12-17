"use client";

import { cn } from "@/lib/utils";
import { useWorkspace } from "./workspace-provider";

export function LiveBadge({ className }: { className?: string }) {
  const { connected, status } = useWorkspace();
  const label = connected ? "Watcher live" : "Reconnecting…";
  return (
    <span
      role="status"
      title={status ? `Watching ${status.dirs.length} folder(s)` : "Connecting to the file watcher"}
      className={cn(
        "inline-flex items-center gap-2 rounded-full border px-3 py-1 text-xs font-medium",
        connected ? "border-success/30 bg-success/10 text-success" : "border-warning/30 bg-warning/10 text-warning",
        className,
      )}
    >
      <span className="relative flex h-2 w-2">
        {connected && <span className="absolute inline-flex h-full w-full animate-ping rounded-full bg-success/60" />}
        <span className={cn("relative inline-flex h-2 w-2 rounded-full", connected ? "bg-success" : "bg-warning")} />
      </span>
      {label}
    </span>
  );
}
