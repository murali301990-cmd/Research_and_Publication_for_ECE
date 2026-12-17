# Q2.13 — q2_13_zener_follower

- **Topic:** T2.3 Emitter Follower: Impedance Transformation, Regulators and Biasing
- **Circuit / Question:** You need +10 V at 0–100 mA from an unregulated 20–25 V. Compare a plain zener regulator with a zener plus emitter follower: output regulation, zener current and dissipation.
- **Simulink Model File:** [`q2_13_zener_follower.slx`](../../../../simulations/models/q2_13_zener_follower.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch02.m`](../../../../simulations/make_waveforms_ch02.m) (`q13`)
- **Reference Waveform:** [`q2_13.png`](../../../../diagrams/waveforms/q2_13.png)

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
| `FW_il` | `FromWorkspace` | `VariableName` | `u_il` |
| `FW_il` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `La` | `controlled_current` | `BlockRotation` | `270` |
| `La` | `controlled_current` | `BlockMirror` | `on` |
| `La` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `La` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `La` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `La` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `La` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `La` | `controlled_current` | `SchemaVersion` | `1` |
| `Lb` | `controlled_current` | `BlockRotation` | `270` |
| `Lb` | `controlled_current` | `BlockMirror` | `on` |
| `Lb` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Lb` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Lb` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Lb` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Lb` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Lb` | `controlled_current` | `SchemaVersion` | `1` |
| `Vin` | `dc_voltage` | `BlockRotation` | `270` |
| `Vin` | `dc_voltage` | `BlockMirror` | `on` |
| `Vin` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vin` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vin` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vin` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vin` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vin` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vin` | `dc_voltage` | `v0` | `20 V` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_il` | `La:R1` | `[0 0; 1 0.1]` | `A` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (26 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Da` | `pwl_diode` | `fl_lib/Electrical/Electrical Elements/Diode` | `p`, `n` |
| 2 | `Db` | `pwl_diode` | `fl_lib/Electrical/Electrical Elements/Diode` | `p`, `n` |
| 3 | `FW_il` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 5 | `IS_iza` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 6 | `IS_izb` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 7 | `La` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 8 | `Lb` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 9 | `PS2S_iza` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 10 | `PS2S_izb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 11 | `PS2S_va` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 12 | `PS2S_vb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 13 | `Q` | `Simscape variant` | `ee_lib/Semiconductors & Converters/NPN Bipolar Transistor` | `B`, `C`, `E` |
| 14 | `Ra` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 15 | `Rb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 16 | `Rc` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 17 | `S2PS_il` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 18 | `S2PS_il2` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 19 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 20 | `VS_va` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 21 | `VS_vb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 22 | `Vin` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 23 | `log_iza` | `ToWorkspace` | `ToWorkspace` | — |
| 24 | `log_izb` | `ToWorkspace` | `ToWorkspace` | — |
| 25 | `log_va` | `ToWorkspace` | `ToWorkspace` | — |
| 26 | `log_vb` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Da` — `pwl_diode`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Diode`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.pwl_diode` |
| `ComponentPath` | `foundation.electrical.elements.pwl_diode` |
| `ComponentVariants` | `["foundation.electrical.elements.pwl_diode"]` |
| `ComponentVariantNames` | `["pwl_diode"]` |
| `SchemaVersion` | `1` |
| `Vf` | `9.95 V` |
| `Ron` | `5 Ohm` |
| `Goff` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 2. `Db` — `pwl_diode`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Diode`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.pwl_diode` |
| `ComponentPath` | `foundation.electrical.elements.pwl_diode` |
| `ComponentVariants` | `["foundation.electrical.elements.pwl_diode"]` |
| `ComponentVariantNames` | `["pwl_diode"]` |
| `SchemaVersion` | `1` |
| `Vf` | `10.55 V` |
| `Ron` | `5 Ohm` |
| `Goff` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 3. `FW_il` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_il` |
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

#### 5. `IS_iza` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 6. `IS_izb` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 7. `La` — `controlled_current`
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

#### 8. `Lb` — `controlled_current`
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

#### 9. `PS2S_iza` — `PS-Simulink Converter`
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

#### 10. `PS2S_izb` — `PS-Simulink Converter`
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

#### 11. `PS2S_va` — `PS-Simulink Converter`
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

#### 12. `PS2S_vb` — `PS-Simulink Converter`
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

#### 13. `Q` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/NPN Bipolar Transistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.bjt_npn` |
| `ComponentPath` | `ee.semiconductors.bjt_npn` |
| `ComponentVariants` | `["ee.semiconductors.bjt_npn","ee.semiconductors.bjt_npn_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:bjt_npn_sscx:noThermalPort","physmod:ee:library:comments:semiconductors:bjt_npn_sscx:showThermalPort"]` |
| `SchemaVersion` | `1` |
| `parameterization` | `2 1` |
| `BF` | `60 1` |
| `IS` | `1e-13 A` |
| `VAF` | `100 V` |
| `hfe` | `100 1` |
| `hoe` | `50e-6 1/Ohm` |
| `Ic_h` | `1 mA` |
| `Vce_h` | `5 V` |
| `V1` | `0.55 V` |
| `I1` | `0.5 mA` |
| `BR` | `1 1` |
| `Tmeas` | `25 degC` |
| `RC` | `0.1 Ohm` |
| `RE` | `1e-4 Ohm` |
| `RB` | `1 Ohm` |
| `C_BC` | `5 pF` |
| `C_BE` | `5 pF` |
| `TF` | `0 us` |
| `TR` | `0 us` |
| `prmDatasheet` | `1 1` |
| `prmEquCoeff` | `1 1` |
| `hfe_T2` | `125 1` |
| `XTB` | `0 1` |
| `V1_T2` | `0.45 V` |
| `I1_T2` | `0.5 mA` |
| `Tmeas2` | `125 degC` |
| `EG` | `1.11 eV` |
| `XTI` | `3 1` |
| `TdeviceDatasheet` | `25 degC` |
| `TdeviceEquCoeff` | `25 degC` |
| `ec` | `1 1` |
| `ib` | `0 A` |
| `ic` | `0 A` |
| `vce` | `0 V` |
| `vbe` | `0 V` |
| `Qbc_priority` | `High` |
| `Qbc` | `0 C` |
| `Qbe_priority` | `High` |
| `Qbe` | `0 C` |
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

#### 14. `Ra` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `91 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 15. `Rb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1300 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 16. `Rc` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `22 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 17. `S2PS_il` — `Simulink-PS Converter`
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

#### 18. `S2PS_il2` — `Simulink-PS Converter`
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

#### 20. `VS_va` — `voltage`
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

#### 21. `VS_vb` — `voltage`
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

#### 22. `Vin` — `dc_voltage`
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
| `v0` | `20 V` |

#### 23. `log_iza` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `iza` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 24. `log_izb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `izb` |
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

1. Connect `IS_izb [I]` ↔ `PS2S_izb [lconn:1]`
2. Connect `VS_vb [p]` ↔ `Lb [tail]`, `Q [E]`
3. Connect `GND [V]` ↔ `Vin [n]`, `Da [n]`, `Solver [rconn:1]`, `Db [n]`, `La [head]`, `VS_va [n]`, `Lb [head]`, `VS_vb [n]`
4. Connect `Vin [p]` ↔ `Ra [p]`, `Rc [p]`, `Rb [p]`
5. Connect `VS_vb [V]` ↔ `PS2S_vb [lconn:1]`
6. Connect `S2PS_il [rconn:1]` ↔ `La [iT]`
7. Connect `VS_va [V]` ↔ `PS2S_va [lconn:1]`
8. Connect `VS_va [p]` ↔ `IS_iza [p]`, `Ra [n]`, `La [tail]`
9. Connect `S2PS_il2 [rconn:1]` ↔ `Lb [iT]`
10. Connect `Rb [n]` ↔ `Q [B]`, `IS_izb [p]`
11. Connect `Rc [n]` ↔ `Q [C]`
12. Connect `IS_iza [I]` ↔ `PS2S_iza [lconn:1]`
13. Connect `IS_iza [n]` ↔ `Da [p]`
14. Connect `IS_izb [n]` ↔ `Db [p]`

### Signal (Simulink) Connections

1. Route `FW_il [out:1]` → `S2PS_il [in:1]`, `S2PS_il2 [in:1]`
2. Route `PS2S_iza [out:1]` → `log_iza [in:1]`
3. Route `PS2S_vb [out:1]` → `log_vb [in:1]`
4. Route `PS2S_va [out:1]` → `log_va [in:1]`
5. Route `PS2S_izb [out:1]` → `log_izb [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q2_13_zener_follower.slx');
out = sim('q2_13_zener_follower');
```

![Waveform for q2_13_zener_follower](../../../../diagrams/waveforms/q2_13.png)
