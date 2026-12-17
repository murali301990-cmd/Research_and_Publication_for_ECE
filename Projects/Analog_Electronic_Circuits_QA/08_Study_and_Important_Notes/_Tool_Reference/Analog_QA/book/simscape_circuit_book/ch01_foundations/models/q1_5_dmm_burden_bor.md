# Q1.5 — q1_5_dmm_burden_bor

- **Topic:** T1.1 Voltage, Current, Resistors and Power Dissipation
- **Circuit / Question:** During bring-up you put a DMM in series to measure the board's current, and now the MCU keeps resetting. Why?
- **Simulink Model File:** [`q1_5_dmm_burden_bor.slx`](../../../../simulations/models/q1_5_dmm_burden_bor.slx)
- **MATLAB Builder Script:** [`make_waveforms.m`](../../../../simulations/make_waveforms.m) (`q5`)
- **Reference Waveform:** [`q1_5.png`](../../../../diagrams/waveforms/q1_5.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.03` |
| `MaxStep` | `1e-5` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `Clk` | `Clock` | *(default)* | — |
| `FW_vsup` | `FromWorkspace` | `VariableName` | `u_vsup` |
| `FW_vsup` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `MCU` | `controlled_current` | `BlockRotation` | `270` |
| `MCU` | `controlled_current` | `BlockMirror` | `on` |
| `MCU` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `MCU` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `MCU` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `MCU` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `MCU` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `MCU` | `controlled_current` | `SchemaVersion` | `1` |
| `Supply` | `controlled_voltage` | `BlockRotation` | `270` |
| `Supply` | `controlled_voltage` | `BlockMirror` | `on` |
| `Supply` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Supply` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Supply` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Supply` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Supply` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Supply` | `controlled_voltage` | `SchemaVersion` | `1` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_vsup` | `Supply:R1` | `[0 0; 0.5e-3 0; 0.7e-3 3.3; 40e-3 3.3]` | `V` |

### Parameter Sweeps / Variants in Script

- `Rmeter.R` = `cases{k}`

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (18 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Cbulk` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Clk` | `Clock` | `Clock` | — |
| 3 | `FW_vsup` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 5 | `Logic` | `SubSystem` | `SubSystem` | — |
| 6 | `MCU` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 7 | `PS2S_vb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `Rmeter` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 9 | `S2PS_i` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 10 | `S2PS_vsup` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 11 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 12 | `Supply` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 13 | `VS_vb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 14 | `ZOHt` | `ZeroOrderHold` | `ZeroOrderHold` | — |
| 15 | `ZOHv` | `UnitDelay` | `UnitDelay` | — |
| 16 | `log_iload` | `ToWorkspace` | `ToWorkspace` | — |
| 17 | `log_state` | `ToWorkspace` | `ToWorkspace` | — |
| 18 | `log_vb` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Cbulk` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `47e-6 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 2. `Clk` — `Clock`
- **Library Path:** `Clock`
- **Parameters:** Default (no custom parameters)

#### 3. `FW_vsup` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_vsup` |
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

#### 5. `Logic` — `SubSystem`
- **Library Path:** `SubSystem`

| Mask / Block Parameter | Value |
|---|---|
| `ErrorFcn` | `Stateflow.Translate.translate` |
| `PermitHierarchicalResolution` | `ExplicitOnly` |
| `TreatAsAtomicUnit` | `on` |
| `SFBlockType` | `MATLAB Function` |

#### 6. `MCU` — `controlled_current`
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

#### 7. `PS2S_vb` — `PS-Simulink Converter`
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

#### 8. `Rmeter` — `resistor`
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

#### 10. `S2PS_vsup` — `Simulink-PS Converter`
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

#### 12. `Supply` — `controlled_voltage`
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

#### 13. `VS_vb` — `voltage`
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

#### 14. `ZOHt` — `ZeroOrderHold`
- **Library Path:** `ZeroOrderHold`

| Mask / Block Parameter | Value |
|---|---|
| `SampleTime` | `1e-5` |

#### 15. `ZOHv` — `UnitDelay`
- **Library Path:** `UnitDelay`

| Mask / Block Parameter | Value |
|---|---|
| `SampleTime` | `1e-5` |

#### 16. `log_iload` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `iload` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 17. `log_state` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `state` |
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

### 3C. Internal Subsystem Details

#### Subsystem `system_15` (7 blocks)

**1. `v` (`Inport`)**
 — Default parameters

**2. `t` (`Inport`)**

| Parameter | Value |
|---|---|
| `Port` | `2` |

**3. ` Demux ` (`Demux`)**

| Parameter | Value |
|---|---|
| `Outputs` | `1` |

**4. ` SFunction ` (`S-Function`)**

| Parameter | Value |
|---|---|
| `Tag` | `Stateflow S-Function 2` |
| `FunctionName` | `sf_sfun` |
| `PortCounts` | `[2 3]` |
| `SFunctionDeploymentMode` | `off` |
| `EnableBusSupport` | `off` |
| `SFcnIsStateOwnerBlock` | `off` |

**5. ` Terminator ` (`Terminator`)**
 — Default parameters

**6. `i` (`Outport`)**
 — Default parameters

**7. `st` (`Outport`)**

| Parameter | Value |
|---|---|
| `Port` | `2` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `GND [V]` ↔ `Supply [n]`, `VS_vb [n]`, `Solver [rconn:1]`, `Cbulk [n]`, `MCU [head]`
2. Connect `VS_vb [V]` ↔ `PS2S_vb [lconn:1]`
3. Connect `S2PS_vsup [rconn:1]` ↔ `Supply [vT]`
4. Connect `VS_vb [p]` ↔ `Cbulk [p]`, `Rmeter [n]`, `MCU [tail]`
5. Connect `Supply [p]` ↔ `Rmeter [p]`
6. Connect `S2PS_i [rconn:1]` ↔ `MCU [iT]`

### Signal (Simulink) Connections

1. Route `FW_vsup [out:1]` → `S2PS_vsup [in:1]`
2. Route `Clk [out:1]` → `ZOHt [in:1]`
3. Route `PS2S_vb [out:1]` → `log_vb [in:1]`, `ZOHv [in:1]`
4. Route `ZOHt [out:1]` → `Logic [in:2]`
5. Route `ZOHv [out:1]` → `Logic [in:1]`
6. Route `Logic [out:1]` → `S2PS_i [in:1]`, `log_iload [in:1]`
7. Route `Logic [out:2]` → `log_state [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q1_5_dmm_burden_bor.slx');
out = sim('q1_5_dmm_burden_bor');
```

![Waveform for q1_5_dmm_burden_bor](../../../../diagrams/waveforms/q1_5.png)
