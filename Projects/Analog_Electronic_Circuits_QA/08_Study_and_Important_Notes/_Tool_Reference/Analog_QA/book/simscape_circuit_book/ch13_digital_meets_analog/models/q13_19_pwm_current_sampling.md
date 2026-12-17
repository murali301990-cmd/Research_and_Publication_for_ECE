# Q13.19 — q13_19_pwm_current_sampling

- **Topic:** T13.4 Sampling, Aliasing, Nyquist and Sampling Depth
- **Circuit / Question:** A motor controller samples the shunt current (20 kHz PWM, about 1 A p-p ripple) with a free-running ADC, and the current loop is noisy. How should the ADC be triggered?
- **Simulink Model File:** [`q13_19_pwm_current_sampling.slx`](../../../../simulations/models/q13_19_pwm_current_sampling.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch13.m`](../../../../simulations/make_waveforms_ch13.m) (`q19`)
- **Reference Waveform:** [`q13_19.png`](../../../../diagrams/waveforms/q13_19.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.002` |
| `MaxStep` | `2e-7` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_g` | `FromWorkspace` | `VariableName` | `u_g` |
| `FW_g` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Vb` | `dc_voltage` | `BlockRotation` | `270` |
| `Vb` | `dc_voltage` | `BlockMirror` | `on` |
| `Vb` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vb` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vb` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vb` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vb` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vb` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vb` | `dc_voltage` | `v0` | `24 V` |
| `Ve` | `dc_voltage` | `BlockRotation` | `270` |
| `Ve` | `dc_voltage` | `BlockMirror` | `on` |
| `Ve` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Ve` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Ve` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Ve` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Ve` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Ve` | `dc_voltage` | `SchemaVersion` | `1` |
| `Ve` | `dc_voltage` | `v0` | `6.9 V` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_g` | `Sh:R1` | `[tt(:) uu(:)]` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (14 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Dfw` | `pwl_diode` | `fl_lib/Electrical/Electrical Elements/Diode` | `p`, `n` |
| 2 | `FW_g` | `FromWorkspace` | `FromWorkspace` | — |
| 3 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 4 | `Lm` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 5 | `PS2S_vs` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 6 | `Rm` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 7 | `Rsh` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 8 | `S2PS_g` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 9 | `Sh` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 10 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 11 | `VS_vs` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 12 | `Vb` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 13 | `Ve` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 14 | `log_vs` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Dfw` — `pwl_diode`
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
| `Ron` | `0.02 Ohm` |
| `Goff` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 2. `FW_g` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_g` |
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

#### 4. `Lm` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `300e-6 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_specify` | `on` |
| `i_L_priority` | `High` |
| `i_L` | `4.0 A` |

#### 5. `PS2S_vs` — `PS-Simulink Converter`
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

#### 6. `Rm` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `0.5 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 7. `Rsh` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `0.01 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 8. `S2PS_g` — `Simulink-PS Converter`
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
| `Unit` | `1` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 9. `Sh` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `0.02 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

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

#### 11. `VS_vs` — `voltage`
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

#### 12. `Vb` — `dc_voltage`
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

#### 13. `Ve` — `dc_voltage`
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
| `v0` | `6.9 V` |

#### 14. `log_vs` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vs` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Rm [n]` ↔ `Ve [p]`
2. Connect `Vb [p]` ↔ `Sh [p]`
3. Connect `Lm [n]` ↔ `Rm [p]`
4. Connect `GND [V]` ↔ `Solver [rconn:1]`, `Vb [n]`, `Dfw [p]`, `VS_vs [n]`, `Rsh [n]`
5. Connect `VS_vs [V]` ↔ `PS2S_vs [lconn:1]`
6. Connect `Dfw [n]` ↔ `Sh [n]`, `Lm [p]`
7. Connect `S2PS_g [rconn:1]` ↔ `Sh [vT]`
8. Connect `VS_vs [p]` ↔ `Rsh [p]`, `Ve [n]`

### Signal (Simulink) Connections

1. Route `FW_g [out:1]` → `S2PS_g [in:1]`
2. Route `PS2S_vs [out:1]` → `log_vs [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q13_19_pwm_current_sampling.slx');
out = sim('q13_19_pwm_current_sampling');
```

![Waveform for q13_19_pwm_current_sampling](../../../../diagrams/waveforms/q13_19.png)
