import { useState } from 'react'
import { Activity, Lightbulb, Radio, Shapes } from 'lucide-react'
import { timeAgo, useLive, useTick } from './lib'
import TopicsTab from './components/TopicsTab'
import FeedTab from './components/FeedTab'
import CaptureTab from './components/CaptureTab'

const TABS = [
  { id: 'topics', label: 'Math Examples & Ideas', icon: Shapes },
  { id: 'feed', label: 'Live Activity & Changes', icon: Activity },
  { id: 'capture', label: 'Quick Idea Capture', icon: Lightbulb },
] as const
type TabId = (typeof TABS)[number]['id']

export default function App() {
  const live = useLive()
  const [tab, setTab] = useState<TabId>('topics')
  useTick()
  const s = live.index?.summary
  const stats = [
    ['Topics', s?.totalTopics],
    ['Ideas / Sandboxes', s?.totalIdeas],
    ['Prompts', s?.totalPrompts],
  ] as const

  return (
    <div className="mx-auto max-w-7xl px-4 pb-16">
      <header className="sticky top-0 z-20 -mx-4 border-b border-slate-800 bg-slate-950/90 px-4 py-3 backdrop-blur">
        <div className="flex flex-wrap items-center gap-x-6 gap-y-2">
          <h1 className="text-base font-semibold tracking-tight text-slate-100">Mathematic World · Tracker</h1>
          <div className="flex flex-wrap items-center gap-5 text-sm">
            {stats.map(([k, v]) => (
              <div key={k} className="flex items-baseline gap-1.5">
                <span className="text-lg font-semibold tabular-nums text-cyan-300">{v ?? '–'}</span>
                <span className="text-slate-400">{k}</span>
              </div>
            ))}
            <div className="text-slate-400">
              Last updated <span className="text-slate-200">{s?.lastUpdated ? timeAgo(s.lastUpdated) : '–'}</span>
            </div>
          </div>
          <div
            className={`ml-auto flex items-center gap-1.5 rounded-full border px-2.5 py-1 text-xs font-medium ${
              live.connected ? 'border-emerald-700 text-emerald-300' : 'border-rose-800 text-rose-300'
            }`}
            title={live.connected ? 'WebSocket connected' : 'Reconnecting…'}
          >
            <span className={`h-2 w-2 rounded-full ${live.connected ? 'animate-pulse bg-emerald-400' : 'bg-rose-500'}`} />
            <Radio size={12} /> {live.connected ? 'LIVE' : 'OFFLINE'}
          </div>
        </div>
        <nav className="mt-3 flex gap-1" role="tablist">
          {TABS.map(({ id, label, icon: Icon }) => (
            <button
              key={id}
              role="tab"
              aria-selected={tab === id}
              onClick={() => setTab(id)}
              className={`flex items-center gap-2 rounded-md px-3 py-1.5 text-sm transition ${
                tab === id ? 'bg-slate-800 text-white' : 'text-slate-400 hover:bg-slate-900 hover:text-slate-200'
              }`}
            >
              <Icon size={15} /> {label}
            </button>
          ))}
        </nav>
      </header>

      <main className="pt-5">
        {!live.index ? (
          <p className="text-slate-400">Connecting to the watcher…</p>
        ) : tab === 'topics' ? (
          <TopicsTab index={live.index} />
        ) : tab === 'feed' ? (
          <FeedTab events={live.events} fresh={live.freshIds} git={live.git} />
        ) : (
          <CaptureTab index={live.index} />
        )}
      </main>
    </div>
  )
}
