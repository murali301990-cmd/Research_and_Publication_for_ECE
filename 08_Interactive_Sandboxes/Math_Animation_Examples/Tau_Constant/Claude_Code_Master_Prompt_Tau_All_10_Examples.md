# Claude Code Master Prompt — Complete 10-Example Tau ($\tau = 2\pi$) Interactive Animation Sandbox

```text
Build a single, unified, high-craft interactive web animation sandbox (`Mathematic_World_Ch1_Tau_Constant_Master_Explorer_RevA.html` or a modular Next.js/React+Canvas module for the Live Sandbox Runner) containing **all 10 interactive Tau (`τ = 2π ≈ 6.28318530718`) examples** in one seamless multi-example explorer.

1. Architecture & Navigation:
   - Top Example Switcher Bar (10 clickable pills/tabs `01`–`10` + keyboard `1`–`0` / `←` `→` shortcuts):
     - **01 — Full-Turn Wheel Unroll (`C = τ·r`)**: Radius `r` slider (`0.5–2.0`); cyan wheel rolls 1 full turn (`0 → τ·r`) peeling its circumference in amber gold onto the number line, with a `τ vs. 2π` comparison toggle.
     - **02 — Fraction-of-a-Turn Radian Explorer (`τ/4, τ/3, τ/2, 3τ/4, τ`)**: Interactive unit circle with clickable fraction presets (`1/12` to `1` full turn) proving `k` turns = `k·τ` radians directly.
     - **03 — Fundamental Period of `sin(t)` & `cos(t)` (`[0, τ]`)**: Synced unit circle + unwrapped sinusoids over `[0, τ]` highlighting `τ/4, τ/2, 3τ/4, τ` peaks, zeros, and troughs.
     - **04 — ECE Angular Frequency (`ω = τ·f`) & Phasor Speed**: Neon oscilloscope with frequency `f` (Hz) slider showing `ω = τ·f` rad/s, rotating phasor `e^(jτft)`, and cycle-per-second trigger markers.
     - **05 — Quadratic Symmetry (`A = ½τr²`)**: Minimalist Swiss Editorial view comparing `s(θ) = θr` and `A(θ) = ½θr²` (full circle `½τr²`) alongside `½mv²` and `½gt²` quadratic forms.
     - **06 — Isometric 3D Torus & Sphere (`A_torus = τ²Rr`)**: 3D perspective/Three.js scene displaying sphere (`2τr²`, `⅔τr³`) and torus (`τ²Rr`, `½τ²Rr²`) with `R` and `r` sliders.
     - **07 — Euler's Full-Turn Identity (`e^(iτ) = 1`) & Roots of Unity**: Complex plane animating `e^(iθ)` from `0 → τ` returning cleanly to `+1`, plus `N`-th roots `e^(iτk/N)` (`N = 2..16`).
     - **08 — Zoomable `τ` Digit Microscope**: Log-zoom (`1x–100,000x`) precision number line centered on `τ = 6.283185307...` with nested decimal brackets and rational markers (`44/7`, `377/60`, `710/113`).
     - **09 — Standard Normal / Gaussian Integral (`1/√τ · e^(-x²/2)`)**: Interactive bell curve showing total area `1` normalized by `√τ ≈ 2.5066` and `±1σ, ±2σ, ±3σ` probability bands.
     - **10 — Gamified `τ`-Fraction Angle Arena**: Combine `+τ/12`, `+τ/8`, `×2`, `−τ/4` cards to land the unit-circle needle on target angles (`τ/6`, `3τ/8`, `5τ/6`, `τ`) in minimum moves.

2. Shared Transport, Theme & Creative Semantic Color System:
   - Unified transport bar: `Play / Pause`, `Step`, `Reset`, `Speed (0.25x / 0.5x / 1x / 2x)`, `τ / 2π` notation toggle, and Palette Switcher (`3B1B Luminous`, `ECE Phosphor`, `Swiss Light`).
   - Semantic colors across all 10 examples:
     - Reference / Unit Circle / Target `τ` line: Soft White (`#F8FAFC` dark / `#0F172A` light)
     - Radius `r` / Valid Turn / `cos(t)` / Gaussian Core: Electric Cyan (`#22D3EE`) → Emerald (`#10B981`)
     - Negative / Error / Opposite Phase: Warm Coral (`#FB7185`)
     - `τ` Arc / Circumference `C = τr` / Full Turn `e^(iτ)`: Amber Gold (`#F59E0B`)
     - `sin(t)` / Torus / Roots Polygon: Violet (`#A78BFA`)
   - Compact auto-updating color legend pill bar in the canvas corner.

3. Mandatory Live Telemetry (`wb.report`) for ALL 10 Examples:
   - Every single example (`01` through `10`) MUST call `window.wb?.report?.({ params, equations, steps })` on mount, on mode switch, on every user input, and throttled (~15–20 Hz) during animation:
     - `params`: Active example ID/title, `r`, `θ` (in `τ`-fractions, radians, degrees), `f`, `ω = τf`, `N`, and active notation (`τ` or `2π`).
     - `equations`: Symbolic formula(s) + live substituted numerical calculation for the active example.
     - `steps`: Clear 3–5 step calculation breakdown for the active example's current state.
   - Guard safely (`if (typeof window !== "undefined" && window.wb?.report)`) so it runs inside the Workbench Live Sandbox Runner and standalone with zero external CDNs.

4. Verification:
   - Verify all 10 examples animate smoothly at 60fps, all 10 emit non-empty `{ params, equations, steps }`, and run `npm run lint`, `npm run typecheck`, and `npm run build` (if integrated into Next.js).
```
