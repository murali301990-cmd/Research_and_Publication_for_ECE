# Q8.3 — q8_3_flicker_noise

- **Topic:** T8.1 Noise Types: Johnson, Shot, 1/f, Burst and Interference
- **Circuit / Question:** A BMS current-sense amplifier is specified at 10 nV/√Hz, but its 1/f corner is 100 Hz. What noise does it add in the 0.1–10 Hz band used for coulomb counting, and in a 1–10 kHz band?
- **Simulink Model File:** [`q8_3_flicker_noise.slx`](../../../../simulations/models/q8_3_flicker_noise.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch08.m`](../../../../simulations/make_waveforms_ch08.m) (`q3`)
- **Reference Waveform:** [`q8_3.png`](../../../../diagrams/waveforms/q8_3.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `1.2` |
| `MaxStep` | `1e-5` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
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
| `I1` | `current_source` | `PSD` | `7.32935598879e-20 A^2/Hz` |
| `I1` | `current_source` | `sample_time` | `1e-5 s` |
| `I1` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I1` | `current_source` | `user_seed` | `51 1` |
| `I1` | `current_source` | `auto_seed` | `4112460543 1` |
| `I1` | `current_source` | `i` | `0 A` |
| `I1` | `current_source` | `v` | `0 V` |
| `I10` | `current_source` | `BlockRotation` | `270` |
| `I10` | `current_source` | `BlockMirror` | `on` |
| `I10` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I10` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I10` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I10` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I10` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I10` | `current_source` | `SchemaVersion` | `1` |
| `I10` | `current_source` | `dc_current` | `0 A` |
| `I10` | `current_source` | `ac_current` | `0 A` |
| `I10` | `current_source` | `ac_shift` | `0 rad` |
| `I10` | `current_source` | `ac_frequency` | `60 Hz` |
| `I10` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I10` | `current_source` | `PSD` | `2.31774587068e-24 A^2/Hz` |
| `I10` | `current_source` | `sample_time` | `1e-5 s` |
| `I10` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I10` | `current_source` | `user_seed` | `60 1` |
| `I10` | `current_source` | `auto_seed` | `3933054132 1` |
| `I10` | `current_source` | `i` | `0 A` |
| `I10` | `current_source` | `v` | `0 V` |
| `I2` | `current_source` | `BlockRotation` | `270` |
| `I2` | `current_source` | `BlockMirror` | `on` |
| `I2` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I2` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I2` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I2` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I2` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I2` | `current_source` | `SchemaVersion` | `1` |
| `I2` | `current_source` | `dc_current` | `0 A` |
| `I2` | `current_source` | `ac_current` | `0 A` |
| `I2` | `current_source` | `ac_shift` | `0 rad` |
| `I2` | `current_source` | `ac_frequency` | `60 Hz` |
| `I2` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I2` | `current_source` | `PSD` | `2.31774587068e-20 A^2/Hz` |
| `I2` | `current_source` | `sample_time` | `1e-5 s` |
| `I2` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I2` | `current_source` | `user_seed` | `52 1` |
| `I2` | `current_source` | `auto_seed` | `4144164703 1` |
| `I2` | `current_source` | `i` | `0 A` |
| `I2` | `current_source` | `v` | `0 V` |
| `I3` | `current_source` | `BlockRotation` | `270` |
| `I3` | `current_source` | `BlockMirror` | `on` |
| `I3` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I3` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I3` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I3` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I3` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I3` | `current_source` | `SchemaVersion` | `1` |
| `I3` | `current_source` | `dc_current` | `0 A` |
| `I3` | `current_source` | `ac_current` | `0 A` |
| `I3` | `current_source` | `ac_shift` | `0 rad` |
| `I3` | `current_source` | `ac_frequency` | `60 Hz` |
| `I3` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I3` | `current_source` | `PSD` | `7.32935598879e-21 A^2/Hz` |
| `I3` | `current_source` | `sample_time` | `1e-5 s` |
| `I3` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I3` | `current_source` | `user_seed` | `53 1` |
| `I3` | `current_source` | `auto_seed` | `676943032 1` |
| `I3` | `current_source` | `i` | `0 A` |
| `I3` | `current_source` | `v` | `0 V` |
| `I4` | `current_source` | `BlockRotation` | `270` |
| `I4` | `current_source` | `BlockMirror` | `on` |
| `I4` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I4` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I4` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I4` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I4` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I4` | `current_source` | `SchemaVersion` | `1` |
| `I4` | `current_source` | `dc_current` | `0 A` |
| `I4` | `current_source` | `ac_current` | `0 A` |
| `I4` | `current_source` | `ac_shift` | `0 rad` |
| `I4` | `current_source` | `ac_frequency` | `60 Hz` |
| `I4` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I4` | `current_source` | `PSD` | `2.31774587068e-21 A^2/Hz` |
| `I4` | `current_source` | `sample_time` | `1e-5 s` |
| `I4` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I4` | `current_source` | `user_seed` | `54 1` |
| `I4` | `current_source` | `auto_seed` | `4168664255 1` |
| `I4` | `current_source` | `i` | `0 A` |
| `I4` | `current_source` | `v` | `0 V` |
| `I5` | `current_source` | `BlockRotation` | `270` |
| `I5` | `current_source` | `BlockMirror` | `on` |
| `I5` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I5` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I5` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I5` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I5` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I5` | `current_source` | `SchemaVersion` | `1` |
| `I5` | `current_source` | `dc_current` | `0 A` |
| `I5` | `current_source` | `ac_current` | `0 A` |
| `I5` | `current_source` | `ac_shift` | `0 rad` |
| `I5` | `current_source` | `ac_frequency` | `60 Hz` |
| `I5` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I5` | `current_source` | `PSD` | `7.32935598879e-22 A^2/Hz` |
| `I5` | `current_source` | `sample_time` | `1e-5 s` |
| `I5` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I5` | `current_source` | `user_seed` | `55 1` |
| `I5` | `current_source` | `auto_seed` | `4111000739 1` |
| `I5` | `current_source` | `i` | `0 A` |
| `I5` | `current_source` | `v` | `0 V` |
| `I6` | `current_source` | `BlockRotation` | `270` |
| `I6` | `current_source` | `BlockMirror` | `on` |
| `I6` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I6` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I6` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I6` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I6` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I6` | `current_source` | `SchemaVersion` | `1` |
| `I6` | `current_source` | `dc_current` | `0 A` |
| `I6` | `current_source` | `ac_current` | `0 A` |
| `I6` | `current_source` | `ac_shift` | `0 rad` |
| `I6` | `current_source` | `ac_frequency` | `60 Hz` |
| `I6` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I6` | `current_source` | `PSD` | `2.31774587068e-22 A^2/Hz` |
| `I6` | `current_source` | `sample_time` | `1e-5 s` |
| `I6` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I6` | `current_source` | `user_seed` | `56 1` |
| `I6` | `current_source` | `auto_seed` | `2084672538 1` |
| `I6` | `current_source` | `i` | `0 A` |
| `I6` | `current_source` | `v` | `0 V` |
| `I7` | `current_source` | `BlockRotation` | `270` |
| `I7` | `current_source` | `BlockMirror` | `on` |
| `I7` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I7` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I7` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I7` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I7` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I7` | `current_source` | `SchemaVersion` | `1` |
| `I7` | `current_source` | `dc_current` | `0 A` |
| `I7` | `current_source` | `ac_current` | `0 A` |
| `I7` | `current_source` | `ac_shift` | `0 rad` |
| `I7` | `current_source` | `ac_frequency` | `60 Hz` |
| `I7` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I7` | `current_source` | `PSD` | `7.32935598879e-23 A^2/Hz` |
| `I7` | `current_source` | `sample_time` | `1e-5 s` |
| `I7` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I7` | `current_source` | `user_seed` | `57 1` |
| `I7` | `current_source` | `auto_seed` | `3437178441 1` |
| `I7` | `current_source` | `i` | `0 A` |
| `I7` | `current_source` | `v` | `0 V` |
| `I8` | `current_source` | `BlockRotation` | `270` |
| `I8` | `current_source` | `BlockMirror` | `on` |
| `I8` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I8` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I8` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I8` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I8` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I8` | `current_source` | `SchemaVersion` | `1` |
| `I8` | `current_source` | `dc_current` | `0 A` |
| `I8` | `current_source` | `ac_current` | `0 A` |
| `I8` | `current_source` | `ac_shift` | `0 rad` |
| `I8` | `current_source` | `ac_frequency` | `60 Hz` |
| `I8` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I8` | `current_source` | `PSD` | `2.31774587068e-23 A^2/Hz` |
| `I8` | `current_source` | `sample_time` | `1e-5 s` |
| `I8` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I8` | `current_source` | `user_seed` | `58 1` |
| `I8` | `current_source` | `auto_seed` | `609397185 1` |
| `I8` | `current_source` | `i` | `0 A` |
| `I8` | `current_source` | `v` | `0 V` |
| `I9` | `current_source` | `BlockRotation` | `270` |
| `I9` | `current_source` | `BlockMirror` | `on` |
| `I9` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I9` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I9` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I9` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I9` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I9` | `current_source` | `SchemaVersion` | `1` |
| `I9` | `current_source` | `dc_current` | `0 A` |
| `I9` | `current_source` | `ac_current` | `0 A` |
| `I9` | `current_source` | `ac_shift` | `0 rad` |
| `I9` | `current_source` | `ac_frequency` | `60 Hz` |
| `I9` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I9` | `current_source` | `PSD` | `7.32935598879e-24 A^2/Hz` |
| `I9` | `current_source` | `sample_time` | `1e-5 s` |
| `I9` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I9` | `current_source` | `user_seed` | `59 1` |
| `I9` | `current_source` | `auto_seed` | `1811450916 1` |
| `I9` | `current_source` | `i` | `0 A` |
| `I9` | `current_source` | `v` | `0 V` |
| `Vw` | `voltage_source` | `BlockRotation` | `270` |
| `Vw` | `voltage_source` | `BlockMirror` | `on` |
| `Vw` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Vw` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Vw` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Vw` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Vw` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Vw` | `voltage_source` | `SchemaVersion` | `1` |
| `Vw` | `voltage_source` | `dc_voltage` | `0 V` |
| `Vw` | `voltage_source` | `ac_voltage` | `0 V` |
| `Vw` | `voltage_source` | `ac_shift` | `0 rad` |
| `Vw` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Vw` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Vw` | `voltage_source` | `PSD` | `1e-16 V^2/Hz` |
| `Vw` | `voltage_source` | `sample_time` | `1e-5 s` |
| `Vw` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Vw` | `voltage_source` | `user_seed` | `41 1` |
| `Vw` | `voltage_source` | `auto_seed` | `2348838240 1` |
| `Vw` | `voltage_source` | `i` | `0 A` |
| `Vw` | `voltage_source` | `v` | `0 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (36 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `C1` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `C10` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `C2` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 4 | `C3` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 5 | `C4` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 6 | `C5` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 7 | `C6` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 8 | `C7` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 9 | `C8` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 10 | `C9` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 11 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 12 | `I1` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 13 | `I10` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 14 | `I2` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 15 | `I3` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 16 | `I4` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 17 | `I5` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 18 | `I6` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 19 | `I7` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 20 | `I8` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 21 | `I9` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 22 | `PS2S_vo` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 23 | `R1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 24 | `R10` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 25 | `R2` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 26 | `R3` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 27 | `R4` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 28 | `R5` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 29 | `R6` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 30 | `R7` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 31 | `R8` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 32 | `R9` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 33 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 34 | `VS_vo` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 35 | `Vw` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 36 | `log_vo` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `C1` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.00159154943092 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 2. `C10` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `5.03292121045e-08 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 3. `C2` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.000503292121045 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 4. `C3` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.000159154943092 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 5. `C4` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `5.03292121045e-05 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 6. `C5` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1.59154943092e-05 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 7. `C6` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `5.03292121045e-06 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 8. `C7` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1.59154943092e-06 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 9. `C8` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `5.03292121045e-07 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 10. `C9` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1.59154943092e-07 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 11. `GND` — `reference`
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

#### 12. `I1` — `current_source`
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
| `PSD` | `7.32935598879e-20 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `51 1` |
| `auto_seed` | `4112460543 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 13. `I10` — `current_source`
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
| `PSD` | `2.31774587068e-24 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `60 1` |
| `auto_seed` | `3933054132 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 14. `I2` — `current_source`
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
| `PSD` | `2.31774587068e-20 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `52 1` |
| `auto_seed` | `4144164703 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 15. `I3` — `current_source`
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
| `PSD` | `7.32935598879e-21 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `53 1` |
| `auto_seed` | `676943032 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 16. `I4` — `current_source`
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
| `PSD` | `2.31774587068e-21 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `54 1` |
| `auto_seed` | `4168664255 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 17. `I5` — `current_source`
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
| `PSD` | `7.32935598879e-22 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `55 1` |
| `auto_seed` | `4111000739 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 18. `I6` — `current_source`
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
| `PSD` | `2.31774587068e-22 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `56 1` |
| `auto_seed` | `2084672538 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 19. `I7` — `current_source`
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
| `PSD` | `7.32935598879e-23 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `57 1` |
| `auto_seed` | `3437178441 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 20. `I8` — `current_source`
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
| `PSD` | `2.31774587068e-23 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `58 1` |
| `auto_seed` | `609397185 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 21. `I9` — `current_source`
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
| `PSD` | `7.32935598879e-24 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `59 1` |
| `auto_seed` | `1811450916 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 22. `PS2S_vo` — `PS-Simulink Converter`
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

#### 23. `R1` — `resistor`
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

#### 24. `R10` — `resistor`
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

#### 25. `R2` — `resistor`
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

#### 26. `R3` — `resistor`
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

#### 27. `R4` — `resistor`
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

#### 28. `R5` — `resistor`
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

#### 29. `R6` — `resistor`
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

#### 30. `R7` — `resistor`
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

#### 31. `R8` — `resistor`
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

#### 32. `R9` — `resistor`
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

#### 33. `Solver` — `Solver Configuration`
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

#### 34. `VS_vo` — `voltage`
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

#### 35. `Vw` — `voltage_source`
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
| `PSD` | `1e-16 V^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `41 1` |
| `auto_seed` | `2348838240 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 36. `log_vo` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vo` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `C3 [n]` ↔ `I4 [n]`, `R3 [n]`, `C4 [p]`, `R4 [p]`, `I3 [p]`
2. Connect `R2 [n]` ↔ `I2 [p]`, `C2 [n]`, `R3 [p]`, `I3 [n]`, `C3 [p]`
3. Connect `Solver [rconn:1]` ↔ `GND [V]`, `Vw [n]`, `VS_vo [n]`
4. Connect `Vw [p]` ↔ `C1 [p]`, `R1 [p]`, `I1 [n]`
5. Connect `C1 [n]` ↔ `R1 [n]`, `C2 [p]`, `I2 [n]`, `R2 [p]`, `I1 [p]`
6. Connect `R5 [n]` ↔ `I5 [p]`, `C5 [n]`, `I6 [n]`, `R6 [p]`, `C6 [p]`
7. Connect `I4 [p]` ↔ `R5 [p]`, `I5 [n]`, `C5 [p]`, `R4 [n]`, `C4 [n]`
8. Connect `R6 [n]` ↔ `I6 [p]`, `C6 [n]`, `C7 [p]`, `I7 [n]`, `R7 [p]`
9. Connect `R7 [n]` ↔ `I7 [p]`, `C8 [p]`, `I8 [n]`, `C7 [n]`, `R8 [p]`
10. Connect `R8 [n]` ↔ `C8 [n]`, `I8 [p]`, `R9 [p]`, `C9 [p]`, `I9 [n]`
11. Connect `C9 [n]` ↔ `I9 [p]`, `R9 [n]`, `I10 [n]`, `C10 [p]`, `R10 [p]`
12. Connect `R10 [n]` ↔ `VS_vo [p]`, `C10 [n]`, `I10 [p]`
13. Connect `VS_vo [V]` ↔ `PS2S_vo [lconn:1]`

### Signal (Simulink) Connections

1. Route `PS2S_vo [out:1]` → `log_vo [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q8_3_flicker_noise.slx');
out = sim('q8_3_flicker_noise');
```

![Waveform for q8_3_flicker_noise](../../../../diagrams/waveforms/q8_3.png)
