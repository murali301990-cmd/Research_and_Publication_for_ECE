# Claude Code Project Prompts — Topic 1.2: Equalities, Inequalities, Arithmetic Operations & Absolute Value

Each prompt below is self-contained and ready to paste into **Claude Code** to build an interactive web animation sandbox matching its corresponding reference image in `08_Interactive_Sandboxes/Math_Animation_Examples/01_02_Equalities_Inequalities_AbsValue/`.

---

## Prompt 01 — 3Blue1Brown Dark Vector Number Line
**Reference Image:** `01_3Blue1Brown_Dark_NumberLine.jpg`

```text
Build an interactive math animation web sandbox in React + TypeScript + HTML5 Canvas (or SVG + Framer Motion) for "1.2 Equalities, Inequalities, Arithmetic Operations, and Absolute Value", styled after 3Blue1Brown's dark vector aesthetic.

Visual & UI Spec:
- Theme: Deep navy-slate (#0B1020) background, subtle coordinate grid (#18223A), luminous cyan (#22D3EE) for vectors/solutions, amber (#F59E0B) for absolute value radius/distance arcs, coral (#FB7185) for invalid/excluded regions.
- Header Bar: Live KaTeX/math display showing the active expression (e.g. `|x - a| < r`), interval notation `x ∈ (-1, 5)`, and live truth badge `d(x, a) < r • TRUE/FALSE`.
- Main Canvas: Interactive horizontal number line (`-10` to `10` with pan/zoom):
  - Draggable point `x` and center `a` with smooth spring interpolation.
  - Glowing amber distance arc/caliper between `a` and `x` labeled `|x - a|`, plus symmetric radius arcs `a - r` and `a + r`.
  - Hollow circles for strict inequalities (`<`, `>`) and solid filled circles for inclusive (`≤`, `≥`, `=`).
  - Arithmetic Operation Animator: Clicking `+ c`, `− c`, `× k`, `÷ k` animates cyan vector arrows translating or scaling the interval and point `x` in real time. When `k < 0`, animate a 180° reflection across `0` and flip `<` ↔ `>` (or `≤` ↔ `≥`) with an amber highlight flash.
- Bottom Control Dock: Sliders for `a`, `r`, `x`, `k`, operator selector (`=`, `<`, `≤`, `>`, `≥`), Play/Pause animation button, and Reset.

Deliverables: Clean modular React + Vite project, zero external runtime CDNs for math/canvas rendering (bundle KaTeX locally), responsive 60fps canvas animation, and unit tests for interval solver & negative-multiplication sign flip logic.
```

---

## Prompt 02 — Mechanical Balance Scale & Fulcrum
**Reference Image:** `02_Mechanical_Balance_Scale.jpg`

```text
Build an interactive physics-inspired math web sandbox in React + TypeScript + SVG/Canvas (with spring physics) for "1.2 Equalities, Inequalities, Arithmetic Operations, and Absolute Value", using a Mechanical Balance Scale metaphor.

Visual & UI Spec:
- Theme: Warm-dark studio (#141820), brushed-metal beam/fulcrum, glowing cyan blocks for LHS (e.g. `2x + 1`), glowing amber unit blocks for RHS (e.g. `7`).
- Center Stage:
  - Animated mechanical balance beam with damped harmonic spring physics. Beam is level when `LHS = RHS`, tilts left when `LHS > RHS`, tilts right when `LHS < RHS`.
  - Central `< = >` live tilt dial at the pivot that rotates and illuminates the active relation.
  - Below the scale: A synced 1D number line anchored to the center fulcrum showing `|x|` as symmetric distance from `0` (or `|x - a|`).
- Right Sidebar Controls:
  - "Apply to Both Sides" buttons: `+ c`, `− c`, `× k`, `÷ k` (with input value) that animate blocks spawning/removing/scaling on both pans simultaneously, preserving equality or flipping inequality when `k < 0`.
  - "Absolute Value Mirror" toggle that folds negative values on the number line into positive magnitude blocks.
  - Equation/Inequality preset selector (e.g. `2x + 1 = 7`, `-2x + 3 < 9`, `|x - 1| ≤ 3`).

Deliverables: React + Vite + TypeScript app, custom 60fps spring-damped beam physics, synced algebraic state & number line, and unit tests for balance operations and sign-flip rules.
```

---

## Prompt 03 — Desmos Dual 2D Graph + 1D Number Line
**Reference Image:** `03_Desmos_Graph_Dual_View.jpg`

```text
Build a clean light-mode interactive math web sandbox in React + TypeScript + HTML5 Canvas for "1.2 Equalities, Inequalities, Arithmetic Operations, and Absolute Value", modeled after a Desmos dual-view layout.

Visual & UI Spec:
- Theme: Crisp light mode (#FFFFFF canvas, #F5F7FA sidebar, #E2E8F0 gridlines), vibrant blue (#2563EB) for `y = |k(x - a) + b|`, dashed red (#DC2626) for threshold `y = r`.
- Left Sidebar:
  - Color-coded expression cards with live sliders for `a`, `r`, `k`, `b`, operator toggle (`=`, `<`, `≤`, `>`, `≥`), and arithmetic operation buttons (`+`, `−`, `×`, `÷`, `|·|`).
  - Live computed solution set readout (e.g. `x ∈ (-1, 5)` or `x = -1, 5` or `∅` when `r < 0`).
- Top-Right 2D Cartesian Canvas:
  - Plots the V-shaped absolute value function `y = |k(x - a) + b|` and horizontal line `y = r`.
  - Highlights intersection points with coordinates and shades the valid region (`<`, `≤`, `>`, `≥`) in translucent blue.
- Bottom-Right Synced 1D Number Line:
  - Pixel-aligned horizontally with the 2D graph's x-axis (panning/zooming one pans/zooms both in lockstep).
  - Projects vertical dashed drop-lines from the 2D intersections down to hollow/solid circles on the 1D number line.

Deliverables: React + Vite + TypeScript app with lockstep pan/zoom 2D+1D canvas, exact piecewise-linear intersection solver, and edge-case handling (`r < 0`, `r = 0`, `k = 0`, `k < 0`).
```

---

## Prompt 04 — Neon Cyber Oscilloscope / Signal Comparator
**Reference Image:** `04_Neon_Cyber_Oscilloscope.jpg`

```text
Build an ECE-themed interactive math web sandbox in React + TypeScript + HTML5 Canvas for "1.2 Equalities, Inequalities, Arithmetic Operations, and Absolute Value", styled as a Neon Cyber Oscilloscope & Signal Comparator.

Visual & UI Spec:
- Theme: Deep CRT green-black (#060D0A) with subtle phosphor graticule grid, glowing phosphor green (#22C55E) for input signal `x(t)`, glowing amber (#F59E0B) for rectified signal `|x(t)|`, and cyan/red trigger markers.
- Main Oscilloscope Screen:
  - Real-time animated waveform `x(t)` (selectable: Sine, Triangle, Ramp, or Manual DC level) passed through arithmetic Gain (`× k`) and Offset (`+ b`).
  - Toggleable full-wave rectifier trace `|k·x(t) + b|` showing negative lobes folding upward across `0 V`.
  - Horizontal dashed comparator threshold band `y = r` (and `-r` when unrectified) with glowing trigger dots where the signal crosses equality (`=`) and shaded in-band regions where the inequality holds (`<`, `≤`, `>`, `≥`).
- Right Control Bezel:
  - Interactive rotary/drag knobs for Gain (`× k`), Offset (`+ b`), and Threshold (`r`).
  - `Rectify |·|` toggle switch, Comparator selector (`<`, `≤`, `=`, `≥`, `>`), and a live glowing `TRUE / IN-BAND` vs. `FALSE / OUT-OF-BAND` LED indicator.

Deliverables: React + Vite + TypeScript app with smooth 60fps Canvas CRT phosphor glow rendering, interactive rotary knob controls, and synced mathematical equation readout.
```

---

## Prompt 05 — Minimalist Swiss Editorial & Bauhaus Geometry
**Reference Image:** `05_Minimalist_Swiss_Editorial.jpg`

```text
Build a Minimalist Swiss Editorial & Bauhaus Geometry interactive math web sandbox in React + TypeScript + SVG for "1.2 Equalities, Inequalities, Arithmetic Operations, and Absolute Value".

Visual & UI Spec:
- Theme: Warm off-white paper (#F8F7F4), crisp jet-black (#111111) typography and hairlines, vermilion red (#E11D48) for absolute value calipers/exclusions, cobalt blue (#2563EB) for solution intervals.
- Top Modular Grid: 4 clean typographic cards representing Equality (`=`), Inequality (`<, ≤, >, ≥`), Arithmetic (`+, −, ×, ÷`), and Absolute Value (`|x|`), showing live symbolic state and truth value.
- Center Precision Number Line (SVG):
  - Crisp hairline ticks, bold cobalt blue interval bar with exact hollow (open) and solid (closed) endpoint markers.
  - Vermilion geometric distance calipers above the line measuring `|x - a|` and radius `r`.
  - Smoothly animated transitions when applying arithmetic operations or toggling strict/inclusive bounds.
- Bottom Control Bar: Tactile minimal pill buttons for operations (`+1`, `−1`, `×2`, `×(−1)`, `|·|`), hairline sliders for `a`, `r`, `x`, and a "Step History" breadcrumb.

Deliverables: React + Vite + TypeScript app using crisp vector SVG, Swiss grid layout, zero visual clutter, and full keyboard accessibility.
```

---

## Prompt 06 — Isometric 3D Distance Pillars (Three.js / WebGL)
**Reference Image:** `06_Isometric_3D_Distance_Blocks.jpg`

```text
Build an interactive 3D WebGL math sandbox in React + TypeScript + Three.js (@react-three/fiber or vanilla Three.js) for "1.2 Equalities, Inequalities, Arithmetic Operations, and Absolute Value", featuring Isometric 3D Distance Pillars.

Visual & UI Spec:
- Theme: Dark indigo-violet (#0F0E1A) 3D viewport with an isometric floor grid and glassmorphic floating HUD cards.
- 3D Scene:
  - Along a 3D x-axis (`-8` to `8`), discrete/sampled 3D translucent pillars represent `f(x) = k(x - a) + b` — positive pillars rise upward in cyan, negative pillars extend downward in coral-red.
  - Translucent `y = 0` "Mirror Plane": Toggling `|·|` smoothly animates all downward coral pillars flipping upward across `y = 0` into glowing gold pillars.
  - Translucent horizontal "Threshold Laser Plane" at `y = r`: Highlights pillars that satisfy `<`, `≤`, `=`, `≥`, or `>` against `r`, dimming non-matching pillars.
  - OrbitControls with an Isometric Reset button.
- Floating Glassmorphic HUD:
  - Arithmetic operation buttons (`+`, `−`, `×`, `÷`, `×(-1)`), inequality operator selector (`<`, `≤`, `=`, `≥`, `>`), sliders for `a`, `r`, `k`, and live interval summary.

Deliverables: React + Vite + Three.js app with smooth 60fps pillar height/flip animations, raycast hover tooltips showing `(x, f(x), |f(x)|, True/False)`, and responsive HUD.
```

---

## Prompt 07 — Split Algebraic Stepper + Live Number Line
**Reference Image:** `07_Split_Algebra_Step_Animator.jpg`

```text
Build an interactive Split-Pane Algebraic Stepper & Live Number Line web sandbox in React + TypeScript + SVG/Canvas for "1.2 Equalities, Inequalities, Arithmetic Operations, and Absolute Value".

Visual & UI Spec:
- Theme: Dark-slate developer/math IDE (#11151C) with clean split-pane layout, emerald/cyan for valid steps, and glowing amber (#F59E0B) for sign-flip alerts.
- Left Pane ("Step-by-Step Transformation"):
  - Displays an interactive sequence of algebraic steps (e.g., `-2|x - 1| + 4 > -2` → `-2|x - 1| > -6` → `|x - 1| < 3` → `-2 < x < 4`).
  - Whenever an arithmetic operation multiplies or divides by a negative number, animate a glowing amber 180° flip icon on the inequality operator (`>` ↔ `<`, `≥` ↔ `≤`) with a brief explanation badge.
  - Users can either step through presets OR apply their own `+`, `−`, `×`, `÷`, `|·|` operations step-by-step.
- Right Pane ("Live Number Line"):
  - Synced number line showing how the solution interval and distance bracket `|x - a|` update at each step, with hollow/solid endpoints.
- Bottom Transport Bar: Step Back, Play/Pause Auto-Step, Step Forward, and custom operation buttons.

Deliverables: React + Vite + TypeScript app with a clean symbolic step engine for linear & absolute-value equalities/inequalities, animated operator-flip transitions, and unit tests for the algebraic solver.
```

---

## Prompt 08 — Zoomable Number Line Microscope (ε-Neighborhood Lens)
**Reference Image:** `08_Number_Line_Zoom_Microscope.jpg`

```text
Build a precision Zoomable Number Line Microscope web sandbox in React + TypeScript + HTML5 Canvas for "1.2 Equalities, Inequalities, Arithmetic Operations, and Absolute Value".

Visual & UI Spec:
- Theme: Midnight-blue technical UI (#09131F) with precision ruler ticks, sub-ticks, and optical lens highlights.
- Main Canvas:
  - Continuous number line with smooth mouse-wheel / slider zoom from `1x` up to `1000x`, dynamically subdividing ticks (1 → 0.1 → 0.01 → 0.001).
  - Central circular "Optical Microscope Lens" centered on `x = a`, magnifying the ε-neighborhood `|x - a| < ε` (or `≤`, `>`, `≥`, `=`).
  - Inside the lens, clearly render open `(` `)` vs. closed `[` `]` boundary markers, draggable test point `x`, and a live distance vector `|x - a|`.
  - Arithmetic operations (`+`, `−`, `×`, `÷`) smoothly slide and stretch the ruler ticks relative to `0`.
- Top HUD: Real-time high-precision readouts for `x`, `a`, `ε`, `|x - a|`, zoom level (`10.0x`), and `|x - a| < ε : TRUE/FALSE` badge.

Deliverables: React + Vite + TypeScript app with adaptive tick-subdivision algorithm (no overlapping labels at any zoom), smooth optical lens clip/magnification rendering, and precision decimal formatting.
```

---

## Prompt 09 — Node-Based Math Pipeline (Simulink-Style Flowgraph)
**Reference Image:** `09_Node_Based_Math_Flowchart.jpg`

```text
Build an interactive Node-Based Math Pipeline web sandbox in React + TypeScript + SVG/Canvas (or React Flow) for "1.2 Equalities, Inequalities, Arithmetic Operations, and Absolute Value".

Visual & UI Spec:
- Theme: Dark charcoal dot-grid canvas (#16181D), color-coded node headers, and glowing cubic-bezier wires with animated data pulses.
- Left-to-Right Interactive Pipeline:
  1. `INPUT x` node with a draggable numeric slider (e.g. `x = -3.5`).
  2. Draggable/editable Arithmetic nodes (`× k`, `+ b`, `− c`, `÷ k`) that users can reorder, add, or bypass.
  3. `ABS VALUE |·|` node showing the input/output transformation (e.g. `-8 → 8`) and a mini `y = |u|` sparkline.
  4. `COMPARATOR` node (`=`, `<`, `≤`, `>`, `≥` threshold `r`) outputting a glowing green `TRUE` or coral `FALSE` signal.
  5. `LIVE NUMBER LINE` sink node automatically solving and highlighting the valid `x` interval for the entire wired pipeline, plus plotting the current `x` slider dot.
- Edge Labels: Every wire displays the live intermediate value passing through it with animated directional pulses.

Deliverables: React + Vite + TypeScript app with draggable nodes, live DAG expression evaluator, automatic interval solver for the composed affine + abs pipeline, and preset templates.
```

---

## Prompt 10 — Gamified Target-Zone Puzzle Sandbox
**Reference Image:** `10_Gamified_Target_Zone_Puzzle.jpg`

```text
Build a Gamified Target-Zone Puzzle & Free-Play web sandbox in React + TypeScript + HTML5 Canvas/SVG for "1.2 Equalities, Inequalities, Arithmetic Operations, and Absolute Value".

Visual & UI Spec:
- Theme: Vibrant high-contrast dark educational UI (#121324) with glowing emerald (#10B981) target zones, cyan (#22D3EE) player orb, and coral (#FB7185) hazards/out-of-bounds.
- Dual Mode Toggle: `Challenge Mode` (structured levels) and `Sandbox Free-Play` (custom target intervals & operations).
- Center Track:
  - Glowing horizontal number line (`-10` to `10`) with a highlighted Target Inequality Zone (e.g. `-2 ≤ x ≤ 4` / `|x - 1| ≤ 3`) and a bouncing/gliding orb at the current value.
- Bottom Interactive Action Cards:
  - Tactile cards for arithmetic & absolute value moves: `+ 3`, `− 2`, `× (−1) [Flip!]`, `÷ 2`, `|x| [Mirror!]`.
  - Clicking a card animates the orb along the number line (translating for `+/-`, scaling for `×/÷`, reflecting across `0` for `×(-1)` or `|x|`), updates the live expression history, and increments the step counter.
- Level System: 8–10 progressive levels covering equality targets, open vs. closed boundaries, negative-multiplication flips, and absolute-value traps, with confetti/glow feedback on solve and Undo/Reset buttons.

Deliverables: React + Vite + TypeScript app with smooth 60fps orb trajectory animations, 8+ curated puzzle levels + Free-Play mode, and clear visual feedback for boundary inclusion (`<` vs `≤`).
```
