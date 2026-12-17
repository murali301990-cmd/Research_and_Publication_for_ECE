# Q5.34 — q5_34_thermal_emf

- **Topic:** T5.7 Auto-Zero (Chopper) Amplifiers
- **Circuit / Question:** A ×1000 amplifier for a 0 V sensor drifts up by 58 mV after a regulator next to the input connector warms up, even with a zero-drift op-amp. What is the input "signal"?
- **Simulink Model File:** [`q5_34_thermal_emf.slx`](../../../../simulations/models/q5_34_thermal_emf.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch05.m`](../../../../simulations/make_waveforms_ch05.m) (`q34`)
- **Reference Waveform:** [`q5_34.png`](../../../../diagrams/waveforms/q5_34.png)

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
| `FWp` | `FromWorkspace` | `VariableName` | `u_p` |
| `Ve` | `controlled_voltage` | `BlockRotation` | `270` |
| `Ve` | `controlled_voltage` | `BlockMirror` | `on` |
| `Ve` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Ve` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Ve` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Ve` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Ve` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Ve` | `controlled_voltage` | `SchemaVersion` | `1` |

### Parameter Sweeps / Variants in Script

- `Rj2.th_cond` = `num2str(1e-3/(r2(k)*1e-4))`

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (32 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Amb` | `mass` | `fl_lib/Thermal/Thermal Elements/Thermal Mass` | `M` |
| 2 | `Brd` | `mass` | `fl_lib/Thermal/Thermal Elements/Thermal Mass` | `M` |
| 3 | `Dif` | `Sum` | `Sum` | — |
| 4 | `FWp` | `FromWorkspace` | `FromWorkspace` | — |
| 5 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 6 | `Heat` | `controlled_heat_flow` | `fl_lib/Thermal/Thermal Sources/Controlled Heat Flow Rate Source` | `B`, `S`, `A` |
| 7 | `J1` | `mass` | `fl_lib/Thermal/Thermal Elements/Thermal Mass` | `M` |
| 8 | `J2` | `mass` | `fl_lib/Thermal/Thermal Elements/Thermal Mass` | `M` |
| 9 | `K` | `Gain` | `Gain` | — |
| 10 | `PS2S_T1` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 11 | `PS2S_T2` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 12 | `PS2S_vo` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 13 | `Rba` | `conduction` | `fl_lib/Thermal/Thermal Elements/Conductive Heat Transfer` | `A`, `B` |
| 14 | `Rf` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 15 | `Rg` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 16 | `Rj1` | `conduction` | `fl_lib/Thermal/Thermal Elements/Conductive Heat Transfer` | `A`, `B` |
| 17 | `Rj2` | `conduction` | `fl_lib/Thermal/Thermal Elements/Conductive Heat Transfer` | `A`, `B` |
| 18 | `Rl1` | `conduction` | `fl_lib/Thermal/Thermal Elements/Conductive Heat Transfer` | `A`, `B` |
| 19 | `Rl2` | `conduction` | `fl_lib/Thermal/Thermal Elements/Conductive Heat Transfer` | `A`, `B` |
| 20 | `S2PS_e` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 21 | `S2PS_p` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 22 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 23 | `SolverT` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 24 | `Tref` | `reference` | `fl_lib/Thermal/Thermal Elements/Thermal Reference` | `H` |
| 25 | `Ts1` | `temperature` | `fl_lib/Thermal/Thermal Sensors/Temperature Sensor` | `A`, `B`, `T` |
| 26 | `Ts2` | `temperature` | `fl_lib/Thermal/Thermal Sensors/Temperature Sensor` | `A`, `B`, `T` |
| 27 | `U` | `op_amp` | `fl_lib/Electrical/Electrical Elements/Op-Amp` | `p`, `n`, `out` |
| 28 | `VS_vo` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 29 | `Ve` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 30 | `log_T1` | `ToWorkspace` | `ToWorkspace` | — |
| 31 | `log_T2` | `ToWorkspace` | `ToWorkspace` | — |
| 32 | `log_vo` | `ToWorkspace` | `ToWorkspace` | — |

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

#### 2. `Brd` — `mass`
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
| `mass` | `2e-3 kg` |
| `sp_heat` | `900 J/(kg*K)` |
| `mass_min` | `1e-6 kg` |
| `num_ports` | `foundation.enum.numPorts2.one 1` |
| `m_priority` | `High` |
| `m` | `1 kg` |
| `T_specify` | `on` |
| `T_priority` | `High` |
| `T` | `298.15 K` |
| `Q` | `0 W` |

#### 3. `Dif` — `Sum`
- **Library Path:** `Sum`

| Mask / Block Parameter | Value |
|---|---|
| `IconShape` | `rectangular` |
| `Inputs` | `+-` |

#### 4. `FWp` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_p` |

#### 5. `GND` — `reference`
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

#### 6. `Heat` — `controlled_heat_flow`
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

#### 7. `J1` — `mass`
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
| `mass` | `2e-5 kg` |
| `sp_heat` | `400 J/(kg*K)` |
| `mass_min` | `1e-6 kg` |
| `num_ports` | `foundation.enum.numPorts2.one 1` |
| `m_priority` | `High` |
| `m` | `1 kg` |
| `T_specify` | `on` |
| `T_priority` | `High` |
| `T` | `298.15 K` |
| `Q` | `0 W` |

#### 8. `J2` — `mass`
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
| `mass` | `2e-5 kg` |
| `sp_heat` | `400 J/(kg*K)` |
| `mass_min` | `1e-6 kg` |
| `num_ports` | `foundation.enum.numPorts2.one 1` |
| `m_priority` | `High` |
| `m` | `1 kg` |
| `T_specify` | `on` |
| `T_priority` | `High` |
| `T` | `298.15 K` |
| `Q` | `0 W` |

#### 9. `K` — `Gain`
- **Library Path:** `Gain`

| Mask / Block Parameter | Value |
|---|---|
| `Gain` | `35e-6` |

#### 10. `PS2S_T1` — `PS-Simulink Converter`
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

#### 11. `PS2S_T2` — `PS-Simulink Converter`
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

#### 12. `PS2S_vo` — `PS-Simulink Converter`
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

#### 13. `Rba` — `conduction`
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
| `th_cond` | `0.25 W/(m*K)` |
| `th_cond_TLU` | `[413, 401, 392, 383, 371, 357, 342] W/(K*m)` |
| `temp_TLU` | `[200, 273, 400, 600, 800, 1000, 1200] K` |
| `T` | `0 K` |
| `Q` | `0 W` |

#### 14. `Rf` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `999e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 15. `Rg` — `resistor`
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

#### 16. `Rj1` — `conduction`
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
| `th_cond` | `0.1 W/(m*K)` |
| `th_cond_TLU` | `[413, 401, 392, 383, 371, 357, 342] W/(K*m)` |
| `temp_TLU` | `[200, 273, 400, 600, 800, 1000, 1200] K` |
| `T` | `0 K` |
| `Q` | `0 W` |

#### 17. `Rj2` — `conduction`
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
| `th_cond` | `0.1 W/(m*K)` |
| `th_cond_TLU` | `[413, 401, 392, 383, 371, 357, 342] W/(K*m)` |
| `temp_TLU` | `[200, 273, 400, 600, 800, 1000, 1200] K` |
| `T` | `0 K` |
| `Q` | `0 W` |

#### 18. `Rl1` — `conduction`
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
| `th_cond` | `0.05 W/(m*K)` |
| `th_cond_TLU` | `[413, 401, 392, 383, 371, 357, 342] W/(K*m)` |
| `temp_TLU` | `[200, 273, 400, 600, 800, 1000, 1200] K` |
| `T` | `0 K` |
| `Q` | `0 W` |

#### 19. `Rl2` — `conduction`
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
| `th_cond` | `0.05 W/(m*K)` |
| `th_cond_TLU` | `[413, 401, 392, 383, 371, 357, 342] W/(K*m)` |
| `temp_TLU` | `[200, 273, 400, 600, 800, 1000, 1200] K` |
| `T` | `0 K` |
| `Q` | `0 W` |

#### 20. `S2PS_e` — `Simulink-PS Converter`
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

#### 21. `S2PS_p` — `Simulink-PS Converter`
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

#### 23. `SolverT` — `Solver Configuration`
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

#### 25. `Ts1` — `temperature`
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

#### 26. `Ts2` — `temperature`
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

#### 27. `U` — `op_amp`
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

#### 28. `VS_vo` — `voltage`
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

#### 29. `Ve` — `controlled_voltage`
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

#### 30. `log_T1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `T1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 31. `log_T2` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `T2` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 32. `log_vo` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vo` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Ts2 [B]` ↔ `Tref [H]`, `Heat [B]`, `Ts1 [B]`
2. Connect `J2 [M]` ↔ `Ts2 [A]`, `Rl2 [A]`, `Rj2 [B]`
3. Connect `Ts2 [T]` ↔ `PS2S_T2 [lconn:1]`
4. Connect `Brd [M]` ↔ `SolverT [rconn:1]`, `Rba [A]`, `Heat [A]`, `Rj1 [A]`, `Rj2 [A]`
5. Connect `J1 [M]` ↔ `Rl1 [A]`, `Ts1 [A]`, `Rj1 [B]`
6. Connect `S2PS_p [rconn:1]` ↔ `Heat [S]`
7. Connect `Amb [M]` ↔ `Rl2 [B]`, `Rl1 [B]`, `Rba [B]`
8. Connect `Ts1 [T]` ↔ `PS2S_T1 [lconn:1]`
9. Connect `GND [V]` ↔ `VS_vo [n]`, `Ve [n]`, `Rg [n]`, `Solver [rconn:1]`
10. Connect `VS_vo [V]` ↔ `PS2S_vo [lconn:1]`
11. Connect `S2PS_e [rconn:1]` ↔ `Ve [vT]`
12. Connect `VS_vo [p]` ↔ `Rf [p]`, `U [out]`
13. Connect `Ve [p]` ↔ `U [p]`
14. Connect `Rf [n]` ↔ `U [n]`, `Rg [p]`

### Signal (Simulink) Connections

1. Route `FWp [out:1]` → `S2PS_p [in:1]`
2. Route `PS2S_T2 [out:1]` → `Dif [in:2]`, `log_T2 [in:1]`
3. Route `PS2S_T1 [out:1]` → `log_T1 [in:1]`, `Dif [in:1]`
4. Route `Dif [out:1]` → `K [in:1]`
5. Route `K [out:1]` → `S2PS_e [in:1]`
6. Route `PS2S_vo [out:1]` → `log_vo [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q5_34_thermal_emf.slx');
out = sim('q5_34_thermal_emf');
```

![Waveform for q5_34_thermal_emf](../../../../diagrams/waveforms/q5_34.png)
