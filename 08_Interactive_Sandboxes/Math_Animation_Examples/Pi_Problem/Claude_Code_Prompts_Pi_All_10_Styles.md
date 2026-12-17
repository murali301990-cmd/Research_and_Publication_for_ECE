# Claude Code Project Prompts — The Pi ($\pi$) Problem (All 10 Interactive Examples)

Every prompt below builds a standalone or React/Canvas interactive web sandbox **with**:
- **Creative Semantic Color System** (Cyan/Emerald = positive/valid/inside, Coral = negative/outside, Amber Gold = $\pi$ / arc / absolute distance, Violet = scaling/polygons)
- **Live Telemetry Reporting** via `wb?.report?.({ params, equations, steps })` for the Workbench Live Sandbox Runner

---

## Prompt 01 — 3Blue1Brown Wheel Unroll on Number Line (`C = π·d`)
**Ref:** `01_Wheel_Unroll_NumberLine.png`
```text
Build an interactive HTML5/Canvas (or React+Canvas) sandbox for "Pi (π): Wheel Unroll on the Number Line" in 3Blue1Brown dark vector style (#0B1020).
- Render a glowing cyan circle of adjustable diameter d (0.5 to 3.0, default 1.0) rolling along a number line from 0 to π·d.
- Peel off the circumference arc in luminous amber gold onto the number line as angle θ sweeps 0° → 360°.
- Controls: Sliders for d and θ, Play/Pause, Reset, Speed (0.5x/1x/2x).
- Telemetry: Call `window.wb?.report?.({ params, equations, steps })` on every update with d, θ, arc length s = (θ/360)·π·d, equation `C = π·d`, and step-by-step unroll progress.
```

## Prompt 02 — Archimedes Inscribed & Circumscribed Polygons
**Ref:** `02_Archimedes_Polygons.svg`
```text
Build an interactive sandbox for "Pi (π): Archimedes Polygon Squeeze" (#141820 warm-dark UI).
- Render a unit circle (r = 1) bounded by a cyan inscribed regular n-gon and an amber circumscribed regular n-gon (slider n = 3 to 128).
- Display live bounds: `n·sin(π/n) < π < n·tan(π/n)` and convergence gap Δ = Upper − Lower.
- Include a "Double Sides (×2)" button (6 → 12 → 24 → 48 → 96) animating smooth vertex subdivision.
- Telemetry: Report `wb?.report?.({ params, equations, steps })` with n, lower bound, upper bound, Δ, and Archimedes doubling steps.
```

## Prompt 03 — Monte Carlo Dartboard Convergence
**Ref:** `03_Monte_Carlo_Dartboard.jpg`
```text
Build a light-mode (#FFFFFF / #F5F7FA) interactive sandbox for "Pi (π): Monte Carlo Dartboard".
- Left canvas: Unit square [-1, 1]² with inscribed circle. Drop random darts (+10, +100, +1000, Auto-Run) colored cyan inside (x² + y² ≤ 1) and coral outside.
- Right panel: Live counters (`N_in`, `N_tot`), formula `π ≈ 4·(N_in / N_tot)`, and a live convergence line chart approaching dashed red `y = π`.
- Telemetry: Report `wb?.report?.({ params, equations, steps })` with N_in, N_tot, estimate, error `|π̂ - π|`, and sampling steps.
```

## Prompt 04 — ECE Neon Oscilloscope: Unit-Circle & Phase Unwrap
**Ref:** `04_Neon_Oscilloscope_Phase.svg`
```text
Build an ECE Neon Oscilloscope (#060D0A CRT green-black) sandbox connecting the unit circle phasor `e^(jθ)` to `sin(θ)` over `[0, 2π]`.
- Left: Rotating unit phasor with amber angle arc θ. Right: Unwrapped phosphor-green sine wave with trigger markers at `θ = π` and `θ = 2π`.
- Controls: Phase slider/knob θ, Frequency ω, Play/Pause, Snap-to-π button (`e^(jπ) + 1 = 0`).
- Telemetry: Report `wb?.report?.({ params, equations, steps })` with θ (rad & deg), sin(θ), cos(θ), and Euler identity steps.
```

## Prompt 05 — Minimalist Swiss Editorial: Leibniz & Nilakantha Series
**Ref:** `05_Minimalist_Swiss_Leibniz.svg`
```text
Build a Minimalist Swiss Editorial (#F8F7F4) SVG/Canvas sandbox visualizing infinite series convergence to π.
- Render alternating cobalt-blue (+) and vermilion-red (−) step bars oscillating around a dashed `y = π` target line.
- Toggle between Leibniz (`4·Σ(-1)^k/(2k+1)`) and Nilakantha (`3 + 4·Σ(-1)^k / ((2k+2)(2k+3)(2k+4))`) with term slider N (1 to 100).
- Telemetry: Report `wb?.report?.({ params, equations, steps })` with active series, N, partial sum S_N, next term, and error.
```

## Prompt 06 — Isometric 3D Cylinder & Area Slice (Three.js)
**Ref:** `06_Isometric_3D_Cylinder_Volume.jpg`
```text
Build an Isometric 3D WebGL (Three.js) sandbox (#0F0E1A) demonstrating `A = πr²` and `V = πr²h`.
- Render a translucent cyan cylinder (adjustable r, h) beside a 3D circular disk whose sectors smoothly unfold into a gold rectangular prism of base `πr` and height `r`.
- Include OrbitControls, glassmorphic sliders for r, h, and unfold progress.
- Telemetry: Report `wb?.report?.({ params, equations, steps })` with r, h, Area `πr²`, Volume `πr²h`, and unfolding proof steps.
```

## Prompt 07 — Pizza Sector Rearrangement Proof Animator
**Ref:** `07_Pizza_Sector_Rearrangement.jpg`
```text
Build a Split-Pane Geometric Proof sandbox (#11151C) proving `Area = πr²` by sector rearrangement.
- Left: Circle sliced into N alternating cyan and amber sectors (slider N = 4 to 64).
- Right: Animated morph opening and interlocking those N sectors into a near-rectangle of width `πr` and height `r`.
- Telemetry: Report `wb?.report?.({ params, equations, steps })` with N, sector angle `2π/N`, effective base/height, and proof steps.
```

## Prompt 08 — Zoomable Pi Digit Microscope
**Ref:** `08_Zoomable_Pi_Digit_Microscope.jpg`
```text
Build a midnight-blue (#09131F) Optical Zoom Microscope sandbox magnifying π = 3.14159265... on a precision number line.
- Smooth log-zoom from 1x to 100,000x with adaptive decimal ticks, nested interval brackets (`[3.1, 3.2]`, `[3.14, 3.15]`, `[3.141, 3.142]`), and rational approximation markers (`22/7`, `355/113`).
- Telemetry: Report `wb?.report?.({ params, equations, steps })` with zoom level, active bracket `[a, b]`, rational error, and digit-lock steps.
```

## Prompt 09 — Buffon's Needle Drop Physics Lab
**Ref:** `09_Buffon_Needle_Drop_Lab.jpg`
```text
Build a dark charcoal (#16181D) interactive Buffon's Needle Drop simulator.
- Draw parallel lines spaced `d` apart; drop needles of length `L ≤ d` (+10, +100, Auto-Drop).
- Highlight crossing needles in cyan and non-crossing in muted coral; compute `π ≈ (2·L·N) / (d·C)`.
- Telemetry: Report `wb?.report?.({ params, equations, steps })` with L, d, total drops N, crossings C, estimated π, and probability `P = 2L/(πd)`.
```

## Prompt 10 — Gamified Pi Approximation Race Arena
**Ref:** `10_Gamified_Pi_Approximation_Arena.jpg`
```text
Build a vibrant dark (#121324) Gamified Pi Approximation Race Arena comparing 3 algorithms racing toward `π = 3.14159265`.
- 3 live tracks: Archimedes n-gon (cyan), Leibniz Series (amber), Nilakantha Series (emerald), showing error bars `|π̂ - π|` and "Digits Locked" badges.
- Interactive "+1 Step", "+10 Steps", and "Boost" cards.
- Telemetry: Report `wb?.report?.({ params, equations, steps })` with step count, all 3 current estimates, errors, and leading algorithm.
```
