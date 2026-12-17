# Q5.26 — q5_26_noise_vs_source_r

- **Topic:** T5.6 Choosing a Precision Op-Amp
- **Circuit / Question:** You must amplify signals from sources of 100 Ω up to 10 MΩ. Which op-amp is quieter: a bipolar part with 1 nV/√Hz and 2 pA/√Hz, or a JFET part with 5 nV/√Hz and 1 fA/√Hz?
- **Simulink Model File:** [`q5_26_noise_vs_source_r.slx`](../../../../simulations/models/q5_26_noise_vs_source_r.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch05.m`](../../../../simulations/make_waveforms_ch05.m) (`q26`)
- **Reference Waveform:** [`q5_26.png`](../../../../diagrams/waveforms/q5_26.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.4` |
| `MaxStep` | `5e-05` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `In` | `controlled_current` | `BlockRotation` | `270` |
| `In` | `controlled_current` | `BlockMirror` | `on` |
| `In` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `In` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `In` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `In` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `In` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `In` | `controlled_current` | `SchemaVersion` | `1` |
| `Ne` | `Band-Limited White Noise.` | `LibraryVersion` | `10.1` |
| `Ne` | `Band-Limited White Noise.` | `Cov` | `1.25e-17` |
| `Ne` | `Band-Limited White Noise.` | `Ts` | `5e-05` |
| `Ne` | `Band-Limited White Noise.` | `seed` | `1034` |
| `Ne` | `Band-Limited White Noise.` | `VectorParams1D` | `on` |
| `Ni` | `Band-Limited White Noise.` | `LibraryVersion` | `10.1` |
| `Ni` | `Band-Limited White Noise.` | `Cov` | `5e-31` |
| `Ni` | `Band-Limited White Noise.` | `Ts` | `5e-05` |
| `Ni` | `Band-Limited White Noise.` | `seed` | `1051` |
| `Ni` | `Band-Limited White Noise.` | `VectorParams1D` | `on` |
| `Nr` | `Band-Limited White Noise.` | `LibraryVersion` | `10.1` |
| `Nr` | `Band-Limited White Noise.` | `Cov` | `8.28389e-14` |
| `Nr` | `Band-Limited White Noise.` | `Ts` | `5e-05` |
| `Nr` | `Band-Limited White Noise.` | `seed` | `1017` |
| `Nr` | `Band-Limited White Noise.` | `VectorParams1D` | `on` |
| `Ve` | `controlled_voltage` | `BlockRotation` | `270` |
| `Ve` | `controlled_voltage` | `BlockMirror` | `on` |
| `Ve` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Ve` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Ve` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Ve` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Ve` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Ve` | `controlled_voltage` | `SchemaVersion` | `1` |
| `Vr` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vr` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vr` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vr` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vr` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vr` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vr` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vr` | `controlled_voltage` | `SchemaVersion` | `1` |

### Parameter Sweeps / Variants in Script

- `Rs.R` = `num2str(rv(j))`
- `Nr.Cov` = `sprintf('%g', kT4*rv(j)/2)`
- `Ne.Cov` = `sprintf('%g', amps{a, 2}^2/2)`
- `Ni.Cov` = `sprintf('%g', amps{a, 3}^2/2)`

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (16 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 2 | `In` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 3 | `Ne` | `Band-Limited White Noise.` | `simulink/Sources/Band-Limited White Noise` | — |
| 4 | `Ni` | `Band-Limited White Noise.` | `simulink/Sources/Band-Limited White Noise` | — |
| 5 | `Nr` | `Band-Limited White Noise.` | `simulink/Sources/Band-Limited White Noise` | — |
| 6 | `PS2S_vo` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 7 | `Rs` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 8 | `S2PS_e` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 9 | `S2PS_i` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 10 | `S2PS_r` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 11 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 12 | `U` | `op_amp` | `fl_lib/Electrical/Electrical Elements/Op-Amp` | `p`, `n`, `out` |
| 13 | `VS_vo` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 14 | `Ve` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 15 | `Vr` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 16 | `log_vo` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `GND` — `reference`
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

#### 2. `In` — `controlled_current`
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

#### 3. `Ne` — `Band-Limited White Noise.`
- **Library Path:** `simulink/Sources/Band-Limited White Noise`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `10.1` |
| `Cov` | `1.25e-17` |
| `Ts` | `5e-05` |
| `seed` | `1034` |
| `VectorParams1D` | `on` |

#### 4. `Ni` — `Band-Limited White Noise.`
- **Library Path:** `simulink/Sources/Band-Limited White Noise`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `10.1` |
| `Cov` | `5e-31` |
| `Ts` | `5e-05` |
| `seed` | `1051` |
| `VectorParams1D` | `on` |

#### 5. `Nr` — `Band-Limited White Noise.`
- **Library Path:** `simulink/Sources/Band-Limited White Noise`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `10.1` |
| `Cov` | `8.28389e-14` |
| `Ts` | `5e-05` |
| `seed` | `1017` |
| `VectorParams1D` | `on` |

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

#### 7. `Rs` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `10000000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 8. `S2PS_e` — `Simulink-PS Converter`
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

#### 9. `S2PS_i` — `Simulink-PS Converter`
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

#### 10. `S2PS_r` — `Simulink-PS Converter`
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

#### 11. `Solver` — `Solver Configuration`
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

#### 12. `U` — `op_amp`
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

#### 13. `VS_vo` — `voltage`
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

#### 14. `Ve` — `controlled_voltage`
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

#### 15. `Vr` — `controlled_voltage`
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

#### 16. `log_vo` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vo` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `S2PS_i [rconn:1]` ↔ `In [iT]`
2. Connect `S2PS_r [rconn:1]` ↔ `Vr [vT]`
3. Connect `S2PS_e [rconn:1]` ↔ `Ve [vT]`
4. Connect `GND [V]` ↔ `Solver [rconn:1]`, `In [tail]`, `Vr [n]`, `VS_vo [n]`
5. Connect `Vr [p]` ↔ `Rs [p]`
6. Connect `In [head]` ↔ `Ve [n]`, `Rs [n]`
7. Connect `VS_vo [V]` ↔ `PS2S_vo [lconn:1]`
8. Connect `Ve [p]` ↔ `U [p]`
9. Connect `VS_vo [p]` ↔ `U [n]`, `U [out]`

### Signal (Simulink) Connections

1. Route `Nr [out:1]` → `S2PS_r [in:1]`
2. Route `Ni [out:1]` → `S2PS_i [in:1]`
3. Route `Ne [out:1]` → `S2PS_e [in:1]`
4. Route `PS2S_vo [out:1]` → `log_vo [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q5_26_noise_vs_source_r.slx');
out = sim('q5_26_noise_vs_source_r');
```

![Waveform for q5_26_noise_vs_source_r](../../../../diagrams/waveforms/q5_26.png)
