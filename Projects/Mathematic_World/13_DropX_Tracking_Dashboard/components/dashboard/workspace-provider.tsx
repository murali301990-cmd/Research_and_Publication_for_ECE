"use client";

import type { FeedEvent, WatchStatus, WorkspaceIndex } from "@/types/workspace";
import { createContext, useCallback, useContext, useEffect, useMemo, useRef, useState } from "react";
import { toast } from "sonner";

interface WorkspaceContextValue {
  index: WorkspaceIndex | null;
  events: FeedEvent[];
  status: WatchStatus | null;
  connected: boolean;
  loading: boolean;
  error: string | null;
  refresh: () => Promise<void>;
}

const WorkspaceContext = createContext<WorkspaceContextValue | null>(null);

const MAX_EVENTS = 200;
const LIVE_TYPES = ["file_added", "file_modified", "file_removed", "git_update"] as const;

function describe(e: FeedEvent): string {
  switch (e.type) {
    case "file_added":
      return `Added · ${e.path}`;
    case "file_modified":
      return `Edited · ${e.path}`;
    case "file_removed":
      return `Deleted · ${e.path}`;
    case "git_update":
      return e.commit ? `Git · ${e.commit.hash} ${e.commit.subject}` : "Git repository updated";
  }
}

export function WorkspaceProvider({ children }: { children: React.ReactNode }) {
  const [index, setIndex] = useState<WorkspaceIndex | null>(null);
  const [events, setEvents] = useState<FeedEvent[]>([]);
  const [status, setStatus] = useState<WatchStatus | null>(null);
  const [connected, setConnected] = useState(false);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const seen = useRef(new Set<string>());
  const refreshTimer = useRef<ReturnType<typeof setTimeout> | null>(null);

  const refresh = useCallback(async () => {
    try {
      const res = await fetch("/api/workspace", { cache: "no-store" });
      if (!res.ok) throw new Error(`HTTP ${res.status}`);
      setIndex((await res.json()) as WorkspaceIndex);
      setError(null);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Could not load the workspace");
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    const first = setTimeout(() => void refresh(), 0);
    const es = new EventSource("/api/watch");

    const scheduleRefresh = () => {
      if (refreshTimer.current) clearTimeout(refreshTimer.current);
      refreshTimer.current = setTimeout(() => void refresh(), 350);
    };

    es.addEventListener("hello", (m) => {
      const data = JSON.parse((m as MessageEvent).data) as WatchStatus & { recent: FeedEvent[] };
      setStatus({ watching: data.watching, dirs: data.dirs, gitAvailable: data.gitAvailable });
      for (const e of data.recent) seen.current.add(e.id);
      setEvents(data.recent.slice().reverse());
      setConnected(true);
    });
    for (const type of LIVE_TYPES) {
      es.addEventListener(type, (m) => {
        const e = JSON.parse((m as MessageEvent).data) as FeedEvent;
        if (seen.current.has(e.id)) return;
        seen.current.add(e.id);
        setEvents((prev) => [e, ...prev].slice(0, MAX_EVENTS));
        toast(describe(e), { duration: 3500 });
        scheduleRefresh();
      });
    }
    es.onopen = () => setConnected(true);
    es.onerror = () => setConnected(false); // EventSource reconnects on its own

    return () => {
      clearTimeout(first);
      if (refreshTimer.current) clearTimeout(refreshTimer.current);
      es.close();
    };
  }, [refresh]);

  const value = useMemo(
    () => ({ index, events, status, connected, loading, error, refresh }),
    [index, events, status, connected, loading, error, refresh],
  );
  return <WorkspaceContext.Provider value={value}>{children}</WorkspaceContext.Provider>;
}

export function useWorkspace(): WorkspaceContextValue {
  const ctx = useContext(WorkspaceContext);
  if (!ctx) throw new Error("useWorkspace must be used inside <WorkspaceProvider>");
  return ctx;
}
