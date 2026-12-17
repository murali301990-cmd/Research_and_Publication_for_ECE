# Q13.44 — q13_44_floating_channel

- **Topic:** T13.9 ADC Choices and Trade-offs; Data-Acquisition Systems
- **Circuit / Question:** A DAQ channel with nothing connected shows a clean 100 Hz sine, the same as the channel next to it. Is something coupling on the board?
- **Simulink Model File:** [`q13_44_floating_channel.slx`](../../../../simulations/models/q13_44_floating_channel.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch13.m`](../../../../simulations/make_waveforms_ch13.m) (`q44`)
- **Reference Waveform:** [`q13_44.png`](../../../../diagrams/waveforms/q13_44.png)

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
| `FW_m1` | `FromWorkspace` | `VariableName` | `u_m1` |
| `FW_m1` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_m2` | `FromWorkspace` | `VariableName` | `u_m2` |
| `FW_m2` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_v1` | `FromWorkspace` | `VariableName` | `u_v1` |
| `FW_v1` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `V1` | `controlled_voltage` | `BlockRotation` | `270` |
| `V1` | `controlled_voltage` | `BlockMirror` | `on` |
| `V1` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V1` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V1` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V1` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V1` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V1` | `controlled_voltage` | `SchemaVersion` | `1` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_v1` | `V1:R1` | `[t 1.65 + 1.2*sin(2*pi*100*t)]` | `V` |
| `u_m1` | `M1:R1` | `clk(Ts, 0.02, T, 0, 1e-8)` | `1` |
| `u_m2` | `M2:R1` | `clk(Ts, 0.02, T, 0.25e-3, 1e-8)` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (24 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Ch` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Cp2` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `FW_m1` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `FW_m2` | `FromWorkspace` | `FromWorkspace` | — |
| 5 | `FW_v1` | `FromWorkspace` | `FromWorkspace` | — |
| 6 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 7 | `M1` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 8 | `M2` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 9 | `PS2S_h` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 10 | `PS2S_v2` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 11 | `PS2S_vin` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 12 | `R1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 13 | `Rl2` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 14 | `S2PS_m1` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 15 | `S2PS_m2` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 16 | `S2PS_v1` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 17 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 18 | `V1` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 19 | `VS_h` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 20 | `VS_v2` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 21 | `VS_vin` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 22 | `log_h` | `ToWorkspace` | `ToWorkspace` | — |
| 23 | `log_v2` | `ToWorkspace` | `ToWorkspace` | — |
| 24 | `log_vin` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Ch` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `15e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `1.65 V` |

#### 2. `Cp2` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `10e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `1.65 V` |

#### 3. `FW_m1` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_m1` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 4. `FW_m2` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_m2` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 5. `FW_v1` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_v1` |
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

#### 7. `M1` — `controlled_switch`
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
| `R_closed` | `1e3 Ohm` |
| `G_open` | `1e-12 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 8. `M2` — `controlled_switch`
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
| `R_closed` | `1e3 Ohm` |
| `G_open` | `1e-12 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 9. `PS2S_h` — `PS-Simulink Converter`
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

#### 10. `PS2S_v2` — `PS-Simulink Converter`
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

#### 11. `PS2S_vin` — `PS-Simulink Converter`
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

#### 12. `R1` — `resistor`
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

#### 13. `Rl2` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1e9 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 14. `S2PS_m1` — `Simulink-PS Converter`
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

#### 15. `S2PS_m2` — `Simulink-PS Converter`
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

#### 16. `S2PS_v1` — `Simulink-PS Converter`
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

#### 18. `V1` — `controlled_voltage`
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

#### 19. `VS_h` — `voltage`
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

#### 20. `VS_v2` — `voltage`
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

#### 21. `VS_vin` — `voltage`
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

#### 22. `log_h` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `h` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 23. `log_v2` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v2` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 24. `log_vin` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vin` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `GND [V]` ↔ `Solver [rconn:1]`, `Cp2 [n]`, `V1 [n]`, `Rl2 [n]`, `VS_vin [n]`, `VS_h [n]`, `VS_v2 [n]`, `Ch [n]`
2. Connect `VS_h [V]` ↔ `PS2S_h [lconn:1]`
3. Connect `VS_v2 [V]` ↔ `PS2S_v2 [lconn:1]`
4. Connect `S2PS_m2 [rconn:1]` ↔ `M2 [vT]`
5. Connect `VS_vin [V]` ↔ `PS2S_vin [lconn:1]`
6. Connect `VS_h [p]` ↔ `Ch [p]`, `M1 [n]`, `M2 [n]`
7. Connect `S2PS_v1 [rconn:1]` ↔ `V1 [vT]`
8. Connect `VS_v2 [p]` ↔ `Rl2 [p]`, `Cp2 [p]`, `M2 [p]`
9. Connect `VS_vin [p]` ↔ `V1 [p]`, `R1 [p]`
10. Connect `R1 [n]` ↔ `M1 [p]`
11. Connect `S2PS_m1 [rconn:1]` ↔ `M1 [vT]`

### Signal (Simulink) Connections

1. Route `FW_m2 [out:1]` → `S2PS_m2 [in:1]`
2. Route `FW_v1 [out:1]` → `S2PS_v1 [in:1]`
3. Route `FW_m1 [out:1]` → `S2PS_m1 [in:1]`
4. Route `PS2S_v2 [out:1]` → `log_v2 [in:1]`
5. Route `PS2S_vin [out:1]` → `log_vin [in:1]`
6. Route `PS2S_h [out:1]` → `log_h [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q13_44_floating_channel.slx');
out = sim('q13_44_floating_channel');
```

![Waveform for q13_44_floating_channel](../../../../diagrams/waveforms/q13_44.png)
