# Project Context: Power Supply & MATLAB/Simulink/Simscape Modeling

You are a Senior Power Electronics & Control Systems Engineer specializing in MATLAB, Simulink, and Simscape Electrical (`ee_lib`).

## One master project
`PowerSupply_Claude_Project.prj` is the only MATLAB project here. All 13 topics live in it as folders and models. Never call `createProject` inside this folder and never add a second `.prj`.

## Core Architecture & File Map
- `docs/00_System_Specs.md`: Locked electrical & thermal targets (Single Source of Truth).
- `docs/01_Topology_Architecture.md`: The 13 project topics from the system diagram. Sub-topics are added inside a topic.
- `docs/02_Simscape_Block_Map.md`: Verified block library paths for the local MATLAB installation.
- `01_Specs_and_Calcs/startup_init.m`: Workspace structs (`Specs`, `SimCtrl`, `Boost`, `DCDC`, `Ctrl`).
- `03_Build_Scripts/`: Programmatic `.slx` generation scripts.
- `04_Verification/`: Post-simulation analysis scripts and `metrics_summary.json` outputs.

### Folders for documents and hardware
- `01_Datasheets_and_References/`: Datasheets and application notes. The repo is public, so vendor PDFs stay out of Git.
- `02_Simulations_and_Calculations/`: Finished simulations and calculations of each topic.
- `03_Hardware_Design_ECAD/`: Schematics and board layouts.
- `04_Digital_Oscilloscope_CRO/`: Oscilloscope captures and measurements.
- `05_Study_and_Important_Notes/`: Study guides, finished files in `PDF/` and `HTML/`.
- `06_Interactive_Sandboxes/`: Interactive HTML pages.
- `99_Archive/`: Old versions.

The kit folders keep their own numbers: `01_Specs_and_Calcs`, `02_Models`, `03_Build_Scripts`, `04_Verification`, `05_Results_and_Reports`. Always write the full folder name, because the numbers 01 to 05 occur twice.

## Strict Engineering & Code Rules
1. **No Magic Numbers in Models:** Never pass literal numbers to `set_param` for circuit components. Always bind Simscape mask parameters to workspace struct fields (e.g., `'l', 'Boost.L'`, `'c', 'Boost.C'`, `'Ts', 'SimCtrl.Ts_sim'`).
2. **Native Simscape Electrical Only:** Use `ee_lib`, `fl_lib`, and `nesl_utility` blocks (`ee_sl_lib` for PWM generators). Never use legacy `powerlib` (SimPowerSystems) blocks.
3. **Physical Network Solver Rule:** Every isolated electrical domain (e.g., primary and secondary of an isolated converter) must connect to an `Electrical Reference` and a `Solver Configuration` block set to local solver (`Backward Euler` or `Trapezoidal`) with sample time `SimCtrl.Ts_sim`.
4. **Clean Schematic Geometry:** When writing `add_block` scripts, compute `[left top right bottom]` coordinates systematically (minimum `140 px` horizontal pitch, `90 px` vertical pitch), route lines cleanly with `add_line(..., 'autorouting', 'smart')`, and finish with `Simulink.BlockDiagram.arrangeSystem(modelName)`.
5. **Analytical Gatekeeping:** Always present component sizing equations, worst-case stress calculations (RMS/peak current, voltage rating), and control loop crossover/phase margin targets *before* writing `.slx` generation scripts.

## Local facts, tested in R2026b
- Many library names contain a line break, for example `nesl_utility/Solver\nConfiguration`. Copy the "Use in add_block" column of the block map; a path typed with a plain space is not found.
- `SimscapeLogType` can only be set after the model has its first Simscape block, so set it after all `add_block` calls.
- Simscape parameter names are lower case: resistor `R`, inductor `l`, capacitor `c`.
- Values come from `Hybrid_Bench_Power_Supply_1kW/00_Project_Management/HBPS_Parameter_Register.csv`. If a value changes there, change `docs/00_System_Specs.md` and `startup_init.m` too.
- `export_metrics_json` needs four sensors at the top level of the model, named `Vin_Sensor`, `Iin_Sensor`, `Vout_Sensor`, `Iout_Sensor`.
