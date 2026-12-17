# Claude Code Master Prompt — Complete 10-Example Euler-Mascheroni Constant ($\gamma$) Interactive Sandbox

**Reference Source:** `https://arpita95b.medium.com/the-euler-mascheroni-constant-84e9f208f2ea`

```text
Build a single, unified, high-craft interactive web animation sandbox (`Mathematic_World_Ch1_Euler_Mascheroni_Gamma_Master_Explorer_RevA.html` or a modular Next.js/React+Canvas module for the Live Sandbox Runner) containing **all 10 interactive Euler-Mascheroni Constant (`γ ≈ 0.5772156649`) examples** in one seamless multi-example explorer.

1. Architecture & Navigation:
   - Top Example Switcher Bar (10 clickable pills/tabs `01`–`10` + keyboard `1`–`0` / `←` `→` shortcuts):
     - **01 — Harmonic Series vs. `ln(n)` (`H_n - ln(n) → γ`)**: Slider `n` (`1–200`); plots `H_n` (cyan) and `ln(n)` (violet) rising together while a glowing amber vertical caliper measures their converging gap `H_n - ln(n) → γ`.
     - **02 — Geometric Area Slivers (`∫₁^∞ (1/⌊x⌋ - 1/x) dx = γ`)**: Renders `1/k` step rectangles above `y = 1/x`; animate each excess sliver sliding left into a `[0, 1] × [0, 1]` unit square, filling `57.72%` of the box!
     - **03 — Coupon Collector's Problem (`E[T] = N(ln N + γ) + ½`)**: Interactive Monte Carlo collector (`N = 5..50`, `+10 / +100 / Auto` trials) comparing empirical average draws against `N(ln N + γ) + 0.5`.
     - **04 — Exponential Integral (`γ = -∫₀^∞ e^(-x) ln(x) dx`)**: Neon oscilloscope/calculus view plotting `-e^(-x) ln(x)` with shaded positive (`x < 1`, cyan) and negative (`x > 1`, coral) lobes summing to `γ`.
     - **05 — Alternating Zeta Series (`γ = Σ (-1)^n ζ(n) / n`)**: Minimalist Swiss Editorial alternating bar chart showing rapid convergence to the dashed `y = γ` line (`N = 2..30`).
     - **06 — Isometric 3D Harmonic-Logarithmic Gap Tower**: 3D stepped pillars of `H_n` beside the smooth `ln(n)` ramp with glowing gold cap-blocks showing the exact `γ` residual.
     - **07 — Gamma Function Tangent at `x = 1` (`Γ'(1) = -γ`)**: Split-view curve of `Γ(x)` near `x = 1` with interactive secant/tangent slider proving `ψ(1) = Γ'(1)/Γ(1) = -γ ≈ -0.5772`.
     - **08 — Zoomable `γ` Digit Microscope & Irrationality Mystery**: Log-zoom (`1x–100,000x`) number line centered on `γ = 0.5772156649...` with nested brackets, continued-fraction convergents (`1/2, 4/7, 15/26, 71/123`), and the `q > 10^242,000` open-problem badge.
     - **09 — Mertens' Theorem & Prime Reciprocals (`∏ (1 - 1/p) ~ e^(-γ)/ln(n)`)**: Prime sieve slider `n` (`10–1000`) showing the product of `(1 - 1/p)` tracking `e^(-γ)/ln(n)`.
     - **10 — Gamified `γ` Approximation Race Arena**: 3 live error-bar tracks (`H_n - ln(n)`, `H_n - ln(n + ½) [Accelerated]`, `Alternating Zeta Series`) racing toward `γ = 0.5772156649` with `+1 Step`, `+10 Steps`, `Boost`, and "Digits Locked" badges.

2. Shared Transport, Theme & Creative Semantic Color System:
   - Unified transport bar: `Play / Pause`, `Step`, `Reset`, `Speed (0.25x / 0.5x / 1x / 2x)`, and Palette Switcher (`3B1B Luminous`, `ECE Phosphor`, `Swiss Light`).
   - Semantic colors across all 10 examples:
     - Reference / Target `γ` line / Unit Box: Soft White (`#F8FAFC` dark / `#0F172A` light)
     - Harmonic Sum `H_n` / Positive Lobe / Valid Trials: Electric Cyan (`#22D3EE`) → Emerald (`#10B981`)
     - Negative Lobe / Error `|γ̂ - γ|` / Odd Terms: Warm Coral (`#FB7185`)
     - `γ` Excess Slivers / Gap Caliper / Gold Residual: Amber Gold (`#F59E0B`)
     - `ln(n)` Curve / `Γ(x)` / Prime Product: Violet (`#A78BFA`)
   - Compact auto-updating color legend pill bar in the canvas corner.

3. Mandatory Live Telemetry (`wb.report`) for ALL 10 Examples:
   - Every single example (`01` through `10`) MUST call `window.wb?.report?.({ params, equations, steps })` on mount, on mode switch, on every user input, and throttled (~15–20 Hz) during animation:
     - `params`: Active example ID/title, `n`, `H_n`, `ln(n)`, `γ̂`, error `|γ̂ - γ|`, and mode-specific scalars.
     - `equations`: Symbolic formula(s) + live substituted numerical calculation for the active example.
     - `steps`: Clear 3–5 step calculation breakdown for the active example's current state.
   - Guard safely (`if (typeof window !== "undefined" && window.wb?.report)`) so it runs inside the Workbench Live Sandbox Runner and standalone with zero external CDNs.

4. Verification:
   - Verify all 10 examples animate smoothly at 60fps, all 10 emit non-empty `{ params, equations, steps }`, and run `npm run lint`, `npm run typecheck`, and `npm run build` (if integrated into Next.js).
```
