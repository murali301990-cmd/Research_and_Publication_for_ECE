# Claude Code Project Prompt — Add `wb.report({ params, equations, steps })` Telemetry to All Sandboxes

```text
Fix the missing telemetry (`no telemetry` — "This sandbox doesn't report telemetry. Add wb.report({ params, equations, steps }) to stream live values here") across ALL interactive sandbox `.html` files and the Live Sandbox Runner.

1. Inspect the Telemetry Contract:
   - Read `docs/SANDBOX_API.md` and the Live Sandbox Runner iframe bridge (`wb.report`) to match the exact expected schema for `{ params, equations, steps }`.

2. Retrofit Every Existing Sandbox `.html` File:
   - Scan all `.html` sandboxes (including `Mathematic_World_Ch1_Arithmetic_L1.1_Continuum_Explorer_RevA.html` and every other file in `08_Interactive_Sandboxes/` / `09_Interactive_Sandboxes/`).
   - Wire `wb?.report?.({ params, equations, steps })` safely (guarded with `if (window.wb?.report)`) inside each sandbox so it works both inside the Dashboard Runner and standalone in a browser.
   - Ensure **every problem, example, and mode** inside each sandbox reports complete, live-updating calculation details:
     - **`params`**: All active inputs, sliders, zoom/center, mode/set selection, and computed values (updated on load, slider/button change, and animation ticks).
     - **`equations`**: The symbolic formula(s) AND live substituted numerical calculation for the currently active problem (e.g., for Continuum Explorer: `ℤ`, `ℚ + holes`, `ℝ`, `√2 geometry` with `d = √(1² + 1²) = 1.41421356...`, `π unroll` with `C = π·d`, `φ`, `e`).
     - **`steps`**: Clear step-by-step calculation breakdown for the active problem/animation state, updating dynamically as the user steps, zooms, or switches examples.

3. Enhance the Live Sandbox Runner Telemetry Panel:
   - Render `params`, `equations`, and `steps` in a clean 3-column structured layout below the sandbox (replacing the `no telemetry` placeholder), with a live green `telemetry active` badge when `wb.report` data is received.
   - Throttle high-frequency animation updates cleanly (~15–20 fps or on state delta) so the dashboard UI stays 60fps smooth.

4. Prevent Future Missing Telemetry:
   - Update any sandbox generator/template in the repo so new sandboxes include `wb.report({ params, equations, steps })` by default.
   - Add a quick verification script/test that scans all `.html` sandboxes and verifies each one calls `wb.report(` with `params`, `equations`, and `steps`, then run `npm run lint`, `npm run typecheck`, and `npm run build`.
```
