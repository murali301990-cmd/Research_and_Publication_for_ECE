# Q10.19 — q10_19_clock_skew_hold

- **Topic:** T10.4 Flip-Flops, Setup/Hold Time, Synchronizers and Metastability
- **Circuit / Question:** In a two-stage shift register the clock reaches the second flip-flop 8 ns late (long trace plus a buffer). With t_CQ = 5 ns, what goes wrong, and why is "clock skew causes hold violations" true even at low clock frequency?
- **Simulink Model File:** [`q10_19_clock_skew_hold.slx`](../../../../simulations/models/q10_19_clock_skew_hold.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch10.m`](../../../../simulations/make_waveforms_ch10.m) (`q19`)
- **Reference Waveform:** [`q10_19.png`](../../../../diagrams/waveforms/q10_19.png)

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
| `FW_c0` | `FromWorkspace` | `VariableName` | `u_c0` |
| `FW_c0` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_ca` | `FromWorkspace` | `VariableName` | `u_ca` |
| `FW_ca` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_cb` | `FromWorkspace` | `VariableName` | `u_cb` |
| `FW_cb` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_din` | `FromWorkspace` | `VariableName` | `u_din` |
| `FW_din` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `V_c0` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_c0` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_c0` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_c0` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_c0` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_c0` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_c0` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_c0` | `controlled_voltage` | `SchemaVersion` | `1` |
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
| `V_din` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_din` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_din` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_din` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_din` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_din` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_din` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_din` | `controlled_voltage` | `SchemaVersion` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (34 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `F1a` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 2 | `F1b` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 3 | `F2a` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 4 | `F2b` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 5 | `FW_c0` | `FromWorkspace` | `FromWorkspace` | — |
| 6 | `FW_ca` | `FromWorkspace` | `FromWorkspace` | — |
| 7 | `FW_cb` | `FromWorkspace` | `FromWorkspace` | — |
| 8 | `FW_din` | `FromWorkspace` | `FromWorkspace` | — |
| 9 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 10 | `PS2S_q1a` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 11 | `PS2S_q1b` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 12 | `PS2S_q2a` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 13 | `PS2S_q2b` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 14 | `Rs_c0` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 15 | `Rs_ca` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 16 | `Rs_cb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 17 | `Rs_din` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 18 | `S2PS_c0` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 19 | `S2PS_ca` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 20 | `S2PS_cb` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 21 | `S2PS_din` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 22 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 23 | `VS_q1a` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 24 | `VS_q1b` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 25 | `VS_q2a` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 26 | `VS_q2b` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 27 | `V_c0` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 28 | `V_ca` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 29 | `V_cb` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 30 | `V_din` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 31 | `log_q1a` | `ToWorkspace` | `ToWorkspace` | — |
| 32 | `log_q1b` | `ToWorkspace` | `ToWorkspace` | — |
| 33 | `log_q2a` | `ToWorkspace` | `ToWorkspace` | — |
| 34 | `log_q2b` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `F1a` — `DFlipFlop`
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
| `tHold` | `2 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 2. `F1b` — `DFlipFlop`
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
| `tHold` | `2 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 3. `F2a` — `DFlipFlop`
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
| `tHold` | `2 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 4. `F2b` — `DFlipFlop`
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
| `tHold` | `2 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 5. `FW_c0` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_c0` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 6. `FW_ca` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_ca` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 7. `FW_cb` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_cb` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 8. `FW_din` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_din` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 9. `GND` — `reference`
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

#### 10. `PS2S_q1a` — `PS-Simulink Converter`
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

#### 11. `PS2S_q1b` — `PS-Simulink Converter`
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

#### 12. `PS2S_q2a` — `PS-Simulink Converter`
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

#### 13. `PS2S_q2b` — `PS-Simulink Converter`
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

#### 14. `Rs_c0` — `resistor`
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

#### 15. `Rs_ca` — `resistor`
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

#### 16. `Rs_cb` — `resistor`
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

#### 17. `Rs_din` — `resistor`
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

#### 18. `S2PS_c0` — `Simulink-PS Converter`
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

#### 19. `S2PS_ca` — `Simulink-PS Converter`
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

#### 20. `S2PS_cb` — `Simulink-PS Converter`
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

#### 21. `S2PS_din` — `Simulink-PS Converter`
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

#### 23. `VS_q1a` — `voltage`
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

#### 24. `VS_q1b` — `voltage`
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

#### 25. `VS_q2a` — `voltage`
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

#### 26. `VS_q2b` — `voltage`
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

#### 27. `V_c0` — `controlled_voltage`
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

#### 28. `V_ca` — `controlled_voltage`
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

#### 29. `V_cb` — `controlled_voltage`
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

#### 30. `V_din` — `controlled_voltage`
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

#### 31. `log_q1a` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `q1a` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 32. `log_q1b` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `q1b` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 33. `log_q2a` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `q2a` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 34. `log_q2b` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `q2b` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `GND [V]`
2. Connect `S2PS_din [rconn:1]` ↔ `V_din [vT]`
3. Connect `V_din [p]` ↔ `Rs_din [p]`
4. Connect `S2PS_c0 [rconn:1]` ↔ `V_c0 [vT]`
5. Connect `V_c0 [p]` ↔ `Rs_c0 [p]`
6. Connect `S2PS_ca [rconn:1]` ↔ `V_ca [vT]`
7. Connect `V_ca [p]` ↔ `Rs_ca [p]`
8. Connect `Rs_ca [n]` ↔ `F2a [Clk]`
9. Connect `VS_q1a [V]` ↔ `PS2S_q1a [lconn:1]`
10. Connect `VS_q2a [p]` ↔ `F2a [Q]`
11. Connect `VS_q2a [V]` ↔ `PS2S_q2a [lconn:1]`
12. Connect `S2PS_cb [rconn:1]` ↔ `V_cb [vT]`
13. Connect `V_cb [p]` ↔ `Rs_cb [p]`
14. Connect `Rs_cb [n]` ↔ `F2b [Clk]`
15. Connect `VS_q1b [V]` ↔ `PS2S_q1b [lconn:1]`
16. Connect `VS_q2b [p]` ↔ `F2b [Q]`
17. Connect `VS_q2b [V]` ↔ `PS2S_q2b [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_din [out:1]` → `S2PS_din [in:1]`
2. Route `FW_c0 [out:1]` → `S2PS_c0 [in:1]`
3. Route `FW_ca [out:1]` → `S2PS_ca [in:1]`
4. Route `PS2S_q1a [out:1]` → `log_q1a [in:1]`
5. Route `PS2S_q2a [out:1]` → `log_q2a [in:1]`
6. Route `FW_cb [out:1]` → `S2PS_cb [in:1]`
7. Route `PS2S_q1b [out:1]` → `log_q1b [in:1]`
8. Route `PS2S_q2b [out:1]` → `log_q2b [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q10_19_clock_skew_hold.slx');
out = sim('q10_19_clock_skew_hold');
```

![Waveform for q10_19_clock_skew_hold](../../../../diagrams/waveforms/q10_19.png)
