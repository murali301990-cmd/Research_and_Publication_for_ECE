# Claude Code Master Prompt — #005 Silver Ratio ($\delta_S = 1 + \sqrt{2}$) 10-Example Interactive Sandbox

**Constant:** `#005` — Silver Ratio ($\delta_S = 1 + \sqrt{2} \approx 2.41421356237...$)

```text
Build a single, unified, high-craft interactive web animation sandbox (`Mathematic_World_C005_Silver_Ratio_Master_Explorer_RevA.html` or a modular Next.js/React+Canvas module for the Live Sandbox Runner) containing **all 10 interactive Silver Ratio (`δ_S = 1 + √2 ≈ 2.41421356237`) examples** in one seamless multi-example explorer.

1. Architecture & Navigation:
   - Top Example Switcher Bar (10 clickable pills/tabs `01`–`10` + keyboard `1`–`0` / `←` `→` shortcuts):
     - **01 — Silver Segment Division (`(2a + b)/a = a/b = δ_S`)**: Interactive segment with draggable divider; displays live `a/b` (cyan) vs. `(2a + b)/a` (violet) and locks/glows amber gold when both equal `δ_S = 1 + √2`.
     - **02 — Silver Rectangle & Recursive Two-Square Subdivision**: Interactive `δ_S × 1` rectangle subtracting **two** `1 × 1` squares to leave a smaller similar silver rectangle (`1 : δ_S`), animating recursive subdivision (`depth = 1–10`).
     - **03 — Pell Number Ratio Convergence (`P_{n+1}/P_n → δ_S`)**: Animated Pell sequence bars (`P_n = 2P_{n-1} + P_{n-2}`: `1, 2, 5, 12, 29, 70, 169...`) + dual-axis convergence plot oscillating around dashed `y = δ_S`.
     - **04 — Regular Octagon Geometry (`Inradius = (δ_S/2)·s`)**: Interactive regular octagon highlighting side `s`, inradius `(δ_S/2)·s`, and diagonals (`√2·s`, `δ_S·s`, `√(4+2√2)·s`).
     - **05 — Continued Fraction `[2; 2, 2, ...]` & Pell Convergents**: Minimalist Swiss Editorial view displaying alternating convergents (`2/1, 5/2, 12/5, 29/12, 70/29`) squeezing `δ_S`.
     - **06 — Isometric 3D Octagonal Prism & Ammann–Beenker Quasi-Crystal**: 3D/2D 8-fold rotational tiling & octagonal prism scaled by `δ_S` with `N`-step inflation/deflation slider.
     - **07 — Fixed-Point Cobweb Diagram (`x = 2 + 1/x`)**: Split-view cobweb plot of `f(x) = 2 + 1/x` and `y = x`, animating `x_{n+1} = 2 + 1/x_n` converging to `δ_S` from any seed `x₀ > 0`.
     - **08 — Zoomable `δ_S` Digit Microscope**: Log-zoom (`1x–100,000x`) precision number line centered on `δ_S = 2.41421356237...` with nested brackets (`[2.4, 2.5] → [2.41, 2.42]`) and Pell rational markers.
     - **09 — Metallic Means & ECE Ladder Network (`x² - n·x - 1 = 0`)**: Interactive comparison of Golden (`n=1, φ`), Silver (`n=2, δ_S`), and Bronze (`n=3`) metallic means governing continued-fraction resistor/filter ladder impedances.
     - **10 — Gamified `δ_S` Approximation Race Arena**: 3 live error-bar tracks (`Pell Ratio`, `Continued Fraction [2;2,2,...]`, `Newton's Method x² - 2x - 1 = 0`) racing toward `δ_S = 2.414213562` with `+1 Step`, `+5 Steps`, `Boost`, and "Digits Locked" badges.

2. Shared Transport, Theme & Creative Semantic Color System:
   - Unified transport bar: `Play / Pause`, `Step`, `Reset`, `Speed (0.25x / 0.5x / 1x / 2x)`, and Palette Switcher (`3B1B Luminous`, `ECE Phosphor`, `Swiss Light`).
   - Semantic colors across all 10 examples:
     - Reference / Target `δ_S` line / Octagon Frame: Soft White (`#F8FAFC` dark / `#0F172A` light)
     - Major Segment `a` / Two Unit Squares / Valid Interval: Electric Cyan (`#22D3EE`) → Emerald (`#10B981`)
     - Minor Remainder `b` / Error / Overshoot: Warm Coral (`#FB7185`)
     - `δ_S` Lock / Silver Rectangle / Inradius: Amber Gold (`#F59E0B`)
     - Total `(2a+b)` / Cobweb Curve / Quasi-Crystal: Violet (`#A78BFA`)
   - Compact auto-updating color legend pill bar in the canvas corner.

3. Mandatory Live Telemetry (`wb.report`) for ALL 10 Examples:
   - Every single example (`01` through `10`) MUST call `window.wb?.report?.({ params, equations, steps })` on mount, on mode switch, on every user input, and throttled (~15–20 Hz) during animation:
     - `params`: Active example ID/title, `a`, `b`, `n`, `δ_S`, current approximation, error `|δ̂ - δ_S|`.
     - `equations`: Symbolic formula(s) + live substituted numerical calculation for the active example.
     - `steps`: Clear 3–5 step calculation breakdown for the active example's current state.
   - Guard safely (`if (typeof window !== "undefined" && window.wb?.report)`) so it runs inside the Workbench Live Sandbox Runner and standalone with zero external CDNs.

4. Verification:
   - Verify all 10 examples animate smoothly at 60fps, all 10 emit non-empty `{ params, equations, steps }`, and run `npm run lint`, `npm run typecheck`, and `npm run build` (if integrated into Next.js).
```
