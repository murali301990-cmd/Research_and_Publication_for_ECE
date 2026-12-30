---
description: Write the script that builds a Simscape model
argument-hint: "[model, e.g. boost PFC power stage]"
---
Read `docs/02_Simscape_Block_Map.md` and `02_Simulations_and_Calculations/Specs_and_Calcs/design_calculations.m`.
Generate a complete, self-contained MATLAB script in `02_Simulations_and_Calculations/Build_Scripts/` to programmatically build the requested Simscape model ($ARGUMENTS):
1. Verify all block paths strictly match the "Use in add_block" column of `docs/02_Simscape_Block_Map.md`.
2. Configure `Solver Configuration` (`UseLocalSolver = 'on'`, `LocalSolverChoice = 'NE_BACKWARD_EULER_ADVANCER'`, `LocalSolverSampleTime = 'SimCtrl.Ts_sim'`).
3. Bind all passive, semiconductor, and sensor parameters to workspace structs (no hardcoded floats).
4. Enable Simscape data logging (`SimscapeLogType = 'all'`, `SimscapeLogName = 'simlog'`).
5. Route all physical (`LConn`/`RConn`) and Simulink (`1`/`2`) ports accurately and call `Simulink.BlockDiagram.arrangeSystem`.
