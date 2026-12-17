# Claude Code Project Prompt — Embedded Live Sandbox & Simulation Runner in `dropx-admin` Dashboard

```text
Add an Embedded Live Sandbox & Interactive Simulation Runner to the `dropx-admin` ECE Desktop Workbench so every math animation sandbox and ECE simulation runs live directly inside the dashboard (both in Next.js dev mode and inside the packaged Electron `.exe`).

1. Dual-Engine Live Simulation Runner (`/dashboard/sandboxes/live` + Inline Drawer):
   - **Engine A — Standalone HTML/Canvas/SVG/Three.js Sandboxes**:
     - Auto-discover all `.html` sandbox files under `08_Interactive_Sandboxes/` and `09_Interactive_Sandboxes/`.
     - Serve them securely via a local Next.js route `/api/sandbox/[...path]` and render them inside a responsive sandboxed `<iframe sandbox="allow-scripts allow-same-origin">` with zero external CDN dependencies.
     - Wire `chokidar` SSE (`/api/watch`) to automatically hot-reload the active iframe whenever the sandbox `.html` or linked `.js/.css` file is saved.
   - **Engine B — Native React/Canvas Simulation Modules**:
     - Register interactive TypeScript/Canvas components per topic (starting with Topic `1.2 Equalities, Inequalities, Arithmetic Operations & Absolute Value` supporting live sliders `a, r, x, k`, operator selector `= < ≤ > ≥`, `+ − × ÷` animations, negative-multiplication sign-flip animation, and style presets).

2. Live Simulation Toolbar & Controls:
   - Top Runner Bar: Topic/Sandbox selector, **Live / Auto-Reload** status badge, `Play / Pause`, `Step`, `Reset`, `Speed (0.5x / 1x / 2x)`, `Split-View (Code / Prompt + Live Sim)`, `Fullscreen`, and `Open in New Window`.
   - Split-View Option: Show the live running simulation on the left/top and its `Claude_Code_Prompts_*.md` or source parameters on the right/bottom for instant iteration.
   - Error Boundary & Console Capture: Catch runtime errors inside the sandbox iframe via `window.postMessage` and display a clean inline error banner with line info instead of crashing the dashboard.

3. Synced Telemetry & Verification:
   - Connect sandbox state updates (`postMessage` from iframe or React state) to optional live Recharts plots / truth-state badges in the workbench header.
   - Ensure all relative assets (images, local KaTeX/Three.js bundles) resolve cleanly in both `next dev` and Electron `asar` production builds.
   - Run `npm run lint`, `npm run typecheck`, and `npm run build` with zero errors.
```
