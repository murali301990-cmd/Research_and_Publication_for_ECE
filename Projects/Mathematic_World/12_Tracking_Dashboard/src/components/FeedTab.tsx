import { useEffect, useState } from 'react'
import { FilePlus2, FileMinus2, FilePen, GitCommit } from 'lucide-react'
import type { FeedEvent, FileKind, GitState, PreviewResult } from '../../shared/types'
import { fileUrl, timeAgo } from '../lib'
import Modal from './Modal'

const FILTERS = [
  ['all', 'All'],
  ['ideas', 'New Ideas'],
  ['updates', 'Updates'],
  ['prompts', 'Prompts'],
  ['images', 'Images'],
] as const
type Filter = (typeof FILTERS)[number][0]

export function matches(e: FeedEvent, f: Filter): boolean {
  switch (f) {
    case 'ideas': return (e.type === 'file_added' && (e.kind === 'sandbox' || e.kind === 'idea')) || e.kind === 'idea'
    case 'updates': return e.type === 'file_modified'
    case 'prompts': return e.kind === 'prompt'
    case 'images': return e.kind === 'image'
    default: return true
  }
}

const ICON = { file_added: FilePlus2, file_modified: FilePen, file_removed: FileMinus2, git_commit: GitCommit } as const
const COLOR = { file_added: 'text-emerald-400', file_modified: 'text-amber-400', file_removed: 'text-rose-400', git_commit: 'text-violet-400' } as const
const LABEL = { file_added: 'created', file_modified: 'updated', file_removed: 'deleted', git_commit: 'commit' } as const

function Drawer({ e, onClose }: { e: FeedEvent; onClose: () => void }) {
  const [p, setP] = useState<PreviewResult | null>(null)
  useEffect(() => {
    setP(null)
    if (e.type === 'git_commit') return
    fetch(`/api/preview?path=${encodeURIComponent(e.path)}`).then((r) => r.json()).then(setP).catch(() => setP({ path: e.path, kind: e.kind, exists: false }))
  }, [e])
  const kind: FileKind = e.kind
  return (
    <Modal side title={e.type === 'git_commit' ? `${e.hash} ${e.message}` : e.path} onClose={onClose}>
      {e.type === 'git_commit' ? (
        <p className="text-sm text-slate-300">{e.message}</p>
      ) : !p ? (
        <p className="text-sm text-slate-400">Loading…</p>
      ) : !p.exists ? (
        <p className="text-sm text-slate-400">{e.type === 'file_removed' ? 'This file was deleted.' : 'File not found.'}</p>
      ) : kind === 'image' ? (
        <img src={fileUrl(p.path)} alt={p.path} className="max-w-full rounded border border-slate-800" />
      ) : (
        <div className="space-y-3">
          {p.diff && (
            <pre className="overflow-auto rounded border border-slate-800 bg-slate-950 p-3 text-xs">
              {p.diff.split('\n').map((l, i) => (
                <div key={i} className={l.startsWith('+') ? 'text-emerald-300' : l.startsWith('-') ? 'text-rose-300' : l.startsWith('@@') ? 'text-cyan-300' : 'text-slate-400'}>{l || ' '}</div>
              ))}
            </pre>
          )}
          {p.text !== undefined && (
            <pre className="max-h-[70vh] overflow-auto whitespace-pre-wrap rounded border border-slate-800 bg-slate-950 p-3 text-xs text-slate-300">
              {p.text}
              {p.truncated && '\n… truncated …'}
            </pre>
          )}
          {kind === 'sandbox' && <a className="text-xs text-cyan-300 underline" href={fileUrl(p.path)} target="_blank" rel="noreferrer">Open in new tab</a>}
        </div>
      )}
    </Modal>
  )
}

export default function FeedTab({ events, fresh, git }: { events: FeedEvent[]; fresh: Set<string>; git: GitState | null }) {
  const [filter, setFilter] = useState<Filter>('all')
  const [sel, setSel] = useState<FeedEvent | null>(null)
  const commits: FeedEvent[] = (git?.log ?? []).map((c) => ({ id: 'c' + c.hash, type: 'git_commit', path: '', kind: 'other', ts: Date.parse(c.date), hash: c.hash, message: c.subject, historic: true }))
  const all = [...events, ...commits.filter((c) => !events.some((e) => e.hash === c.hash))].sort((a, b) => b.ts - a.ts)
  const list = all.filter((e) => matches(e, filter))

  return (
    <div className="space-y-3">
      <div className="flex flex-wrap items-center gap-2">
        {FILTERS.map(([id, label]) => (
          <button key={id} onClick={() => setFilter(id)} className={`rounded-full border px-3 py-1 text-xs ${filter === id ? 'border-cyan-500 bg-cyan-950 text-cyan-200' : 'border-slate-700 text-slate-400 hover:text-slate-200'}`}>
            {label}
          </button>
        ))}
        <span className="ml-auto text-xs text-slate-500">
          {git?.available ? `git: ${git.status.length} changed file${git.status.length === 1 ? '' : 's'}` : 'git: no repository detected'}
        </span>
      </div>
      <ul className="divide-y divide-slate-800/70 rounded-lg border border-slate-800">
        {list.length === 0 && <li className="p-4 text-sm text-slate-500">Nothing here yet — change a watched file and it will appear instantly.</li>}
        {list.map((e) => {
          const Icon = ICON[e.type]
          return (
            <li key={e.id}>
              <button onClick={() => setSel(e)} className={`flex w-full items-center gap-3 px-3 py-2 text-left text-sm hover:bg-slate-900 ${fresh.has(e.id) ? 'flash' : ''}`}>
                <Icon size={16} className={COLOR[e.type]} />
                <span className="w-16 shrink-0 text-xs uppercase text-slate-500">{LABEL[e.type]}</span>
                <span className="min-w-0 flex-1 truncate text-slate-200">{e.type === 'git_commit' ? `${e.hash} ${e.message}` : e.path}</span>
                {e.type !== 'git_commit' && <span className="shrink-0 rounded bg-slate-800 px-1.5 text-[10px] text-slate-400">{e.kind}</span>}
                <span className="w-20 shrink-0 text-right text-xs text-slate-500">{timeAgo(e.ts)}</span>
              </button>
            </li>
          )
        })}
      </ul>
      {sel && <Drawer e={sel} onClose={() => setSel(null)} />}
    </div>
  )
}
