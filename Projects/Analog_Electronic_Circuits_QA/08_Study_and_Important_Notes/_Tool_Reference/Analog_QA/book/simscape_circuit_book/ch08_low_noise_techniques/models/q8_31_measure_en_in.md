# Q8.31 — q8_31_measure_en_in

- **Topic:** T8.7 Noise Measurement, Bandwidth Limiting, RMS Noise and the 1/f Corner
- **Circuit / Question:** How do you measure the input voltage noise e_n and current noise i_n of an amplifier on the bench without a calibrated noise source?
- **Simulink Model File:** [`q8_31_measure_en_in.slx`](../../../../simulations/models/q8_31_measure_en_in.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch08.m`](../../../../simulations/make_waveforms_ch08.m) (`q31`)
- **Reference Waveform:** [`q8_31.png`](../../../../diagrams/waveforms/q8_31.png)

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
| `E0` | `voltage_source` | `BlockRotation` | `270` |
| `E0` | `voltage_source` | `BlockMirror` | `on` |
| `E0` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `E0` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `E0` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `E0` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `E0` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `E0` | `voltage_source` | `SchemaVersion` | `1` |
| `E0` | `voltage_source` | `dc_voltage` | `0 V` |
| `E0` | `voltage_source` | `ac_voltage` | `0 V` |
| `E0` | `voltage_source` | `ac_shift` | `0 rad` |
| `E0` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `E0` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `E0` | `voltage_source` | `PSD` | `1.6e-17 V^2/Hz` |
| `E0` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E0` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E0` | `voltage_source` | `user_seed` | `2103 1` |
| `E0` | `voltage_source` | `auto_seed` | `545404223 1` |
| `E0` | `voltage_source` | `i` | `0 A` |
| `E0` | `voltage_source` | `v` | `0 V` |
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
| `E1` | `voltage_source` | `PSD` | `1.6e-17 V^2/Hz` |
| `E1` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E1` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E1` | `voltage_source` | `user_seed` | `2113 1` |
| `E1` | `voltage_source` | `auto_seed` | `418932850 1` |
| `E1` | `voltage_source` | `i` | `0 A` |
| `E1` | `voltage_source` | `v` | `0 V` |
| `I0` | `current_source` | `BlockRotation` | `270` |
| `I0` | `current_source` | `BlockMirror` | `on` |
| `I0` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I0` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I0` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I0` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I0` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I0` | `current_source` | `SchemaVersion` | `1` |
| `I0` | `current_source` | `dc_current` | `0 A` |
| `I0` | `current_source` | `ac_current` | `0 A` |
| `I0` | `current_source` | `ac_shift` | `0 rad` |
| `I0` | `current_source` | `ac_frequency` | `60 Hz` |
| `I0` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I0` | `current_source` | `PSD` | `2.5e-25 A^2/Hz` |
| `I0` | `current_source` | `sample_time` | `1e-05 s` |
| `I0` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I0` | `current_source` | `user_seed` | `2102 1` |
| `I0` | `current_source` | `auto_seed` | `3890346746 1` |
| `I0` | `current_source` | `i` | `0 A` |
| `I0` | `current_source` | `v` | `0 V` |
| `I1` | `current_source` | `BlockRotation` | `270` |
| `I1` | `current_source` | `BlockMirror` | `on` |
| `I1` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I1` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I1` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I1` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I1` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I1` | `current_source` | `SchemaVersion` | `1` |
| `I1` | `current_source` | `dc_current` | `0 A` |
| `I1` | `current_source` | `ac_current` | `0 A` |
| `I1` | `current_source` | `ac_shift` | `0 rad` |
| `I1` | `current_source` | `ac_frequency` | `60 Hz` |
| `I1` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I1` | `current_source` | `PSD` | `2.5e-25 A^2/Hz` |
| `I1` | `current_source` | `sample_time` | `1e-05 s` |
| `I1` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I1` | `current_source` | `user_seed` | `2112 1` |
| `I1` | `current_source` | `auto_seed` | `2715962282 1` |
| `I1` | `current_source` | `i` | `0 A` |
| `I1` | `current_source` | `v` | `0 V` |
| `R0n` | `voltage_source` | `BlockRotation` | `270` |
| `R0n` | `voltage_source` | `BlockMirror` | `on` |
| `R0n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R0n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R0n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R0n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R0n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R0n` | `voltage_source` | `SchemaVersion` | `1` |
| `R0n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R0n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R0n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R0n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R0n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R0n` | `voltage_source` | `PSD` | `1.6465619974e-23 V^2/Hz` |
| `R0n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R0n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R0n` | `voltage_source` | `user_seed` | `2101 1` |
| `R0n` | `voltage_source` | `auto_seed` | `3499211588 1` |
| `R0n` | `voltage_source` | `i` | `0 A` |
| `R0n` | `voltage_source` | `v` | `0 V` |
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
| `R1n` | `voltage_source` | `PSD` | `1.6465619974e-15 V^2/Hz` |
| `R1n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R1n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R1n` | `voltage_source` | `user_seed` | `2111 1` |
| `R1n` | `voltage_source` | `auto_seed` | `3922919431 1` |
| `R1n` | `voltage_source` | `i` | `0 A` |
| `R1n` | `voltage_source` | `v` | `0 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (16 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `E0` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 2 | `E1` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 3 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 4 | `I0` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 5 | `I1` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 6 | `PS2S_v0` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 7 | `PS2S_v1` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `R0` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 9 | `R0n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 10 | `R1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 11 | `R1n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 12 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 13 | `VS_v0` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 14 | `VS_v1` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 15 | `log_v0` | `ToWorkspace` | `ToWorkspace` | — |
| 16 | `log_v1` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `E0` — `voltage_source`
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
| `PSD` | `1.6e-17 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `2103 1` |
| `auto_seed` | `545404223 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 2. `E1` — `voltage_source`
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
| `PSD` | `1.6e-17 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `2113 1` |
| `auto_seed` | `418932850 1` |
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

#### 4. `I0` — `current_source`
- **Library Path:** `ee_lib/Sources/Current Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.sources.current_source` |
| `ComponentPath` | `ee.sources.current_source` |
| `ComponentVariants` | `["ee.sources.current_source"]` |
| `ComponentVariantNames` | `["current_source"]` |
| `SchemaVersion` | `1` |
| `dc_current` | `0 A` |
| `ac_current` | `0 A` |
| `ac_shift` | `0 rad` |
| `ac_frequency` | `60 Hz` |
| `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `PSD` | `2.5e-25 A^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `2102 1` |
| `auto_seed` | `3890346746 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 5. `I1` — `current_source`
- **Library Path:** `ee_lib/Sources/Current Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.sources.current_source` |
| `ComponentPath` | `ee.sources.current_source` |
| `ComponentVariants` | `["ee.sources.current_source"]` |
| `ComponentVariantNames` | `["current_source"]` |
| `SchemaVersion` | `1` |
| `dc_current` | `0 A` |
| `ac_current` | `0 A` |
| `ac_shift` | `0 rad` |
| `ac_frequency` | `60 Hz` |
| `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `PSD` | `2.5e-25 A^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `2112 1` |
| `auto_seed` | `2715962282 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 6. `PS2S_v0` — `PS-Simulink Converter`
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

#### 7. `PS2S_v1` — `PS-Simulink Converter`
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

#### 8. `R0` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `0.001 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 9. `R0n` — `voltage_source`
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
| `PSD` | `1.6465619974e-23 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `2101 1` |
| `auto_seed` | `3499211588 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 10. `R1` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `100000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 11. `R1n` — `voltage_source`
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
| `PSD` | `1.6465619974e-15 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `2111 1` |
| `auto_seed` | `3922919431 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 12. `Solver` — `Solver Configuration`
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

#### 13. `VS_v0` — `voltage`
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

#### 15. `log_v0` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v0` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 16. `log_v1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `I0 [p]` ↔ `R0 [p]`, `E0 [n]`
2. Connect `GND [V]` ↔ `Solver [rconn:1]`, `VS_v0 [n]`, `VS_v1 [n]`, `I1 [n]`, `I0 [n]`, `R1n [n]`, `R0n [n]`
3. Connect `VS_v0 [V]` ↔ `PS2S_v0 [lconn:1]`
4. Connect `R1 [n]` ↔ `R1n [p]`
5. Connect `I1 [p]` ↔ `R1 [p]`, `E1 [n]`
6. Connect `VS_v1 [V]` ↔ `PS2S_v1 [lconn:1]`
7. Connect `VS_v1 [p]` ↔ `E1 [p]`
8. Connect `VS_v0 [p]` ↔ `E0 [p]`
9. Connect `R0 [n]` ↔ `R0n [p]`

### Signal (Simulink) Connections

1. Route `PS2S_v1 [out:1]` → `log_v1 [in:1]`
2. Route `PS2S_v0 [out:1]` → `log_v0 [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q8_31_measure_en_in.slx');
out = sim('q8_31_measure_en_in');
```

![Waveform for q8_31_measure_en_in](../../../../diagrams/waveforms/q8_31.png)
