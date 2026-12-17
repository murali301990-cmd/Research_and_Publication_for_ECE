---
name: interactive-sandbox-gen
description: Build standalone HTML/SVG labs (circuit labs, scope viewers, IEEE calculators, and the Mathematic World animated lessons). Saves into the project's 09_Interactive_Sandboxes/ and follows the standard below.
---
# Interactive Sandbox Standard (verified 2026-12-17)

## Where
- Mathematic World: `Projects/Mathematic_World/09_Interactive_Sandboxes/Mathematic_World_<Chapter>_<Lesson>_<Topic>_RevA.html`. One file per lesson or example (redirect files are allowed only as deep links into a lab).
- EE projects: `Projects/<Project>/09_Interactive_Sandboxes/<PREFIX>_<Topic>_v1.html` (`OSC_`, `IEEE_`, `SIM_`).

## Every sandbox must have
1. **Self-contained and offline**: inline CSS/JS/SVG; libraries only from `vendor/` (KaTeX `vendor/katex` + `vendor/mw-math.js`, Plotly `vendor/plotly/plotly.min.js`). No CDN links.
2. **Semantic colours, no hex in draw code**: load `<script src="vendor/wb-colors.js"></script>` in `<head>` (generated from the Workbench's `src/lib/animation-colors.ts`; refresh with `npm run colors:sync`). CSS uses `var(--wb-bg|panel|panel2|line|text|muted|accent|onAccent)` and `var(--wb-<role>)`; draw loops use `WB.c(role[,alpha])`, `WB.mix(a,b,t)` for morphs, `WB.grad`/`WB.glow` (canvas) or `WB.svgDefs()` + `url(#wb-g-<role>)`/`url(#wb-glow-<role>)` (SVG). Roles: `anchor` reference, `positive` valid (cyan→mint), `negative` excluded (coral, draw it dashed with `WB.dash('negative')`), `magnitude` |x|/distance (amber→gold), `opAdd` add/subtract, `opScale` multiply/divide, `opFlip` sign flip (magenta 180° arc), `equality` (pulsing halo, `WB.pulse`), ECE `signalIn` / `signalRect` / `threshold`. Call `WB.legend(stageEl)` once and `WB.use([...roles])` per step/mode so the legend pills show only the active roles. Presets: 3B1B Luminous (default), ECE Phosphor, Swiss High-Contrast — chosen in the Live Sandbox Runner.
3. **Interactive**: sliders or draggable inputs that change the numbers live.
4. **Playback controls**: Prev / Play / Next, `■ Stop` (freeze) and speed buttons 0.1x, 0.25x, 0.5x, 1x, 2x that also scale the hold between steps; scrub bar for step-based lessons.
5. **Step-by-step calculation** (`id="calc"`): numbered lines, with matching numbered badges or arrows in the picture showing exactly what changes.
6. **Full derivation** (`id="der"`): every equation line by line, no skipped steps.
7. **Equations typeset with KaTeX**: write `$...$` / `$$...$$` and call `mwMath(el)`; for plain Unicode text call `mwTypeset(el)`. SVG text stays Unicode. If the page has a global `svg{...}` rule, add the `.katex svg` override.
8. **Console clean** and no NaN/undefined in any step at t = 0, .3, .6, 1.
9. **Live telemetry for the Live Sandbox Runner** — every problem, example and mode reports, on load, on every input change and on animation ticks (the bridge drops repeats and sends ≤ 15/s, so call it every frame):
   ```js
   function report(){
     if (!window.wb?.report) return;            // opened on its own: do nothing
     wb.report({
       title: 'Lesson 1.2 · 4. Absolute value',
       params: { c: P.c, d: P.d, 'probe x': P.q, '|x − c|': Math.abs(P.q - P.c) },   // all inputs + computed values
       equations: ['|x-c|\\le d \\iff c-d\\le x\\le c+d', `|${P.q}-${P.c}|=${Math.abs(P.q-P.c)}`], // symbolic + substituted (KaTeX)
       steps: calcLines,                         // the same lines as #calc, inline $…$ math
       derivation: derLines,                     // the same lines as #der
     });
   }
   ```
   Mark the calc/derivation panel `<div class="info" data-wb-panel>`: inside the runner it is hidden and shown in the runner's left-hand telemetry panel instead.
   `npm run check:telemetry` (Workbench) fails on any HTML sandbox without a guarded `wb.report` carrying `params`, `equations` and `steps` (and `derivation` + `data-wb-panel` when it has `#der`).

## Register every new sandbox (same task, do not ask)
- `00_Project_Management/register_lesson.py` (Workbench TOC, with `match` pattern), the project TOC markdown, Hub card, Unified Dashboard entry.
- Flash-card deck + PDF in `08_Study_and_Important_Notes/Flashcards/`.
- Run `Projects/Mathematic_World/00_Project_Management/check_sandbox_standard.py` and fix anything marked missing.

## Known legacy gaps (not yet converted)
Modules 01-07 labs, Hub, Unified Dashboard and Handbook Index are dark-themed, lack Stop/speed/KaTeX, and four load Tailwind/React/Babel from CDNs.
- Chapter 1 is ONE file: after creating a lesson sandbox, add one line to EMBEDS in Projects/Mathematic_World/00_Project_Management/build_ch1_single.py and run it; point the lesson's TOC match at ch1_arithmetic_algebra_lab.
