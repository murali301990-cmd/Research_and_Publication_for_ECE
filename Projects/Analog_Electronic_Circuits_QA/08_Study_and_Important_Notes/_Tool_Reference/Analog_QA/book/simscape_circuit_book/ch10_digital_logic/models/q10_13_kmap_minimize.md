# Q10.13 — q10_13_kmap_minimize

- **Topic:** T10.3 Combinational Logic and Karnaugh Maps
- **Circuit / Question:** Minimize F(A,B,C) = Σm(0,1,4,5,6) with a Karnaugh map. How much logic and delay does minimization save compared with the canonical sum of products?
- **Simulink Model File:** [`q10_13_kmap_minimize.slx`](../../../../simulations/models/q10_13_kmap_minimize.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch10.m`](../../../../simulations/make_waveforms_ch10.m) (`q13`)
- **Reference Waveform:** [`q10_13.png`](../../../../diagrams/waveforms/q10_13.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `4.8e-07` |
| `MaxStep` | `2e-10` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_A` | `FromWorkspace` | `VariableName` | `u_A` |
| `FW_A` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_B` | `FromWorkspace` | `VariableName` | `u_B` |
| `FW_B` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_C` | `FromWorkspace` | `VariableName` | `u_C` |
| `FW_C` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `V_A` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_A` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_A` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_A` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_A` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_A` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_A` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_A` | `controlled_voltage` | `SchemaVersion` | `1` |
| `V_B` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_B` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_B` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_B` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_B` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_B` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_B` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_B` | `controlled_voltage` | `SchemaVersion` | `1` |
| `V_C` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_C` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_C` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_C` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_C` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_C` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_C` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_C` | `controlled_voltage` | `SchemaVersion` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (48 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `FW_A` | `FromWorkspace` | `FromWorkspace` | — |
| 2 | `FW_B` | `FromWorkspace` | `FromWorkspace` | — |
| 3 | `FW_C` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 5 | `M1a` | `cmos_and` | `ee_lib/Integrated Circuits/Logic/CMOS AND` | `A`, `B`, `J` |
| 6 | `M1b` | `cmos_and` | `ee_lib/Integrated Circuits/Logic/CMOS AND` | `A`, `B`, `J` |
| 7 | `M2a` | `cmos_and` | `ee_lib/Integrated Circuits/Logic/CMOS AND` | `A`, `B`, `J` |
| 8 | `M2b` | `cmos_and` | `ee_lib/Integrated Circuits/Logic/CMOS AND` | `A`, `B`, `J` |
| 9 | `M3a` | `cmos_and` | `ee_lib/Integrated Circuits/Logic/CMOS AND` | `A`, `B`, `J` |
| 10 | `M3b` | `cmos_and` | `ee_lib/Integrated Circuits/Logic/CMOS AND` | `A`, `B`, `J` |
| 11 | `M4a` | `cmos_and` | `ee_lib/Integrated Circuits/Logic/CMOS AND` | `A`, `B`, `J` |
| 12 | `M4b` | `cmos_and` | `ee_lib/Integrated Circuits/Logic/CMOS AND` | `A`, `B`, `J` |
| 13 | `M5a` | `cmos_and` | `ee_lib/Integrated Circuits/Logic/CMOS AND` | `A`, `B`, `J` |
| 14 | `M5b` | `cmos_and` | `ee_lib/Integrated Circuits/Logic/CMOS AND` | `A`, `B`, `J` |
| 15 | `NA` | `cmos_not` | `ee_lib/Integrated Circuits/Logic/CMOS NOT` | `A`, `J` |
| 16 | `NB` | `cmos_not` | `ee_lib/Integrated Circuits/Logic/CMOS NOT` | `A`, `J` |
| 17 | `NC` | `cmos_not` | `ee_lib/Integrated Circuits/Logic/CMOS NOT` | `A`, `J` |
| 18 | `O1` | `cmos_or` | `ee_lib/Integrated Circuits/Logic/CMOS OR` | `A`, `B`, `J` |
| 19 | `O2` | `cmos_or` | `ee_lib/Integrated Circuits/Logic/CMOS OR` | `A`, `B`, `J` |
| 20 | `O3` | `cmos_or` | `ee_lib/Integrated Circuits/Logic/CMOS OR` | `A`, `B`, `J` |
| 21 | `O4` | `cmos_or` | `ee_lib/Integrated Circuits/Logic/CMOS OR` | `A`, `B`, `J` |
| 22 | `P1` | `cmos_and` | `ee_lib/Integrated Circuits/Logic/CMOS AND` | `A`, `B`, `J` |
| 23 | `P2` | `cmos_or` | `ee_lib/Integrated Circuits/Logic/CMOS OR` | `A`, `B`, `J` |
| 24 | `PS2S_a` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 25 | `PS2S_b` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 26 | `PS2S_c` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 27 | `PS2S_fm` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 28 | `PS2S_fu` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 29 | `Rs_A` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 30 | `Rs_B` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 31 | `Rs_C` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 32 | `S2PS_A` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 33 | `S2PS_B` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 34 | `S2PS_C` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 35 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 36 | `VS_a` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 37 | `VS_b` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 38 | `VS_c` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 39 | `VS_fm` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 40 | `VS_fu` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 41 | `V_A` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 42 | `V_B` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 43 | `V_C` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 44 | `log_a` | `ToWorkspace` | `ToWorkspace` | — |
| 45 | `log_b` | `ToWorkspace` | `ToWorkspace` | — |
| 46 | `log_c` | `ToWorkspace` | `ToWorkspace` | — |
| 47 | `log_fm` | `ToWorkspace` | `ToWorkspace` | — |
| 48 | `log_fu` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `FW_A` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_A` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 2. `FW_B` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_B` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 3. `FW_C` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_C` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 4. `GND` — `reference`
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

#### 5. `M1a` — `cmos_and`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS AND`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_and` |
| `ComponentPath` | `ee.ic.logic.cmos_and` |
| `ComponentVariants` | `["ee.ic.logic.cmos_and"]` |
| `ComponentVariantNames` | `["cmos_and"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `output_type` | `ee.enum.ic.outputType.linear 1` |
| `V_OL` | `0 V` |
| `V_OH` | `3.3 V` |
| `V_CC` | `3.3 V` |
| `V_meas` | `3.3 V` |
| `R_OUT` | `25 Ohm` |
| `R_OH` | `[25, 250] Ohm` |
| `I_OH` | `63 mA` |
| `R_OL` | `[30, 800] Ohm` |
| `I_OL` | `-45 mA` |
| `Delay` | `5 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 6. `M1b` — `cmos_and`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS AND`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_and` |
| `ComponentPath` | `ee.ic.logic.cmos_and` |
| `ComponentVariants` | `["ee.ic.logic.cmos_and"]` |
| `ComponentVariantNames` | `["cmos_and"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `output_type` | `ee.enum.ic.outputType.linear 1` |
| `V_OL` | `0 V` |
| `V_OH` | `3.3 V` |
| `V_CC` | `3.3 V` |
| `V_meas` | `3.3 V` |
| `R_OUT` | `25 Ohm` |
| `R_OH` | `[25, 250] Ohm` |
| `I_OH` | `63 mA` |
| `R_OL` | `[30, 800] Ohm` |
| `I_OL` | `-45 mA` |
| `Delay` | `5 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 7. `M2a` — `cmos_and`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS AND`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_and` |
| `ComponentPath` | `ee.ic.logic.cmos_and` |
| `ComponentVariants` | `["ee.ic.logic.cmos_and"]` |
| `ComponentVariantNames` | `["cmos_and"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `output_type` | `ee.enum.ic.outputType.linear 1` |
| `V_OL` | `0 V` |
| `V_OH` | `3.3 V` |
| `V_CC` | `3.3 V` |
| `V_meas` | `3.3 V` |
| `R_OUT` | `25 Ohm` |
| `R_OH` | `[25, 250] Ohm` |
| `I_OH` | `63 mA` |
| `R_OL` | `[30, 800] Ohm` |
| `I_OL` | `-45 mA` |
| `Delay` | `5 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 8. `M2b` — `cmos_and`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS AND`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_and` |
| `ComponentPath` | `ee.ic.logic.cmos_and` |
| `ComponentVariants` | `["ee.ic.logic.cmos_and"]` |
| `ComponentVariantNames` | `["cmos_and"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `output_type` | `ee.enum.ic.outputType.linear 1` |
| `V_OL` | `0 V` |
| `V_OH` | `3.3 V` |
| `V_CC` | `3.3 V` |
| `V_meas` | `3.3 V` |
| `R_OUT` | `25 Ohm` |
| `R_OH` | `[25, 250] Ohm` |
| `I_OH` | `63 mA` |
| `R_OL` | `[30, 800] Ohm` |
| `I_OL` | `-45 mA` |
| `Delay` | `5 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 9. `M3a` — `cmos_and`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS AND`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_and` |
| `ComponentPath` | `ee.ic.logic.cmos_and` |
| `ComponentVariants` | `["ee.ic.logic.cmos_and"]` |
| `ComponentVariantNames` | `["cmos_and"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `output_type` | `ee.enum.ic.outputType.linear 1` |
| `V_OL` | `0 V` |
| `V_OH` | `3.3 V` |
| `V_CC` | `3.3 V` |
| `V_meas` | `3.3 V` |
| `R_OUT` | `25 Ohm` |
| `R_OH` | `[25, 250] Ohm` |
| `I_OH` | `63 mA` |
| `R_OL` | `[30, 800] Ohm` |
| `I_OL` | `-45 mA` |
| `Delay` | `5 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 10. `M3b` — `cmos_and`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS AND`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_and` |
| `ComponentPath` | `ee.ic.logic.cmos_and` |
| `ComponentVariants` | `["ee.ic.logic.cmos_and"]` |
| `ComponentVariantNames` | `["cmos_and"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `output_type` | `ee.enum.ic.outputType.linear 1` |
| `V_OL` | `0 V` |
| `V_OH` | `3.3 V` |
| `V_CC` | `3.3 V` |
| `V_meas` | `3.3 V` |
| `R_OUT` | `25 Ohm` |
| `R_OH` | `[25, 250] Ohm` |
| `I_OH` | `63 mA` |
| `R_OL` | `[30, 800] Ohm` |
| `I_OL` | `-45 mA` |
| `Delay` | `5 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 11. `M4a` — `cmos_and`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS AND`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_and` |
| `ComponentPath` | `ee.ic.logic.cmos_and` |
| `ComponentVariants` | `["ee.ic.logic.cmos_and"]` |
| `ComponentVariantNames` | `["cmos_and"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `output_type` | `ee.enum.ic.outputType.linear 1` |
| `V_OL` | `0 V` |
| `V_OH` | `3.3 V` |
| `V_CC` | `3.3 V` |
| `V_meas` | `3.3 V` |
| `R_OUT` | `25 Ohm` |
| `R_OH` | `[25, 250] Ohm` |
| `I_OH` | `63 mA` |
| `R_OL` | `[30, 800] Ohm` |
| `I_OL` | `-45 mA` |
| `Delay` | `5 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 12. `M4b` — `cmos_and`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS AND`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_and` |
| `ComponentPath` | `ee.ic.logic.cmos_and` |
| `ComponentVariants` | `["ee.ic.logic.cmos_and"]` |
| `ComponentVariantNames` | `["cmos_and"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `output_type` | `ee.enum.ic.outputType.linear 1` |
| `V_OL` | `0 V` |
| `V_OH` | `3.3 V` |
| `V_CC` | `3.3 V` |
| `V_meas` | `3.3 V` |
| `R_OUT` | `25 Ohm` |
| `R_OH` | `[25, 250] Ohm` |
| `I_OH` | `63 mA` |
| `R_OL` | `[30, 800] Ohm` |
| `I_OL` | `-45 mA` |
| `Delay` | `5 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 13. `M5a` — `cmos_and`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS AND`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_and` |
| `ComponentPath` | `ee.ic.logic.cmos_and` |
| `ComponentVariants` | `["ee.ic.logic.cmos_and"]` |
| `ComponentVariantNames` | `["cmos_and"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `output_type` | `ee.enum.ic.outputType.linear 1` |
| `V_OL` | `0 V` |
| `V_OH` | `3.3 V` |
| `V_CC` | `3.3 V` |
| `V_meas` | `3.3 V` |
| `R_OUT` | `25 Ohm` |
| `R_OH` | `[25, 250] Ohm` |
| `I_OH` | `63 mA` |
| `R_OL` | `[30, 800] Ohm` |
| `I_OL` | `-45 mA` |
| `Delay` | `5 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 14. `M5b` — `cmos_and`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS AND`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_and` |
| `ComponentPath` | `ee.ic.logic.cmos_and` |
| `ComponentVariants` | `["ee.ic.logic.cmos_and"]` |
| `ComponentVariantNames` | `["cmos_and"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `output_type` | `ee.enum.ic.outputType.linear 1` |
| `V_OL` | `0 V` |
| `V_OH` | `3.3 V` |
| `V_CC` | `3.3 V` |
| `V_meas` | `3.3 V` |
| `R_OUT` | `25 Ohm` |
| `R_OH` | `[25, 250] Ohm` |
| `I_OH` | `63 mA` |
| `R_OL` | `[30, 800] Ohm` |
| `I_OL` | `-45 mA` |
| `Delay` | `5 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 15. `NA` — `cmos_not`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS NOT`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_not` |
| `ComponentPath` | `ee.ic.logic.cmos_not` |
| `ComponentVariants` | `["ee.ic.logic.cmos_not"]` |
| `ComponentVariantNames` | `["cmos_not"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `output_type` | `ee.enum.ic.outputType.linear 1` |
| `V_OL` | `0 V` |
| `V_OH` | `3.3 V` |
| `V_CC` | `3.3 V` |
| `V_meas` | `3.3 V` |
| `R_OUT` | `25 Ohm` |
| `R_OH` | `[25, 250] Ohm` |
| `I_OH` | `63 mA` |
| `R_OL` | `[30, 800] Ohm` |
| `I_OL` | `-45 mA` |
| `Delay` | `5 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 16. `NB` — `cmos_not`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS NOT`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_not` |
| `ComponentPath` | `ee.ic.logic.cmos_not` |
| `ComponentVariants` | `["ee.ic.logic.cmos_not"]` |
| `ComponentVariantNames` | `["cmos_not"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `output_type` | `ee.enum.ic.outputType.linear 1` |
| `V_OL` | `0 V` |
| `V_OH` | `3.3 V` |
| `V_CC` | `3.3 V` |
| `V_meas` | `3.3 V` |
| `R_OUT` | `25 Ohm` |
| `R_OH` | `[25, 250] Ohm` |
| `I_OH` | `63 mA` |
| `R_OL` | `[30, 800] Ohm` |
| `I_OL` | `-45 mA` |
| `Delay` | `5 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 17. `NC` — `cmos_not`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS NOT`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_not` |
| `ComponentPath` | `ee.ic.logic.cmos_not` |
| `ComponentVariants` | `["ee.ic.logic.cmos_not"]` |
| `ComponentVariantNames` | `["cmos_not"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `output_type` | `ee.enum.ic.outputType.linear 1` |
| `V_OL` | `0 V` |
| `V_OH` | `3.3 V` |
| `V_CC` | `3.3 V` |
| `V_meas` | `3.3 V` |
| `R_OUT` | `25 Ohm` |
| `R_OH` | `[25, 250] Ohm` |
| `I_OH` | `63 mA` |
| `R_OL` | `[30, 800] Ohm` |
| `I_OL` | `-45 mA` |
| `Delay` | `5 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 18. `O1` — `cmos_or`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS OR`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_or` |
| `ComponentPath` | `ee.ic.logic.cmos_or` |
| `ComponentVariants` | `["ee.ic.logic.cmos_or"]` |
| `ComponentVariantNames` | `["cmos_or"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `output_type` | `ee.enum.ic.outputType.linear 1` |
| `V_OL` | `0 V` |
| `V_OH` | `3.3 V` |
| `V_CC` | `3.3 V` |
| `V_meas` | `3.3 V` |
| `R_OUT` | `25 Ohm` |
| `R_OH` | `[25, 250] Ohm` |
| `I_OH` | `63 mA` |
| `R_OL` | `[30, 800] Ohm` |
| `I_OL` | `-45 mA` |
| `Delay` | `5 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 19. `O2` — `cmos_or`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS OR`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_or` |
| `ComponentPath` | `ee.ic.logic.cmos_or` |
| `ComponentVariants` | `["ee.ic.logic.cmos_or"]` |
| `ComponentVariantNames` | `["cmos_or"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `output_type` | `ee.enum.ic.outputType.linear 1` |
| `V_OL` | `0 V` |
| `V_OH` | `3.3 V` |
| `V_CC` | `3.3 V` |
| `V_meas` | `3.3 V` |
| `R_OUT` | `25 Ohm` |
| `R_OH` | `[25, 250] Ohm` |
| `I_OH` | `63 mA` |
| `R_OL` | `[30, 800] Ohm` |
| `I_OL` | `-45 mA` |
| `Delay` | `5 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 20. `O3` — `cmos_or`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS OR`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_or` |
| `ComponentPath` | `ee.ic.logic.cmos_or` |
| `ComponentVariants` | `["ee.ic.logic.cmos_or"]` |
| `ComponentVariantNames` | `["cmos_or"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `output_type` | `ee.enum.ic.outputType.linear 1` |
| `V_OL` | `0 V` |
| `V_OH` | `3.3 V` |
| `V_CC` | `3.3 V` |
| `V_meas` | `3.3 V` |
| `R_OUT` | `25 Ohm` |
| `R_OH` | `[25, 250] Ohm` |
| `I_OH` | `63 mA` |
| `R_OL` | `[30, 800] Ohm` |
| `I_OL` | `-45 mA` |
| `Delay` | `5 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 21. `O4` — `cmos_or`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS OR`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_or` |
| `ComponentPath` | `ee.ic.logic.cmos_or` |
| `ComponentVariants` | `["ee.ic.logic.cmos_or"]` |
| `ComponentVariantNames` | `["cmos_or"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `output_type` | `ee.enum.ic.outputType.linear 1` |
| `V_OL` | `0 V` |
| `V_OH` | `3.3 V` |
| `V_CC` | `3.3 V` |
| `V_meas` | `3.3 V` |
| `R_OUT` | `25 Ohm` |
| `R_OH` | `[25, 250] Ohm` |
| `I_OH` | `63 mA` |
| `R_OL` | `[30, 800] Ohm` |
| `I_OL` | `-45 mA` |
| `Delay` | `5 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 22. `P1` — `cmos_and`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS AND`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_and` |
| `ComponentPath` | `ee.ic.logic.cmos_and` |
| `ComponentVariants` | `["ee.ic.logic.cmos_and"]` |
| `ComponentVariantNames` | `["cmos_and"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `output_type` | `ee.enum.ic.outputType.linear 1` |
| `V_OL` | `0 V` |
| `V_OH` | `3.3 V` |
| `V_CC` | `3.3 V` |
| `V_meas` | `3.3 V` |
| `R_OUT` | `25 Ohm` |
| `R_OH` | `[25, 250] Ohm` |
| `I_OH` | `63 mA` |
| `R_OL` | `[30, 800] Ohm` |
| `I_OL` | `-45 mA` |
| `Delay` | `5 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 23. `P2` — `cmos_or`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS OR`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_or` |
| `ComponentPath` | `ee.ic.logic.cmos_or` |
| `ComponentVariants` | `["ee.ic.logic.cmos_or"]` |
| `ComponentVariantNames` | `["cmos_or"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `output_type` | `ee.enum.ic.outputType.linear 1` |
| `V_OL` | `0 V` |
| `V_OH` | `3.3 V` |
| `V_CC` | `3.3 V` |
| `V_meas` | `3.3 V` |
| `R_OUT` | `25 Ohm` |
| `R_OH` | `[25, 250] Ohm` |
| `I_OH` | `63 mA` |
| `R_OL` | `[30, 800] Ohm` |
| `I_OL` | `-45 mA` |
| `Delay` | `5 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 24. `PS2S_a` — `PS-Simulink Converter`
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

#### 25. `PS2S_b` — `PS-Simulink Converter`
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

#### 26. `PS2S_c` — `PS-Simulink Converter`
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

#### 27. `PS2S_fm` — `PS-Simulink Converter`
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

#### 28. `PS2S_fu` — `PS-Simulink Converter`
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

#### 29. `Rs_A` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `20 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 30. `Rs_B` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `20 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 31. `Rs_C` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `20 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 32. `S2PS_A` — `Simulink-PS Converter`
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
| `FilteringAndDerivatives` | `filter` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `1e-10` |
| `UdotUserProvided` | `0` |

#### 33. `S2PS_B` — `Simulink-PS Converter`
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
| `FilteringAndDerivatives` | `filter` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `1e-10` |
| `UdotUserProvided` | `0` |

#### 34. `S2PS_C` — `Simulink-PS Converter`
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
| `FilteringAndDerivatives` | `filter` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `1e-10` |
| `UdotUserProvided` | `0` |

#### 35. `Solver` — `Solver Configuration`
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

#### 36. `VS_a` — `voltage`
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

#### 37. `VS_b` — `voltage`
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

#### 38. `VS_c` — `voltage`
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

#### 39. `VS_fm` — `voltage`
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

#### 40. `VS_fu` — `voltage`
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

#### 41. `V_A` — `controlled_voltage`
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

#### 42. `V_B` — `controlled_voltage`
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

#### 43. `V_C` — `controlled_voltage`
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

#### 44. `log_a` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `a` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 45. `log_b` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `b` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 46. `log_c` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `c` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 47. `log_fm` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `fm` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 48. `log_fu` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `fu` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `GND [V]`
2. Connect `S2PS_A [rconn:1]` ↔ `V_A [vT]`
3. Connect `V_A [p]` ↔ `Rs_A [p]`
4. Connect `S2PS_B [rconn:1]` ↔ `V_B [vT]`
5. Connect `V_B [p]` ↔ `Rs_B [p]`
6. Connect `S2PS_C [rconn:1]` ↔ `V_C [vT]`
7. Connect `V_C [p]` ↔ `Rs_C [p]`
8. Connect `M1a [J]` ↔ `M1b [A]`
9. Connect `M2a [J]` ↔ `M2b [A]`
10. Connect `M3a [J]` ↔ `M3b [A]`
11. Connect `M4a [J]` ↔ `M4b [A]`
12. Connect `M5a [J]` ↔ `M5b [A]`
13. Connect `M1b [J]` ↔ `O1 [A]`
14. Connect `M2b [J]` ↔ `O1 [B]`
15. Connect `M3b [J]` ↔ `O2 [A]`
16. Connect `M4b [J]` ↔ `O2 [B]`
17. Connect `O1 [J]` ↔ `O3 [A]`
18. Connect `O2 [J]` ↔ `O3 [B]`
19. Connect `O3 [J]` ↔ `O4 [A]`
20. Connect `M5b [J]` ↔ `O4 [B]`
21. Connect `P1 [J]` ↔ `P2 [B]`
22. Connect `VS_fu [p]` ↔ `O4 [J]`
23. Connect `VS_fu [V]` ↔ `PS2S_fu [lconn:1]`
24. Connect `VS_fm [p]` ↔ `P2 [J]`
25. Connect `VS_fm [V]` ↔ `PS2S_fm [lconn:1]`
26. Connect `VS_a [V]` ↔ `PS2S_a [lconn:1]`
27. Connect `VS_b [V]` ↔ `PS2S_b [lconn:1]`
28. Connect `VS_c [V]` ↔ `PS2S_c [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_A [out:1]` → `S2PS_A [in:1]`
2. Route `FW_B [out:1]` → `S2PS_B [in:1]`
3. Route `FW_C [out:1]` → `S2PS_C [in:1]`
4. Route `PS2S_fu [out:1]` → `log_fu [in:1]`
5. Route `PS2S_fm [out:1]` → `log_fm [in:1]`
6. Route `PS2S_a [out:1]` → `log_a [in:1]`
7. Route `PS2S_b [out:1]` → `log_b [in:1]`
8. Route `PS2S_c [out:1]` → `log_c [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q10_13_kmap_minimize.slx');
out = sim('q10_13_kmap_minimize');
```

![Waveform for q10_13_kmap_minimize](../../../../diagrams/waveforms/q10_13.png)
