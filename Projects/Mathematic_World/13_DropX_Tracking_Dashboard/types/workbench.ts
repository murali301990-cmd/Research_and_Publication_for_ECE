// Shapes for the Desktop Workbench (sidebar projects/folders, file grid, telemetry drawers).

export interface WbSub {
  id: string;
  title: string;
  folderRef?: string;
  done: boolean;
}
export interface WbChapter {
  num: string;
  title: string;
  subchapters: WbSub[];
}
export interface WbProject {
  id: string;
  name: string;
  rev: string;
  chapters: WbChapter[];
  done: number;
  total: number;
  hasFolder: boolean; // Projects/<name>/ exists on disk
}

export interface WbFolder {
  name: string;
  base: string; // workspace-relative path
  exists: boolean;
  files: number;
  shared: boolean; // 00_Project_Management lives at the workspace root
  lastModified: number;
}

export interface WbFile {
  path: string; // workspace-relative, posix
  name: string;
  sub: string; // subfolder inside the selected folder, or "Root"
  ext: string;
  size: number;
  mtime: number;
  locked: boolean; // inside 04_Manufacturing_Outputs/Rev*/
}

export interface WbSlxPair {
  slx: string;
  m: string | null;
}

export interface WbFolderFiles {
  base: string;
  files: WbFile[];
  truncated: boolean;
  slx: WbSlxPair[];
}

export interface WbProcesses {
  jobs: { name: string; detail: string; running: boolean }[];
  software: { software: string; category: string; instances: number; ramMb: number }[];
  running: number;
  sampledAt: number;
  error?: string;
}

export interface WbTokenEntry {
  timestamp: string;
  agent: string;
  searchQuery: string;
  inputTokens: number;
  outputTokens: number;
  totalTokens: number;
}
export interface WbTokens {
  project: string;
  source: string | null; // workspace-relative file the numbers come from, null = nothing logged yet
  limitTokens: number | null;
  usedTokens: number;
  agents: { agent: string; total: number; searches: number }[];
  searches: WbTokenEntry[];
}

export interface WbMcpServer {
  id: string;
  command: string;
  scope: "workspace" | "project";
  scriptFound: boolean | null; // null = not a local script
}
export interface WbPlugins {
  mcp: WbMcpServer[];
  skills: { name: string; path: string }[];
  plugins: { id: string; type: string; name: string; enabled: boolean }[];
  pluginSource: string | null;
  claudePlugin: boolean;
}

export interface WbChecklistItem {
  id: string;
  topic: string;
  detail: string;
  done: boolean;
}
export interface WbRagStatus {
  id: "math" | "ee";
  title: string;
  folder: string;
  exists: boolean;
  filesIndexed: number;
  chunks: number;
  dataFiles: number;
  lastIndexed: number | null;
  filterName: string;
  filterValues: string[];
  lastEval: { passed?: boolean; metrics?: Record<string, number>; ran_at?: string; seconds?: number } | null;
}
export interface WbEvals {
  stateSource: string | null;
  evals: WbChecklistItem[];
  serving: WbChecklistItem[];
  rags: WbRagStatus[];
  ollama: { reachable: boolean; models: string[] };
}

export interface WbSecurity {
  policies: { name: string; status: "ENFORCED" | "WARN"; detail: string }[];
  lint: { rule: string; count: number }[];
  lintTotal: number;
  releases: { path: string; files: number; recentlyModified: number }[];
  checklist: WbChecklistItem[];
  checklistSource: string | null;
}

export interface WbRagHit {
  citation: string;
  section: string;
  path: string;
  tags: string;
  kind: string;
  score: number;
  text: string;
  verify: { summary: unknown } | null;
}
export interface WbRagSearch {
  ok: boolean;
  error?: string;
  hits?: WbRagHit[];
  retrieval_ms?: number;
  total_ms?: number;
}
