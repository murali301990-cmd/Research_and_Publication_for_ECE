# Claude Code Master Prompt — Complete 10-Example Pythagoras' Constant ($\sqrt{2}$) Interactive Animation Sandbox

```text
Build a single, unified, high-craft interactive web animation sandbox (`Mathematic_World_Ch1_Sqrt2_Pythagoras_Master_Explorer_RevA.html` or a modular Next.js/React+Canvas module for the Live Sandbox Runner) containing **all 10 interactive Pythagoras' Constant (`√2 ≈ 1.41421356237`) examples** in one seamless multi-example explorer.

1. Architecture & Navigation:
   - Top Example Switcher Bar (10 clickable pills/tabs `01`–`10` + keyboard `1`–`0` / `←` `→` shortcuts):
     - **01 — Unit Square Diagonal & Compass Drop (`d = √(1² + 1²)`)**: Adjustable side `s` (`0.5–3.0`); animated compass arc swinging the amber hypotenuse down onto the number line at `s·√2`.
     - **02 — Pythagorean Area Proof (`1² + 1² = (√2)²`)**: Visual tile-rearrangement proof animating two `1×1` cyan/emerald squares flowing into the tilted `√2 × √2` amber square of area `2`.
     - **03 — ISO A-Series Paper Ratio (`1 : √2` Self-Similarity)**: Interactive A0 → A1 → A2 → A3 → A4 → A5 sheet halving; proves `1 : √2` is the unique aspect ratio preserved when cut in half.
     - **04 — ECE RMS Voltage (`V_rms = V_peak / √2 ≈ 0.7071·V_peak`)**: Neon oscilloscope plotting `V_peak·sin(ωt)` (phosphor green) with shaded `V²` power equivalence and horizontal `V_rms` amber line.
     - **05 — Irrationality by Infinite Descent (`p² = 2q²`)**: Minimalist Swiss Editorial step-by-step interactive proof showing why any fraction `p/q` forces infinite division by `2` (contradiction).
     - **06 — Isometric 3D Unit Cube Diagonals (`√2` vs `√3`)**: 3D perspective/Three.js unit cube highlighting the cyan face diagonal `√2` and gold space diagonal `√3 = √( (√2)² + 1² )`.
     - **07 — Babylonian / Heron Square Averaging (`x_{n+1} = (x_n + 2/x_n)/2`)**: Split-view geometric rectangle-to-square morphing a `2 × 1` rectangle into a `√2 × √2` square in 4–5 steps.
     - **08 — Zoomable `√2` Digit Microscope & Pell Convergents**: Log-zoom (`1x–100,000x`) precision number line centered on `√2 = 1.414213562...` with nested brackets (`[1.4, 1.5] → [1.41, 1.42]`) and Pell fractions (`3/2, 7/5, 17/12, 41/29, 99/70`).
     - **09 — Continued Fraction `[1; 2, 2, 2, ...]` & Silver Ratio (`1 + √2`)**: Interactive continued-fraction ladder and silver rectangle (`1 : 1 + √2`) tiling.
     - **10 — Gamified `√2` Approximation Race Arena**: 3 live error-bar tracks (`Babylonian / Newton`, `Pell Continued Fraction`, `Binary Bisection`) racing toward `√2 = 1.414213562` with `+1 Step`, `+5 Steps`, `Boost`, and "Digits Locked" badges.

2. Shared Transport, Theme & Creative Semantic Color System:
   - Unified transport bar: `Play / Pause`, `Step`, `Reset`, `Speed (0.25x / 0.5x / 1x / 2x)`, and Palette Switcher (`3B1B Luminous`, `ECE Phosphor`, `Swiss Light`).
   - Semantic colors across all 10 examples:
     - Reference / Unit Legs / Target `√2` line: Soft White (`#F8FAFC` dark / `#0F172A` light)
     - Unit Squares / Face Diagonal / Valid Interval / Upper Bound: Electric Cyan (`#22D3EE`) → Emerald (`#10B981`)
     - Lower Bound / Parity Contradiction / Error: Warm Coral (`#FB7185`)
     - `√2` Hypotenuse / Compass Arc / `V_rms` / Babylonian Square: Amber Gold (`#F59E0B`)
     - Space Diagonal `√3` / Continued Fraction / ISO Fold: Violet (`#A78BFA`)
   - Compact auto-updating color legend pill bar in the canvas corner.

3. Mandatory Live Telemetry (`wb.report`) for ALL 10 Examples:
   - Every single example (`01` through `10`) MUST call `window.wb?.report?.({ params, equations, steps })` on mount, on every mode switch, on every user input, and throttled (~15–20 Hz) during animation:
     - `params`: Active example ID/title, all sliders/counts/values/errors for the current example.
     - `equations`: Symbolic formula(s) + live substituted numerical calculation for the active example.
     - `steps`: Clear 3–5 step calculation breakdown for the active example's current state.
   - Guard safely (`if (typeof window !== "undefined" && window.wb?.report)`) so it runs both inside the Workbench Live Sandbox Runner and standalone in any browser with zero external CDNs.

4. Verification:
   - Verify all 10 examples render smoothly at 60fps with zero console errors, all 10 emit non-empty `{ params, equations, steps }` via `wb.report`, and run `npm run lint`, `npm run typecheck`, and `npm run build` (if integrated into the Next.js app).
```
