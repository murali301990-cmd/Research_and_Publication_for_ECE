# Q8.10 — q8_10_shunt_noise

- **Topic:** T8.2 SNR, Noise Figure and Noise Temperature
- **Circuit / Question:** A 1 A load is measured with a 10 mΩ shunt and a ×50 amplifier with 50 nV/√Hz input noise. What is the noise figure, and what current resolution do you actually get in a 10 kHz bandwidth?
- **Simulink Model File:** [`q8_10_shunt_noise.slx`](../../../../simulations/models/q8_10_shunt_noise.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch08.m`](../../../../simulations/make_waveforms_ch08.m) (`q10`)
- **Reference Waveform:** [`q8_10.png`](../../../../diagrams/waveforms/q8_10.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `1` |
| `MaxStep` | `1.25e-05` |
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
| `E0` | `voltage_source` | `PSD` | `1e-30 V^2/Hz` |
| `E0` | `voltage_source` | `sample_time` | `5e-05 s` |
| `E0` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E0` | `voltage_source` | `user_seed` | `620 1` |
| `E0` | `voltage_source` | `auto_seed` | `3191729647 1` |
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
| `E1` | `voltage_source` | `PSD` | `2.5e-15 V^2/Hz` |
| `E1` | `voltage_source` | `sample_time` | `5e-05 s` |
| `E1` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E1` | `voltage_source` | `user_seed` | `621 1` |
| `E1` | `voltage_source` | `auto_seed` | `735241226 1` |
| `E1` | `voltage_source` | `i` | `0 A` |
| `E1` | `voltage_source` | `v` | `0 V` |
| `Id0` | `current_source` | `BlockRotation` | `270` |
| `Id0` | `current_source` | `BlockMirror` | `on` |
| `Id0` | `current_source` | `LibraryVersion` | `26002000.3` |
| `Id0` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `Id0` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `Id0` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `Id0` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `Id0` | `current_source` | `SchemaVersion` | `1` |
| `Id0` | `current_source` | `dc_current` | `1 A` |
| `Id0` | `current_source` | `ac_current` | `0 A` |
| `Id0` | `current_source` | `ac_shift` | `0 rad` |
| `Id0` | `current_source` | `ac_frequency` | `60 Hz` |
| `Id0` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Id0` | `current_source` | `PSD` | `1e-30 A^2/Hz` |
| `Id0` | `current_source` | `sample_time` | `5e-05 s` |
| `Id0` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Id0` | `current_source` | `user_seed` | `600 1` |
| `Id0` | `current_source` | `auto_seed` | `2915145293 1` |
| `Id0` | `current_source` | `i` | `0 A` |
| `Id0` | `current_source` | `v` | `0 V` |
| `Id1` | `current_source` | `BlockRotation` | `270` |
| `Id1` | `current_source` | `BlockMirror` | `on` |
| `Id1` | `current_source` | `LibraryVersion` | `26002000.3` |
| `Id1` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `Id1` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `Id1` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `Id1` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `Id1` | `current_source` | `SchemaVersion` | `1` |
| `Id1` | `current_source` | `dc_current` | `1 A` |
| `Id1` | `current_source` | `ac_current` | `0 A` |
| `Id1` | `current_source` | `ac_shift` | `0 rad` |
| `Id1` | `current_source` | `ac_frequency` | `60 Hz` |
| `Id1` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Id1` | `current_source` | `PSD` | `1e-30 A^2/Hz` |
| `Id1` | `current_source` | `sample_time` | `5e-05 s` |
| `Id1` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Id1` | `current_source` | `user_seed` | `601 1` |
| `Id1` | `current_source` | `auto_seed` | `1684602222 1` |
| `Id1` | `current_source` | `i` | `0 A` |
| `Id1` | `current_source` | `v` | `0 V` |
| `Rsh0n` | `voltage_source` | `BlockRotation` | `270` |
| `Rsh0n` | `voltage_source` | `BlockMirror` | `on` |
| `Rsh0n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Rsh0n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Rsh0n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Rsh0n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Rsh0n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Rsh0n` | `voltage_source` | `SchemaVersion` | `1` |
| `Rsh0n` | `voltage_source` | `dc_voltage` | `0 V` |
| `Rsh0n` | `voltage_source` | `ac_voltage` | `0 V` |
| `Rsh0n` | `voltage_source` | `ac_shift` | `0 rad` |
| `Rsh0n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Rsh0n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Rsh0n` | `voltage_source` | `PSD` | `1.6465619974e-22 V^2/Hz` |
| `Rsh0n` | `voltage_source` | `sample_time` | `5e-05 s` |
| `Rsh0n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Rsh0n` | `voltage_source` | `user_seed` | `610 1` |
| `Rsh0n` | `voltage_source` | `auto_seed` | `3254469079 1` |
| `Rsh0n` | `voltage_source` | `i` | `0 A` |
| `Rsh0n` | `voltage_source` | `v` | `0 V` |
| `Rsh1n` | `voltage_source` | `BlockRotation` | `270` |
| `Rsh1n` | `voltage_source` | `BlockMirror` | `on` |
| `Rsh1n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Rsh1n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Rsh1n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Rsh1n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Rsh1n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Rsh1n` | `voltage_source` | `SchemaVersion` | `1` |
| `Rsh1n` | `voltage_source` | `dc_voltage` | `0 V` |
| `Rsh1n` | `voltage_source` | `ac_voltage` | `0 V` |
| `Rsh1n` | `voltage_source` | `ac_shift` | `0 rad` |
| `Rsh1n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Rsh1n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Rsh1n` | `voltage_source` | `PSD` | `1.6465619974e-22 V^2/Hz` |
| `Rsh1n` | `voltage_source` | `sample_time` | `5e-05 s` |
| `Rsh1n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Rsh1n` | `voltage_source` | `user_seed` | `611 1` |
| `Rsh1n` | `voltage_source` | `auto_seed` | `2815256101 1` |
| `Rsh1n` | `voltage_source` | `i` | `0 A` |
| `Rsh1n` | `voltage_source` | `v` | `0 V` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_vt` | `Vt:R1` | `[0 0; 1 0]` | `V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (22 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `E0` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 2 | `E1` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 3 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 4 | `Id0` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 5 | `Id1` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 6 | `PS2S_v0` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 7 | `PS2S_v1` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `Rf0` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 9 | `Rf1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 10 | `Rg0` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 11 | `Rg1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 12 | `Rsh0` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 13 | `Rsh0n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 14 | `Rsh1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 15 | `Rsh1n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 16 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 17 | `U0` | `bandlimited_opamp` | `ee_lib/Integrated Circuits/Band-Limited Op-Amp` | `p`, `n`, `out` |
| 18 | `U1` | `bandlimited_opamp` | `ee_lib/Integrated Circuits/Band-Limited Op-Amp` | `p`, `n`, `out` |
| 19 | `VS_v0` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 20 | `VS_v1` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 21 | `log_v0` | `ToWorkspace` | `ToWorkspace` | — |
| 22 | `log_v1` | `ToWorkspace` | `ToWorkspace` | — |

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
| `PSD` | `1e-30 V^2/Hz` |
| `sample_time` | `5e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `620 1` |
| `auto_seed` | `3191729647 1` |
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
| `PSD` | `2.5e-15 V^2/Hz` |
| `sample_time` | `5e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `621 1` |
| `auto_seed` | `735241226 1` |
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

#### 4. `Id0` — `current_source`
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
| `dc_current` | `1 A` |
| `ac_current` | `0 A` |
| `ac_shift` | `0 rad` |
| `ac_frequency` | `60 Hz` |
| `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `PSD` | `1e-30 A^2/Hz` |
| `sample_time` | `5e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `600 1` |
| `auto_seed` | `2915145293 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 5. `Id1` — `current_source`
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
| `dc_current` | `1 A` |
| `ac_current` | `0 A` |
| `ac_shift` | `0 rad` |
| `ac_frequency` | `60 Hz` |
| `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `PSD` | `1e-30 A^2/Hz` |
| `sample_time` | `5e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `601 1` |
| `auto_seed` | `1684602222 1` |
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

#### 8. `Rf0` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `49000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 9. `Rf1` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `49000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 10. `Rg0` — `resistor`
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

#### 11. `Rg1` — `resistor`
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

#### 12. `Rsh0` — `resistor`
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

#### 13. `Rsh0n` — `voltage_source`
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
| `PSD` | `1.6465619974e-22 V^2/Hz` |
| `sample_time` | `5e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `610 1` |
| `auto_seed` | `3254469079 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 14. `Rsh1` — `resistor`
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

#### 15. `Rsh1n` — `voltage_source`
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
| `PSD` | `1.6465619974e-22 V^2/Hz` |
| `sample_time` | `5e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `611 1` |
| `auto_seed` | `2815256101 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 16. `Solver` — `Solver Configuration`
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

#### 17. `U0` — `bandlimited_opamp`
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
| `f` | `100 Hz` |
| `V0` | `0 V` |

#### 19. `VS_v0` — `voltage`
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

#### 20. `VS_v1` — `voltage`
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

#### 21. `log_v0` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v0` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 22. `log_v1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `GND [V]` ↔ `Solver [rconn:1]`, `Rg1 [n]`, `Rg0 [n]`, `Id1 [n]`, `Rsh1n [n]`, `Rsh0n [n]`, `VS_v0 [n]`, `VS_v1 [n]`, `Id0 [n]`
2. Connect `E0 [p]` ↔ `U0 [p]`
3. Connect `Rsh1 [n]` ↔ `Rsh1n [p]`
4. Connect `Id1 [p]` ↔ `Rsh1 [p]`, `E1 [n]`
5. Connect `Rf0 [p]` ↔ `Rg0 [p]`, `U0 [n]`
6. Connect `Id0 [p]` ↔ `E0 [n]`, `Rsh0 [p]`
7. Connect `VS_v1 [V]` ↔ `PS2S_v1 [lconn:1]`
8. Connect `VS_v0 [V]` ↔ `PS2S_v0 [lconn:1]`
9. Connect `E1 [p]` ↔ `U1 [p]`
10. Connect `VS_v1 [p]` ↔ `Rf1 [n]`, `U1 [out]`
11. Connect `VS_v0 [p]` ↔ `Rf0 [n]`, `U0 [out]`
12. Connect `Rsh0 [n]` ↔ `Rsh0n [p]`
13. Connect `Rf1 [p]` ↔ `Rg1 [p]`, `U1 [n]`

### Signal (Simulink) Connections

1. Route `PS2S_v0 [out:1]` → `log_v0 [in:1]`
2. Route `PS2S_v1 [out:1]` → `log_v1 [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q8_10_shunt_noise.slx');
out = sim('q8_10_shunt_noise');
```

![Waveform for q8_10_shunt_noise](../../../../diagrams/waveforms/q8_10.png)
