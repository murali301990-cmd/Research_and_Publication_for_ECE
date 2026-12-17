import chokidar from 'chokidar'
import path from 'node:path'
import { statSync } from 'node:fs'
import type { EventType, FeedEvent } from '../shared/types.js'
import { classifyFile, isIgnoredPath, toPosix } from './indexer.js'

let seq = 0
export const nextId = () => `${Date.now().toString(36)}-${(seq++).toString(36)}`

/** Collapses bursts of events on one path (editors fire several per save) into one. */
export function mergeType(prev: EventType | undefined, next: EventType): EventType {
  if (!prev) return next
  if (prev === 'file_added' && next === 'file_modified') return 'file_added'
  return next
}

export function startWatcher(root: string, dirs: string[], emit: (e: FeedEvent) => void, debounceMs = 60) {
  const abs = dirs.map((d) => path.resolve(root, d))
  const pending = new Map<string, { type: EventType; timer: NodeJS.Timeout }>()

  const queue = (type: EventType, full: string) => {
    const rel = toPosix(path.relative(root, full))
    if (isIgnoredPath(rel)) return
    const prev = pending.get(rel)
    if (prev) clearTimeout(prev.timer)
    const merged = mergeType(prev?.type, type)
    const timer = setTimeout(() => {
      pending.delete(rel)
      let size: number | undefined
      if (merged !== 'file_removed') {
        try {
          size = statSync(full).size
        } catch {
          /* gone */
        }
      }
      emit({ id: nextId(), type: merged, path: rel, kind: classifyFile(rel), ts: Date.now(), size })
    }, debounceMs)
    pending.set(rel, { type: merged, timer })
  }

  const watcher = chokidar.watch(abs, {
    ignoreInitial: true,
    ignored: (p: string) => isIgnoredPath(path.relative(root, p)),
    awaitWriteFinish: { stabilityThreshold: 40, pollInterval: 20 },
  })
  watcher.on('add', (p) => queue('file_added', p))
  watcher.on('change', (p) => queue('file_modified', p))
  watcher.on('unlink', (p) => queue('file_removed', p))
  watcher.on('error', (err) => console.error('[watcher]', err))
  return watcher
}
