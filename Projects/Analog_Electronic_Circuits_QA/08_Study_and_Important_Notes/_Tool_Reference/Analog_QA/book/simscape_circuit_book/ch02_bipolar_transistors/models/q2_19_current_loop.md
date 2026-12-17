# Q2.19 — q2_19_current_loop

- **Topic:** T2.4 Transistor Current Source and Compliance
- **Circuit / Question:** A sensor 200 m away must send its reading to a controller. Why does industry use a 4–20 mA current loop instead of a 0–5 V signal, and how does a transistor current sink do it?
- **Simulink Model File:** [`q2_19_current_loop.slx`](../../../../simulations/models/q2_19_current_loop.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch02.m`](../../../../simulations/make_waveforms_ch02.m) (`q19`)
- **Reference Waveform:** [`q2_19.png`](../../../../diagrams/waveforms/q2_19.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.06` |
| `MaxStep` | `5e-5` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_n` | `FromWorkspace` | `VariableName` | `u_n` |
| `FW_n` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_rw` | `FromWorkspace` | `VariableName` | `u_rw` |
| `FW_rw` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Vb` | `dc_voltage` | `BlockRotation` | `270` |
| `Vb` | `dc_voltage` | `BlockMirror` | `on` |
| `Vb` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vb` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vb` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vb` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vb` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vb` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vb` | `dc_voltage` | `v0` | `3.05 V` |
| `Vl` | `dc_voltage` | `BlockRotation` | `270` |
| `Vl` | `dc_voltage` | `BlockMirror` | `on` |
| `Vl` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vl` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vl` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vl` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vl` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vl` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vl` | `dc_voltage` | `v0` | `24 V` |
| `Vn` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vn` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vn` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vn` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vn` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vn` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vn` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vn` | `controlled_voltage` | `SchemaVersion` | `1` |
| `Vn2` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vn2` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vn2` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vn2` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vn2` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vn2` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vn2` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vn2` | `controlled_voltage` | `SchemaVersion` | `1` |
| `Vsig` | `dc_voltage` | `BlockRotation` | `270` |
| `Vsig` | `dc_voltage` | `BlockMirror` | `on` |
| `Vsig` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vsig` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vsig` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vsig` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vsig` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vsig` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vsig` | `dc_voltage` | `v0` | `3 V` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_n` | `Vn:R1` | `[t sin(2*pi*50*t)]` | `V` |
| `u_rw` | `Rw1:L1` | `[0 1; T 1]` | `Ohm` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (27 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `FW_n` | `FromWorkspace` | `FromWorkspace` | — |
| 2 | `FW_rw` | `FromWorkspace` | `FromWorkspace` | — |
| 3 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 4 | `PS2S_vrx` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 5 | `PS2S_vv` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 6 | `Q` | `Simscape variant` | `ee_lib/Semiconductors & Converters/NPN Bipolar Transistor` | `B`, `C`, `E` |
| 7 | `RE` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 8 | `Rin` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 9 | `Rrx` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 10 | `Rw1` | `variable_resistor` | `fl_lib/Electrical/Electrical Elements/Variable Resistor` | `R`, `p`, `n` |
| 11 | `Rw2` | `variable_resistor` | `fl_lib/Electrical/Electrical Elements/Variable Resistor` | `R`, `p`, `n` |
| 12 | `Rw3` | `variable_resistor` | `fl_lib/Electrical/Electrical Elements/Variable Resistor` | `R`, `p`, `n` |
| 13 | `S2PS_Rw2` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 14 | `S2PS_Rw3` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 15 | `S2PS_n` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 16 | `S2PS_n2` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 17 | `S2PS_rw` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 18 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 19 | `VS_vrx` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 20 | `VS_vv` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 21 | `Vb` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 22 | `Vl` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 23 | `Vn` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 24 | `Vn2` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 25 | `Vsig` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 26 | `log_vrx` | `ToWorkspace` | `ToWorkspace` | — |
| 27 | `log_vv` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `FW_n` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_n` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 2. `FW_rw` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_rw` |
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

#### 4. `PS2S_vrx` — `PS-Simulink Converter`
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

#### 5. `PS2S_vv` — `PS-Simulink Converter`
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

#### 6. `Q` — `Simscape variant`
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
| `BF` | `100 1` |
| `IS` | `1e-14 A` |
| `VAF` | `100 V` |
| `hfe` | `100 1` |
| `hoe` | `50e-6 1/Ohm` |
| `Ic_h` | `1 mA` |
| `Vce_h` | `5 V` |
| `V1` | `0.55 V` |
| `I1` | `0.5 mA` |
| `BR` | `1 1` |
| `Tmeas` | `25 degC` |
| `RC` | `0.01 Ohm` |
| `RE` | `1e-4 Ohm` |
| `RB` | `1 Ohm` |
| `C_BC` | `5 pF` |
| `C_BE` | `5 pF` |
| `TF` | `0 us` |
| `TR` | `0 us` |
| `prmDatasheet` | `1 1` |
| `prmEquCoeff` | `2 1` |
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

#### 7. `RE` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `200 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 8. `Rin` — `resistor`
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

#### 9. `Rrx` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `250 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 10. `Rw1` — `variable_resistor`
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

#### 11. `Rw2` — `variable_resistor`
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

#### 12. `Rw3` — `variable_resistor`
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

#### 13. `S2PS_Rw2` — `Simulink-PS Converter`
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

#### 14. `S2PS_Rw3` — `Simulink-PS Converter`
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

#### 15. `S2PS_n` — `Simulink-PS Converter`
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

#### 16. `S2PS_n2` — `Simulink-PS Converter`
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

#### 17. `S2PS_rw` — `Simulink-PS Converter`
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

#### 19. `VS_vrx` — `voltage`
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

#### 20. `VS_vv` — `voltage`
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

#### 21. `Vb` — `dc_voltage`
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
| `v0` | `3.05 V` |

#### 22. `Vl` — `dc_voltage`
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
| `v0` | `24 V` |

#### 23. `Vn` — `controlled_voltage`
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

#### 24. `Vn2` — `controlled_voltage`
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

#### 25. `Vsig` — `dc_voltage`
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
| `v0` | `3 V` |

#### 26. `log_vrx` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vrx` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 27. `log_vv` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vv` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `S2PS_Rw2 [rconn:1]` ↔ `Rw2 [R]`
2. Connect `Rw1 [n]` ↔ `Q [C]`
3. Connect `VS_vv [p]` ↔ `Rin [p]`, `Rw3 [n]`
4. Connect `VS_vrx [V]` ↔ `PS2S_vrx [lconn:1]`
5. Connect `VS_vv [V]` ↔ `PS2S_vv [lconn:1]`
6. Connect `GND [V]` ↔ `VS_vv [n]`, `Solver [rconn:1]`, `Vl [n]`, `Rw2 [n]`, `Vn2 [n]`, `Rin [n]`
7. Connect `S2PS_n2 [rconn:1]` ↔ `Vn2 [vT]`
8. Connect `VS_vrx [p]` ↔ `Rrx [p]`, `Vl [p]`
9. Connect `S2PS_Rw3 [rconn:1]` ↔ `Rw3 [R]`
10. Connect `Vn2 [p]` ↔ `Vsig [n]`
11. Connect `S2PS_rw [rconn:1]` ↔ `Rw1 [R]`
12. Connect `Rrx [n]` ↔ `VS_vrx [n]`, `Rw1 [p]`
13. Connect `Vsig [p]` ↔ `Rw3 [p]`
14. Connect `Vb [p]` ↔ `Q [B]`
15. Connect `Q [E]` ↔ `RE [p]`
16. Connect `RE [n]` ↔ `Vb [n]`, `Vn [p]`
17. Connect `S2PS_n [rconn:1]` ↔ `Vn [vT]`
18. Connect `Vn [n]` ↔ `Rw2 [p]`

### Signal (Simulink) Connections

1. Route `FW_n [out:1]` → `S2PS_n2 [in:1]`, `S2PS_n [in:1]`
2. Route `FW_rw [out:1]` → `S2PS_Rw2 [in:1]`, `S2PS_Rw3 [in:1]`, `S2PS_rw [in:1]`
3. Route `PS2S_vrx [out:1]` → `log_vrx [in:1]`
4. Route `PS2S_vv [out:1]` → `log_vv [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q2_19_current_loop.slx');
out = sim('q2_19_current_loop');
```

![Waveform for q2_19_current_loop](../../../../diagrams/waveforms/q2_19.png)
