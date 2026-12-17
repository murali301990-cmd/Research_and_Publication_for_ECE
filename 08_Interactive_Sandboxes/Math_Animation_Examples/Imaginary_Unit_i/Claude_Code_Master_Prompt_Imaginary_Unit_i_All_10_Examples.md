# Claude Code Master Prompt — Complete 10-Example Imaginary Unit ($i = \sqrt{-1}$) & Wireless Pi I/Q Interactive Sandbox

**Reference Source:** `https://wirelesspi.com/a-real-imaginative-guide-to-complex-numbers/`

```text
Build a single, unified, high-craft interactive web animation sandbox (`Mathematic_World_Ch1_Imaginary_Unit_i_Master_Explorer_RevA.html` or a modular Next.js/React+Canvas module for the Live Sandbox Runner) containing **all 10 interactive Imaginary Unit (`i = √-1` / ECE `j`) & Wireless Pi I/Q examples** in one seamless multi-example explorer.

1. Architecture & Navigation:
   - Top Example Switcher Bar (10 clickable pills/tabs `01`–`10` + keyboard `1`–`0` / `←` `→` shortcuts):
     - **01 — `i` as a 90° Rotation Operator (`i¹ → i² → i³ → i⁴`)**: Clickable `× i` (`+90°`), `× (-1)` (`+180°`), and `× (-i)` (`-90°`) buttons rotating a unit vector on the complex plane, visually proving why `√(-1)` is a quarter-turn.
     - **02 — Argand / I-Q Plane (`z = I + jQ = r∠θ`)**: Draggable vector `z` with live orthogonal projections onto the Real (**I**, In-phase) and Imaginary (**Q**, Quadrature) axes, magnitude `r`, and phase `θ`.
     - **03 — Complex Multiplication (`z₁ · z₂` = Scale & Rotate)**: Draggable `z₁` and `z₂` vectors; toggle between Addition (tip-to-tail parallelogram) and Multiplication (`r₁r₂∠(θ₁ + θ₂)`).
     - **04 — Euler's Formula & Rotating Phasor (`e^(jωt) = cos(ωt) + j·sin(ωt)`)**: Spinning phasor on the unit circle projecting simultaneously onto horizontal `I(t) = cos(ωt)` and vertical `Q(t) = sin(ωt)` sinusoids.
     - **05 — Negative Frequency & Counter-Rotating Phasors (`cos(ωt) = ½(e^(jωt) + e^(-jωt))`)**: Two opposite-spinning phasors (`+f` cyan, `-f` coral) whose imaginary components cancel in real time to produce a pure real cosine wave.
     - **06 — Complex Conjugate (`z* = I - jQ`) & Signal Power (`|z|² = z·z*`)**: Reflects `z` across the Real axis to `z*`, multiplying them to cancel phase (`θ + (-θ) = 0`) into real power `I² + Q²`.
     - **07 — `N`-th Roots of Unity (`z^N = 1`) & DFT Basis**: Slider `N = 2..16`; displays `e^(j2πk/N)` evenly spaced around the unit circle with polygon edges and orthogonality sum `Σ = 0`.
     - **08 — Wireless Pi I/Q Modulation & QAM Constellation**: Interactive BPSK / QPSK / 16-QAM constellation where selecting a symbol `(I, Q)` drives `I·cos(ωt) - Q·sin(ωt)` with adjustable phase/noise offset.
     - **09 — ECE Complex Impedance (`Z = R + j(ωL - 1/ωC)`)**: Frequency `ω` slider sweeping an RLC phasor triangle (`+90°` inductive vs. `-90°` capacitive), snapping to resonance when `Im(Z) = 0`.
     - **10 — Gamified `i`-Rotation & Phasor Target Arena**: Use `× i`, `× (-1)`, `× (1+i)/√2` (45°), and `Conjugate (*)` cards to steer a phasor into a glowing target sector in minimum moves.

2. Shared Transport, Theme & Creative Semantic Color System:
   - Unified transport bar: `Play / Pause`, `Step`, `Reset`, `Speed (0.25x / 0.5x / 1x / 2x)`, `i / j` notation toggle (Math `i` vs. ECE `j`), and Palette Switcher (`3B1B Luminous`, `ECE Phosphor`, `Swiss Light`).
   - Semantic colors across all 10 examples:
     - Real Axis (**I**) & Unit Circle: Soft White (`#F8FAFC` dark / `#0F172A` light)
     - Positive / `+f` Phasor / `I` Component / Valid Sector: Electric Cyan (`#22D3EE`) → Emerald (`#10B981`)
     - Negative / `-f` Phasor / Conjugate `z*` / Capacitive `-j`: Warm Coral (`#FB7185`)
     - `i` (`90°`) Rotation Arc / `Q` Component / Resultant `z₁·z₂`: Amber Gold (`#F59E0B`)
     - Euler Spiral / Inductive `+j` / Roots Polygon: Violet (`#A78BFA`)
   - Compact auto-updating color legend pill bar in the canvas corner.

3. Mandatory Live Telemetry (`wb.report`) for ALL 10 Examples:
   - Every single example (`01` through `10`) MUST call `window.wb?.report?.({ params, equations, steps })` on mount, on mode switch, on every user input, and throttled (~15–20 Hz) during animation:
     - `params`: Active example ID/title, `I`, `Q`, `|z|`, `θ (deg & rad)`, `ω`, `N`, and notation (`i` or `j`).
     - `equations`: Symbolic formula(s) + live substituted complex arithmetic/Euler evaluation.
     - `steps`: Clear 3–5 step geometric & algebraic breakdown for the active example.
   - Guard safely (`if (typeof window !== "undefined" && window.wb?.report)`) so it runs inside the Workbench Live Sandbox Runner and standalone with zero external CDNs.

4. Verification:
   - Verify all 10 examples animate smoothly at 60fps, all 10 emit non-empty `{ params, equations, steps }` via `wb.report`, and run `npm run lint`, `npm run typecheck`, and `npm run build` (if integrated into Next.js).
```
