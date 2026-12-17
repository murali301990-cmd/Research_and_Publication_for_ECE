# Q1.64 — q1_64_holdup_capacitor

- **Topic:** T1.13 Resonant Circuits, LC Filters, Decoupling and Other Capacitor Uses
- **Circuit / Question:** A 24 V bus feeds a 12 W DC-DC converter (under-voltage lockout 18 V) through an OR-ing diode. How big must the storage capacitor be to ride through a 10 ms supply dropout?
- **Simulink Model File:** [`q1_64_holdup_capacitor.slx`](../../../../simulations/models/q1_64_holdup_capacitor.slx)
- **MATLAB Builder Script:** [`make_waveforms.m`](../../../../simulations/make_waveforms.m) (`q64`)
- **Reference Waveform:** [`q1_64.png`](../../../../diagrams/waveforms/q1_64.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.03` |
| `MaxStep` | `2e-5` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_vs` | `FromWorkspace` | `VariableName` | `u_vs` |
| `FW_vs` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Ia` | `controlled_current` | `BlockRotation` | `270` |
| `Ia` | `controlled_current` | `BlockMirror` | `on` |
| `Ia` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Ia` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Ia` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Ia` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Ia` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Ia` | `controlled_current` | `SchemaVersion` | `1` |
| `Ib` | `controlled_current` | `BlockRotation` | `270` |
| `Ib` | `controlled_current` | `BlockMirror` | `on` |
| `Ib` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Ib` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Ib` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Ib` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Ib` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Ib` | `controlled_current` | `SchemaVersion` | `1` |
| `Pwa` | `constant` | `LibraryVersion` | `26002000.1` |
| `Pwa` | `constant` | `SourceFile` | `foundation.signal.sources.constant` |
| `Pwa` | `constant` | `ComponentPath` | `foundation.signal.sources.constant` |
| `Pwa` | `constant` | `ComponentVariants` | `["foundation.signal.sources.constant"]` |
| `Pwa` | `constant` | `ComponentVariantNames` | `["constant"]` |
| `Pwa` | `constant` | `SchemaVersion` | `1` |
| `Pwa` | `constant` | `constant` | `12 W` |
| `Pwb` | `constant` | `LibraryVersion` | `26002000.1` |
| `Pwb` | `constant` | `SourceFile` | `foundation.signal.sources.constant` |
| `Pwb` | `constant` | `ComponentPath` | `foundation.signal.sources.constant` |
| `Pwb` | `constant` | `ComponentVariants` | `["foundation.signal.sources.constant"]` |
| `Pwb` | `constant` | `ComponentVariantNames` | `["constant"]` |
| `Pwb` | `constant` | `SchemaVersion` | `1` |
| `Pwb` | `constant` | `constant` | `12 W` |
| `Vs` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vs` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vs` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vs` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vs` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vs` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vs` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vs` | `controlled_voltage` | `SchemaVersion` | `1` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_vs` | `Vs:R1` | `[0 24; 0.005 24; 0.0051 0; T 0]` | `V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (23 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Ca` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Cb` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `Da` | `pwl_diode` | `fl_lib/Electrical/Electrical Elements/Diode` | `p`, `n` |
| 4 | `Db` | `pwl_diode` | `fl_lib/Electrical/Electrical Elements/Diode` | `p`, `n` |
| 5 | `Dva` | `divide` | `fl_lib/Physical Signals/Functions/PS Divide` | `I1`, `I2`, `O` |
| 6 | `Dvb` | `divide` | `fl_lib/Physical Signals/Functions/PS Divide` | `I1`, `I2`, `O` |
| 7 | `FW_vs` | `FromWorkspace` | `FromWorkspace` | — |
| 8 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 9 | `Ia` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 10 | `Ib` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 11 | `PS2S_va` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 12 | `PS2S_vb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 13 | `Pwa` | `constant` | `fl_lib/Physical Signals/Sources/PS Constant` | `O` |
| 14 | `Pwb` | `constant` | `fl_lib/Physical Signals/Sources/PS Constant` | `O` |
| 15 | `S2PS_vs` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 16 | `Sata` | `saturation` | `fl_lib/Physical Signals/Nonlinear Operators/PS Saturation` | `I`, `O` |
| 17 | `Satb` | `saturation` | `fl_lib/Physical Signals/Nonlinear Operators/PS Saturation` | `I`, `O` |
| 18 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 19 | `VSna` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 20 | `VSnb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 21 | `Vs` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 22 | `log_va` | `ToWorkspace` | `ToWorkspace` | — |
| 23 | `log_vb` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Ca` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.00047 F` |
| `r` | `0.05 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `23.3 V` |

#### 2. `Cb` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.001 F` |
| `r` | `0.05 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `23.3 V` |

#### 3. `Da` — `pwl_diode`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Diode`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.pwl_diode` |
| `ComponentPath` | `foundation.electrical.elements.pwl_diode` |
| `ComponentVariants` | `["foundation.electrical.elements.pwl_diode"]` |
| `ComponentVariantNames` | `["pwl_diode"]` |
| `SchemaVersion` | `1` |
| `Vf` | `0.7 V` |
| `Ron` | `0.02 Ohm` |
| `Goff` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 4. `Db` — `pwl_diode`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Diode`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.pwl_diode` |
| `ComponentPath` | `foundation.electrical.elements.pwl_diode` |
| `ComponentVariants` | `["foundation.electrical.elements.pwl_diode"]` |
| `ComponentVariantNames` | `["pwl_diode"]` |
| `SchemaVersion` | `1` |
| `Vf` | `0.7 V` |
| `Ron` | `0.02 Ohm` |
| `Goff` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 5. `Dva` — `divide`
- **Library Path:** `fl_lib/Physical Signals/Functions/PS Divide`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.signal.functions.divide` |
| `ComponentPath` | `foundation.signal.functions.divide` |
| `ComponentVariants` | `["foundation.signal.functions.divide"]` |
| `ComponentVariantNames` | `["divide"]` |
| `SchemaVersion` | `1` |

#### 6. `Dvb` — `divide`
- **Library Path:** `fl_lib/Physical Signals/Functions/PS Divide`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.signal.functions.divide` |
| `ComponentPath` | `foundation.signal.functions.divide` |
| `ComponentVariants` | `["foundation.signal.functions.divide"]` |
| `ComponentVariantNames` | `["divide"]` |
| `SchemaVersion` | `1` |

#### 7. `FW_vs` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_vs` |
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

#### 9. `Ia` — `controlled_current`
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

#### 10. `Ib` — `controlled_current`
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

#### 11. `PS2S_va` — `PS-Simulink Converter`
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

#### 12. `PS2S_vb` — `PS-Simulink Converter`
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

#### 13. `Pwa` — `constant`
- **Library Path:** `fl_lib/Physical Signals/Sources/PS Constant`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.signal.sources.constant` |
| `ComponentPath` | `foundation.signal.sources.constant` |
| `ComponentVariants` | `["foundation.signal.sources.constant"]` |
| `ComponentVariantNames` | `["constant"]` |
| `SchemaVersion` | `1` |
| `constant` | `12 W` |

#### 14. `Pwb` — `constant`
- **Library Path:** `fl_lib/Physical Signals/Sources/PS Constant`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.signal.sources.constant` |
| `ComponentPath` | `foundation.signal.sources.constant` |
| `ComponentVariants` | `["foundation.signal.sources.constant"]` |
| `ComponentVariantNames` | `["constant"]` |
| `SchemaVersion` | `1` |
| `constant` | `12 W` |

#### 15. `S2PS_vs` — `Simulink-PS Converter`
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

#### 16. `Sata` — `saturation`
- **Library Path:** `fl_lib/Physical Signals/Nonlinear Operators/PS Saturation`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.signal.nonlinear.saturation` |
| `ComponentPath` | `foundation.signal.nonlinear.saturation` |
| `ComponentVariants` | `["foundation.signal.nonlinear.saturation"]` |
| `ComponentVariantNames` | `["saturation"]` |
| `SchemaVersion` | `1` |
| `upper_limit` | `100 V` |
| `lower_limit` | `5 V` |
| `ZeroCross` | `true 1` |

#### 17. `Satb` — `saturation`
- **Library Path:** `fl_lib/Physical Signals/Nonlinear Operators/PS Saturation`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.signal.nonlinear.saturation` |
| `ComponentPath` | `foundation.signal.nonlinear.saturation` |
| `ComponentVariants` | `["foundation.signal.nonlinear.saturation"]` |
| `ComponentVariantNames` | `["saturation"]` |
| `SchemaVersion` | `1` |
| `upper_limit` | `100 V` |
| `lower_limit` | `5 V` |
| `ZeroCross` | `true 1` |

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

#### 19. `VSna` — `voltage`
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

#### 20. `VSnb` — `voltage`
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

#### 21. `Vs` — `controlled_voltage`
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

#### 22. `log_va` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `va` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 23. `log_vb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `PS2S_vb [lconn:1]` ↔ `Satb [I]`, `VSnb [V]`
2. Connect `PS2S_va [lconn:1]` ↔ `Sata [I]`, `VSna [V]`
3. Connect `Satb [O]` ↔ `Dvb [I2]`
4. Connect `S2PS_vs [rconn:1]` ↔ `Vs [vT]`
5. Connect `Pwb [O]` ↔ `Dvb [I1]`
6. Connect `GND [V]` ↔ `Solver [rconn:1]`, `Vs [n]`, `VSna [n]`, `VSnb [n]`, `Ia [head]`, `Cb [n]`, `Ib [head]`, `Ca [n]`
7. Connect `Pwa [O]` ↔ `Dva [I1]`
8. Connect `Sata [O]` ↔ `Dva [I2]`
9. Connect `Vs [p]` ↔ `Db [p]`, `Da [p]`
10. Connect `Dvb [O]` ↔ `Ib [iT]`
11. Connect `VSnb [p]` ↔ `Cb [p]`, `Ib [tail]`, `Db [n]`
12. Connect `VSna [p]` ↔ `Ca [p]`, `Ia [tail]`, `Da [n]`
13. Connect `Dva [O]` ↔ `Ia [iT]`

### Signal (Simulink) Connections

1. Route `PS2S_vb [out:1]` → `log_vb [in:1]`
2. Route `FW_vs [out:1]` → `S2PS_vs [in:1]`
3. Route `PS2S_va [out:1]` → `log_va [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q1_64_holdup_capacitor.slx');
out = sim('q1_64_holdup_capacitor');
```

![Waveform for q1_64_holdup_capacitor](../../../../diagrams/waveforms/q1_64.png)
