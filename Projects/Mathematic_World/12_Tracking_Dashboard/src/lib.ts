import { useEffect, useState } from 'react'
import type { FeedEvent, GitState, ServerMessage, WorkspaceIndex } from '../shared/types'

export const fileUrl = (p: string) => '/files/' + p.split('/').map(encodeURIComponent).join('/')

export function timeAgo(ts: number, now = Date.now()): string {
  const s = Math.max(0, Math.round((now - ts) / 1000))
  if (s < 5) return 'just now'
  if (s < 60) return `${s}s ago`
  if (s < 3600) return `${Math.floor(s / 60)}m ago`
  if (s < 86400) return `${Math.floor(s / 3600)}h ago`
  return new Date(ts).toLocaleDateString()
}

export interface Live {
  connected: boolean
  index: WorkspaceIndex | null
  git: GitState | null
  events: FeedEvent[]
  freshIds: Set<string>
}

/** One WebSocket, auto-reconnecting; every server push updates state without a refresh. */
export function useLive(): Live {
  const [connected, setConnected] = useState(false)
  const [index, setIndex] = useState<WorkspaceIndex | null>(null)
  const [git, setGit] = useState<GitState | null>(null)
  const [events, setEvents] = useState<FeedEvent[]>([])
  const [freshIds, setFresh] = useState<Set<string>>(new Set())

  useEffect(() => {
    let closed = false
    let ws: WebSocket | null = null
    let retry: ReturnType<typeof setTimeout>
    const connect = () => {
      const proto = location.protocol === 'https:' ? 'wss' : 'ws'
      ws = new WebSocket(`${proto}://${location.host}/ws`)
      ws.onopen = () => setConnected(true)
      ws.onclose = () => {
        setConnected(false)
        if (!closed) retry = setTimeout(connect, 1000)
      }
      ws.onmessage = (m) => {
        const msg = JSON.parse(m.data) as ServerMessage
        if (msg.type === 'hello') {
          setEvents(msg.events)
          setIndex(msg.index)
          setGit(msg.git)
        } else if (msg.type === 'event') {
          setEvents((e) => (e.some((x) => x.id === msg.event.id) ? e : [msg.event, ...e].slice(0, 500)))
          setFresh((f) => new Set(f).add(msg.event.id))
        } else if (msg.type === 'index') setIndex(msg.index)
        else if (msg.type === 'git') setGit(msg.git)
      }
    }
    connect()
    return () => {
      closed = true
      clearTimeout(retry)
      ws?.close()
    }
  }, [])

  return { connected, index, git, events, freshIds }
}

export function useTick(ms = 15000) {
  const [, setN] = useState(0)
  useEffect(() => {
    const t = setInterval(() => setN((n) => n + 1), ms)
    return () => clearInterval(t)
  }, [ms])
}

export async function copyText(text: string): Promise<boolean> {
  try {
    await navigator.clipboard.writeText(text)
    return true
  } catch {
    const ta = document.createElement('textarea')
    ta.value = text
    document.body.appendChild(ta)
    ta.select()
    const ok = document.execCommand('copy')
    ta.remove()
    return ok
  }
}
