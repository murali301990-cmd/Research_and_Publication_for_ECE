# Q13.8 — q13_8_dac_glitch

- **Topic:** T13.2 DAC Architectures: Resistor String, R-2R, Current Steering and PWM
- **Circuit / Question:** An FPGA drives a parallel 8-bit DAC. On a scope, the output spikes almost to zero every time the code crosses mid-scale (127 → 128). The data bus layout has one data line much longer than the others. Explain.
- **Simulink Model File:** [`q13_8_dac_glitch.slx`](../../../../simulations/models/q13_8_dac_glitch.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch13.m`](../../../../simulations/make_waveforms_ch13.m) (`q8`)
- **Reference Waveform:** [`q13_8.png`](../../../../diagrams/waveforms/q13_8.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `4e-07` |
| `MaxStep` | `2e-11` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `B0a` | `controlled_voltage` | `BlockRotation` | `270` |
| `B0a` | `controlled_voltage` | `BlockMirror` | `on` |
| `B0a` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `B0a` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `B0a` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `B0a` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `B0a` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `B0a` | `controlled_voltage` | `SchemaVersion` | `1` |
| `B0b` | `controlled_voltage` | `BlockRotation` | `270` |
| `B0b` | `controlled_voltage` | `BlockMirror` | `on` |
| `B0b` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `B0b` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `B0b` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `B0b` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `B0b` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `B0b` | `controlled_voltage` | `SchemaVersion` | `1` |
| `B1a` | `controlled_voltage` | `BlockRotation` | `270` |
| `B1a` | `controlled_voltage` | `BlockMirror` | `on` |
| `B1a` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `B1a` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `B1a` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `B1a` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `B1a` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `B1a` | `controlled_voltage` | `SchemaVersion` | `1` |
| `B1b` | `controlled_voltage` | `BlockRotation` | `270` |
| `B1b` | `controlled_voltage` | `BlockMirror` | `on` |
| `B1b` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `B1b` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `B1b` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `B1b` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `B1b` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `B1b` | `controlled_voltage` | `SchemaVersion` | `1` |
| `B2a` | `controlled_voltage` | `BlockRotation` | `270` |
| `B2a` | `controlled_voltage` | `BlockMirror` | `on` |
| `B2a` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `B2a` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `B2a` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `B2a` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `B2a` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `B2a` | `controlled_voltage` | `SchemaVersion` | `1` |
| `B2b` | `controlled_voltage` | `BlockRotation` | `270` |
| `B2b` | `controlled_voltage` | `BlockMirror` | `on` |
| `B2b` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `B2b` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `B2b` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `B2b` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `B2b` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `B2b` | `controlled_voltage` | `SchemaVersion` | `1` |
| `B3a` | `controlled_voltage` | `BlockRotation` | `270` |
| `B3a` | `controlled_voltage` | `BlockMirror` | `on` |
| `B3a` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `B3a` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `B3a` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `B3a` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `B3a` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `B3a` | `controlled_voltage` | `SchemaVersion` | `1` |
| `B3b` | `controlled_voltage` | `BlockRotation` | `270` |
| `B3b` | `controlled_voltage` | `BlockMirror` | `on` |
| `B3b` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `B3b` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `B3b` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `B3b` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `B3b` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `B3b` | `controlled_voltage` | `SchemaVersion` | `1` |
| `B4a` | `controlled_voltage` | `BlockRotation` | `270` |
| `B4a` | `controlled_voltage` | `BlockMirror` | `on` |
| `B4a` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `B4a` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `B4a` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `B4a` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `B4a` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `B4a` | `controlled_voltage` | `SchemaVersion` | `1` |
| `B4b` | `controlled_voltage` | `BlockRotation` | `270` |
| `B4b` | `controlled_voltage` | `BlockMirror` | `on` |
| `B4b` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `B4b` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `B4b` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `B4b` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `B4b` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `B4b` | `controlled_voltage` | `SchemaVersion` | `1` |
| `B5a` | `controlled_voltage` | `BlockRotation` | `270` |
| `B5a` | `controlled_voltage` | `BlockMirror` | `on` |
| `B5a` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `B5a` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `B5a` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `B5a` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `B5a` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `B5a` | `controlled_voltage` | `SchemaVersion` | `1` |
| `B5b` | `controlled_voltage` | `BlockRotation` | `270` |
| `B5b` | `controlled_voltage` | `BlockMirror` | `on` |
| `B5b` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `B5b` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `B5b` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `B5b` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `B5b` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `B5b` | `controlled_voltage` | `SchemaVersion` | `1` |
| `B6a` | `controlled_voltage` | `BlockRotation` | `270` |
| `B6a` | `controlled_voltage` | `BlockMirror` | `on` |
| `B6a` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `B6a` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `B6a` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `B6a` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `B6a` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `B6a` | `controlled_voltage` | `SchemaVersion` | `1` |
| `B6b` | `controlled_voltage` | `BlockRotation` | `270` |
| `B6b` | `controlled_voltage` | `BlockMirror` | `on` |
| `B6b` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `B6b` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `B6b` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `B6b` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `B6b` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `B6b` | `controlled_voltage` | `SchemaVersion` | `1` |
| `B7a` | `controlled_voltage` | `BlockRotation` | `270` |
| `B7a` | `controlled_voltage` | `BlockMirror` | `on` |
| `B7a` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `B7a` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `B7a` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `B7a` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `B7a` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `B7a` | `controlled_voltage` | `SchemaVersion` | `1` |
| `B7b` | `controlled_voltage` | `BlockRotation` | `270` |
| `B7b` | `controlled_voltage` | `BlockMirror` | `on` |
| `B7b` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `B7b` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `B7b` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `B7b` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `B7b` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `B7b` | `controlled_voltage` | `SchemaVersion` | `1` |
| `FW_d0a` | `FromWorkspace` | `VariableName` | `u_d0a` |
| `FW_d0a` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_d0b` | `FromWorkspace` | `VariableName` | `u_d0b` |
| `FW_d0b` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_d1a` | `FromWorkspace` | `VariableName` | `u_d1a` |
| `FW_d1a` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_d1b` | `FromWorkspace` | `VariableName` | `u_d1b` |
| `FW_d1b` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_d2a` | `FromWorkspace` | `VariableName` | `u_d2a` |
| `FW_d2a` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_d2b` | `FromWorkspace` | `VariableName` | `u_d2b` |
| `FW_d2b` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_d3a` | `FromWorkspace` | `VariableName` | `u_d3a` |
| `FW_d3a` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_d3b` | `FromWorkspace` | `VariableName` | `u_d3b` |
| `FW_d3b` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_d4a` | `FromWorkspace` | `VariableName` | `u_d4a` |
| `FW_d4a` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_d4b` | `FromWorkspace` | `VariableName` | `u_d4b` |
| `FW_d4b` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_d5a` | `FromWorkspace` | `VariableName` | `u_d5a` |
| `FW_d5a` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_d5b` | `FromWorkspace` | `VariableName` | `u_d5b` |
| `FW_d5b` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_d6a` | `FromWorkspace` | `VariableName` | `u_d6a` |
| `FW_d6a` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_d6b` | `FromWorkspace` | `VariableName` | `u_d6b` |
| `FW_d6b` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_d7a` | `FromWorkspace` | `VariableName` | `u_d7a` |
| `FW_d7a` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_d7b` | `FromWorkspace` | `VariableName` | `u_d7b` |
| `FW_d7b` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (90 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `B0a` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 2 | `B0b` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 3 | `B1a` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 4 | `B1b` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 5 | `B2a` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 6 | `B2b` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 7 | `B3a` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 8 | `B3b` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 9 | `B4a` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 10 | `B4b` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 11 | `B5a` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 12 | `B5b` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 13 | `B6a` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 14 | `B6b` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 15 | `B7a` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 16 | `B7b` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 17 | `Coa` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 18 | `Cob` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 19 | `FW_d0a` | `FromWorkspace` | `FromWorkspace` | — |
| 20 | `FW_d0b` | `FromWorkspace` | `FromWorkspace` | — |
| 21 | `FW_d1a` | `FromWorkspace` | `FromWorkspace` | — |
| 22 | `FW_d1b` | `FromWorkspace` | `FromWorkspace` | — |
| 23 | `FW_d2a` | `FromWorkspace` | `FromWorkspace` | — |
| 24 | `FW_d2b` | `FromWorkspace` | `FromWorkspace` | — |
| 25 | `FW_d3a` | `FromWorkspace` | `FromWorkspace` | — |
| 26 | `FW_d3b` | `FromWorkspace` | `FromWorkspace` | — |
| 27 | `FW_d4a` | `FromWorkspace` | `FromWorkspace` | — |
| 28 | `FW_d4b` | `FromWorkspace` | `FromWorkspace` | — |
| 29 | `FW_d5a` | `FromWorkspace` | `FromWorkspace` | — |
| 30 | `FW_d5b` | `FromWorkspace` | `FromWorkspace` | — |
| 31 | `FW_d6a` | `FromWorkspace` | `FromWorkspace` | — |
| 32 | `FW_d6b` | `FromWorkspace` | `FromWorkspace` | — |
| 33 | `FW_d7a` | `FromWorkspace` | `FromWorkspace` | — |
| 34 | `FW_d7b` | `FromWorkspace` | `FromWorkspace` | — |
| 35 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 36 | `PS2S_va` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 37 | `PS2S_vb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 38 | `R1_0a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 39 | `R1_0b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 40 | `R1_1a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 41 | `R1_1b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 42 | `R1_2a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 43 | `R1_2b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 44 | `R1_3a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 45 | `R1_3b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 46 | `R1_4a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 47 | `R1_4b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 48 | `R1_5a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 49 | `R1_5b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 50 | `R1_6a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 51 | `R1_6b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 52 | `R2_0a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 53 | `R2_0b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 54 | `R2_1a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 55 | `R2_1b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 56 | `R2_2a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 57 | `R2_2b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 58 | `R2_3a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 59 | `R2_3b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 60 | `R2_4a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 61 | `R2_4b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 62 | `R2_5a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 63 | `R2_5b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 64 | `R2_6a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 65 | `R2_6b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 66 | `R2_7a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 67 | `R2_7b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 68 | `Rta` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 69 | `Rtb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 70 | `S2PS_d0a` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 71 | `S2PS_d0b` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 72 | `S2PS_d1a` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 73 | `S2PS_d1b` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 74 | `S2PS_d2a` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 75 | `S2PS_d2b` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 76 | `S2PS_d3a` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 77 | `S2PS_d3b` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 78 | `S2PS_d4a` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 79 | `S2PS_d4b` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 80 | `S2PS_d5a` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 81 | `S2PS_d5b` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 82 | `S2PS_d6a` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 83 | `S2PS_d6b` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 84 | `S2PS_d7a` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 85 | `S2PS_d7b` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 86 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 87 | `VS_va` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 88 | `VS_vb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 89 | `log_va` | `ToWorkspace` | `ToWorkspace` | — |
| 90 | `log_vb` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `B0a` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 2. `B0b` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 3. `B1a` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 4. `B1b` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 5. `B2a` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 6. `B2b` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 7. `B3a` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 8. `B3b` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 9. `B4a` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 10. `B4b` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 11. `B5a` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 12. `B5b` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 13. `B6a` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 14. `B6b` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 15. `B7a` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 16. `B7b` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 17. `Coa` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `5e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `1.27 V` |

#### 18. `Cob` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `5e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `1.27 V` |

#### 19. `FW_d0a` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_d0a` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 20. `FW_d0b` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_d0b` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 21. `FW_d1a` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_d1a` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 22. `FW_d1b` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_d1b` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 23. `FW_d2a` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_d2a` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 24. `FW_d2b` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_d2b` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 25. `FW_d3a` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_d3a` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 26. `FW_d3b` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_d3b` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 27. `FW_d4a` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_d4a` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 28. `FW_d4b` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_d4b` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 29. `FW_d5a` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_d5a` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 30. `FW_d5b` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_d5b` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 31. `FW_d6a` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_d6a` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 32. `FW_d6b` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_d6b` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 33. `FW_d7a` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_d7a` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 34. `FW_d7b` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_d7b` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 35. `GND` — `reference`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Electrical Reference`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.reference` |
| `ComponentPath` | `foundation.electrical.elements.reference` |
| `ComponentVariants` | `["foundation.electrical.elements.reference"]` |
| `ComponentVariantNames` | `["reference"]` |
| `SchemaVersion` | `1` |

#### 36. `PS2S_va` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `V` |
| `AffineConversion` | `off` |

#### 37. `PS2S_vb` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `V` |
| `AffineConversion` | `off` |

#### 38. `R1_0a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 39. `R1_0b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 40. `R1_1a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 41. `R1_1b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 42. `R1_2a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 43. `R1_2b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 44. `R1_3a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 45. `R1_3b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 46. `R1_4a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 47. `R1_4b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 48. `R1_5a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 49. `R1_5b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 50. `R1_6a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 51. `R1_6b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 52. `R2_0a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `2e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 53. `R2_0b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `2e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 54. `R2_1a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `2e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 55. `R2_1b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `2e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 56. `R2_2a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `2e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 57. `R2_2b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `2e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 58. `R2_3a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `2e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 59. `R2_3b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `2e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 60. `R2_4a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `2e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 61. `R2_4b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `2e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 62. `R2_5a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `2e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 63. `R2_5b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `2e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 64. `R2_6a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `2e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 65. `R2_6b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `2e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 66. `R2_7a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `2e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 67. `R2_7b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `2e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 68. `Rta` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `2e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 69. `Rtb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `2e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 70. `S2PS_d0a` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 71. `S2PS_d0b` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 72. `S2PS_d1a` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 73. `S2PS_d1b` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 74. `S2PS_d2a` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 75. `S2PS_d2b` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 76. `S2PS_d3a` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 77. `S2PS_d3b` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 78. `S2PS_d4a` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 79. `S2PS_d4b` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 80. `S2PS_d5a` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 81. `S2PS_d5b` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 82. `S2PS_d6a` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 83. `S2PS_d6b` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 84. `S2PS_d7a` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 85. `S2PS_d7b` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 86. `Solver` — `Solver Configuration`
- **Library Path:** `nesl_utility/Solver Configuration`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `solver` |
| `LeftPortType` | `input` |
| `RightPortType` | `generic` |
| `SimulateNoise` | `off` |
| `Profile` | `off` |
| `UseLocalSampling` | `off` |
| `EnableSwitchedLinearOptims` | `on` |
| `FrequencyDomain` | `off` |
| `UseCCode` | `off` |
| `RelTol` | `0.001` |
| `AbsTol` | `0.001` |
| `MinStep` | `1e-09` |
| `ToWorkspace` | `off` |
| `RevertToSquareIcSolve` | `off` |
| `NumHomotopyIterations` | `100` |
| `PhasorMode` | `off` |
| `PhasorModeNumHarmonics` | `1` |
| `ConsistencySolver` | `NEWTON_XTOL_AFTER_FTOL` |
| `CanonicalOrdering` | `CANONICAL` |
| `OptimizeIntermediates` | `OPTIMIZED` |
| `MulticoreSolverChoice` | `BACKWARD_EULER` |
| `IndexReductionMethod` | `DerivativeReplacement` |
| `DoDC` | `off` |
| `ResidualTolerance` | `1e-09` |
| `ConsistencyTolSource` | `GLOBAL` |
| `ConsistencyAbsTol` | `0.001` |
| `ConsistencyRelTol` | `0.001` |
| `ConsistencyTolFactor` | `0.001` |
| `UseLocalSolver` | `off` |
| `LocalSolverChoice` | `NE_BACKWARD_EULER_ADVANCER` |
| `ResolveIndetEquations` | `on` |
| `FunctionEvalNumThread` | `1` |
| `LocalSolverSampleTime` | `0.001` |
| `DoFixedCost` | `off` |
| `MaxNonlinIter` | `3` |
| `MaxModeIter` | `2` |
| `ComputeImpulses` | `off` |
| `ImpulseIterations` | `2` |
| `LinearAlgebra` | `auto` |
| `LinearAlgebraNumThread` | `0` |
| `EquationFormulation` | `NE_TIME_EF` |
| `DelaysMemoryBudget` | `1024` |
| `AutomaticFiltering` | `on` |
| `FilteringTimeConstant` | `0.001` |
| `PartitionStorageMethod` | `AS_NEEDED` |
| `PartitionMemoryBudget` | `1024` |
| `PartitionMethod` | `BALANCED` |
| `MultibodyUseLocalSolver` | `off` |
| `MultibodyLocalSolverChoice` | `ODE1` |
| `MultibodyLocalSolverSampleTime` | `0.001` |

#### 87. `VS_va` — `voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Voltage Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.voltage` |
| `ComponentPath` | `foundation.electrical.sensors.voltage` |
| `ComponentVariants` | `["foundation.electrical.sensors.voltage"]` |
| `ComponentVariantNames` | `["voltage"]` |
| `SchemaVersion` | `1` |

#### 88. `VS_vb` — `voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Voltage Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.voltage` |
| `ComponentPath` | `foundation.electrical.sensors.voltage` |
| `ComponentVariants` | `["foundation.electrical.sensors.voltage"]` |
| `ComponentVariantNames` | `["voltage"]` |
| `SchemaVersion` | `1` |

#### 89. `log_va` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `va` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 90. `log_vb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `R2_0a [n]` ↔ `Rta [p]`, `R1_0a [p]`
2. Connect `B0b [p]` ↔ `R2_0b [p]`
3. Connect `S2PS_d2b [rconn:1]` ↔ `B2b [vT]`
4. Connect `B6a [p]` ↔ `R2_6a [p]`
5. Connect `B6b [p]` ↔ `R2_6b [p]`
6. Connect `B5a [p]` ↔ `R2_5a [p]`
7. Connect `R1_1a [n]` ↔ `R2_2a [n]`, `R1_2a [p]`
8. Connect `S2PS_d2a [rconn:1]` ↔ `B2a [vT]`
9. Connect `S2PS_d6a [rconn:1]` ↔ `B6a [vT]`
10. Connect `S2PS_d0a [rconn:1]` ↔ `B0a [vT]`
11. Connect `S2PS_d5a [rconn:1]` ↔ `B5a [vT]`
12. Connect `S2PS_d7a [rconn:1]` ↔ `B7a [vT]`
13. Connect `S2PS_d3b [rconn:1]` ↔ `B3b [vT]`
14. Connect `R1_0b [n]` ↔ `R2_1b [n]`, `R1_1b [p]`
15. Connect `S2PS_d4a [rconn:1]` ↔ `B4a [vT]`
16. Connect `S2PS_d4b [rconn:1]` ↔ `B4b [vT]`
17. Connect `B1b [p]` ↔ `R2_1b [p]`
18. Connect `S2PS_d1b [rconn:1]` ↔ `B1b [vT]`
19. Connect `GND [V]` ↔ `Solver [rconn:1]`, `B0a [n]`, `B1a [n]`, `B2a [n]`, `B4a [n]`, `B6a [n]`, `B0b [n]`, `B5a [n]`, `B1b [n]`, `B2b [n]`, `VS_va [n]`, `B3b [n]`, `VS_vb [n]`, `B7a [n]`, `B7b [n]`, `B4b [n]`, `B5b [n]`, `B3a [n]`, `Coa [n]`, `Rta [n]`, `B6b [n]`, `Rtb [n]`, `Cob [n]`
20. Connect `S2PS_d3a [rconn:1]` ↔ `B3a [vT]`
21. Connect `R1_2b [n]` ↔ `R2_3b [n]`, `R1_3b [p]`
22. Connect `S2PS_d1a [rconn:1]` ↔ `B1a [vT]`
23. Connect `R1_0a [n]` ↔ `R1_1a [p]`, `R2_1a [n]`
24. Connect `B3b [p]` ↔ `R2_3b [p]`
25. Connect `B1a [p]` ↔ `R2_1a [p]`
26. Connect `S2PS_d0b [rconn:1]` ↔ `B0b [vT]`
27. Connect `B3a [p]` ↔ `R2_3a [p]`
28. Connect `S2PS_d7b [rconn:1]` ↔ `B7b [vT]`
29. Connect `B0a [p]` ↔ `R2_0a [p]`
30. Connect `S2PS_d5b [rconn:1]` ↔ `B5b [vT]`
31. Connect `S2PS_d6b [rconn:1]` ↔ `B6b [vT]`
32. Connect `R2_0b [n]` ↔ `Rtb [p]`, `R1_0b [p]`
33. Connect `B4b [p]` ↔ `R2_4b [p]`
34. Connect `VS_va [V]` ↔ `PS2S_va [lconn:1]`
35. Connect `VS_vb [V]` ↔ `PS2S_vb [lconn:1]`
36. Connect `B2a [p]` ↔ `R2_2a [p]`
37. Connect `B2b [p]` ↔ `R2_2b [p]`
38. Connect `B7a [p]` ↔ `R2_7a [p]`
39. Connect `VS_va [p]` ↔ `Coa [p]`, `R2_7a [n]`, `R1_6a [n]`
40. Connect `B4a [p]` ↔ `R2_4a [p]`
41. Connect `B5b [p]` ↔ `R2_5b [p]`
42. Connect `VS_vb [p]` ↔ `R2_7b [n]`, `Cob [p]`, `R1_6b [n]`
43. Connect `B7b [p]` ↔ `R2_7b [p]`
44. Connect `R1_1b [n]` ↔ `R2_2b [n]`, `R1_2b [p]`
45. Connect `R1_2a [n]` ↔ `R1_3a [p]`, `R2_3a [n]`
46. Connect `R1_3a [n]` ↔ `R2_4a [n]`, `R1_4a [p]`
47. Connect `R1_3b [n]` ↔ `R2_4b [n]`, `R1_4b [p]`
48. Connect `R1_4a [n]` ↔ `R2_5a [n]`, `R1_5a [p]`
49. Connect `R1_4b [n]` ↔ `R2_5b [n]`, `R1_5b [p]`
50. Connect `R1_5a [n]` ↔ `R2_6a [n]`, `R1_6a [p]`
51. Connect `R1_5b [n]` ↔ `R2_6b [n]`, `R1_6b [p]`

### Signal (Simulink) Connections

1. Route `FW_d3b [out:1]` → `S2PS_d3b [in:1]`
2. Route `FW_d7a [out:1]` → `S2PS_d7a [in:1]`
3. Route `FW_d2a [out:1]` → `S2PS_d2a [in:1]`
4. Route `FW_d4b [out:1]` → `S2PS_d4b [in:1]`
5. Route `FW_d6a [out:1]` → `S2PS_d6a [in:1]`
6. Route `FW_d1b [out:1]` → `S2PS_d1b [in:1]`
7. Route `FW_d2b [out:1]` → `S2PS_d2b [in:1]`
8. Route `FW_d0a [out:1]` → `S2PS_d0a [in:1]`
9. Route `FW_d5a [out:1]` → `S2PS_d5a [in:1]`
10. Route `FW_d3a [out:1]` → `S2PS_d3a [in:1]`
11. Route `FW_d4a [out:1]` → `S2PS_d4a [in:1]`
12. Route `FW_d1a [out:1]` → `S2PS_d1a [in:1]`
13. Route `FW_d6b [out:1]` → `S2PS_d6b [in:1]`
14. Route `FW_d0b [out:1]` → `S2PS_d0b [in:1]`
15. Route `FW_d7b [out:1]` → `S2PS_d7b [in:1]`
16. Route `FW_d5b [out:1]` → `S2PS_d5b [in:1]`
17. Route `PS2S_vb [out:1]` → `log_vb [in:1]`
18. Route `PS2S_va [out:1]` → `log_va [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q13_8_dac_glitch.slx');
out = sim('q13_8_dac_glitch');
```

![Waveform for q13_8_dac_glitch](../../../../diagrams/waveforms/q13_8.png)
