import { useState } from 'react'
import { Check, Clipboard, Eye, ImageIcon, MessageSquareText } from 'lucide-react'
import type { Prompt, Topic, WorkspaceIndex } from '../../shared/types'
import { copyText, fileUrl, timeAgo } from '../lib'
import Modal from './Modal'

function promptFor(t: Topic, imageName?: string): Prompt | undefined {
  const all = t.promptFiles.flatMap((f) => f.prompts)
  return (imageName && all.find((p) => p.image === imageName)) || all[0]
}

function CopyButton({ text, label = 'Copy Prompt', disabled }: { text?: string; label?: string; disabled?: boolean }) {
  const [done, setDone] = useState(false)
  return (
    <button
      disabled={disabled || !text}
      onClick={async () => {
        if (text && (await copyText(text))) {
          setDone(true)
          setTimeout(() => setDone(false), 1500)
        }
      }}
      className="flex items-center gap-1.5 rounded-md bg-cyan-600/90 px-2.5 py-1 text-xs font-medium text-white hover:bg-cyan-500 disabled:cursor-not-allowed disabled:bg-slate-800 disabled:text-slate-500"
    >
      {done ? <Check size={13} /> : <Clipboard size={13} />} {done ? 'Copied' : label}
    </button>
  )
}

function TopicCard({ t, onOpen }: { t: Topic; onOpen: (name?: string) => void }) {
  const [sel, setSel] = useState<string | undefined>(t.images[0]?.path.split('/').pop())
  const prompt = promptFor(t, sel)
  return (
    <article className="flex flex-col gap-3 rounded-lg border border-slate-800 bg-slate-900/60 p-3">
      <div className="flex items-start gap-2">
        <h3 className="min-w-0 flex-1 break-words text-sm font-semibold text-slate-100">{t.name.replace(/_/g, ' ')}</h3>
        <span className={`shrink-0 rounded px-1.5 py-0.5 text-[10px] font-semibold uppercase ${t.status === 'live' ? 'bg-emerald-900/60 text-emerald-300' : 'bg-amber-900/50 text-amber-300'}`}>
          {t.status === 'live' ? 'sandbox live' : 'idea only'}
        </span>
      </div>
      {t.images.length > 0 ? (
        <div className="grid grid-cols-5 gap-1.5">
          {t.images.slice(0, 10).map((im) => {
            const name = im.path.split('/').pop()!
            return (
              <button key={im.path} onClick={() => setSel(name)} onDoubleClick={() => onOpen(name)} title={name} className={`aspect-video overflow-hidden rounded border ${sel === name ? 'border-cyan-400' : 'border-slate-800'}`}>
                <img src={fileUrl(im.path)} alt={name} loading="lazy" className="h-full w-full object-cover" />
              </button>
            )
          })}
        </div>
      ) : (
        <div className="flex h-16 items-center justify-center rounded border border-dashed border-slate-800 text-xs text-slate-500">
          <ImageIcon size={14} className="mr-1" /> no reference images
        </div>
      )}
      {prompt && <p className="line-clamp-2 text-xs text-slate-400">#{prompt.n} {prompt.title}</p>}
      <div className="mt-auto flex flex-wrap items-center gap-x-3 gap-y-2 text-xs text-slate-400">
        <span className="flex items-center gap-1"><MessageSquareText size={13} /> {t.promptCount} prompts</span>
        <span>{t.images.length} images</span>
        <span className="ml-auto">{timeAgo(t.lastModified)}</span>
      </div>
      <div className="flex gap-2">
        <CopyButton text={prompt?.text} />
        <button onClick={() => onOpen(sel)} className="flex items-center gap-1.5 rounded-md border border-slate-700 px-2.5 py-1 text-xs text-slate-200 hover:bg-slate-800">
          <Eye size={13} /> Open Preview
        </button>
      </div>
    </article>
  )
}

function PreviewModal({ t, image, onClose }: { t: Topic; image?: string; onClose: () => void }) {
  const [sel, setSel] = useState(image)
  const prompts = t.promptFiles.flatMap((f) => f.prompts)
  const cur = promptFor(t, sel)
  const img = t.images.find((i) => i.path.endsWith('/' + (cur?.image ?? sel ?? '')))
  const sandbox = t.sandboxes.find((s) => s.type === 'html')
  return (
    <Modal title={t.name.replace(/_/g, ' ')} onClose={onClose}>
      <div className="grid gap-4 md:grid-cols-[1fr_1.2fr]">
        <div className="space-y-2">
          {img ? <img src={fileUrl(img.path)} alt={cur?.title} className="w-full rounded border border-slate-800" /> : <p className="text-sm text-slate-500">No image for this prompt.</p>}
          <div className="flex flex-wrap gap-1">
            {prompts.map((p) => (
              <button key={p.n} onClick={() => setSel(p.image)} className={`rounded px-2 py-0.5 text-xs ${cur?.n === p.n ? 'bg-cyan-700 text-white' : 'bg-slate-800 text-slate-300 hover:bg-slate-700'}`}>
                {String(p.n).padStart(2, '0')}
              </button>
            ))}
          </div>
          {sandbox && (
            <a href={fileUrl(sandbox.path)} target="_blank" rel="noreferrer" className="block text-xs text-cyan-300 underline">
              Open live sandbox: {sandbox.name}
            </a>
          )}
        </div>
        <div className="min-w-0 space-y-2">
          <div className="flex items-center gap-2">
            <h3 className="min-w-0 flex-1 truncate text-sm font-medium">{cur ? `#${cur.n} ${cur.title}` : 'No prompt parsed'}</h3>
            <CopyButton text={cur?.text} />
          </div>
          <pre className="max-h-[55vh] overflow-auto whitespace-pre-wrap rounded border border-slate-800 bg-slate-950 p-3 text-xs leading-relaxed text-slate-300">{cur?.text ?? ''}</pre>
        </div>
      </div>
    </Modal>
  )
}

export default function TopicsTab({ index }: { index: WorkspaceIndex }) {
  const [open, setOpen] = useState<{ id: string; image?: string } | null>(null)
  const topic = open && index.topics.find((t) => t.id === open.id)
  if (!index.topics.length) return <p className="text-slate-400">No topic folders found yet. Add images and a Claude_Code_Prompts_*.md file to a folder to see it here.</p>
  const groups = new Map<string, Topic[]>()
  for (const t of index.topics) {
    const g = t.id.split('/').slice(0, -1).pop() ?? ''
    groups.set(g, [...(groups.get(g) ?? []), t])
  }
  return (
    <div className="space-y-6">
      {[...groups].map(([g, list]) => (
        <section key={g}>
          <h2 className="mb-2 text-xs font-semibold uppercase tracking-wider text-slate-500">{g.replace(/_/g, ' ')}</h2>
          <div className="grid gap-3 sm:grid-cols-2 xl:grid-cols-3">
            {list.map((t) => <TopicCard key={t.id} t={t} onOpen={(image) => setOpen({ id: t.id, image })} />)}
          </div>
        </section>
      ))}
      {topic && <PreviewModal t={topic} image={open?.image} onClose={() => setOpen(null)} />}
    </div>
  )
}
