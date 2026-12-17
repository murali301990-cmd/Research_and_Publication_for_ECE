# Q3.55 — q3_55_pcb_thermal

- **Topic:** T3.11 MOSFETs in Linear Service: Paralleling, Thermal Runaway, SOA
- **Circuit / Question:** A D-PAK MOSFET dissipates 2 W on an FR-4 board. With the minimum footprint pad its junction runs too hot. How much does a large copper area with thermal vias help, and how long does it take to heat up?
- **Simulink Model File:** [`q3_55_pcb_thermal.slx`](../../../../simulations/models/q3_55_pcb_thermal.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch03.m`](../../../../simulations/make_waveforms_ch03.m) (`q55`)
- **Reference Waveform:** [`q3_55.png`](../../../../diagrams/waveforms/q3_55.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `2500` |
| `MaxStep` | `2` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `Pin` | `Step` | `Time` | `10` |
| `Pin` | `Step` | `FinalValue` | `2` |
| `Pin` | `Step` | `SampleTime` | `0` |
| `Pw` | `dc_voltage` | `BlockRotation` | `270` |
| `Pw` | `dc_voltage` | `BlockMirror` | `on` |
| `Pw` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Pw` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Pw` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Pw` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Pw` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Pw` | `dc_voltage` | `SchemaVersion` | `1` |
| `Pw` | `dc_voltage` | `v0` | `1 V` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_vac` | `Vac:R1` | `[t vrms*sqrt(2)*sin(2*pi*50*t)]` | `V` |
| `u_vs` | `Vs:R1` | `[t 230*sqrt(2)*sin(2*pi*50*t)]` | `V` |

### Parameter Sweeps / Variants in Script

- `Psign.Gain` = `'-1'`
- `Solver.DoDC` = `'on'`

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (26 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Amb` | `mass` | `fl_lib/Thermal/Thermal Elements/Thermal Mass` | `M` |
| 2 | `Ba` | `mass` | `fl_lib/Thermal/Thermal Elements/Thermal Mass` | `M` |
| 3 | `Bb` | `mass` | `fl_lib/Thermal/Thermal Elements/Thermal Mass` | `M` |
| 4 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 5 | `Ha` | `controlled_heat_flow` | `fl_lib/Thermal/Thermal Sources/Controlled Heat Flow Rate Source` | `B`, `S`, `A` |
| 6 | `Hb` | `controlled_heat_flow` | `fl_lib/Thermal/Thermal Sources/Controlled Heat Flow Rate Source` | `B`, `S`, `A` |
| 7 | `Ja` | `mass` | `fl_lib/Thermal/Thermal Elements/Thermal Mass` | `M` |
| 8 | `Jb` | `mass` | `fl_lib/Thermal/Thermal Elements/Thermal Mass` | `M` |
| 9 | `PS2S_Ta` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 10 | `PS2S_Tb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 11 | `Pin` | `Step` | `Step` | — |
| 12 | `Psign` | `Gain` | `Gain` | — |
| 13 | `Pw` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 14 | `Rbaa` | `conduction` | `fl_lib/Thermal/Thermal Elements/Conductive Heat Transfer` | `A`, `B` |
| 15 | `Rbab` | `conduction` | `fl_lib/Thermal/Thermal Elements/Conductive Heat Transfer` | `A`, `B` |
| 16 | `Rjca` | `conduction` | `fl_lib/Thermal/Thermal Elements/Conductive Heat Transfer` | `A`, `B` |
| 17 | `Rjcb` | `conduction` | `fl_lib/Thermal/Thermal Elements/Conductive Heat Transfer` | `A`, `B` |
| 18 | `Rp` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 19 | `S2P` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 20 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 21 | `SolverT` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 22 | `TSa` | `temperature` | `fl_lib/Thermal/Thermal Sensors/Temperature Sensor` | `A`, `B`, `T` |
| 23 | `TSb` | `temperature` | `fl_lib/Thermal/Thermal Sensors/Temperature Sensor` | `A`, `B`, `T` |
| 24 | `Tref` | `reference` | `fl_lib/Thermal/Thermal Elements/Thermal Reference` | `H` |
| 25 | `log_Ta` | `ToWorkspace` | `ToWorkspace` | — |
| 26 | `log_Tb` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Amb` — `mass`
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
| `mass` | `1e4 kg` |
| `sp_heat` | `1000 J/(kg*K)` |
| `mass_min` | `1e-6 kg` |
| `num_ports` | `foundation.enum.numPorts2.one 1` |
| `m_priority` | `High` |
| `m` | `1 kg` |
| `T_specify` | `on` |
| `T_priority` | `High` |
| `T` | `298.15 K` |
| `Q` | `0 W` |

#### 2. `Ba` — `mass`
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
| `mass` | `0.00333333 kg` |
| `sp_heat` | `900 J/(kg*K)` |
| `mass_min` | `1e-6 kg` |
| `num_ports` | `foundation.enum.numPorts2.one 1` |
| `m_priority` | `High` |
| `m` | `1 kg` |
| `T_specify` | `on` |
| `T_priority` | `High` |
| `T` | `298.15 K` |
| `Q` | `0 W` |

#### 3. `Bb` — `mass`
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
| `mass` | `0.0133333 kg` |
| `sp_heat` | `900 J/(kg*K)` |
| `mass_min` | `1e-6 kg` |
| `num_ports` | `foundation.enum.numPorts2.one 1` |
| `m_priority` | `High` |
| `m` | `1 kg` |
| `T_specify` | `on` |
| `T_priority` | `High` |
| `T` | `298.15 K` |
| `Q` | `0 W` |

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

#### 5. `Ha` — `controlled_heat_flow`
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

#### 6. `Hb` — `controlled_heat_flow`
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

#### 7. `Ja` — `mass`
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
| `mass` | `1e-3 kg` |
| `sp_heat` | `700 J/(kg*K)` |
| `mass_min` | `1e-6 kg` |
| `num_ports` | `foundation.enum.numPorts2.one 1` |
| `m_priority` | `High` |
| `m` | `1 kg` |
| `T_specify` | `on` |
| `T_priority` | `High` |
| `T` | `298.15 K` |
| `Q` | `0 W` |

#### 8. `Jb` — `mass`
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
| `mass` | `1e-3 kg` |
| `sp_heat` | `700 J/(kg*K)` |
| `mass_min` | `1e-6 kg` |
| `num_ports` | `foundation.enum.numPorts2.one 1` |
| `m_priority` | `High` |
| `m` | `1 kg` |
| `T_specify` | `on` |
| `T_priority` | `High` |
| `T` | `298.15 K` |
| `Q` | `0 W` |

#### 9. `PS2S_Ta` — `PS-Simulink Converter`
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

#### 10. `PS2S_Tb` — `PS-Simulink Converter`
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

#### 11. `Pin` — `Step`
- **Library Path:** `Step`

| Mask / Block Parameter | Value |
|---|---|
| `Time` | `10` |
| `FinalValue` | `2` |
| `SampleTime` | `0` |

#### 12. `Psign` — `Gain`
- **Library Path:** `Gain`

| Mask / Block Parameter | Value |
|---|---|
| `Gain` | `-1` |

#### 13. `Pw` — `dc_voltage`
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
| `v0` | `1 V` |

#### 14. `Rbaa` — `conduction`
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
| `th_cond` | `0.17241 W/(m*K)` |
| `th_cond_TLU` | `[413, 401, 392, 383, 371, 357, 342] W/(K*m)` |
| `temp_TLU` | `[200, 273, 400, 600, 800, 1000, 1200] K` |
| `T` | `0 K` |
| `Q` | `0 W` |

#### 15. `Rbab` — `conduction`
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
| `th_cond` | `0.43478 W/(m*K)` |
| `th_cond_TLU` | `[413, 401, 392, 383, 371, 357, 342] W/(K*m)` |
| `temp_TLU` | `[200, 273, 400, 600, 800, 1000, 1200] K` |
| `T` | `0 K` |
| `Q` | `0 W` |

#### 16. `Rjca` — `conduction`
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
| `th_cond` | `3.3333 W/(m*K)` |
| `th_cond_TLU` | `[413, 401, 392, 383, 371, 357, 342] W/(K*m)` |
| `temp_TLU` | `[200, 273, 400, 600, 800, 1000, 1200] K` |
| `T` | `0 K` |
| `Q` | `0 W` |

#### 17. `Rjcb` — `conduction`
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
| `th_cond` | `3.3333 W/(m*K)` |
| `th_cond_TLU` | `[413, 401, 392, 383, 371, 357, 342] W/(K*m)` |
| `temp_TLU` | `[200, 273, 400, 600, 800, 1000, 1200] K` |
| `T` | `0 K` |
| `Q` | `0 W` |

#### 18. `Rp` — `resistor`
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

#### 19. `S2P` — `Simulink-PS Converter`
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

#### 22. `TSa` — `temperature`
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

#### 23. `TSb` — `temperature`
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

#### 24. `Tref` — `reference`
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

#### 25. `log_Ta` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `Ta` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 26. `log_Tb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `Tb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `GND [V]`
2. Connect `Pw [p]` ↔ `Rp [p]`
3. Connect `SolverT [rconn:1]` ↔ `Amb [M]`
4. Connect `Ha [B]` ↔ `Tref [H]`
5. Connect `Ha [A]` ↔ `Rjca [A]`, `Ja [M]`
6. Connect `TSa [T]` ↔ `PS2S_Ta [lconn:1]`
7. Connect `Hb [A]` ↔ `Rjcb [A]`, `Jb [M]`
8. Connect `TSb [T]` ↔ `PS2S_Tb [lconn:1]`

### Signal (Simulink) Connections

1. Route `Pin [out:1]` → `Psign [in:1]`
2. Route `Psign [out:1]` → `S2P [in:1]`
3. Route `PS2S_Ta [out:1]` → `log_Ta [in:1]`
4. Route `PS2S_Tb [out:1]` → `log_Tb [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q3_55_pcb_thermal.slx');
out = sim('q3_55_pcb_thermal');
```

![Waveform for q3_55_pcb_thermal](../../../../diagrams/waveforms/q3_55.png)
