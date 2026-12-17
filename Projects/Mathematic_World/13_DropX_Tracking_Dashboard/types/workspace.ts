// Shapes shared by the Route Handlers (server) and the dashboard UI (client).

export type FileKind =
  | "idea"
  | "prompt"
  | "image"
  | "sandbox"
  | "doc"
  | "code"
  | "data"
  | "sim"
  | "ecad"
  | "pdf"
  | "csv"
  | "other";

/** Workspace domains 00-09 (matched by folder name, wherever the numbering differs) + archive. */
export type DomainId = "00" | "01" | "02" | "03" | "04" | "05" | "06" | "07" | "08" | "09" | "99" | "xx";

export type ChangeType = "file_added" | "file_modified" | "file_removed";
export type FeedEventType = ChangeType | "git_update";

export interface FileEntry {
  path: string; // posix, relative to the workspace root
  kind: FileKind;
  domain: DomainId;
  size: number;
  mtime: number;
}

export interface Prompt {
  n: number;
  title: string;
  text: string;
  image?: string;
}

export interface PromptFile {
  path: string;
  mtime: number;
  prompts: Prompt[];
}

export interface Sandbox {
  path: string;
  name: string;
  mtime: number;
  key?: string; // lesson key such as "1.2"
}

export interface Topic {
  id: string; // folder path relative to the workspace root
  name: string;
  key?: string;
  images: FileEntry[];
  promptFiles: PromptFile[];
  promptCount: number;
  lastModified: number;
  sandboxes: Sandbox[];
  status: "live" | "idea";
}

export interface IdeaEntry {
  date: string;
  title: string;
  type?: string;
  topic?: string;
  body: string;
}

export interface GitCommit {
  hash: string;
  date: string;
  subject: string;
}

export interface GitState {
  available: boolean;
  reason?: string;
  root?: string;
  status: { code: string; path: string }[];
  log: GitCommit[];
}

export interface ActivityPoint {
  day: string; // YYYY-MM-DD
  label: string;
  total: number;
  [domain: string]: string | number; // d00..d09, dxx
}

export interface LintFinding {
  rule: "filename-space" | "unpaired-slx" | "locked-release-modified";
  severity: "warning" | "error";
  path: string;
  message: string;
}

export interface DomainSummary {
  id: DomainId;
  label: string;
  files: number;
  lastModified: number;
}

export interface RecentFile extends FileEntry {
  type: "file_modified";
}

export interface WorkspaceIndex {
  topics: Topic[];
  sandboxes: Sandbox[];
  ideas: IdeaEntry[];
  recentFiles: FileEntry[];
  notes: FileEntry[]; // 07 study notes, derivations, LaTeX drafts, manuscripts
  activity: ActivityPoint[];
  git: GitState;
  domains: DomainSummary[];
  lint: LintFinding[];
  summary: {
    activeModules: number; // domains 00-09 that contain files
    totalModules: number;
    totalTopics: number;
    styleImages: number;
    totalPrompts: number;
    notes: number;
    simulations: number;
    sandboxFiles: number;
    recentChanges: number; // files touched in the last 24 hours
    totalFiles: number;
    truncated: boolean;
    lintTotal: number;
    lastUpdated: number;
  };
  watchDirs: string[];
  ideasLog: string;
  includeArchive: boolean;
  generatedAt: number;
}

export interface FeedEvent {
  id: string;
  type: FeedEventType;
  ts: number;
  path?: string;
  kind?: FileKind;
  domain?: DomainId;
  locked?: boolean; // change inside a LOCKED 04_Manufacturing_Outputs/Rev*/ release
  size?: number;
  commit?: GitCommit;
}

export interface WatchStatus {
  watching: boolean;
  dirs: string[];
  gitAvailable: boolean;
}

export interface ListedFile {
  path: string;
  name: string;
  size: number;
  mtime: number;
  project: string;
}

export interface TocSub {
  id: string;
  title: string;
  folderRef?: string;
  done: boolean;
}
export interface TocChapter {
  num: string;
  title: string;
  subchapters: TocSub[];
}
export interface TocProject {
  id: string;
  name: string;
  rev?: string;
  chapters: TocChapter[];
  done: number;
  total: number;
}
export interface TocData {
  jsonPath: string | null;
  projects: TocProject[];
  markdown: { path: string; mtime: number }[];
  error?: string;
}

export interface EngineeringData {
  datasheets: Record<string, ListedFile[]>; // category -> files
  sims: { files: ListedFile[]; unpaired: string[] };
  ecad: { projects: ListedFile[]; files: ListedFile[] };
  releases: { project: string; rev: string; path: string; files: ListedFile[] }[];
  firmware: ListedFile[];
  lab: { csv: ListedFile[]; thermal: ListedFile[]; other: ListedFile[] };
}

export interface AgentComponent {
  category: "FastAPI backend" | "Datasheet RAG" | "LangGraph agent" | "MCP server" | "Evals" | "Other";
  file: ListedFile;
}

export interface CsvPreview {
  path: string;
  columns: string[];
  rows: number[][];
  totalRows: number;
  truncated: boolean;
}
