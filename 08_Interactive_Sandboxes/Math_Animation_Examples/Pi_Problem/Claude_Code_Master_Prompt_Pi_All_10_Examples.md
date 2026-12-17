# Claude Code Master Prompt — Complete 10-Example Pi ($\pi$) Interactive Animation Sandbox

```text
Build a single, unified, high-craft interactive web animation sandbox (`Mathematic_World_Ch1_Pi_Master_Explorer_RevA.html` or a modular Next.js/React+Canvas module for the Live Sandbox Runner) containing **all 10 interactive Pi (π) examples** in one seamless multi-example explorer.

1. Architecture & Navigation:
   - Top Example Switcher Bar (10 clickable pills/tabs `01`–`10` + keyboard `1`–`0` / `←` `→` shortcuts):
     - **01 — 3Blue1Brown Wheel Unroll (`C = π·d`)**: Diameter `d` slider (`0.5–3.0`), roll angle `θ` (`0°–360°`), cyan wheel peeling luminous amber circumference arc onto the number line.
     - **02 — Archimedes Polygon Squeeze**: Unit circle trapped between cyan inscribed and amber circumscribed regular `n`-gons (`n = 3–128`, plus `×2` double-sides button), live `n·sin(π/n) < π < n·tan(π/n)` and gap `Δ`.
     - **03 — Monte Carlo Dartboard**: Unit square `[-1, 1]²` with inscribed circle, `+10 / +100 / +1000 / Auto` dart drops (cyan inside, coral outside), live `π ≈ 4·(N_in / N_tot)` + convergence curve to `y = π`.
     - **04 — ECE Neon Oscilloscope Phase Unwrap**: Rotating unit phasor `e^(jθ)` linked to unwrapped phosphor-green `sin(θ)` over `[0, 2π]` with `θ = π` (`e^(jπ)+1=0`) & `2π` trigger markers.
     - **05 — Swiss Editorial: Leibniz & Nilakantha Series**: Alternating cobalt (`+`) and vermilion (`−`) step bars oscillating around `y = π` with `N` slider (`1–100`) and series toggle.
     - **06 — Isometric 3D Cylinder & Area Slice**: 3D isometric/perspective canvas showing cylinder (`r, h`) + sector disk unfolding into a gold prism of base `πr` and height `r` (`A = πr²`, `V = πr²h`).
     - **07 — Pizza Sector Rearrangement (`A = πr²`)**: Split view morphing `N` alternating cyan/amber circle sectors (`N = 4–64`) into an interlocked `πr × r` rectangle.
     - **08 — Zoomable Pi Digit Microscope**: Log-zoom (`1x–100,000x`) precision number line with adaptive decimal ticks, nested brackets `[3.14, 3.15] → [3.141, 3.142]`, and rational markers (`22/7`, `355/113`).
     - **09 — Buffon's Needle Drop Physics Lab**: Parallel lines spaced `d`, animated needle drops of length `L ≤ d` (`+10 / +100 / Auto`), cyan crossings vs. coral misses, live `π ≈ 2·L·N / (d·C)`.
     - **10 — Gamified Pi Approximation Race Arena**: 3 live error-bar tracks (`Archimedes`, `Leibniz`, `Nilakantha`) racing toward `π = 3.14159265` with `+1 Step`, `+10 Steps`, `Boost`, and "Digits Locked" badges.

2. Shared Transport, Theme & Creative Semantic Color System:
   - Unified transport bar: `Play / Pause`, `Step`, `Reset`, `Speed (0.25x / 0.5x / 1x / 2x)`, and Palette Switcher (`3B1B Luminous`, `ECE Phosphor`, `Swiss Light`).
   - Semantic colors across all 10 examples:
     - Reference / Origin / Target `π` line: Soft White (`#F8FAFC` dark / `#0F172A` light)
     - Positive / Valid / Inside / Crossing: Electric Cyan (`#22D3EE`) → Emerald (`#10B981`)
     - Negative / Outside / Miss / Error: Warm Coral (`#FB7185`)
     - `π` Arc / Circumference / Unfolded Area / Upper Bound: Amber Gold (`#F59E0B`)
     - Scaling / Polygons / Geometry: Violet (`#A78BFA`)
   - Compact auto-updating color legend pill bar in the canvas corner.

3. Mandatory Live Telemetry (`wb.report`) for ALL 10 Examples:
   - Every single example (`01` through `10`) MUST call `window.wb?.report?.({ params, equations, steps })` on mount, on every mode switch, on every user input, and throttled (~15–20 Hz) during animation:
     - `params`: Active example ID/title, all sliders/counts/coordinates/errors for the current example.
     - `equations`: Symbolic formula(s) + live substituted numerical calculation for the active example.
     - `steps`: Clear 3–5 step calculation breakdown for the active example's current state.
   - Guard safely (`if (typeof window !== "undefined" && window.wb?.report)`) so it runs both inside the Workbench Live Sandbox Runner and standalone in any browser with zero external CDNs.

4. Verification:
   - Verify all 10 examples render smoothly at 60fps with zero console errors, all 10 emit non-empty `{ params, equations, steps }` via `wb.report`, and run `npm run lint`, `npm run typecheck`, and `npm run build` (if integrated into the Next.js app).
```
