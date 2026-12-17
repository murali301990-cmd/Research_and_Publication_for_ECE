# Claude Code Master Prompt — Complete 10-Example 3D Shapes (Surface Area & Volume) Interactive Sandbox

```text
Build a single, unified, high-craft 3D interactive web animation sandbox (`Mathematic_World_Ch2_3D_Shapes_SA_Volume_Master_Explorer_RevA.html` or a modular Next.js/React+Three.js/Canvas module for the Live Sandbox Runner) containing **all 10 3D Shapes (Surface Area & Volume)** in one seamless multi-shape explorer.

1. Architecture & Navigation:
   - Top Shape Switcher Bar (10 clickable pills/tabs `01`–`10` + keyboard `1`–`0` / `←` `→` shortcuts):
     - **01 — Cube**: Side `a` slider; `SA = 6a²`, `V = a³`. Animate 6-face net unfolding + unit-cube volume filling.
     - **02 — Cuboid**: Sliders `l, b, h`; `TSA = 2(lb + bh + hl)`, `LSA = 2h(l + b)`, `V = l·b·h` (explicitly distinguish Lateral Surface Area `2h(l+b)` from Volume `l·b·h`).
     - **03 — Cone**: Sliders `r, h` (auto-computing slant height `l = √(r² + h²)`); `SA = πr(r + l)`, `V = ⅓πr²h` (with 3-cone-to-1-cylinder volume comparison toggle).
     - **04 — Cylinder**: Sliders `r, h`; `SA = 2πr(r + h)`, `V = πr²h`. Animate curved surface unrolling into a `2πr × h` rectangle.
     - **05 — Sphere**: Slider `r`; `SA = 4πr²`, `V = (4/3)πr³`. Animate latitude/longitude peel & cross-section disk slices.
     - **06 — Hemisphere**: Slider `r`; `CSA = 2πr²`, `TSA = 3πr²` (highlighting the flat circular base `πr²`), `V = (2/3)πr³`.
     - **07 — Square Pyramid**: Sliders `s` (base side), `h` (auto-computing slant `l = √((s/2)² + h²)`); `SA = s² + 2sl`, `V = ⅓s²h` (3-pyramid-to-1-prism visual).
     - **08 — Hexagonal Prism**: Sliders `s` (base side), `h`; `SA = 6sh + 3√3·s²`, `V = ((3√3)/2)s²h`.
     - **09 — Triangular Prism**: Sliders `b` (base), `h_tri` (triangle height), `l` (prism length), auto-computing sides `s₁, s₂, s₃`; `SA = b·h_tri + (s₁ + s₂ + s₃)·l`, `V = ½·b·h_tri·l`.
     - **10 — Hexagonal Pyramid**: Sliders `a` (apothem), `b` (base side), `h` (height), auto-computing slant `s = √(a² + h²)`; `SA = 3ab + 3bs`, `V = abh`.

2. Interactive 3D & Animation Modes (Shared Across All 10 Shapes):
   - Smooth 3D orbit/drag rotation (Three.js or custom 3D projection Canvas with depth-sorted faces).
   - 3 Interactive View Modes per shape:
     1. **Solid & Wireframe**: Inspect dimensions (`r, h, l, a, s`) with glowing dimension callout lines.
     2. **Unfold Net (Surface Area)**: Smoothly animate `unfold ∈ [0, 1]` flattening the 3D faces into a 2D net so every term of the Surface Area formula is visibly accounted for.
     3. **Fill / Slice (Volume)**: Smoothly animate `fill ∈ [0, 1]` rising liquid/cross-section layers from base to height to visualize `V = ∫ A(z) dz`.
   - Unified transport bar: `Play / Pause`, `Step`, `Reset`, `Speed (0.25x / 0.5x / 1x / 2x)`, and Palette Switcher (`3B1B Luminous`, `ECE Phosphor`, `Swiss Light`).

3. Creative Semantic Color System:
   - Base Face(s) & Reference Edges: Soft White (`#F8FAFC` dark / `#0F172A` light)
   - Lateral / Curved Surface Area Faces: Electric Cyan (`#22D3EE`)
   - Internal Volume Fill & Cross-Section: Emerald Mint (`#10B981`)
   - Slant Height `l` / Radius `r` / Active Height `h` Callouts: Amber Gold (`#F59E0B`)
   - Unfolded Net Outline / Apex / Auxiliary Guides: Violet (`#A78BFA`)
   - Compact auto-updating color legend pill bar in the canvas corner.

4. Mandatory Live Telemetry (`wb.report`) for ALL 10 Shapes:
   - Every single shape (`01` through `10`) MUST call `window.wb?.report?.({ params, equations, steps })` on mount, on shape/mode switch, on every slider drag, and throttled (~15–20 Hz) during animation:
     - `params`: Active shape name, all dimension sliders (`a, b, l, h, r, s`), derived slant height, Surface Area, Volume, `unfold %`, and `fill %`.
     - `equations`: Exact symbolic SA & Volume formulas + live substituted numerical calculations.
     - `steps`: Clear 3–5 step SA + Volume calculation breakdown for the active shape.
   - Guard safely (`if (typeof window !== "undefined" && window.wb?.report)`) so it runs inside the Workbench Live Sandbox Runner and standalone with zero external CDNs.

5. Verification:
   - Verify all 10 shapes render & unfold/fill smoothly at 60fps, all 10 emit non-empty `{ params, equations, steps }`, and run `npm run lint`, `npm run typecheck`, and `npm run build` (if integrated into Next.js).
```
