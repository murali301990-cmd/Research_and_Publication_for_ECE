# Q8.8 — q8_8_friis_lna_pad

- **Topic:** T8.2 SNR, Noise Figure and Noise Temperature
- **Circuit / Question:** A receiver has a 1 dB noise-figure, 20 dB LNA and 6 dB of cable or filter loss somewhere in the 50 Ω chain. Does it matter whether the loss is before or after the LNA?
- **Simulink Model File:** [`q8_8_friis_lna_pad.slx`](../../../../simulations/models/q8_8_friis_lna_pad.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch08.m`](../../../../simulations/make_waveforms_ch08.m) (`q8`)
- **Reference Waveform:** [`q8_8.png`](../../../../diagrams/waveforms/q8_8.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.2` |
| `MaxStep` | `1.25e-06` |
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
| `En1` | `voltage_source` | `PSD` | `0 V^2/Hz` |
| `En1` | `voltage_source` | `sample_time` | `5e-06 s` |
| `En1` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `En1` | `voltage_source` | `user_seed` | `441 1` |
| `En1` | `voltage_source` | `auto_seed` | `3032444857 1` |
| `En1` | `voltage_source` | `i` | `0 A` |
| `En1` | `voltage_source` | `v` | `0 V` |
| `Pa2n` | `voltage_source` | `BlockRotation` | `270` |
| `Pa2n` | `voltage_source` | `BlockMirror` | `on` |
| `Pa2n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Pa2n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Pa2n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Pa2n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Pa2n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Pa2n` | `voltage_source` | `SchemaVersion` | `1` |
| `Pa2n` | `voltage_source` | `dc_voltage` | `0 V` |
| `Pa2n` | `voltage_source` | `ac_voltage` | `0 V` |
| `Pa2n` | `voltage_source` | `ac_shift` | `0 rad` |
| `Pa2n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Pa2n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Pa2n` | `voltage_source` | `PSD` | `0 V^2/Hz` |
| `Pa2n` | `voltage_source` | `sample_time` | `5e-06 s` |
| `Pa2n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Pa2n` | `voltage_source` | `user_seed` | `412 1` |
| `Pa2n` | `voltage_source` | `auto_seed` | `136721035 1` |
| `Pa2n` | `voltage_source` | `i` | `0 A` |
| `Pa2n` | `voltage_source` | `v` | `0 V` |
| `Pb2n` | `voltage_source` | `BlockRotation` | `270` |
| `Pb2n` | `voltage_source` | `BlockMirror` | `on` |
| `Pb2n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Pb2n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Pb2n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Pb2n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Pb2n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Pb2n` | `voltage_source` | `SchemaVersion` | `1` |
| `Pb2n` | `voltage_source` | `dc_voltage` | `0 V` |
| `Pb2n` | `voltage_source` | `ac_voltage` | `0 V` |
| `Pb2n` | `voltage_source` | `ac_shift` | `0 rad` |
| `Pb2n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Pb2n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Pb2n` | `voltage_source` | `PSD` | `0 V^2/Hz` |
| `Pb2n` | `voltage_source` | `sample_time` | `5e-06 s` |
| `Pb2n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Pb2n` | `voltage_source` | `user_seed` | `432 1` |
| `Pb2n` | `voltage_source` | `auto_seed` | `198304613 1` |
| `Pb2n` | `voltage_source` | `i` | `0 A` |
| `Pb2n` | `voltage_source` | `v` | `0 V` |
| `Ps2n` | `voltage_source` | `BlockRotation` | `270` |
| `Ps2n` | `voltage_source` | `BlockMirror` | `on` |
| `Ps2n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Ps2n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Ps2n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Ps2n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Ps2n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Ps2n` | `voltage_source` | `SchemaVersion` | `1` |
| `Ps2n` | `voltage_source` | `dc_voltage` | `0 V` |
| `Ps2n` | `voltage_source` | `ac_voltage` | `0 V` |
| `Ps2n` | `voltage_source` | `ac_shift` | `0 rad` |
| `Ps2n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Ps2n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Ps2n` | `voltage_source` | `PSD` | `0 V^2/Hz` |
| `Ps2n` | `voltage_source` | `sample_time` | `5e-06 s` |
| `Ps2n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Ps2n` | `voltage_source` | `user_seed` | `422 1` |
| `Ps2n` | `voltage_source` | `auto_seed` | `1189375164 1` |
| `Ps2n` | `voltage_source` | `i` | `0 A` |
| `Ps2n` | `voltage_source` | `v` | `0 V` |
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
| `Rsn` | `voltage_source` | `PSD` | `8.232809987e-19 V^2/Hz` |
| `Rsn` | `voltage_source` | `sample_time` | `5e-06 s` |
| `Rsn` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Rsn` | `voltage_source` | `user_seed` | `401 1` |
| `Rsn` | `voltage_source` | `auto_seed` | `735241226 1` |
| `Rsn` | `voltage_source` | `i` | `0 A` |
| `Rsn` | `voltage_source` | `v` | `0 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (20 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `En1` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 2 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 3 | `PS2S_vo` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 4 | `Pa2` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 5 | `Pa2n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 6 | `Pb2` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 7 | `Pb2n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 8 | `Ps2` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 9 | `Ps2n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 10 | `RL` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 11 | `Rf1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 12 | `Rg1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 13 | `Ro1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 14 | `Rs` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 15 | `Rsn` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 16 | `Rt1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 17 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 18 | `U1` | `bandlimited_opamp` | `ee_lib/Integrated Circuits/Band-Limited Op-Amp` | `p`, `n`, `out` |
| 19 | `VS_vo` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 20 | `log_vo` | `ToWorkspace` | `ToWorkspace` | — |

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
| `PSD` | `0 V^2/Hz` |
| `sample_time` | `5e-06 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `441 1` |
| `auto_seed` | `3032444857 1` |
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

#### 3. `PS2S_vo` — `PS-Simulink Converter`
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

#### 4. `Pa2` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `150.48 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 5. `Pa2n` — `voltage_source`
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
| `PSD` | `0 V^2/Hz` |
| `sample_time` | `5e-06 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `412 1` |
| `auto_seed` | `136721035 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 6. `Pb2` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `150.48 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 7. `Pb2n` — `voltage_source`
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
| `PSD` | `0 V^2/Hz` |
| `sample_time` | `5e-06 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `432 1` |
| `auto_seed` | `198304613 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 8. `Ps2` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `37.35 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 9. `Ps2n` — `voltage_source`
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
| `PSD` | `0 V^2/Hz` |
| `sample_time` | `5e-06 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `422 1` |
| `auto_seed` | `1189375164 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 10. `RL` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `50 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 11. `Rf1` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1900 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 12. `Rg1` — `resistor`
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

#### 13. `Ro1` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `50 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 14. `Rs` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `50 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 15. `Rsn` — `voltage_source`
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
| `PSD` | `8.232809987e-19 V^2/Hz` |
| `sample_time` | `5e-06 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `401 1` |
| `auto_seed` | `735241226 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 16. `Rt1` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `50 Ohm` |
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

#### 18. `U1` — `bandlimited_opamp`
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
| `f` | `10000 Hz` |
| `V0` | `0 V` |

#### 19. `VS_vo` — `voltage`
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

#### 20. `log_vo` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vo` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `En1 [n]` ↔ `Rs [p]`, `Rt1 [p]`
2. Connect `Rf1 [p]` ↔ `U1 [n]`, `Rg1 [p]`
3. Connect `En1 [p]` ↔ `U1 [p]`
4. Connect `GND [V]` ↔ `Solver [rconn:1]`, `Rsn [n]`, `Rt1 [n]`, `VS_vo [n]`, `Rg1 [n]`, `Pa2n [n]`, `RL [n]`, `Pb2n [n]`
5. Connect `Ro1 [n]` ↔ `Pa2 [p]`, `Ps2 [p]`
6. Connect `Rf1 [n]` ↔ `Ro1 [p]`, `U1 [out]`
7. Connect `Rs [n]` ↔ `Rsn [p]`
8. Connect `VS_vo [V]` ↔ `PS2S_vo [lconn:1]`
9. Connect `Pa2 [n]` ↔ `Pa2n [p]`
10. Connect `Ps2 [n]` ↔ `Ps2n [p]`
11. Connect `VS_vo [p]` ↔ `Pb2 [p]`, `Ps2n [n]`, `RL [p]`
12. Connect `Pb2 [n]` ↔ `Pb2n [p]`

### Signal (Simulink) Connections

1. Route `PS2S_vo [out:1]` → `log_vo [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q8_8_friis_lna_pad.slx');
out = sim('q8_8_friis_lna_pad');
```

![Waveform for q8_8_friis_lna_pad](../../../../diagrams/waveforms/q8_8.png)
