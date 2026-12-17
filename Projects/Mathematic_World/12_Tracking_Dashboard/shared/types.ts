export type FileKind = 'image' | 'prompt' | 'sandbox' | 'idea' | 'doc' | 'code' | 'data' | 'other'

export interface FileEntry {
  path: string // posix, relative to workspace root
  kind: FileKind
  size: number
  mtime: number
}

export interface Prompt {
  n: number
  title: string
  image?: string
  text: string
}

export interface PromptFile {
  path: string
  mtime: number
  prompts: Prompt[]
}

export interface Sandbox {
  path: string
  name: string
  type: 'html' | 'react'
  mtime: number
  key?: string // lesson key such as "1.2"
}

export interface Topic {
  id: string // relative folder path
  name: string
  key?: string
  images: FileEntry[]
  promptFiles: PromptFile[]
  promptCount: number
  lastModified: number
  sandboxes: Sandbox[]
  status: 'live' | 'idea'
}

export interface IdeaEntry {
  title: string
  date: string
  topic?: string
  body: string
}

export interface WorkspaceIndex {
  topics: Topic[]
  sandboxes: Sandbox[]
  ideas: IdeaEntry[]
  summary: { totalTopics: number; totalIdeas: number; totalPrompts: number; lastUpdated: number }
  generatedAt: number
  roots: string[]
}

export type EventType = 'file_added' | 'file_modified' | 'file_removed' | 'git_commit'

export interface FeedEvent {
  id: string
  type: EventType
  path: string
  kind: FileKind
  ts: number
  size?: number
  hash?: string
  message?: string
  historic?: boolean
}

export interface GitState {
  available: boolean
  root?: string
  status: { code: string; path: string }[]
  log: { hash: string; date: string; subject: string }[]
}

export interface PreviewResult {
  path: string
  kind: FileKind
  exists: boolean
  text?: string
  truncated?: boolean
  diff?: string
}

export type ServerMessage =
  | { type: 'hello'; events: FeedEvent[]; index: WorkspaceIndex; git: GitState }
  | { type: 'event'; event: FeedEvent }
  | { type: 'index'; index: WorkspaceIndex }
  | { type: 'git'; git: GitState }
