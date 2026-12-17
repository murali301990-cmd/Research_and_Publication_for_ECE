# Q8.17 — q8_17_jfet_leakage_temp

- **Topic:** T8.4 Low-Noise Design with BJTs and JFETs; the BJT–FET Shootout
- **Circuit / Question:** A JFET-input amplifier reads a 10 GΩ sensor perfectly on the bench, but in the 85 °C environmental chamber the output shifts by 0.6 V and gets much noisier. What is happening?
- **Simulink Model File:** [`q8_17_jfet_leakage_temp.slx`](../../../../simulations/models/q8_17_jfet_leakage_temp.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch08.m`](../../../../simulations/make_waveforms_ch08.m) (`q17`)
- **Reference Waveform:** [`q8_17.png`](../../../../diagrams/waveforms/q8_17.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `40` |
| `MaxStep` | `0.00025` |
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
| `E1` | `voltage_source` | `PSD` | `2.5e-17 V^2/Hz` |
| `E1` | `voltage_source` | `sample_time` | `0.001 s` |
| `E1` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E1` | `voltage_source` | `user_seed` | `957 1` |
| `E1` | `voltage_source` | `auto_seed` | `1684602222 1` |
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
| `E2` | `voltage_source` | `PSD` | `2.5e-17 V^2/Hz` |
| `E2` | `voltage_source` | `sample_time` | `0.001 s` |
| `E2` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E2` | `voltage_source` | `user_seed` | `962 1` |
| `E2` | `voltage_source` | `auto_seed` | `3032444857 1` |
| `E2` | `voltage_source` | `i` | `0 A` |
| `E2` | `voltage_source` | `v` | `0 V` |
| `I1` | `current_source` | `BlockRotation` | `270` |
| `I1` | `current_source` | `BlockMirror` | `on` |
| `I1` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I1` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I1` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I1` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I1` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I1` | `current_source` | `SchemaVersion` | `1` |
| `I1` | `current_source` | `dc_current` | `1e-12 A` |
| `I1` | `current_source` | `ac_current` | `0 A` |
| `I1` | `current_source` | `ac_shift` | `0 rad` |
| `I1` | `current_source` | `ac_frequency` | `60 Hz` |
| `I1` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I1` | `current_source` | `PSD` | `3.204354e-31 A^2/Hz` |
| `I1` | `current_source` | `sample_time` | `0.001 s` |
| `I1` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I1` | `current_source` | `user_seed` | `956 1` |
| `I1` | `current_source` | `auto_seed` | `3191729647 1` |
| `I1` | `current_source` | `i` | `0 A` |
| `I1` | `current_source` | `v` | `0 V` |
| `I2` | `current_source` | `BlockRotation` | `270` |
| `I2` | `current_source` | `BlockMirror` | `on` |
| `I2` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I2` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I2` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I2` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I2` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I2` | `current_source` | `SchemaVersion` | `1` |
| `I2` | `current_source` | `dc_current` | `6.4e-11 A` |
| `I2` | `current_source` | `ac_current` | `0 A` |
| `I2` | `current_source` | `ac_shift` | `0 rad` |
| `I2` | `current_source` | `ac_frequency` | `60 Hz` |
| `I2` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I2` | `current_source` | `PSD` | `2.05078656e-29 A^2/Hz` |
| `I2` | `current_source` | `sample_time` | `0.001 s` |
| `I2` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I2` | `current_source` | `user_seed` | `961 1` |
| `I2` | `current_source` | `auto_seed` | `735241226 1` |
| `I2` | `current_source` | `i` | `0 A` |
| `I2` | `current_source` | `v` | `0 V` |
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
| `R1n` | `voltage_source` | `PSD` | `1.6465619974e-10 V^2/Hz` |
| `R1n` | `voltage_source` | `sample_time` | `0.001 s` |
| `R1n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R1n` | `voltage_source` | `user_seed` | `955 1` |
| `R1n` | `voltage_source` | `auto_seed` | `3254469079 1` |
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
| `R2n` | `voltage_source` | `PSD` | `1.9779177574e-10 V^2/Hz` |
| `R2n` | `voltage_source` | `sample_time` | `0.001 s` |
| `R2n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R2n` | `voltage_source` | `user_seed` | `960 1` |
| `R2n` | `voltage_source` | `auto_seed` | `2815256101 1` |
| `R2n` | `voltage_source` | `i` | `0 A` |
| `R2n` | `voltage_source` | `v` | `0 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (16 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `E1` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 2 | `E2` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 3 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 4 | `I1` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 5 | `I2` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 6 | `PS2S_v1` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 7 | `PS2S_v2` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `R1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 9 | `R1n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 10 | `R2` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 11 | `R2n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 12 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 13 | `VS_v1` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 14 | `VS_v2` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 15 | `log_v1` | `ToWorkspace` | `ToWorkspace` | — |
| 16 | `log_v2` | `ToWorkspace` | `ToWorkspace` | — |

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
| `PSD` | `2.5e-17 V^2/Hz` |
| `sample_time` | `0.001 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `957 1` |
| `auto_seed` | `1684602222 1` |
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
| `PSD` | `2.5e-17 V^2/Hz` |
| `sample_time` | `0.001 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `962 1` |
| `auto_seed` | `3032444857 1` |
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

#### 4. `I1` — `current_source`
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
| `dc_current` | `1e-12 A` |
| `ac_current` | `0 A` |
| `ac_shift` | `0 rad` |
| `ac_frequency` | `60 Hz` |
| `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `PSD` | `3.204354e-31 A^2/Hz` |
| `sample_time` | `0.001 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `956 1` |
| `auto_seed` | `3191729647 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 5. `I2` — `current_source`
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
| `dc_current` | `6.4e-11 A` |
| `ac_current` | `0 A` |
| `ac_shift` | `0 rad` |
| `ac_frequency` | `60 Hz` |
| `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `PSD` | `2.05078656e-29 A^2/Hz` |
| `sample_time` | `0.001 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `961 1` |
| `auto_seed` | `735241226 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 6. `PS2S_v1` — `PS-Simulink Converter`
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

#### 7. `PS2S_v2` — `PS-Simulink Converter`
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

#### 8. `R1` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `10000000000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 9. `R1n` — `voltage_source`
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
| `PSD` | `1.6465619974e-10 V^2/Hz` |
| `sample_time` | `0.001 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `955 1` |
| `auto_seed` | `3254469079 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 10. `R2` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `10000000000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 11. `R2n` — `voltage_source`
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
| `PSD` | `1.9779177574e-10 V^2/Hz` |
| `sample_time` | `0.001 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `960 1` |
| `auto_seed` | `2815256101 1` |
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

#### 13. `VS_v1` — `voltage`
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

#### 14. `VS_v2` — `voltage`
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

#### 15. `log_v1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 16. `log_v2` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v2` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `I1 [p]` ↔ `R1 [p]`, `E1 [n]`
2. Connect `GND [V]` ↔ `I1 [n]`, `I2 [n]`, `Solver [rconn:1]`, `VS_v2 [n]`, `VS_v1 [n]`, `R1n [n]`, `R2n [n]`
3. Connect `R2 [n]` ↔ `R2n [p]`
4. Connect `VS_v2 [V]` ↔ `PS2S_v2 [lconn:1]`
5. Connect `VS_v1 [V]` ↔ `PS2S_v1 [lconn:1]`
6. Connect `I2 [p]` ↔ `R2 [p]`, `E2 [n]`
7. Connect `VS_v2 [p]` ↔ `E2 [p]`
8. Connect `VS_v1 [p]` ↔ `E1 [p]`
9. Connect `R1 [n]` ↔ `R1n [p]`

### Signal (Simulink) Connections

1. Route `PS2S_v2 [out:1]` → `log_v2 [in:1]`
2. Route `PS2S_v1 [out:1]` → `log_v1 [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q8_17_jfet_leakage_temp.slx');
out = sim('q8_17_jfet_leakage_temp');
```

![Waveform for q8_17_jfet_leakage_temp](../../../../diagrams/waveforms/q8_17.png)
