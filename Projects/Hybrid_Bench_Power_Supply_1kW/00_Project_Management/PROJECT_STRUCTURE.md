# Hybrid Bench Power Supply, 1 kW: Project Structure

| Where | What |
|---|---|
| `00_Project_Management/Master_Prompt.md` | Your master prompt, word for word, plus section 5: how to use the app-notes library columns |
| `00_Project_Management/Prompt_1_Baseline_and_Flowcharts.md` | Your first prompt, word for word: the seven original flowcharts |
| `00_Project_Management/Module_Format.md` | The agreed seven-part format of every module, and the design decisions |
| `00_Project_Management/Prompt_2_Roadmap.md` | Your second prompt, word for word: the roadmap without the module format |
| `00_Project_Management/HBPS_Parameter_Register.csv` | Every number of the design with its origin. MATLAB and the guides read this file, so change values here |
| `00_Project_Management/section_to_app_notes.csv` | Which library document belongs to which section |
| `00_Project_Management/setup_project_structure.py` | Creates missing folders and section files, refreshes the document tables |
| `00_Project_Management/Design_Sections/` | The nine section files |
| `02_Simulations_and_Calculations/MATLAB_Simulink/HBPS_S0_Sequencing/` | Section 0: supervisor and sequencing tests. Run `HBPS_S0_run_tests.m` |
| `02_Simulations_and_Calculations/MATLAB_Simulink/HBPS_S0_Simscape/` | Section 0: Simscape model with one mask. `build_HBPS_S0_PowerPath.m` builds it, `HBPS_S0_check_model.m` compares it with the tests |
| `02_Simulations_and_Calculations/MATLAB_Simulink/HBPS_S1_PFC_Simscape/` | Module 1.1: switching Simscape model of the PFC. `build_HBPS_S1_PFC.m` builds it, `HBPS_S1_check_model.m` compares it with the hand values |
| `08_Study_and_Important_Notes/PDF/` and `HTML/` | Finished guides, one per module |
| `02_Simulations_and_Calculations/Python/` | Calculation scripts, one per section |
| `01_`, `03_`, `06_`, `08_`, `09_`, `99_` | Standard folders, empty until a section needs them |

## Sections

| No. | File | Status |
|---|---|---|
| 0 | [System overview](Design_Sections/00_System_Overview.md) | Approved on 2026-12-29: tested guide in the seven-part format. This file is the earlier draft A. Where it differs from the tested guide `HBPS_S0_System_Overview_RevA.pdf`, the values in `HBPS_Parameter_Register.csv` are the tested ones |
| 1 | [PFC front end](Design_Sections/01_PFC_Front_End.md) | Module 1.1 (power stage): tested guide `HBPS_S1_1_PFC_Power_Stage_RevA.pdf`, approved on 2026-12-30. Modules 1.2 to 1.5 not started |
| 2 | [LLC converter](Design_Sections/02_LLC_Converter.md) | Headings only |
| 3 | [BMS and 48 V bus](Design_Sections/03_BMS_and_48V_Bus.md) | Headings only |
| 4 | [Bench channel](Design_Sections/04_Bench_Channel.md) | Headings only |
| 5 | [Aux and USB-PD](Design_Sections/05_Aux_and_USB_PD.md) | Headings only |
| 6 | [ISR timing](Design_Sections/06_ISR_Timing.md) | Headings only |
| 7 | [Protection and safety](Design_Sections/07_Protection_and_Safety.md) | Headings only |
| 8 | [Verification matrix](Design_Sections/08_Verification_Matrix.md) | Document table filled, checklist not started |

## Set up or refresh

```powershell
python 00_Project_Management/setup_project_structure.py
```

Run it from the project folder. It never rewrites a section file that exists; it only refreshes the document table between the two `app-notes` markers.
