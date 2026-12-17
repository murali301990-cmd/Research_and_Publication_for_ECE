# Q10.15 — q10_15_glitch_visibility

- **Topic:** T10.3 Combinational Logic and Karnaugh Maps
- **Circuit / Question:** A counter clocked by a combinational signal counts extra pulses, but neither the 20 MHz-limited scope channel nor the 100 MS/s logic analyzer shows any glitch. What is going on?
- **Simulink Model File:** [`q10_15_glitch_visibility.slx`](../../../../simulations/models/q10_15_glitch_visibility.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch10.m`](../../../../simulations/make_waveforms_ch10.m) (`q15`)
- **Reference Waveform:** [`q10_15.png`](../../../../diagrams/waveforms/q10_15.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `4e-07` |
| `MaxStep` | `5e-11` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_a` | `FromWorkspace` | `VariableName` | `u_a` |
| `FW_a` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_one` | `FromWorkspace` | `VariableName` | `u_one` |
| `FW_one` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `V_a` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_a` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_a` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_a` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_a` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_a` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_a` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_a` | `controlled_voltage` | `SchemaVersion` | `1` |
| `V_one` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_one` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_one` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_one` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_one` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_one` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_one` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_one` | `controlled_voltage` | `SchemaVersion` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (29 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Cbw` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `F` | `cmos_nand` | `ee_lib/Integrated Circuits/Logic/CMOS NAND` | `A`, `B`, `J` |
| 3 | `FF` | `DFlipFlop` | `ee_lib/Integrated Circuits/Logic/D Flip-Flop` | `Data`, `Clk`, `Q`, `Qbar` |
| 4 | `FW_a` | `FromWorkspace` | `FromWorkspace` | — |
| 5 | `FW_one` | `FromWorkspace` | `FromWorkspace` | — |
| 6 | `G1` | `cmos_nand` | `ee_lib/Integrated Circuits/Logic/CMOS NAND` | `A`, `B`, `J` |
| 7 | `G2` | `cmos_nand` | `ee_lib/Integrated Circuits/Logic/CMOS NAND` | `A`, `B`, `J` |
| 8 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 9 | `N1` | `cmos_not` | `ee_lib/Integrated Circuits/Logic/CMOS NOT` | `A`, `J` |
| 10 | `PS2S_a` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 11 | `PS2S_bw` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 12 | `PS2S_f` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 13 | `PS2S_q` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 14 | `Rbw` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 15 | `Rs_a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 16 | `Rs_one` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 17 | `S2PS_a` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 18 | `S2PS_one` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 19 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 20 | `VS_a` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 21 | `VS_bw` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 22 | `VS_f` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 23 | `VS_q` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 24 | `V_a` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 25 | `V_one` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 26 | `log_a` | `ToWorkspace` | `ToWorkspace` | — |
| 27 | `log_bw` | `ToWorkspace` | `ToWorkspace` | — |
| 28 | `log_f` | `ToWorkspace` | `ToWorkspace` | — |
| 29 | `log_q` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Cbw` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 2. `F` — `cmos_nand`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS NAND`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_nand` |
| `ComponentPath` | `ee.ic.logic.cmos_nand` |
| `ComponentVariants` | `["ee.ic.logic.cmos_nand"]` |
| `ComponentVariantNames` | `["cmos_nand"]` |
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

#### 3. `FF` — `DFlipFlop`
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
| `edgeTrigger` | `ee.enum.ic.edgeTrigger.falling 1` |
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
| `tSetup` | `1 ns` |
| `tHold` | `0.5 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `outputValidity` | `false 1` |
| `outputLogic_priority` | `High` |
| `outputLogic` | `0 1` |

#### 4. `FW_a` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_a` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 5. `FW_one` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_one` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 6. `G1` — `cmos_nand`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS NAND`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_nand` |
| `ComponentPath` | `ee.ic.logic.cmos_nand` |
| `ComponentVariants` | `["ee.ic.logic.cmos_nand"]` |
| `ComponentVariantNames` | `["cmos_nand"]` |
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

#### 7. `G2` — `cmos_nand`
- **Library Path:** `ee_lib/Integrated Circuits/Logic/CMOS NAND`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.logic.cmos_nand` |
| `ComponentPath` | `ee.ic.logic.cmos_nand` |
| `ComponentVariants` | `["ee.ic.logic.cmos_nand"]` |
| `ComponentVariantNames` | `["cmos_nand"]` |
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

#### 8. `GND` — `reference`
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

#### 9. `N1` — `cmos_not`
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
| `Delay` | `4 ns` |
| `Ron` | `5 Ohm` |
| `Vf` | `0.6 V` |
| `output_state` | `ee.enum.ic.initialState.low 1` |

#### 10. `PS2S_a` — `PS-Simulink Converter`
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

#### 11. `PS2S_bw` — `PS-Simulink Converter`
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

#### 12. `PS2S_f` — `PS-Simulink Converter`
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

#### 13. `PS2S_q` — `PS-Simulink Converter`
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

#### 14. `Rbw` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `800 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 15. `Rs_a` — `resistor`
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

#### 16. `Rs_one` — `resistor`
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

#### 17. `S2PS_a` — `Simulink-PS Converter`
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

#### 18. `S2PS_one` — `Simulink-PS Converter`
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

#### 19. `Solver` — `Solver Configuration`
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

#### 20. `VS_a` — `voltage`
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

#### 21. `VS_bw` — `voltage`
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

#### 22. `VS_f` — `voltage`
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

#### 23. `VS_q` — `voltage`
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

#### 24. `V_a` — `controlled_voltage`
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

#### 25. `V_one` — `controlled_voltage`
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

#### 26. `log_a` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `a` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 27. `log_bw` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `bw` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 28. `log_f` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `f` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 29. `log_q` — `ToWorkspace`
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
2. Connect `S2PS_a [rconn:1]` ↔ `V_a [vT]`
3. Connect `V_a [p]` ↔ `Rs_a [p]`
4. Connect `S2PS_one [rconn:1]` ↔ `V_one [vT]`
5. Connect `V_one [p]` ↔ `Rs_one [p]`
6. Connect `N1 [J]` ↔ `G2 [A]`
7. Connect `G1 [J]` ↔ `F [A]`
8. Connect `G2 [J]` ↔ `F [B]`
9. Connect `FF [Qbar]` ↔ `FF [Data]`
10. Connect `VS_q [p]` ↔ `FF [Q]`
11. Connect `VS_q [V]` ↔ `PS2S_q [lconn:1]`
12. Connect `VS_f [V]` ↔ `PS2S_f [lconn:1]`
13. Connect `VS_bw [V]` ↔ `PS2S_bw [lconn:1]`
14. Connect `VS_a [V]` ↔ `PS2S_a [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_a [out:1]` → `S2PS_a [in:1]`
2. Route `FW_one [out:1]` → `S2PS_one [in:1]`
3. Route `PS2S_q [out:1]` → `log_q [in:1]`
4. Route `PS2S_f [out:1]` → `log_f [in:1]`
5. Route `PS2S_bw [out:1]` → `log_bw [in:1]`
6. Route `PS2S_a [out:1]` → `log_a [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q10_15_glitch_visibility.slx');
out = sim('q10_15_glitch_visibility');
```

![Waveform for q10_15_glitch_visibility](../../../../diagrams/waveforms/q10_15.png)
