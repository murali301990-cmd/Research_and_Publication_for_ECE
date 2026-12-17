# Q5.9 — q5_9_guard_ring

- **Topic:** T5.2 Component Errors: Resistors, Capacitors, Switches
- **Circuit / Question:** A hold capacitor node runs 1 mm from a +15 V trace. The board's surface leakage is about 100 GΩ. How fast does the held voltage drift, and how does a guard ring fix it?
- **Simulink Model File:** [`q5_9_guard_ring.slx`](../../../../simulations/models/q5_9_guard_ring.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch05.m`](../../../../simulations/make_waveforms_ch05.m) (`q9`)
- **Reference Waveform:** [`q5_9.png`](../../../../diagrams/waveforms/q5_9.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `100` |
| `MaxStep` | `0.1` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `V15` | `dc_voltage` | `BlockRotation` | `270` |
| `V15` | `dc_voltage` | `BlockMirror` | `on` |
| `V15` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `V15` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `V15` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `V15` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `V15` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `V15` | `dc_voltage` | `SchemaVersion` | `1` |
| `V15` | `dc_voltage` | `v0` | `15 V` |
| `Vos_Ua` | `dc_voltage` | `BlockRotation` | `270` |
| `Vos_Ua` | `dc_voltage` | `BlockMirror` | `on` |
| `Vos_Ua` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vos_Ua` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vos_Ua` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vos_Ua` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vos_Ua` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vos_Ua` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vos_Ua` | `dc_voltage` | `v0` | `0.001 V` |
| `Vos_Ub` | `dc_voltage` | `BlockRotation` | `270` |
| `Vos_Ub` | `dc_voltage` | `BlockMirror` | `on` |
| `Vos_Ub` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vos_Ub` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vos_Ub` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vos_Ub` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vos_Ub` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vos_Ub` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vos_Ub` | `dc_voltage` | `v0` | `0.001 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (18 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Ca` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Cb` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 4 | `PS2S_va` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 5 | `PS2S_vb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 6 | `Rgb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 7 | `Rla` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 8 | `Rlb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 9 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 10 | `Ua` | `op_amp` | `fl_lib/Electrical/Electrical Elements/Op-Amp` | `p`, `n`, `out` |
| 11 | `Ub` | `op_amp` | `fl_lib/Electrical/Electrical Elements/Op-Amp` | `p`, `n`, `out` |
| 12 | `V15` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 13 | `VS_va` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 14 | `VS_vb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 15 | `Vos_Ua` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 16 | `Vos_Ub` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 17 | `log_va` | `ToWorkspace` | `ToWorkspace` | — |
| 18 | `log_vb` | `ToWorkspace` | `ToWorkspace` | — |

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
| `c` | `10e-9 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `2 V` |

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
| `c` | `10e-9 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `2 V` |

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

#### 4. `PS2S_va` — `PS-Simulink Converter`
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

#### 5. `PS2S_vb` — `PS-Simulink Converter`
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

#### 6. `Rgb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1e11 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 7. `Rla` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1e11 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 8. `Rlb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1e11 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 9. `Solver` — `Solver Configuration`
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

#### 10. `Ua` — `op_amp`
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

#### 11. `Ub` — `op_amp`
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

#### 12. `V15` — `dc_voltage`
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
| `v0` | `15 V` |

#### 13. `VS_va` — `voltage`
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

#### 14. `VS_vb` — `voltage`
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

#### 15. `Vos_Ua` — `dc_voltage`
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
| `v0` | `0.001 V` |

#### 16. `Vos_Ub` — `dc_voltage`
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
| `v0` | `0.001 V` |

#### 17. `log_va` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `va` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 18. `log_vb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `GND [V]` ↔ `Solver [rconn:1]`, `VS_va [n]`, `VS_vb [n]`, `Ca [n]`, `V15 [n]`, `Cb [n]`
2. Connect `VS_vb [V]` ↔ `PS2S_vb [lconn:1]`
3. Connect `V15 [p]` ↔ `Rla [p]`, `Rlb [p]`
4. Connect `VS_va [V]` ↔ `PS2S_va [lconn:1]`
5. Connect `VS_vb [p]` ↔ `Vos_Ub [n]`, `Cb [p]`, `Rgb [n]`
6. Connect `VS_va [p]` ↔ `Vos_Ua [n]`, `Ca [p]`, `Rla [n]`
7. Connect `Rlb [n]` ↔ `Ub [out]`, `Ub [n]`, `Rgb [p]`
8. Connect `Vos_Ua [p]` ↔ `Ua [p]`
9. Connect `Vos_Ub [p]` ↔ `Ub [p]`
10. Connect `Ua [out]` ↔ `Ua [n]`

### Signal (Simulink) Connections

1. Route `PS2S_vb [out:1]` → `log_vb [in:1]`
2. Route `PS2S_va [out:1]` → `log_va [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q5_9_guard_ring.slx');
out = sim('q5_9_guard_ring');
```

![Waveform for q5_9_guard_ring](../../../../diagrams/waveforms/q5_9.png)
