import { useState, type FormEvent } from 'react'
import { Send } from 'lucide-react'
import type { WorkspaceIndex } from '../../shared/types'

export default function CaptureTab({ index }: { index: WorkspaceIndex }) {
  const [title, setTitle] = useState('')
  const [topic, setTopic] = useState('')
  const [body, setBody] = useState('')
  const [msg, setMsg] = useState<{ ok: boolean; text: string } | null>(null)
  const [busy, setBusy] = useState(false)

  async function submit(ev: FormEvent) {
    ev.preventDefault()
    setBusy(true)
    try {
      const r = await fetch('/api/ideas', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ title, topic, body }) })
      const j = await r.json()
      if (!r.ok) throw new Error(j.error ?? 'failed')
      setMsg({ ok: true, text: `Saved to ${j.path}` })
      setTitle('')
      setBody('')
    } catch (e) {
      setMsg({ ok: false, text: (e as Error).message })
    } finally {
      setBusy(false)
    }
  }

  const field = 'w-full rounded-md border border-slate-700 bg-slate-950 px-3 py-2 text-sm text-slate-100 outline-none focus:border-cyan-500'
  return (
    <div className="grid gap-6 md:grid-cols-[minmax(0,26rem)_1fr]">
      <form onSubmit={submit} className="space-y-3">
        <input className={field} placeholder="Idea title" value={title} onChange={(e) => setTitle(e.target.value)} maxLength={200} required aria-label="Idea title" />
        <input className={field} placeholder="Topic (optional, e.g. 1.2 Absolute value)" list="topics" value={topic} onChange={(e) => setTopic(e.target.value)} aria-label="Topic" />
        <datalist id="topics">{index.topics.map((t) => <option key={t.id} value={t.name} />)}</datalist>
        <textarea className={field + ' h-32 resize-y'} placeholder="Describe the math / sandbox idea…" value={body} onChange={(e) => setBody(e.target.value)} maxLength={8000} aria-label="Description" />
        <div className="flex items-center gap-3">
          <button disabled={busy || !title.trim()} className="flex items-center gap-2 rounded-md bg-cyan-600 px-3 py-1.5 text-sm font-medium text-white hover:bg-cyan-500 disabled:bg-slate-800 disabled:text-slate-500">
            <Send size={14} /> Append to IDEAS_LOG.md
          </button>
          {msg && <span role="status" className={`text-xs ${msg.ok ? 'text-emerald-300' : 'text-rose-300'}`}>{msg.text}</span>}
        </div>
      </form>
      <section>
        <h2 className="mb-2 text-xs font-semibold uppercase tracking-wider text-slate-500">Logged ideas ({index.ideas.length})</h2>
        <ul className="space-y-2">
          {index.ideas.length === 0 && <li className="text-sm text-slate-500">No ideas yet.</li>}
          {index.ideas.map((i, n) => (
            <li key={i.date + i.title + n} className="rounded-md border border-slate-800 bg-slate-900/60 p-3">
              <div className="flex items-baseline gap-2">
                <span className="text-sm font-medium text-slate-100">{i.title}</span>
                <span className="ml-auto text-xs text-slate-500">{i.date}</span>
              </div>
              {i.topic && <div className="text-xs text-cyan-300">{i.topic}</div>}
              {i.body && <p className="mt-1 whitespace-pre-wrap text-xs text-slate-400">{i.body}</p>}
            </li>
          ))}
        </ul>
      </section>
    </div>
  )
}
