# Claude Code Project Prompt — Creative Semantic Color System for Math & ECE Animations

```text
Add a unified, high-contrast **Creative Semantic Color System** (`src/lib/animation-colors.ts`) across all math & ECE animation sandboxes and the live dashboard runner so every mathematical role, operation, and truth state is instantly recognizable by color, glow, and motion.

1. Semantic Color Palette (Dark & Light Mode Tokens + Colorblind-Safe Contrast):
   - **Reference / Anchor / Origin (`0`, center `a`, fulcrum, datum)**: Pure Soft White (`#F8FAFC` dark / `#0F172A` light) with subtle crisp tick marks.
   - **Positive Values & Valid Solution Intervals (`>`, `≥`, `TRUE`, In-Band)**: Electric Cyan (`#22D3EE`) → Emerald Mint (`#10B981`) gradient for active solution regions and filled/hollow boundary endpoints.
   - **Negative Values & Excluded / Out-of-Bounds Regions (`FALSE`, violations)**: Warm Coral Rose (`#FB7185`) with subtle dashed or dimmed styling so negative vs. positive polarity is unmistakable.
   - **Absolute Value `|·|` & Distance / Magnitude Calipers**: Luminous Amber Gold (`#F59E0B` → `#FBBF24`) — whenever `|x|` mirrors a negative coral value across `0`, animate the color morphing smoothly from Coral (`#FB7185`) into Gold (`#F59E0B`) to visually reinforce "distance is always non-negative".
   - **Arithmetic Operations (Color-Coded Motion)**:
     - Addition / Subtraction (`+ c`, `− c`): Sky Indigo (`#60A5FA`) sliding translation vectors.
     - Multiplication / Division (`× k`, `÷ k`, `k > 0`): Violet Pulse (`#A78BFA`) scaling/stretching arrows.
     - Negative Multiplication / Sign Flip (`× (-k)`): Neon Magenta (`#E879F9`) 180° reflection arc + Amber Flash on the flipped inequality sign (`<` ↔ `>`).
   - **Equality (`=`) & Exact Intersection Points**: Crisp Lime-Cyan Spark (`#34D399`) with a pulsing halo ring.
   - **ECE / Signal Overlays**: Phosphor Green (`#22C55E`) for raw input `x(t)`, Amber (`#F59E0B`) for rectified `|x(t)|`, Crimson (`#EF4444`) for threshold limits.

2. Creative Visual Representation Features:
   - **Color-Morphing Transitions**: Interpolate RGB/HSL smoothly (`lerpColor`) during animations (e.g., Coral → Gold on `|x|`, Cyan → Coral when a dragged point `x` exits the valid interval).
   - **Compact Color Legend Pill Bar**: Auto-rendered at the bottom/corner of every sandbox canvas showing only the active symbols/colors used in the current problem (hovering a legend pill highlights those elements on the canvas).
   - **Palette Switcher**: Include 3 curated presets in the sandbox toolbar — `3B1B Luminous` (default), `ECE Phosphor` (oscilloscope neon), and `Swiss High-Contrast` (clean light-mode publication) — all sharing the same semantic token keys.

3. Verification:
   - Verify WCAG AA contrast on text/labels over dark and light backgrounds, ensure zero hardcoded hex colors inside animation draw loops (always read from `animation-colors.ts`), and run `npm run lint`, `npm run typecheck`, and `npm run build`.
```
