---
description: Compare the simulation results with the locked targets
---
Analyze the provided `02_Simulations_and_Calculations/Verification/metrics_summary.json` (and any attached waveform plots) against `docs/00_System_Specs.md`:
1. Compare measured $V_{out}$, voltage ripple ($\Delta V_{out}\%$), input current THD, Power Factor (PF), and stage efficiency ($\eta\%$) against locked targets in a Pass/Fail markdown table.
2. Diagnose any root causes for failed metrics (e.g., DCM entry at light load, zero-crossing distortion, phase margin droop, or excessive switching loss).
3. Provide exact parameter updates (`Boost.L`, `Ctrl.Kp`, `Ctrl.Ki`, or `SimCtrl.Ts_sim`) to resolve any out-of-spec behavior.
