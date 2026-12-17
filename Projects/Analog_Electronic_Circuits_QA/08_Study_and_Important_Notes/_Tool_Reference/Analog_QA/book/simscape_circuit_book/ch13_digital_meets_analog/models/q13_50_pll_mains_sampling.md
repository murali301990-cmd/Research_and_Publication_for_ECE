# Q13.50 — q13_50_pll_mains_sampling

- **Circuit / Question:** Mains-locked sampling clock (64 x f_line): the line steps 50.0 -> 50.5 Hz at 1 s
- **Simulink Model File:** [`q13_50_pll_mains_sampling.slx`](../../../../simulations/models/q13_50_pll_mains_sampling.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch13.m`](../../../../simulations/make_waveforms_ch13.m) (`q50`)
- **Reference Waveform:** [`q13_50.png`](../../../../diagrams/waveforms/q13_50.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `3` |
| `MaxStep` | `2e-5` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FWr1` | `FromWorkspace` | `VariableName` | `u_fr1` |
| `FWr1` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Icp1` | `controlled_current` | `BlockRotation` | `270` |
| `Icp1` | `controlled_current` | `BlockMirror` | `on` |
| `Icp1` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Icp1` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Icp1` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Icp1` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Icp1` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Icp1` | `controlled_current` | `SchemaVersion` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (26 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `C11` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `C21` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `Df1` | `Sum` | `Sum` | — |
| 4 | `Dv1` | `Gain` | `Gain` | — |
| 5 | `F01` | `Bias` | `Bias` | — |
| 6 | `FWr1` | `FromWorkspace` | `FromWorkspace` | — |
| 7 | `Flr1` | `Rounding` | `Rounding` | — |
| 8 | `Flv1` | `Rounding` | `Rounding` | — |
| 9 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 10 | `Gi1` | `Gain` | `Gain` | — |
| 11 | `Icp1` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 12 | `Ir1` | `Integrator` | `Integrator` | — |
| 13 | `Iv1` | `Integrator` | `Integrator` | — |
| 14 | `Kv1` | `Gain` | `Gain` | — |
| 15 | `Lim1` | `Saturate` | `Saturate` | — |
| 16 | `PS2S_vc1` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 17 | `Ph1` | `Sum` | `Sum` | — |
| 18 | `Rz1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 19 | `S2PSi1` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 20 | `Sg1` | `Signum` | `Signum` | — |
| 21 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 22 | `VS_vc1` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 23 | `log_f1` | `ToWorkspace` | `ToWorkspace` | — |
| 24 | `log_pe1` | `ToWorkspace` | `ToWorkspace` | — |
| 25 | `log_ph1` | `ToWorkspace` | `ToWorkspace` | — |
| 26 | `log_vc1` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `C11` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-06 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0.4 V` |

#### 2. `C21` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-07 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0.4 V` |

#### 3. `Df1` — `Sum`
- **Library Path:** `Sum`

| Mask / Block Parameter | Value |
|---|---|
| `Inputs` | `+-` |

#### 4. `Dv1` — `Gain`
- **Library Path:** `Gain`

| Mask / Block Parameter | Value |
|---|---|
| `Gain` | `1/64` |

#### 5. `F01` — `Bias`
- **Library Path:** `Bias`

| Mask / Block Parameter | Value |
|---|---|
| `Bias` | `2800` |
| `SaturateOnIntegerOverflow` | `off` |

#### 6. `FWr1` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_fr1` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 7. `Flr1` — `Rounding`
- **Library Path:** `Rounding`
- **Parameters:** Default (no custom parameters)

#### 8. `Flv1` — `Rounding`
- **Library Path:** `Rounding`
- **Parameters:** Default (no custom parameters)

#### 9. `GND` — `reference`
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

#### 10. `Gi1` — `Gain`
- **Library Path:** `Gain`

| Mask / Block Parameter | Value |
|---|---|
| `Gain` | `1e-05` |

#### 11. `Icp1` — `controlled_current`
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

#### 12. `Ir1` — `Integrator`
- **Library Path:** `Integrator`
- **Parameters:** Default (no custom parameters)

#### 13. `Iv1` — `Integrator`
- **Library Path:** `Integrator`
- **Parameters:** Default (no custom parameters)

#### 14. `Kv1` — `Gain`
- **Library Path:** `Gain`

| Mask / Block Parameter | Value |
|---|---|
| `Gain` | `1000` |

#### 15. `Lim1` — `Saturate`
- **Library Path:** `Saturate`

| Mask / Block Parameter | Value |
|---|---|
| `UpperLimit` | `1000000000000` |
| `LowerLimit` | `0` |

#### 16. `PS2S_vc1` — `PS-Simulink Converter`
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

#### 17. `Ph1` — `Sum`
- **Library Path:** `Sum`

| Mask / Block Parameter | Value |
|---|---|
| `Inputs` | `+-` |

#### 18. `Rz1` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `112000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 19. `S2PSi1` — `Simulink-PS Converter`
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

#### 20. `Sg1` — `Signum`
- **Library Path:** `Signum`
- **Parameters:** Default (no custom parameters)

#### 21. `Solver` — `Solver Configuration`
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

#### 22. `VS_vc1` — `voltage`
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

#### 23. `log_f1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `f1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 24. `log_pe1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `pe1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 25. `log_ph1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ph1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 26. `log_vc1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vc1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Rz1 [n]` ↔ `C11 [p]`
2. Connect `VS_vc1 [p]` ↔ `Icp1 [head]`, `C21 [p]`, `Rz1 [p]`
3. Connect `GND [V]` ↔ `Solver [rconn:1]`, `Icp1 [tail]`, `C21 [n]`, `VS_vc1 [n]`, `C11 [n]`
4. Connect `VS_vc1 [V]` ↔ `PS2S_vc1 [lconn:1]`
5. Connect `S2PSi1 [rconn:1]` ↔ `Icp1 [iT]`

### Signal (Simulink) Connections

1. Route `PS2S_vc1 [out:1]` → `log_vc1 [in:1]`, `Kv1 [in:1]`
2. Route `Kv1 [out:1]` → `F01 [in:1]`
3. Route `Lim1 [out:1]` → `Iv1 [in:1]`, `log_f1 [in:1]`
4. Route `F01 [out:1]` → `Lim1 [in:1]`
5. Route `FWr1 [out:1]` → `Ir1 [in:1]`
6. Route `Iv1 [out:1]` → `Dv1 [in:1]`
7. Route `Ir1 [out:1]` → `Ph1 [in:1]`, `Flr1 [in:1]`
8. Route `Dv1 [out:1]` → `Ph1 [in:2]`, `Flv1 [in:1]`
9. Route `Flr1 [out:1]` → `Df1 [in:1]`
10. Route `Flv1 [out:1]` → `Df1 [in:2]`
11. Route `Ph1 [out:1]` → `log_ph1 [in:1]`
12. Route `Df1 [out:1]` → `Sg1 [in:1]`, `log_pe1 [in:1]`
13. Route `Sg1 [out:1]` → `Gi1 [in:1]`
14. Route `Gi1 [out:1]` → `S2PSi1 [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q13_50_pll_mains_sampling.slx');
out = sim('q13_50_pll_mains_sampling');
```

![Waveform for q13_50_pll_mains_sampling](../../../../diagrams/waveforms/q13_50.png)
