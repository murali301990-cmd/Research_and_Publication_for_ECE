# Q5.4 — q5_4_clamp_overvoltage

- **Topic:** T5.1 Precision vs Dynamic Range; Error Budgets (Worked Examples)
- **Circuit / Question:** A 10 MΩ input meter is used to measure a 1 nA current. With 1N4148 diodes as input protection it reads 3.3 mV instead of 10 mV. Why, and what should be used instead?
- **Simulink Model File:** [`q5_4_clamp_overvoltage.slx`](../../../../simulations/models/q5_4_clamp_overvoltage.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch05.m`](../../../../simulations/make_waveforms_ch05.m) (`q4`)
- **Reference Waveform:** [`q5_4.png`](../../../../diagrams/waveforms/q5_4.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.006` |
| `MaxStep` | `2e-6` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_vf` | `FromWorkspace` | `VariableName` | `u_vf` |
| `FW_vf` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Vf` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vf` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vf` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vf` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vf` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vf` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vf` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vf` | `controlled_voltage` | `SchemaVersion` | `1` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_i` | `I:R1` | `[0 0; 0.5e-3 0; 0.5e-3 + 1e-7 1e-9; T 1e-9]` | `A` |

### Parameter Sweeps / Variants in Script

- `Da.Goff` = `num2str(gd(k))`
- `Db.Goff` = `num2str(gd(k))`

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (14 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Daf` | `pwl_diode` | `fl_lib/Electrical/Electrical Elements/Diode` | `p`, `n` |
| 2 | `Dbf` | `pwl_diode` | `fl_lib/Electrical/Electrical Elements/Diode` | `p`, `n` |
| 3 | `FW_vf` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 5 | `IS_icl` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 6 | `PS2S_icl` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 7 | `PS2S_vpf` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `R2f` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 9 | `S2PS_vf` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 10 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 11 | `VS_vpf` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 12 | `Vf` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 13 | `log_icl` | `ToWorkspace` | `ToWorkspace` | — |
| 14 | `log_vpf` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Daf` — `pwl_diode`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Diode`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.pwl_diode` |
| `ComponentPath` | `foundation.electrical.elements.pwl_diode` |
| `ComponentVariants` | `["foundation.electrical.elements.pwl_diode"]` |
| `ComponentVariantNames` | `["pwl_diode"]` |
| `SchemaVersion` | `1` |
| `Vf` | `0.6 V` |
| `Ron` | `1 Ohm` |
| `Goff` | `1e-7 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 2. `Dbf` — `pwl_diode`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Diode`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.pwl_diode` |
| `ComponentPath` | `foundation.electrical.elements.pwl_diode` |
| `ComponentVariants` | `["foundation.electrical.elements.pwl_diode"]` |
| `ComponentVariantNames` | `["pwl_diode"]` |
| `SchemaVersion` | `1` |
| `Vf` | `0.6 V` |
| `Ron` | `1 Ohm` |
| `Goff` | `1e-7 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 3. `FW_vf` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_vf` |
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

#### 5. `IS_icl` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 6. `PS2S_icl` — `PS-Simulink Converter`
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

#### 7. `PS2S_vpf` — `PS-Simulink Converter`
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

#### 8. `R2f` — `resistor`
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

#### 9. `S2PS_vf` — `Simulink-PS Converter`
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

#### 10. `Solver` — `Solver Configuration`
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

#### 11. `VS_vpf` — `voltage`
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

#### 12. `Vf` — `controlled_voltage`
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

#### 13. `log_icl` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `icl` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 14. `log_vpf` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vpf` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `S2PS_vf [rconn:1]` ↔ `Vf [vT]`
2. Connect `R2f [n]` ↔ `IS_icl [p]`
3. Connect `GND [V]` ↔ `Solver [rconn:1]`, `VS_vpf [n]`, `Daf [n]`, `Vf [n]`, `Dbf [p]`
4. Connect `VS_vpf [V]` ↔ `PS2S_vpf [lconn:1]`
5. Connect `Vf [p]` ↔ `R2f [p]`
6. Connect `VS_vpf [p]` ↔ `Daf [p]`, `Dbf [n]`, `IS_icl [n]`
7. Connect `IS_icl [I]` ↔ `PS2S_icl [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_vf [out:1]` → `S2PS_vf [in:1]`
2. Route `PS2S_vpf [out:1]` → `log_vpf [in:1]`
3. Route `PS2S_icl [out:1]` → `log_icl [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q5_4_clamp_overvoltage.slx');
out = sim('q5_4_clamp_overvoltage');
```

![Waveform for q5_4_clamp_overvoltage](../../../../diagrams/waveforms/q5_4.png)
