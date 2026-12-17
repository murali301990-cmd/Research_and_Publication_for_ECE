# Q13.28 — q13_28_sar_reference

- **Topic:** T13.6 SAR ADCs and Driving Them
- **Circuit / Question:** A 1 MS/s, 12-bit SAR uses its supply pin as the reference (2.5 V from a reference IC through about 5 Ω). Readings drift by about 1 LSB depending on how fast you convert. Why does the decoupling at that pin matter so much?
- **Simulink Model File:** [`q13_28_sar_reference.slx`](../../../../simulations/models/q13_28_sar_reference.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch13.m`](../../../../simulations/make_waveforms_ch13.m) (`q28`)
- **Reference Waveform:** [`q13_28.png`](../../../../diagrams/waveforms/q13_28.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `4e-05` |
| `MaxStep` | `2e-9` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_ir` | `FromWorkspace` | `VariableName` | `u_ir` |
| `FW_ir` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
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
| `Vra` | `dc_voltage` | `BlockRotation` | `270` |
| `Vra` | `dc_voltage` | `BlockMirror` | `on` |
| `Vra` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vra` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vra` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vra` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vra` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vra` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vra` | `dc_voltage` | `v0` | `2.5 V` |
| `Vrb` | `dc_voltage` | `BlockRotation` | `270` |
| `Vrb` | `dc_voltage` | `BlockMirror` | `on` |
| `Vrb` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vrb` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vrb` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vrb` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vrb` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vrb` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vrb` | `dc_voltage` | `v0` | `2.5 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (20 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Cra` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Crb` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `FW_ir` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 5 | `Ia` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 6 | `Ib` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 7 | `Lta` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 8 | `Ltb` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 9 | `PS2S_va` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 10 | `PS2S_vb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 11 | `Roa` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 12 | `Rob` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 13 | `S2PS_ir` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 14 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 15 | `VS_va` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 16 | `VS_vb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 17 | `Vra` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 18 | `Vrb` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 19 | `log_va` | `ToWorkspace` | `ToWorkspace` | — |
| 20 | `log_vb` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Cra` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `100e-9 F` |
| `r` | `0.01 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `2.5 V` |

#### 2. `Crb` — `capacitor`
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
| `r` | `0.01 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `2.5 V` |

#### 3. `FW_ir` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_ir` |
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

#### 5. `Ia` — `controlled_current`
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

#### 6. `Ib` — `controlled_current`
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

#### 7. `Lta` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `3e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 8. `Ltb` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `3e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 9. `PS2S_va` — `PS-Simulink Converter`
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

#### 10. `PS2S_vb` — `PS-Simulink Converter`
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

#### 11. `Roa` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `5 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 12. `Rob` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `5 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 13. `S2PS_ir` — `Simulink-PS Converter`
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

#### 14. `Solver` — `Solver Configuration`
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

#### 15. `VS_va` — `voltage`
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

#### 16. `VS_vb` — `voltage`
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

#### 17. `Vra` — `dc_voltage`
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
| `v0` | `2.5 V` |

#### 18. `Vrb` — `dc_voltage`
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
| `v0` | `2.5 V` |

#### 19. `log_va` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `va` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 20. `log_vb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Vra [p]` ↔ `Roa [p]`
2. Connect `GND [V]` ↔ `Solver [rconn:1]`, `Vra [n]`, `VS_va [n]`, `VS_vb [n]`, `Vrb [n]`, `Ia [head]`, `Crb [n]`, `Cra [n]`, `Ib [head]`
3. Connect `VS_va [p]` ↔ `Cra [p]`, `Ia [tail]`, `Lta [n]`
4. Connect `VS_va [V]` ↔ `PS2S_va [lconn:1]`
5. Connect `S2PS_ir [rconn:1]` ↔ `Ib [iT]`, `Ia [iT]`
6. Connect `Rob [n]` ↔ `Ltb [p]`
7. Connect `VS_vb [V]` ↔ `PS2S_vb [lconn:1]`
8. Connect `Vrb [p]` ↔ `Rob [p]`
9. Connect `VS_vb [p]` ↔ `Crb [p]`, `Ib [tail]`, `Ltb [n]`
10. Connect `Roa [n]` ↔ `Lta [p]`

### Signal (Simulink) Connections

1. Route `FW_ir [out:1]` → `S2PS_ir [in:1]`
2. Route `PS2S_va [out:1]` → `log_va [in:1]`
3. Route `PS2S_vb [out:1]` → `log_vb [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q13_28_sar_reference.slx');
out = sim('q13_28_sar_reference');
```

![Waveform for q13_28_sar_reference](../../../../diagrams/waveforms/q13_28.png)
