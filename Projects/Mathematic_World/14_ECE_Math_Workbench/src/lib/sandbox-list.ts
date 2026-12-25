"use client";

import { getJson } from "@/lib/client";
import type { SandboxCategory, SandboxItem } from "@/lib/sandbox-search";
import type { WatchEvent } from "@/lib/types";
import { SANDBOX_FOLDER } from "@/lib/views";
import { useEffect, useMemo, useState } from "react";

/** The active project's sandboxes with their serials, titles and categories. */
export interface SandboxList {
  /** Digest of every file's path and mtime (and of the index file); changes when anything in the list could. */
  stamp: string;
  exists: boolean;
  categories: SandboxCategory[];
  sandboxes: SandboxItem[];
}
type Reply = ({ project: string; unchanged: true } | ({ project: string; unchanged?: false } & SandboxList));

const cacheKey = (project: string) => `wb.list.${project}`;
function readCache(project: string): SandboxList | null {
  try {
    const c = JSON.parse(localStorage.getItem(cacheKey(project)) ?? "null") as SandboxList | null;
    return c && typeof c.stamp === "string" && Array.isArray(c.sandboxes) && Array.isArray(c.categories) ? c : null;
  } catch {
    return null;
  }
}
function writeCache(project: string, data: SandboxList) {
  try {
    localStorage.setItem(cacheKey(project), JSON.stringify(data));
  } catch {} // storage full: the list still works, it is just fetched every time
}

/**
 * Shows the cached list of a project at once, then asks the server whether it is still current (the server compares
 * the stamp and re-reads titles only when a file changed). Files added, renamed or saved while open refresh it too.
 */
export function useSandboxList(project: string | null, onEvent: (fn: (e: WatchEvent) => void) => () => void) {
  const cached = useMemo(() => (project ? readCache(project) : null), [project]);
  const [fresh, setFresh] = useState<{ project: string; data: SandboxList | null; error: string | null } | null>(null);
  const [version, setVersion] = useState(0);

  useEffect(() => {
    let t: ReturnType<typeof setTimeout> | undefined;
    const off = onEvent((e) => {
      if (!e.path?.startsWith(`${SANDBOX_FOLDER}/`)) return;
      clearTimeout(t);
      t = setTimeout(() => setVersion((v) => v + 1), 250);
    });
    return () => {
      off();
      clearTimeout(t);
    };
  }, [onEvent]);

  useEffect(() => {
    if (!project) return;
    let cancelled = false;
    const have = readCache(project);
    getJson<Reply>(`/api/sandboxes?project=${encodeURIComponent(project)}${have ? `&stamp=${have.stamp}` : ""}`)
      .then((r) => {
        if (cancelled || r.project !== project) return;
        if (r.unchanged) {
          setFresh((cur) => (cur?.project === project && cur.data ? cur : { project, data: have, error: null }));
          return;
        }
        const data: SandboxList = { stamp: r.stamp, exists: r.exists, categories: r.categories, sandboxes: r.sandboxes };
        writeCache(project, data);
        setFresh({ project, data, error: null });
      })
      .catch((e: Error) => !cancelled && setFresh((cur) => ({ project, data: cur?.project === project ? cur.data : null, error: e.message })));
    return () => {
      cancelled = true;
    };
  }, [project, version]);

  const mine = fresh?.project === project ? fresh : null; // never a list of the previous project
  const data = mine?.data ?? cached;
  return { data, error: data ? null : (mine?.error ?? null) };
}
