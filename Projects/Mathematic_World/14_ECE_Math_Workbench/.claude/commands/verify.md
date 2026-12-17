---
description: Lint, typecheck and build with zero errors, then smoke-test
---
1. `npm run lint` → 0 errors, 0 warnings.
2. `npm run typecheck` → 0 errors.
3. `npm run build` → succeeds with no warnings (watch for "whole project traced" warnings — add `/*turbopackIgnore: true*/`).
4. `npm run dev`, open http://127.0.0.1:3020: switch projects, open each of the six views, run a sandbox, save it and confirm the stage reloads.
5. Test `+ New`, status and TOC ticks only with `WORKBENCH_WORKSPACE` pointing at a scratch copy of the workspace — never the real `EE_Projects_TOC.json`.
6. Stop servers you started by process id; delete test files.
