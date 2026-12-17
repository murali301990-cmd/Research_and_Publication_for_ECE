import express from 'express'
import { createServer } from 'node:http'
import { promises as fs, existsSync } from 'node:fs'
import path from 'node:path'
import type { AddressInfo } from 'node:net'
import { WebSocketServer, WebSocket } from 'ws'
import type { FeedEvent, GitState, PreviewResult, ServerMessage, WorkspaceIndex } from '../shared/types.js'
import { buildIndex, classifyFile, isIgnoredPath, scanFiles, toPosix } from './indexer.js'
import { findGitRoot, readDiff, readGitState } from './git.js'
import { IDEAS_LOG_HEADER, formatIdeaEntry } from './promptParser.js'
import { nextId, startWatcher } from './watcher.js'


export const DEFAULT_DIRS = [
  '08_Interactive_Sandboxes',
  '07_Study_and_Important_Notes',
  '00_Project_Management',
  'Projects/Mathematic_World/00_Project_Management',
  'Projects/Mathematic_World/08_Study_and_Important_Notes',
  'Projects/Mathematic_World/09_Interactive_Sandboxes',
  'Projects/Mathematic_World/11_React_Sandboxes',
]

export interface ServerOptions {
  root: string
  port?: number // 0 = ephemeral
  distDir?: string
  watchDirs?: string[]
  ideasLog?: string
  host?: string
}

export interface RunningServer {
  port: number
  url: string
  watchDirs: string[]
  gitRoot: string | null
  close(): Promise<void>
}

const TEXT_EXT = new Set(['.md', '.txt', '.json', '.py', '.ts', '.tsx', '.js', '.mjs', '.css', '.html', '.htm', '.ps1', '.bat', '.csv'])
const SERVE_EXT = new Set([...TEXT_EXT, '.jpg', '.jpeg', '.png', '.gif', '.webp', '.svg', '.woff', '.woff2', '.ttf'])

export async function startServer(opts: ServerOptions): Promise<RunningServer> {
  const ROOT = path.resolve(opts.root)
  const HOST = opts.host ?? '127.0.0.1'
  const wanted = (opts.watchDirs ?? DEFAULT_DIRS).filter((d) => existsSync(path.join(ROOT, d)))
  const WATCH_DIRS = wanted.length ? wanted : ['.']
  const IDEAS_LOG = opts.ideasLog ?? (WATCH_DIRS.includes('08_Interactive_Sandboxes') ? '08_Interactive_Sandboxes/IDEAS_LOG.md' : 'IDEAS_LOG.md')
  const GIT_ROOT = findGitRoot(ROOT)
  /** Resolve a user-supplied relative path, refusing anything outside the watched roots. */
  function safeResolve(rel: unknown): string | null {
    if (typeof rel !== 'string' || !rel || rel.includes('\0')) return null
    const abs = path.resolve(ROOT, rel)
    const relBack = toPosix(path.relative(ROOT, abs))
    if (relBack.startsWith('..') || path.isAbsolute(relBack) || isIgnoredPath(relBack)) return null
    const inRoot = WATCH_DIRS.some((d) => d === '.' || relBack === d || relBack.startsWith(d + '/'))
    return inRoot ? abs : null
  }

  let index: WorkspaceIndex
  let git: GitState = { available: false, status: [], log: [] }
  const events: FeedEvent[] = []
  const MAX_EVENTS = 500

  const clients = new Set<WebSocket>()
  function broadcast(msg: ServerMessage) {
    const data = JSON.stringify(msg)
    for (const c of clients) if (c.readyState === WebSocket.OPEN) c.send(data)
  }
  function pushEvent(e: FeedEvent) {
    events.unshift(e)
    if (events.length > MAX_EVENTS) events.length = MAX_EVENTS
    broadcast({ type: 'event', event: e })
  }

  let rebuildTimer: NodeJS.Timeout | undefined
  let rebuilding = false
  let rebuildAgain = false
  function scheduleRebuild(delay = 120) {
    clearTimeout(rebuildTimer)
    rebuildTimer = setTimeout(async () => {
      if (rebuilding) {
        rebuildAgain = true
        return
      }
      rebuilding = true
      try {
        index = await buildIndex({ root: ROOT, watchDirs: WATCH_DIRS, ideasLogPath: IDEAS_LOG })
        broadcast({ type: 'index', index })
      } catch (err) {
        console.error('[index]', err)
      } finally {
        rebuilding = false
        if (rebuildAgain) {
          rebuildAgain = false
          scheduleRebuild(0)
        }
      }
    }, delay)
  }

  async function pollGit() {
    if (!GIT_ROOT) return
    const next = await readGitState(GIT_ROOT)
    const prevHashes = new Set(git.log.map((c) => c.hash))
    const firstRun = git.log.length === 0 && !git.available
    const changed = JSON.stringify(next) !== JSON.stringify(git)
    if (!firstRun) {
      for (const c of [...next.log].reverse()) {
        if (!prevHashes.has(c.hash)) {
          pushEvent({ id: nextId(), type: 'git_commit', path: '', kind: 'other', ts: Date.parse(c.date) || Date.now(), hash: c.hash, message: c.subject })
        }
      }
    }
    git = next
    if (changed) broadcast({ type: 'git', git })
  }

  async function seedHistory() {
    const files = await scanFiles(ROOT, WATCH_DIRS)
    files
      .sort((a, b) => b.mtime - a.mtime)
      .slice(0, 60)
      .reverse()
      .forEach((f) => events.unshift({ id: nextId(), type: 'file_modified', path: f.path, kind: f.kind, ts: f.mtime, size: f.size, historic: true }))
  }

  const app = express()
  app.disable('x-powered-by')
  app.use(express.json({ limit: '64kb' }))

  app.get('/api/state', (_req, res) => res.json({ index, git, events }))

  app.get('/api/preview', async (req, res) => {
    const rel = String(req.query.path ?? '')
    const abs = safeResolve(rel)
    if (!abs) return void res.status(400).json({ error: 'path not allowed' })
    const kind = classifyFile(rel)
    const out: PreviewResult = { path: rel, kind, exists: false }
    try {
      const st = await fs.stat(abs)
      out.exists = st.isFile()
      if (out.exists && TEXT_EXT.has(path.extname(abs).toLowerCase())) {
        const buf = await fs.readFile(abs)
        out.truncated = buf.length > 120_000
        out.text = buf.subarray(0, 120_000).toString('utf8')
      }
      if (out.exists && GIT_ROOT) out.diff = await readDiff(GIT_ROOT, path.relative(GIT_ROOT, abs))
    } catch {
      /* removed file: exists=false */
    }
    res.json(out)
  })

  app.get('/files/*rest', (req, res) => {
    const rel = ([] as string[]).concat((req.params as { rest: string | string[] }).rest).join('/')
    const abs = safeResolve(rel)
    if (!abs || !SERVE_EXT.has(path.extname(abs).toLowerCase())) return void res.status(404).end()
    res.setHeader('X-Content-Type-Options', 'nosniff')
    res.sendFile(abs, (err) => err && !res.headersSent && res.status(404).end())
  })

  app.get('/api/ideas', (_req, res) => res.json(index?.ideas ?? []))

  app.post('/api/ideas', async (req, res) => {
    if (!req.is('application/json')) return void res.status(415).json({ error: 'JSON required' })
    const { title, topic, body } = (req.body ?? {}) as Record<string, unknown>
    if (typeof title !== 'string' || !title.trim() || title.length > 200) return void res.status(400).json({ error: 'title required (max 200 chars)' })
    if (topic !== undefined && (typeof topic !== 'string' || topic.length > 200)) return void res.status(400).json({ error: 'bad topic' })
    if (body !== undefined && (typeof body !== 'string' || body.length > 8000)) return void res.status(400).json({ error: 'bad body' })
    const abs = path.join(ROOT, IDEAS_LOG)
    try {
      await fs.mkdir(path.dirname(abs), { recursive: true })
      const exists = existsSync(abs)
      const entry = formatIdeaEntry({ title, topic: topic as string | undefined, body: body as string | undefined })
      await fs.appendFile(abs, (exists ? '\n' : IDEAS_LOG_HEADER) + entry, 'utf8')
      res.status(201).json({ ok: true, path: IDEAS_LOG })
    } catch (err) {
      console.error('[ideas]', err)
      res.status(500).json({ error: 'could not write IDEAS_LOG.md' })
    }
  })

  const dist = opts.distDir
  if (dist && existsSync(dist)) {
    app.use(express.static(dist))
    app.get('/{*splat}', (_req, res) => res.sendFile(path.join(dist, 'index.html')))
  }

  const server = createServer(app)
  const wss = new WebSocketServer({ server, path: '/ws' })
  wss.on('connection', (ws) => {
    clients.add(ws)
    ws.on('close', () => clients.delete(ws))
    ws.on('error', () => clients.delete(ws))
    const hello: ServerMessage = { type: 'hello', events, index, git }
    ws.send(JSON.stringify(hello))
  })


  index = await buildIndex({ root: ROOT, watchDirs: WATCH_DIRS, ideasLogPath: IDEAS_LOG })
  await seedHistory()
  git = await readGitState(GIT_ROOT)
  const watcher = startWatcher(ROOT, WATCH_DIRS, (e) => {
    pushEvent(e)
    scheduleRebuild()
  })
  const gitTimer = GIT_ROOT ? setInterval(() => void pollGit(), 4000) : undefined
  await new Promise<void>((resolve, reject) => {
    server.once('error', reject)
    server.listen(opts.port ?? 0, HOST, resolve)
  })
  const port = (server.address() as AddressInfo).port
  return {
    port,
    url: `http://${HOST}:${port}`,
    watchDirs: WATCH_DIRS,
    gitRoot: GIT_ROOT,
    async close() {
      clearInterval(gitTimer)
      clearTimeout(rebuildTimer)
      await watcher.close()
      for (const c of clients) c.terminate()
      wss.close()
      await new Promise<void>((r) => server.close(() => r()))
    },
  }
}
