# Q14.7 — q14_7_wakeup_droop

- **Circuit / Question:** Waking from sleep: 2 uA -> 20 mA load step on a 3.3 V LDO (100 kHz loop) with 1 uF vs 10 uF output capacitor
- **Simulink Model File:** [`q14_7_wakeup_droop.slx`](../../../../simulations/models/q14_7_wakeup_droop.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch14.m`](../../../../simulations/make_waveforms_ch14.m) (`q7`)
- **Reference Waveform:** [`q14_7.png`](../../../../diagrams/waveforms/q14_7.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.0001` |
| `MaxStep` | `5e-8` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_il` | `FromWorkspace` | `VariableName` | `u_il` |
| `FW_il` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Ila` | `controlled_current` | `BlockRotation` | `270` |
| `Ila` | `controlled_current` | `BlockMirror` | `on` |
| `Ila` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Ila` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Ila` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Ila` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Ila` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Ila` | `controlled_current` | `SchemaVersion` | `1` |
| `Ilb` | `controlled_current` | `BlockRotation` | `270` |
| `Ilb` | `controlled_current` | `BlockMirror` | `on` |
| `Ilb` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Ilb` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Ilb` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Ilb` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Ilb` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Ilb` | `controlled_current` | `SchemaVersion` | `1` |
| `Vr` | `dc_voltage` | `BlockRotation` | `270` |
| `Vr` | `dc_voltage` | `BlockMirror` | `on` |
| `Vr` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vr` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vr` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vr` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vr` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vr` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vr` | `dc_voltage` | `v0` | `3.3 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (17 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Coa` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Cob` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `FW_il` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 5 | `Ila` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 6 | `Ilb` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 7 | `PS2S_va` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `PS2S_vb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 9 | `S2PS_il` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 10 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 11 | `Ua` | `bandlimited_opamp` | `ee_lib/Integrated Circuits/Band-Limited Op-Amp` | `p`, `n`, `out` |
| 12 | `Ub` | `bandlimited_opamp` | `ee_lib/Integrated Circuits/Band-Limited Op-Amp` | `p`, `n`, `out` |
| 13 | `VS_va` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 14 | `VS_vb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 15 | `Vr` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 16 | `log_va` | `ToWorkspace` | `ToWorkspace` | — |
| 17 | `log_vb` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Coa` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-6 F` |
| `r` | `0.02 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 2. `Cob` — `capacitor`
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
| `r` | `0.02 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 3. `FW_il` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_il` |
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

#### 5. `Ila` — `controlled_current`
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

#### 6. `Ilb` — `controlled_current`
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

#### 7. `PS2S_va` — `PS-Simulink Converter`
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

#### 8. `PS2S_vb` — `PS-Simulink Converter`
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

#### 9. `S2PS_il` — `Simulink-PS Converter`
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

#### 11. `Ua` — `bandlimited_opamp`
- **Library Path:** `ee_lib/Integrated Circuits/Band-Limited Op-Amp`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.bandlimited_opamp` |
| `ComponentPath` | `ee.ic.bandlimited_opamp` |
| `ComponentVariants` | `["ee.ic.bandlimited_opamp"]` |
| `ComponentVariantNames` | `["bandlimited_opamp"]` |
| `SchemaVersion` | `1` |
| `A` | `1e3 1` |
| `Rin` | `1e6 Ohm` |
| `Rout` | `2 Ohm` |
| `Vmin` | `0 V` |
| `Vmax` | `5 V` |
| `Vdotmax` | `1e6 V/s` |
| `f` | `100 Hz` |
| `V0` | `3.3 V` |

#### 12. `Ub` — `bandlimited_opamp`
- **Library Path:** `ee_lib/Integrated Circuits/Band-Limited Op-Amp`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.bandlimited_opamp` |
| `ComponentPath` | `ee.ic.bandlimited_opamp` |
| `ComponentVariants` | `["ee.ic.bandlimited_opamp"]` |
| `ComponentVariantNames` | `["bandlimited_opamp"]` |
| `SchemaVersion` | `1` |
| `A` | `1e3 1` |
| `Rin` | `1e6 Ohm` |
| `Rout` | `2 Ohm` |
| `Vmin` | `0 V` |
| `Vmax` | `5 V` |
| `Vdotmax` | `1e6 V/s` |
| `f` | `100 Hz` |
| `V0` | `3.3 V` |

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

#### 15. `Vr` — `dc_voltage`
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
| `v0` | `3.3 V` |

#### 16. `log_va` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `va` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 17. `log_vb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `GND [V]` ↔ `Solver [rconn:1]`, `Vr [n]`, `VS_va [n]`, `Ilb [head]`, `Cob [n]`, `Ila [head]`, `VS_vb [n]`, `Coa [n]`
2. Connect `S2PS_il [rconn:1]` ↔ `Ilb [iT]`, `Ila [iT]`
3. Connect `Vr [p]` ↔ `Ua [p]`, `Ub [p]`
4. Connect `VS_va [V]` ↔ `PS2S_va [lconn:1]`
5. Connect `VS_vb [V]` ↔ `PS2S_vb [lconn:1]`
6. Connect `VS_va [p]` ↔ `Ua [n]`, `Ila [tail]`, `Coa [p]`, `Ua [out]`
7. Connect `VS_vb [p]` ↔ `Ilb [tail]`, `Ub [out]`, `Cob [p]`, `Ub [n]`

### Signal (Simulink) Connections

1. Route `FW_il [out:1]` → `S2PS_il [in:1]`
2. Route `PS2S_va [out:1]` → `log_va [in:1]`
3. Route `PS2S_vb [out:1]` → `log_vb [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q14_7_wakeup_droop.slx');
out = sim('q14_7_wakeup_droop');
```

![Waveform for q14_7_wakeup_droop](../../../../diagrams/waveforms/q14_7.png)
