# Q8.35 — q8_35_bms_rc_filter

- **Topic:** T8.7 Noise Measurement, Bandwidth Limiting, RMS Noise and the 1/f Corner
- **Circuit / Question:** A battery-monitor front end filters each cell tap with 1 kΩ + C. A multiplexer then steps between cells (about 50 mV difference). What is the noise/settling trade-off, and what C would you pick?
- **Simulink Model File:** [`q8_35_bms_rc_filter.slx`](../../../../simulations/models/q8_35_bms_rc_filter.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch08.m`](../../../../simulations/make_waveforms_ch08.m) (`q35`)
- **Reference Waveform:** [`q8_35.png`](../../../../diagrams/waveforms/q8_35.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.02` |
| `MaxStep` | `1e-6` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_vs1` | `FromWorkspace` | `VariableName` | `u_vs1` |
| `FW_vs1` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_vs2` | `FromWorkspace` | `VariableName` | `u_vs2` |
| `FW_vs2` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_vs3` | `FromWorkspace` | `VariableName` | `u_vs3` |
| `FW_vs3` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Vn1` | `voltage_source` | `BlockRotation` | `270` |
| `Vn1` | `voltage_source` | `BlockMirror` | `on` |
| `Vn1` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Vn1` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Vn1` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Vn1` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Vn1` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Vn1` | `voltage_source` | `SchemaVersion` | `1` |
| `Vn1` | `voltage_source` | `dc_voltage` | `0 V` |
| `Vn1` | `voltage_source` | `ac_voltage` | `0 V` |
| `Vn1` | `voltage_source` | `ac_shift` | `0 rad` |
| `Vn1` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Vn1` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Vn1` | `voltage_source` | `PSD` | `1e-12 V^2/Hz` |
| `Vn1` | `voltage_source` | `sample_time` | `5e-06 s` |
| `Vn1` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Vn1` | `voltage_source` | `user_seed` | `2501 1` |
| `Vn1` | `voltage_source` | `auto_seed` | `4168664255 1` |
| `Vn1` | `voltage_source` | `i` | `0 A` |
| `Vn1` | `voltage_source` | `v` | `0 V` |
| `Vn2` | `voltage_source` | `BlockRotation` | `270` |
| `Vn2` | `voltage_source` | `BlockMirror` | `on` |
| `Vn2` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Vn2` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Vn2` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Vn2` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Vn2` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Vn2` | `voltage_source` | `SchemaVersion` | `1` |
| `Vn2` | `voltage_source` | `dc_voltage` | `0 V` |
| `Vn2` | `voltage_source` | `ac_voltage` | `0 V` |
| `Vn2` | `voltage_source` | `ac_shift` | `0 rad` |
| `Vn2` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Vn2` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Vn2` | `voltage_source` | `PSD` | `1e-12 V^2/Hz` |
| `Vn2` | `voltage_source` | `sample_time` | `5e-06 s` |
| `Vn2` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Vn2` | `voltage_source` | `user_seed` | `2502 1` |
| `Vn2` | `voltage_source` | `auto_seed` | `4111000739 1` |
| `Vn2` | `voltage_source` | `i` | `0 A` |
| `Vn2` | `voltage_source` | `v` | `0 V` |
| `Vn3` | `voltage_source` | `BlockRotation` | `270` |
| `Vn3` | `voltage_source` | `BlockMirror` | `on` |
| `Vn3` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Vn3` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Vn3` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Vn3` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Vn3` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Vn3` | `voltage_source` | `SchemaVersion` | `1` |
| `Vn3` | `voltage_source` | `dc_voltage` | `0 V` |
| `Vn3` | `voltage_source` | `ac_voltage` | `0 V` |
| `Vn3` | `voltage_source` | `ac_shift` | `0 rad` |
| `Vn3` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Vn3` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Vn3` | `voltage_source` | `PSD` | `1e-12 V^2/Hz` |
| `Vn3` | `voltage_source` | `sample_time` | `5e-06 s` |
| `Vn3` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Vn3` | `voltage_source` | `user_seed` | `2503 1` |
| `Vn3` | `voltage_source` | `auto_seed` | `2084672538 1` |
| `Vn3` | `voltage_source` | `i` | `0 A` |
| `Vn3` | `voltage_source` | `v` | `0 V` |
| `Vs1` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vs1` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vs1` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vs1` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vs1` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vs1` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vs1` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vs1` | `controlled_voltage` | `SchemaVersion` | `1` |
| `Vs2` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vs2` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vs2` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vs2` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vs2` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vs2` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vs2` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vs2` | `controlled_voltage` | `SchemaVersion` | `1` |
| `Vs3` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vs3` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vs3` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vs3` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vs3` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vs3` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vs3` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vs3` | `controlled_voltage` | `SchemaVersion` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (29 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `C1` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `C2` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `C3` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 4 | `FW_vs1` | `FromWorkspace` | `FromWorkspace` | — |
| 5 | `FW_vs2` | `FromWorkspace` | `FromWorkspace` | — |
| 6 | `FW_vs3` | `FromWorkspace` | `FromWorkspace` | — |
| 7 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 8 | `PS2S_v1` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 9 | `PS2S_v2` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 10 | `PS2S_v3` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 11 | `R1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 12 | `R2` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 13 | `R3` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 14 | `S2PS_vs1` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 15 | `S2PS_vs2` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 16 | `S2PS_vs3` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 17 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 18 | `VS_v1` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 19 | `VS_v2` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 20 | `VS_v3` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 21 | `Vn1` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 22 | `Vn2` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 23 | `Vn3` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 24 | `Vs1` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 25 | `Vs2` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 26 | `Vs3` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 27 | `log_v1` | `ToWorkspace` | `ToWorkspace` | — |
| 28 | `log_v2` | `ToWorkspace` | `ToWorkspace` | — |
| 29 | `log_v3` | `ToWorkspace` | `ToWorkspace` | — |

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
| `c` | `1e-08 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 2. `C2` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-07 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 3. `C3` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-06 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 4. `FW_vs1` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_vs1` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 5. `FW_vs2` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_vs2` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 6. `FW_vs3` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_vs3` |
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

#### 8. `PS2S_v1` — `PS-Simulink Converter`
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

#### 9. `PS2S_v2` — `PS-Simulink Converter`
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

#### 10. `PS2S_v3` — `PS-Simulink Converter`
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

#### 11. `R1` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 12. `R2` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 13. `R3` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 14. `S2PS_vs1` — `Simulink-PS Converter`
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

#### 15. `S2PS_vs2` — `Simulink-PS Converter`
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

#### 16. `S2PS_vs3` — `Simulink-PS Converter`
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

#### 17. `Solver` — `Solver Configuration`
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

#### 18. `VS_v1` — `voltage`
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

#### 19. `VS_v2` — `voltage`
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

#### 20. `VS_v3` — `voltage`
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

#### 21. `Vn1` — `voltage_source`
- **Library Path:** `ee_lib/Sources/Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.sources.voltage_source` |
| `ComponentPath` | `ee.sources.voltage_source` |
| `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `ComponentVariantNames` | `["voltage_source"]` |
| `SchemaVersion` | `1` |
| `dc_voltage` | `0 V` |
| `ac_voltage` | `0 V` |
| `ac_shift` | `0 rad` |
| `ac_frequency` | `60 Hz` |
| `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `PSD` | `1e-12 V^2/Hz` |
| `sample_time` | `5e-06 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `2501 1` |
| `auto_seed` | `4168664255 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 22. `Vn2` — `voltage_source`
- **Library Path:** `ee_lib/Sources/Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.sources.voltage_source` |
| `ComponentPath` | `ee.sources.voltage_source` |
| `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `ComponentVariantNames` | `["voltage_source"]` |
| `SchemaVersion` | `1` |
| `dc_voltage` | `0 V` |
| `ac_voltage` | `0 V` |
| `ac_shift` | `0 rad` |
| `ac_frequency` | `60 Hz` |
| `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `PSD` | `1e-12 V^2/Hz` |
| `sample_time` | `5e-06 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `2502 1` |
| `auto_seed` | `4111000739 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 23. `Vn3` — `voltage_source`
- **Library Path:** `ee_lib/Sources/Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.sources.voltage_source` |
| `ComponentPath` | `ee.sources.voltage_source` |
| `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `ComponentVariantNames` | `["voltage_source"]` |
| `SchemaVersion` | `1` |
| `dc_voltage` | `0 V` |
| `ac_voltage` | `0 V` |
| `ac_shift` | `0 rad` |
| `ac_frequency` | `60 Hz` |
| `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `PSD` | `1e-12 V^2/Hz` |
| `sample_time` | `5e-06 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `2503 1` |
| `auto_seed` | `2084672538 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 24. `Vs1` — `controlled_voltage`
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

#### 25. `Vs2` — `controlled_voltage`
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

#### 26. `Vs3` — `controlled_voltage`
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

#### 27. `log_v1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 28. `log_v2` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v2` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 29. `log_v3` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v3` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `S2PS_vs2 [rconn:1]` ↔ `Vs2 [vT]`
2. Connect `S2PS_vs3 [rconn:1]` ↔ `Vs3 [vT]`
3. Connect `S2PS_vs1 [rconn:1]` ↔ `Vs1 [vT]`
4. Connect `GND [V]` ↔ `Solver [rconn:1]`, `Vs1 [n]`, `VS_v1 [n]`, `Vs2 [n]`, `VS_v2 [n]`, `Vs3 [n]`, `C2 [n]`, `C3 [n]`, `C1 [n]`, `VS_v3 [n]`
5. Connect `VS_v2 [V]` ↔ `PS2S_v2 [lconn:1]`
6. Connect `VS_v1 [V]` ↔ `PS2S_v1 [lconn:1]`
7. Connect `VS_v3 [V]` ↔ `PS2S_v3 [lconn:1]`
8. Connect `Vs2 [p]` ↔ `Vn2 [n]`
9. Connect `Vs1 [p]` ↔ `Vn1 [n]`
10. Connect `VS_v2 [p]` ↔ `C2 [p]`, `R2 [n]`
11. Connect `VS_v1 [p]` ↔ `R1 [n]`, `C1 [p]`
12. Connect `VS_v3 [p]` ↔ `C3 [p]`, `R3 [n]`
13. Connect `Vs3 [p]` ↔ `Vn3 [n]`
14. Connect `Vn2 [p]` ↔ `R2 [p]`
15. Connect `Vn1 [p]` ↔ `R1 [p]`
16. Connect `Vn3 [p]` ↔ `R3 [p]`

### Signal (Simulink) Connections

1. Route `FW_vs2 [out:1]` → `S2PS_vs2 [in:1]`
2. Route `FW_vs1 [out:1]` → `S2PS_vs1 [in:1]`
3. Route `PS2S_v2 [out:1]` → `log_v2 [in:1]`
4. Route `FW_vs3 [out:1]` → `S2PS_vs3 [in:1]`
5. Route `PS2S_v1 [out:1]` → `log_v1 [in:1]`
6. Route `PS2S_v3 [out:1]` → `log_v3 [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q8_35_bms_rc_filter.slx');
out = sim('q8_35_bms_rc_filter');
```

![Waveform for q8_35_bms_rc_filter](../../../../diagrams/waveforms/q8_35.png)
