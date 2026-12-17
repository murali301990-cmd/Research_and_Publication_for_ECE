# Q8.29 — q8_29_photodiode_bias_step_2

- **Topic:** T8.6 Transimpedance (Photodiode) Amplifiers: Stability and Noise
- **Circuit / Question:** A photodiode has 60 pF at zero bias and 15 pF with reverse bias. How does reverse-biasing it change speed and noise, and what does it cost?
- **Simulink Model File:** [`q8_29_photodiode_bias_step_2.slx`](../../../../simulations/models/q8_29_photodiode_bias_step_2.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch08.m`](../../../../simulations/make_waveforms_ch08.m) (`q29`)
- **Reference Waveform:** [`q8_29.png`](../../../../diagrams/waveforms/q8_29.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.0001` |
| `MaxStep` | `5e-9` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_ipd` | `FromWorkspace` | `VariableName` | `u_ipd` |
| `FW_ipd` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Ipd` | `controlled_current` | `BlockRotation` | `270` |
| `Ipd` | `controlled_current` | `BlockMirror` | `on` |
| `Ipd` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Ipd` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Ipd` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Ipd` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Ipd` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Ipd` | `controlled_current` | `SchemaVersion` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (12 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Cf` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Cin` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `FW_ipd` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 5 | `Ipd` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 6 | `PS2S_vo` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 7 | `Rf` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 8 | `S2PS_ipd` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 9 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 10 | `U1` | `bandlimited_opamp` | `ee_lib/Integrated Circuits/Band-Limited Op-Amp` | `p`, `n`, `out` |
| 11 | `VS_vo` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 12 | `log_vo` | `ToWorkspace` | `ToWorkspace` | — |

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
| `c` | `4.88602511903e-13 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 2. `Cin` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1.5e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 3. `FW_ipd` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_ipd` |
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

#### 5. `Ipd` — `controlled_current`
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

#### 6. `PS2S_vo` — `PS-Simulink Converter`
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

#### 7. `Rf` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1000000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 8. `S2PS_ipd` — `Simulink-PS Converter`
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

#### 10. `U1` — `bandlimited_opamp`
- **Library Path:** `ee_lib/Integrated Circuits/Band-Limited Op-Amp`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.bandlimited_opamp` |
| `ComponentPath` | `ee.ic.bandlimited_opamp` |
| `ComponentVariants` | `["ee.ic.bandlimited_opamp"]` |
| `ComponentVariantNames` | `["bandlimited_opamp"]` |
| `SchemaVersion` | `1` |
| `A` | `1000000 1` |
| `Rin` | `1e12 Ohm` |
| `Rout` | `1 Ohm` |
| `Vmin` | `-15 V` |
| `Vmax` | `15 V` |
| `Vdotmax` | `1e9 V/s` |
| `f` | `10 Hz` |
| `V0` | `0 V` |

#### 11. `VS_vo` — `voltage`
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

#### 12. `log_vo` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vo` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `GND [V]` ↔ `Solver [rconn:1]`, `VS_vo [n]`, `U1 [p]`, `Ipd [head]`, `Cin [n]`
2. Connect `VS_vo [p]` ↔ `U1 [out]`, `Rf [n]`, `Cf [n]`
3. Connect `Ipd [tail]` ↔ `U1 [n]`, `Rf [p]`, `Cf [p]`, `Cin [p]`
4. Connect `S2PS_ipd [rconn:1]` ↔ `Ipd [iT]`
5. Connect `VS_vo [V]` ↔ `PS2S_vo [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_ipd [out:1]` → `S2PS_ipd [in:1]`
2. Route `PS2S_vo [out:1]` → `log_vo [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q8_29_photodiode_bias_step_2.slx');
out = sim('q8_29_photodiode_bias_step_2');
```

![Waveform for q8_29_photodiode_bias_step_2](../../../../diagrams/waveforms/q8_29.png)
