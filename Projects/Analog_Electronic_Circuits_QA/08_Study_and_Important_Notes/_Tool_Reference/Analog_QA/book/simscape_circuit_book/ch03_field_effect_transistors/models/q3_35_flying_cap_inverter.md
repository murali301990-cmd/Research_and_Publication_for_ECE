# Q3.35 — q3_35_flying_cap_inverter

- **Topic:** T3.7 FET Analog Switches and Their Limitations (R_ON, Feedthrough, Charge Injection)
- **Circuit / Question:** Build a −5 V supply from +5 V with four switches and two capacitors. What output voltage and output impedance do you get at 10 kHz with 5 Ω switches and 10 µF capacitors?
- **Simulink Model File:** [`q3_35_flying_cap_inverter.slx`](../../../../simulations/models/q3_35_flying_cap_inverter.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch03.m`](../../../../simulations/make_waveforms_ch03.m) (`q35`)
- **Reference Waveform:** [`q3_35.png`](../../../../diagrams/waveforms/q3_35.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.006` |
| `MaxStep` | `5e-7` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_p1` | `FromWorkspace` | `VariableName` | `u_p1` |
| `FW_p1` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_p2` | `FromWorkspace` | `VariableName` | `u_p2` |
| `FW_p2` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_p3` | `FromWorkspace` | `VariableName` | `u_p3` |
| `FW_p3` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_p4` | `FromWorkspace` | `VariableName` | `u_p4` |
| `FW_p4` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_sl` | `FromWorkspace` | `VariableName` | `u_sl` |
| `FW_sl` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `V5` | `dc_voltage` | `BlockRotation` | `270` |
| `V5` | `dc_voltage` | `BlockMirror` | `on` |
| `V5` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `V5` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `V5` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `V5` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `V5` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `V5` | `dc_voltage` | `SchemaVersion` | `1` |
| `V5` | `dc_voltage` | `v0` | `5 V` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_p1` | `S1:R1` | `[tq ph]` | `1` |
| `u_p2` | `S2:R1` | `[tq ph]` | `1` |
| `u_p3` | `S3:R1` | `[tq 1 - ph]` | `1` |
| `u_p4` | `S4:R1` | `[tq 1 - ph]` | `1` |
| `u_sl` | `SL:R1` | `[0 0; 3e-3 0; 3.001e-3 1; 6e-3 1]` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (25 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Cf` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Co` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `FW_p1` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `FW_p2` | `FromWorkspace` | `FromWorkspace` | — |
| 5 | `FW_p3` | `FromWorkspace` | `FromWorkspace` | — |
| 6 | `FW_p4` | `FromWorkspace` | `FromWorkspace` | — |
| 7 | `FW_sl` | `FromWorkspace` | `FromWorkspace` | — |
| 8 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 9 | `PS2S_vo` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 10 | `RL` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 11 | `RL2` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 12 | `S1` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 13 | `S2` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 14 | `S2PS_p1` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 15 | `S2PS_p2` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 16 | `S2PS_p3` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 17 | `S2PS_p4` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 18 | `S2PS_sl` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 19 | `S3` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 20 | `S4` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 21 | `SL` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 22 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 23 | `V5` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 24 | `VS_vo` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 25 | `log_vo` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Cf` — `capacitor`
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
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 2. `Co` — `capacitor`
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
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 3. `FW_p1` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_p1` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 4. `FW_p2` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_p2` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 5. `FW_p3` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_p3` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 6. `FW_p4` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_p4` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 7. `FW_sl` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_sl` |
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

#### 9. `PS2S_vo` — `PS-Simulink Converter`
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

#### 10. `RL` — `resistor`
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

#### 11. `RL2` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `100 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 12. `S1` — `controlled_switch`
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
| `R_closed` | `5 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 13. `S2` — `controlled_switch`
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
| `R_closed` | `5 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 14. `S2PS_p1` — `Simulink-PS Converter`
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

#### 15. `S2PS_p2` — `Simulink-PS Converter`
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

#### 16. `S2PS_p3` — `Simulink-PS Converter`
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

#### 17. `S2PS_p4` — `Simulink-PS Converter`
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

#### 18. `S2PS_sl` — `Simulink-PS Converter`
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

#### 19. `S3` — `controlled_switch`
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
| `R_closed` | `5 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 20. `S4` — `controlled_switch`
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
| `R_closed` | `5 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 21. `SL` — `controlled_switch`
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
| `R_closed` | `0.01 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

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
| `DoDC` | `on` |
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

#### 23. `V5` — `dc_voltage`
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
| `v0` | `5 V` |

#### 24. `VS_vo` — `voltage`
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

#### 25. `log_vo` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vo` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `GND [V]`
2. Connect `V5 [p]` ↔ `S1 [p]`
3. Connect `S4 [n]` ↔ `RL [p]`, `SL [p]`, `Co [p]`
4. Connect `S2PS_p1 [rconn:1]` ↔ `S1 [vT]`
5. Connect `S2PS_p2 [rconn:1]` ↔ `S2 [vT]`
6. Connect `S2PS_p3 [rconn:1]` ↔ `S3 [vT]`
7. Connect `S2PS_p4 [rconn:1]` ↔ `S4 [vT]`
8. Connect `SL [n]` ↔ `RL2 [p]`
9. Connect `S2PS_sl [rconn:1]` ↔ `SL [vT]`
10. Connect `VS_vo [V]` ↔ `PS2S_vo [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_p1 [out:1]` → `S2PS_p1 [in:1]`
2. Route `FW_p2 [out:1]` → `S2PS_p2 [in:1]`
3. Route `FW_p3 [out:1]` → `S2PS_p3 [in:1]`
4. Route `FW_p4 [out:1]` → `S2PS_p4 [in:1]`
5. Route `FW_sl [out:1]` → `S2PS_sl [in:1]`
6. Route `PS2S_vo [out:1]` → `log_vo [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q3_35_flying_cap_inverter.slx');
out = sim('q3_35_flying_cap_inverter');
```

![Waveform for q3_35_flying_cap_inverter](../../../../diagrams/waveforms/q3_35.png)
