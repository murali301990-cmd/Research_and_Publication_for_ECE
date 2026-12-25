# Architecture

```
Browser (127.0.0.1:3020)                       Next.js server (Node runtime)
┌───────────────────────────┐                  ┌─────────────────────────────────────────────┐
│ ProjectProvider           │  /api/projects   │ projects.ts   TOC registry (only source of   │
│  active project (local-   │ ───────────────▶ │               projects), requireProject()    │
│  Storage), one EventSource│  /api/files      │ files.ts      cleanRel + resolveInProject    │
│ Sidebar · sandbox view    │  /api/summary    │ view-data.ts  view → folder groups, counts   │
│ SandboxRunner ─ iframe ───┼─▶ sandbox.localhost:3020/api/sandbox/<p>/<path>  (bridge inject)│
│   ▲ postMessage(__wb)     │  /api/events     │ watcher.ts    1 chokidar watcher / project,  │
│   └───────────────────────│ ◀── SSE ──────── │               refcounted, self-write filter  │
└───────────────────────────┘                  └─────────────────────────────────────────────┘
```

## Isolation layers
1. **Registry** — `listProjects()` reads `EE_Projects_TOC.json` only. A project that is not in the TOC does not
   exist for the app, even if `Projects/<name>/` is on disk.
2. **Gate** — every scoped route calls `requireProject(name)` (name regex + TOC membership).
3. **Paths** — `resolveInProject(project, rel, allowedFolders)`: rejects traversal syntax, requires the first
   segment to be an allowed view folder (hidden folders refused), checks `realpath` containment.
4. **Events** — watchers are per project and only cover that project's view folders.
5. **Client** — `useJson` ignores responses whose URL is not the current one, so a slow response for the previous
   project is never rendered after a switch.
6. **Sandbox origin** — sandbox pages run on `sandbox.localhost` (different origin from the dashboard), so their
   scripts cannot call the dashboard APIs; `proxy.ts` returns 404 for anything except `/api/sandbox/` on that host.

## Routes
| Route | Method | Scope |
|---|---|---|
| `/api/projects` | GET, POST (+ New) | registry |
| `/api/projects/status` | POST `{project,status}` | one project |
| `/api/projects/toggle` | POST `{project,chIdx,subId}` | one project |
| `/api/files?project=&view=[&archive=1]` | GET | one project |
| `/api/summary?project=` | GET | one project |
| `/api/file?project=&path=` | GET text preview (≤256 KB) | one project |
| `/api/notes` | POST `{project,title,body}` | one project |
| `/api/sandboxes?project=[&stamp=]` | GET; `{unchanged:true}` when the stamp is still current | one project |
| `/api/sandbox/<project>/<path>[?wrap=1]` | GET | one project's `09_` |
| `/api/events?project=` | GET (SSE) | one project |
| `/api/open` | POST `{project,path,reveal?}` | one project (Windows Explorer) |

## Writes
- TOC writes are serialized in-process and atomic (`tmp` + `rename`).
- `+ New` creates only the folders the UI uses (`00, 01, 02, 03, 08, 09, 10, 99`).
- Quick ideas append to `08_Study_and_Important_Notes/_Archive/Quick_Ideas.md` (hidden archive); the watcher ignores that self-write.

## Hot reload
`watcher.ts` → SSE `{kind, path, folder}` → `ProjectProvider` bumps `version` (views refetch) and fans out to
`onEvent` listeners → `SandboxRunner` reloads the iframe when a `.html/.js/.svg/.css/.json` changes in the selected
sandbox's folder, and `useSandboxList` refreshes the list.

## Sandbox runner
| Part | File | Job |
|---|---|---|
| Runner, 40 px bar, `SandboxFrame` | `src/components/sandbox-runner.tsx` | selection, playback, fullscreen, bridge messages, frame life cycle |
| Finder | `src/components/sandbox-navigator.tsx`, `src/lib/sandbox-search.ts` | search, topic filters, marks (`npm run check:navigator` tests the search) |
| Math panel | `src/components/math-panel.tsx`, `src/lib/telemetry-store.ts` | live values, equations, steps |
| Divider | `src/components/split-divider.tsx` | sets `--panel` on `.runner` |
| List cache | `src/lib/sandbox-list.ts` | cached list first, then a stamp check |
| UI settings | `src/lib/prefs.ts` | `localStorage` settings shared between components |

- **Telemetry never re-renders the runner.** `TelemetryStore` keeps the newest payload and draws it on an animation
  frame, at most every 66 ms. Changed numbers are written into the existing table cells; React and KaTeX run only when a
  parameter name, an equation or a step changes.
- **One sandbox at a time.** On a switch the runner sends `{ __wbCtl: "unload" }`; the sandbox pauses and goes to
  `about:blank`, then the next frame is mounted. Without an answer the runner empties the frame itself after 100 ms.
- **List cache.** `/api/sandboxes` returns a `stamp` over every file's path and mtime. The list is stored per project, shown
  at once on a switch, and fetched again only when the stamp changed.
- **Keys in `localStorage`:** `wb.project`, `wb.sandbox.<project>`, `wb.list.<project>`, `wb.marks.<project>`
  (`fav`, `done`), `wb.sidebar`, `wb.panel`, `wb.zoom`, `wb.palette`.
