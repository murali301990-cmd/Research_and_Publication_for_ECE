# Q8.24 — q8_24_flicker_opamp_choice

- **Topic:** T8.5 Noise in Op-Amp and Feedback Circuits; Choosing a Low-Noise Op-Amp
- **Circuit / Question:** Datasheet A shows 2 nV/√Hz at 1 kHz with a 200 Hz 1/f corner. Datasheet B shows 6 nV/√Hz with a 2 Hz corner. Which is quieter for a 0.1–10 Hz sensor, and which for a 1–10 kHz audio band?
- **Simulink Model File:** [`q8_24_flicker_opamp_choice.slx`](../../../../simulations/models/q8_24_flicker_opamp_choice.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch08.m`](../../../../simulations/make_waveforms_ch08.m) (`q24`)
- **Reference Waveform:** [`q8_24.png`](../../../../diagrams/waveforms/q8_24.png)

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
| `I1_1` | `current_source` | `BlockRotation` | `270` |
| `I1_1` | `current_source` | `BlockMirror` | `on` |
| `I1_1` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I1_1` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I1_1` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I1_1` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I1_1` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I1_1` | `current_source` | `SchemaVersion` | `1` |
| `I1_1` | `current_source` | `dc_current` | `0 A` |
| `I1_1` | `current_source` | `ac_current` | `0 A` |
| `I1_1` | `current_source` | `ac_shift` | `0 rad` |
| `I1_1` | `current_source` | `ac_frequency` | `60 Hz` |
| `I1_1` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I1_1` | `current_source` | `PSD` | `5.86348479104e-21 A^2/Hz` |
| `I1_1` | `current_source` | `sample_time` | `1e-5 s` |
| `I1_1` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I1_1` | `current_source` | `user_seed` | `1221 1` |
| `I1_1` | `current_source` | `auto_seed` | `1684602222 1` |
| `I1_1` | `current_source` | `i` | `0 A` |
| `I1_1` | `current_source` | `v` | `0 V` |
| `I1_10` | `current_source` | `BlockRotation` | `270` |
| `I1_10` | `current_source` | `BlockMirror` | `on` |
| `I1_10` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I1_10` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I1_10` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I1_10` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I1_10` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I1_10` | `current_source` | `SchemaVersion` | `1` |
| `I1_10` | `current_source` | `dc_current` | `0 A` |
| `I1_10` | `current_source` | `ac_current` | `0 A` |
| `I1_10` | `current_source` | `ac_shift` | `0 rad` |
| `I1_10` | `current_source` | `ac_frequency` | `60 Hz` |
| `I1_10` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I1_10` | `current_source` | `PSD` | `1.85419669654e-25 A^2/Hz` |
| `I1_10` | `current_source` | `sample_time` | `1e-5 s` |
| `I1_10` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I1_10` | `current_source` | `user_seed` | `1230 1` |
| `I1_10` | `current_source` | `auto_seed` | `2984266212 1` |
| `I1_10` | `current_source` | `i` | `0 A` |
| `I1_10` | `current_source` | `v` | `0 V` |
| `I1_2` | `current_source` | `BlockRotation` | `270` |
| `I1_2` | `current_source` | `BlockMirror` | `on` |
| `I1_2` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I1_2` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I1_2` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I1_2` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I1_2` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I1_2` | `current_source` | `SchemaVersion` | `1` |
| `I1_2` | `current_source` | `dc_current` | `0 A` |
| `I1_2` | `current_source` | `ac_current` | `0 A` |
| `I1_2` | `current_source` | `ac_shift` | `0 rad` |
| `I1_2` | `current_source` | `ac_frequency` | `60 Hz` |
| `I1_2` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I1_2` | `current_source` | `PSD` | `1.85419669654e-21 A^2/Hz` |
| `I1_2` | `current_source` | `sample_time` | `1e-5 s` |
| `I1_2` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I1_2` | `current_source` | `user_seed` | `1222 1` |
| `I1_2` | `current_source` | `auto_seed` | `2815256101 1` |
| `I1_2` | `current_source` | `i` | `0 A` |
| `I1_2` | `current_source` | `v` | `0 V` |
| `I1_3` | `current_source` | `BlockRotation` | `270` |
| `I1_3` | `current_source` | `BlockMirror` | `on` |
| `I1_3` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I1_3` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I1_3` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I1_3` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I1_3` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I1_3` | `current_source` | `SchemaVersion` | `1` |
| `I1_3` | `current_source` | `dc_current` | `0 A` |
| `I1_3` | `current_source` | `ac_current` | `0 A` |
| `I1_3` | `current_source` | `ac_shift` | `0 rad` |
| `I1_3` | `current_source` | `ac_frequency` | `60 Hz` |
| `I1_3` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I1_3` | `current_source` | `PSD` | `5.86348479104e-22 A^2/Hz` |
| `I1_3` | `current_source` | `sample_time` | `1e-5 s` |
| `I1_3` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I1_3` | `current_source` | `user_seed` | `1223 1` |
| `I1_3` | `current_source` | `auto_seed` | `735241226 1` |
| `I1_3` | `current_source` | `i` | `0 A` |
| `I1_3` | `current_source` | `v` | `0 V` |
| `I1_4` | `current_source` | `BlockRotation` | `270` |
| `I1_4` | `current_source` | `BlockMirror` | `on` |
| `I1_4` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I1_4` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I1_4` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I1_4` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I1_4` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I1_4` | `current_source` | `SchemaVersion` | `1` |
| `I1_4` | `current_source` | `dc_current` | `0 A` |
| `I1_4` | `current_source` | `ac_current` | `0 A` |
| `I1_4` | `current_source` | `ac_shift` | `0 rad` |
| `I1_4` | `current_source` | `ac_frequency` | `60 Hz` |
| `I1_4` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I1_4` | `current_source` | `PSD` | `1.85419669654e-22 A^2/Hz` |
| `I1_4` | `current_source` | `sample_time` | `1e-5 s` |
| `I1_4` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I1_4` | `current_source` | `user_seed` | `1224 1` |
| `I1_4` | `current_source` | `auto_seed` | `3032444857 1` |
| `I1_4` | `current_source` | `i` | `0 A` |
| `I1_4` | `current_source` | `v` | `0 V` |
| `I1_5` | `current_source` | `BlockRotation` | `270` |
| `I1_5` | `current_source` | `BlockMirror` | `on` |
| `I1_5` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I1_5` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I1_5` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I1_5` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I1_5` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I1_5` | `current_source` | `SchemaVersion` | `1` |
| `I1_5` | `current_source` | `dc_current` | `0 A` |
| `I1_5` | `current_source` | `ac_current` | `0 A` |
| `I1_5` | `current_source` | `ac_shift` | `0 rad` |
| `I1_5` | `current_source` | `ac_frequency` | `60 Hz` |
| `I1_5` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I1_5` | `current_source` | `PSD` | `5.86348479104e-23 A^2/Hz` |
| `I1_5` | `current_source` | `sample_time` | `1e-5 s` |
| `I1_5` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I1_5` | `current_source` | `user_seed` | `1225 1` |
| `I1_5` | `current_source` | `auto_seed` | `136721035 1` |
| `I1_5` | `current_source` | `i` | `0 A` |
| `I1_5` | `current_source` | `v` | `0 V` |
| `I1_6` | `current_source` | `BlockRotation` | `270` |
| `I1_6` | `current_source` | `BlockMirror` | `on` |
| `I1_6` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I1_6` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I1_6` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I1_6` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I1_6` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I1_6` | `current_source` | `SchemaVersion` | `1` |
| `I1_6` | `current_source` | `dc_current` | `0 A` |
| `I1_6` | `current_source` | `ac_current` | `0 A` |
| `I1_6` | `current_source` | `ac_shift` | `0 rad` |
| `I1_6` | `current_source` | `ac_frequency` | `60 Hz` |
| `I1_6` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I1_6` | `current_source` | `PSD` | `1.85419669654e-23 A^2/Hz` |
| `I1_6` | `current_source` | `sample_time` | `1e-5 s` |
| `I1_6` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I1_6` | `current_source` | `user_seed` | `1226 1` |
| `I1_6` | `current_source` | `auto_seed` | `1189375164 1` |
| `I1_6` | `current_source` | `i` | `0 A` |
| `I1_6` | `current_source` | `v` | `0 V` |
| `I1_7` | `current_source` | `BlockRotation` | `270` |
| `I1_7` | `current_source` | `BlockMirror` | `on` |
| `I1_7` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I1_7` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I1_7` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I1_7` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I1_7` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I1_7` | `current_source` | `SchemaVersion` | `1` |
| `I1_7` | `current_source` | `dc_current` | `0 A` |
| `I1_7` | `current_source` | `ac_current` | `0 A` |
| `I1_7` | `current_source` | `ac_shift` | `0 rad` |
| `I1_7` | `current_source` | `ac_frequency` | `60 Hz` |
| `I1_7` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I1_7` | `current_source` | `PSD` | `5.86348479104e-24 A^2/Hz` |
| `I1_7` | `current_source` | `sample_time` | `1e-5 s` |
| `I1_7` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I1_7` | `current_source` | `user_seed` | `1227 1` |
| `I1_7` | `current_source` | `auto_seed` | `198304613 1` |
| `I1_7` | `current_source` | `i` | `0 A` |
| `I1_7` | `current_source` | `v` | `0 V` |
| `I1_8` | `current_source` | `BlockRotation` | `270` |
| `I1_8` | `current_source` | `BlockMirror` | `on` |
| `I1_8` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I1_8` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I1_8` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I1_8` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I1_8` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I1_8` | `current_source` | `SchemaVersion` | `1` |
| `I1_8` | `current_source` | `dc_current` | `0 A` |
| `I1_8` | `current_source` | `ac_current` | `0 A` |
| `I1_8` | `current_source` | `ac_shift` | `0 rad` |
| `I1_8` | `current_source` | `ac_frequency` | `60 Hz` |
| `I1_8` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I1_8` | `current_source` | `PSD` | `1.85419669654e-24 A^2/Hz` |
| `I1_8` | `current_source` | `sample_time` | `1e-5 s` |
| `I1_8` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I1_8` | `current_source` | `user_seed` | `1228 1` |
| `I1_8` | `current_source` | `auto_seed` | `417177824 1` |
| `I1_8` | `current_source` | `i` | `0 A` |
| `I1_8` | `current_source` | `v` | `0 V` |
| `I1_9` | `current_source` | `BlockRotation` | `270` |
| `I1_9` | `current_source` | `BlockMirror` | `on` |
| `I1_9` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I1_9` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I1_9` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I1_9` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I1_9` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I1_9` | `current_source` | `SchemaVersion` | `1` |
| `I1_9` | `current_source` | `dc_current` | `0 A` |
| `I1_9` | `current_source` | `ac_current` | `0 A` |
| `I1_9` | `current_source` | `ac_shift` | `0 rad` |
| `I1_9` | `current_source` | `ac_frequency` | `60 Hz` |
| `I1_9` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I1_9` | `current_source` | `PSD` | `5.86348479104e-25 A^2/Hz` |
| `I1_9` | `current_source` | `sample_time` | `1e-5 s` |
| `I1_9` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I1_9` | `current_source` | `user_seed` | `1229 1` |
| `I1_9` | `current_source` | `auto_seed` | `3536724442 1` |
| `I1_9` | `current_source` | `i` | `0 A` |
| `I1_9` | `current_source` | `v` | `0 V` |
| `I2_1` | `current_source` | `BlockRotation` | `270` |
| `I2_1` | `current_source` | `BlockMirror` | `on` |
| `I2_1` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I2_1` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I2_1` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I2_1` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I2_1` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I2_1` | `current_source` | `SchemaVersion` | `1` |
| `I2_1` | `current_source` | `dc_current` | `0 A` |
| `I2_1` | `current_source` | `ac_current` | `0 A` |
| `I2_1` | `current_source` | `ac_shift` | `0 rad` |
| `I2_1` | `current_source` | `ac_frequency` | `60 Hz` |
| `I2_1` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I2_1` | `current_source` | `PSD` | `5.27713631193e-22 A^2/Hz` |
| `I2_1` | `current_source` | `sample_time` | `1e-5 s` |
| `I2_1` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I2_1` | `current_source` | `user_seed` | `1241 1` |
| `I2_1` | `current_source` | `auto_seed` | `4081172623 1` |
| `I2_1` | `current_source` | `i` | `0 A` |
| `I2_1` | `current_source` | `v` | `0 V` |
| `I2_10` | `current_source` | `BlockRotation` | `270` |
| `I2_10` | `current_source` | `BlockMirror` | `on` |
| `I2_10` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I2_10` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I2_10` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I2_10` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I2_10` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I2_10` | `current_source` | `SchemaVersion` | `1` |
| `I2_10` | `current_source` | `dc_current` | `0 A` |
| `I2_10` | `current_source` | `ac_current` | `0 A` |
| `I2_10` | `current_source` | `ac_shift` | `0 rad` |
| `I2_10` | `current_source` | `ac_frequency` | `60 Hz` |
| `I2_10` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I2_10` | `current_source` | `PSD` | `1.66877702689e-26 A^2/Hz` |
| `I2_10` | `current_source` | `sample_time` | `1e-5 s` |
| `I2_10` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I2_10` | `current_source` | `user_seed` | `1250 1` |
| `I2_10` | `current_source` | `auto_seed` | `2775893241 1` |
| `I2_10` | `current_source` | `i` | `0 A` |
| `I2_10` | `current_source` | `v` | `0 V` |
| `I2_2` | `current_source` | `BlockRotation` | `270` |
| `I2_2` | `current_source` | `BlockMirror` | `on` |
| `I2_2` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I2_2` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I2_2` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I2_2` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I2_2` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I2_2` | `current_source` | `SchemaVersion` | `1` |
| `I2_2` | `current_source` | `dc_current` | `0 A` |
| `I2_2` | `current_source` | `ac_current` | `0 A` |
| `I2_2` | `current_source` | `ac_shift` | `0 rad` |
| `I2_2` | `current_source` | `ac_frequency` | `60 Hz` |
| `I2_2` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I2_2` | `current_source` | `PSD` | `1.66877702689e-22 A^2/Hz` |
| `I2_2` | `current_source` | `sample_time` | `1e-5 s` |
| `I2_2` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I2_2` | `current_source` | `user_seed` | `1242 1` |
| `I2_2` | `current_source` | `auto_seed` | `147944790 1` |
| `I2_2` | `current_source` | `i` | `0 A` |
| `I2_2` | `current_source` | `v` | `0 V` |
| `I2_3` | `current_source` | `BlockRotation` | `270` |
| `I2_3` | `current_source` | `BlockMirror` | `on` |
| `I2_3` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I2_3` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I2_3` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I2_3` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I2_3` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I2_3` | `current_source` | `SchemaVersion` | `1` |
| `I2_3` | `current_source` | `dc_current` | `0 A` |
| `I2_3` | `current_source` | `ac_current` | `0 A` |
| `I2_3` | `current_source` | `ac_shift` | `0 rad` |
| `I2_3` | `current_source` | `ac_frequency` | `60 Hz` |
| `I2_3` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I2_3` | `current_source` | `PSD` | `5.27713631193e-23 A^2/Hz` |
| `I2_3` | `current_source` | `sample_time` | `1e-5 s` |
| `I2_3` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I2_3` | `current_source` | `user_seed` | `1243 1` |
| `I2_3` | `current_source` | `auto_seed` | `1884392676 1` |
| `I2_3` | `current_source` | `i` | `0 A` |
| `I2_3` | `current_source` | `v` | `0 V` |
| `I2_4` | `current_source` | `BlockRotation` | `270` |
| `I2_4` | `current_source` | `BlockMirror` | `on` |
| `I2_4` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I2_4` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I2_4` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I2_4` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I2_4` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I2_4` | `current_source` | `SchemaVersion` | `1` |
| `I2_4` | `current_source` | `dc_current` | `0 A` |
| `I2_4` | `current_source` | `ac_current` | `0 A` |
| `I2_4` | `current_source` | `ac_shift` | `0 rad` |
| `I2_4` | `current_source` | `ac_frequency` | `60 Hz` |
| `I2_4` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I2_4` | `current_source` | `PSD` | `1.66877702689e-23 A^2/Hz` |
| `I2_4` | `current_source` | `sample_time` | `1e-5 s` |
| `I2_4` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I2_4` | `current_source` | `user_seed` | `1244 1` |
| `I2_4` | `current_source` | `auto_seed` | `1638781095 1` |
| `I2_4` | `current_source` | `i` | `0 A` |
| `I2_4` | `current_source` | `v` | `0 V` |
| `I2_5` | `current_source` | `BlockRotation` | `270` |
| `I2_5` | `current_source` | `BlockMirror` | `on` |
| `I2_5` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I2_5` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I2_5` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I2_5` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I2_5` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I2_5` | `current_source` | `SchemaVersion` | `1` |
| `I2_5` | `current_source` | `dc_current` | `0 A` |
| `I2_5` | `current_source` | `ac_current` | `0 A` |
| `I2_5` | `current_source` | `ac_shift` | `0 rad` |
| `I2_5` | `current_source` | `ac_frequency` | `60 Hz` |
| `I2_5` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I2_5` | `current_source` | `PSD` | `5.27713631193e-24 A^2/Hz` |
| `I2_5` | `current_source` | `sample_time` | `1e-5 s` |
| `I2_5` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I2_5` | `current_source` | `user_seed` | `1245 1` |
| `I2_5` | `current_source` | `auto_seed` | `3287869569 1` |
| `I2_5` | `current_source` | `i` | `0 A` |
| `I2_5` | `current_source` | `v` | `0 V` |
| `I2_6` | `current_source` | `BlockRotation` | `270` |
| `I2_6` | `current_source` | `BlockMirror` | `on` |
| `I2_6` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I2_6` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I2_6` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I2_6` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I2_6` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I2_6` | `current_source` | `SchemaVersion` | `1` |
| `I2_6` | `current_source` | `dc_current` | `0 A` |
| `I2_6` | `current_source` | `ac_current` | `0 A` |
| `I2_6` | `current_source` | `ac_shift` | `0 rad` |
| `I2_6` | `current_source` | `ac_frequency` | `60 Hz` |
| `I2_6` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I2_6` | `current_source` | `PSD` | `1.66877702689e-24 A^2/Hz` |
| `I2_6` | `current_source` | `sample_time` | `1e-5 s` |
| `I2_6` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I2_6` | `current_source` | `user_seed` | `1246 1` |
| `I2_6` | `current_source` | `auto_seed` | `3415357569 1` |
| `I2_6` | `current_source` | `i` | `0 A` |
| `I2_6` | `current_source` | `v` | `0 V` |
| `I2_7` | `current_source` | `BlockRotation` | `270` |
| `I2_7` | `current_source` | `BlockMirror` | `on` |
| `I2_7` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I2_7` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I2_7` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I2_7` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I2_7` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I2_7` | `current_source` | `SchemaVersion` | `1` |
| `I2_7` | `current_source` | `dc_current` | `0 A` |
| `I2_7` | `current_source` | `ac_current` | `0 A` |
| `I2_7` | `current_source` | `ac_shift` | `0 rad` |
| `I2_7` | `current_source` | `ac_frequency` | `60 Hz` |
| `I2_7` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I2_7` | `current_source` | `PSD` | `5.27713631193e-25 A^2/Hz` |
| `I2_7` | `current_source` | `sample_time` | `1e-5 s` |
| `I2_7` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I2_7` | `current_source` | `user_seed` | `1247 1` |
| `I2_7` | `current_source` | `auto_seed` | `802611725 1` |
| `I2_7` | `current_source` | `i` | `0 A` |
| `I2_7` | `current_source` | `v` | `0 V` |
| `I2_8` | `current_source` | `BlockRotation` | `270` |
| `I2_8` | `current_source` | `BlockMirror` | `on` |
| `I2_8` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I2_8` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I2_8` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I2_8` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I2_8` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I2_8` | `current_source` | `SchemaVersion` | `1` |
| `I2_8` | `current_source` | `dc_current` | `0 A` |
| `I2_8` | `current_source` | `ac_current` | `0 A` |
| `I2_8` | `current_source` | `ac_shift` | `0 rad` |
| `I2_8` | `current_source` | `ac_frequency` | `60 Hz` |
| `I2_8` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I2_8` | `current_source` | `PSD` | `1.66877702689e-25 A^2/Hz` |
| `I2_8` | `current_source` | `sample_time` | `1e-5 s` |
| `I2_8` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I2_8` | `current_source` | `user_seed` | `1248 1` |
| `I2_8` | `current_source` | `auto_seed` | `2103522063 1` |
| `I2_8` | `current_source` | `i` | `0 A` |
| `I2_8` | `current_source` | `v` | `0 V` |
| `I2_9` | `current_source` | `BlockRotation` | `270` |
| `I2_9` | `current_source` | `BlockMirror` | `on` |
| `I2_9` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I2_9` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I2_9` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I2_9` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I2_9` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I2_9` | `current_source` | `SchemaVersion` | `1` |
| `I2_9` | `current_source` | `dc_current` | `0 A` |
| `I2_9` | `current_source` | `ac_current` | `0 A` |
| `I2_9` | `current_source` | `ac_shift` | `0 rad` |
| `I2_9` | `current_source` | `ac_frequency` | `60 Hz` |
| `I2_9` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I2_9` | `current_source` | `PSD` | `5.27713631193e-26 A^2/Hz` |
| `I2_9` | `current_source` | `sample_time` | `1e-5 s` |
| `I2_9` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I2_9` | `current_source` | `user_seed` | `1249 1` |
| `I2_9` | `current_source` | `auto_seed` | `1913778160 1` |
| `I2_9` | `current_source` | `i` | `0 A` |
| `I2_9` | `current_source` | `v` | `0 V` |
| `Vw1` | `voltage_source` | `BlockRotation` | `270` |
| `Vw1` | `voltage_source` | `BlockMirror` | `on` |
| `Vw1` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Vw1` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Vw1` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Vw1` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Vw1` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Vw1` | `voltage_source` | `SchemaVersion` | `1` |
| `Vw1` | `voltage_source` | `dc_voltage` | `0 V` |
| `Vw1` | `voltage_source` | `ac_voltage` | `0 V` |
| `Vw1` | `voltage_source` | `ac_shift` | `0 rad` |
| `Vw1` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Vw1` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Vw1` | `voltage_source` | `PSD` | `4e-18 V^2/Hz` |
| `Vw1` | `voltage_source` | `sample_time` | `1e-5 s` |
| `Vw1` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Vw1` | `voltage_source` | `user_seed` | `1220 1` |
| `Vw1` | `voltage_source` | `auto_seed` | `3191729647 1` |
| `Vw1` | `voltage_source` | `i` | `0 A` |
| `Vw1` | `voltage_source` | `v` | `0 V` |
| `Vw2` | `voltage_source` | `BlockRotation` | `270` |
| `Vw2` | `voltage_source` | `BlockMirror` | `on` |
| `Vw2` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Vw2` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Vw2` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Vw2` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Vw2` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Vw2` | `voltage_source` | `SchemaVersion` | `1` |
| `Vw2` | `voltage_source` | `dc_voltage` | `0 V` |
| `Vw2` | `voltage_source` | `ac_voltage` | `0 V` |
| `Vw2` | `voltage_source` | `ac_shift` | `0 rad` |
| `Vw2` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Vw2` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Vw2` | `voltage_source` | `PSD` | `3.6e-17 V^2/Hz` |
| `Vw2` | `voltage_source` | `sample_time` | `1e-5 s` |
| `Vw2` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Vw2` | `voltage_source` | `user_seed` | `1240 1` |
| `Vw2` | `voltage_source` | `auto_seed` | `1361931897 1` |
| `Vw2` | `voltage_source` | `i` | `0 A` |
| `Vw2` | `voltage_source` | `v` | `0 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (70 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `C1_1` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `C1_10` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `C1_2` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 4 | `C1_3` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 5 | `C1_4` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 6 | `C1_5` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 7 | `C1_6` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 8 | `C1_7` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 9 | `C1_8` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 10 | `C1_9` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 11 | `C2_1` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 12 | `C2_10` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 13 | `C2_2` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 14 | `C2_3` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 15 | `C2_4` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 16 | `C2_5` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 17 | `C2_6` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 18 | `C2_7` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 19 | `C2_8` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 20 | `C2_9` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 21 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 22 | `I1_1` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 23 | `I1_10` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 24 | `I1_2` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 25 | `I1_3` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 26 | `I1_4` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 27 | `I1_5` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 28 | `I1_6` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 29 | `I1_7` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 30 | `I1_8` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 31 | `I1_9` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 32 | `I2_1` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 33 | `I2_10` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 34 | `I2_2` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 35 | `I2_3` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 36 | `I2_4` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 37 | `I2_5` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 38 | `I2_6` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 39 | `I2_7` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 40 | `I2_8` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 41 | `I2_9` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 42 | `PS2S_v1` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 43 | `PS2S_v2` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 44 | `R1_1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 45 | `R1_10` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 46 | `R1_2` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 47 | `R1_3` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 48 | `R1_4` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 49 | `R1_5` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 50 | `R1_6` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 51 | `R1_7` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 52 | `R1_8` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 53 | `R1_9` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 54 | `R2_1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 55 | `R2_10` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 56 | `R2_2` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 57 | `R2_3` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 58 | `R2_4` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 59 | `R2_5` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 60 | `R2_6` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 61 | `R2_7` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 62 | `R2_8` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 63 | `R2_9` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 64 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 65 | `VS_v1` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 66 | `VS_v2` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 67 | `Vw1` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 68 | `Vw2` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 69 | `log_v1` | `ToWorkspace` | `ToWorkspace` | — |
| 70 | `log_v2` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `C1_1` — `capacitor`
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

#### 2. `C1_10` — `capacitor`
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

#### 3. `C1_2` — `capacitor`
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

#### 4. `C1_3` — `capacitor`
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

#### 5. `C1_4` — `capacitor`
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

#### 6. `C1_5` — `capacitor`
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

#### 7. `C1_6` — `capacitor`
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

#### 8. `C1_7` — `capacitor`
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

#### 9. `C1_8` — `capacitor`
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

#### 10. `C1_9` — `capacitor`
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

#### 11. `C2_1` — `capacitor`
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

#### 12. `C2_10` — `capacitor`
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

#### 13. `C2_2` — `capacitor`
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

#### 14. `C2_3` — `capacitor`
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

#### 15. `C2_4` — `capacitor`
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

#### 16. `C2_5` — `capacitor`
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

#### 17. `C2_6` — `capacitor`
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

#### 18. `C2_7` — `capacitor`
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

#### 19. `C2_8` — `capacitor`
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

#### 20. `C2_9` — `capacitor`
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

#### 21. `GND` — `reference`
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

#### 22. `I1_1` — `current_source`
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
| `PSD` | `5.86348479104e-21 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1221 1` |
| `auto_seed` | `1684602222 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 23. `I1_10` — `current_source`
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
| `PSD` | `1.85419669654e-25 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1230 1` |
| `auto_seed` | `2984266212 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 24. `I1_2` — `current_source`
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
| `PSD` | `1.85419669654e-21 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1222 1` |
| `auto_seed` | `2815256101 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 25. `I1_3` — `current_source`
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
| `PSD` | `5.86348479104e-22 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1223 1` |
| `auto_seed` | `735241226 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 26. `I1_4` — `current_source`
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
| `PSD` | `1.85419669654e-22 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1224 1` |
| `auto_seed` | `3032444857 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 27. `I1_5` — `current_source`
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
| `PSD` | `5.86348479104e-23 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1225 1` |
| `auto_seed` | `136721035 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 28. `I1_6` — `current_source`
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
| `PSD` | `1.85419669654e-23 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1226 1` |
| `auto_seed` | `1189375164 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 29. `I1_7` — `current_source`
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
| `PSD` | `5.86348479104e-24 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1227 1` |
| `auto_seed` | `198304613 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 30. `I1_8` — `current_source`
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
| `PSD` | `1.85419669654e-24 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1228 1` |
| `auto_seed` | `417177824 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 31. `I1_9` — `current_source`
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
| `PSD` | `5.86348479104e-25 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1229 1` |
| `auto_seed` | `3536724442 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 32. `I2_1` — `current_source`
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
| `PSD` | `5.27713631193e-22 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1241 1` |
| `auto_seed` | `4081172623 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 33. `I2_10` — `current_source`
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
| `PSD` | `1.66877702689e-26 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1250 1` |
| `auto_seed` | `2775893241 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 34. `I2_2` — `current_source`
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
| `PSD` | `1.66877702689e-22 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1242 1` |
| `auto_seed` | `147944790 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 35. `I2_3` — `current_source`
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
| `PSD` | `5.27713631193e-23 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1243 1` |
| `auto_seed` | `1884392676 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 36. `I2_4` — `current_source`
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
| `PSD` | `1.66877702689e-23 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1244 1` |
| `auto_seed` | `1638781095 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 37. `I2_5` — `current_source`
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
| `PSD` | `5.27713631193e-24 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1245 1` |
| `auto_seed` | `3287869569 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 38. `I2_6` — `current_source`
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
| `PSD` | `1.66877702689e-24 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1246 1` |
| `auto_seed` | `3415357569 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 39. `I2_7` — `current_source`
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
| `PSD` | `5.27713631193e-25 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1247 1` |
| `auto_seed` | `802611725 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 40. `I2_8` — `current_source`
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
| `PSD` | `1.66877702689e-25 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1248 1` |
| `auto_seed` | `2103522063 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 41. `I2_9` — `current_source`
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
| `PSD` | `5.27713631193e-26 A^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1249 1` |
| `auto_seed` | `1913778160 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 42. `PS2S_v1` — `PS-Simulink Converter`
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

#### 43. `PS2S_v2` — `PS-Simulink Converter`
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

#### 44. `R1_1` — `resistor`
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

#### 45. `R1_10` — `resistor`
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

#### 46. `R1_2` — `resistor`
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

#### 47. `R1_3` — `resistor`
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

#### 48. `R1_4` — `resistor`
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

#### 49. `R1_5` — `resistor`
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

#### 50. `R1_6` — `resistor`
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

#### 51. `R1_7` — `resistor`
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

#### 52. `R1_8` — `resistor`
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

#### 53. `R1_9` — `resistor`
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

#### 54. `R2_1` — `resistor`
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

#### 55. `R2_10` — `resistor`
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

#### 56. `R2_2` — `resistor`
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

#### 57. `R2_3` — `resistor`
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

#### 58. `R2_4` — `resistor`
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

#### 59. `R2_5` — `resistor`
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

#### 60. `R2_6` — `resistor`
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

#### 61. `R2_7` — `resistor`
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

#### 62. `R2_8` — `resistor`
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

#### 63. `R2_9` — `resistor`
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

#### 64. `Solver` — `Solver Configuration`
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

#### 65. `VS_v1` — `voltage`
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

#### 66. `VS_v2` — `voltage`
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

#### 67. `Vw1` — `voltage_source`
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
| `PSD` | `4e-18 V^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1220 1` |
| `auto_seed` | `3191729647 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 68. `Vw2` — `voltage_source`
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
| `PSD` | `3.6e-17 V^2/Hz` |
| `sample_time` | `1e-5 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1240 1` |
| `auto_seed` | `1361931897 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 69. `log_v1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 70. `log_v2` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v2` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `GND [V]` ↔ `Vw1 [n]`, `Vw2 [n]`, `VS_v1 [n]`, `VS_v2 [n]`, `Solver [rconn:1]`
2. Connect `VS_v2 [V]` ↔ `PS2S_v2 [lconn:1]`
3. Connect `I1_2 [p]` ↔ `R1_2 [n]`, `C1_3 [p]`, `C1_2 [n]`, `R1_3 [p]`, `I1_3 [n]`
4. Connect `C1_5 [n]` ↔ `I1_5 [p]`, `R1_5 [n]`, `C1_6 [p]`, `I1_6 [n]`, `R1_6 [p]`
5. Connect `Vw1 [p]` ↔ `R1_1 [p]`, `I1_1 [n]`, `C1_1 [p]`
6. Connect `R1_8 [n]` ↔ `I1_8 [p]`, `I1_9 [n]`, `R1_9 [p]`, `C1_8 [n]`, `C1_9 [p]`
7. Connect `C2_1 [n]` ↔ `I2_1 [p]`, `R2_2 [p]`, `I2_2 [n]`, `C2_2 [p]`, `R2_1 [n]`
8. Connect `Vw2 [p]` ↔ `C2_1 [p]`, `R2_1 [p]`, `I2_1 [n]`
9. Connect `R1_1 [n]` ↔ `I1_2 [n]`, `I1_1 [p]`, `C1_1 [n]`, `R1_2 [p]`, `C1_2 [p]`
10. Connect `C2_7 [n]` ↔ `I2_7 [p]`, `I2_8 [n]`, `C2_8 [p]`, `R2_7 [n]`, `R2_8 [p]`
11. Connect `I2_5 [p]` ↔ `R2_6 [p]`, `C2_5 [n]`, `C2_6 [p]`, `I2_6 [n]`, `R2_5 [n]`
12. Connect `R2_2 [n]` ↔ `I2_2 [p]`, `C2_2 [n]`, `C2_3 [p]`, `R2_3 [p]`, `I2_3 [n]`
13. Connect `C1_3 [n]` ↔ `I1_4 [n]`, `C1_4 [p]`, `R1_4 [p]`, `R1_3 [n]`, `I1_3 [p]`
14. Connect `R2_3 [n]` ↔ `C2_3 [n]`, `I2_3 [p]`, `R2_4 [p]`, `I2_4 [n]`, `C2_4 [p]`
15. Connect `R1_4 [n]` ↔ `R1_5 [p]`, `I1_5 [n]`, `C1_4 [n]`, `C1_5 [p]`, `I1_4 [p]`
16. Connect `I1_10 [p]` ↔ `VS_v1 [p]`, `R1_10 [n]`, `C1_10 [n]`
17. Connect `C2_4 [n]` ↔ `I2_4 [p]`, `C2_5 [p]`, `I2_5 [n]`, `R2_5 [p]`, `R2_4 [n]`
18. Connect `R1_6 [n]` ↔ `I1_7 [n]`, `C1_6 [n]`, `R1_7 [p]`, `C1_7 [p]`, `I1_6 [p]`
19. Connect `R2_6 [n]` ↔ `C2_6 [n]`, `I2_7 [n]`, `R2_7 [p]`, `I2_6 [p]`, `C2_7 [p]`
20. Connect `R1_7 [n]` ↔ `C1_7 [n]`, `I1_7 [p]`, `I1_8 [n]`, `C1_8 [p]`, `R1_8 [p]`
21. Connect `R2_8 [n]` ↔ `C2_8 [n]`, `I2_9 [n]`, `C2_9 [p]`, `I2_8 [p]`, `R2_9 [p]`
22. Connect `C1_9 [n]` ↔ `I1_9 [p]`, `I1_10 [n]`, `R1_9 [n]`, `C1_10 [p]`, `R1_10 [p]`
23. Connect `R2_9 [n]` ↔ `I2_9 [p]`, `I2_10 [n]`, `C2_9 [n]`, `C2_10 [p]`, `R2_10 [p]`
24. Connect `I2_10 [p]` ↔ `VS_v2 [p]`, `R2_10 [n]`, `C2_10 [n]`
25. Connect `VS_v1 [V]` ↔ `PS2S_v1 [lconn:1]`

### Signal (Simulink) Connections

1. Route `PS2S_v2 [out:1]` → `log_v2 [in:1]`
2. Route `PS2S_v1 [out:1]` → `log_v1 [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q8_24_flicker_opamp_choice.slx');
out = sim('q8_24_flicker_opamp_choice');
```

![Waveform for q8_24_flicker_opamp_choice](../../../../diagrams/waveforms/q8_24.png)
