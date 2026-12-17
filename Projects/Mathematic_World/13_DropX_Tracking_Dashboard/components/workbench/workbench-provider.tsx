"use client";

import { useWorkspace } from "@/components/dashboard/workspace-provider";
import { postJson } from "@/lib/client";
import type { WbFolder, WbProject } from "@/types/workbench";
import { createContext, useCallback, useContext, useEffect, useMemo, useState } from "react";

interface WorkbenchValue {
  projects: WbProject[];
  projectsError: string | null;
  project: WbProject | null;
  folders: WbFolder[];
  totalFiles: number;
  folder: string;
  setProject: (id: string) => void;
  setFolder: (name: string) => void;
  reloadProjects: () => Promise<void>;
  addProject: (name: string) => Promise<string | null>;
  toggleSub: (chIdx: number, subId: string) => Promise<void>;
}

const Ctx = createContext<WorkbenchValue | null>(null);
const LS_PROJECT = "wb.project";
const LS_FOLDER = "wb.folder";
export const DEFAULT_FOLDER = "00_Project_Management";

export function WorkbenchProvider({ children }: { children: React.ReactNode }) {
  const { index } = useWorkspace();
  const stamp = index?.generatedAt ?? 0;
  const [projects, setProjects] = useState<WbProject[]>([]);
  const [projectsError, setProjectsError] = useState<string | null>(null);
  const [projectId, setProjectId] = useState<string | null>(null);
  const [folder, setFolderState] = useState<string>(DEFAULT_FOLDER);
  const [folders, setFolders] = useState<WbFolder[]>([]);
  const [totalFiles, setTotalFiles] = useState(0);

  // restore the last selection after hydration
  useEffect(() => {
    const t = setTimeout(() => {
      setProjectId(localStorage.getItem(LS_PROJECT));
      setFolderState(localStorage.getItem(LS_FOLDER) || DEFAULT_FOLDER);
    }, 0);
    return () => clearTimeout(t);
  }, []);

  const reloadProjects = useCallback(async () => {
    try {
      const r = await fetch("/api/workbench/projects", { cache: "no-store" });
      const j = (await r.json()) as { projects: WbProject[]; error?: string };
      setProjects(j.projects);
      setProjectsError(j.error ?? null);
    } catch {
      setProjectsError("Could not load projects");
    }
  }, []);

  // the TOC is a watched file, so every live change also refreshes the project list
  useEffect(() => {
    const t = setTimeout(() => void reloadProjects(), 0);
    return () => clearTimeout(t);
  }, [reloadProjects, stamp]);

  const project = useMemo(
    () => projects.find((p) => p.id === projectId) ?? projects.find((p) => p.hasFolder) ?? projects[0] ?? null,
    [projects, projectId],
  );
  const projectName = project?.name ?? "";

  useEffect(() => {
    if (!projectName) return;
    let cancelled = false;
    fetch(`/api/workbench/folders?project=${encodeURIComponent(projectName)}`, { cache: "no-store" })
      .then((r) => r.json())
      .then((j: { folders: WbFolder[]; total: number }) => {
        if (cancelled) return;
        setFolders(j.folders);
        setTotalFiles(j.total);
      })
      .catch(() => {});
    return () => {
      cancelled = true;
    };
  }, [projectName, stamp]);

  const setProject = useCallback((id: string) => {
    setProjectId(id);
    localStorage.setItem(LS_PROJECT, id);
  }, []);
  const setFolder = useCallback((name: string) => {
    setFolderState(name);
    localStorage.setItem(LS_FOLDER, name);
  }, []);

  const addProject = useCallback(
    async (name: string) => {
      const r = await postJson<{ ok: boolean; project?: WbProject }>("/api/workbench/projects", { name });
      if (!r.ok || !r.project) return r.error ?? "Could not add the project";
      await reloadProjects();
      setProject(r.project.id);
      setFolder(DEFAULT_FOLDER);
      return null;
    },
    [reloadProjects, setProject, setFolder],
  );

  const toggleSub = useCallback(
    async (chIdx: number, subId: string) => {
      if (!project) return;
      // optimistic flip, then reconcile with what was written to the TOC
      setProjects((prev) =>
        prev.map((p) => {
          if (p.id !== project.id) return p;
          const chapters = p.chapters.map((c, i) =>
            i !== chIdx ? c : { ...c, subchapters: c.subchapters.map((s) => (s.id === subId ? { ...s, done: !s.done } : s)) },
          );
          const subs = chapters.flatMap((c) => c.subchapters);
          return { ...p, chapters, done: subs.filter((s) => s.done).length };
        }),
      );
      const r = await postJson<{ project?: WbProject }>("/api/workbench/toggle", { projectId: project.id, chIdx, subId });
      if (r.project) setProjects((prev) => prev.map((p) => (p.id === r.project!.id ? r.project! : p)));
      else await reloadProjects();
    },
    [project, reloadProjects],
  );

  const value = useMemo(
    () => ({ projects, projectsError, project, folders, totalFiles, folder, setProject, setFolder, reloadProjects, addProject, toggleSub }),
    [projects, projectsError, project, folders, totalFiles, folder, setProject, setFolder, reloadProjects, addProject, toggleSub],
  );
  return <Ctx.Provider value={value}>{children}</Ctx.Provider>;
}

export function useWorkbench(): WorkbenchValue {
  const v = useContext(Ctx);
  if (!v) throw new Error("useWorkbench must be used inside <WorkbenchProvider>");
  return v;
}
