# Q1.72 — q1_72_smd_resistor_temperature

- **Topic:** T1.15 SMT Parts, Markings, Resistor Types and E-Series Values
- **Circuit / Question:** A 330 Ω resistor sits across a 12 V rail. Which SMD package size can survive it?
- **Simulink Model File:** [`q1_72_smd_resistor_temperature.slx`](../../../../simulations/models/q1_72_smd_resistor_temperature.slx)
- **MATLAB Builder Script:** [`make_waveforms.m`](../../../../simulations/make_waveforms.m) (`q72`)
- **Reference Waveform:** [`q1_72.png`](../../../../diagrams/waveforms/q1_72.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `60` |
| `MaxStep` | `0.05` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_p` | `FromWorkspace` | `VariableName` | `u_p` |
| `FW_p` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `V12` | `dc_voltage` | `BlockRotation` | `270` |
| `V12` | `dc_voltage` | `BlockMirror` | `on` |
| `V12` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `V12` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `V12` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `V12` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `V12` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `V12` | `dc_voltage` | `SchemaVersion` | `1` |
| `V12` | `dc_voltage` | `v0` | `12 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (29 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `A0603` | `mass` | `fl_lib/Thermal/Thermal Elements/Thermal Mass` | `M` |
| 2 | `A1206` | `mass` | `fl_lib/Thermal/Thermal Elements/Thermal Mass` | `M` |
| 3 | `A2512` | `mass` | `fl_lib/Thermal/Thermal Elements/Thermal Mass` | `M` |
| 4 | `B0603` | `mass` | `fl_lib/Thermal/Thermal Elements/Thermal Mass` | `M` |
| 5 | `B1206` | `mass` | `fl_lib/Thermal/Thermal Elements/Thermal Mass` | `M` |
| 6 | `B2512` | `mass` | `fl_lib/Thermal/Thermal Elements/Thermal Mass` | `M` |
| 7 | `FW_p` | `FromWorkspace` | `FromWorkspace` | — |
| 8 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 9 | `H0603` | `controlled_heat_flow` | `fl_lib/Thermal/Thermal Sources/Controlled Heat Flow Rate Source` | `B`, `S`, `A` |
| 10 | `H1206` | `controlled_heat_flow` | `fl_lib/Thermal/Thermal Sources/Controlled Heat Flow Rate Source` | `B`, `S`, `A` |
| 11 | `H2512` | `controlled_heat_flow` | `fl_lib/Thermal/Thermal Sources/Controlled Heat Flow Rate Source` | `B`, `S`, `A` |
| 12 | `PS2S_t0603` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 13 | `PS2S_t1206` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 14 | `PS2S_t2512` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 15 | `R0603` | `conduction` | `fl_lib/Thermal/Thermal Elements/Conductive Heat Transfer` | `A`, `B` |
| 16 | `R1206` | `conduction` | `fl_lib/Thermal/Thermal Elements/Conductive Heat Transfer` | `A`, `B` |
| 17 | `R2512` | `conduction` | `fl_lib/Thermal/Thermal Elements/Conductive Heat Transfer` | `A`, `B` |
| 18 | `R330` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 19 | `S2PS_p` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 20 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 21 | `SolverT` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 22 | `T0603` | `temperature` | `fl_lib/Thermal/Thermal Sensors/Temperature Sensor` | `A`, `B`, `T` |
| 23 | `T1206` | `temperature` | `fl_lib/Thermal/Thermal Sensors/Temperature Sensor` | `A`, `B`, `T` |
| 24 | `T2512` | `temperature` | `fl_lib/Thermal/Thermal Sensors/Temperature Sensor` | `A`, `B`, `T` |
| 25 | `Tref` | `reference` | `fl_lib/Thermal/Thermal Elements/Thermal Reference` | `H` |
| 26 | `V12` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 27 | `log_t0603` | `ToWorkspace` | `ToWorkspace` | — |
| 28 | `log_t1206` | `ToWorkspace` | `ToWorkspace` | — |
| 29 | `log_t2512` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `A0603` — `mass`
- **Library Path:** `fl_lib/Thermal/Thermal Elements/Thermal Mass`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.thermal.elements.mass` |
| `ComponentPath` | `foundation.thermal.elements.mass` |
| `ComponentVariants` | `["foundation.thermal.elements.mass"]` |
| `ComponentVariantNames` | `["mass"]` |
| `SchemaVersion` | `1` |
| `mass_type` | `foundation.enum.constant_variable.constant 1` |
| `mass` | `1e3 kg` |
| `sp_heat` | `1000 J/(kg*K)` |
| `mass_min` | `1e-6 kg` |
| `num_ports` | `foundation.enum.numPorts2.one 1` |
| `m_priority` | `High` |
| `m` | `1 kg` |
| `T_specify` | `on` |
| `T_priority` | `High` |
| `T` | `298.15 K` |
| `Q` | `0 W` |

#### 2. `A1206` — `mass`
- **Library Path:** `fl_lib/Thermal/Thermal Elements/Thermal Mass`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.thermal.elements.mass` |
| `ComponentPath` | `foundation.thermal.elements.mass` |
| `ComponentVariants` | `["foundation.thermal.elements.mass"]` |
| `ComponentVariantNames` | `["mass"]` |
| `SchemaVersion` | `1` |
| `mass_type` | `foundation.enum.constant_variable.constant 1` |
| `mass` | `1e3 kg` |
| `sp_heat` | `1000 J/(kg*K)` |
| `mass_min` | `1e-6 kg` |
| `num_ports` | `foundation.enum.numPorts2.one 1` |
| `m_priority` | `High` |
| `m` | `1 kg` |
| `T_specify` | `on` |
| `T_priority` | `High` |
| `T` | `298.15 K` |
| `Q` | `0 W` |

#### 3. `A2512` — `mass`
- **Library Path:** `fl_lib/Thermal/Thermal Elements/Thermal Mass`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.thermal.elements.mass` |
| `ComponentPath` | `foundation.thermal.elements.mass` |
| `ComponentVariants` | `["foundation.thermal.elements.mass"]` |
| `ComponentVariantNames` | `["mass"]` |
| `SchemaVersion` | `1` |
| `mass_type` | `foundation.enum.constant_variable.constant 1` |
| `mass` | `1e3 kg` |
| `sp_heat` | `1000 J/(kg*K)` |
| `mass_min` | `1e-6 kg` |
| `num_ports` | `foundation.enum.numPorts2.one 1` |
| `m_priority` | `High` |
| `m` | `1 kg` |
| `T_specify` | `on` |
| `T_priority` | `High` |
| `T` | `298.15 K` |
| `Q` | `0 W` |

#### 4. `B0603` — `mass`
- **Library Path:** `fl_lib/Thermal/Thermal Elements/Thermal Mass`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.thermal.elements.mass` |
| `ComponentPath` | `foundation.thermal.elements.mass` |
| `ComponentVariants` | `["foundation.thermal.elements.mass"]` |
| `ComponentVariantNames` | `["mass"]` |
| `SchemaVersion` | `1` |
| `mass_type` | `foundation.enum.constant_variable.constant 1` |
| `mass` | `8e-06 kg` |
| `sp_heat` | `500 J/(kg*K)` |
| `mass_min` | `1e-6 kg` |
| `num_ports` | `foundation.enum.numPorts2.one 1` |
| `m_priority` | `High` |
| `m` | `1 kg` |
| `T_specify` | `on` |
| `T_priority` | `High` |
| `T` | `298.15 K` |
| `Q` | `0 W` |

#### 5. `B1206` — `mass`
- **Library Path:** `fl_lib/Thermal/Thermal Elements/Thermal Mass`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.thermal.elements.mass` |
| `ComponentPath` | `foundation.thermal.elements.mass` |
| `ComponentVariants` | `["foundation.thermal.elements.mass"]` |
| `ComponentVariantNames` | `["mass"]` |
| `SchemaVersion` | `1` |
| `mass_type` | `foundation.enum.constant_variable.constant 1` |
| `mass` | `2.4e-05 kg` |
| `sp_heat` | `500 J/(kg*K)` |
| `mass_min` | `1e-6 kg` |
| `num_ports` | `foundation.enum.numPorts2.one 1` |
| `m_priority` | `High` |
| `m` | `1 kg` |
| `T_specify` | `on` |
| `T_priority` | `High` |
| `T` | `298.15 K` |
| `Q` | `0 W` |

#### 6. `B2512` — `mass`
- **Library Path:** `fl_lib/Thermal/Thermal Elements/Thermal Mass`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.thermal.elements.mass` |
| `ComponentPath` | `foundation.thermal.elements.mass` |
| `ComponentVariants` | `["foundation.thermal.elements.mass"]` |
| `ComponentVariantNames` | `["mass"]` |
| `SchemaVersion` | `1` |
| `mass_type` | `foundation.enum.constant_variable.constant 1` |
| `mass` | `0.0001 kg` |
| `sp_heat` | `500 J/(kg*K)` |
| `mass_min` | `1e-6 kg` |
| `num_ports` | `foundation.enum.numPorts2.one 1` |
| `m_priority` | `High` |
| `m` | `1 kg` |
| `T_specify` | `on` |
| `T_priority` | `High` |
| `T` | `298.15 K` |
| `Q` | `0 W` |

#### 7. `FW_p` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_p` |
| `OutputAfterFinalValue` | `Holding final value` |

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

#### 9. `H0603` — `controlled_heat_flow`
- **Library Path:** `fl_lib/Thermal/Thermal Sources/Controlled Heat Flow Rate Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.thermal.sources.controlled_heat_flow` |
| `ComponentPath` | `foundation.thermal.sources.controlled_heat_flow` |
| `ComponentVariants` | `["foundation.thermal.sources.controlled_heat_flow"]` |
| `ComponentVariantNames` | `["controlled_heat_flow"]` |
| `SchemaVersion` | `1` |

#### 10. `H1206` — `controlled_heat_flow`
- **Library Path:** `fl_lib/Thermal/Thermal Sources/Controlled Heat Flow Rate Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.thermal.sources.controlled_heat_flow` |
| `ComponentPath` | `foundation.thermal.sources.controlled_heat_flow` |
| `ComponentVariants` | `["foundation.thermal.sources.controlled_heat_flow"]` |
| `ComponentVariantNames` | `["controlled_heat_flow"]` |
| `SchemaVersion` | `1` |

#### 11. `H2512` — `controlled_heat_flow`
- **Library Path:** `fl_lib/Thermal/Thermal Sources/Controlled Heat Flow Rate Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.thermal.sources.controlled_heat_flow` |
| `ComponentPath` | `foundation.thermal.sources.controlled_heat_flow` |
| `ComponentVariants` | `["foundation.thermal.sources.controlled_heat_flow"]` |
| `ComponentVariantNames` | `["controlled_heat_flow"]` |
| `SchemaVersion` | `1` |

#### 12. `PS2S_t0603` — `PS-Simulink Converter`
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
| `Unit` | `K` |
| `AffineConversion` | `off` |

#### 13. `PS2S_t1206` — `PS-Simulink Converter`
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
| `Unit` | `K` |
| `AffineConversion` | `off` |

#### 14. `PS2S_t2512` — `PS-Simulink Converter`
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
| `Unit` | `K` |
| `AffineConversion` | `off` |

#### 15. `R0603` — `conduction`
- **Library Path:** `fl_lib/Thermal/Thermal Elements/Conductive Heat Transfer`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.thermal.elements.conduction` |
| `ComponentPath` | `foundation.thermal.elements.conduction` |
| `ComponentVariants` | `["foundation.thermal.elements.conduction"]` |
| `ComponentVariantNames` | `["conduction"]` |
| `SchemaVersion` | `1` |
| `thermal_type` | `foundation.enum.ConstantVariableTabulated.Constant 1` |
| `wall_geometry` | `foundation.enum.ConductionWallGeometry.Planar 1` |
| `area` | `1e-4 m^2` |
| `thickness` | `1e-3 m` |
| `d_in` | `0.05 m` |
| `d_out` | `0.1 m` |
| `L` | `1 m` |
| `th_cond_min` | `10 W/(K*m)` |
| `th_cond` | `0.011765 W/(m*K)` |
| `th_cond_TLU` | `[413, 401, 392, 383, 371, 357, 342] W/(K*m)` |
| `temp_TLU` | `[200, 273, 400, 600, 800, 1000, 1200] K` |
| `T` | `0 K` |
| `Q` | `0 W` |

#### 16. `R1206` — `conduction`
- **Library Path:** `fl_lib/Thermal/Thermal Elements/Conductive Heat Transfer`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.thermal.elements.conduction` |
| `ComponentPath` | `foundation.thermal.elements.conduction` |
| `ComponentVariants` | `["foundation.thermal.elements.conduction"]` |
| `ComponentVariantNames` | `["conduction"]` |
| `SchemaVersion` | `1` |
| `thermal_type` | `foundation.enum.ConstantVariableTabulated.Constant 1` |
| `wall_geometry` | `foundation.enum.ConductionWallGeometry.Planar 1` |
| `area` | `1e-4 m^2` |
| `thickness` | `1e-3 m` |
| `d_in` | `0.05 m` |
| `d_out` | `0.1 m` |
| `L` | `1 m` |
| `th_cond_min` | `10 W/(K*m)` |
| `th_cond` | `0.029412 W/(m*K)` |
| `th_cond_TLU` | `[413, 401, 392, 383, 371, 357, 342] W/(K*m)` |
| `temp_TLU` | `[200, 273, 400, 600, 800, 1000, 1200] K` |
| `T` | `0 K` |
| `Q` | `0 W` |

#### 17. `R2512` — `conduction`
- **Library Path:** `fl_lib/Thermal/Thermal Elements/Conductive Heat Transfer`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.thermal.elements.conduction` |
| `ComponentPath` | `foundation.thermal.elements.conduction` |
| `ComponentVariants` | `["foundation.thermal.elements.conduction"]` |
| `ComponentVariantNames` | `["conduction"]` |
| `SchemaVersion` | `1` |
| `thermal_type` | `foundation.enum.ConstantVariableTabulated.Constant 1` |
| `wall_geometry` | `foundation.enum.ConductionWallGeometry.Planar 1` |
| `area` | `1e-4 m^2` |
| `thickness` | `1e-3 m` |
| `d_in` | `0.05 m` |
| `d_out` | `0.1 m` |
| `L` | `1 m` |
| `th_cond_min` | `10 W/(K*m)` |
| `th_cond` | `0.11765 W/(m*K)` |
| `th_cond_TLU` | `[413, 401, 392, 383, 371, 357, 342] W/(K*m)` |
| `temp_TLU` | `[200, 273, 400, 600, 800, 1000, 1200] K` |
| `T` | `0 K` |
| `Q` | `0 W` |

#### 18. `R330` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `330 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 19. `S2PS_p` — `Simulink-PS Converter`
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
| `Unit` | `W` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 20. `Solver` — `Solver Configuration`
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

#### 21. `SolverT` — `Solver Configuration`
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

#### 22. `T0603` — `temperature`
- **Library Path:** `fl_lib/Thermal/Thermal Sensors/Temperature Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.thermal.sensors.temperature` |
| `ComponentPath` | `foundation.thermal.sensors.temperature` |
| `ComponentVariants` | `["foundation.thermal.sensors.temperature"]` |
| `ComponentVariantNames` | `["temperature"]` |
| `SchemaVersion` | `1` |
| `temperature_measure` | `foundation.enum.MeasurementReference.difference 1` |

#### 23. `T1206` — `temperature`
- **Library Path:** `fl_lib/Thermal/Thermal Sensors/Temperature Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.thermal.sensors.temperature` |
| `ComponentPath` | `foundation.thermal.sensors.temperature` |
| `ComponentVariants` | `["foundation.thermal.sensors.temperature"]` |
| `ComponentVariantNames` | `["temperature"]` |
| `SchemaVersion` | `1` |
| `temperature_measure` | `foundation.enum.MeasurementReference.difference 1` |

#### 24. `T2512` — `temperature`
- **Library Path:** `fl_lib/Thermal/Thermal Sensors/Temperature Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.thermal.sensors.temperature` |
| `ComponentPath` | `foundation.thermal.sensors.temperature` |
| `ComponentVariants` | `["foundation.thermal.sensors.temperature"]` |
| `ComponentVariantNames` | `["temperature"]` |
| `SchemaVersion` | `1` |
| `temperature_measure` | `foundation.enum.MeasurementReference.difference 1` |

#### 25. `Tref` — `reference`
- **Library Path:** `fl_lib/Thermal/Thermal Elements/Thermal Reference`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.thermal.elements.reference` |
| `ComponentPath` | `foundation.thermal.elements.reference` |
| `ComponentVariants` | `["foundation.thermal.elements.reference"]` |
| `ComponentVariantNames` | `["reference"]` |
| `SchemaVersion` | `1` |

#### 26. `V12` — `dc_voltage`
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

#### 27. `log_t0603` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `t0603` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 28. `log_t1206` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `t1206` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 29. `log_t2512` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `t2512` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `T2512 [T]` ↔ `PS2S_t2512 [lconn:1]`
2. Connect `B2512 [M]` ↔ `T2512 [A]`, `R2512 [A]`, `H2512 [B]`
3. Connect `B0603 [M]` ↔ `R0603 [A]`, `H0603 [B]`, `T0603 [A]`, `SolverT [rconn:1]`
4. Connect `S2PS_p [rconn:1]` ↔ `H1206 [S]`, `H0603 [S]`, `H2512 [S]`
5. Connect `B1206 [M]` ↔ `H1206 [B]`, `T1206 [A]`, `R1206 [A]`
6. Connect `R2512 [B]` ↔ `A2512 [M]`
7. Connect `R1206 [B]` ↔ `A1206 [M]`
8. Connect `T2512 [B]` ↔ `Tref [H]`, `H0603 [A]`, `H1206 [A]`, `T1206 [B]`, `H2512 [A]`, `T0603 [B]`
9. Connect `GND [V]` ↔ `Solver [rconn:1]`, `V12 [n]`, `R330 [n]`
10. Connect `R0603 [B]` ↔ `A0603 [M]`
11. Connect `T0603 [T]` ↔ `PS2S_t0603 [lconn:1]`
12. Connect `T1206 [T]` ↔ `PS2S_t1206 [lconn:1]`
13. Connect `V12 [p]` ↔ `R330 [p]`

### Signal (Simulink) Connections

1. Route `FW_p [out:1]` → `S2PS_p [in:1]`
2. Route `PS2S_t0603 [out:1]` → `log_t0603 [in:1]`
3. Route `PS2S_t2512 [out:1]` → `log_t2512 [in:1]`
4. Route `PS2S_t1206 [out:1]` → `log_t1206 [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q1_72_smd_resistor_temperature.slx');
out = sim('q1_72_smd_resistor_temperature');
```

![Waveform for q1_72_smd_resistor_temperature](../../../../diagrams/waveforms/q1_72.png)
