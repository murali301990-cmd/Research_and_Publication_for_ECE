# Chapter 11 — Programmable Logic Devices — MATLAB Simulink / Simscape Step-by-Step Circuit Book

Total models in this chapter: **10** (neatly arranged Block Inventory, per-block Mask & Parameter tables, Input & Stimulus details, and step-by-step wiring).

## Table of Contents

- [Q11.1 — `q11_1_pal_macrocell`](models/q11_1_pal_macrocell.md): PAL macrocell: majority function A·B + B·C + A·C, combinational vs registered output, skewed inputs
- [Q11.2 — `q11_2_fpga_rail_inrush`](models/q11_2_fpga_rail_inrush.md): FPGA core rail 1.0 V into 220 uF + 1 A load: regulator soft-start 50 us vs 2 ms, inrush current
- [Q11.3 — `q11_3_fpga_pdn_droop`](models/q11_3_fpga_pdn_droop.md): FPGA 1.0 V core PDN: 0 -> 2 A load step in 5 ns; bulk only vs bulk + 10 x 1 uF MLCC
- [Q11.4 — `q11_4_brownout_reconfig`](models/q11_4_brownout_reconfig.md): 3.3 V board supply drops out for 2 ms (0.5 A load): 100 uF vs 2200 uF bulk; SRAM-FPGA POR at 2.7 V
- [Q11.5 — `q11_5_io_during_config`](models/q11_5_io_during_config.md): FPGA I/O during configuration (weak 30 k pull-up) driving a power MOSFET gate (12 V, 6 ohm heater)
- [Q11.6 — `q11_6_lfsr_period`](models/q11_6_lfsr_period.md): 4-bit LFSR from D flip-flops with XNOR feedback: taps 4,3 (maximal) vs 4,2
- [Q11.7 — `q11_7_lfsr_lockup`](models/q11_7_lfsr_lockup.md): LFSR lock-up: XOR feedback powers up in the all-zeros state and stays there; XNOR feedback runs
- [Q11.8 — `q11_8_prbs_noise`](models/q11_8_prbs_noise.md): 31-bit PRBS (taps 31, 28) at 1 MHz into an RC low-pass (10 k, 1 nF): an analog noise source
- [Q11.9 — `q11_9_lfsr_spread_spectrum`](models/q11_9_lfsr_spread_spectrum.md): 10 MHz clock output (33 ohm, 20 pF): fixed frequency vs LFSR-dithered period (+/-1 %): spectrum peak
- [Q11.10 — `q11_10_coin_cell_bursts`](models/q11_10_coin_cell_bursts.md): Coin cell (3.0 V, 15 ohm) powering a random-byte source: MCU bursts (8 mA, 50 us every 1 ms) vs CPLD (0.15 mA)

---

# Q11.1 — q11_1_pal_macrocell

- **Circuit / Question:** PAL macrocell: majority function A·B + B·C + A·C, combinational vs registered output, skewed inputs
- **Simulink Model File:** [`q11_1_pal_macrocell.slx`](../../../simulations/models/q11_1_pal_macrocell.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch11.m`](../../../simulations/make_waveforms_ch11.m) (`q1`)
- **Reference Waveform:** [`q11_1.png`](../../../diagrams/waveforms/q11_1.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `4e-07` |
| `MaxStep` | `1e-10` |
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
| `FW_clk` | `FromWorkspace` | `VariableName` | `u_clk` |
| `FW_clk` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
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
| `V_clk` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_clk` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_clk` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_clk` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_clk` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_clk` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_clk` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_clk` | `controlled_voltage` | `SchemaVersion` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (33 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `FF` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 2 | `FW_A` | `FromWorkspace` | `FromWorkspace` | — |
| 3 | `FW_B` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `FW_C` | `FromWorkspace` | `FromWorkspace` | — |
| 5 | `FW_clk` | `FromWorkspace` | `FromWorkspace` | — |
| 6 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 7 | `O1` | `cmos_or` | `ee_lib/Integrated Circuits/Logic/CMOS OR` | `A`, `B`, `J` |
| 8 | `O2` | `cmos_or` | `ee_lib/Integrated Circuits/Logic/CMOS OR` | `A`, `B`, `J` |
| 9 | `P1` | `cmos_and` | `ee_lib/Integrated Circuits/Logic/CMOS AND` | `A`, `B`, `J` |
| 10 | `P2` | `cmos_and` | `ee_lib/Integrated Circuits/Logic/CMOS AND` | `A`, `B`, `J` |
| 11 | `P3` | `cmos_and` | `ee_lib/Integrated Circuits/Logic/CMOS AND` | `A`, `B`, `J` |
| 12 | `PS2S_clk` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 13 | `PS2S_f` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 14 | `PS2S_q` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 15 | `Rs_A` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 16 | `Rs_B` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 17 | `Rs_C` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 18 | `Rs_clk` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 19 | `S2PS_A` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 20 | `S2PS_B` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 21 | `S2PS_C` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 22 | `S2PS_clk` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 23 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 24 | `VS_clk` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 25 | `VS_f` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 26 | `VS_q` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 27 | `V_A` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 28 | `V_B` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 29 | `V_C` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 30 | `V_clk` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 31 | `log_clk` | `ToWorkspace` | `ToWorkspace` | — |
| 32 | `log_f` | `ToWorkspace` | `ToWorkspace` | — |
| 33 | `log_q` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `FF` — `DFlipFlop`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/D Flip-Flop`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.DFlipFlop` |
| `ComponentPath` | `ee.ic.logic.DFlipFlop` |
| `ComponentVariants` | `["ee.ic.logic.DFlipFlop"]` |
| `ComponentVariantNames` | `["DFlipFlop"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `edgeTrigger` | `ee.enum.ic.edgeTrigger.rising 1` |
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
| `tSetup` | `2 ns` |
| `tHold` | `1 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 2. `FW_A` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_A` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 3. `FW_B` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_B` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 4. `FW_C` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_C` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 5. `FW_clk` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_clk` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 6. `GND` — `reference`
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

#### 7. `O1` — `cmos_or`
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
| `Delay` | `3 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 8. `O2` — `cmos_or`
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
| `Delay` | `3 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 9. `P1` — `cmos_and`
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
| `Delay` | `3 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 10. `P2` — `cmos_and`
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
| `Delay` | `3 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 11. `P3` — `cmos_and`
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
| `Delay` | `3 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 12. `PS2S_clk` — `PS-Simulink Converter`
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

#### 13. `PS2S_f` — `PS-Simulink Converter`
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

#### 14. `PS2S_q` — `PS-Simulink Converter`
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

#### 15. `Rs_A` — `resistor`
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

#### 16. `Rs_B` — `resistor`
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

#### 17. `Rs_C` — `resistor`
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

#### 18. `Rs_clk` — `resistor`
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

#### 19. `S2PS_A` — `Simulink-PS Converter`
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

#### 20. `S2PS_B` — `Simulink-PS Converter`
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

#### 21. `S2PS_C` — `Simulink-PS Converter`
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

#### 22. `S2PS_clk` — `Simulink-PS Converter`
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

#### 23. `Solver` — `Solver Configuration`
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

#### 24. `VS_clk` — `voltage`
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

#### 25. `VS_f` — `voltage`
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

#### 26. `VS_q` — `voltage`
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

#### 27. `V_A` — `controlled_voltage`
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

#### 28. `V_B` — `controlled_voltage`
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

#### 29. `V_C` — `controlled_voltage`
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

#### 30. `V_clk` — `controlled_voltage`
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

#### 31. `log_clk` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `clk` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 32. `log_f` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `f` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 33. `log_q` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `q` |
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
8. Connect `P1 [J]` ↔ `O1 [A]`
9. Connect `P2 [J]` ↔ `O1 [B]`
10. Connect `O1 [J]` ↔ `O2 [A]`
11. Connect `P3 [J]` ↔ `O2 [B]`
12. Connect `S2PS_clk [rconn:1]` ↔ `V_clk [vT]`
13. Connect `V_clk [p]` ↔ `Rs_clk [p]`
14. Connect `VS_f [V]` ↔ `PS2S_f [lconn:1]`
15. Connect `VS_q [p]` ↔ `FF [Q]`
16. Connect `VS_q [V]` ↔ `PS2S_q [lconn:1]`
17. Connect `VS_clk [V]` ↔ `PS2S_clk [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_A [out:1]` → `S2PS_A [in:1]`
2. Route `FW_B [out:1]` → `S2PS_B [in:1]`
3. Route `FW_C [out:1]` → `S2PS_C [in:1]`
4. Route `FW_clk [out:1]` → `S2PS_clk [in:1]`
5. Route `PS2S_f [out:1]` → `log_f [in:1]`
6. Route `PS2S_q [out:1]` → `log_q [in:1]`
7. Route `PS2S_clk [out:1]` → `log_clk [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q11_1_pal_macrocell.slx');
out = sim('q11_1_pal_macrocell');
```

![Waveform for q11_1_pal_macrocell](../../../diagrams/waveforms/q11_1.png)

---

# Q11.2 — q11_2_fpga_rail_inrush

- **Circuit / Question:** FPGA core rail 1.0 V into 220 uF + 1 A load: regulator soft-start 50 us vs 2 ms, inrush current
- **Simulink Model File:** [`q11_2_fpga_rail_inrush.slx`](../../../simulations/models/q11_2_fpga_rail_inrush.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch11.m`](../../../simulations/make_waveforms_ch11.m) (`q2`)
- **Reference Waveform:** [`q11_2.png`](../../../diagrams/waveforms/q11_2.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.004` |
| `MaxStep` | `1e-6` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_va` | `FromWorkspace` | `VariableName` | `u_va` |
| `FW_va` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_vb` | `FromWorkspace` | `VariableName` | `u_vb` |
| `FW_vb` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Va` | `controlled_voltage` | `BlockRotation` | `270` |
| `Va` | `controlled_voltage` | `BlockMirror` | `on` |
| `Va` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Va` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Va` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Va` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Va` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Va` | `controlled_voltage` | `SchemaVersion` | `1` |
| `Vb` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vb` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vb` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vb` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vb` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vb` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vb` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vb` | `controlled_voltage` | `SchemaVersion` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (26 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Ca` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Cb` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `FW_va` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `FW_vb` | `FromWorkspace` | `FromWorkspace` | — |
| 5 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 6 | `IS_ia` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 7 | `IS_ib` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 8 | `PS2S_ia` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 9 | `PS2S_ib` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 10 | `PS2S_va` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 11 | `PS2S_vb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 12 | `RLa` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 13 | `RLb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 14 | `Rsa` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 15 | `Rsb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 16 | `S2PS_va` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 17 | `S2PS_vb` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 18 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 19 | `VS_va` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 20 | `VS_vb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 21 | `Va` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 22 | `Vb` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 23 | `log_ia` | `ToWorkspace` | `ToWorkspace` | — |
| 24 | `log_ib` | `ToWorkspace` | `ToWorkspace` | — |
| 25 | `log_va` | `ToWorkspace` | `ToWorkspace` | — |
| 26 | `log_vb` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Ca` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.00022 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 2. `Cb` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.00022 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 3. `FW_va` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_va` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 4. `FW_vb` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_vb` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 5. `GND` — `reference`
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

#### 6. `IS_ia` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 7. `IS_ib` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 8. `PS2S_ia` — `PS-Simulink Converter`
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
| `Unit` | `A` |
| `AffineConversion` | `off` |

#### 9. `PS2S_ib` — `PS-Simulink Converter`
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
| `Unit` | `A` |
| `AffineConversion` | `off` |

#### 10. `PS2S_va` — `PS-Simulink Converter`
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

#### 11. `PS2S_vb` — `PS-Simulink Converter`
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

#### 12. `RLa` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 13. `RLb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 14. `Rsa` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `0.01 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 15. `Rsb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `0.01 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 16. `S2PS_va` — `Simulink-PS Converter`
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

#### 17. `S2PS_vb` — `Simulink-PS Converter`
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

#### 18. `Solver` — `Solver Configuration`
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

#### 19. `VS_va` — `voltage`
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

#### 20. `VS_vb` — `voltage`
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

#### 21. `Va` — `controlled_voltage`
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

#### 22. `Vb` — `controlled_voltage`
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

#### 23. `log_ia` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ia` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 24. `log_ib` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ib` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 25. `log_va` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `va` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 26. `log_vb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `GND [V]`
2. Connect `S2PS_va [rconn:1]` ↔ `Va [vT]`
3. Connect `Va [p]` ↔ `IS_ia [p]`
4. Connect `IS_ia [n]` ↔ `Rsa [p]`
5. Connect `IS_ia [I]` ↔ `PS2S_ia [lconn:1]`
6. Connect `Rsa [n]` ↔ `RLa [p]`, `Ca [p]`
7. Connect `VS_va [V]` ↔ `PS2S_va [lconn:1]`
8. Connect `S2PS_vb [rconn:1]` ↔ `Vb [vT]`
9. Connect `Vb [p]` ↔ `IS_ib [p]`
10. Connect `IS_ib [n]` ↔ `Rsb [p]`
11. Connect `IS_ib [I]` ↔ `PS2S_ib [lconn:1]`
12. Connect `Rsb [n]` ↔ `RLb [p]`, `Cb [p]`
13. Connect `VS_vb [V]` ↔ `PS2S_vb [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_va [out:1]` → `S2PS_va [in:1]`
2. Route `PS2S_ia [out:1]` → `log_ia [in:1]`
3. Route `PS2S_va [out:1]` → `log_va [in:1]`
4. Route `FW_vb [out:1]` → `S2PS_vb [in:1]`
5. Route `PS2S_ib [out:1]` → `log_ib [in:1]`
6. Route `PS2S_vb [out:1]` → `log_vb [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q11_2_fpga_rail_inrush.slx');
out = sim('q11_2_fpga_rail_inrush');
```

![Waveform for q11_2_fpga_rail_inrush](../../../diagrams/waveforms/q11_2.png)

---

# Q11.3 — q11_3_fpga_pdn_droop

- **Circuit / Question:** FPGA 1.0 V core PDN: 0 -> 2 A load step in 5 ns; bulk only vs bulk + 10 x 1 uF MLCC
- **Simulink Model File:** [`q11_3_fpga_pdn_droop.slx`](../../../simulations/models/q11_3_fpga_pdn_droop.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch11.m`](../../../simulations/make_waveforms_ch11.m) (`q3`)
- **Reference Waveform:** [`q11_3.png`](../../../diagrams/waveforms/q11_3.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `6e-06` |
| `MaxStep` | `5e-10` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_il` | `FromWorkspace` | `VariableName` | `u_il` |
| `FW_il` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Ila` | `controlled_current` | `BlockRotation` | `270` |
| `Ila` | `controlled_current` | `BlockMirror` | `on` |
| `Ila` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Ila` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Ila` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Ila` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Ila` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Ila` | `controlled_current` | `SchemaVersion` | `1` |
| `Ilb` | `controlled_current` | `BlockRotation` | `270` |
| `Ilb` | `controlled_current` | `BlockMirror` | `on` |
| `Ilb` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Ilb` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Ilb` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Ilb` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Ilb` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Ilb` | `controlled_current` | `SchemaVersion` | `1` |
| `Va` | `dc_voltage` | `BlockRotation` | `270` |
| `Va` | `dc_voltage` | `BlockMirror` | `on` |
| `Va` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Va` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Va` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Va` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Va` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Va` | `dc_voltage` | `SchemaVersion` | `1` |
| `Va` | `dc_voltage` | `v0` | `1.0 V` |
| `Vb` | `dc_voltage` | `BlockRotation` | `270` |
| `Vb` | `dc_voltage` | `BlockMirror` | `on` |
| `Vb` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vb` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vb` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vb` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vb` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vb` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vb` | `dc_voltage` | `v0` | `1.0 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (33 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Cba` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Cbb` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `Cda` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 4 | `Cdb` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 5 | `Cm` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 6 | `FW_il` | `FromWorkspace` | `FromWorkspace` | — |
| 7 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 8 | `Ila` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 9 | `Ilb` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 10 | `Lba` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 11 | `Lbb` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 12 | `Lm` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 13 | `Lpa` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 14 | `Lpb` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 15 | `Lva` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 16 | `Lvb` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 17 | `PS2S_va` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 18 | `PS2S_vb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 19 | `Rba` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 20 | `Rbb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 21 | `Rm` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 22 | `Rpa` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 23 | `Rpb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 24 | `Rva` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 25 | `Rvb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 26 | `S2PS_il` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 27 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 28 | `VS_va` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 29 | `VS_vb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 30 | `Va` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 31 | `Vb` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 32 | `log_va` | `ToWorkspace` | `ToWorkspace` | — |
| 33 | `log_vb` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Cba` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.00047 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `1 V` |

#### 2. `Cbb` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.00047 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `1 V` |

#### 3. `Cda` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `2e-07 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `1 V` |

#### 4. `Cdb` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `2e-07 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `1 V` |

#### 5. `Cm` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `3e-05 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `1 V` |

#### 6. `FW_il` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_il` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 7. `GND` — `reference`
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

#### 8. `Ila` — `controlled_current`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Current Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `ComponentVariantNames` | `["controlled_current"]` |
| `SchemaVersion` | `1` |

#### 9. `Ilb` — `controlled_current`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Current Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `ComponentVariantNames` | `["controlled_current"]` |
| `SchemaVersion` | `1` |

#### 10. `Lba` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `3e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_specify` | `on` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 11. `Lbb` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `3e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_specify` | `on` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 12. `Lm` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `0.017e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_specify` | `on` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 13. `Lpa` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `0.1e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_specify` | `on` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 14. `Lpb` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `0.1e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_specify` | `on` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 15. `Lva` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `50e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_specify` | `on` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 16. `Lvb` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `50e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_specify` | `on` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 17. `PS2S_va` — `PS-Simulink Converter`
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

#### 18. `PS2S_vb` — `PS-Simulink Converter`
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

#### 19. `Rba` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `0.01 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 20. `Rbb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `0.01 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 21. `Rm` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `0.00017 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 22. `Rpa` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `0.0005 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 23. `Rpb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `0.0005 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 24. `Rva` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `0.002 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 25. `Rvb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `0.002 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 26. `S2PS_il` — `Simulink-PS Converter`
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
| `Unit` | `A` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 27. `Solver` — `Solver Configuration`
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

#### 28. `VS_va` — `voltage`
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

#### 29. `VS_vb` — `voltage`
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

#### 30. `Va` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `1.0 V` |

#### 31. `Vb` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `1.0 V` |

#### 32. `log_va` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `va` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 33. `log_vb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `GND [V]`
2. Connect `Va [p]` ↔ `Rva [p]`
3. Connect `Rva [n]` ↔ `Lva [p]`
4. Connect `Rba [n]` ↔ `Lba [p]`
5. Connect `Lba [n]` ↔ `Cba [p]`
6. Connect `Rpa [n]` ↔ `Lpa [p]`
7. Connect `VS_va [V]` ↔ `PS2S_va [lconn:1]`
8. Connect `Vb [p]` ↔ `Rvb [p]`
9. Connect `Rvb [n]` ↔ `Lvb [p]`
10. Connect `Rbb [n]` ↔ `Lbb [p]`
11. Connect `Lbb [n]` ↔ `Cbb [p]`
12. Connect `Rpb [n]` ↔ `Lpb [p]`
13. Connect `Rm [n]` ↔ `Lm [p]`
14. Connect `Lm [n]` ↔ `Cm [p]`
15. Connect `VS_vb [V]` ↔ `PS2S_vb [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_il [out:1]` → `S2PS_il [in:1]`
2. Route `PS2S_va [out:1]` → `log_va [in:1]`
3. Route `PS2S_vb [out:1]` → `log_vb [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q11_3_fpga_pdn_droop.slx');
out = sim('q11_3_fpga_pdn_droop');
```

![Waveform for q11_3_fpga_pdn_droop](../../../diagrams/waveforms/q11_3.png)

---

# Q11.4 — q11_4_brownout_reconfig

- **Circuit / Question:** 3.3 V board supply drops out for 2 ms (0.5 A load): 100 uF vs 2200 uF bulk; SRAM-FPGA POR at 2.7 V
- **Simulink Model File:** [`q11_4_brownout_reconfig.slx`](../../../simulations/models/q11_4_brownout_reconfig.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch11.m`](../../../simulations/make_waveforms_ch11.m) (`q4`)
- **Reference Waveform:** [`q11_4.png`](../../../diagrams/waveforms/q11_4.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.08` |
| `MaxStep` | `2e-6` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_sw` | `FromWorkspace` | `VariableName` | `u_sw` |
| `FW_sw` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Va` | `dc_voltage` | `BlockRotation` | `270` |
| `Va` | `dc_voltage` | `BlockMirror` | `on` |
| `Va` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Va` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Va` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Va` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Va` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Va` | `dc_voltage` | `SchemaVersion` | `1` |
| `Va` | `dc_voltage` | `v0` | `3.3 V` |
| `Vb` | `dc_voltage` | `BlockRotation` | `270` |
| `Vb` | `dc_voltage` | `BlockMirror` | `on` |
| `Vb` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vb` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vb` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vb` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vb` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vb` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vb` | `dc_voltage` | `v0` | `3.3 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (20 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Ca` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Cb` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `Da` | `pwl_diode` | `fl_lib/Electrical/Electrical Elements/Diode` | `p`, `n` |
| 4 | `Db` | `pwl_diode` | `fl_lib/Electrical/Electrical Elements/Diode` | `p`, `n` |
| 5 | `FW_sw` | `FromWorkspace` | `FromWorkspace` | — |
| 6 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 7 | `PS2S_va` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `PS2S_vb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 9 | `RLa` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 10 | `RLb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 11 | `S2PS_sw` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 12 | `Sa` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 13 | `Sb` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 14 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 15 | `VS_va` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 16 | `VS_vb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 17 | `Va` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 18 | `Vb` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 19 | `log_va` | `ToWorkspace` | `ToWorkspace` | — |
| 20 | `log_vb` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Ca` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.0001 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 2. `Cb` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.0022 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 3. `Da` — `pwl_diode`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Diode`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.pwl_diode` |
| `ComponentPath` | `foundation.electrical.elements.pwl_diode` |
| `ComponentVariants` | `["foundation.electrical.elements.pwl_diode"]` |
| `ComponentVariantNames` | `["pwl_diode"]` |
| `SchemaVersion` | `1` |
| `Vf` | `0.01 V` |
| `Ron` | `0.01 Ohm` |
| `Goff` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 4. `Db` — `pwl_diode`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Diode`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.pwl_diode` |
| `ComponentPath` | `foundation.electrical.elements.pwl_diode` |
| `ComponentVariants` | `["foundation.electrical.elements.pwl_diode"]` |
| `ComponentVariantNames` | `["pwl_diode"]` |
| `SchemaVersion` | `1` |
| `Vf` | `0.01 V` |
| `Ron` | `0.01 Ohm` |
| `Goff` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 5. `FW_sw` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_sw` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 6. `GND` — `reference`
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

#### 7. `PS2S_va` — `PS-Simulink Converter`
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

#### 8. `PS2S_vb` — `PS-Simulink Converter`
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

#### 9. `RLa` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `6.6 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 10. `RLb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `6.6 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 11. `S2PS_sw` — `Simulink-PS Converter`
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
| `Unit` | `1` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 12. `Sa` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `0.02 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 13. `Sb` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `0.02 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 14. `Solver` — `Solver Configuration`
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

#### 15. `VS_va` — `voltage`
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

#### 16. `VS_vb` — `voltage`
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

#### 17. `Va` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `3.3 V` |

#### 18. `Vb` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `3.3 V` |

#### 19. `log_va` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `va` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 20. `log_vb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `GND [V]`
2. Connect `Va [p]` ↔ `Sa [p]`
3. Connect `Sa [n]` ↔ `Da [p]`
4. Connect `Da [n]` ↔ `RLa [p]`, `Ca [p]`
5. Connect `VS_va [V]` ↔ `PS2S_va [lconn:1]`
6. Connect `Vb [p]` ↔ `Sb [p]`
7. Connect `Sb [n]` ↔ `Db [p]`
8. Connect `Db [n]` ↔ `RLb [p]`, `Cb [p]`
9. Connect `VS_vb [V]` ↔ `PS2S_vb [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_sw [out:1]` → `S2PS_sw [in:1]`
2. Route `PS2S_va [out:1]` → `log_va [in:1]`
3. Route `PS2S_vb [out:1]` → `log_vb [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q11_4_brownout_reconfig.slx');
out = sim('q11_4_brownout_reconfig');
```

![Waveform for q11_4_brownout_reconfig](../../../diagrams/waveforms/q11_4.png)

---

# Q11.5 — q11_5_io_during_config

- **Circuit / Question:** FPGA I/O during configuration (weak 30 k pull-up) driving a power MOSFET gate (12 V, 6 ohm heater)
- **Simulink Model File:** [`q11_5_io_during_config.slx`](../../../simulations/models/q11_5_io_during_config.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch11.m`](../../../simulations/make_waveforms_ch11.m) (`q5`)
- **Reference Waveform:** [`q11_5.png`](../../../diagrams/waveforms/q11_5.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.3` |
| `MaxStep` | `1e-4` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_lo` | `FromWorkspace` | `VariableName` | `u_lo` |
| `FW_lo` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_pu` | `FromWorkspace` | `VariableName` | `u_pu` |
| `FW_pu` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `V12` | `dc_voltage` | `BlockRotation` | `270` |
| `V12` | `dc_voltage` | `BlockMirror` | `on` |
| `V12` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `V12` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `V12` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `V12` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `V12` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `V12` | `dc_voltage` | `SchemaVersion` | `1` |
| `V12` | `dc_voltage` | `v0` | `12 V` |
| `V33` | `dc_voltage` | `BlockRotation` | `270` |
| `V33` | `dc_voltage` | `BlockMirror` | `on` |
| `V33` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `V33` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `V33` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `V33` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `V33` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `V33` | `dc_voltage` | `SchemaVersion` | `1` |
| `V33` | `dc_voltage` | `v0` | `3.3 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (35 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `FW_lo` | `FromWorkspace` | `FromWorkspace` | — |
| 2 | `FW_pu` | `FromWorkspace` | `FromWorkspace` | — |
| 3 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 4 | `IS_ia` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 5 | `IS_ib` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 6 | `PS2S_ga` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 7 | `PS2S_gb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `PS2S_ia` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 9 | `PS2S_ib` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 10 | `Qa` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 11 | `Qb` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 12 | `RHa` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 13 | `RHb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 14 | `Rga` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 15 | `Rgb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 16 | `Rloa` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 17 | `Rlob` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 18 | `Rpd` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 19 | `Rpua` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 20 | `Rpub` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 21 | `S2PS_lo` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 22 | `S2PS_pu` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 23 | `Sloa` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 24 | `Slob` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 25 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 26 | `Spua` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 27 | `Spub` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 28 | `V12` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 29 | `V33` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 30 | `VS_ga` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 31 | `VS_gb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 32 | `log_ga` | `ToWorkspace` | `ToWorkspace` | — |
| 33 | `log_gb` | `ToWorkspace` | `ToWorkspace` | — |
| 34 | `log_ia` | `ToWorkspace` | `ToWorkspace` | — |
| 35 | `log_ib` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `FW_lo` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_lo` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 2. `FW_pu` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_pu` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 3. `GND` — `reference`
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

#### 4. `IS_ia` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 5. `IS_ib` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 6. `PS2S_ga` — `PS-Simulink Converter`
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

#### 7. `PS2S_gb` — `PS-Simulink Converter`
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

#### 8. `PS2S_ia` — `PS-Simulink Converter`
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
| `Unit` | `A` |
| `AffineConversion` | `off` |

#### 9. `PS2S_ib` — `PS-Simulink Converter`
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
| `Unit` | `A` |
| `AffineConversion` | `off` |

#### 10. `Qa` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/N-Channel MOSFET`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.n_mosfet` |
| `ComponentPath` | `ee.semiconductors.n_mosfet` |
| `ComponentVariants` | `["ee.semiconductors.n_mosfet","ee.semiconductors.n_mosfet_thermal","ee.semiconductors.sp_nmos","ee.semiconductors.sp_nmos_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:n_mosfet_sscx:thresholdbased","physmod:ee:library:comments:semiconductors:n_mosfet_sscx:thresholdbasedWithThermal","physmod:ee:library:comments:semiconductors:n_mosfet_sscx:surfacepotentialbased","physmod:ee:library:comments:semiconductors:n_mosfet_sscx:surfacepotentialbasedWithThermal"]` |
| `SchemaVersion` | `1` |
| `paramTerminal` | `ee.enum.mosfet.numberOfTerminals.three 1` |
| `parameterization` | `ee.enum.mosfet.parameterization.datasheet 1` |
| `Beta` | `5.0 A/V^2` |
| `Rds` | `0.03 Ohm` |
| `Id` | `5 A` |
| `Vgs` | `4.5 V` |
| `Vth` | `1.5 V` |
| `Vth0` | `1.7 V` |
| `lam` | `0 1/V` |
| `gamma_vth` | `0.5 V^(1/2)` |
| `phib` | `0.5 V` |
| `Vth1` | `1.9071 V` |
| `Vbs1` | `-1 V` |
| `Vth2` | `2.066 V` |
| `Vbs2` | `-2 V` |
| `Tmeas` | `25 degC` |
| `Vgs_vec` | `[-1, -.5, 2, 3, 4, 5] V` |
| `Vds_vec` | `[0, 2, 4, 8, 12, 16, 20] V` |
| `Vbs_vec` | `[0, -4, -6, -12] V` |
| `T_vec` | `[25, 125] degC` |
| `Vth_vec` | `[.4, 1.2, 1.4, 1.45] V` |
| `Vth_mat` | `[.4, .35; 1.2, 1.15; 1.4, 1.35; 1.45, 1.4] V` |
| `Ids_mat` | `[0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0; 0, .003, .0038, .0043, .0046, .0048, .0049; 0, .0055, .008, .009, .0095, .01, .0101; 0, .0115, .016, .018, .019, .0195, .02; 0, .0152, .0225, .0265, .028, .0295, .03] A` |
| `Ids_mat0` | `[0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0; 0, .003, .0038, .0043, .0046, .0048, .0049; 0, .0055, .008, .009, .0095, .01, .0101; 0, .0115, .016, .018, .019, .0195, .02; 0, .0152, .0225, .0265, .028, .0295, .03] A` |
| `Ids_mat_3D` | `zeros(6, 7, 2) A` |
| `Ids_mat_3D0` | `zeros(6, 7, 2) A` |
| `IV_table_symmetry` | `ee.enum.mosfet.symmetricNIV.no 1` |
| `RS` | `0.0001 Ohm` |
| `RD` | `0.01 Ohm` |
| `RB` | `0.001 Ohm` |
| `LeadRs` | `0 Ohm` |
| `LeadRd` | `0 Ohm` |
| `LeadRg` | `0 Ohm` |
| `LeadRb` | `0 Ohm` |
| `LS` | `0 nH` |
| `LD` | `0 nH` |
| `LG` | `0 nH` |
| `LB` | `0 nH` |
| `C_param` | `ee.enum.mosfet.capacitanceParam.fixedciss 1` |
| `C_GS` | `270 pF` |
| `C_GD` | `80 pF` |
| `C_GB` | `0 pF` |
| `C_DS` | `0 pF` |
| `C_iss` | `2000 pF` |
| `C_rss` | `200 pF` |
| `C_oss` | `0 pF` |
| `C_iss_vec` | `[720, 700, 590, 470, 390, 310] pF` |
| `C_rss_vec` | `[450, 400, 300, 190, 95, 55] pF` |
| `C_oss_vec` | `[900, 810, 690, 420, 270, 170] pF` |
| `C_GS_vec` | `[270, 300, 290, 280, 295, 255] pF` |
| `C_GD_vec` | `[450, 400, 300, 190, 95, 55] pF` |
| `C_GB_vec` | `[270, 300, 290, 280, 295, 255] pF` |
| `C_Vgs_vec` | `0 V` |
| `C_DS_vec` | `[450, 410, 390, 230, 175, 115] pF` |
| `C_Vds_vec` | `[.1, .3, 1, 3, 10, 30] V` |
| `V_GS_for_cap_data` | `0 V` |
| `charge_linearity_param` | `ee.enum.mosfet.cgdLinearity.constant 1` |
| `C_OX` | `200 pF` |
| `V_C_OX` | `-0.5 V` |
| `charge_linearity_param_vgb` | `ee.enum.mosfet.cgbLinearity.instantly 1` |
| `charge_linearity_param_with_vgb` | `ee.enum.mosfet.cgbLinearityWithSeparateCgb.instantly 1` |
| `Di_param` | `ee.enum.mosfet.diodeParam.no 1` |
| `IsDiode` | `1e-12 A` |
| `Vbi` | `0.6 V` |
| `n` | `1 1` |
| `Cj0Diode` | `0 pF` |
| `TT` | `50e-9 s` |
| `Tmeas_dio` | `25 degC` |
| `TableTypeNoT` | `ee.enum.mosfet.tableType.IfMat 1` |
| `TableType` | `ee.enum.diode.tableType.IfMat 1` |
| `IfVec` | `[.07, .12, .19, 1.75, 4.24, 7.32, 11.2] A` |
| `IfMat` | `[.07, .12, .19, 1.75, 4.24, 7.32, 11.2; .16, .3, .72, 2.14, 4.02, 6.35, 9.12] A` |
| `VfVecV` | `[.9, 1.15, 1.25, 1.5, 1.75, 2.17, 2.6, 2.85] V` |
| `VfMatV` | `[.9, 1.15, 1.25, 1.5, 1.75, 2.17, 2.6, 2.85; .58, .68, .75, 1.1, 1.38, 1.77, 2.27, 2.7] V` |
| `TjVec` | `[25, 125] degC` |
| `VfVec` | `[.5, .7, .9, 1.3, 1.7, 2.1, 2.5] V` |
| `IfVecV` | `[.1, .2, .5, 1, 2, 4, 7, 10] A` |
| `diode_Goff` | `1e-12 1/Ohm` |
| `prmDatasheet` | `ee.enum.temperatureParameterization.none 1` |
| `prmEquCoeff` | `ee.enum.temperatureParameterization.none 1` |
| `dVth_dT` | `-6 mV/K` |
| `dVth0_dT` | `-6 mV/K` |
| `Rds_T2` | `0.037 Ohm` |
| `BEXDatasheet` | `-1.5 1` |
| `BEXEquCoeff` | `-1.5 1` |
| `etaisDatasheet` | `3 1` |
| `etaisEquCoeff` | `3 1` |
| `Tmeas2` | `125 degC` |
| `etaisTabulated` | `3 1` |
| `TdeviceDatasheet` | `25 degC` |
| `TdeviceEquCoeff` | `25 degC` |
| `TdeviceTabulated` | `25 degC` |
| `i_g` | `0 A` |
| `i_d` | `0 A` |
| `i_b` | `0 A` |
| `voltage_gs` | `0 V` |
| `voltage_ds` | `0 V` |
| `voltage_bs` | `0 V` |
| `v_Cgs_priority` | `High` |
| `v_Cgs` | `0 V` |
| `v_Cds_priority` | `High` |
| `v_Cds` | `0 V` |
| `v_Cbs_priority` | `High` |
| `v_Cbs` | `0 V` |
| `thermal_network_parameterization` | `ee.enum.thermalNetworkTopology.junctionCase 1` |
| `Rth` | `[0, 10] K/W` |
| `Rth_Cauer` | `[1, 3, 10] K/W` |
| `Rth_Foster` | `[.08, .14, .22, .16] K/W` |
| `thermal_mass_parameterization` | `ee.enum.thermalNetwork.timeconstant 1` |
| `thermal_mass` | `[0, 1] J/K` |
| `thermal_mass_Cauer` | `[.1, .3, 1] J/K` |
| `thermal_mass_Foster` | `[.001, .005, .05, .5] J/K` |
| `thermal_time_constant` | `[0, 10] s` |
| `thermal_time_constant_Cauer` | `[1, 3, 10] s` |
| `thermal_time_constant_Foster` | `[7e-05, .0007, .01, .08] s` |
| `thermal_mass_initial_temperatures` | `[25, 25] degC` |
| `thermal_mass_initial_temperatures_Cauer` | `[25, 25, 25] degC` |
| `Tvec_initial_Foster` | `[25, 25, 25, 25] degC` |
| `betaref` | `18 A/V^2` |
| `Vfbref` | `-1.1 V` |
| `gamma` | `3.5 V^(1/2)` |
| `phib2ref` | `1 V` |
| `thesatref` | `0.4 1/V` |
| `alpha` | `0 1` |
| `Vp` | `5e-2 V` |
| `thesrref` | `0 1/V` |
| `m` | `8 1` |
| `Tref` | `25 degC` |
| `Rsref` | `2e-3 Ohm` |
| `Rdref` | `0.17 Ohm` |
| `Rgref` | `8.4 Ohm` |
| `Rbref` | `2e-3 Ohm` |
| `Cox` | `1500 pF` |
| `Cgso` | `100 pF` |
| `Cgdo` | `14 pF` |
| `Isref` | `5.2e-13 A` |
| `Cj0` | `480 pF` |
| `Tprm` | `ee.enum.temperatureParameterization.none 1` |
| `etabet` | `1.3 1` |
| `Stvfb` | `5e-4 V/K` |
| `Stphib` | `-8.5e-4 V/K` |
| `etasat` | `1.04 1` |
| `etasr` | `0.65 1` |
| `etar` | `0.95 1` |
| `etais` | `3 1` |
| `Tsim` | `25 degC` |
| `Ig` | `0 A` |
| `Ids` | `0 A` |
| `Ib` | `0 A` |
| `V_gs` | `0 V` |
| `V_ds` | `0 V` |
| `V_bs` | `0 V` |
| `QGoverCox` | `0 V` |
| `QDoverCox` | `0 V` |
| `QBoverCox` | `0 V` |
| `T0` | `[25, 25] degC` |
| `T0_Cauer` | `[25, 25, 25] degC` |

#### 11. `Qb` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/N-Channel MOSFET`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.n_mosfet` |
| `ComponentPath` | `ee.semiconductors.n_mosfet` |
| `ComponentVariants` | `["ee.semiconductors.n_mosfet","ee.semiconductors.n_mosfet_thermal","ee.semiconductors.sp_nmos","ee.semiconductors.sp_nmos_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:n_mosfet_sscx:thresholdbased","physmod:ee:library:comments:semiconductors:n_mosfet_sscx:thresholdbasedWithThermal","physmod:ee:library:comments:semiconductors:n_mosfet_sscx:surfacepotentialbased","physmod:ee:library:comments:semiconductors:n_mosfet_sscx:surfacepotentialbasedWithThermal"]` |
| `SchemaVersion` | `1` |
| `paramTerminal` | `ee.enum.mosfet.numberOfTerminals.three 1` |
| `parameterization` | `ee.enum.mosfet.parameterization.datasheet 1` |
| `Beta` | `5.0 A/V^2` |
| `Rds` | `0.03 Ohm` |
| `Id` | `5 A` |
| `Vgs` | `4.5 V` |
| `Vth` | `1.5 V` |
| `Vth0` | `1.7 V` |
| `lam` | `0 1/V` |
| `gamma_vth` | `0.5 V^(1/2)` |
| `phib` | `0.5 V` |
| `Vth1` | `1.9071 V` |
| `Vbs1` | `-1 V` |
| `Vth2` | `2.066 V` |
| `Vbs2` | `-2 V` |
| `Tmeas` | `25 degC` |
| `Vgs_vec` | `[-1, -.5, 2, 3, 4, 5] V` |
| `Vds_vec` | `[0, 2, 4, 8, 12, 16, 20] V` |
| `Vbs_vec` | `[0, -4, -6, -12] V` |
| `T_vec` | `[25, 125] degC` |
| `Vth_vec` | `[.4, 1.2, 1.4, 1.45] V` |
| `Vth_mat` | `[.4, .35; 1.2, 1.15; 1.4, 1.35; 1.45, 1.4] V` |
| `Ids_mat` | `[0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0; 0, .003, .0038, .0043, .0046, .0048, .0049; 0, .0055, .008, .009, .0095, .01, .0101; 0, .0115, .016, .018, .019, .0195, .02; 0, .0152, .0225, .0265, .028, .0295, .03] A` |
| `Ids_mat0` | `[0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0; 0, .003, .0038, .0043, .0046, .0048, .0049; 0, .0055, .008, .009, .0095, .01, .0101; 0, .0115, .016, .018, .019, .0195, .02; 0, .0152, .0225, .0265, .028, .0295, .03] A` |
| `Ids_mat_3D` | `zeros(6, 7, 2) A` |
| `Ids_mat_3D0` | `zeros(6, 7, 2) A` |
| `IV_table_symmetry` | `ee.enum.mosfet.symmetricNIV.no 1` |
| `RS` | `0.0001 Ohm` |
| `RD` | `0.01 Ohm` |
| `RB` | `0.001 Ohm` |
| `LeadRs` | `0 Ohm` |
| `LeadRd` | `0 Ohm` |
| `LeadRg` | `0 Ohm` |
| `LeadRb` | `0 Ohm` |
| `LS` | `0 nH` |
| `LD` | `0 nH` |
| `LG` | `0 nH` |
| `LB` | `0 nH` |
| `C_param` | `ee.enum.mosfet.capacitanceParam.fixedciss 1` |
| `C_GS` | `270 pF` |
| `C_GD` | `80 pF` |
| `C_GB` | `0 pF` |
| `C_DS` | `0 pF` |
| `C_iss` | `2000 pF` |
| `C_rss` | `200 pF` |
| `C_oss` | `0 pF` |
| `C_iss_vec` | `[720, 700, 590, 470, 390, 310] pF` |
| `C_rss_vec` | `[450, 400, 300, 190, 95, 55] pF` |
| `C_oss_vec` | `[900, 810, 690, 420, 270, 170] pF` |
| `C_GS_vec` | `[270, 300, 290, 280, 295, 255] pF` |
| `C_GD_vec` | `[450, 400, 300, 190, 95, 55] pF` |
| `C_GB_vec` | `[270, 300, 290, 280, 295, 255] pF` |
| `C_Vgs_vec` | `0 V` |
| `C_DS_vec` | `[450, 410, 390, 230, 175, 115] pF` |
| `C_Vds_vec` | `[.1, .3, 1, 3, 10, 30] V` |
| `V_GS_for_cap_data` | `0 V` |
| `charge_linearity_param` | `ee.enum.mosfet.cgdLinearity.constant 1` |
| `C_OX` | `200 pF` |
| `V_C_OX` | `-0.5 V` |
| `charge_linearity_param_vgb` | `ee.enum.mosfet.cgbLinearity.instantly 1` |
| `charge_linearity_param_with_vgb` | `ee.enum.mosfet.cgbLinearityWithSeparateCgb.instantly 1` |
| `Di_param` | `ee.enum.mosfet.diodeParam.no 1` |
| `IsDiode` | `1e-12 A` |
| `Vbi` | `0.6 V` |
| `n` | `1 1` |
| `Cj0Diode` | `0 pF` |
| `TT` | `50e-9 s` |
| `Tmeas_dio` | `25 degC` |
| `TableTypeNoT` | `ee.enum.mosfet.tableType.IfMat 1` |
| `TableType` | `ee.enum.diode.tableType.IfMat 1` |
| `IfVec` | `[.07, .12, .19, 1.75, 4.24, 7.32, 11.2] A` |
| `IfMat` | `[.07, .12, .19, 1.75, 4.24, 7.32, 11.2; .16, .3, .72, 2.14, 4.02, 6.35, 9.12] A` |
| `VfVecV` | `[.9, 1.15, 1.25, 1.5, 1.75, 2.17, 2.6, 2.85] V` |
| `VfMatV` | `[.9, 1.15, 1.25, 1.5, 1.75, 2.17, 2.6, 2.85; .58, .68, .75, 1.1, 1.38, 1.77, 2.27, 2.7] V` |
| `TjVec` | `[25, 125] degC` |
| `VfVec` | `[.5, .7, .9, 1.3, 1.7, 2.1, 2.5] V` |
| `IfVecV` | `[.1, .2, .5, 1, 2, 4, 7, 10] A` |
| `diode_Goff` | `1e-12 1/Ohm` |
| `prmDatasheet` | `ee.enum.temperatureParameterization.none 1` |
| `prmEquCoeff` | `ee.enum.temperatureParameterization.none 1` |
| `dVth_dT` | `-6 mV/K` |
| `dVth0_dT` | `-6 mV/K` |
| `Rds_T2` | `0.037 Ohm` |
| `BEXDatasheet` | `-1.5 1` |
| `BEXEquCoeff` | `-1.5 1` |
| `etaisDatasheet` | `3 1` |
| `etaisEquCoeff` | `3 1` |
| `Tmeas2` | `125 degC` |
| `etaisTabulated` | `3 1` |
| `TdeviceDatasheet` | `25 degC` |
| `TdeviceEquCoeff` | `25 degC` |
| `TdeviceTabulated` | `25 degC` |
| `i_g` | `0 A` |
| `i_d` | `0 A` |
| `i_b` | `0 A` |
| `voltage_gs` | `0 V` |
| `voltage_ds` | `0 V` |
| `voltage_bs` | `0 V` |
| `v_Cgs_priority` | `High` |
| `v_Cgs` | `0 V` |
| `v_Cds_priority` | `High` |
| `v_Cds` | `0 V` |
| `v_Cbs_priority` | `High` |
| `v_Cbs` | `0 V` |
| `thermal_network_parameterization` | `ee.enum.thermalNetworkTopology.junctionCase 1` |
| `Rth` | `[0, 10] K/W` |
| `Rth_Cauer` | `[1, 3, 10] K/W` |
| `Rth_Foster` | `[.08, .14, .22, .16] K/W` |
| `thermal_mass_parameterization` | `ee.enum.thermalNetwork.timeconstant 1` |
| `thermal_mass` | `[0, 1] J/K` |
| `thermal_mass_Cauer` | `[.1, .3, 1] J/K` |
| `thermal_mass_Foster` | `[.001, .005, .05, .5] J/K` |
| `thermal_time_constant` | `[0, 10] s` |
| `thermal_time_constant_Cauer` | `[1, 3, 10] s` |
| `thermal_time_constant_Foster` | `[7e-05, .0007, .01, .08] s` |
| `thermal_mass_initial_temperatures` | `[25, 25] degC` |
| `thermal_mass_initial_temperatures_Cauer` | `[25, 25, 25] degC` |
| `Tvec_initial_Foster` | `[25, 25, 25, 25] degC` |
| `betaref` | `18 A/V^2` |
| `Vfbref` | `-1.1 V` |
| `gamma` | `3.5 V^(1/2)` |
| `phib2ref` | `1 V` |
| `thesatref` | `0.4 1/V` |
| `alpha` | `0 1` |
| `Vp` | `5e-2 V` |
| `thesrref` | `0 1/V` |
| `m` | `8 1` |
| `Tref` | `25 degC` |
| `Rsref` | `2e-3 Ohm` |
| `Rdref` | `0.17 Ohm` |
| `Rgref` | `8.4 Ohm` |
| `Rbref` | `2e-3 Ohm` |
| `Cox` | `1500 pF` |
| `Cgso` | `100 pF` |
| `Cgdo` | `14 pF` |
| `Isref` | `5.2e-13 A` |
| `Cj0` | `480 pF` |
| `Tprm` | `ee.enum.temperatureParameterization.none 1` |
| `etabet` | `1.3 1` |
| `Stvfb` | `5e-4 V/K` |
| `Stphib` | `-8.5e-4 V/K` |
| `etasat` | `1.04 1` |
| `etasr` | `0.65 1` |
| `etar` | `0.95 1` |
| `etais` | `3 1` |
| `Tsim` | `25 degC` |
| `Ig` | `0 A` |
| `Ids` | `0 A` |
| `Ib` | `0 A` |
| `V_gs` | `0 V` |
| `V_ds` | `0 V` |
| `V_bs` | `0 V` |
| `QGoverCox` | `0 V` |
| `QDoverCox` | `0 V` |
| `QBoverCox` | `0 V` |
| `T0` | `[25, 25] degC` |
| `T0_Cauer` | `[25, 25, 25] degC` |

#### 12. `RHa` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `6 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 13. `RHb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `6 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 14. `Rga` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `100 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 15. `Rgb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `100 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 16. `Rloa` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `25 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 17. `Rlob` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `25 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 18. `Rpd` — `resistor`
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

#### 19. `Rpua` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `30e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 20. `Rpub` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `30e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 21. `S2PS_lo` — `Simulink-PS Converter`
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
| `Unit` | `1` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 22. `S2PS_pu` — `Simulink-PS Converter`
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
| `Unit` | `1` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 23. `Sloa` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `1 Ohm` |
| `G_open` | `1e-12 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 24. `Slob` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `1 Ohm` |
| `G_open` | `1e-12 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 25. `Solver` — `Solver Configuration`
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

#### 26. `Spua` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `1 Ohm` |
| `G_open` | `1e-12 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 27. `Spub` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `1 Ohm` |
| `G_open` | `1e-12 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 28. `V12` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `12 V` |

#### 29. `V33` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `3.3 V` |

#### 30. `VS_ga` — `voltage`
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

#### 31. `VS_gb` — `voltage`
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

#### 32. `log_ga` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ga` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 33. `log_gb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `gb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 34. `log_ia` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ia` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 35. `log_ib` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ib` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `GND [V]`
2. Connect `Spua [n]` ↔ `Rpua [p]`
3. Connect `Rloa [n]` ↔ `Sloa [p]`
4. Connect `Rga [n]` ↔ `Qa [G]`
5. Connect `IS_ia [n]` ↔ `RHa [p]`
6. Connect `IS_ia [I]` ↔ `PS2S_ia [lconn:1]`
7. Connect `RHa [n]` ↔ `Qa [D]`
8. Connect `VS_ga [V]` ↔ `PS2S_ga [lconn:1]`
9. Connect `Spub [n]` ↔ `Rpub [p]`
10. Connect `Rlob [n]` ↔ `Slob [p]`
11. Connect `Rgb [n]` ↔ `Qb [G]`
12. Connect `IS_ib [n]` ↔ `RHb [p]`
13. Connect `IS_ib [I]` ↔ `PS2S_ib [lconn:1]`
14. Connect `RHb [n]` ↔ `Qb [D]`
15. Connect `VS_gb [V]` ↔ `PS2S_gb [lconn:1]`

### Signal (Simulink) Connections

1. Route `PS2S_ia [out:1]` → `log_ia [in:1]`
2. Route `FW_pu [out:1]` → `S2PS_pu [in:1]`
3. Route `FW_lo [out:1]` → `S2PS_lo [in:1]`
4. Route `PS2S_ga [out:1]` → `log_ga [in:1]`
5. Route `PS2S_ib [out:1]` → `log_ib [in:1]`
6. Route `PS2S_gb [out:1]` → `log_gb [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q11_5_io_during_config.slx');
out = sim('q11_5_io_during_config');
```

![Waveform for q11_5_io_during_config](../../../diagrams/waveforms/q11_5.png)

---

# Q11.6 — q11_6_lfsr_period

- **Circuit / Question:** 4-bit LFSR from D flip-flops with XNOR feedback: taps 4,3 (maximal) vs 4,2
- **Simulink Model File:** [`q11_6_lfsr_period.slx`](../../../simulations/models/q11_6_lfsr_period.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch11.m`](../../../simulations/make_waveforms_ch11.m) (`q6`)
- **Reference Waveform:** [`q11_6.png`](../../../diagrams/waveforms/q11_6.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `3.4e-06` |
| `MaxStep` | `5e-11` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_clk` | `FromWorkspace` | `VariableName` | `u_clk` |
| `FW_clk` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `V_clk` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_clk` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_clk` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_clk` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_clk` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_clk` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_clk` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_clk` | `controlled_voltage` | `SchemaVersion` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (48 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `B2a` | `cmos_buffer` | `ee_lib/Integrated Circuits/Logic/CMOS Buffer` | `A`, `J` |
| 2 | `B2b` | `cmos_buffer` | `ee_lib/Integrated Circuits/Logic/CMOS Buffer` | `A`, `J` |
| 3 | `B3a` | `cmos_buffer` | `ee_lib/Integrated Circuits/Logic/CMOS Buffer` | `A`, `J` |
| 4 | `B3b` | `cmos_buffer` | `ee_lib/Integrated Circuits/Logic/CMOS Buffer` | `A`, `J` |
| 5 | `B4a` | `cmos_buffer` | `ee_lib/Integrated Circuits/Logic/CMOS Buffer` | `A`, `J` |
| 6 | `B4b` | `cmos_buffer` | `ee_lib/Integrated Circuits/Logic/CMOS Buffer` | `A`, `J` |
| 7 | `F1a` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 8 | `F1b` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 9 | `F2a` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 10 | `F2b` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 11 | `F3a` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 12 | `F3b` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 13 | `F4a` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 14 | `F4b` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 15 | `FW_clk` | `FromWorkspace` | `FromWorkspace` | — |
| 16 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 17 | `Na` | `cmos_not` | `ee_lib/Integrated Circuits/Logic/CMOS NOT` | `A`, `J` |
| 18 | `Nb` | `cmos_not` | `ee_lib/Integrated Circuits/Logic/CMOS NOT` | `A`, `J` |
| 19 | `PS2S_q1a` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 20 | `PS2S_q1b` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 21 | `PS2S_q2a` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 22 | `PS2S_q2b` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 23 | `PS2S_q3a` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 24 | `PS2S_q3b` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 25 | `PS2S_q4a` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 26 | `PS2S_q4b` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 27 | `Rs_clk` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 28 | `S2PS_clk` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 29 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 30 | `VS_q1a` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 31 | `VS_q1b` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 32 | `VS_q2a` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 33 | `VS_q2b` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 34 | `VS_q3a` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 35 | `VS_q3b` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 36 | `VS_q4a` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 37 | `VS_q4b` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 38 | `V_clk` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 39 | `Xa` | `cmos_xor` | `ee_lib/Integrated Circuits/Logic/CMOS XOR` | `A`, `B`, `J` |
| 40 | `Xb` | `cmos_xor` | `ee_lib/Integrated Circuits/Logic/CMOS XOR` | `A`, `B`, `J` |
| 41 | `log_q1a` | `ToWorkspace` | `ToWorkspace` | — |
| 42 | `log_q1b` | `ToWorkspace` | `ToWorkspace` | — |
| 43 | `log_q2a` | `ToWorkspace` | `ToWorkspace` | — |
| 44 | `log_q2b` | `ToWorkspace` | `ToWorkspace` | — |
| 45 | `log_q3a` | `ToWorkspace` | `ToWorkspace` | — |
| 46 | `log_q3b` | `ToWorkspace` | `ToWorkspace` | — |
| 47 | `log_q4a` | `ToWorkspace` | `ToWorkspace` | — |
| 48 | `log_q4b` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `B2a` — `cmos_buffer`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS Buffer`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_buffer` |
| `ComponentPath` | `ee.ic.logic.cmos_buffer` |
| `ComponentVariants` | `["ee.ic.logic.cmos_buffer"]` |
| `ComponentVariantNames` | `["cmos_buffer"]` |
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
| `Delay` | `2 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 2. `B2b` — `cmos_buffer`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS Buffer`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_buffer` |
| `ComponentPath` | `ee.ic.logic.cmos_buffer` |
| `ComponentVariants` | `["ee.ic.logic.cmos_buffer"]` |
| `ComponentVariantNames` | `["cmos_buffer"]` |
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
| `Delay` | `2 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 3. `B3a` — `cmos_buffer`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS Buffer`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_buffer` |
| `ComponentPath` | `ee.ic.logic.cmos_buffer` |
| `ComponentVariants` | `["ee.ic.logic.cmos_buffer"]` |
| `ComponentVariantNames` | `["cmos_buffer"]` |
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
| `Delay` | `2 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 4. `B3b` — `cmos_buffer`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS Buffer`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_buffer` |
| `ComponentPath` | `ee.ic.logic.cmos_buffer` |
| `ComponentVariants` | `["ee.ic.logic.cmos_buffer"]` |
| `ComponentVariantNames` | `["cmos_buffer"]` |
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
| `Delay` | `2 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 5. `B4a` — `cmos_buffer`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS Buffer`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_buffer` |
| `ComponentPath` | `ee.ic.logic.cmos_buffer` |
| `ComponentVariants` | `["ee.ic.logic.cmos_buffer"]` |
| `ComponentVariantNames` | `["cmos_buffer"]` |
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
| `Delay` | `2 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 6. `B4b` — `cmos_buffer`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS Buffer`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_buffer` |
| `ComponentPath` | `ee.ic.logic.cmos_buffer` |
| `ComponentVariants` | `["ee.ic.logic.cmos_buffer"]` |
| `ComponentVariantNames` | `["cmos_buffer"]` |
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
| `Delay` | `2 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 7. `F1a` — `DFlipFlop`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/D Flip-Flop`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.DFlipFlop` |
| `ComponentPath` | `ee.ic.logic.DFlipFlop` |
| `ComponentVariants` | `["ee.ic.logic.DFlipFlop"]` |
| `ComponentVariantNames` | `["DFlipFlop"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `edgeTrigger` | `ee.enum.ic.edgeTrigger.rising 1` |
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
| `tSetup` | `3 ns` |
| `tHold` | `1 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 8. `F1b` — `DFlipFlop`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/D Flip-Flop`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.DFlipFlop` |
| `ComponentPath` | `ee.ic.logic.DFlipFlop` |
| `ComponentVariants` | `["ee.ic.logic.DFlipFlop"]` |
| `ComponentVariantNames` | `["DFlipFlop"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `edgeTrigger` | `ee.enum.ic.edgeTrigger.rising 1` |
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
| `tSetup` | `3 ns` |
| `tHold` | `1 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 9. `F2a` — `DFlipFlop`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/D Flip-Flop`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.DFlipFlop` |
| `ComponentPath` | `ee.ic.logic.DFlipFlop` |
| `ComponentVariants` | `["ee.ic.logic.DFlipFlop"]` |
| `ComponentVariantNames` | `["DFlipFlop"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `edgeTrigger` | `ee.enum.ic.edgeTrigger.rising 1` |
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
| `tSetup` | `3 ns` |
| `tHold` | `1 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 10. `F2b` — `DFlipFlop`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/D Flip-Flop`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.DFlipFlop` |
| `ComponentPath` | `ee.ic.logic.DFlipFlop` |
| `ComponentVariants` | `["ee.ic.logic.DFlipFlop"]` |
| `ComponentVariantNames` | `["DFlipFlop"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `edgeTrigger` | `ee.enum.ic.edgeTrigger.rising 1` |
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
| `tSetup` | `3 ns` |
| `tHold` | `1 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 11. `F3a` — `DFlipFlop`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/D Flip-Flop`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.DFlipFlop` |
| `ComponentPath` | `ee.ic.logic.DFlipFlop` |
| `ComponentVariants` | `["ee.ic.logic.DFlipFlop"]` |
| `ComponentVariantNames` | `["DFlipFlop"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `edgeTrigger` | `ee.enum.ic.edgeTrigger.rising 1` |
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
| `tSetup` | `3 ns` |
| `tHold` | `1 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 12. `F3b` — `DFlipFlop`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/D Flip-Flop`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.DFlipFlop` |
| `ComponentPath` | `ee.ic.logic.DFlipFlop` |
| `ComponentVariants` | `["ee.ic.logic.DFlipFlop"]` |
| `ComponentVariantNames` | `["DFlipFlop"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `edgeTrigger` | `ee.enum.ic.edgeTrigger.rising 1` |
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
| `tSetup` | `3 ns` |
| `tHold` | `1 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 13. `F4a` — `DFlipFlop`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/D Flip-Flop`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.DFlipFlop` |
| `ComponentPath` | `ee.ic.logic.DFlipFlop` |
| `ComponentVariants` | `["ee.ic.logic.DFlipFlop"]` |
| `ComponentVariantNames` | `["DFlipFlop"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `edgeTrigger` | `ee.enum.ic.edgeTrigger.rising 1` |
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
| `tSetup` | `3 ns` |
| `tHold` | `1 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 14. `F4b` — `DFlipFlop`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/D Flip-Flop`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.DFlipFlop` |
| `ComponentPath` | `ee.ic.logic.DFlipFlop` |
| `ComponentVariants` | `["ee.ic.logic.DFlipFlop"]` |
| `ComponentVariantNames` | `["DFlipFlop"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `edgeTrigger` | `ee.enum.ic.edgeTrigger.rising 1` |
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
| `tSetup` | `3 ns` |
| `tHold` | `1 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 15. `FW_clk` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_clk` |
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

#### 17. `Na` — `cmos_not`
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
| `Delay` | `3 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 18. `Nb` — `cmos_not`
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
| `Delay` | `3 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 19. `PS2S_q1a` — `PS-Simulink Converter`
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

#### 20. `PS2S_q1b` — `PS-Simulink Converter`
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

#### 21. `PS2S_q2a` — `PS-Simulink Converter`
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

#### 22. `PS2S_q2b` — `PS-Simulink Converter`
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

#### 23. `PS2S_q3a` — `PS-Simulink Converter`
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

#### 24. `PS2S_q3b` — `PS-Simulink Converter`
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

#### 25. `PS2S_q4a` — `PS-Simulink Converter`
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

#### 26. `PS2S_q4b` — `PS-Simulink Converter`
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

#### 27. `Rs_clk` — `resistor`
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

#### 28. `S2PS_clk` — `Simulink-PS Converter`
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

#### 29. `Solver` — `Solver Configuration`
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

#### 30. `VS_q1a` — `voltage`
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

#### 31. `VS_q1b` — `voltage`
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

#### 32. `VS_q2a` — `voltage`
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

#### 33. `VS_q2b` — `voltage`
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

#### 34. `VS_q3a` — `voltage`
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

#### 35. `VS_q3b` — `voltage`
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

#### 36. `VS_q4a` — `voltage`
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

#### 37. `VS_q4b` — `voltage`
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

#### 38. `V_clk` — `controlled_voltage`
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

#### 39. `Xa` — `cmos_xor`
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

#### 40. `Xb` — `cmos_xor`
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

#### 41. `log_q1a` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `q1a` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 42. `log_q1b` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `q1b` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 43. `log_q2a` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `q2a` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 44. `log_q2b` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `q2b` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 45. `log_q3a` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `q3a` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 46. `log_q3b` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `q3b` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 47. `log_q4a` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `q4a` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 48. `log_q4b` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `q4b` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `GND [V]`
2. Connect `S2PS_clk [rconn:1]` ↔ `V_clk [vT]`
3. Connect `V_clk [p]` ↔ `Rs_clk [p]`
4. Connect `B2a [J]` ↔ `F2a [Data]`
5. Connect `B3a [J]` ↔ `F3a [Data]`
6. Connect `B4a [J]` ↔ `F4a [Data]`
7. Connect `Xa [J]` ↔ `Na [A]`
8. Connect `Na [J]` ↔ `F1a [Data]`
9. Connect `VS_q1a [V]` ↔ `PS2S_q1a [lconn:1]`
10. Connect `VS_q2a [V]` ↔ `PS2S_q2a [lconn:1]`
11. Connect `VS_q3a [V]` ↔ `PS2S_q3a [lconn:1]`
12. Connect `VS_q4a [V]` ↔ `PS2S_q4a [lconn:1]`
13. Connect `B2b [J]` ↔ `F2b [Data]`
14. Connect `B3b [J]` ↔ `F3b [Data]`
15. Connect `B4b [J]` ↔ `F4b [Data]`
16. Connect `Xb [J]` ↔ `Nb [A]`
17. Connect `Nb [J]` ↔ `F1b [Data]`
18. Connect `VS_q1b [V]` ↔ `PS2S_q1b [lconn:1]`
19. Connect `VS_q2b [V]` ↔ `PS2S_q2b [lconn:1]`
20. Connect `VS_q3b [V]` ↔ `PS2S_q3b [lconn:1]`
21. Connect `VS_q4b [V]` ↔ `PS2S_q4b [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_clk [out:1]` → `S2PS_clk [in:1]`
2. Route `PS2S_q1a [out:1]` → `log_q1a [in:1]`
3. Route `PS2S_q2a [out:1]` → `log_q2a [in:1]`
4. Route `PS2S_q3a [out:1]` → `log_q3a [in:1]`
5. Route `PS2S_q4a [out:1]` → `log_q4a [in:1]`
6. Route `PS2S_q1b [out:1]` → `log_q1b [in:1]`
7. Route `PS2S_q2b [out:1]` → `log_q2b [in:1]`
8. Route `PS2S_q3b [out:1]` → `log_q3b [in:1]`
9. Route `PS2S_q4b [out:1]` → `log_q4b [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q11_6_lfsr_period.slx');
out = sim('q11_6_lfsr_period');
```

![Waveform for q11_6_lfsr_period](../../../diagrams/waveforms/q11_6.png)

---

# Q11.7 — q11_7_lfsr_lockup

- **Circuit / Question:** LFSR lock-up: XOR feedback powers up in the all-zeros state and stays there; XNOR feedback runs
- **Simulink Model File:** [`q11_7_lfsr_lockup.slx`](../../../simulations/models/q11_7_lfsr_lockup.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch11.m`](../../../simulations/make_waveforms_ch11.m) (`q7`)
- **Reference Waveform:** [`q11_7.png`](../../../diagrams/waveforms/q11_7.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `2e-06` |
| `MaxStep` | `2e-10` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_clk` | `FromWorkspace` | `VariableName` | `u_clk` |
| `FW_clk` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `V_clk` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_clk` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_clk` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_clk` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_clk` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_clk` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_clk` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_clk` | `controlled_voltage` | `SchemaVersion` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (29 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `B2a` | `cmos_buffer` | `ee_lib/Integrated Circuits/Logic/CMOS Buffer` | `A`, `J` |
| 2 | `B2b` | `cmos_buffer` | `ee_lib/Integrated Circuits/Logic/CMOS Buffer` | `A`, `J` |
| 3 | `B3a` | `cmos_buffer` | `ee_lib/Integrated Circuits/Logic/CMOS Buffer` | `A`, `J` |
| 4 | `B3b` | `cmos_buffer` | `ee_lib/Integrated Circuits/Logic/CMOS Buffer` | `A`, `J` |
| 5 | `B4a` | `cmos_buffer` | `ee_lib/Integrated Circuits/Logic/CMOS Buffer` | `A`, `J` |
| 6 | `B4b` | `cmos_buffer` | `ee_lib/Integrated Circuits/Logic/CMOS Buffer` | `A`, `J` |
| 7 | `F1a` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 8 | `F1b` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 9 | `F2a` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 10 | `F2b` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 11 | `F3a` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 12 | `F3b` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 13 | `F4a` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 14 | `F4b` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 15 | `FW_clk` | `FromWorkspace` | `FromWorkspace` | — |
| 16 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 17 | `Nb` | `cmos_not` | `ee_lib/Integrated Circuits/Logic/CMOS NOT` | `A`, `J` |
| 18 | `PS2S_oa` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 19 | `PS2S_ob` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 20 | `Rs_clk` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 21 | `S2PS_clk` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 22 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 23 | `VS_oa` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 24 | `VS_ob` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 25 | `V_clk` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 26 | `Xa` | `cmos_xor` | `ee_lib/Integrated Circuits/Logic/CMOS XOR` | `A`, `B`, `J` |
| 27 | `Xb` | `cmos_xor` | `ee_lib/Integrated Circuits/Logic/CMOS XOR` | `A`, `B`, `J` |
| 28 | `log_oa` | `ToWorkspace` | `ToWorkspace` | — |
| 29 | `log_ob` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `B2a` — `cmos_buffer`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS Buffer`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_buffer` |
| `ComponentPath` | `ee.ic.logic.cmos_buffer` |
| `ComponentVariants` | `["ee.ic.logic.cmos_buffer"]` |
| `ComponentVariantNames` | `["cmos_buffer"]` |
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
| `Delay` | `2 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 2. `B2b` — `cmos_buffer`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS Buffer`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_buffer` |
| `ComponentPath` | `ee.ic.logic.cmos_buffer` |
| `ComponentVariants` | `["ee.ic.logic.cmos_buffer"]` |
| `ComponentVariantNames` | `["cmos_buffer"]` |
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
| `Delay` | `2 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 3. `B3a` — `cmos_buffer`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS Buffer`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_buffer` |
| `ComponentPath` | `ee.ic.logic.cmos_buffer` |
| `ComponentVariants` | `["ee.ic.logic.cmos_buffer"]` |
| `ComponentVariantNames` | `["cmos_buffer"]` |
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
| `Delay` | `2 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 4. `B3b` — `cmos_buffer`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS Buffer`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_buffer` |
| `ComponentPath` | `ee.ic.logic.cmos_buffer` |
| `ComponentVariants` | `["ee.ic.logic.cmos_buffer"]` |
| `ComponentVariantNames` | `["cmos_buffer"]` |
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
| `Delay` | `2 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 5. `B4a` — `cmos_buffer`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS Buffer`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_buffer` |
| `ComponentPath` | `ee.ic.logic.cmos_buffer` |
| `ComponentVariants` | `["ee.ic.logic.cmos_buffer"]` |
| `ComponentVariantNames` | `["cmos_buffer"]` |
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
| `Delay` | `2 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 6. `B4b` — `cmos_buffer`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS Buffer`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_buffer` |
| `ComponentPath` | `ee.ic.logic.cmos_buffer` |
| `ComponentVariants` | `["ee.ic.logic.cmos_buffer"]` |
| `ComponentVariantNames` | `["cmos_buffer"]` |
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
| `Delay` | `2 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 7. `F1a` — `DFlipFlop`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/D Flip-Flop`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.DFlipFlop` |
| `ComponentPath` | `ee.ic.logic.DFlipFlop` |
| `ComponentVariants` | `["ee.ic.logic.DFlipFlop"]` |
| `ComponentVariantNames` | `["DFlipFlop"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `edgeTrigger` | `ee.enum.ic.edgeTrigger.rising 1` |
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
| `tSetup` | `3 ns` |
| `tHold` | `1 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 8. `F1b` — `DFlipFlop`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/D Flip-Flop`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.DFlipFlop` |
| `ComponentPath` | `ee.ic.logic.DFlipFlop` |
| `ComponentVariants` | `["ee.ic.logic.DFlipFlop"]` |
| `ComponentVariantNames` | `["DFlipFlop"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `edgeTrigger` | `ee.enum.ic.edgeTrigger.rising 1` |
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
| `tSetup` | `3 ns` |
| `tHold` | `1 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 9. `F2a` — `DFlipFlop`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/D Flip-Flop`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.DFlipFlop` |
| `ComponentPath` | `ee.ic.logic.DFlipFlop` |
| `ComponentVariants` | `["ee.ic.logic.DFlipFlop"]` |
| `ComponentVariantNames` | `["DFlipFlop"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `edgeTrigger` | `ee.enum.ic.edgeTrigger.rising 1` |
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
| `tSetup` | `3 ns` |
| `tHold` | `1 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 10. `F2b` — `DFlipFlop`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/D Flip-Flop`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.DFlipFlop` |
| `ComponentPath` | `ee.ic.logic.DFlipFlop` |
| `ComponentVariants` | `["ee.ic.logic.DFlipFlop"]` |
| `ComponentVariantNames` | `["DFlipFlop"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `edgeTrigger` | `ee.enum.ic.edgeTrigger.rising 1` |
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
| `tSetup` | `3 ns` |
| `tHold` | `1 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 11. `F3a` — `DFlipFlop`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/D Flip-Flop`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.DFlipFlop` |
| `ComponentPath` | `ee.ic.logic.DFlipFlop` |
| `ComponentVariants` | `["ee.ic.logic.DFlipFlop"]` |
| `ComponentVariantNames` | `["DFlipFlop"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `edgeTrigger` | `ee.enum.ic.edgeTrigger.rising 1` |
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
| `tSetup` | `3 ns` |
| `tHold` | `1 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 12. `F3b` — `DFlipFlop`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/D Flip-Flop`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.DFlipFlop` |
| `ComponentPath` | `ee.ic.logic.DFlipFlop` |
| `ComponentVariants` | `["ee.ic.logic.DFlipFlop"]` |
| `ComponentVariantNames` | `["DFlipFlop"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `edgeTrigger` | `ee.enum.ic.edgeTrigger.rising 1` |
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
| `tSetup` | `3 ns` |
| `tHold` | `1 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 13. `F4a` — `DFlipFlop`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/D Flip-Flop`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.DFlipFlop` |
| `ComponentPath` | `ee.ic.logic.DFlipFlop` |
| `ComponentVariants` | `["ee.ic.logic.DFlipFlop"]` |
| `ComponentVariantNames` | `["DFlipFlop"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `edgeTrigger` | `ee.enum.ic.edgeTrigger.rising 1` |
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
| `tSetup` | `3 ns` |
| `tHold` | `1 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 14. `F4b` — `DFlipFlop`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/D Flip-Flop`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.DFlipFlop` |
| `ComponentPath` | `ee.ic.logic.DFlipFlop` |
| `ComponentVariants` | `["ee.ic.logic.DFlipFlop"]` |
| `ComponentVariantNames` | `["DFlipFlop"]` |
| `SchemaVersion` | `1` |
| `V_IL` | `1.0 V` |
| `V_IH` | `2.3 V` |
| `C_IN` | `5 pF` |
| `edgeTrigger` | `ee.enum.ic.edgeTrigger.rising 1` |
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
| `tSetup` | `3 ns` |
| `tHold` | `1 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 15. `FW_clk` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_clk` |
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

#### 17. `Nb` — `cmos_not`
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
| `Delay` | `3 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 18. `PS2S_oa` — `PS-Simulink Converter`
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

#### 19. `PS2S_ob` — `PS-Simulink Converter`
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

#### 20. `Rs_clk` — `resistor`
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

#### 21. `S2PS_clk` — `Simulink-PS Converter`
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

#### 22. `Solver` — `Solver Configuration`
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

#### 23. `VS_oa` — `voltage`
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

#### 24. `VS_ob` — `voltage`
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

#### 25. `V_clk` — `controlled_voltage`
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

#### 26. `Xa` — `cmos_xor`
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

#### 27. `Xb` — `cmos_xor`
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

#### 28. `log_oa` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `oa` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 29. `log_ob` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ob` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `GND [V]`
2. Connect `S2PS_clk [rconn:1]` ↔ `V_clk [vT]`
3. Connect `V_clk [p]` ↔ `Rs_clk [p]`
4. Connect `F1a [Q]` ↔ `B2a [A]`
5. Connect `B2a [J]` ↔ `F2a [Data]`
6. Connect `F2a [Q]` ↔ `B3a [A]`
7. Connect `B3a [J]` ↔ `F3a [Data]`
8. Connect `B4a [J]` ↔ `F4a [Data]`
9. Connect `Xa [J]` ↔ `F1a [Data]`
10. Connect `VS_oa [V]` ↔ `PS2S_oa [lconn:1]`
11. Connect `F1b [Q]` ↔ `B2b [A]`
12. Connect `B2b [J]` ↔ `F2b [Data]`
13. Connect `F2b [Q]` ↔ `B3b [A]`
14. Connect `B3b [J]` ↔ `F3b [Data]`
15. Connect `B4b [J]` ↔ `F4b [Data]`
16. Connect `Xb [J]` ↔ `Nb [A]`
17. Connect `Nb [J]` ↔ `F1b [Data]`
18. Connect `VS_ob [V]` ↔ `PS2S_ob [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_clk [out:1]` → `S2PS_clk [in:1]`
2. Route `PS2S_oa [out:1]` → `log_oa [in:1]`
3. Route `PS2S_ob [out:1]` → `log_ob [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q11_7_lfsr_lockup.slx');
out = sim('q11_7_lfsr_lockup');
```

![Waveform for q11_7_lfsr_lockup](../../../diagrams/waveforms/q11_7.png)

---

# Q11.8 — q11_8_prbs_noise

- **Circuit / Question:** 31-bit PRBS (taps 31, 28) at 1 MHz into an RC low-pass (10 k, 1 nF): an analog noise source
- **Simulink Model File:** [`q11_8_prbs_noise.slx`](../../../simulations/models/q11_8_prbs_noise.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch11.m`](../../../simulations/make_waveforms_ch11.m) (`q8`)
- **Reference Waveform:** [`q11_8.png`](../../../diagrams/waveforms/q11_8.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.02` |
| `MaxStep` | `1e-7` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_prbs` | `FromWorkspace` | `VariableName` | `u_prbs` |
| `FW_prbs` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `V_prbs` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_prbs` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_prbs` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_prbs` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_prbs` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_prbs` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_prbs` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_prbs` | `controlled_voltage` | `SchemaVersion` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (10 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `C1` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `FW_prbs` | `FromWorkspace` | `FromWorkspace` | — |
| 3 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 4 | `PS2S_vn` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 5 | `R1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 6 | `S2PS_prbs` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 7 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 8 | `VS_vn` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 9 | `V_prbs` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 10 | `log_vn` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `C1` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-09 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `1.65 V` |

#### 2. `FW_prbs` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_prbs` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 3. `GND` — `reference`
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

#### 4. `PS2S_vn` — `PS-Simulink Converter`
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

#### 5. `R1` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `10e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 6. `S2PS_prbs` — `Simulink-PS Converter`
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

#### 7. `Solver` — `Solver Configuration`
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

#### 8. `VS_vn` — `voltage`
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

#### 9. `V_prbs` — `controlled_voltage`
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

#### 10. `log_vn` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vn` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `GND [V]`
2. Connect `S2PS_prbs [rconn:1]` ↔ `V_prbs [vT]`
3. Connect `V_prbs [p]` ↔ `R1 [p]`
4. Connect `VS_vn [V]` ↔ `PS2S_vn [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_prbs [out:1]` → `S2PS_prbs [in:1]`
2. Route `PS2S_vn [out:1]` → `log_vn [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q11_8_prbs_noise.slx');
out = sim('q11_8_prbs_noise');
```

![Waveform for q11_8_prbs_noise](../../../diagrams/waveforms/q11_8.png)

---

# Q11.9 — q11_9_lfsr_spread_spectrum

- **Circuit / Question:** 10 MHz clock output (33 ohm, 20 pF): fixed frequency vs LFSR-dithered period (+/-1 %): spectrum peak
- **Simulink Model File:** [`q11_9_lfsr_spread_spectrum.slx`](../../../simulations/models/q11_9_lfsr_spread_spectrum.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch11.m`](../../../simulations/make_waveforms_ch11.m) (`q9`)
- **Reference Waveform:** [`q11_9.png`](../../../diagrams/waveforms/q11_9.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.0002` |
| `MaxStep` | `2e-10` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_ca` | `FromWorkspace` | `VariableName` | `u_ca` |
| `FW_ca` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_cb` | `FromWorkspace` | `VariableName` | `u_cb` |
| `FW_cb` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `V_ca` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_ca` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_ca` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_ca` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_ca` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_ca` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_ca` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_ca` | `controlled_voltage` | `SchemaVersion` | `1` |
| `V_cb` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_cb` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_cb` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_cb` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_cb` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_cb` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_cb` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_cb` | `controlled_voltage` | `SchemaVersion` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (18 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Ca` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Cb` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `FW_ca` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `FW_cb` | `FromWorkspace` | `FromWorkspace` | — |
| 5 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 6 | `PS2S_va` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 7 | `PS2S_vb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `Ra` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 9 | `Rb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 10 | `S2PS_ca` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 11 | `S2PS_cb` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 12 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 13 | `VS_va` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 14 | `VS_vb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 15 | `V_ca` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 16 | `V_cb` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 17 | `log_va` | `ToWorkspace` | `ToWorkspace` | — |
| 18 | `log_vb` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Ca` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `2e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 2. `Cb` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `2e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 3. `FW_ca` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_ca` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 4. `FW_cb` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_cb` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 5. `GND` — `reference`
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

#### 6. `PS2S_va` — `PS-Simulink Converter`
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

#### 7. `PS2S_vb` — `PS-Simulink Converter`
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

#### 8. `Ra` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `33 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 9. `Rb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `33 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 10. `S2PS_ca` — `Simulink-PS Converter`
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

#### 11. `S2PS_cb` — `Simulink-PS Converter`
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

#### 12. `Solver` — `Solver Configuration`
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

#### 13. `VS_va` — `voltage`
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

#### 14. `VS_vb` — `voltage`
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

#### 15. `V_ca` — `controlled_voltage`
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

#### 16. `V_cb` — `controlled_voltage`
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

#### 17. `log_va` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `va` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 18. `log_vb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `GND [V]`
2. Connect `S2PS_ca [rconn:1]` ↔ `V_ca [vT]`
3. Connect `V_ca [p]` ↔ `Ra [p]`
4. Connect `VS_va [V]` ↔ `PS2S_va [lconn:1]`
5. Connect `S2PS_cb [rconn:1]` ↔ `V_cb [vT]`
6. Connect `V_cb [p]` ↔ `Rb [p]`
7. Connect `VS_vb [V]` ↔ `PS2S_vb [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_ca [out:1]` → `S2PS_ca [in:1]`
2. Route `PS2S_va [out:1]` → `log_va [in:1]`
3. Route `FW_cb [out:1]` → `S2PS_cb [in:1]`
4. Route `PS2S_vb [out:1]` → `log_vb [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q11_9_lfsr_spread_spectrum.slx');
out = sim('q11_9_lfsr_spread_spectrum');
```

![Waveform for q11_9_lfsr_spread_spectrum](../../../diagrams/waveforms/q11_9.png)

---

# Q11.10 — q11_10_coin_cell_bursts

- **Circuit / Question:** Coin cell (3.0 V, 15 ohm) powering a random-byte source: MCU bursts (8 mA, 50 us every 1 ms) vs CPLD (0.15 mA)
- **Simulink Model File:** [`q11_10_coin_cell_bursts.slx`](../../../simulations/models/q11_10_coin_cell_bursts.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch11.m`](../../../simulations/make_waveforms_ch11.m) (`q10`)
- **Reference Waveform:** [`q11_10.png`](../../../diagrams/waveforms/q11_10.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.006` |
| `MaxStep` | `2e-6` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_icpld` | `FromWorkspace` | `VariableName` | `u_icpld` |
| `FW_icpld` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_imcu` | `FromWorkspace` | `VariableName` | `u_imcu` |
| `FW_imcu` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Ia` | `controlled_current` | `BlockRotation` | `270` |
| `Ia` | `controlled_current` | `BlockMirror` | `on` |
| `Ia` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Ia` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Ia` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Ia` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Ia` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Ia` | `controlled_current` | `SchemaVersion` | `1` |
| `Ib` | `controlled_current` | `BlockRotation` | `270` |
| `Ib` | `controlled_current` | `BlockMirror` | `on` |
| `Ib` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Ib` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Ib` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Ib` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Ib` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Ib` | `controlled_current` | `SchemaVersion` | `1` |
| `Ic` | `controlled_current` | `BlockRotation` | `270` |
| `Ic` | `controlled_current` | `BlockMirror` | `on` |
| `Ic` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Ic` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Ic` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Ic` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Ic` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Ic` | `controlled_current` | `SchemaVersion` | `1` |
| `Va` | `dc_voltage` | `BlockRotation` | `270` |
| `Va` | `dc_voltage` | `BlockMirror` | `on` |
| `Va` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Va` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Va` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Va` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Va` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Va` | `dc_voltage` | `SchemaVersion` | `1` |
| `Va` | `dc_voltage` | `v0` | `3.0 V` |
| `Vb` | `dc_voltage` | `BlockRotation` | `270` |
| `Vb` | `dc_voltage` | `BlockMirror` | `on` |
| `Vb` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vb` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vb` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vb` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vb` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vb` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vb` | `dc_voltage` | `v0` | `3.0 V` |
| `Vc` | `dc_voltage` | `BlockRotation` | `270` |
| `Vc` | `dc_voltage` | `BlockMirror` | `on` |
| `Vc` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vc` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vc` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vc` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vc` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vc` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vc` | `dc_voltage` | `v0` | `3.0 V` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_vs` | `Vs:R1` | `[t 230*sqrt(2)*sin(2*pi*50*t)]` | `V` |
| `u_vac` | `Vac:R1` | `[t vrms*sqrt(2)*sin(2*pi*50*t)]` | `V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (36 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Csa` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Csb` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `Csc` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 4 | `FW_icpld` | `FromWorkspace` | `FromWorkspace` | — |
| 5 | `FW_imcu` | `FromWorkspace` | `FromWorkspace` | — |
| 6 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 7 | `IS_iba` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 8 | `IS_ibb` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 9 | `IS_ibc` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 10 | `Ia` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 11 | `Ib` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 12 | `Ic` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 13 | `PS2S_iba` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 14 | `PS2S_ibb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 15 | `PS2S_ibc` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 16 | `PS2S_va` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 17 | `PS2S_vb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 18 | `PS2S_vc` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 19 | `Ria` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 20 | `Rib` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 21 | `Ric` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 22 | `S2PS_icpld` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 23 | `S2PS_imcu` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 24 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 25 | `VS_va` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 26 | `VS_vb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 27 | `VS_vc` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 28 | `Va` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 29 | `Vb` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 30 | `Vc` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 31 | `log_iba` | `ToWorkspace` | `ToWorkspace` | — |
| 32 | `log_ibb` | `ToWorkspace` | `ToWorkspace` | — |
| 33 | `log_ibc` | `ToWorkspace` | `ToWorkspace` | — |
| 34 | `log_va` | `ToWorkspace` | `ToWorkspace` | — |
| 35 | `log_vb` | `ToWorkspace` | `ToWorkspace` | — |
| 36 | `log_vc` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Csa` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-09 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3 V` |

#### 2. `Csb` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.0001 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3 V` |

#### 3. `Csc` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-09 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3 V` |

#### 4. `FW_icpld` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_icpld` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 5. `FW_imcu` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_imcu` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 6. `GND` — `reference`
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

#### 7. `IS_iba` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 8. `IS_ibb` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 9. `IS_ibc` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 10. `Ia` — `controlled_current`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Current Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `ComponentVariantNames` | `["controlled_current"]` |
| `SchemaVersion` | `1` |

#### 11. `Ib` — `controlled_current`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Current Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `ComponentVariantNames` | `["controlled_current"]` |
| `SchemaVersion` | `1` |

#### 12. `Ic` — `controlled_current`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Current Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `ComponentVariantNames` | `["controlled_current"]` |
| `SchemaVersion` | `1` |

#### 13. `PS2S_iba` — `PS-Simulink Converter`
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
| `Unit` | `A` |
| `AffineConversion` | `off` |

#### 14. `PS2S_ibb` — `PS-Simulink Converter`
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
| `Unit` | `A` |
| `AffineConversion` | `off` |

#### 15. `PS2S_ibc` — `PS-Simulink Converter`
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
| `Unit` | `A` |
| `AffineConversion` | `off` |

#### 16. `PS2S_va` — `PS-Simulink Converter`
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

#### 17. `PS2S_vb` — `PS-Simulink Converter`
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

#### 18. `PS2S_vc` — `PS-Simulink Converter`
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

#### 19. `Ria` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `15 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 20. `Rib` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `15 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 21. `Ric` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `15 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 22. `S2PS_icpld` — `Simulink-PS Converter`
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
| `Unit` | `A` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 23. `S2PS_imcu` — `Simulink-PS Converter`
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
| `Unit` | `A` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 24. `Solver` — `Solver Configuration`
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

#### 25. `VS_va` — `voltage`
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

#### 26. `VS_vb` — `voltage`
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

#### 27. `VS_vc` — `voltage`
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

#### 28. `Va` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `3.0 V` |

#### 29. `Vb` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `3.0 V` |

#### 30. `Vc` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `3.0 V` |

#### 31. `log_iba` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `iba` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 32. `log_ibb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ibb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 33. `log_ibc` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ibc` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 34. `log_va` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `va` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 35. `log_vb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 36. `log_vc` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vc` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `GND [V]`
2. Connect `Va [p]` ↔ `IS_iba [p]`
3. Connect `IS_iba [n]` ↔ `Ria [p]`
4. Connect `IS_iba [I]` ↔ `PS2S_iba [lconn:1]`
5. Connect `VS_va [V]` ↔ `PS2S_va [lconn:1]`
6. Connect `Vb [p]` ↔ `IS_ibb [p]`
7. Connect `IS_ibb [n]` ↔ `Rib [p]`
8. Connect `IS_ibb [I]` ↔ `PS2S_ibb [lconn:1]`
9. Connect `VS_vb [V]` ↔ `PS2S_vb [lconn:1]`
10. Connect `S2PS_icpld [rconn:1]` ↔ `Ic [iT]`
11. Connect `Vc [p]` ↔ `IS_ibc [p]`
12. Connect `IS_ibc [n]` ↔ `Ric [p]`
13. Connect `IS_ibc [I]` ↔ `PS2S_ibc [lconn:1]`
14. Connect `VS_vc [V]` ↔ `PS2S_vc [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_imcu [out:1]` → `S2PS_imcu [in:1]`
2. Route `PS2S_iba [out:1]` → `log_iba [in:1]`
3. Route `PS2S_va [out:1]` → `log_va [in:1]`
4. Route `PS2S_ibb [out:1]` → `log_ibb [in:1]`
5. Route `PS2S_vb [out:1]` → `log_vb [in:1]`
6. Route `FW_icpld [out:1]` → `S2PS_icpld [in:1]`
7. Route `PS2S_ibc [out:1]` → `log_ibc [in:1]`
8. Route `PS2S_vc [out:1]` → `log_vc [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q11_10_coin_cell_bursts.slx');
out = sim('q11_10_coin_cell_bursts');
```

![Waveform for q11_10_coin_cell_bursts](../../../diagrams/waveforms/q11_10.png)

---
