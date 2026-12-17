import { promises as fs } from 'node:fs'
import path from 'node:path'
import type { FileEntry, FileKind, IdeaEntry, Prompt, PromptFile, Sandbox, Topic, WorkspaceIndex } from '../shared/types.js'
import { parseIdeasLog, parsePrompts } from './promptParser.js'

export const IGNORED_DIRS = new Set(['node_modules', '.git', '__pycache__', 'dist', '.vite'])

const IMAGE_EXT = new Set(['.jpg', '.jpeg', '.png', '.gif', '.webp', '.svg'])
const CODE_EXT = new Set(['.ts', '.tsx', '.js', '.jsx', '.mjs', '.py', '.css', '.ps1', '.bat'])

export const toPosix = (p: string) => p.split(path.sep).join('/')

/** True when any path segment is an ignored directory name. */
export function isIgnoredPath(p: string): boolean {
  return toPosix(p).split('/').some((seg) => IGNORED_DIRS.has(seg))
}

export function classifyFile(relPath: string): FileKind {
  const base = path.posix.basename(toPosix(relPath))
  const ext = path.posix.extname(base).toLowerCase()
  if (/^IDEAS_LOG\.md$/i.test(base)) return 'idea'
  if (/^Claude_Code_Prompts?[\w.-]*\.md$/i.test(base)) return 'prompt'
  if (IMAGE_EXT.has(ext)) return 'image'
  if (ext === '.html' || ext === '.htm') return 'sandbox'
  if (ext === '.md' || ext === '.txt') return 'doc'
  if (CODE_EXT.has(ext)) return 'code'
  if (ext === '.json') return 'data'
  return 'other'
}

/** "01_02_Equalities" -> "1.2"; "ch1_2_number_line" -> "1.2"; "..._L1.2_..." -> "1.2". */
export function lessonKey(name: string): string | undefined {
  let m = /^(\d+)_(\d+)_/.exec(name)
  if (m) return `${Number(m[1])}.${Number(m[2])}`
  m = /^ch(\d+)_(\d+)(?:_|$)/i.exec(name)
  if (m) return `${Number(m[1])}.${Number(m[2])}`
  m = /(?:^|[_-])L(\d+)\.(\d+)/.exec(name)
  if (m) return `${Number(m[1])}.${Number(m[2])}`
  return undefined
}

async function walk(abs: string, root: string, out: FileEntry[]): Promise<void> {
  let entries: import('node:fs').Dirent[]
  try {
    entries = await fs.readdir(abs, { withFileTypes: true })
  } catch {
    return
  }
  for (const e of entries) {
    if (IGNORED_DIRS.has(e.name)) continue
    const full = path.join(abs, e.name)
    if (e.isDirectory()) {
      await walk(full, root, out)
    } else if (e.isFile()) {
      try {
        const st = await fs.stat(full)
        const rel = toPosix(path.relative(root, full))
        out.push({ path: rel, kind: classifyFile(rel), size: st.size, mtime: st.mtimeMs })
      } catch {
        /* file vanished mid-scan */
      }
    }
  }
}

export async function scanFiles(root: string, watchDirs: string[]): Promise<FileEntry[]> {
  const out: FileEntry[] = []
  for (const d of watchDirs) await walk(path.resolve(root, d), root, out)
  return out
}

export function findSandboxes(files: FileEntry[]): Sandbox[] {
  const out: Sandbox[] = []
  for (const f of files) {
    const parts = f.path.split('/')
    const name = parts[parts.length - 1]
    if (f.kind === 'sandbox' && parts.some((p) => /sandbox/i.test(p)) && !parts.includes('vendor')) {
      out.push({ path: f.path, name, type: 'html', mtime: f.mtime, key: lessonKey(name) })
    } else if (name === 'package.json' && parts.length >= 3 && /React_Sandboxes/i.test(parts[parts.length - 3])) {
      const app = parts[parts.length - 2]
      out.push({ path: parts.slice(0, -1).join('/'), name: app, type: 'react', mtime: f.mtime, key: lessonKey(app) })
    }
  }
  return out
}

export function groupTopics(
  files: FileEntry[],
  promptsByFile: Map<string, Prompt[]>,
  sandboxes: Sandbox[],
): Topic[] {
  const dirs = new Map<string, FileEntry[]>()
  for (const f of files) {
    if (f.kind !== 'image' && f.kind !== 'prompt') continue
    const dir = path.posix.dirname(f.path)
    if (!dirs.has(dir)) dirs.set(dir, [])
    dirs.get(dir)!.push(f)
  }
  const topics: Topic[] = []
  for (const [dir, list] of dirs) {
    const name = path.posix.basename(dir)
    const key = lessonKey(name)
    const images = list.filter((f) => f.kind === 'image').sort((a, b) => a.path.localeCompare(b.path))
    const promptFiles: PromptFile[] = list
      .filter((f) => f.kind === 'prompt')
      .sort((a, b) => a.path.localeCompare(b.path))
      .map((f) => ({ path: f.path, mtime: f.mtime, prompts: promptsByFile.get(f.path) ?? [] }))
    const matched = key ? sandboxes.filter((s) => s.key === key) : []
    topics.push({
      id: dir,
      name,
      key,
      images,
      promptFiles,
      promptCount: promptFiles.reduce((n, p) => n + p.prompts.length, 0),
      lastModified: Math.max(0, ...list.map((f) => f.mtime)),
      sandboxes: matched,
      status: matched.length ? 'live' : 'idea',
    })
  }
  return topics.sort((a, b) => a.name.localeCompare(b.name))
}

export interface BuildOptions {
  root: string
  watchDirs: string[]
  ideasLogPath: string // relative to root
}

export async function buildIndex({ root, watchDirs, ideasLogPath }: BuildOptions): Promise<WorkspaceIndex> {
  const files = await scanFiles(root, watchDirs)
  const promptsByFile = new Map<string, Prompt[]>()
  for (const f of files.filter((x) => x.kind === 'prompt')) {
    try {
      promptsByFile.set(f.path, parsePrompts(await fs.readFile(path.join(root, f.path), 'utf8')))
    } catch {
      promptsByFile.set(f.path, [])
    }
  }
  let ideas: IdeaEntry[] = []
  try {
    ideas = parseIdeasLog(await fs.readFile(path.join(root, ideasLogPath), 'utf8'))
  } catch {
    /* no log yet */
  }
  const sandboxes = findSandboxes(files)
  const topics = groupTopics(files, promptsByFile, sandboxes)
  const lastUpdated = Math.max(0, ...files.map((f) => f.mtime))
  return {
    topics,
    sandboxes,
    ideas,
    summary: {
      totalTopics: topics.length,
      totalIdeas: sandboxes.length + ideas.length,
      totalPrompts: topics.reduce((n, t) => n + t.promptCount, 0),
      lastUpdated,
    },
    generatedAt: Date.now(),
    roots: watchDirs,
  }
}
