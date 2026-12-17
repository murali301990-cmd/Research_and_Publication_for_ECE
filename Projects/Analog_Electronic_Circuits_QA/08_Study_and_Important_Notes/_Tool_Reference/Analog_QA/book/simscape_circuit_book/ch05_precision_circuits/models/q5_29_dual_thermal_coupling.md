# Q5.29 — q5_29_dual_thermal_coupling

- **Topic:** T5.6 Choosing a Precision Op-Amp
- **Circuit / Question:** In a dual op-amp, channel A drives 10 V into a 1 kΩ load while channel B amplifies a microvolt signal by 100. Why does channel B's output drift and show ripple, and how do you lay out the board to avoid it?
- **Simulink Model File:** [`q5_29_dual_thermal_coupling.slx`](../../../../simulations/models/q5_29_dual_thermal_coupling.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch05.m`](../../../../simulations/make_waveforms_ch05.m) (`q29`)
- **Reference Waveform:** [`q5_29.png`](../../../../diagrams/waveforms/q5_29.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `8` |
| `MaxStep` | `1e-3` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_va` | `FromWorkspace` | `VariableName` | `u_va` |
| `FW_va` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Va` | `controlled_voltage` | `BlockRotation` | `270` |
| `Va` | `controlled_voltage` | `BlockMirror` | `on` |
| `Va` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Va` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Va` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Va` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Va` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Va` | `controlled_voltage` | `SchemaVersion` | `1` |
| `Vos` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vos` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vos` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vos` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vos` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vos` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vos` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vos` | `controlled_voltage` | `SchemaVersion` | `1` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_va` | `Va:R1` | `[t 10*sin(2*pi*5*t)]` | `V` |

### Parameter Sweeps / Variants in Script

- `RL.R` = `sprintf('%g', rl(k))`
- `Pf.Expr` = `sprintf('(15-abs(u))*abs(u)/%g', rl(k))`
- `Pg.Gain` = `'-1'`

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (31 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Amb` | `mass` | `fl_lib/Thermal/Thermal Elements/Thermal Mass` | `M` |
| 2 | `Die` | `mass` | `fl_lib/Thermal/Thermal Elements/Thermal Mass` | `M` |
| 3 | `FW_va` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 5 | `Heat` | `controlled_heat_flow` | `fl_lib/Thermal/Thermal Sources/Controlled Heat Flow Rate Source` | `B`, `S`, `A` |
| 6 | `PS2S_T` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 7 | `PS2S_voa` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `PS2S_vob` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 9 | `Pf` | `Fcn` | `Fcn` | — |
| 10 | `Pg` | `Gain` | `Gain` | — |
| 11 | `RL` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 12 | `Rf` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 13 | `Rg` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 14 | `Rth` | `conduction` | `fl_lib/Thermal/Thermal Elements/Conductive Heat Transfer` | `A`, `B` |
| 15 | `S2PS_P` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 16 | `S2PS_va` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 17 | `S2PS_vos` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 18 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 19 | `SolverT` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 20 | `Tref` | `reference` | `fl_lib/Thermal/Thermal Elements/Thermal Reference` | `H` |
| 21 | `Ts` | `temperature` | `fl_lib/Thermal/Thermal Sensors/Temperature Sensor` | `A`, `B`, `T` |
| 22 | `Ua` | `op_amp` | `fl_lib/Electrical/Electrical Elements/Op-Amp` | `p`, `n`, `out` |
| 23 | `Ub` | `op_amp` | `fl_lib/Electrical/Electrical Elements/Op-Amp` | `p`, `n`, `out` |
| 24 | `VS_voa` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 25 | `VS_vob` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 26 | `Va` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 27 | `Vf` | `Fcn` | `Fcn` | — |
| 28 | `Vos` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 29 | `log_T` | `ToWorkspace` | `ToWorkspace` | — |
| 30 | `log_voa` | `ToWorkspace` | `ToWorkspace` | — |
| 31 | `log_vob` | `ToWorkspace` | `ToWorkspace` | — |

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

#### 2. `Die` — `mass`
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
| `mass` | `1e-5 kg` |
| `sp_heat` | `700 J/(kg*K)` |
| `mass_min` | `1e-6 kg` |
| `num_ports` | `foundation.enum.numPorts2.one 1` |
| `m_priority` | `High` |
| `m` | `1 kg` |
| `T_specify` | `on` |
| `T_priority` | `High` |
| `T` | `298.15 K` |
| `Q` | `0 W` |

#### 3. `FW_va` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_va` |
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

#### 5. `Heat` — `controlled_heat_flow`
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

#### 6. `PS2S_T` — `PS-Simulink Converter`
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

#### 7. `PS2S_voa` — `PS-Simulink Converter`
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

#### 8. `PS2S_vob` — `PS-Simulink Converter`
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

#### 9. `Pf` — `Fcn`
- **Library Path:** `Fcn`

| Mask / Block Parameter | Value |
|---|---|
| `Expr` | `(15-abs(u))*abs(u)/10000` |

#### 10. `Pg` — `Gain`
- **Library Path:** `Gain`

| Mask / Block Parameter | Value |
|---|---|
| `Gain` | `-1` |

#### 11. `RL` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `10000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 12. `Rf` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `99e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 13. `Rg` — `resistor`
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

#### 14. `Rth` — `conduction`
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
| `th_cond` | `0.066667 W/(m*K)` |
| `th_cond_TLU` | `[413, 401, 392, 383, 371, 357, 342] W/(K*m)` |
| `temp_TLU` | `[200, 273, 400, 600, 800, 1000, 1200] K` |
| `T` | `0 K` |
| `Q` | `0 W` |

#### 15. `S2PS_P` — `Simulink-PS Converter`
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

#### 17. `S2PS_vos` — `Simulink-PS Converter`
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

#### 19. `SolverT` — `Solver Configuration`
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

#### 20. `Tref` — `reference`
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

#### 21. `Ts` — `temperature`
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

#### 22. `Ua` — `op_amp`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Op-Amp`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.op_amp` |
| `ComponentPath` | `foundation.electrical.elements.op_amp` |
| `ComponentVariants` | `["foundation.electrical.elements.op_amp"]` |
| `ComponentVariantNames` | `["op_amp"]` |
| `SchemaVersion` | `1` |
| `outI` | `0 A` |

#### 23. `Ub` — `op_amp`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Op-Amp`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.op_amp` |
| `ComponentPath` | `foundation.electrical.elements.op_amp` |
| `ComponentVariants` | `["foundation.electrical.elements.op_amp"]` |
| `ComponentVariantNames` | `["op_amp"]` |
| `SchemaVersion` | `1` |
| `outI` | `0 A` |

#### 24. `VS_voa` — `voltage`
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

#### 25. `VS_vob` — `voltage`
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

#### 26. `Va` — `controlled_voltage`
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

#### 27. `Vf` — `Fcn`
- **Library Path:** `Fcn`

| Mask / Block Parameter | Value |
|---|---|
| `Expr` | `2e-6*(u-298.15)` |

#### 28. `Vos` — `controlled_voltage`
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

#### 29. `log_T` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `T` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 30. `log_voa` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `voa` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 31. `log_vob` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vob` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Ts [B]` ↔ `Tref [H]`, `Heat [B]`
2. Connect `Die [M]` ↔ `Rth [A]`, `SolverT [rconn:1]`, `Ts [A]`, `Heat [A]`
3. Connect `Rth [B]` ↔ `Amb [M]`
4. Connect `Ts [T]` ↔ `PS2S_T [lconn:1]`
5. Connect `S2PS_va [rconn:1]` ↔ `Va [vT]`
6. Connect `GND [V]` ↔ `Solver [rconn:1]`, `VS_voa [n]`, `RL [n]`, `Va [n]`, `Rg [n]`, `Vos [n]`, `VS_vob [n]`
7. Connect `S2PS_vos [rconn:1]` ↔ `Vos [vT]`
8. Connect `VS_voa [V]` ↔ `PS2S_voa [lconn:1]`
9. Connect `VS_vob [V]` ↔ `PS2S_vob [lconn:1]`
10. Connect `Va [p]` ↔ `Ua [p]`
11. Connect `VS_voa [p]` ↔ `Ua [n]`, `RL [p]`, `Ua [out]`
12. Connect `VS_vob [p]` ↔ `Rf [p]`, `Ub [out]`
13. Connect `Vos [p]` ↔ `Ub [p]`
14. Connect `Rf [n]` ↔ `Ub [n]`, `Rg [p]`
15. Connect `S2PS_P [rconn:1]` ↔ `Heat [S]`

### Signal (Simulink) Connections

1. Route `Pg [out:1]` → `S2PS_P [in:1]`
2. Route `FW_va [out:1]` → `S2PS_va [in:1]`
3. Route `Vf [out:1]` → `S2PS_vos [in:1]`
4. Route `PS2S_T [out:1]` → `log_T [in:1]`, `Vf [in:1]`
5. Route `PS2S_voa [out:1]` → `log_voa [in:1]`, `Pf [in:1]`
6. Route `PS2S_vob [out:1]` → `log_vob [in:1]`
7. Route `Pf [out:1]` → `Pg [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q5_29_dual_thermal_coupling.slx');
out = sim('q5_29_dual_thermal_coupling');
```

![Waveform for q5_29_dual_thermal_coupling](../../../../diagrams/waveforms/q5_29.png)
