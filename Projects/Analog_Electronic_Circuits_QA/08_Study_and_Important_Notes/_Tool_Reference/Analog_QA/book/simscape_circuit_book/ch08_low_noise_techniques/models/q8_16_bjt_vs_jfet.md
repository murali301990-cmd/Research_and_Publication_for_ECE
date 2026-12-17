# Q8.16 — q8_16_bjt_vs_jfet

- **Topic:** T8.4 Low-Noise Design with BJTs and JFETs; the BJT–FET Shootout
- **Circuit / Question:** For which source resistances should you choose a BJT input stage (e_n = 1 nV/√Hz, i_n = 1.8 pA/√Hz) and for which a JFET (e_n = 4 nV/√Hz, i_n = 5 fA/√Hz)?
- **Simulink Model File:** [`q8_16_bjt_vs_jfet.slx`](../../../../simulations/models/q8_16_bjt_vs_jfet.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch08.m`](../../../../simulations/make_waveforms_ch08.m) (`q16`)
- **Reference Waveform:** [`q8_16.png`](../../../../diagrams/waveforms/q8_16.png)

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
| `E11` | `voltage_source` | `BlockRotation` | `270` |
| `E11` | `voltage_source` | `BlockMirror` | `on` |
| `E11` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `E11` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `E11` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `E11` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `E11` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `E11` | `voltage_source` | `SchemaVersion` | `1` |
| `E11` | `voltage_source` | `dc_voltage` | `0 V` |
| `E11` | `voltage_source` | `ac_voltage` | `0 V` |
| `E11` | `voltage_source` | `ac_shift` | `0 rad` |
| `E11` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `E11` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `E11` | `voltage_source` | `PSD` | `1e-18 V^2/Hz` |
| `E11` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E11` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E11` | `voltage_source` | `user_seed` | `915 1` |
| `E11` | `voltage_source` | `auto_seed` | `1684602222 1` |
| `E11` | `voltage_source` | `i` | `0 A` |
| `E11` | `voltage_source` | `v` | `0 V` |
| `E12` | `voltage_source` | `BlockRotation` | `270` |
| `E12` | `voltage_source` | `BlockMirror` | `on` |
| `E12` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `E12` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `E12` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `E12` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `E12` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `E12` | `voltage_source` | `SchemaVersion` | `1` |
| `E12` | `voltage_source` | `dc_voltage` | `0 V` |
| `E12` | `voltage_source` | `ac_voltage` | `0 V` |
| `E12` | `voltage_source` | `ac_shift` | `0 rad` |
| `E12` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `E12` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `E12` | `voltage_source` | `PSD` | `1.6e-17 V^2/Hz` |
| `E12` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E12` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E12` | `voltage_source` | `user_seed` | `918 1` |
| `E12` | `voltage_source` | `auto_seed` | `3032444857 1` |
| `E12` | `voltage_source` | `i` | `0 A` |
| `E12` | `voltage_source` | `v` | `0 V` |
| `E21` | `voltage_source` | `BlockRotation` | `270` |
| `E21` | `voltage_source` | `BlockMirror` | `on` |
| `E21` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `E21` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `E21` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `E21` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `E21` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `E21` | `voltage_source` | `SchemaVersion` | `1` |
| `E21` | `voltage_source` | `dc_voltage` | `0 V` |
| `E21` | `voltage_source` | `ac_voltage` | `0 V` |
| `E21` | `voltage_source` | `ac_shift` | `0 rad` |
| `E21` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `E21` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `E21` | `voltage_source` | `PSD` | `1e-18 V^2/Hz` |
| `E21` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E21` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E21` | `voltage_source` | `user_seed` | `925 1` |
| `E21` | `voltage_source` | `auto_seed` | `198304613 1` |
| `E21` | `voltage_source` | `i` | `0 A` |
| `E21` | `voltage_source` | `v` | `0 V` |
| `E22` | `voltage_source` | `BlockRotation` | `270` |
| `E22` | `voltage_source` | `BlockMirror` | `on` |
| `E22` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `E22` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `E22` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `E22` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `E22` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `E22` | `voltage_source` | `SchemaVersion` | `1` |
| `E22` | `voltage_source` | `dc_voltage` | `0 V` |
| `E22` | `voltage_source` | `ac_voltage` | `0 V` |
| `E22` | `voltage_source` | `ac_shift` | `0 rad` |
| `E22` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `E22` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `E22` | `voltage_source` | `PSD` | `1.6e-17 V^2/Hz` |
| `E22` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E22` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E22` | `voltage_source` | `user_seed` | `928 1` |
| `E22` | `voltage_source` | `auto_seed` | `2984266212 1` |
| `E22` | `voltage_source` | `i` | `0 A` |
| `E22` | `voltage_source` | `v` | `0 V` |
| `E31` | `voltage_source` | `BlockRotation` | `270` |
| `E31` | `voltage_source` | `BlockMirror` | `on` |
| `E31` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `E31` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `E31` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `E31` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `E31` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `E31` | `voltage_source` | `SchemaVersion` | `1` |
| `E31` | `voltage_source` | `dc_voltage` | `0 V` |
| `E31` | `voltage_source` | `ac_voltage` | `0 V` |
| `E31` | `voltage_source` | `ac_shift` | `0 rad` |
| `E31` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `E31` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `E31` | `voltage_source` | `PSD` | `1e-18 V^2/Hz` |
| `E31` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E31` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E31` | `voltage_source` | `user_seed` | `935 1` |
| `E31` | `voltage_source` | `auto_seed` | `147944790 1` |
| `E31` | `voltage_source` | `i` | `0 A` |
| `E31` | `voltage_source` | `v` | `0 V` |
| `E32` | `voltage_source` | `BlockRotation` | `270` |
| `E32` | `voltage_source` | `BlockMirror` | `on` |
| `E32` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `E32` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `E32` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `E32` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `E32` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `E32` | `voltage_source` | `SchemaVersion` | `1` |
| `E32` | `voltage_source` | `dc_voltage` | `0 V` |
| `E32` | `voltage_source` | `ac_voltage` | `0 V` |
| `E32` | `voltage_source` | `ac_shift` | `0 rad` |
| `E32` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `E32` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `E32` | `voltage_source` | `PSD` | `1.6e-17 V^2/Hz` |
| `E32` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E32` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E32` | `voltage_source` | `user_seed` | `938 1` |
| `E32` | `voltage_source` | `auto_seed` | `3287869569 1` |
| `E32` | `voltage_source` | `i` | `0 A` |
| `E32` | `voltage_source` | `v` | `0 V` |
| `E41` | `voltage_source` | `BlockRotation` | `270` |
| `E41` | `voltage_source` | `BlockMirror` | `on` |
| `E41` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `E41` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `E41` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `E41` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `E41` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `E41` | `voltage_source` | `SchemaVersion` | `1` |
| `E41` | `voltage_source` | `dc_voltage` | `0 V` |
| `E41` | `voltage_source` | `ac_voltage` | `0 V` |
| `E41` | `voltage_source` | `ac_shift` | `0 rad` |
| `E41` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `E41` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `E41` | `voltage_source` | `PSD` | `1e-18 V^2/Hz` |
| `E41` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E41` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E41` | `voltage_source` | `user_seed` | `945 1` |
| `E41` | `voltage_source` | `auto_seed` | `2103522063 1` |
| `E41` | `voltage_source` | `i` | `0 A` |
| `E41` | `voltage_source` | `v` | `0 V` |
| `E42` | `voltage_source` | `BlockRotation` | `270` |
| `E42` | `voltage_source` | `BlockMirror` | `on` |
| `E42` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `E42` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `E42` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `E42` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `E42` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `E42` | `voltage_source` | `SchemaVersion` | `1` |
| `E42` | `voltage_source` | `dc_voltage` | `0 V` |
| `E42` | `voltage_source` | `ac_voltage` | `0 V` |
| `E42` | `voltage_source` | `ac_shift` | `0 rad` |
| `E42` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `E42` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `E42` | `voltage_source` | `PSD` | `1.6e-17 V^2/Hz` |
| `E42` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E42` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E42` | `voltage_source` | `user_seed` | `948 1` |
| `E42` | `voltage_source` | `auto_seed` | `3046698749 1` |
| `E42` | `voltage_source` | `i` | `0 A` |
| `E42` | `voltage_source` | `v` | `0 V` |
| `E51` | `voltage_source` | `BlockRotation` | `270` |
| `E51` | `voltage_source` | `BlockMirror` | `on` |
| `E51` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `E51` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `E51` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `E51` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `E51` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `E51` | `voltage_source` | `SchemaVersion` | `1` |
| `E51` | `voltage_source` | `dc_voltage` | `0 V` |
| `E51` | `voltage_source` | `ac_voltage` | `0 V` |
| `E51` | `voltage_source` | `ac_shift` | `0 rad` |
| `E51` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `E51` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `E51` | `voltage_source` | `PSD` | `1e-18 V^2/Hz` |
| `E51` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E51` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E51` | `voltage_source` | `user_seed` | `955 1` |
| `E51` | `voltage_source` | `auto_seed` | `2919300768 1` |
| `E51` | `voltage_source` | `i` | `0 A` |
| `E51` | `voltage_source` | `v` | `0 V` |
| `E52` | `voltage_source` | `BlockRotation` | `270` |
| `E52` | `voltage_source` | `BlockMirror` | `on` |
| `E52` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `E52` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `E52` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `E52` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `E52` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `E52` | `voltage_source` | `SchemaVersion` | `1` |
| `E52` | `voltage_source` | `dc_voltage` | `0 V` |
| `E52` | `voltage_source` | `ac_voltage` | `0 V` |
| `E52` | `voltage_source` | `ac_shift` | `0 rad` |
| `E52` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `E52` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `E52` | `voltage_source` | `PSD` | `1.6e-17 V^2/Hz` |
| `E52` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E52` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E52` | `voltage_source` | `user_seed` | `958 1` |
| `E52` | `voltage_source` | `auto_seed` | `511091151 1` |
| `E52` | `voltage_source` | `i` | `0 A` |
| `E52` | `voltage_source` | `v` | `0 V` |
| `E61` | `voltage_source` | `BlockRotation` | `270` |
| `E61` | `voltage_source` | `BlockMirror` | `on` |
| `E61` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `E61` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `E61` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `E61` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `E61` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `E61` | `voltage_source` | `SchemaVersion` | `1` |
| `E61` | `voltage_source` | `dc_voltage` | `0 V` |
| `E61` | `voltage_source` | `ac_voltage` | `0 V` |
| `E61` | `voltage_source` | `ac_shift` | `0 rad` |
| `E61` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `E61` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `E61` | `voltage_source` | `PSD` | `1e-18 V^2/Hz` |
| `E61` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E61` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E61` | `voltage_source` | `user_seed` | `965 1` |
| `E61` | `voltage_source` | `auto_seed` | `1461945564 1` |
| `E61` | `voltage_source` | `i` | `0 A` |
| `E61` | `voltage_source` | `v` | `0 V` |
| `E62` | `voltage_source` | `BlockRotation` | `270` |
| `E62` | `voltage_source` | `BlockMirror` | `on` |
| `E62` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `E62` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `E62` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `E62` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `E62` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `E62` | `voltage_source` | `SchemaVersion` | `1` |
| `E62` | `voltage_source` | `dc_voltage` | `0 V` |
| `E62` | `voltage_source` | `ac_voltage` | `0 V` |
| `E62` | `voltage_source` | `ac_shift` | `0 rad` |
| `E62` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `E62` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `E62` | `voltage_source` | `PSD` | `1.6e-17 V^2/Hz` |
| `E62` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E62` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E62` | `voltage_source` | `user_seed` | `968 1` |
| `E62` | `voltage_source` | `auto_seed` | `3226667450 1` |
| `E62` | `voltage_source` | `i` | `0 A` |
| `E62` | `voltage_source` | `v` | `0 V` |
| `I11` | `current_source` | `BlockRotation` | `270` |
| `I11` | `current_source` | `BlockMirror` | `on` |
| `I11` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I11` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I11` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I11` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I11` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I11` | `current_source` | `SchemaVersion` | `1` |
| `I11` | `current_source` | `dc_current` | `0 A` |
| `I11` | `current_source` | `ac_current` | `0 A` |
| `I11` | `current_source` | `ac_shift` | `0 rad` |
| `I11` | `current_source` | `ac_frequency` | `60 Hz` |
| `I11` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I11` | `current_source` | `PSD` | `3.24e-24 A^2/Hz` |
| `I11` | `current_source` | `sample_time` | `1e-05 s` |
| `I11` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I11` | `current_source` | `user_seed` | `914 1` |
| `I11` | `current_source` | `auto_seed` | `3191729647 1` |
| `I11` | `current_source` | `i` | `0 A` |
| `I11` | `current_source` | `v` | `0 V` |
| `I12` | `current_source` | `BlockRotation` | `270` |
| `I12` | `current_source` | `BlockMirror` | `on` |
| `I12` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I12` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I12` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I12` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I12` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I12` | `current_source` | `SchemaVersion` | `1` |
| `I12` | `current_source` | `dc_current` | `0 A` |
| `I12` | `current_source` | `ac_current` | `0 A` |
| `I12` | `current_source` | `ac_shift` | `0 rad` |
| `I12` | `current_source` | `ac_frequency` | `60 Hz` |
| `I12` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I12` | `current_source` | `PSD` | `2.5e-29 A^2/Hz` |
| `I12` | `current_source` | `sample_time` | `1e-05 s` |
| `I12` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I12` | `current_source` | `user_seed` | `917 1` |
| `I12` | `current_source` | `auto_seed` | `735241226 1` |
| `I12` | `current_source` | `i` | `0 A` |
| `I12` | `current_source` | `v` | `0 V` |
| `I21` | `current_source` | `BlockRotation` | `270` |
| `I21` | `current_source` | `BlockMirror` | `on` |
| `I21` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I21` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I21` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I21` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I21` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I21` | `current_source` | `SchemaVersion` | `1` |
| `I21` | `current_source` | `dc_current` | `0 A` |
| `I21` | `current_source` | `ac_current` | `0 A` |
| `I21` | `current_source` | `ac_shift` | `0 rad` |
| `I21` | `current_source` | `ac_frequency` | `60 Hz` |
| `I21` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I21` | `current_source` | `PSD` | `3.24e-24 A^2/Hz` |
| `I21` | `current_source` | `sample_time` | `1e-05 s` |
| `I21` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I21` | `current_source` | `user_seed` | `924 1` |
| `I21` | `current_source` | `auto_seed` | `1189375164 1` |
| `I21` | `current_source` | `i` | `0 A` |
| `I21` | `current_source` | `v` | `0 V` |
| `I22` | `current_source` | `BlockRotation` | `270` |
| `I22` | `current_source` | `BlockMirror` | `on` |
| `I22` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I22` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I22` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I22` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I22` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I22` | `current_source` | `SchemaVersion` | `1` |
| `I22` | `current_source` | `dc_current` | `0 A` |
| `I22` | `current_source` | `ac_current` | `0 A` |
| `I22` | `current_source` | `ac_shift` | `0 rad` |
| `I22` | `current_source` | `ac_frequency` | `60 Hz` |
| `I22` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I22` | `current_source` | `PSD` | `2.5e-29 A^2/Hz` |
| `I22` | `current_source` | `sample_time` | `1e-05 s` |
| `I22` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I22` | `current_source` | `user_seed` | `927 1` |
| `I22` | `current_source` | `auto_seed` | `3536724442 1` |
| `I22` | `current_source` | `i` | `0 A` |
| `I22` | `current_source` | `v` | `0 V` |
| `I31` | `current_source` | `BlockRotation` | `270` |
| `I31` | `current_source` | `BlockMirror` | `on` |
| `I31` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I31` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I31` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I31` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I31` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I31` | `current_source` | `SchemaVersion` | `1` |
| `I31` | `current_source` | `dc_current` | `0 A` |
| `I31` | `current_source` | `ac_current` | `0 A` |
| `I31` | `current_source` | `ac_shift` | `0 rad` |
| `I31` | `current_source` | `ac_frequency` | `60 Hz` |
| `I31` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I31` | `current_source` | `PSD` | `3.24e-24 A^2/Hz` |
| `I31` | `current_source` | `sample_time` | `1e-05 s` |
| `I31` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I31` | `current_source` | `user_seed` | `934 1` |
| `I31` | `current_source` | `auto_seed` | `4081172623 1` |
| `I31` | `current_source` | `i` | `0 A` |
| `I31` | `current_source` | `v` | `0 V` |
| `I32` | `current_source` | `BlockRotation` | `270` |
| `I32` | `current_source` | `BlockMirror` | `on` |
| `I32` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I32` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I32` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I32` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I32` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I32` | `current_source` | `SchemaVersion` | `1` |
| `I32` | `current_source` | `dc_current` | `0 A` |
| `I32` | `current_source` | `ac_current` | `0 A` |
| `I32` | `current_source` | `ac_shift` | `0 rad` |
| `I32` | `current_source` | `ac_frequency` | `60 Hz` |
| `I32` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I32` | `current_source` | `PSD` | `2.5e-29 A^2/Hz` |
| `I32` | `current_source` | `sample_time` | `1e-05 s` |
| `I32` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I32` | `current_source` | `user_seed` | `937 1` |
| `I32` | `current_source` | `auto_seed` | `1638781095 1` |
| `I32` | `current_source` | `i` | `0 A` |
| `I32` | `current_source` | `v` | `0 V` |
| `I41` | `current_source` | `BlockRotation` | `270` |
| `I41` | `current_source` | `BlockMirror` | `on` |
| `I41` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I41` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I41` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I41` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I41` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I41` | `current_source` | `SchemaVersion` | `1` |
| `I41` | `current_source` | `dc_current` | `0 A` |
| `I41` | `current_source` | `ac_current` | `0 A` |
| `I41` | `current_source` | `ac_shift` | `0 rad` |
| `I41` | `current_source` | `ac_frequency` | `60 Hz` |
| `I41` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I41` | `current_source` | `PSD` | `3.24e-24 A^2/Hz` |
| `I41` | `current_source` | `sample_time` | `1e-05 s` |
| `I41` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I41` | `current_source` | `user_seed` | `944 1` |
| `I41` | `current_source` | `auto_seed` | `802611725 1` |
| `I41` | `current_source` | `i` | `0 A` |
| `I41` | `current_source` | `v` | `0 V` |
| `I42` | `current_source` | `BlockRotation` | `270` |
| `I42` | `current_source` | `BlockMirror` | `on` |
| `I42` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I42` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I42` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I42` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I42` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I42` | `current_source` | `SchemaVersion` | `1` |
| `I42` | `current_source` | `dc_current` | `0 A` |
| `I42` | `current_source` | `ac_current` | `0 A` |
| `I42` | `current_source` | `ac_shift` | `0 rad` |
| `I42` | `current_source` | `ac_frequency` | `60 Hz` |
| `I42` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I42` | `current_source` | `PSD` | `2.5e-29 A^2/Hz` |
| `I42` | `current_source` | `sample_time` | `1e-05 s` |
| `I42` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I42` | `current_source` | `user_seed` | `947 1` |
| `I42` | `current_source` | `auto_seed` | `2775893241 1` |
| `I42` | `current_source` | `i` | `0 A` |
| `I42` | `current_source` | `v` | `0 V` |
| `I51` | `current_source` | `BlockRotation` | `270` |
| `I51` | `current_source` | `BlockMirror` | `on` |
| `I51` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I51` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I51` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I51` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I51` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I51` | `current_source` | `SchemaVersion` | `1` |
| `I51` | `current_source` | `dc_current` | `0 A` |
| `I51` | `current_source` | `ac_current` | `0 A` |
| `I51` | `current_source` | `ac_shift` | `0 rad` |
| `I51` | `current_source` | `ac_frequency` | `60 Hz` |
| `I51` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I51` | `current_source` | `PSD` | `3.24e-24 A^2/Hz` |
| `I51` | `current_source` | `sample_time` | `1e-05 s` |
| `I51` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I51` | `current_source` | `user_seed` | `954 1` |
| `I51` | `current_source` | `auto_seed` | `1185518679 1` |
| `I51` | `current_source` | `i` | `0 A` |
| `I51` | `current_source` | `v` | `0 V` |
| `I52` | `current_source` | `BlockRotation` | `270` |
| `I52` | `current_source` | `BlockMirror` | `on` |
| `I52` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I52` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I52` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I52` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I52` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I52` | `current_source` | `SchemaVersion` | `1` |
| `I52` | `current_source` | `dc_current` | `0 A` |
| `I52` | `current_source` | `ac_current` | `0 A` |
| `I52` | `current_source` | `ac_shift` | `0 rad` |
| `I52` | `current_source` | `ac_frequency` | `60 Hz` |
| `I52` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I52` | `current_source` | `PSD` | `2.5e-29 A^2/Hz` |
| `I52` | `current_source` | `sample_time` | `1e-05 s` |
| `I52` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I52` | `current_source` | `user_seed` | `957 1` |
| `I52` | `current_source` | `auto_seed` | `698412085 1` |
| `I52` | `current_source` | `i` | `0 A` |
| `I52` | `current_source` | `v` | `0 V` |
| `I61` | `current_source` | `BlockRotation` | `270` |
| `I61` | `current_source` | `BlockMirror` | `on` |
| `I61` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I61` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I61` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I61` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I61` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I61` | `current_source` | `SchemaVersion` | `1` |
| `I61` | `current_source` | `dc_current` | `0 A` |
| `I61` | `current_source` | `ac_current` | `0 A` |
| `I61` | `current_source` | `ac_shift` | `0 rad` |
| `I61` | `current_source` | `ac_frequency` | `60 Hz` |
| `I61` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I61` | `current_source` | `PSD` | `3.24e-24 A^2/Hz` |
| `I61` | `current_source` | `sample_time` | `1e-05 s` |
| `I61` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I61` | `current_source` | `user_seed` | `964 1` |
| `I61` | `current_source` | `auto_seed` | `4122068914 1` |
| `I61` | `current_source` | `i` | `0 A` |
| `I61` | `current_source` | `v` | `0 V` |
| `I62` | `current_source` | `BlockRotation` | `270` |
| `I62` | `current_source` | `BlockMirror` | `on` |
| `I62` | `current_source` | `LibraryVersion` | `26002000.3` |
| `I62` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `I62` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `I62` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `I62` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `I62` | `current_source` | `SchemaVersion` | `1` |
| `I62` | `current_source` | `dc_current` | `0 A` |
| `I62` | `current_source` | `ac_current` | `0 A` |
| `I62` | `current_source` | `ac_shift` | `0 rad` |
| `I62` | `current_source` | `ac_frequency` | `60 Hz` |
| `I62` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `I62` | `current_source` | `PSD` | `2.5e-29 A^2/Hz` |
| `I62` | `current_source` | `sample_time` | `1e-05 s` |
| `I62` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I62` | `current_source` | `user_seed` | `967 1` |
| `I62` | `current_source` | `auto_seed` | `961264961 1` |
| `I62` | `current_source` | `i` | `0 A` |
| `I62` | `current_source` | `v` | `0 V` |
| `R11n` | `voltage_source` | `BlockRotation` | `270` |
| `R11n` | `voltage_source` | `BlockMirror` | `on` |
| `R11n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R11n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R11n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R11n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R11n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R11n` | `voltage_source` | `SchemaVersion` | `1` |
| `R11n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R11n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R11n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R11n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R11n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R11n` | `voltage_source` | `PSD` | `1.6465619974e-18 V^2/Hz` |
| `R11n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R11n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R11n` | `voltage_source` | `user_seed` | `913 1` |
| `R11n` | `voltage_source` | `auto_seed` | `3254469079 1` |
| `R11n` | `voltage_source` | `i` | `0 A` |
| `R11n` | `voltage_source` | `v` | `0 V` |
| `R12n` | `voltage_source` | `BlockRotation` | `270` |
| `R12n` | `voltage_source` | `BlockMirror` | `on` |
| `R12n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R12n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R12n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R12n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R12n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R12n` | `voltage_source` | `SchemaVersion` | `1` |
| `R12n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R12n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R12n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R12n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R12n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R12n` | `voltage_source` | `PSD` | `1.6465619974e-18 V^2/Hz` |
| `R12n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R12n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R12n` | `voltage_source` | `user_seed` | `916 1` |
| `R12n` | `voltage_source` | `auto_seed` | `2815256101 1` |
| `R12n` | `voltage_source` | `i` | `0 A` |
| `R12n` | `voltage_source` | `v` | `0 V` |
| `R21n` | `voltage_source` | `BlockRotation` | `270` |
| `R21n` | `voltage_source` | `BlockMirror` | `on` |
| `R21n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R21n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R21n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R21n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R21n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R21n` | `voltage_source` | `SchemaVersion` | `1` |
| `R21n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R21n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R21n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R21n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R21n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R21n` | `voltage_source` | `PSD` | `1.6465619974e-17 V^2/Hz` |
| `R21n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R21n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R21n` | `voltage_source` | `user_seed` | `923 1` |
| `R21n` | `voltage_source` | `auto_seed` | `136721035 1` |
| `R21n` | `voltage_source` | `i` | `0 A` |
| `R21n` | `voltage_source` | `v` | `0 V` |
| `R22n` | `voltage_source` | `BlockRotation` | `270` |
| `R22n` | `voltage_source` | `BlockMirror` | `on` |
| `R22n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R22n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R22n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R22n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R22n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R22n` | `voltage_source` | `SchemaVersion` | `1` |
| `R22n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R22n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R22n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R22n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R22n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R22n` | `voltage_source` | `PSD` | `1.6465619974e-17 V^2/Hz` |
| `R22n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R22n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R22n` | `voltage_source` | `user_seed` | `926 1` |
| `R22n` | `voltage_source` | `auto_seed` | `417177824 1` |
| `R22n` | `voltage_source` | `i` | `0 A` |
| `R22n` | `voltage_source` | `v` | `0 V` |
| `R31n` | `voltage_source` | `BlockRotation` | `270` |
| `R31n` | `voltage_source` | `BlockMirror` | `on` |
| `R31n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R31n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R31n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R31n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R31n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R31n` | `voltage_source` | `SchemaVersion` | `1` |
| `R31n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R31n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R31n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R31n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R31n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R31n` | `voltage_source` | `PSD` | `1.6465619974e-16 V^2/Hz` |
| `R31n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R31n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R31n` | `voltage_source` | `user_seed` | `933 1` |
| `R31n` | `voltage_source` | `auto_seed` | `1361931897 1` |
| `R31n` | `voltage_source` | `i` | `0 A` |
| `R31n` | `voltage_source` | `v` | `0 V` |
| `R32n` | `voltage_source` | `BlockRotation` | `270` |
| `R32n` | `voltage_source` | `BlockMirror` | `on` |
| `R32n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R32n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R32n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R32n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R32n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R32n` | `voltage_source` | `SchemaVersion` | `1` |
| `R32n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R32n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R32n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R32n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R32n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R32n` | `voltage_source` | `PSD` | `1.6465619974e-16 V^2/Hz` |
| `R32n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R32n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R32n` | `voltage_source` | `user_seed` | `936 1` |
| `R32n` | `voltage_source` | `auto_seed` | `1884392676 1` |
| `R32n` | `voltage_source` | `i` | `0 A` |
| `R32n` | `voltage_source` | `v` | `0 V` |
| `R41n` | `voltage_source` | `BlockRotation` | `270` |
| `R41n` | `voltage_source` | `BlockMirror` | `on` |
| `R41n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R41n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R41n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R41n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R41n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R41n` | `voltage_source` | `SchemaVersion` | `1` |
| `R41n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R41n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R41n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R41n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R41n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R41n` | `voltage_source` | `PSD` | `1.6465619974e-15 V^2/Hz` |
| `R41n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R41n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R41n` | `voltage_source` | `user_seed` | `943 1` |
| `R41n` | `voltage_source` | `auto_seed` | `3415357569 1` |
| `R41n` | `voltage_source` | `i` | `0 A` |
| `R41n` | `voltage_source` | `v` | `0 V` |
| `R42n` | `voltage_source` | `BlockRotation` | `270` |
| `R42n` | `voltage_source` | `BlockMirror` | `on` |
| `R42n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R42n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R42n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R42n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R42n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R42n` | `voltage_source` | `SchemaVersion` | `1` |
| `R42n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R42n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R42n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R42n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R42n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R42n` | `voltage_source` | `PSD` | `1.6465619974e-15 V^2/Hz` |
| `R42n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R42n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R42n` | `voltage_source` | `user_seed` | `946 1` |
| `R42n` | `voltage_source` | `auto_seed` | `1913778160 1` |
| `R42n` | `voltage_source` | `i` | `0 A` |
| `R42n` | `voltage_source` | `v` | `0 V` |
| `R51n` | `voltage_source` | `BlockRotation` | `270` |
| `R51n` | `voltage_source` | `BlockMirror` | `on` |
| `R51n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R51n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R51n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R51n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R51n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R51n` | `voltage_source` | `SchemaVersion` | `1` |
| `R51n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R51n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R51n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R51n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R51n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R51n` | `voltage_source` | `PSD` | `1.6465619974e-14 V^2/Hz` |
| `R51n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R51n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R51n` | `voltage_source` | `user_seed` | `953 1` |
| `R51n` | `voltage_source` | `auto_seed` | `3241354618 1` |
| `R51n` | `voltage_source` | `i` | `0 A` |
| `R51n` | `voltage_source` | `v` | `0 V` |
| `R52n` | `voltage_source` | `BlockRotation` | `270` |
| `R52n` | `voltage_source` | `BlockMirror` | `on` |
| `R52n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R52n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R52n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R52n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R52n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R52n` | `voltage_source` | `SchemaVersion` | `1` |
| `R52n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R52n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R52n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R52n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R52n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R52n` | `voltage_source` | `PSD` | `1.6465619974e-14 V^2/Hz` |
| `R52n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R52n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R52n` | `voltage_source` | `user_seed` | `956 1` |
| `R52n` | `voltage_source` | `auto_seed` | `2813624503 1` |
| `R52n` | `voltage_source` | `i` | `0 A` |
| `R52n` | `voltage_source` | `v` | `0 V` |
| `R61n` | `voltage_source` | `BlockRotation` | `270` |
| `R61n` | `voltage_source` | `BlockMirror` | `on` |
| `R61n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R61n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R61n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R61n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R61n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R61n` | `voltage_source` | `SchemaVersion` | `1` |
| `R61n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R61n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R61n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R61n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R61n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R61n` | `voltage_source` | `PSD` | `1.6465619974e-13 V^2/Hz` |
| `R61n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R61n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R61n` | `voltage_source` | `user_seed` | `963 1` |
| `R61n` | `voltage_source` | `auto_seed` | `2140457305 1` |
| `R61n` | `voltage_source` | `i` | `0 A` |
| `R61n` | `voltage_source` | `v` | `0 V` |
| `R62n` | `voltage_source` | `BlockRotation` | `270` |
| `R62n` | `voltage_source` | `BlockMirror` | `on` |
| `R62n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R62n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R62n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R62n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R62n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R62n` | `voltage_source` | `SchemaVersion` | `1` |
| `R62n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R62n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R62n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R62n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R62n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R62n` | `voltage_source` | `PSD` | `1.6465619974e-13 V^2/Hz` |
| `R62n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R62n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R62n` | `voltage_source` | `user_seed` | `966 1` |
| `R62n` | `voltage_source` | `auto_seed` | `2513705850 1` |
| `R62n` | `voltage_source` | `i` | `0 A` |
| `R62n` | `voltage_source` | `v` | `0 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (86 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `E11` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 2 | `E12` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 3 | `E21` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 4 | `E22` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 5 | `E31` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 6 | `E32` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 7 | `E41` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 8 | `E42` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 9 | `E51` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 10 | `E52` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 11 | `E61` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 12 | `E62` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 13 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 14 | `I11` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 15 | `I12` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 16 | `I21` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 17 | `I22` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 18 | `I31` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 19 | `I32` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 20 | `I41` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 21 | `I42` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 22 | `I51` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 23 | `I52` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 24 | `I61` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 25 | `I62` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 26 | `PS2S_v11` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 27 | `PS2S_v12` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 28 | `PS2S_v21` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 29 | `PS2S_v22` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 30 | `PS2S_v31` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 31 | `PS2S_v32` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 32 | `PS2S_v41` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 33 | `PS2S_v42` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 34 | `PS2S_v51` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 35 | `PS2S_v52` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 36 | `PS2S_v61` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 37 | `PS2S_v62` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 38 | `R11` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 39 | `R11n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 40 | `R12` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 41 | `R12n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 42 | `R21` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 43 | `R21n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 44 | `R22` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 45 | `R22n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 46 | `R31` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 47 | `R31n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 48 | `R32` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 49 | `R32n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 50 | `R41` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 51 | `R41n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 52 | `R42` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 53 | `R42n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 54 | `R51` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 55 | `R51n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 56 | `R52` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 57 | `R52n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 58 | `R61` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 59 | `R61n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 60 | `R62` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 61 | `R62n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 62 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 63 | `VS_v11` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 64 | `VS_v12` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 65 | `VS_v21` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 66 | `VS_v22` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 67 | `VS_v31` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 68 | `VS_v32` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 69 | `VS_v41` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 70 | `VS_v42` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 71 | `VS_v51` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 72 | `VS_v52` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 73 | `VS_v61` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 74 | `VS_v62` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 75 | `log_v11` | `ToWorkspace` | `ToWorkspace` | — |
| 76 | `log_v12` | `ToWorkspace` | `ToWorkspace` | — |
| 77 | `log_v21` | `ToWorkspace` | `ToWorkspace` | — |
| 78 | `log_v22` | `ToWorkspace` | `ToWorkspace` | — |
| 79 | `log_v31` | `ToWorkspace` | `ToWorkspace` | — |
| 80 | `log_v32` | `ToWorkspace` | `ToWorkspace` | — |
| 81 | `log_v41` | `ToWorkspace` | `ToWorkspace` | — |
| 82 | `log_v42` | `ToWorkspace` | `ToWorkspace` | — |
| 83 | `log_v51` | `ToWorkspace` | `ToWorkspace` | — |
| 84 | `log_v52` | `ToWorkspace` | `ToWorkspace` | — |
| 85 | `log_v61` | `ToWorkspace` | `ToWorkspace` | — |
| 86 | `log_v62` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `E11` — `voltage_source`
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
| `user_seed` | `915 1` |
| `auto_seed` | `1684602222 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 2. `E12` — `voltage_source`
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
| `user_seed` | `918 1` |
| `auto_seed` | `3032444857 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 3. `E21` — `voltage_source`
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
| `user_seed` | `925 1` |
| `auto_seed` | `198304613 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 4. `E22` — `voltage_source`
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
| `user_seed` | `928 1` |
| `auto_seed` | `2984266212 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 5. `E31` — `voltage_source`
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
| `user_seed` | `935 1` |
| `auto_seed` | `147944790 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 6. `E32` — `voltage_source`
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
| `user_seed` | `938 1` |
| `auto_seed` | `3287869569 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 7. `E41` — `voltage_source`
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
| `user_seed` | `945 1` |
| `auto_seed` | `2103522063 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 8. `E42` — `voltage_source`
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
| `user_seed` | `948 1` |
| `auto_seed` | `3046698749 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 9. `E51` — `voltage_source`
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
| `user_seed` | `955 1` |
| `auto_seed` | `2919300768 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 10. `E52` — `voltage_source`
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
| `user_seed` | `958 1` |
| `auto_seed` | `511091151 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 11. `E61` — `voltage_source`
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
| `user_seed` | `965 1` |
| `auto_seed` | `1461945564 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 12. `E62` — `voltage_source`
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
| `user_seed` | `968 1` |
| `auto_seed` | `3226667450 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 13. `GND` — `reference`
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

#### 14. `I11` — `current_source`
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
| `PSD` | `3.24e-24 A^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `914 1` |
| `auto_seed` | `3191729647 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 15. `I12` — `current_source`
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
| `PSD` | `2.5e-29 A^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `917 1` |
| `auto_seed` | `735241226 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 16. `I21` — `current_source`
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
| `PSD` | `3.24e-24 A^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `924 1` |
| `auto_seed` | `1189375164 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 17. `I22` — `current_source`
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
| `PSD` | `2.5e-29 A^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `927 1` |
| `auto_seed` | `3536724442 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 18. `I31` — `current_source`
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
| `PSD` | `3.24e-24 A^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `934 1` |
| `auto_seed` | `4081172623 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 19. `I32` — `current_source`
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
| `PSD` | `2.5e-29 A^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `937 1` |
| `auto_seed` | `1638781095 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 20. `I41` — `current_source`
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
| `PSD` | `3.24e-24 A^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `944 1` |
| `auto_seed` | `802611725 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 21. `I42` — `current_source`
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
| `PSD` | `2.5e-29 A^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `947 1` |
| `auto_seed` | `2775893241 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 22. `I51` — `current_source`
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
| `PSD` | `3.24e-24 A^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `954 1` |
| `auto_seed` | `1185518679 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 23. `I52` — `current_source`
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
| `PSD` | `2.5e-29 A^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `957 1` |
| `auto_seed` | `698412085 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 24. `I61` — `current_source`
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
| `PSD` | `3.24e-24 A^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `964 1` |
| `auto_seed` | `4122068914 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 25. `I62` — `current_source`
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
| `PSD` | `2.5e-29 A^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `967 1` |
| `auto_seed` | `961264961 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 26. `PS2S_v11` — `PS-Simulink Converter`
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

#### 27. `PS2S_v12` — `PS-Simulink Converter`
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

#### 28. `PS2S_v21` — `PS-Simulink Converter`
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

#### 29. `PS2S_v22` — `PS-Simulink Converter`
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

#### 30. `PS2S_v31` — `PS-Simulink Converter`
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

#### 31. `PS2S_v32` — `PS-Simulink Converter`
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

#### 32. `PS2S_v41` — `PS-Simulink Converter`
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

#### 33. `PS2S_v42` — `PS-Simulink Converter`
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

#### 34. `PS2S_v51` — `PS-Simulink Converter`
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

#### 35. `PS2S_v52` — `PS-Simulink Converter`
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

#### 36. `PS2S_v61` — `PS-Simulink Converter`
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

#### 37. `PS2S_v62` — `PS-Simulink Converter`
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

#### 38. `R11` — `resistor`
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

#### 39. `R11n` — `voltage_source`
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
| `user_seed` | `913 1` |
| `auto_seed` | `3254469079 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 40. `R12` — `resistor`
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

#### 41. `R12n` — `voltage_source`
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
| `user_seed` | `916 1` |
| `auto_seed` | `2815256101 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 42. `R21` — `resistor`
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

#### 43. `R21n` — `voltage_source`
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
| `user_seed` | `923 1` |
| `auto_seed` | `136721035 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 44. `R22` — `resistor`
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

#### 45. `R22n` — `voltage_source`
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
| `user_seed` | `926 1` |
| `auto_seed` | `417177824 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 46. `R31` — `resistor`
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

#### 47. `R31n` — `voltage_source`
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
| `user_seed` | `933 1` |
| `auto_seed` | `1361931897 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 48. `R32` — `resistor`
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

#### 49. `R32n` — `voltage_source`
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
| `user_seed` | `936 1` |
| `auto_seed` | `1884392676 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 50. `R41` — `resistor`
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

#### 51. `R41n` — `voltage_source`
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
| `user_seed` | `943 1` |
| `auto_seed` | `3415357569 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 52. `R42` — `resistor`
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

#### 53. `R42n` — `voltage_source`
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
| `user_seed` | `946 1` |
| `auto_seed` | `1913778160 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 54. `R51` — `resistor`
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

#### 55. `R51n` — `voltage_source`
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
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `953 1` |
| `auto_seed` | `3241354618 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 56. `R52` — `resistor`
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

#### 57. `R52n` — `voltage_source`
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
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `956 1` |
| `auto_seed` | `2813624503 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 58. `R61` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `10000000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 59. `R61n` — `voltage_source`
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
| `PSD` | `1.6465619974e-13 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `963 1` |
| `auto_seed` | `2140457305 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 60. `R62` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `10000000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 61. `R62n` — `voltage_source`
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
| `PSD` | `1.6465619974e-13 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `966 1` |
| `auto_seed` | `2513705850 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 62. `Solver` — `Solver Configuration`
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

#### 63. `VS_v11` — `voltage`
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

#### 64. `VS_v12` — `voltage`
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

#### 65. `VS_v21` — `voltage`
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

#### 66. `VS_v22` — `voltage`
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

#### 67. `VS_v31` — `voltage`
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

#### 68. `VS_v32` — `voltage`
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

#### 69. `VS_v41` — `voltage`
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

#### 70. `VS_v42` — `voltage`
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

#### 71. `VS_v51` — `voltage`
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

#### 72. `VS_v52` — `voltage`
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

#### 73. `VS_v61` — `voltage`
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

#### 74. `VS_v62` — `voltage`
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

#### 75. `log_v11` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v11` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 76. `log_v12` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v12` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 77. `log_v21` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v21` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 78. `log_v22` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v22` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 79. `log_v31` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v31` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 80. `log_v32` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v32` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 81. `log_v41` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v41` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 82. `log_v42` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v42` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 83. `log_v51` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v51` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 84. `log_v52` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v52` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 85. `log_v61` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v61` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 86. `log_v62` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v62` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `VS_v61 [p]` ↔ `E61 [p]`
2. Connect `GND [V]` ↔ `I11 [n]`, `I12 [n]`, `VS_v12 [n]`, `I22 [n]`, `I31 [n]`, `I32 [n]`, `VS_v32 [n]`, `VS_v22 [n]`, `I41 [n]`, `VS_v41 [n]`, `I42 [n]`, `VS_v42 [n]`, `VS_v51 [n]`, `VS_v52 [n]`, `VS_v61 [n]`, `I61 [n]`, `I52 [n]`, `I51 [n]`, `Solver [rconn:1]`, `I62 [n]`, `VS_v11 [n]`, `VS_v62 [n]`, `VS_v31 [n]`, `R11n [n]`, `R21n [n]`, `I21 [n]`, `R12n [n]`, `R22n [n]`, `R41n [n]`, `R42n [n]`, `R51n [n]`, `VS_v21 [n]`, `R52n [n]`, `R61n [n]`, `R31n [n]`, `R62n [n]`, `R32n [n]`
3. Connect `VS_v12 [V]` ↔ `PS2S_v12 [lconn:1]`
4. Connect `VS_v32 [p]` ↔ `E32 [p]`
5. Connect `VS_v22 [V]` ↔ `PS2S_v22 [lconn:1]`
6. Connect `VS_v21 [p]` ↔ `E21 [p]`
7. Connect `VS_v41 [V]` ↔ `PS2S_v41 [lconn:1]`
8. Connect `R42 [n]` ↔ `R42n [p]`
9. Connect `VS_v32 [V]` ↔ `PS2S_v32 [lconn:1]`
10. Connect `I32 [p]` ↔ `R32 [p]`, `E32 [n]`
11. Connect `VS_v41 [p]` ↔ `E41 [p]`
12. Connect `VS_v21 [V]` ↔ `PS2S_v21 [lconn:1]`
13. Connect `VS_v11 [V]` ↔ `PS2S_v11 [lconn:1]`
14. Connect `VS_v52 [V]` ↔ `PS2S_v52 [lconn:1]`
15. Connect `VS_v42 [V]` ↔ `PS2S_v42 [lconn:1]`
16. Connect `R41 [n]` ↔ `R41n [p]`
17. Connect `R12 [n]` ↔ `R12n [p]`
18. Connect `VS_v31 [V]` ↔ `PS2S_v31 [lconn:1]`
19. Connect `VS_v51 [V]` ↔ `PS2S_v51 [lconn:1]`
20. Connect `VS_v62 [V]` ↔ `PS2S_v62 [lconn:1]`
21. Connect `VS_v61 [V]` ↔ `PS2S_v61 [lconn:1]`
22. Connect `I12 [p]` ↔ `R12 [p]`, `E12 [n]`
23. Connect `R21 [n]` ↔ `R21n [p]`
24. Connect `VS_v31 [p]` ↔ `E31 [p]`
25. Connect `I21 [p]` ↔ `R21 [p]`, `E21 [n]`
26. Connect `VS_v22 [p]` ↔ `E22 [p]`
27. Connect `VS_v51 [p]` ↔ `E51 [p]`
28. Connect `I42 [p]` ↔ `R42 [p]`, `E42 [n]`
29. Connect `I41 [p]` ↔ `E41 [n]`, `R41 [p]`
30. Connect `I22 [p]` ↔ `E22 [n]`, `R22 [p]`
31. Connect `VS_v12 [p]` ↔ `E12 [p]`
32. Connect `VS_v11 [p]` ↔ `E11 [p]`
33. Connect `VS_v52 [p]` ↔ `E52 [p]`
34. Connect `I11 [p]` ↔ `R11 [p]`, `E11 [n]`
35. Connect `VS_v42 [p]` ↔ `E42 [p]`
36. Connect `I62 [p]` ↔ `R62 [p]`, `E62 [n]`
37. Connect `I31 [p]` ↔ `R31 [p]`, `E31 [n]`
38. Connect `I52 [p]` ↔ `E52 [n]`, `R52 [p]`
39. Connect `I51 [p]` ↔ `R51 [p]`, `E51 [n]`
40. Connect `I61 [p]` ↔ `E61 [n]`, `R61 [p]`
41. Connect `VS_v62 [p]` ↔ `E62 [p]`
42. Connect `R32 [n]` ↔ `R32n [p]`
43. Connect `R51 [n]` ↔ `R51n [p]`
44. Connect `R22 [n]` ↔ `R22n [p]`
45. Connect `R11 [n]` ↔ `R11n [p]`
46. Connect `R62 [n]` ↔ `R62n [p]`
47. Connect `R61 [n]` ↔ `R61n [p]`
48. Connect `R31 [n]` ↔ `R31n [p]`
49. Connect `R52 [n]` ↔ `R52n [p]`

### Signal (Simulink) Connections

1. Route `PS2S_v31 [out:1]` → `log_v31 [in:1]`
2. Route `PS2S_v32 [out:1]` → `log_v32 [in:1]`
3. Route `PS2S_v41 [out:1]` → `log_v41 [in:1]`
4. Route `PS2S_v61 [out:1]` → `log_v61 [in:1]`
5. Route `PS2S_v51 [out:1]` → `log_v51 [in:1]`
6. Route `PS2S_v42 [out:1]` → `log_v42 [in:1]`
7. Route `PS2S_v21 [out:1]` → `log_v21 [in:1]`
8. Route `PS2S_v22 [out:1]` → `log_v22 [in:1]`
9. Route `PS2S_v52 [out:1]` → `log_v52 [in:1]`
10. Route `PS2S_v12 [out:1]` → `log_v12 [in:1]`
11. Route `PS2S_v11 [out:1]` → `log_v11 [in:1]`
12. Route `PS2S_v62 [out:1]` → `log_v62 [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q8_16_bjt_vs_jfet.slx');
out = sim('q8_16_bjt_vs_jfet');
```

![Waveform for q8_16_bjt_vs_jfet](../../../../diagrams/waveforms/q8_16.png)
