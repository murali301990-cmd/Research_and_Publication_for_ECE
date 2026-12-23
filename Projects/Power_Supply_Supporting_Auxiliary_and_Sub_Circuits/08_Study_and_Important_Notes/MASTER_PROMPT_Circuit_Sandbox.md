# Universal Master Prompt — Interactive Circuit Study & Auto-Updating Dashboard

> **How to Use:** Provide **any circuit name, schematic description, or reference image** as `[INPUT: CIRCUIT IMAGE / SCHEMATIC / CIRCUIT NAME]`. The generator will build a single-file, zero-dependency interactive HTML sandbox with auto-updating workbench telemetry (`wb.report`), color-coded `A → B` flow path mapping, live step-by-step equations, interview points, and related topics.

```text
Build a single-file, zero-dependency interactive HTML/CSS/SVG/JS circuit study sandbox for: [INPUT: CIRCUIT IMAGE / SCHEMATIC / CIRCUIT NAME].

0. EXACT CHAPTER NAMING & WORKBENCH DROPDOWN RULE (MANDATORY):
- Set the HTML `<title>` strictly to the exact numbered chapter name (no extra suffixes like `— Multi-Channel Analysis` or `— Flyback Lab`):
  `<title><N>. <Exact Circuit Name></title>`
  Examples:
  - `1. RC Snubber (Resistor-Capacitor)`
  - `2. RCD Snubber / RCD Clamp (Resistor-Capacitor-Diode)`
  - `3. C-Snubber (High-Frequency Film / Ceramic Decoupling)`
  - `4. Non-Dissipative / Lossless LC Snubber`
  - `5. Energy-Recovery LCD Snubber`
  - `6. Active Clamp Circuit (Auxiliary MOSFET + Clamp Capacitor)`
  - `7. Two-Switch Forward Primary Clamp (Dual Reset Diodes)`
  - `8. Tertiary Reset Winding Clamp`
  - `9. TVS Diode Clamp (Unidirectional / Bidirectional)`
- Include that exact same string as `title` inside `window.wb?.report({ title, params, equations, steps })` so the Workbench Live Sandbox Runner dropdown (sorted numerically by leading number) and the left Math Panel header always display the clean numbered chapter name instead of raw `.html` filenames.

1. AUTO-UPDATING WORKBENCH DASHBOARD (LEFT MATH PANEL — 4 COLOR-CODED & FLOW-MAPPED ZONES):
- Do NOT render "Parameters", "Equations", "Step-by-Step", "Interview Points", "telemetry active" badges, or long text blocks inside the right-hand sandbox HTML viewport.
- Auto-Update Dashboard Engine: Stream live telemetry continuously to the host workbench's Left Math Panel via `window.wb?.report({ params, equations, steps })` on initial load, on every slider/preset/fault/probe change, AND throttled (~12 Hz) during live animation playback and cursor scrubbing so the Left Panel stays locked in sync with the moving waveform pointer.
- Format the Left Panel into four structured, narrow-sidebar-safe zones:

  - **ZONE 1 — `params` (Directional `A → B` Current Path, Color Badge & Channel Mapping):**
    - Every key in `params` must clearly identify the **color-coded current/voltage path (`Node A → Node B`)** and **mapped Scope Channel (`CH1`–`CH4`)** using compact arrow labels so students immediately see which color flows where on the schematic and scope:
      - Circuit Inputs & Ratings (e.g., `"Vin (+DC → GND)"`, `"Llk (+DC → Lpri)"`, `"Rclamp (+DC → Clamp)"`, `"Cclamp (+DC → Clamp)"`)
      - Color-Coded Branch Flows & Scope Channels (use colored dot indicators `🔵 Cyan`, `🟡 Amber`, `🔴 Coral`, `🟢 Emerald` + `From → To` path + `CH#`):
        - Example: `"🔵 I_pri (+DC → Q1→GND)"`: `"2.40 A"`
        - Example: `"🟡 I_clamp [CH3] (Drain → Dclamp→C)"`: `"2.40 A"`
        - Example: `"🟠 I_bleed (C_top → Rclamp→C_bot)"`: `"6.1 mA"`
        - Example: `"🟢 I_sec (Sec+ → Dsec→Cout)"`: `"4.80 A"`
        - Example: `"🔴 V_DS [CH1] (Drain → GND)"`: `"606 V"`
        - Example: `"🔵 V_GS [CH2] (Gate → GND)"`: `"10.0 V"`
        - Example: `"🟢 V_clamp [CH4] (+DC → Clamp)"`: `"286 V"`
      - Live Cursor & Loss Metrics (e.g., `"@ Cursor t"`, `"CH1 V_DS(t)"`, `"CH3 I_clamp(t)"`, `"P_clamp (Rclamp)"`, `"t_reset (Llk→C)"`).

  - **ZONE 2 — `equations` (Governing Equations + Live Step-by-Step Substituted Math):**
    - Array of clean, SINGLE-LINE LaTeX strings alternating each **Governing Symbolic Formula** with its **Live Numerical Step-by-Step Calculation** directly underneath (strictly ONE compact formula/line per item so equations never overflow or clip horizontally in the narrow left sidebar):
      1. Symbolic Formula 1 (e.g., `"E_{lk} = \\frac{1}{2} L_{lk} I_{pk}^2"`)
      2. Live Substituted Math 1 (`"\\Rightarrow E_{lk} = 0.5 \\times 3.5\\,\\mu\\text{H} \\times (2.40\\,\\text{A})^2 = 10.08\\,\\mu\\text{J}"`)
      3. Symbolic Formula 2 (`"V_{DS,max} = V_{in} + V_{clamp}"`)
      4. Live Substituted Math 2 (`"\\Rightarrow V_{DS,max} = 320\\,\\text{V} + 286\\,\\text{V} = 606\\,\\text{V}"`)
      5. Symbolic Formula 3 & Live Substituted Math 3 (power dissipation, ripple, damping factor `Q`, or cutoff frequency with live numbers).

  - **ZONE 3 — `steps` Part A (Topic-Specific Interview Key Points — `• Interview:` Bullets):**
    - Provide 4–5 concise, high-impact interview bullets tailored specifically to `[INPUT: CIRCUIT IMAGE / SCHEMATIC / CIRCUIT NAME]`:
      - `• Interview (Core Purpose):` Physical problem solved (e.g., clamping leakage energy, damping parasitic LC ringing, limiting `di/dt` or `dv/dt`).
      - `• Interview (Component Sizing & Trade-Offs):` Practical design equations and trade-offs (e.g., voltage stress vs. power dissipation vs. reset time).
      - `• Interview (Waveform & Probe Diagnostics):` How to diagnose under-damping, saturation, or open/short component faults directly on `CH1`–`CH4`.
      - `• Interview (PCB Layout & Component Selection):` Loop inductance minimization, Kelvin sensing, and capacitor/diode selection rules.

  - **ZONE 4 — `steps` Part B (Related Topics & Connected Topologies — `• Related:` Bullets):**
    - Append 2–3 bullets at the bottom listing related topologies and foundational concepts to study next:
      - `• Related Topologies:` Neighboring circuits in the same family (e.g., RC Snubber, RCD Clamp, Lossless LC Snubber, Energy-Recovery LCD Snubber, Active Clamp, TVS Zener Clamp).
      - `• Related Concepts:` Underlying physics & laws (e.g., KCL/KVL, Parasitic Loop Inductance, Transformer Leakage & Reflected Voltage, MOSFET SOA & Avalanche).

- Expose `window.resetSim` and `window.setPaused` hooks so the host workbench's top toolbar Pause and Reset buttons control both the circuit particle flow and the oscilloscope sweep pointer simultaneously.

2. MAIN VIEWPORT LAYOUT (2-COLUMN SIDE-BY-SIDE: LEFT = CIRCUIT + I/P + O/P | RIGHT = DIGITAL OSC):
- Flux-inspired dark EDA theme (`#0b0f17` deep obsidian grid canvas, `#131a26` elevated panels, `#1e293b` crisp hairlines, `#38bdf8` cyan net highlights, high-contrast tabular numbers).
- Responsive Full-Viewport Sizing: Use `html, body { width: 100%; height: 100%; margin: 0; overflow: hidden; }` with a **2-Column Side-by-Side CSS Grid (`grid-template-columns: 1fr 1fr; height: 100vh`)** and `ResizeObserver` so both columns scale cleanly in normal view and in fullscreen without clipping or overlapping.
- LEFT COLUMN (50% Width, 100% Height — Vertical 3-Part Stack):
  1. **Top (~52% Height): Interactive Circuit Schematic & Probing** (faithful to any provided reference image/schematic topology)
  2. **Middle (~28% Height): `I/P — INPUTS & FLOW CONTROLS` Card** (directly below the circuit schematic)
  3. **Bottom (~20% Height): `O/P — LIVE OUTPUTS & TARGET CHECKS` Card** (directly below `I/P`)
- RIGHT COLUMN (50% Width, 100% Height — Full-Height Oscilloscope):
  - **100% Height: `4-CHANNEL DIGITAL OSCILLOSCOPE` + `.osc-toolbar` + 4 Stacked Synchronized Waveform Tracks + Cursor Measurement Strip**
- VIEW MODE TOGGLES (NON-OVERLAPPING INLINE HEADER BUTTONS — NO FLOATING OVERLAYS):
  1. **Default Workspace View (`mode = 'default'`):** Shows Left Column (Circuit + `I/P` + `O/P`) alongside Right Column (`Digital OSC`).
  2. **Full-Screen Split Mode (`mode = 'split'` — triggered by `⛶ Expand Circuit` in Left Column header):** Suppresses any host/overlay telemetry banners and requests fullscreen (`document.documentElement.requestFullscreen?.().catch(()=>{})`) while keeping the **2-Column Side-by-Side layout (`100vw × 100vh`)** active (Left Side = Circuit + `I/P` + `O/P`, Right Side = Digital OSC + `.osc-toolbar`). Button text toggles to `✕ Exit Fullscreen` (`Esc` also exits).
  3. **Full Oscilloscope Mode (`mode = 'scope'` — triggered by `⛶ Expand Scope` in Digital OSC header):** Hides the Left Column (`display: none`) so **Right Column (`Digital OSC` + `.osc-toolbar`) expands to `100%` width and `100%` height**; button toggles to `✕ Exit Scope` (`Esc` restores the 2-column layout).

3. HIGH-VISIBILITY CURRENT FLOW POINTERS & SYNCHRONIZED MOVEMENT (MANDATORY UPGRADE):
- **Never render tiny, dim, or unlabeled dots for current flow.** Every active current carrier on the SVG schematic must be rendered as a **High-Visibility Layered Pointer Group (`<g class="flow-pointer">`)**:
  1. **Outer Radial Glow Halo:** `<circle r="11">` filled with the branch color at `0.28` opacity (or SVG `<filter>` drop-shadow glow) so the pointer stands out unmistakably against dark backgrounds and wire junctions.
  2. **Bright High-Contrast Core + White Center Specular Dot:** `<circle r="5.5">` in vivid branch color (`#38bdf8` Cyan, `#facc15` Amber, `#f87171` Coral, `#34d399` Emerald) with a crisp `<circle r="2" fill="#ffffff">` core and `1.5px` dark outline (`#0b0f17`) so it never blends into component lines.
  3. **Directional Arrowhead / Chevron (`▶`):** Rotate the pointer `<g>` along the local wire tangent angle (`atan2(dy, dx)`) and include a sharp forward-pointing chevron (`M -3,-4 L 5,0 L -3,4`) indicating exact travel direction (`flowSign = +1` for Conventional `+ → -`, flipped `180°` when `Electron (- → +)` mode is toggled).
  4. **Floating Live Current Value Pill on Lead Pointer:** Attach a compact, high-contrast dark badge (`#0f172a` fill, `1.5px` branch-colored border, bold `11px` monospace text, e.g., `I_SCR = 45.0 A`) offset `14px` perpendicular to the wire on the lead pointer of every active branch so the live current magnitude travels smoothly along the path.
  5. **Static Flow Guide Chevrons:** Render subtle dashed/translucent directional chevrons along each wire segment (`opacity: 0.35`) so the full path from `Node A → Node B` is readable even when paused or at low speed.
- **Synchronized Oscilloscope Sweep Cursor & Channel Pointers:**
  - Advance a single shared `phase` variable inside `requestAnimationFrame` scaled by `flowSpeedMultiplier` (`0.25x`–`2x`), synchronized with a glowing vertical sweep beam and bright per-channel tracking rings (`r="5"` + outer pulse ring + live value pill) across all 4 oscilloscope tracks.
  - Support interactive click-and-drag cursor scrubbing on the oscilloscope canvas and drag-to-pan when zoomed.

4. LEFT COLUMN DETAILS: FLUX-STYLE SCHEMATIC, PROBES, `I/P` CONTROLS & `O/P` KPIs:
- Top Schematic Header: Circuit title on the left; color-coded branch legend badges showing flow paths (`• 🔵 I1 (A→B)`, `• 🟡 I2 (B→C)`), instantaneous cursor time (`t = ...`), `👁 Net Badges` toggle, and inline `⛶ Expand Circuit` / `✕ Exit Fullscreen` button on the right.
- Interactive Reassignable Scope Probes (`CH1` Coral `#f87171`, `CH2` Cyan `#38bdf8`, `CH3` Amber `#facc15`, `CH4` Emerald `#34d399`): Clickable probe markers + schematic test points (`TP1`–`TP8`) so clicking any probe and test point dynamically reassigns what that channel measures in real time, updating both the waveform and the `params` channel mapping in the Left Panel.
- Middle `I/P — INPUTS & FLOW CONTROLS` Card (Below Circuit): Parameter sliders with live right-aligned values, `FLOW` toggle (`Conv (+→-)` default vs. `Elec (-→+)`), `SPEED` (`0.25x` / `0.5x` / `1x` / `2x`, default `1x`), `PRESETS` pills, and `FAULT` toggles (`Normal`, `Open`, `Short`).
- Bottom `O/P — LIVE OUTPUTS & TARGET CHECKS` Card (Below `I/P`): 4 high-contrast KPI tiles + automated pass/fail design check badges and live operating status pill.

5. RIGHT COLUMN DETAILS: 4-CHANNEL `DIGITAL OSC` WITH `.osc-toolbar` OPERATIONS:
- Use this exact CSS styling for the oscilloscope operational toolbar:
  ```css
  .osc-toolbar {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    gap: 8px;
    background: #12161f;
    padding: 6px 10px;
    border-radius: 6px;
    border: 1px solid #2a3241;
  }
  .osc-btn {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    background: #1e2433;
    color: #cbd5e1;
    border: 1px solid #334155;
    padding: 6px 12px;
    border-radius: 4px;
    font-family: monospace;
    font-size: 12px;
    cursor: pointer;
  }
  .osc-btn.active {
    background: #0f291e;
    color: #10b981;
    border-color: #10b981;
  }
  ```
- Operational `.osc-toolbar` Controls: `RUN / PAUSE` (`.osc-btn.active` when running), `SINGLE`, `TRIG` edge selector, `AUTO`, clickable channel toggles (`CH1`, `CH2`, `CH3`, `CH4`), `H-Zoom - / +` (`0.5x`–`10x` + mouse-wheel zoom), `V-Zoom - / +`, `RESET VIEW`, and inline `⛶ Expand Scope` / `✕ Exit Scope` button.
- 4 Stacked Synchronized Waveform Tracks: Fine graticule, channel markers (`1`–`4`), glowing vertical sweep cursor beam with per-channel tracking rings (`r="5"` + outer pulse ring + live value pill), click/drag cursor scrubbing, drag-to-pan when zoomed, and bottom `@ Cursor` measurement bar.

6. TECHNICAL CONSTRAINTS:
- Single self-contained HTML file with zero external CDNs or third-party libraries; write all circuit solvers, SVG schematic & interactive probe/net routing, `requestAnimationFrame` clock sync, `.osc-toolbar` acquisition/zoom/pan engine, and layout mode controllers in pure vanilla HTML/CSS/JS.
```
