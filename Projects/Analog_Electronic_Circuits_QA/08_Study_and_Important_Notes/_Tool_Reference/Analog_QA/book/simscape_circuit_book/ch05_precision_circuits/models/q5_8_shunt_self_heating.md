# Q5.8 — q5_8_shunt_self_heating

- **Topic:** T5.2 Component Errors: Resistors, Capacitors, Switches
- **Circuit / Question:** A 48 V battery pack measures discharge current with a 2 mΩ shunt. At 30 A the reading drifts upward by 1.5 % over a minute with a thick-film chip shunt, and by 20 % with a copper PCB trace used as the shunt. Explain and fix.
- **Simulink Model File:** [`q5_8_shunt_self_heating.slx`](../../../../simulations/models/q5_8_shunt_self_heating.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch05.m`](../../../../simulations/make_waveforms_ch05.m) (`q8`)
- **Reference Waveform:** [`q5_8.png`](../../../../diagrams/waveforms/q5_8.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `120` |
| `MaxStep` | `0.05` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_i` | `FromWorkspace` | `VariableName` | `u_i` |
| `FW_i` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `I` | `controlled_current` | `BlockRotation` | `270` |
| `I` | `controlled_current` | `BlockMirror` | `on` |
| `I` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `I` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `I` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `I` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `I` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `I` | `controlled_current` | `SchemaVersion` | `1` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_i` | `I:R1` | `[0 0; 5 0; 5.001 30; T 30]` | `A` |

### Parameter Sweeps / Variants in Script

- `Rfcn.Expr` = `sprintf('%g*(1+%g*(u-298.15))', R0, al(k))`
- `Pg.Gain` = `sprintf('%g', -1/R0)`

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (23 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Ambient` | `mass` | `fl_lib/Thermal/Thermal Elements/Thermal Mass` | `M` |
| 2 | `Body` | `mass` | `fl_lib/Thermal/Thermal Elements/Thermal Mass` | `M` |
| 3 | `FW_i` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 5 | `Heat` | `controlled_heat_flow` | `fl_lib/Thermal/Thermal Sources/Controlled Heat Flow Rate Source` | `B`, `S`, `A` |
| 6 | `I` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 7 | `PS2S_T` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `PS2S_v` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 9 | `Pg` | `Gain` | `Gain` | — |
| 10 | `Pmul` | `Product` | `Product` | — |
| 11 | `Rfcn` | `Fcn` | `Fcn` | — |
| 12 | `Rs` | `variable_resistor` | `fl_lib/Electrical/Electrical Elements/Variable Resistor` | `R`, `p`, `n` |
| 13 | `Rth` | `conduction` | `fl_lib/Thermal/Thermal Elements/Conductive Heat Transfer` | `A`, `B` |
| 14 | `S2PS_P` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 15 | `S2PS_R` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 16 | `S2PS_i` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 17 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 18 | `SolverT` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 19 | `Tref` | `reference` | `fl_lib/Thermal/Thermal Elements/Thermal Reference` | `H` |
| 20 | `Tsens` | `temperature` | `fl_lib/Thermal/Thermal Sensors/Temperature Sensor` | `A`, `B`, `T` |
| 21 | `VS_v` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 22 | `log_T` | `ToWorkspace` | `ToWorkspace` | — |
| 23 | `log_v` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Ambient` — `mass`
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

#### 2. `Body` — `mass`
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
| `sp_heat` | `500 J/(kg*K)` |
| `mass_min` | `1e-6 kg` |
| `num_ports` | `foundation.enum.numPorts2.one 1` |
| `m_priority` | `High` |
| `m` | `1 kg` |
| `T_specify` | `on` |
| `T_priority` | `High` |
| `T` | `298.15 K` |
| `Q` | `0 W` |

#### 3. `FW_i` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_i` |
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

#### 6. `I` — `controlled_current`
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

#### 7. `PS2S_T` — `PS-Simulink Converter`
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

#### 8. `PS2S_v` — `PS-Simulink Converter`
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

#### 9. `Pg` — `Gain`
- **Library Path:** `Gain`

| Mask / Block Parameter | Value |
|---|---|
| `Gain` | `-500` |

#### 10. `Pmul` — `Product`
- **Library Path:** `Product`
- **Parameters:** Default (no custom parameters)

#### 11. `Rfcn` — `Fcn`
- **Library Path:** `Fcn`

| Mask / Block Parameter | Value |
|---|---|
| `Expr` | `0.002*(1+0.0039*(u-298.15))` |

#### 12. `Rs` — `variable_resistor`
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

#### 13. `Rth` — `conduction`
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
| `th_cond` | `0.5 W/(m*K)` |
| `th_cond_TLU` | `[413, 401, 392, 383, 371, 357, 342] W/(K*m)` |
| `temp_TLU` | `[200, 273, 400, 600, 800, 1000, 1200] K` |
| `T` | `0 K` |
| `Q` | `0 W` |

#### 14. `S2PS_P` — `Simulink-PS Converter`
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

#### 15. `S2PS_R` — `Simulink-PS Converter`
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

#### 16. `S2PS_i` — `Simulink-PS Converter`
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

#### 18. `SolverT` — `Solver Configuration`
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

#### 19. `Tref` — `reference`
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

#### 20. `Tsens` — `temperature`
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

#### 21. `VS_v` — `voltage`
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

#### 22. `log_T` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `T` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 23. `log_v` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `VS_v [p]` ↔ `Rs [p]`, `I [head]`
2. Connect `Body [M]` ↔ `SolverT [rconn:1]`, `Tsens [A]`, `Rth [A]`, `Heat [A]`
3. Connect `Rth [B]` ↔ `Ambient [M]`
4. Connect `Tsens [B]` ↔ `Tref [H]`, `Heat [B]`
5. Connect `Tsens [T]` ↔ `PS2S_T [lconn:1]`
6. Connect `GND [V]` ↔ `Solver [rconn:1]`, `VS_v [n]`, `I [tail]`, `Rs [n]`
7. Connect `VS_v [V]` ↔ `PS2S_v [lconn:1]`
8. Connect `S2PS_R [rconn:1]` ↔ `Rs [R]`
9. Connect `S2PS_i [rconn:1]` ↔ `I [iT]`
10. Connect `S2PS_P [rconn:1]` ↔ `Heat [S]`

### Signal (Simulink) Connections

1. Route `Rfcn [out:1]` → `S2PS_R [in:1]`
2. Route `FW_i [out:1]` → `S2PS_i [in:1]`
3. Route `PS2S_v [out:1]` → `log_v [in:1]`, `Pmul [in:1]`, `Pmul [in:2]`
4. Route `PS2S_T [out:1]` → `log_T [in:1]`, `Rfcn [in:1]`
5. Route `Pmul [out:1]` → `Pg [in:1]`
6. Route `Pg [out:1]` → `S2PS_P [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q5_8_shunt_self_heating.slx');
out = sim('q5_8_shunt_self_heating');
```

![Waveform for q5_8_shunt_self_heating](../../../../diagrams/waveforms/q5_8.png)
