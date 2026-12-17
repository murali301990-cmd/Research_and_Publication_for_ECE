# Q8.21 — q8_21_noninv_noise

- **Topic:** T8.5 Noise in Op-Amp and Feedback Circuits; Choosing a Low-Noise Op-Amp
- **Circuit / Question:** A non-inverting ×101 stage (100 Ω / 10 kΩ) is driven from a 1 kΩ source using an op-amp with e_n = 3 nV/√Hz and i_n = 1 pA/√Hz. Build the input-referred noise budget and find which term to attack first.
- **Simulink Model File:** [`q8_21_noninv_noise.slx`](../../../../simulations/models/q8_21_noninv_noise.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch08.m`](../../../../simulations/make_waveforms_ch08.m) (`q21`)
- **Reference Waveform:** [`q8_21.png`](../../../../diagrams/waveforms/q8_21.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.5` |
| `MaxStep` | `2.5e-06` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `En1` | `voltage_source` | `BlockRotation` | `270` |
| `En1` | `voltage_source` | `BlockMirror` | `on` |
| `En1` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `En1` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `En1` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `En1` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `En1` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `En1` | `voltage_source` | `SchemaVersion` | `1` |
| `En1` | `voltage_source` | `dc_voltage` | `0 V` |
| `En1` | `voltage_source` | `ac_voltage` | `0 V` |
| `En1` | `voltage_source` | `ac_shift` | `0 rad` |
| `En1` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `En1` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `En1` | `voltage_source` | `PSD` | `9e-18 V^2/Hz` |
| `En1` | `voltage_source` | `sample_time` | `1e-05 s` |
| `En1` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `En1` | `voltage_source` | `user_seed` | `1001 1` |
| `En1` | `voltage_source` | `auto_seed` | `3499211588 1` |
| `En1` | `voltage_source` | `i` | `0 A` |
| `En1` | `voltage_source` | `v` | `0 V` |
| `Inn1` | `current_source` | `BlockRotation` | `270` |
| `Inn1` | `current_source` | `BlockMirror` | `on` |
| `Inn1` | `current_source` | `LibraryVersion` | `26002000.3` |
| `Inn1` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `Inn1` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `Inn1` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `Inn1` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `Inn1` | `current_source` | `SchemaVersion` | `1` |
| `Inn1` | `current_source` | `dc_current` | `0 A` |
| `Inn1` | `current_source` | `ac_current` | `0 A` |
| `Inn1` | `current_source` | `ac_shift` | `0 rad` |
| `Inn1` | `current_source` | `ac_frequency` | `60 Hz` |
| `Inn1` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Inn1` | `current_source` | `PSD` | `1e-24 A^2/Hz` |
| `Inn1` | `current_source` | `sample_time` | `1e-05 s` |
| `Inn1` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Inn1` | `current_source` | `user_seed` | `1003 1` |
| `Inn1` | `current_source` | `auto_seed` | `545404223 1` |
| `Inn1` | `current_source` | `i` | `0 A` |
| `Inn1` | `current_source` | `v` | `0 V` |
| `Inp1` | `current_source` | `BlockRotation` | `270` |
| `Inp1` | `current_source` | `BlockMirror` | `on` |
| `Inp1` | `current_source` | `LibraryVersion` | `26002000.3` |
| `Inp1` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `Inp1` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `Inp1` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `Inp1` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `Inp1` | `current_source` | `SchemaVersion` | `1` |
| `Inp1` | `current_source` | `dc_current` | `0 A` |
| `Inp1` | `current_source` | `ac_current` | `0 A` |
| `Inp1` | `current_source` | `ac_shift` | `0 rad` |
| `Inp1` | `current_source` | `ac_frequency` | `60 Hz` |
| `Inp1` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Inp1` | `current_source` | `PSD` | `1e-24 A^2/Hz` |
| `Inp1` | `current_source` | `sample_time` | `1e-05 s` |
| `Inp1` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Inp1` | `current_source` | `user_seed` | `1002 1` |
| `Inp1` | `current_source` | `auto_seed` | `3890346746 1` |
| `Inp1` | `current_source` | `i` | `0 A` |
| `Inp1` | `current_source` | `v` | `0 V` |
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
| `R1n` | `voltage_source` | `PSD` | `1.6465619974e-18 V^2/Hz` |
| `R1n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R1n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R1n` | `voltage_source` | `user_seed` | `1011 1` |
| `R1n` | `voltage_source` | `auto_seed` | `2715962282 1` |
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
| `R2n` | `voltage_source` | `PSD` | `1.6465619974e-16 V^2/Hz` |
| `R2n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R2n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R2n` | `voltage_source` | `user_seed` | `1012 1` |
| `R2n` | `voltage_source` | `auto_seed` | `418932850 1` |
| `R2n` | `voltage_source` | `i` | `0 A` |
| `R2n` | `voltage_source` | `v` | `0 V` |
| `Rsn` | `voltage_source` | `BlockRotation` | `270` |
| `Rsn` | `voltage_source` | `BlockMirror` | `on` |
| `Rsn` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Rsn` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Rsn` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Rsn` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Rsn` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Rsn` | `voltage_source` | `SchemaVersion` | `1` |
| `Rsn` | `voltage_source` | `dc_voltage` | `0 V` |
| `Rsn` | `voltage_source` | `ac_voltage` | `0 V` |
| `Rsn` | `voltage_source` | `ac_shift` | `0 rad` |
| `Rsn` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Rsn` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Rsn` | `voltage_source` | `PSD` | `1.6465619974e-17 V^2/Hz` |
| `Rsn` | `voltage_source` | `sample_time` | `1e-05 s` |
| `Rsn` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Rsn` | `voltage_source` | `user_seed` | `1010 1` |
| `Rsn` | `voltage_source` | `auto_seed` | `3922919431 1` |
| `Rsn` | `voltage_source` | `i` | `0 A` |
| `Rsn` | `voltage_source` | `v` | `0 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (15 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `En1` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 2 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 3 | `Inn1` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 4 | `Inp1` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 5 | `PS2S_vo` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 6 | `R1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 7 | `R1n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 8 | `R2` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 9 | `R2n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 10 | `Rs` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 11 | `Rsn` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 12 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 13 | `U1` | `bandlimited_opamp` | `ee_lib/Integrated Circuits/Band-Limited Op-Amp` | `p`, `n`, `out` |
| 14 | `VS_vo` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 15 | `log_vo` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `En1` — `voltage_source`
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
| `PSD` | `9e-18 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1001 1` |
| `auto_seed` | `3499211588 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 2. `GND` — `reference`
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

#### 3. `Inn1` — `current_source`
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
| `PSD` | `1e-24 A^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1003 1` |
| `auto_seed` | `545404223 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 4. `Inp1` — `current_source`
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
| `PSD` | `1e-24 A^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1002 1` |
| `auto_seed` | `3890346746 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 5. `PS2S_vo` — `PS-Simulink Converter`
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
| `R` | `100 Ohm` |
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
| `PSD` | `1.6465619974e-18 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1011 1` |
| `auto_seed` | `2715962282 1` |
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
| `R` | `10000 Ohm` |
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
| `PSD` | `1.6465619974e-16 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1012 1` |
| `auto_seed` | `418932850 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 10. `Rs` — `resistor`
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

#### 11. `Rsn` — `voltage_source`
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
| `PSD` | `1.6465619974e-17 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1010 1` |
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

#### 13. `U1` — `bandlimited_opamp`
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
| `f` | `100 Hz` |
| `V0` | `0 V` |

#### 14. `VS_vo` — `voltage`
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

#### 15. `log_vo` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vo` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `En1 [n]` ↔ `Rs [p]`
2. Connect `GND [V]` ↔ `Solver [rconn:1]`, `Inp1 [n]`, `Inn1 [n]`, `R1n [n]`, `VS_vo [n]`, `Rsn [n]`
3. Connect `R1 [n]` ↔ `R1n [p]`
4. Connect `Inp1 [p]` ↔ `En1 [p]`, `U1 [p]`
5. Connect `VS_vo [V]` ↔ `PS2S_vo [lconn:1]`
6. Connect `VS_vo [p]` ↔ `U1 [out]`, `R2n [n]`
7. Connect `R2 [n]` ↔ `R2n [p]`
8. Connect `Inn1 [p]` ↔ `U1 [n]`, `R1 [p]`, `R2 [p]`
9. Connect `Rs [n]` ↔ `Rsn [p]`

### Signal (Simulink) Connections

1. Route `PS2S_vo [out:1]` → `log_vo [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q8_21_noninv_noise.slx');
out = sim('q8_21_noninv_noise');
```

![Waveform for q8_21_noninv_noise](../../../../diagrams/waveforms/q8_21.png)
