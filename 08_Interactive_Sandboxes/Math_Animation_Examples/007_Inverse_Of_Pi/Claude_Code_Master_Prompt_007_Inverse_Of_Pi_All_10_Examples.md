# Claude Code Master Prompt — #007 Inverse of $\pi$ ($\frac{1}{\pi}$) 10-Example Interactive Sandbox

**Constant:** `#007` — Inverse of $\pi$ ($\frac{1}{\pi} \approx 0.31830988618379...$)

```text
Build a single, unified, high-craft interactive web animation sandbox (`Mathematic_World_C007_Inverse_Of_Pi_Master_Explorer_RevA.html` or a modular Next.js/React+Canvas module for the Live Sandbox Runner) containing **all 10 interactive Inverse of Pi (`1/π ≈ 0.31830988618379`) examples** in one seamless multi-example explorer.

1. Architecture & Navigation:
   - Top Example Switcher Bar (10 clickable pills/tabs `01`–`10` + keyboard `1`–`0` / `←` `→` shortcuts):
     - **01 — Unit-Circumference Wheel (`d = 1/π`)**: Wheel with circumference `C = 1.0` rolling from `0` to `1` on the number line, highlighting its exact diameter caliper `d = 1/π ≈ 0.31831` in amber gold.
     - **02 — Buffon's Needle Direct `1/π` Probability (`L = d/2`)**: Interactive needle drop (`+10, +100, Auto`) where `L = d/2` makes crossing probability `P = 2L/(πd) = 1/π` directly without division!
     - **03 — Ramanujan's `1/π` Series (8 Digits Per Term!)**: Interactive term explorer for `(2√2/9801) Σ (4n)!(1103 + 26390n) / ((n!)⁴ 396^(4n))` showing digit-by-digit precision explosion at `n = 0, 1, 2, 3`.
     - **04 — ECE Half-Wave Rectifier DC Average (`V_avg = V_peak / π`)**: Neon oscilloscope plotting `V_peak · max(0, sin(ωt))` (phosphor green) with shaded area and horizontal DC average line `V_avg = V_peak / π ≈ 0.3183·V_peak`.
     - **05 — Swiss Editorial: Viète & Wallis Product for `1/π`**: Minimalist bar/product convergence view of `2/π` and `1/π` as `N = 1..50` factors accumulate.
     - **06 — Isometric 3D Unit-Circumference Cylinder (`r = 1/(2π)`)**: 3D cylinder of circumference `C = 1` and height `h` showing `d = 1/π` and volume `V = h/(4π)`.
     - **07 — Chudnovsky vs. Ramanujan Convergence Inspector**: Split-view logarithmic error plot (`-log₁₀|error|`) comparing slow `O(1/N)` series against exponential `8–14 digits/term` formulas.
     - **08 — Zoomable `1/π` Digit Microscope**: Log-zoom (`1x–100,000x`) precision number line centered on `1/π = 0.318309886...` with nested brackets (`[0.31, 0.32] → [0.318, 0.319]`) and reciprocal rational markers (`7/22, 106/333, 113/355`).
     - **09 — Buffon's Noodle & `L/d` Ratio Explorer**: Vary needle/noodle length ratio `L/d` (`0.1–1.0`) and observe crossing probability scaling linearly as `(2/π)(L/d)`, locking `1/π` at `L/d = 0.5`.
     - **10 — Gamified `1/π` Approximation Race Arena**: 3 live error-bar tracks (`Buffon L=d/2`, `Wallis Product`, `Ramanujan Series`) racing toward `1/π = 0.318309886` with `+1 Step`, `+5 Steps`, `Boost`, and "Digits Locked" badges.

2. Shared Transport, Theme & Creative Semantic Color System:
   - Unified transport bar: `Play / Pause`, `Step`, `Reset`, `Speed (0.25x / 0.5x / 1x / 2x)`, and Palette Switcher (`3B1B Luminous`, `ECE Phosphor`, `Swiss Light`).
   - Semantic colors across all 10 examples:
     - Reference / Unit Circumference / Target `1/π` line: Soft White (`#F8FAFC` dark / `#0F172A` light)
     - Crossing Needles / Valid DC Area / Positive Terms: Electric Cyan (`#22D3EE`) → Emerald (`#10B981`)
     - Non-Crossing Needles / Error `|est - 1/π|`: Warm Coral (`#FB7185`)
     - Diameter `d = 1/π` / `V_avg = V_p/π` / Ramanujan Lock: Amber Gold (`#F59E0B`)
     - Wallis Factors / Cylinder / Error Curve: Violet (`#A78BFA`)
   - Compact auto-updating color legend pill bar in the canvas corner.

3. Mandatory Live Telemetry (`wb.report`) for ALL 10 Examples:
   - Every single example (`01` through `10`) MUST call `window.wb?.report?.({ params, equations, steps })` on mount, on mode switch, on every user input, and throttled (~15–20 Hz) during animation:
     - `params`: Active example ID/title, `N`, `L/d`, `V_peak`, current `1/π` estimate, error `|est - 1/π|`.
     - `equations`: Symbolic formula(s) + live substituted numerical calculation for the active example.
     - `steps`: Clear 3–5 step calculation breakdown for the active example's current state.
   - Guard safely (`if (typeof window !== "undefined" && window.wb?.report)`) so it runs inside the Workbench Live Sandbox Runner and standalone with zero external CDNs.

4. Verification:
   - Verify all 10 examples animate smoothly at 60fps, all 10 emit non-empty `{ params, equations, steps }`, and run `npm run lint`, `npm run typecheck`, and `npm run build` (if integrated into Next.js).
```
