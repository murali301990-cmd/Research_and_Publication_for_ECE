# Q10.14 — q10_14_parity_glitch_power

- **Topic:** T10.3 Combinational Logic and Karnaugh Maps
- **Circuit / Question:** An 8-bit parity generator can be a chain of seven XOR gates or a balanced tree. Both give the same answer — so why does the tree use less power when the inputs arrive with a few nanoseconds of skew?
- **Simulink Model File:** [`q10_14_parity_glitch_power.slx`](../../../../simulations/models/q10_14_parity_glitch_power.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch10.m`](../../../../simulations/make_waveforms_ch10.m) (`q14`)
- **Reference Waveform:** [`q10_14.png`](../../../../diagrams/waveforms/q10_14.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `7.2e-07` |
| `MaxStep` | `1e-10` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_b1` | `FromWorkspace` | `VariableName` | `u_b1` |
| `FW_b1` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_b2` | `FromWorkspace` | `VariableName` | `u_b2` |
| `FW_b2` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_b3` | `FromWorkspace` | `VariableName` | `u_b3` |
| `FW_b3` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_b4` | `FromWorkspace` | `VariableName` | `u_b4` |
| `FW_b4` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_b5` | `FromWorkspace` | `VariableName` | `u_b5` |
| `FW_b5` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_b6` | `FromWorkspace` | `VariableName` | `u_b6` |
| `FW_b6` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_b7` | `FromWorkspace` | `VariableName` | `u_b7` |
| `FW_b7` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_b8` | `FromWorkspace` | `VariableName` | `u_b8` |
| `FW_b8` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `V_b1` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_b1` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_b1` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_b1` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_b1` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_b1` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_b1` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_b1` | `controlled_voltage` | `SchemaVersion` | `1` |
| `V_b2` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_b2` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_b2` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_b2` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_b2` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_b2` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_b2` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_b2` | `controlled_voltage` | `SchemaVersion` | `1` |
| `V_b3` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_b3` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_b3` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_b3` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_b3` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_b3` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_b3` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_b3` | `controlled_voltage` | `SchemaVersion` | `1` |
| `V_b4` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_b4` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_b4` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_b4` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_b4` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_b4` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_b4` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_b4` | `controlled_voltage` | `SchemaVersion` | `1` |
| `V_b5` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_b5` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_b5` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_b5` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_b5` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_b5` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_b5` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_b5` | `controlled_voltage` | `SchemaVersion` | `1` |
| `V_b6` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_b6` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_b6` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_b6` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_b6` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_b6` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_b6` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_b6` | `controlled_voltage` | `SchemaVersion` | `1` |
| `V_b7` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_b7` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_b7` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_b7` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_b7` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_b7` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_b7` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_b7` | `controlled_voltage` | `SchemaVersion` | `1` |
| `V_b8` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_b8` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_b8` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_b8` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_b8` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_b8` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_b8` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_b8` | `controlled_voltage` | `SchemaVersion` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (90 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `C1` | `cmos_xor` | `ee_lib/Integrated Circuits/Logic/CMOS XOR` | `A`, `B`, `J` |
| 2 | `C2` | `cmos_xor` | `ee_lib/Integrated Circuits/Logic/CMOS XOR` | `A`, `B`, `J` |
| 3 | `C3` | `cmos_xor` | `ee_lib/Integrated Circuits/Logic/CMOS XOR` | `A`, `B`, `J` |
| 4 | `C4` | `cmos_xor` | `ee_lib/Integrated Circuits/Logic/CMOS XOR` | `A`, `B`, `J` |
| 5 | `C5` | `cmos_xor` | `ee_lib/Integrated Circuits/Logic/CMOS XOR` | `A`, `B`, `J` |
| 6 | `C6` | `cmos_xor` | `ee_lib/Integrated Circuits/Logic/CMOS XOR` | `A`, `B`, `J` |
| 7 | `C7` | `cmos_xor` | `ee_lib/Integrated Circuits/Logic/CMOS XOR` | `A`, `B`, `J` |
| 8 | `FW_b1` | `FromWorkspace` | `FromWorkspace` | — |
| 9 | `FW_b2` | `FromWorkspace` | `FromWorkspace` | — |
| 10 | `FW_b3` | `FromWorkspace` | `FromWorkspace` | — |
| 11 | `FW_b4` | `FromWorkspace` | `FromWorkspace` | — |
| 12 | `FW_b5` | `FromWorkspace` | `FromWorkspace` | — |
| 13 | `FW_b6` | `FromWorkspace` | `FromWorkspace` | — |
| 14 | `FW_b7` | `FromWorkspace` | `FromWorkspace` | — |
| 15 | `FW_b8` | `FromWorkspace` | `FromWorkspace` | — |
| 16 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 17 | `PS2S_c1` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 18 | `PS2S_c2` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 19 | `PS2S_c3` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 20 | `PS2S_c4` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 21 | `PS2S_c5` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 22 | `PS2S_c6` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 23 | `PS2S_c7` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 24 | `PS2S_t1` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 25 | `PS2S_t2` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 26 | `PS2S_t3` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 27 | `PS2S_t4` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 28 | `PS2S_t5` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 29 | `PS2S_t6` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 30 | `PS2S_t7` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 31 | `Rs_b1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 32 | `Rs_b2` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 33 | `Rs_b3` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 34 | `Rs_b4` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 35 | `Rs_b5` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 36 | `Rs_b6` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 37 | `Rs_b7` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 38 | `Rs_b8` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 39 | `S2PS_b1` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 40 | `S2PS_b2` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 41 | `S2PS_b3` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 42 | `S2PS_b4` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 43 | `S2PS_b5` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 44 | `S2PS_b6` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 45 | `S2PS_b7` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 46 | `S2PS_b8` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 47 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 48 | `T1` | `cmos_xor` | `ee_lib/Integrated Circuits/Logic/CMOS XOR` | `A`, `B`, `J` |
| 49 | `T2` | `cmos_xor` | `ee_lib/Integrated Circuits/Logic/CMOS XOR` | `A`, `B`, `J` |
| 50 | `T3` | `cmos_xor` | `ee_lib/Integrated Circuits/Logic/CMOS XOR` | `A`, `B`, `J` |
| 51 | `T4` | `cmos_xor` | `ee_lib/Integrated Circuits/Logic/CMOS XOR` | `A`, `B`, `J` |
| 52 | `T5` | `cmos_xor` | `ee_lib/Integrated Circuits/Logic/CMOS XOR` | `A`, `B`, `J` |
| 53 | `T6` | `cmos_xor` | `ee_lib/Integrated Circuits/Logic/CMOS XOR` | `A`, `B`, `J` |
| 54 | `T7` | `cmos_xor` | `ee_lib/Integrated Circuits/Logic/CMOS XOR` | `A`, `B`, `J` |
| 55 | `VS_c1` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 56 | `VS_c2` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 57 | `VS_c3` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 58 | `VS_c4` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 59 | `VS_c5` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 60 | `VS_c6` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 61 | `VS_c7` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 62 | `VS_t1` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 63 | `VS_t2` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 64 | `VS_t3` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 65 | `VS_t4` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 66 | `VS_t5` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 67 | `VS_t6` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 68 | `VS_t7` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 69 | `V_b1` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 70 | `V_b2` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 71 | `V_b3` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 72 | `V_b4` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 73 | `V_b5` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 74 | `V_b6` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 75 | `V_b7` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 76 | `V_b8` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 77 | `log_c1` | `ToWorkspace` | `ToWorkspace` | — |
| 78 | `log_c2` | `ToWorkspace` | `ToWorkspace` | — |
| 79 | `log_c3` | `ToWorkspace` | `ToWorkspace` | — |
| 80 | `log_c4` | `ToWorkspace` | `ToWorkspace` | — |
| 81 | `log_c5` | `ToWorkspace` | `ToWorkspace` | — |
| 82 | `log_c6` | `ToWorkspace` | `ToWorkspace` | — |
| 83 | `log_c7` | `ToWorkspace` | `ToWorkspace` | — |
| 84 | `log_t1` | `ToWorkspace` | `ToWorkspace` | — |
| 85 | `log_t2` | `ToWorkspace` | `ToWorkspace` | — |
| 86 | `log_t3` | `ToWorkspace` | `ToWorkspace` | — |
| 87 | `log_t4` | `ToWorkspace` | `ToWorkspace` | — |
| 88 | `log_t5` | `ToWorkspace` | `ToWorkspace` | — |
| 89 | `log_t6` | `ToWorkspace` | `ToWorkspace` | — |
| 90 | `log_t7` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `C1` — `cmos_xor`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS XOR`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_xor` |
| `ComponentPath` | `ee.ic.logic.cmos_xor` |
| `ComponentVariants` | `["ee.ic.logic.cmos_xor"]` |
| `ComponentVariantNames` | `["cmos_xor"]` |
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
| `Delay` | `4 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 2. `C2` — `cmos_xor`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS XOR`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_xor` |
| `ComponentPath` | `ee.ic.logic.cmos_xor` |
| `ComponentVariants` | `["ee.ic.logic.cmos_xor"]` |
| `ComponentVariantNames` | `["cmos_xor"]` |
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
| `Delay` | `4 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 3. `C3` — `cmos_xor`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS XOR`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_xor` |
| `ComponentPath` | `ee.ic.logic.cmos_xor` |
| `ComponentVariants` | `["ee.ic.logic.cmos_xor"]` |
| `ComponentVariantNames` | `["cmos_xor"]` |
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
| `Delay` | `4 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 4. `C4` — `cmos_xor`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS XOR`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_xor` |
| `ComponentPath` | `ee.ic.logic.cmos_xor` |
| `ComponentVariants` | `["ee.ic.logic.cmos_xor"]` |
| `ComponentVariantNames` | `["cmos_xor"]` |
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
| `Delay` | `4 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 5. `C5` — `cmos_xor`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS XOR`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_xor` |
| `ComponentPath` | `ee.ic.logic.cmos_xor` |
| `ComponentVariants` | `["ee.ic.logic.cmos_xor"]` |
| `ComponentVariantNames` | `["cmos_xor"]` |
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
| `Delay` | `4 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 6. `C6` — `cmos_xor`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS XOR`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_xor` |
| `ComponentPath` | `ee.ic.logic.cmos_xor` |
| `ComponentVariants` | `["ee.ic.logic.cmos_xor"]` |
| `ComponentVariantNames` | `["cmos_xor"]` |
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
| `Delay` | `4 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 7. `C7` — `cmos_xor`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS XOR`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_xor` |
| `ComponentPath` | `ee.ic.logic.cmos_xor` |
| `ComponentVariants` | `["ee.ic.logic.cmos_xor"]` |
| `ComponentVariantNames` | `["cmos_xor"]` |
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
| `Delay` | `4 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 8. `FW_b1` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_b1` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 9. `FW_b2` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_b2` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 10. `FW_b3` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_b3` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 11. `FW_b4` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_b4` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 12. `FW_b5` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_b5` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 13. `FW_b6` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_b6` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 14. `FW_b7` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_b7` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 15. `FW_b8` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_b8` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 16. `GND` — `reference`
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

#### 17. `PS2S_c1` — `PS-Simulink Converter`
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

#### 18. `PS2S_c2` — `PS-Simulink Converter`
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

#### 19. `PS2S_c3` — `PS-Simulink Converter`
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

#### 20. `PS2S_c4` — `PS-Simulink Converter`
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

#### 21. `PS2S_c5` — `PS-Simulink Converter`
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

#### 22. `PS2S_c6` — `PS-Simulink Converter`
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

#### 23. `PS2S_c7` — `PS-Simulink Converter`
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

#### 24. `PS2S_t1` — `PS-Simulink Converter`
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

#### 25. `PS2S_t2` — `PS-Simulink Converter`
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

#### 26. `PS2S_t3` — `PS-Simulink Converter`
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

#### 27. `PS2S_t4` — `PS-Simulink Converter`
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

#### 28. `PS2S_t5` — `PS-Simulink Converter`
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

#### 29. `PS2S_t6` — `PS-Simulink Converter`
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

#### 30. `PS2S_t7` — `PS-Simulink Converter`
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

#### 31. `Rs_b1` — `resistor`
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

#### 32. `Rs_b2` — `resistor`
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

#### 33. `Rs_b3` — `resistor`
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

#### 34. `Rs_b4` — `resistor`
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

#### 35. `Rs_b5` — `resistor`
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

#### 36. `Rs_b6` — `resistor`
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

#### 37. `Rs_b7` — `resistor`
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

#### 38. `Rs_b8` — `resistor`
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

#### 39. `S2PS_b1` — `Simulink-PS Converter`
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

#### 40. `S2PS_b2` — `Simulink-PS Converter`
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

#### 41. `S2PS_b3` — `Simulink-PS Converter`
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

#### 42. `S2PS_b4` — `Simulink-PS Converter`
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

#### 43. `S2PS_b5` — `Simulink-PS Converter`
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

#### 44. `S2PS_b6` — `Simulink-PS Converter`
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

#### 45. `S2PS_b7` — `Simulink-PS Converter`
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

#### 46. `S2PS_b8` — `Simulink-PS Converter`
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

#### 47. `Solver` — `Solver Configuration`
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

#### 48. `T1` — `cmos_xor`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS XOR`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_xor` |
| `ComponentPath` | `ee.ic.logic.cmos_xor` |
| `ComponentVariants` | `["ee.ic.logic.cmos_xor"]` |
| `ComponentVariantNames` | `["cmos_xor"]` |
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
| `Delay` | `4 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 49. `T2` — `cmos_xor`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS XOR`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_xor` |
| `ComponentPath` | `ee.ic.logic.cmos_xor` |
| `ComponentVariants` | `["ee.ic.logic.cmos_xor"]` |
| `ComponentVariantNames` | `["cmos_xor"]` |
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
| `Delay` | `4 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 50. `T3` — `cmos_xor`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS XOR`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_xor` |
| `ComponentPath` | `ee.ic.logic.cmos_xor` |
| `ComponentVariants` | `["ee.ic.logic.cmos_xor"]` |
| `ComponentVariantNames` | `["cmos_xor"]` |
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
| `Delay` | `4 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 51. `T4` — `cmos_xor`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS XOR`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_xor` |
| `ComponentPath` | `ee.ic.logic.cmos_xor` |
| `ComponentVariants` | `["ee.ic.logic.cmos_xor"]` |
| `ComponentVariantNames` | `["cmos_xor"]` |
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
| `Delay` | `4 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 52. `T5` — `cmos_xor`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS XOR`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_xor` |
| `ComponentPath` | `ee.ic.logic.cmos_xor` |
| `ComponentVariants` | `["ee.ic.logic.cmos_xor"]` |
| `ComponentVariantNames` | `["cmos_xor"]` |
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
| `Delay` | `4 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 53. `T6` — `cmos_xor`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS XOR`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_xor` |
| `ComponentPath` | `ee.ic.logic.cmos_xor` |
| `ComponentVariants` | `["ee.ic.logic.cmos_xor"]` |
| `ComponentVariantNames` | `["cmos_xor"]` |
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
| `Delay` | `4 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 54. `T7` — `cmos_xor`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS XOR`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_xor` |
| `ComponentPath` | `ee.ic.logic.cmos_xor` |
| `ComponentVariants` | `["ee.ic.logic.cmos_xor"]` |
| `ComponentVariantNames` | `["cmos_xor"]` |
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
| `Delay` | `4 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 55. `VS_c1` — `voltage`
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

#### 56. `VS_c2` — `voltage`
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

#### 57. `VS_c3` — `voltage`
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

#### 58. `VS_c4` — `voltage`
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

#### 59. `VS_c5` — `voltage`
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

#### 60. `VS_c6` — `voltage`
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

#### 61. `VS_c7` — `voltage`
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

#### 62. `VS_t1` — `voltage`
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

#### 63. `VS_t2` — `voltage`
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

#### 64. `VS_t3` — `voltage`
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

#### 65. `VS_t4` — `voltage`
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

#### 66. `VS_t5` — `voltage`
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

#### 67. `VS_t6` — `voltage`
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

#### 68. `VS_t7` — `voltage`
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

#### 69. `V_b1` — `controlled_voltage`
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

#### 70. `V_b2` — `controlled_voltage`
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

#### 71. `V_b3` — `controlled_voltage`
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

#### 72. `V_b4` — `controlled_voltage`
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

#### 73. `V_b5` — `controlled_voltage`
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

#### 74. `V_b6` — `controlled_voltage`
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

#### 75. `V_b7` — `controlled_voltage`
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

#### 76. `V_b8` — `controlled_voltage`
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

#### 77. `log_c1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `c1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 78. `log_c2` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `c2` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 79. `log_c3` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `c3` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 80. `log_c4` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `c4` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 81. `log_c5` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `c5` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 82. `log_c6` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `c6` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 83. `log_c7` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `c7` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 84. `log_t1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `t1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 85. `log_t2` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `t2` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 86. `log_t3` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `t3` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 87. `log_t4` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `t4` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 88. `log_t5` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `t5` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 89. `log_t6` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `t6` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 90. `log_t7` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `t7` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `GND [V]`
2. Connect `S2PS_b1 [rconn:1]` ↔ `V_b1 [vT]`
3. Connect `V_b1 [p]` ↔ `Rs_b1 [p]`
4. Connect `S2PS_b2 [rconn:1]` ↔ `V_b2 [vT]`
5. Connect `V_b2 [p]` ↔ `Rs_b2 [p]`
6. Connect `S2PS_b3 [rconn:1]` ↔ `V_b3 [vT]`
7. Connect `V_b3 [p]` ↔ `Rs_b3 [p]`
8. Connect `S2PS_b4 [rconn:1]` ↔ `V_b4 [vT]`
9. Connect `V_b4 [p]` ↔ `Rs_b4 [p]`
10. Connect `S2PS_b5 [rconn:1]` ↔ `V_b5 [vT]`
11. Connect `V_b5 [p]` ↔ `Rs_b5 [p]`
12. Connect `S2PS_b6 [rconn:1]` ↔ `V_b6 [vT]`
13. Connect `V_b6 [p]` ↔ `Rs_b6 [p]`
14. Connect `S2PS_b7 [rconn:1]` ↔ `V_b7 [vT]`
15. Connect `V_b7 [p]` ↔ `Rs_b7 [p]`
16. Connect `S2PS_b8 [rconn:1]` ↔ `V_b8 [vT]`
17. Connect `V_b8 [p]` ↔ `Rs_b8 [p]`
18. Connect `VS_c1 [V]` ↔ `PS2S_c1 [lconn:1]`
19. Connect `VS_c2 [V]` ↔ `PS2S_c2 [lconn:1]`
20. Connect `VS_c3 [V]` ↔ `PS2S_c3 [lconn:1]`
21. Connect `VS_c4 [V]` ↔ `PS2S_c4 [lconn:1]`
22. Connect `VS_c5 [V]` ↔ `PS2S_c5 [lconn:1]`
23. Connect `VS_c6 [V]` ↔ `PS2S_c6 [lconn:1]`
24. Connect `VS_c7 [p]` ↔ `C7 [J]`
25. Connect `VS_c7 [V]` ↔ `PS2S_c7 [lconn:1]`
26. Connect `VS_t1 [V]` ↔ `PS2S_t1 [lconn:1]`
27. Connect `VS_t2 [V]` ↔ `PS2S_t2 [lconn:1]`
28. Connect `VS_t3 [V]` ↔ `PS2S_t3 [lconn:1]`
29. Connect `VS_t4 [V]` ↔ `PS2S_t4 [lconn:1]`
30. Connect `VS_t5 [V]` ↔ `PS2S_t5 [lconn:1]`
31. Connect `VS_t6 [V]` ↔ `PS2S_t6 [lconn:1]`
32. Connect `VS_t7 [p]` ↔ `T7 [J]`
33. Connect `VS_t7 [V]` ↔ `PS2S_t7 [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_b1 [out:1]` → `S2PS_b1 [in:1]`
2. Route `FW_b2 [out:1]` → `S2PS_b2 [in:1]`
3. Route `FW_b3 [out:1]` → `S2PS_b3 [in:1]`
4. Route `FW_b4 [out:1]` → `S2PS_b4 [in:1]`
5. Route `FW_b5 [out:1]` → `S2PS_b5 [in:1]`
6. Route `FW_b6 [out:1]` → `S2PS_b6 [in:1]`
7. Route `FW_b7 [out:1]` → `S2PS_b7 [in:1]`
8. Route `FW_b8 [out:1]` → `S2PS_b8 [in:1]`
9. Route `PS2S_c1 [out:1]` → `log_c1 [in:1]`
10. Route `PS2S_c2 [out:1]` → `log_c2 [in:1]`
11. Route `PS2S_c3 [out:1]` → `log_c3 [in:1]`
12. Route `PS2S_c4 [out:1]` → `log_c4 [in:1]`
13. Route `PS2S_c5 [out:1]` → `log_c5 [in:1]`
14. Route `PS2S_c6 [out:1]` → `log_c6 [in:1]`
15. Route `PS2S_c7 [out:1]` → `log_c7 [in:1]`
16. Route `PS2S_t1 [out:1]` → `log_t1 [in:1]`
17. Route `PS2S_t2 [out:1]` → `log_t2 [in:1]`
18. Route `PS2S_t3 [out:1]` → `log_t3 [in:1]`
19. Route `PS2S_t4 [out:1]` → `log_t4 [in:1]`
20. Route `PS2S_t5 [out:1]` → `log_t5 [in:1]`
21. Route `PS2S_t6 [out:1]` → `log_t6 [in:1]`
22. Route `PS2S_t7 [out:1]` → `log_t7 [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q10_14_parity_glitch_power.slx');
out = sim('q10_14_parity_glitch_power');
```

![Waveform for q10_14_parity_glitch_power](../../../../diagrams/waveforms/q10_14.png)
