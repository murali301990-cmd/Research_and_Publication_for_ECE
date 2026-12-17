# Q13.13 — q13_13_shared_reference

- **Topic:** T13.3 DAC Application Examples
- **Circuit / Question:** An 8-channel DAC shares one 2.5 V reference trace among all channels. Whenever channel A changes code, channel B (held at mid-scale) jumps by a few LSB. What's the coupling path and how do you lay it out properly?
- **Simulink Model File:** [`q13_13_shared_reference.slx`](../../../../simulations/models/q13_13_shared_reference.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch13.m`](../../../../simulations/make_waveforms_ch13.m) (`q13`)
- **Reference Waveform:** [`q13_13.png`](../../../../diagrams/waveforms/q13_13.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `4e-06` |
| `MaxStep` | `2e-10` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_ia` | `FromWorkspace` | `VariableName` | `u_ia` |
| `FW_ia` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Iaa` | `controlled_current` | `BlockRotation` | `270` |
| `Iaa` | `controlled_current` | `BlockMirror` | `on` |
| `Iaa` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Iaa` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Iaa` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Iaa` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Iaa` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Iaa` | `controlled_current` | `SchemaVersion` | `1` |
| `Iab` | `controlled_current` | `BlockRotation` | `270` |
| `Iab` | `controlled_current` | `BlockMirror` | `on` |
| `Iab` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Iab` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Iab` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Iab` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Iab` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Iab` | `controlled_current` | `SchemaVersion` | `1` |
| `Vra` | `dc_voltage` | `BlockRotation` | `270` |
| `Vra` | `dc_voltage` | `BlockMirror` | `on` |
| `Vra` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vra` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vra` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vra` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vra` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vra` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vra` | `dc_voltage` | `v0` | `2.5 V` |
| `Vrb` | `dc_voltage` | `BlockRotation` | `270` |
| `Vrb` | `dc_voltage` | `BlockMirror` | `on` |
| `Vrb` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vrb` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vrb` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vrb` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vrb` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vrb` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vrb` | `dc_voltage` | `v0` | `2.5 V` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_ia` | `Iaa:R1` | `[0 0; 1e-6 0; 1.02e-6 2e-3; T 2e-3]` | `A` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (32 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Cd1` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Cd2` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `Csa` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 4 | `Csb` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 5 | `FW_ia` | `FromWorkspace` | `FromWorkspace` | — |
| 6 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 7 | `Iaa` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 8 | `Iab` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 9 | `Lta` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 10 | `Ltb` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 11 | `PS2S_vba` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 12 | `PS2S_vbb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 13 | `PS2S_vra` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 14 | `PS2S_vrb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 15 | `Rba` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 16 | `Rbb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 17 | `Rca` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 18 | `Rcb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 19 | `Roa` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 20 | `Rob` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 21 | `S2PS_ia` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 22 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 23 | `VS_vba` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 24 | `VS_vbb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 25 | `VS_vra` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 26 | `VS_vrb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 27 | `Vra` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 28 | `Vrb` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 29 | `log_vba` | `ToWorkspace` | `ToWorkspace` | — |
| 30 | `log_vbb` | `ToWorkspace` | `ToWorkspace` | — |
| 31 | `log_vra` | `ToWorkspace` | `ToWorkspace` | — |
| 32 | `log_vrb` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Cd1` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `100e-9 F` |
| `r` | `0.02 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `2.5 V` |

#### 2. `Cd2` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `10e-6 F` |
| `r` | `0.01 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `2.5 V` |

#### 3. `Csa` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `20e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `2.5 V` |

#### 4. `Csb` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `20e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `2.5 V` |

#### 5. `FW_ia` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_ia` |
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

#### 7. `Iaa` — `controlled_current`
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

#### 8. `Iab` — `controlled_current`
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

#### 9. `Lta` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `15e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 10. `Ltb` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `15e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 11. `PS2S_vba` — `PS-Simulink Converter`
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

#### 12. `PS2S_vbb` — `PS-Simulink Converter`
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

#### 13. `PS2S_vra` — `PS-Simulink Converter`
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

#### 14. `PS2S_vrb` — `PS-Simulink Converter`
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

#### 15. `Rba` — `resistor`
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

#### 16. `Rbb` — `resistor`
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

#### 17. `Rca` — `resistor`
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

#### 18. `Rcb` — `resistor`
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

#### 19. `Roa` — `resistor`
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

#### 20. `Rob` — `resistor`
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

#### 21. `S2PS_ia` — `Simulink-PS Converter`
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

#### 23. `VS_vba` — `voltage`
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

#### 24. `VS_vbb` — `voltage`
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

#### 25. `VS_vra` — `voltage`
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

#### 26. `VS_vrb` — `voltage`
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

#### 27. `Vra` — `dc_voltage`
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
| `v0` | `2.5 V` |

#### 28. `Vrb` — `dc_voltage`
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
| `v0` | `2.5 V` |

#### 29. `log_vba` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vba` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 30. `log_vbb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vbb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 31. `log_vra` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vra` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 32. `log_vrb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vrb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `Vra [n]`, `VS_vra [n]`, `Vrb [n]`, `GND [V]`, `VS_vbb [n]`, `Cd2 [n]`, `Cd1 [n]`, `Csb [n]`, `Iab [head]`, `VS_vrb [n]`, `Rcb [n]`, `Csa [n]`, `VS_vba [n]`, `Rca [n]`, `Iaa [head]`
2. Connect `S2PS_ia [rconn:1]` ↔ `Iaa [iT]`, `Iab [iT]`
3. Connect `VS_vbb [V]` ↔ `PS2S_vbb [lconn:1]`
4. Connect `Vra [p]` ↔ `Roa [p]`
5. Connect `VS_vra [V]` ↔ `PS2S_vra [lconn:1]`
6. Connect `VS_vba [V]` ↔ `PS2S_vba [lconn:1]`
7. Connect `VS_vbb [p]` ↔ `Rcb [p]`, `Rbb [n]`
8. Connect `Vrb [p]` ↔ `Rob [p]`
9. Connect `VS_vra [p]` ↔ `Csa [p]`, `Lta [n]`, `Iaa [tail]`, `Rba [p]`
10. Connect `VS_vba [p]` ↔ `Rca [p]`, `Rba [n]`
11. Connect `Roa [n]` ↔ `Lta [p]`
12. Connect `Rob [n]` ↔ `Ltb [p]`
13. Connect `VS_vrb [V]` ↔ `PS2S_vrb [lconn:1]`
14. Connect `Ltb [n]` ↔ `Rbb [p]`, `Csb [p]`, `Cd1 [p]`, `Cd2 [p]`, `Iab [tail]`, `VS_vrb [p]`

### Signal (Simulink) Connections

1. Route `FW_ia [out:1]` → `S2PS_ia [in:1]`
2. Route `PS2S_vbb [out:1]` → `log_vbb [in:1]`
3. Route `PS2S_vra [out:1]` → `log_vra [in:1]`
4. Route `PS2S_vba [out:1]` → `log_vba [in:1]`
5. Route `PS2S_vrb [out:1]` → `log_vrb [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q13_13_shared_reference.slx');
out = sim('q13_13_shared_reference');
```

![Waveform for q13_13_shared_reference](../../../../diagrams/waveforms/q13_13.png)
