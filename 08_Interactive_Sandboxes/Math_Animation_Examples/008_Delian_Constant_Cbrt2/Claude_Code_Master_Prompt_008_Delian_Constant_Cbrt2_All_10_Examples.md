# Claude Code Master Prompt — #008 Cube Root of 2 / Delian Constant ($\sqrt[3]{2}$) 10-Example Interactive Sandbox

**Constant:** `#008` — Cube Root of 2 / Delian Constant ($\sqrt[3]{2} \approx 1.25992104989487316476$)

```text
Build a single, unified, high-craft interactive web animation sandbox (`Mathematic_World_C008_Delian_Cbrt2_Master_Explorer_RevA.html` or a modular Next.js/React+Canvas module for the Live Sandbox Runner) containing **all 10 interactive Delian Constant (`∛2 ≈ 1.25992104989`) examples** in one seamless multi-example explorer.

1. Architecture & Navigation:
   - Top Example Switcher Bar (10 clickable pills/tabs `01`–`10` + keyboard `1`–`0` / `←` `→` shortcuts):
     - **01 — Doubling the Cube (3D Delos Altar)**: Side-by-side 3D unit cube (`s = 1, V = 1`) and target cube with adjustable side `s` (`0.5–2.2`) — shows `s = 2` overshoots to `V = 8` (coral), while `s = ∛2 ≈ 1.2599` hits `V = 2.000` (amber gold)!
     - **02 — Menaechmus' Two-Parabola Intersection (`y = x²` & `x = ½y²`)**: Interactive conic curves intersecting at `(∛2, ∛4)`, with draggable `k` (`V = k`) showing the general mean-proportional `1 : x = x : y = y : 2`.
     - **03 — Parabola & Hyperbola (`y = x²` & `xy = 2`)**: Menaechmus' second construction intersecting `y = x²` (cyan) and `y = 2/x` (violet) at `x = ∛2`.
     - **04 — Newton–Raphson Tangent Steps (`f(x) = x³ - 2`)**: Interactive seed `x₀` (`0.5–2.5`); animates tangent lines dropping onto the x-axis via `x_{n+1} = (2x_n + 2/x_n²)/3` to converge on `∛2`.
     - **05 — ECE Acoustics & Equal Temperament Major Third (`2^(4/12) = ∛2`)**: Neon oscilloscope + audio-ratio visualizer showing `f₁ = 440 Hz` vs. `f₂ = ∛2 · f₁ ≈ 554.37 Hz` (4 semitones / +400 cents) and beat/harmonic alignment.
     - **06 — Why Compass & Straightedge Fail (`[ℚ(∛2) : ℚ] = 3`)**: Minimalist Swiss Editorial Galois-degree visualizer comparing constructible `2^k` field extensions against the irreducible cubic `x³ - 2 = 0` (degree 3).
     - **07 — Origami / Beloch Single-Fold Construction of `∛2`**: Interactive animated paper-folding diagram aligning two reference points onto two perpendicular lines to construct slope `m = ∛2`.
     - **08 — Zoomable `∛2` Digit Microscope & Continued Fraction `[1; 3, 1, 5, 1, 1, 4, ...]`**: Log-zoom (`1x–100,000x`) precision number line centered on `∛2 = 1.25992104989...` with nested brackets and convergents (`4/3, 5/4, 29/23, 63/50`).
     - **09 — Engineering Volume-to-Linear Scaling (`L = ∛2 · L₀`, `A = 2^(2/3) · A₀`)**: Interactive 3D/2D enclosure & tank scaler showing why doubling volume requires only `+25.99%` linear scaling while surface area grows by `+58.74%`.
     - **10 — Gamified `∛2` Approximation Race Arena**: 3 live error-bar tracks (`Binary Bisection`, `Newton Cubic`, `Halley's Method`) racing toward `∛2 = 1.25992104989` with `+1 Step`, `+5 Steps`, `Boost`, and "Digits Locked" badges.

2. Shared Transport, Theme & Creative Semantic Color System:
   - Unified transport bar: `Play / Pause`, `Step`, `Reset`, `Speed (0.25x / 0.5x / 1x / 2x)`, and Palette Switcher (`3B1B Luminous`, `ECE Phosphor`, `Swiss Light`).
   - Semantic colors across all 10 examples:
     - Reference / Unit Cube (`V=1`) / Target `∛2` line: Soft White (`#F8FAFC` dark / `#0F172A` light)
     - Parabola `y = x²` / Valid Interval / Constructible `2^k`: Electric Cyan (`#22D3EE`) → Emerald (`#10B981`)
     - Overshoot (`s=2 → V=8`) / Cubic Impossibility / Error: Warm Coral (`#FB7185`)
     - `∛2` Lock / Doubled Cube (`V=2`) / Beloch Fold Line: Amber Gold (`#F59E0B`)
     - Hyperbola `xy = 2` / Second Parabola / Halley Curve: Violet (`#A78BFA`)
   - Compact auto-updating color legend pill bar in the canvas corner.

3. Mandatory Live Telemetry (`wb.report`) for ALL 10 Examples:
   - Every single example (`01` through `10`) MUST call `window.wb?.report?.({ params, equations, steps })` on mount, on mode switch, on every user input, and throttled (~15–20 Hz) during animation:
     - `params`: Active example ID/title, `s`, `V = s³`, `x_n`, `∛2` estimate, error `|est - ∛2|`.
     - `equations`: Symbolic formula(s) + live substituted numerical calculation for the active example.
     - `steps`: Clear 3–5 step calculation breakdown for the active example's current state.
   - Guard safely (`if (typeof window !== "undefined" && window.wb?.report)`) so it runs inside the Workbench Live Sandbox Runner and standalone with zero external CDNs.

4. Verification:
   - Verify all 10 examples animate smoothly at 60fps, all 10 emit non-empty `{ params, equations, steps }`, and run `npm run lint`, `npm run typecheck`, and `npm run build` (if integrated into Next.js).
```
