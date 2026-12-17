# Q1.73 — q1_73_tcr_divider_drift

- **Topic:** T1.15 SMT Parts, Markings, Resistor Types and E-Series Values
- **Circuit / Question:** A 10:1 precision divider (90 kΩ / 10 kΩ) sets the gain of a measurement. Over 0–85 °C its ratio drifts by 1 %, even though both resistors are 1 %, 100 ppm/°C parts. Why, and what should you use?
- **Simulink Model File:** [`q1_73_tcr_divider_drift.slx`](../../../../simulations/models/q1_73_tcr_divider_drift.slx)
- **MATLAB Builder Script:** [`make_waveforms.m`](../../../../simulations/make_waveforms.m) (`q73`)
- **Reference Waveform:** [`q1_73.png`](../../../../diagrams/waveforms/q1_73.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `1` |
| `MaxStep` | `2e-3` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_rba` | `FromWorkspace` | `VariableName` | `u_rba` |
| `FW_rba` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_rbb` | `FromWorkspace` | `VariableName` | `u_rbb` |
| `FW_rbb` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_rbc` | `FromWorkspace` | `VariableName` | `u_rbc` |
| `FW_rbc` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_rta` | `FromWorkspace` | `VariableName` | `u_rta` |
| `FW_rta` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_rtb` | `FromWorkspace` | `VariableName` | `u_rtb` |
| `FW_rtb` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_rtc` | `FromWorkspace` | `VariableName` | `u_rtc` |
| `FW_rtc` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `V10` | `dc_voltage` | `BlockRotation` | `270` |
| `V10` | `dc_voltage` | `BlockMirror` | `on` |
| `V10` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `V10` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `V10` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `V10` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `V10` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `V10` | `dc_voltage` | `SchemaVersion` | `1` |
| `V10` | `dc_voltage` | `v0` | `10 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (30 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `FW_rba` | `FromWorkspace` | `FromWorkspace` | — |
| 2 | `FW_rbb` | `FromWorkspace` | `FromWorkspace` | — |
| 3 | `FW_rbc` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `FW_rta` | `FromWorkspace` | `FromWorkspace` | — |
| 5 | `FW_rtb` | `FromWorkspace` | `FromWorkspace` | — |
| 6 | `FW_rtc` | `FromWorkspace` | `FromWorkspace` | — |
| 7 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 8 | `PS2S_va` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 9 | `PS2S_vb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 10 | `PS2S_vc` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 11 | `Rba` | `variable_resistor` | `fl_lib/Electrical/Electrical Elements/Variable Resistor` | `R`, `p`, `n` |
| 12 | `Rbb` | `variable_resistor` | `fl_lib/Electrical/Electrical Elements/Variable Resistor` | `R`, `p`, `n` |
| 13 | `Rbc` | `variable_resistor` | `fl_lib/Electrical/Electrical Elements/Variable Resistor` | `R`, `p`, `n` |
| 14 | `Rta` | `variable_resistor` | `fl_lib/Electrical/Electrical Elements/Variable Resistor` | `R`, `p`, `n` |
| 15 | `Rtb` | `variable_resistor` | `fl_lib/Electrical/Electrical Elements/Variable Resistor` | `R`, `p`, `n` |
| 16 | `Rtc` | `variable_resistor` | `fl_lib/Electrical/Electrical Elements/Variable Resistor` | `R`, `p`, `n` |
| 17 | `S2PS_rba` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 18 | `S2PS_rbb` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 19 | `S2PS_rbc` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 20 | `S2PS_rta` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 21 | `S2PS_rtb` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 22 | `S2PS_rtc` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 23 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 24 | `V10` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 25 | `VS_va` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 26 | `VS_vb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 27 | `VS_vc` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 28 | `log_va` | `ToWorkspace` | `ToWorkspace` | — |
| 29 | `log_vb` | `ToWorkspace` | `ToWorkspace` | — |
| 30 | `log_vc` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `FW_rba` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_rba` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 2. `FW_rbb` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_rbb` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 3. `FW_rbc` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_rbc` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 4. `FW_rta` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_rta` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 5. `FW_rtb` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_rtb` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 6. `FW_rtc` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_rtc` |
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

#### 8. `PS2S_va` — `PS-Simulink Converter`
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

#### 9. `PS2S_vb` — `PS-Simulink Converter`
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

#### 10. `PS2S_vc` — `PS-Simulink Converter`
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

#### 11. `Rba` — `variable_resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Variable Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.variable_resistor` |
| `ComponentPath` | `foundation.electrical.elements.variable_resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.variable_resistor"]` |
| `ComponentVariantNames` | `["variable_resistor"]` |
| `SchemaVersion` | `1` |
| `Rmin` | `0 Ohm` |
| `thermalEnable` | `false 1` |
| `thermal_mass` | `1 J/K` |
| `i` | `0 A` |
| `v` | `0 V` |
| `T` | `300 K` |

#### 12. `Rbb` — `variable_resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Variable Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.variable_resistor` |
| `ComponentPath` | `foundation.electrical.elements.variable_resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.variable_resistor"]` |
| `ComponentVariantNames` | `["variable_resistor"]` |
| `SchemaVersion` | `1` |
| `Rmin` | `0 Ohm` |
| `thermalEnable` | `false 1` |
| `thermal_mass` | `1 J/K` |
| `i` | `0 A` |
| `v` | `0 V` |
| `T` | `300 K` |

#### 13. `Rbc` — `variable_resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Variable Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.variable_resistor` |
| `ComponentPath` | `foundation.electrical.elements.variable_resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.variable_resistor"]` |
| `ComponentVariantNames` | `["variable_resistor"]` |
| `SchemaVersion` | `1` |
| `Rmin` | `0 Ohm` |
| `thermalEnable` | `false 1` |
| `thermal_mass` | `1 J/K` |
| `i` | `0 A` |
| `v` | `0 V` |
| `T` | `300 K` |

#### 14. `Rta` — `variable_resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Variable Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.variable_resistor` |
| `ComponentPath` | `foundation.electrical.elements.variable_resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.variable_resistor"]` |
| `ComponentVariantNames` | `["variable_resistor"]` |
| `SchemaVersion` | `1` |
| `Rmin` | `0 Ohm` |
| `thermalEnable` | `false 1` |
| `thermal_mass` | `1 J/K` |
| `i` | `0 A` |
| `v` | `0 V` |
| `T` | `300 K` |

#### 15. `Rtb` — `variable_resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Variable Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.variable_resistor` |
| `ComponentPath` | `foundation.electrical.elements.variable_resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.variable_resistor"]` |
| `ComponentVariantNames` | `["variable_resistor"]` |
| `SchemaVersion` | `1` |
| `Rmin` | `0 Ohm` |
| `thermalEnable` | `false 1` |
| `thermal_mass` | `1 J/K` |
| `i` | `0 A` |
| `v` | `0 V` |
| `T` | `300 K` |

#### 16. `Rtc` — `variable_resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Variable Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.variable_resistor` |
| `ComponentPath` | `foundation.electrical.elements.variable_resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.variable_resistor"]` |
| `ComponentVariantNames` | `["variable_resistor"]` |
| `SchemaVersion` | `1` |
| `Rmin` | `0 Ohm` |
| `thermalEnable` | `false 1` |
| `thermal_mass` | `1 J/K` |
| `i` | `0 A` |
| `v` | `0 V` |
| `T` | `300 K` |

#### 17. `S2PS_rba` — `Simulink-PS Converter`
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
| `Unit` | `Ohm` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 18. `S2PS_rbb` — `Simulink-PS Converter`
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
| `Unit` | `Ohm` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 19. `S2PS_rbc` — `Simulink-PS Converter`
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
| `Unit` | `Ohm` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 20. `S2PS_rta` — `Simulink-PS Converter`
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
| `Unit` | `Ohm` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 21. `S2PS_rtb` — `Simulink-PS Converter`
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
| `Unit` | `Ohm` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 22. `S2PS_rtc` — `Simulink-PS Converter`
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
| `Unit` | `Ohm` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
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

#### 24. `V10` — `dc_voltage`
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
| `v0` | `10 V` |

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

#### 28. `log_va` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `va` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 29. `log_vb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 30. `log_vc` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vc` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `VS_vb [V]` ↔ `PS2S_vb [lconn:1]`
2. Connect `GND [V]` ↔ `V10 [n]`, `VS_va [n]`, `Rbc [n]`, `VS_vb [n]`, `Rbb [n]`, `Rba [n]`, `VS_vc [n]`, `Solver [rconn:1]`
3. Connect `S2PS_rta [rconn:1]` ↔ `Rta [R]`
4. Connect `VS_va [V]` ↔ `PS2S_va [lconn:1]`
5. Connect `VS_vc [V]` ↔ `PS2S_vc [lconn:1]`
6. Connect `S2PS_rtb [rconn:1]` ↔ `Rtb [R]`
7. Connect `S2PS_rbb [rconn:1]` ↔ `Rbb [R]`
8. Connect `VS_vb [p]` ↔ `Rbb [p]`, `Rtb [n]`
9. Connect `V10 [p]` ↔ `Rta [p]`, `Rtc [p]`, `Rtb [p]`
10. Connect `S2PS_rbc [rconn:1]` ↔ `Rbc [R]`
11. Connect `S2PS_rba [rconn:1]` ↔ `Rba [R]`
12. Connect `VS_va [p]` ↔ `Rba [p]`, `Rta [n]`
13. Connect `VS_vc [p]` ↔ `Rbc [p]`, `Rtc [n]`
14. Connect `S2PS_rtc [rconn:1]` ↔ `Rtc [R]`

### Signal (Simulink) Connections

1. Route `FW_rtb [out:1]` → `S2PS_rtb [in:1]`
2. Route `FW_rta [out:1]` → `S2PS_rta [in:1]`
3. Route `FW_rbb [out:1]` → `S2PS_rbb [in:1]`
4. Route `FW_rba [out:1]` → `S2PS_rba [in:1]`
5. Route `PS2S_vb [out:1]` → `log_vb [in:1]`
6. Route `FW_rbc [out:1]` → `S2PS_rbc [in:1]`
7. Route `FW_rtc [out:1]` → `S2PS_rtc [in:1]`
8. Route `PS2S_vc [out:1]` → `log_vc [in:1]`
9. Route `PS2S_va [out:1]` → `log_va [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q1_73_tcr_divider_drift.slx');
out = sim('q1_73_tcr_divider_drift');
```

![Waveform for q1_73_tcr_divider_drift](../../../../diagrams/waveforms/q1_73.png)
