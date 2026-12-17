# Q8.9 — q8_9_y_factor

- **Topic:** T8.2 SNR, Noise Figure and Noise Temperature
- **Circuit / Question:** How do you measure the noise temperature of a very quiet amplifier without trusting any calibrated noise source? Explain the Y-factor method with a hot and a cold source resistor.
- **Simulink Model File:** [`q8_9_y_factor.slx`](../../../../simulations/models/q8_9_y_factor.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch08.m`](../../../../simulations/make_waveforms_ch08.m) (`q9`)
- **Reference Waveform:** [`q8_9.png`](../../../../diagrams/waveforms/q8_9.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `1` |
| `MaxStep` | `2.5e-06` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `E1` | `voltage_source` | `BlockRotation` | `270` |
| `E1` | `voltage_source` | `BlockMirror` | `on` |
| `E1` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `E1` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `E1` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `E1` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `E1` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `E1` | `voltage_source` | `SchemaVersion` | `1` |
| `E1` | `voltage_source` | `dc_voltage` | `0 V` |
| `E1` | `voltage_source` | `ac_voltage` | `0 V` |
| `E1` | `voltage_source` | `ac_shift` | `0 rad` |
| `E1` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `E1` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `E1` | `voltage_source` | `PSD` | `1e-18 V^2/Hz` |
| `E1` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E1` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E1` | `voltage_source` | `user_seed` | `511 1` |
| `E1` | `voltage_source` | `auto_seed` | `153380492 1` |
| `E1` | `voltage_source` | `i` | `0 A` |
| `E1` | `voltage_source` | `v` | `0 V` |
| `E2` | `voltage_source` | `BlockRotation` | `270` |
| `E2` | `voltage_source` | `BlockMirror` | `on` |
| `E2` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `E2` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `E2` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `E2` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `E2` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `E2` | `voltage_source` | `SchemaVersion` | `1` |
| `E2` | `voltage_source` | `dc_voltage` | `0 V` |
| `E2` | `voltage_source` | `ac_voltage` | `0 V` |
| `E2` | `voltage_source` | `ac_shift` | `0 rad` |
| `E2` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `E2` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `E2` | `voltage_source` | `PSD` | `1e-18 V^2/Hz` |
| `E2` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E2` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E2` | `voltage_source` | `user_seed` | `512 1` |
| `E2` | `voltage_source` | `auto_seed` | `4011470453 1` |
| `E2` | `voltage_source` | `i` | `0 A` |
| `E2` | `voltage_source` | `v` | `0 V` |
| `R1n` | `voltage_source` | `BlockRotation` | `270` |
| `R1n` | `voltage_source` | `BlockMirror` | `on` |
| `R1n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R1n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R1n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R1n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R1n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R1n` | `voltage_source` | `SchemaVersion` | `1` |
| `R1n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R1n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R1n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R1n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R1n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R1n` | `voltage_source` | `PSD` | `1.6355168054e-17 V^2/Hz` |
| `R1n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R1n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R1n` | `voltage_source` | `user_seed` | `501 1` |
| `R1n` | `voltage_source` | `auto_seed` | `2816384857 1` |
| `R1n` | `voltage_source` | `i` | `0 A` |
| `R1n` | `voltage_source` | `v` | `0 V` |
| `R2n` | `voltage_source` | `BlockRotation` | `270` |
| `R2n` | `voltage_source` | `BlockMirror` | `on` |
| `R2n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R2n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R2n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R2n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R2n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R2n` | `voltage_source` | `SchemaVersion` | `1` |
| `R2n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R2n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R2n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R2n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R2n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R2n` | `voltage_source` | `PSD` | `4.260682814e-18 V^2/Hz` |
| `R2n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R2n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R2n` | `voltage_source` | `user_seed` | `502 1` |
| `R2n` | `voltage_source` | `auto_seed` | `3646982598 1` |
| `R2n` | `voltage_source` | `i` | `0 A` |
| `R2n` | `voltage_source` | `v` | `0 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (14 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `E1` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 2 | `E2` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 3 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 4 | `PS2S_v1` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 5 | `PS2S_v2` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 6 | `R1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 7 | `R1n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 8 | `R2` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 9 | `R2n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 10 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 11 | `VS_v1` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 12 | `VS_v2` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 13 | `log_v1` | `ToWorkspace` | `ToWorkspace` | — |
| 14 | `log_v2` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `E1` — `voltage_source`
- **Library Path:** `ee_lib/Sources/Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.sources.voltage_source` |
| `ComponentPath` | `ee.sources.voltage_source` |
| `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `ComponentVariantNames` | `["voltage_source"]` |
| `SchemaVersion` | `1` |
| `dc_voltage` | `0 V` |
| `ac_voltage` | `0 V` |
| `ac_shift` | `0 rad` |
| `ac_frequency` | `60 Hz` |
| `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `PSD` | `1e-18 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `511 1` |
| `auto_seed` | `153380492 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 2. `E2` — `voltage_source`
- **Library Path:** `ee_lib/Sources/Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.sources.voltage_source` |
| `ComponentPath` | `ee.sources.voltage_source` |
| `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `ComponentVariantNames` | `["voltage_source"]` |
| `SchemaVersion` | `1` |
| `dc_voltage` | `0 V` |
| `ac_voltage` | `0 V` |
| `ac_shift` | `0 rad` |
| `ac_frequency` | `60 Hz` |
| `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `PSD` | `1e-18 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `512 1` |
| `auto_seed` | `4011470453 1` |
| `i` | `0 A` |
| `v` | `0 V` |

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

#### 4. `PS2S_v1` — `PS-Simulink Converter`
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

#### 5. `PS2S_v2` — `PS-Simulink Converter`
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

#### 6. `R1` — `resistor`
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

#### 7. `R1n` — `voltage_source`
- **Library Path:** `ee_lib/Sources/Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.sources.voltage_source` |
| `ComponentPath` | `ee.sources.voltage_source` |
| `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `ComponentVariantNames` | `["voltage_source"]` |
| `SchemaVersion` | `1` |
| `dc_voltage` | `0 V` |
| `ac_voltage` | `0 V` |
| `ac_shift` | `0 rad` |
| `ac_frequency` | `60 Hz` |
| `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `PSD` | `1.6355168054e-17 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `501 1` |
| `auto_seed` | `2816384857 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 8. `R2` — `resistor`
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

#### 9. `R2n` — `voltage_source`
- **Library Path:** `ee_lib/Sources/Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.sources.voltage_source` |
| `ComponentPath` | `ee.sources.voltage_source` |
| `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `ComponentVariantNames` | `["voltage_source"]` |
| `SchemaVersion` | `1` |
| `dc_voltage` | `0 V` |
| `ac_voltage` | `0 V` |
| `ac_shift` | `0 rad` |
| `ac_frequency` | `60 Hz` |
| `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `PSD` | `4.260682814e-18 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `502 1` |
| `auto_seed` | `3646982598 1` |
| `i` | `0 A` |
| `v` | `0 V` |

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

#### 11. `VS_v1` — `voltage`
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

#### 12. `VS_v2` — `voltage`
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

#### 13. `log_v1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 14. `log_v2` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v2` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `VS_v1 [p]` ↔ `E1 [p]`
2. Connect `GND [V]` ↔ `VS_v1 [n]`, `Solver [rconn:1]`, `R1n [n]`, `VS_v2 [n]`, `R2n [n]`
3. Connect `E1 [n]` ↔ `R1 [p]`
4. Connect `VS_v1 [V]` ↔ `PS2S_v1 [lconn:1]`
5. Connect `E2 [n]` ↔ `R2 [p]`
6. Connect `VS_v2 [V]` ↔ `PS2S_v2 [lconn:1]`
7. Connect `VS_v2 [p]` ↔ `E2 [p]`
8. Connect `R1 [n]` ↔ `R1n [p]`
9. Connect `R2 [n]` ↔ `R2n [p]`

### Signal (Simulink) Connections

1. Route `PS2S_v1 [out:1]` → `log_v1 [in:1]`
2. Route `PS2S_v2 [out:1]` → `log_v2 [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q8_9_y_factor.slx');
out = sim('q8_9_y_factor');
```

![Waveform for q8_9_y_factor](../../../../diagrams/waveforms/q8_9.png)
