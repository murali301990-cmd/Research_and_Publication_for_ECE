# Q8.32 — q8_32_noise_bandwidth

- **Topic:** T8.7 Noise Measurement, Bandwidth Limiting, RMS Noise and the 1/f Corner
- **Circuit / Question:** 100 nV/√Hz white noise passes through a 1 kHz low-pass. Is the output noise bandwidth 1 kHz? Compare a single RC with a second-order Butterworth.
- **Simulink Model File:** [`q8_32_noise_bandwidth.slx`](../../../../simulations/models/q8_32_noise_bandwidth.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch08.m`](../../../../simulations/make_waveforms_ch08.m) (`q32`)
- **Reference Waveform:** [`q8_32.png`](../../../../diagrams/waveforms/q8_32.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `4` |
| `MaxStep` | `5e-06` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `V1` | `voltage_source` | `BlockRotation` | `270` |
| `V1` | `voltage_source` | `BlockMirror` | `on` |
| `V1` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `V1` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `V1` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `V1` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `V1` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `V1` | `voltage_source` | `SchemaVersion` | `1` |
| `V1` | `voltage_source` | `dc_voltage` | `0 V` |
| `V1` | `voltage_source` | `ac_voltage` | `0 V` |
| `V1` | `voltage_source` | `ac_shift` | `0 rad` |
| `V1` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `V1` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `V1` | `voltage_source` | `PSD` | `1e-14 V^2/Hz` |
| `V1` | `voltage_source` | `sample_time` | `1e-05 s` |
| `V1` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `V1` | `voltage_source` | `user_seed` | `2201 1` |
| `V1` | `voltage_source` | `auto_seed` | `1196140742 1` |
| `V1` | `voltage_source` | `i` | `0 A` |
| `V1` | `voltage_source` | `v` | `0 V` |
| `V2` | `voltage_source` | `BlockRotation` | `270` |
| `V2` | `voltage_source` | `BlockMirror` | `on` |
| `V2` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `V2` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `V2` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `V2` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `V2` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `V2` | `voltage_source` | `SchemaVersion` | `1` |
| `V2` | `voltage_source` | `dc_voltage` | `0 V` |
| `V2` | `voltage_source` | `ac_voltage` | `0 V` |
| `V2` | `voltage_source` | `ac_shift` | `0 rad` |
| `V2` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `V2` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `V2` | `voltage_source` | `PSD` | `1e-14 V^2/Hz` |
| `V2` | `voltage_source` | `sample_time` | `1e-05 s` |
| `V2` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `V2` | `voltage_source` | `user_seed` | `2202 1` |
| `V2` | `voltage_source` | `auto_seed` | `2348838240 1` |
| `V2` | `voltage_source` | `i` | `0 A` |
| `V2` | `voltage_source` | `v` | `0 V` |
| `V3` | `voltage_source` | `BlockRotation` | `270` |
| `V3` | `voltage_source` | `BlockMirror` | `on` |
| `V3` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `V3` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `V3` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `V3` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `V3` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `V3` | `voltage_source` | `SchemaVersion` | `1` |
| `V3` | `voltage_source` | `dc_voltage` | `0 V` |
| `V3` | `voltage_source` | `ac_voltage` | `0 V` |
| `V3` | `voltage_source` | `ac_shift` | `0 rad` |
| `V3` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `V3` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `V3` | `voltage_source` | `PSD` | `1e-14 V^2/Hz` |
| `V3` | `voltage_source` | `sample_time` | `1e-05 s` |
| `V3` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `V3` | `voltage_source` | `user_seed` | `2203 1` |
| `V3` | `voltage_source` | `auto_seed` | `4112460543 1` |
| `V3` | `voltage_source` | `i` | `0 A` |
| `V3` | `voltage_source` | `v` | `0 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (19 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `C2` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `C3` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 4 | `L3` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 5 | `PS2S_v1` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 6 | `PS2S_v2` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 7 | `PS2S_v3` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `R2` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 9 | `R3` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 10 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 11 | `V1` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 12 | `V2` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 13 | `V3` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 14 | `VS_v1` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 15 | `VS_v2` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 16 | `VS_v3` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 17 | `log_v1` | `ToWorkspace` | `ToWorkspace` | — |
| 18 | `log_v2` | `ToWorkspace` | `ToWorkspace` | — |
| 19 | `log_v3` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `C2` — `capacitor`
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
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 2. `C3` — `capacitor`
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
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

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

#### 4. `L3` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `0.253302959106 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 5. `PS2S_v1` — `PS-Simulink Converter`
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

#### 6. `PS2S_v2` — `PS-Simulink Converter`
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

#### 7. `PS2S_v3` — `PS-Simulink Converter`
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
| `R` | `1591.5494 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 9. `R3` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `2250.7908 Ohm` |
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

#### 11. `V1` — `voltage_source`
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
| `PSD` | `1e-14 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `2201 1` |
| `auto_seed` | `1196140742 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 12. `V2` — `voltage_source`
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
| `PSD` | `1e-14 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `2202 1` |
| `auto_seed` | `2348838240 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 13. `V3` — `voltage_source`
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
| `PSD` | `1e-14 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `2203 1` |
| `auto_seed` | `4112460543 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 14. `VS_v1` — `voltage`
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

#### 15. `VS_v2` — `voltage`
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

#### 16. `VS_v3` — `voltage`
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

#### 17. `log_v1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 18. `log_v2` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v2` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 19. `log_v3` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v3` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `V2 [p]` ↔ `R2 [p]`
2. Connect `GND [V]` ↔ `Solver [rconn:1]`, `VS_v2 [n]`, `VS_v3 [n]`, `V2 [n]`, `VS_v1 [n]`, `V1 [n]`, `C2 [n]`, `C3 [n]`, `V3 [n]`
3. Connect `VS_v1 [p]` ↔ `V1 [p]`
4. Connect `VS_v2 [V]` ↔ `PS2S_v2 [lconn:1]`
5. Connect `VS_v3 [V]` ↔ `PS2S_v3 [lconn:1]`
6. Connect `VS_v1 [V]` ↔ `PS2S_v1 [lconn:1]`
7. Connect `VS_v2 [p]` ↔ `R2 [n]`, `C2 [p]`
8. Connect `VS_v3 [p]` ↔ `C3 [p]`, `L3 [n]`
9. Connect `V3 [p]` ↔ `R3 [p]`
10. Connect `R3 [n]` ↔ `L3 [p]`

### Signal (Simulink) Connections

1. Route `PS2S_v2 [out:1]` → `log_v2 [in:1]`
2. Route `PS2S_v3 [out:1]` → `log_v3 [in:1]`
3. Route `PS2S_v1 [out:1]` → `log_v1 [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q8_32_noise_bandwidth.slx');
out = sim('q8_32_noise_bandwidth');
```

![Waveform for q8_32_noise_bandwidth](../../../../diagrams/waveforms/q8_32.png)
