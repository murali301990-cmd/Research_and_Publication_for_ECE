"use client";

import { useCallback, useEffect, useState } from "react";
import { useWorkspace } from "@/components/dashboard/workspace-provider";

/** Fetches a JSON endpoint and refetches whenever the workspace index changes (live updates). */
export function useApi<T>(url: string) {
  const { index } = useWorkspace();
  const stamp = index?.generatedAt ?? 0;
  const [data, setData] = useState<T | null>(null);
  const [error, setError] = useState<string | null>(null);

  const load = useCallback(async () => {
    try {
      const res = await fetch(url, { cache: "no-store" });
      if (!res.ok) throw new Error(`HTTP ${res.status}`);
      setData((await res.json()) as T);
      setError(null);
    } catch (e) {
      setError(e instanceof Error ? e.message : "Request failed");
    }
  }, [url]);

  useEffect(() => {
    const t = setTimeout(() => void load(), 0);
    return () => clearTimeout(t);
  }, [load, stamp]);

  return { data, error };
}
