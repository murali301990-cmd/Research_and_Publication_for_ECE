# Claude Code Master Prompt — Cut-the-Knot Pythagorean Theorem (10 Interactive Visual Proofs)

**Reference Source:** `https://www.cut-the-knot.org/pythagoras/` (Alexander Bogomolny's Pythagorean Theorem Proof Collection)

```text
Build a single, unified, high-craft interactive web animation sandbox (`Mathematic_World_Ch1_CutTheKnot_Pythagoras_10_Proofs_RevA.html` or a modular Next.js/React+Canvas module for the Live Sandbox Runner) implementing **10 classic interactive visual proofs of the Pythagorean Theorem (`a² + b² = c²`)** inspired by Cut-the-Knot (`cut-the-knot.org/pythagoras/`).

1. Shared Interactive Geometry Engine:
   - Draggable right triangle legs `a` and `b` (sliders `1.0–6.0`, plus a quick `a = b = 1 (√2)` preset button and `3–4–5` / `5–12–13` presets).
   - Every single proof updates dynamically in real time as `a` and `b` change!

2. Top Proof Switcher Bar (10 clickable pills `01`–`10` + keyboard `1`–`0` / `←` `→` shortcuts):
   - **01 — Bhaskara II's "Behold!" Proof**: 4 congruent right triangles inside a `c × c` square leaving a `(b - a)²` center hole; animate `4·(½ab) + (b - a)² = c²`.
   - **02 — Euclid's Proposition I.47 ("Windmill / Bride's Chair")**: Drop altitude from the right angle splitting `c²` into two rectangles; animate triangle-shear & 90° rotation showing each rectangle equals `a²` and `b²`.
   - **03 — Henry Perigal's Dissection (1872)**: Cut `b²` through its center parallel/perpendicular to `c`; animate translating the 4 pieces + intact `a²` into `c²`.
   - **04 — James A. Garfield's Trapezoid Proof (1876)**: Arrange two congruent right triangles + one isosceles right triangle (`½c²`) into a trapezoid of height `a + b`; animate area equivalence `½(a+b)² = ab + ½c²`.
   - **05 — Zhoubi Suanjing / Dual `(a+b)²` Rearrangement**: Side-by-side `(a+b) × (a+b)` squares where 4 triangles slide from `a² + b²` layout into the tilted `c²` layout.
   - **06 — Leonardo da Vinci's Symmetry Proof**: Construct mirrored hexagons on legs and hypotenuse; animate 180°/90° rigid rotation proving congruent total area.
   - **07 — Dynamic Parallelogram Shearing Proof**: Smoothly shear `a²` and `b²` upward into parallelograms along the triangle legs, then translate them into `c²` without cutting.
   - **08 — Euclid VI.31 (Similar Figures & Altitude Projection)**: Drop altitude `h` splitting `△ABC` into two similar sub-triangles; toggle between squares, semicircles, and equilateral triangles on the 3 sides (`a²/c + b²/c = c`).
   - **09 — Circle Power / Intersecting Chords Proof**: Circle centered at vertex `B` of radius `b` (or `a`) intersecting hypotenuse `c`; animate chord-power identity `(c - b)(c + b) = a²`.
   - **10 — Interactive Dissection Puzzle & `√2` Special Case**: Drag/snap Perigal & Bhaskara pieces manually into `c²` (with "Auto-Solve" & `a = b = 1 ⇒ c = √2` toggle).

3. Shared Transport, Theme & Creative Semantic Color System:
   - Unified transport bar: `Play / Pause`, `Step`, `Reset`, `Speed (0.25x / 0.5x / 1x / 2x)`, `a` & `b` sliders, and Palette Switcher (`3B1B Luminous`, `ECE Phosphor`, `Swiss Light`).
   - Semantic colors across all 10 proofs:
     - Right Triangle Legs & Reference Lines: Soft White (`#F8FAFC` dark / `#0F172A` light)
     - Square `a²` & Pieces from `a`: Electric Cyan (`#22D3EE`)
     - Square `b²` & Pieces from `b`: Emerald Mint (`#10B981`)
     - Hypotenuse Square `c²` & Target Outline: Amber Gold (`#F59E0B`)
     - Center Hole `(b-a)²` / Altitude / Auxiliary Circles: Violet (`#A78BFA`)
   - Compact auto-updating color legend pill bar in the canvas corner.

4. Mandatory Live Telemetry (`wb.report`) for ALL 10 Proofs:
   - Every single proof (`01` through `10`) MUST call `window.wb?.report?.({ params, equations, steps })` on mount, on mode switch, on `a`/`b` drag, and throttled (~15–20 Hz) during animation:
     - `params`: Active proof name/number, `a`, `b`, `c = √(a² + b²)`, `a²`, `b²`, `c²`, animation progress `t ∈ [0, 1]`.
     - `equations`: Proof-specific algebraic identity with live substituted numbers (e.g. `4·(½·3·4) + (4-3)² = 24 + 1 = 25 = 5²`).
     - `steps`: 3–5 clear geometric/algebraic proof steps highlighting the active animation phase.
   - Guard safely (`if (typeof window !== "undefined" && window.wb?.report)`) so it works inside the Workbench Live Sandbox Runner and standalone with zero external CDNs.

5. Verification:
   - Verify all 10 proofs animate smoothly at 60fps, all 10 report non-empty `{ params, equations, steps }`, and run `npm run lint`, `npm run typecheck`, and `npm run build` (if integrated into Next.js).
```
