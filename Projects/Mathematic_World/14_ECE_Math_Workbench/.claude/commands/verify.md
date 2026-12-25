---
description: Lint, typecheck and build with zero errors, then smoke-test
---
1. `npm run lint` → 0 errors, 0 warnings.
2. `npm run typecheck` → 0 errors.
3. `npm run check:navigator` → the finder still finds the right labs.
4. `npm run build` → succeeds with no warnings (watch for "whole project traced" warnings — add `/*turbopackIgnore: true*/`).
5. `npm run dev`, open http://127.0.0.1:3020: switch projects (Live Sandbox Runner must open each time), open the hidden views by URL (`/workbench`, `/toc`, `/simulations`, `/ideas`, `/settings`), run a sandbox, save it and confirm the stage reloads. In the runner try `Ctrl+K`, Prev/Next, the divider, `«`, Pause, Reset, Zoom and Fullscreen.
6. Test `+ New`, status and TOC ticks only with `WORKBENCH_WORKSPACE` pointing at a scratch copy of the workspace — never the real `EE_Projects_TOC.json`.
7. Stop servers you started by process id; delete test files.
