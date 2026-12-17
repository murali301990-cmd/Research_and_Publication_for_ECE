# Claude Code Master Prompt — Complete 10-Example Golden Ratio ($\varphi$) Interactive Animation Sandbox

```text
Build a single, unified, high-craft interactive web animation sandbox (`Mathematic_World_Ch1_Golden_Ratio_Phi_Master_Explorer_RevA.html` or a modular Next.js/React+Canvas module for the Live Sandbox Runner) containing **all 10 interactive Golden Ratio (`φ = (1 + √5)/2 ≈ 1.6180339887`) examples** in one seamless multi-example explorer.

1. Architecture & Navigation:
   - Top Example Switcher Bar (10 clickable pills/tabs `01`–`10` + keyboard `1`–`0` / `←` `→` shortcuts):
     - **01 — Line Segment Division (`(a+b)/a = a/b = φ`)**: Interactive segment with draggable divider; displays live `a/b` (cyan) vs. `(a+b)/a` (violet) and snaps/glows amber gold when both equal `φ`.
     - **02 — Golden Rectangle & Recursive Spiral**: Interactive golden rectangle subdividing into squares (`1, 1/φ, 1/φ², ...`) with a smooth animated quarter-circle Golden Spiral (`depth = 1–12`).
     - **03 — Fibonacci Ratio Convergence (`F_{n+1}/F_n → φ`)**: Animated Fibonacci bars + dual-axis convergence plot oscillating above and below the dashed `y = φ` line (`N = 2–30`).
     - **04 — Pentagram & Golden Triangles (`Diagonal / Side = φ`)**: Interactive regular pentagon + inscribed pentagram highlighting `36°–72°–72°` Golden Triangles and self-similar subdivision.
     - **05 — Continued Fraction `[1; 1, 1, ...]` & Nested Radical `√(1 + √(1 + ...))`**: Minimalist Swiss Editorial view showing alternating convergents (`1/1, 2/1, 3/2, 5/3, 8/5, ...`) and nested radical iterations squeezing `φ`.
     - **06 — Isometric 3D Phyllotaxis & Golden Angle (`137.508°`)**: 3D/2D sunflower & sphere packing with an interactive angle slider `θ` — visually proving why `θ = 360°/φ² ≈ 137.508°` produces optimal packing with zero radial spokes.
     - **07 — Fixed-Point Cobweb Diagram (`x = 1 + 1/x`)**: Split-view cobweb plot of `f(x) = 1 + 1/x` and `y = x`, animating `x_{n+1} = 1 + 1/x_n` spiraling into `φ` from any starting seed `x₀ > 0`.
     - **08 — Zoomable `φ` Digit Microscope**: Log-zoom (`1x–100,000x`) precision number line centered on `φ = 1.6180339887...` with nested decimal brackets (`[1.6, 1.7] → [1.61, 1.62]`) and Fibonacci ratio markers.
     - **09 — ECE Golden-Section Search Optimization**: Interactive optimization lab using `φ`-ratio bracketing (`0.618` / `0.382`) to locate the extremum of a unimodal signal/cost curve step-by-step.
     - **10 — Gamified `φ` Approximation Race Arena**: 3 live error-bar tracks (`Fibonacci Ratio`, `Nested Radical √(1+...)`, `Newton's Method x² - x - 1 = 0`) racing toward `φ = 1.6180339887` with `+1 Step`, `+10 Steps`, `Boost`, and "Digits Locked" badges.

2. Shared Transport, Theme & Creative Semantic Color System:
   - Unified transport bar: `Play / Pause`, `Step`, `Reset`, `Speed (0.25x / 0.5x / 1x / 2x)`, and Palette Switcher (`3B1B Luminous`, `ECE Phosphor`, `Swiss Light`).
   - Semantic colors across all 10 examples:
     - Reference / Origin / Target `φ` line: Soft White (`#F8FAFC` dark / `#0F172A` light)
     - Major Segment `a` / Optimal Packing / Valid Interval: Electric Cyan (`#22D3EE`) → Emerald (`#10B981`)
     - Minor Segment `b` / Error / Sub-optimal Spokes: Warm Coral (`#FB7185`)
     - `φ` Lock / Golden Spiral / Golden Angle `137.5°`: Amber Gold (`#F59E0B`)
     - Total `(a+b)` / Pentagram / Cobweb Curve: Violet (`#A78BFA`)
   - Compact auto-updating color legend pill bar in the canvas corner.

3. Mandatory Live Telemetry (`wb.report`) for ALL 10 Examples:
   - Every single example (`01` through `10`) MUST call `window.wb?.report?.({ params, equations, steps })` on mount, on every mode switch, on every user input, and throttled (~15–20 Hz) during animation:
     - `params`: Active example ID/title, all sliders/counts/ratios/errors for the current example.
     - `equations`: Symbolic formula(s) + live substituted numerical calculation for the active example.
     - `steps`: Clear 3–5 step calculation breakdown for the active example's current state.
   - Guard safely (`if (typeof window !== "undefined" && window.wb?.report)`) so it runs both inside the Workbench Live Sandbox Runner and standalone in any browser with zero external CDNs.

4. Verification:
   - Verify all 10 examples render smoothly at 60fps with zero console errors, all 10 emit non-empty `{ params, equations, steps }` via `wb.report`, and run `npm run lint`, `npm run typecheck`, and `npm run build` (if integrated into the Next.js app).
```
