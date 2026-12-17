# Claude Code Project Prompt — Register All 4 Master Explorers in Workbench TOC (`EE_Projects_TOC.json`)

```text
Register all four 10-example Master Explorers (`Pi (π)`, `Euler's Number (e)`, `Golden Ratio (φ)`, and `Cut-the-Knot Pythagoras & √2`) into the Workbench TOC (`00_Project_Management/EE_Projects_TOC.json`) under project `Mathematic_World` → chapter `"Arithmetic & Elementary Algebra"` using `00_Project_Management/register_lesson.py`.

1. Ensure Target Explorer Files Exist (or Match Exact Filenames):
   - Verify the four explorer HTML/module filenames in `09_Interactive_Sandboxes/` (or `08_Interactive_Sandboxes/`) match lowercase `match` substrings used by `register_lesson.py`:
     1. `Mathematic_World_Ch1_Pi_Master_Explorer_RevA.html` (`match`: `pi_master_explorer`)
     2. `Mathematic_World_Ch1_Eulers_Number_e_Master_Explorer_RevA.html` (`match`: `eulers_number_e_master_explorer`)
     3. `Mathematic_World_Ch1_Golden_Ratio_Phi_Master_Explorer_RevA.html` (`match`: `golden_ratio_phi_master_explorer`)
     4. `Mathematic_World_Ch1_CutTheKnot_Pythagoras_10_Proofs_RevA.html` (`match`: `cuttheknot_pythagoras_10_proofs`)

2. Run `00_Project_Management/register_lesson.py` for All Four Explorers (in order after `h1.1.e2`):
   - `python 00_Project_Management/register_lesson.py Mathematic_World "Arithmetic & Elementary Algebra" h1.1.e3 "1.1 Example 3: Pi (π) Master Explorer (10 interactive examples)" pi_master_explorer --after h1.1.e2`
   - `python 00_Project_Management/register_lesson.py Mathematic_World "Arithmetic & Elementary Algebra" h1.1.e4 "1.1 Example 4: Euler's Number (e) Master Explorer (10 interactive examples)" eulers_number_e_master_explorer --after h1.1.e3`
   - `python 00_Project_Management/register_lesson.py Mathematic_World "Arithmetic & Elementary Algebra" h1.1.e5 "1.1 Example 5: Golden Ratio (φ) Master Explorer (10 interactive examples)" golden_ratio_phi_master_explorer --after h1.1.e4`
   - `python 00_Project_Management/register_lesson.py Mathematic_World "Arithmetic & Elementary Algebra" h1.1.e6 "1.1 Example 6: Cut-the-Knot Pythagoras & √2 Master Explorer (10 proofs)" cuttheknot_pythagoras_10_proofs --after h1.1.e5`

3. Verify Workbench Integration:
   - Confirm `00_Project_Management/EE_Projects_TOC.json` is valid JSON, `h1.1.e3`–`h1.1.e6` appear in order with `done: true` and `folderRef: "09_Interactive_Sandboxes"`, and the Workbench TOC progress counter updates automatically.
   - Click each of the 4 entries in the Workbench (`Mathematic_World` → `Live Sandbox Runner` / `Project & TOC`) to confirm the matching explorer loads with live `wb.report({ params, equations, steps })` telemetry.
```
