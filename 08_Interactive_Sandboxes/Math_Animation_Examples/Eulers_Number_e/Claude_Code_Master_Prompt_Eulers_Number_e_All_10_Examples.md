# Claude Code Master Prompt — Complete 10-Example Euler's Number ($e$) Interactive Animation Sandbox

```text
Build a single, unified, high-craft interactive web animation sandbox (`Mathematic_World_Ch1_Eulers_Number_e_Master_Explorer_RevA.html` or a modular Next.js/React+Canvas module for the Live Sandbox Runner) containing **all 10 interactive Euler's number (`e ≈ 2.718281828`) examples** in one seamless multi-example explorer.

1. Architecture & Navigation:
   - Top Example Switcher Bar (10 clickable pills/tabs `01`–`10` + keyboard `1`–`0` / `←` `→` shortcuts):
     - **01 — Compound Interest Limit `(1 + 1/n)^n → e`**: Slider/presets for compounding frequency `n` (`1, 2, 4, 12, 365, 10000`), animated growth bars & continuous curve approaching the dashed amber target line `y = e`.
     - **02 — Slope Equals Value (`d/dx a^x` vs. `e^x`)**: Interactive base slider `a` (`1.5–4.0`, with Snap-to-`e` button) and draggable `x₀`; renders tangent line (amber) and height `y` (cyan) — visually proving `slope === value` exclusively when `a = e`.
     - **03 — Area Under `1/x` = 1 (`∫₁^b (1/x) dx = ln(b)`)**: Draggable upper limit `b` (`1.0–5.0`) under `y = 1/x`; shaded cyan area hits `1.0000` exactly when `b = e`.
     - **04 — ECE RC Charging & Decay (`1 - e^(-t/τ)`, `e^(-t/τ)`)**: Neon oscilloscope screen with `R`, `C` sliders (`τ = R·C`), charging/discharging toggle, and glowing markers at `t = τ` (`63.2% = 1 - 1/e` and `36.8% = 1/e`).
     - **05 — Taylor Series Polynomials (`Σ x^k / k!`)**: Minimalist Swiss Editorial view overlaying partial Taylor polynomials `P_N(x)` (`N = 0–12`) onto `e^x` with term-by-term bar contributions.
     - **06 — Isometric 3D Complex Exponential `e^((σ + jω)t)`**: 3D perspective/Three.js helix in `(t, Re, Im)` with `σ` (damping/growth) and `ω` (frequency) sliders showing stability (`σ < 0` inward spiral, `σ = 0` unit circle, `σ > 0` outward spiral).
     - **07 — Hat-Check / Derangement Probability (`1/e ≈ 36.79%`)**: Animated permutation trials (`+10 / +100 / Auto`) highlighting derangements (no fixed points) in cyan vs. matches in coral, converging to `1/e`.
     - **08 — Zoomable `e` Digit Microscope**: Log-zoom (`1x–100,000x`) precision number line centered on `e = 2.718281828459...` with nested brackets (`[2.7, 2.8] → [2.71, 2.72]`) and rational convergents (`8/3, 19/7, 87/32`).
     - **09 — Secretary Problem (`1/e ≈ 37%` Stopping Rule)**: Interactive `N`-candidate stream simulator where exploring the first `N/e` candidates maximizes picking the best one, plotting win rate vs. `1/e`.
     - **10 — Gamified `e` Approximation Race Arena**: 3 live error-bar tracks (`(1 + 1/n)^n`, `Σ 1/k!`, Continued Fraction `[2; 1, 2, 1, 1, 4, ...]`) racing toward `e = 2.718281828` with `+1 Step`, `+10 Steps`, `Boost`, and "Digits Locked" badges.

2. Shared Transport, Theme & Creative Semantic Color System:
   - Unified transport bar: `Play / Pause`, `Step`, `Reset`, `Speed (0.25x / 0.5x / 1x / 2x)`, and Palette Switcher (`3B1B Luminous`, `ECE Phosphor`, `Swiss Light`).
   - Semantic colors across all 10 examples:
     - Reference / Origin / Target `e` line: Soft White (`#F8FAFC` dark / `#0F172A` light)
     - Positive / Valid / Area / Derangement / Charging: Electric Cyan (`#22D3EE`) → Emerald (`#10B981`)
     - Negative / Error / Fixed-Point Match / Decay Divergence: Warm Coral (`#FB7185`)
     - `e` Target / Tangent Slope / `τ = RC` Marker / Continued Fraction: Amber Gold (`#F59E0B`)
     - Exponential Curve / Complex Helix / Taylor Envelope: Violet (`#A78BFA`)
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
