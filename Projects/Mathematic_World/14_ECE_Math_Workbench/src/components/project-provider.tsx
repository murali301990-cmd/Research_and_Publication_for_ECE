"use client";

import { getJson, postJson } from "@/lib/client";
import type { Project, ProjectStatus, WatchEvent } from "@/lib/types";
import { DEFAULT_VIEW_HREF } from "@/lib/views";
import { useRouter } from "next/navigation";
import { createContext, useCallback, useContext, useEffect, useMemo, useRef, useState } from "react";

interface Ctx {
  projects: Project[];
  projectsError: string | null;
  /** The active project's name; every view and API call is scoped to it. */
  project: string | null;
  current: Project | null;
  /** Switches the active project and opens the default view. */
  setProject: (name: string) => void;
  showCompleted: boolean;
  setShowCompleted: (v: boolean) => void;
  addProject: (name: string) => Promise<void>;
  setStatus: (status: ProjectStatus) => Promise<void>;
  toggleSub: (chIdx: number, subId: string) => Promise<void>;
  /** Bumps on every file event of the active project: views refetch on it. */
  version: number;
  lastEvent: WatchEvent | null;
  connected: boolean;
  /** Subscribe to the active project's raw file events (the sandbox runner uses this). */
  onEvent: (fn: (e: WatchEvent) => void) => () => void;
}

const ProjectCtx = createContext<Ctx | null>(null);
const STORE_KEY = "wb.project";

export function ProjectProvider({ children }: { children: React.ReactNode }) {
  const router = useRouter();
  const [projects, setProjects] = useState<Project[]>([]);
  const [projectsError, setProjectsError] = useState<string | null>(null);
  const [chosen, setChosen] = useState<string | null>(null);
  const [showCompleted, setShowCompleted] = useState(false);
  const [version, setVersion] = useState(0);
  const [lastEvent, setLastEvent] = useState<WatchEvent | null>(null);
  const [connected, setConnected] = useState(false);
  const listeners = useRef(new Set<(e: WatchEvent) => void>());

  const reload = useCallback(async () => {
    try {
      const { projects } = await getJson<{ projects: Project[] }>("/api/projects");
      setProjects(projects);
      setProjectsError(null);
    } catch (e) {
      setProjectsError((e as Error).message);
    }
  }, []);

  useEffect(() => {
    const t = setTimeout(() => {
      setChosen(localStorage.getItem(STORE_KEY));
      void reload();
    }, 0);
    return () => clearTimeout(t);
  }, [reload]);

  // The stored choice if it is still registered, else the first active project on disk.
  const project = useMemo(() => {
    if (chosen && projects.some((p) => p.name === chosen)) return chosen;
    return projects.find((p) => p.status === "active" && p.onDisk)?.name ?? projects[0]?.name ?? null;
  }, [chosen, projects]);
  const current = projects.find((p) => p.name === project) ?? null;

  const setProject = useCallback((name: string) => {
    localStorage.setItem(STORE_KEY, name);
    setChosen(name);
    if (window.location.pathname !== DEFAULT_VIEW_HREF) router.push(DEFAULT_VIEW_HREF);
  }, [router]);

  // One event stream, for the active project only. Switching project closes the old stream.
  useEffect(() => {
    if (!project) return;
    const es = new EventSource(`/api/events?project=${encodeURIComponent(project)}`);
    es.onopen = () => setConnected(true);
    es.onerror = () => setConnected(false);
    es.onmessage = (m) => {
      const e = JSON.parse(m.data as string) as WatchEvent;
      if (e.kind === "ready") {
        setConnected(true);
        return;
      }
      setLastEvent(e);
      setVersion((v) => v + 1);
      for (const l of listeners.current) l(e);
    };
    return () => {
      es.close();
      setConnected(false);
      setLastEvent(null);
    };
  }, [project]);

  const onEvent = useCallback((fn: (e: WatchEvent) => void) => {
    listeners.current.add(fn);
    return () => {
      listeners.current.delete(fn);
    };
  }, []);

  const replace = useCallback((p: Project) => setProjects((list) => list.map((x) => (x.name === p.name ? p : x))), []);

  const addProject = useCallback(
    async (name: string) => {
      const { project: p } = await postJson<{ project: Project }>("/api/projects", { name });
      await reload();
      setProject(p.name);
    },
    [reload, setProject],
  );

  const setStatus = useCallback(
    async (status: ProjectStatus) => {
      if (!project) return;
      const { project: p } = await postJson<{ project: Project }>("/api/projects/status", { project, status });
      replace(p);
      setShowCompleted(status === "completed");
    },
    [project, replace],
  );

  const toggleSub = useCallback(
    async (chIdx: number, subId: string) => {
      if (!project) return;
      const { project: p } = await postJson<{ project: Project }>("/api/projects/toggle", { project, chIdx, subId });
      replace(p);
    },
    [project, replace],
  );

  const value = useMemo<Ctx>(
    () => ({ projects, projectsError, project, current, setProject, showCompleted, setShowCompleted, addProject, setStatus, toggleSub, version, lastEvent, connected, onEvent }),
    [projects, projectsError, project, current, setProject, showCompleted, addProject, setStatus, toggleSub, version, lastEvent, connected, onEvent],
  );
  return <ProjectCtx.Provider value={value}>{children}</ProjectCtx.Provider>;
}

export function useProject(): Ctx {
  const v = useContext(ProjectCtx);
  if (!v) throw new Error("useProject must be used inside <ProjectProvider>");
  return v;
}
