export type ProjectStatus = "active" | "completed";

export interface SubChapter {
  id: string;
  title: string;
  folderRef?: string;
  done: boolean;
}

export interface Chapter {
  num: string;
  title: string;
  subchapters: SubChapter[];
}

export interface Project {
  id: string;
  name: string;
  rev: string;
  status: ProjectStatus;
  chapters: Chapter[];
  done: number;
  total: number;
  /** Projects/<name>/ exists on disk */
  onDisk: boolean;
}

export interface FileEntry {
  /** Path relative to Projects/<project>/ (posix) */
  path: string;
  name: string;
  folder: string;
  /** Sub-folder inside `folder` ("" at its root) */
  sub: string;
  ext: string;
  size: number;
  mtime: number;
}

export interface FolderGroup {
  folder: string;
  exists: boolean;
  files: FileEntry[];
  total: number;
  truncated: boolean;
}

export interface FilesResponse {
  project: string;
  view: string;
  groups: FolderGroup[];
}

export interface SummaryResponse {
  project: string;
  counts: Record<string, number>;
}

export interface WatchEvent {
  kind: "add" | "change" | "unlink" | "ready";
  /** Relative to Projects/<project>/ */
  path?: string;
  folder?: string;
  ts: number;
}

/** What a sandbox sends with `window.wb.report(...)` (see docs/SANDBOX_API.md). */
export interface SandboxTelemetry {
  title?: string;
  params?: Record<string, number | string | boolean>;
  equations?: string[];
  steps?: string[];
  /** Full derivation lines (inline $…$ math), shown under the steps. */
  derivation?: string[];
}
