# Q8.1 — q8_1_johnson_noise

- **Topic:** T8.1 Noise Types: Johnson, Shot, 1/f, Burst and Interference
- **Circuit / Question:** What is the Johnson noise of a 10 kΩ resistor at room temperature, how much do you see in a 10 kHz bandwidth, and how does it scale from 100 Ω to 1 MΩ?
- **Simulink Model File:** [`q8_1_johnson_noise.slx`](../../../../simulations/models/q8_1_johnson_noise.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch08.m`](../../../../simulations/make_waveforms_ch08.m) (`q1`)
- **Reference Waveform:** [`q8_1.png`](../../../../diagrams/waveforms/q8_1.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `2` |
| `MaxStep` | `1.25e-05` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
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
| `R1n` | `voltage_source` | `sample_time` | `5e-05 s` |
| `R1n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R1n` | `voltage_source` | `user_seed` | `11 1` |
| `R1n` | `voltage_source` | `auto_seed` | `3499211588 1` |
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
| `R2n` | `voltage_source` | `PSD` | `1.6465619974e-17 V^2/Hz` |
| `R2n` | `voltage_source` | `sample_time` | `5e-05 s` |
| `R2n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R2n` | `voltage_source` | `user_seed` | `12 1` |
| `R2n` | `voltage_source` | `auto_seed` | `3890346746 1` |
| `R2n` | `voltage_source` | `i` | `0 A` |
| `R2n` | `voltage_source` | `v` | `0 V` |
| `R3n` | `voltage_source` | `BlockRotation` | `270` |
| `R3n` | `voltage_source` | `BlockMirror` | `on` |
| `R3n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R3n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R3n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R3n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R3n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R3n` | `voltage_source` | `SchemaVersion` | `1` |
| `R3n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R3n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R3n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R3n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R3n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R3n` | `voltage_source` | `PSD` | `1.6465619974e-16 V^2/Hz` |
| `R3n` | `voltage_source` | `sample_time` | `5e-05 s` |
| `R3n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R3n` | `voltage_source` | `user_seed` | `13 1` |
| `R3n` | `voltage_source` | `auto_seed` | `545404223 1` |
| `R3n` | `voltage_source` | `i` | `0 A` |
| `R3n` | `voltage_source` | `v` | `0 V` |
| `R4n` | `voltage_source` | `BlockRotation` | `270` |
| `R4n` | `voltage_source` | `BlockMirror` | `on` |
| `R4n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R4n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R4n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R4n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R4n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R4n` | `voltage_source` | `SchemaVersion` | `1` |
| `R4n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R4n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R4n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R4n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R4n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R4n` | `voltage_source` | `PSD` | `1.6465619974e-15 V^2/Hz` |
| `R4n` | `voltage_source` | `sample_time` | `5e-05 s` |
| `R4n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R4n` | `voltage_source` | `user_seed` | `14 1` |
| `R4n` | `voltage_source` | `auto_seed` | `3922919431 1` |
| `R4n` | `voltage_source` | `i` | `0 A` |
| `R4n` | `voltage_source` | `v` | `0 V` |
| `R5n` | `voltage_source` | `BlockRotation` | `270` |
| `R5n` | `voltage_source` | `BlockMirror` | `on` |
| `R5n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R5n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R5n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R5n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R5n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R5n` | `voltage_source` | `SchemaVersion` | `1` |
| `R5n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R5n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R5n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R5n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R5n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R5n` | `voltage_source` | `PSD` | `1.6465619974e-14 V^2/Hz` |
| `R5n` | `voltage_source` | `sample_time` | `5e-05 s` |
| `R5n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R5n` | `voltage_source` | `user_seed` | `15 1` |
| `R5n` | `voltage_source` | `auto_seed` | `2715962282 1` |
| `R5n` | `voltage_source` | `i` | `0 A` |
| `R5n` | `voltage_source` | `v` | `0 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (27 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 2 | `PS2S_v1` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 3 | `PS2S_v2` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 4 | `PS2S_v3` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 5 | `PS2S_v4` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 6 | `PS2S_v5` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 7 | `R1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 8 | `R1n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 9 | `R2` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 10 | `R2n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 11 | `R3` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 12 | `R3n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 13 | `R4` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 14 | `R4n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 15 | `R5` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 16 | `R5n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 17 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 18 | `VS_v1` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 19 | `VS_v2` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 20 | `VS_v3` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 21 | `VS_v4` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 22 | `VS_v5` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 23 | `log_v1` | `ToWorkspace` | `ToWorkspace` | — |
| 24 | `log_v2` | `ToWorkspace` | `ToWorkspace` | — |
| 25 | `log_v3` | `ToWorkspace` | `ToWorkspace` | — |
| 26 | `log_v4` | `ToWorkspace` | `ToWorkspace` | — |
| 27 | `log_v5` | `ToWorkspace` | `ToWorkspace` | — |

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

#### 2. `PS2S_v1` — `PS-Simulink Converter`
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

#### 3. `PS2S_v2` — `PS-Simulink Converter`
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

#### 4. `PS2S_v3` — `PS-Simulink Converter`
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

#### 5. `PS2S_v4` — `PS-Simulink Converter`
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

#### 6. `PS2S_v5` — `PS-Simulink Converter`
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

#### 7. `R1` — `resistor`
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

#### 8. `R1n` — `voltage_source`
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
| `sample_time` | `5e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `11 1` |
| `auto_seed` | `3499211588 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 9. `R2` — `resistor`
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

#### 10. `R2n` — `voltage_source`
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
| `sample_time` | `5e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `12 1` |
| `auto_seed` | `3890346746 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 11. `R3` — `resistor`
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

#### 12. `R3n` — `voltage_source`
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
| `sample_time` | `5e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `13 1` |
| `auto_seed` | `545404223 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 13. `R4` — `resistor`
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

#### 14. `R4n` — `voltage_source`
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
| `sample_time` | `5e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `14 1` |
| `auto_seed` | `3922919431 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 15. `R5` — `resistor`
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

#### 16. `R5n` — `voltage_source`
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
| `PSD` | `1.6465619974e-14 V^2/Hz` |
| `sample_time` | `5e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `15 1` |
| `auto_seed` | `2715962282 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 17. `Solver` — `Solver Configuration`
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

#### 18. `VS_v1` — `voltage`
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

#### 19. `VS_v2` — `voltage`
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

#### 20. `VS_v3` — `voltage`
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

#### 21. `VS_v4` — `voltage`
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

#### 22. `VS_v5` — `voltage`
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

#### 23. `log_v1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 24. `log_v2` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v2` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 25. `log_v3` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v3` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 26. `log_v4` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v4` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 27. `log_v5` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v5` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `GND [V]` ↔ `Solver [rconn:1]`, `VS_v1 [n]`, `VS_v2 [n]`, `VS_v4 [n]`, `VS_v3 [n]`, `VS_v5 [n]`, `R2n [n]`, `R4n [n]`, `R1n [n]`, `R3n [n]`, `R5n [n]`
2. Connect `VS_v4 [V]` ↔ `PS2S_v4 [lconn:1]`
3. Connect `VS_v2 [V]` ↔ `PS2S_v2 [lconn:1]`
4. Connect `VS_v3 [V]` ↔ `PS2S_v3 [lconn:1]`
5. Connect `VS_v1 [V]` ↔ `PS2S_v1 [lconn:1]`
6. Connect `VS_v4 [p]` ↔ `R4 [p]`
7. Connect `VS_v5 [V]` ↔ `PS2S_v5 [lconn:1]`
8. Connect `VS_v2 [p]` ↔ `R2 [p]`
9. Connect `VS_v3 [p]` ↔ `R3 [p]`
10. Connect `VS_v1 [p]` ↔ `R1 [p]`
11. Connect `VS_v5 [p]` ↔ `R5 [p]`
12. Connect `R4 [n]` ↔ `R4n [p]`
13. Connect `R2 [n]` ↔ `R2n [p]`
14. Connect `R3 [n]` ↔ `R3n [p]`
15. Connect `R1 [n]` ↔ `R1n [p]`
16. Connect `R5 [n]` ↔ `R5n [p]`

### Signal (Simulink) Connections

1. Route `PS2S_v2 [out:1]` → `log_v2 [in:1]`
2. Route `PS2S_v3 [out:1]` → `log_v3 [in:1]`
3. Route `PS2S_v4 [out:1]` → `log_v4 [in:1]`
4. Route `PS2S_v5 [out:1]` → `log_v5 [in:1]`
5. Route `PS2S_v1 [out:1]` → `log_v1 [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q8_1_johnson_noise.slx');
out = sim('q8_1_johnson_noise');
```

![Waveform for q8_1_johnson_noise](../../../../diagrams/waveforms/q8_1.png)
