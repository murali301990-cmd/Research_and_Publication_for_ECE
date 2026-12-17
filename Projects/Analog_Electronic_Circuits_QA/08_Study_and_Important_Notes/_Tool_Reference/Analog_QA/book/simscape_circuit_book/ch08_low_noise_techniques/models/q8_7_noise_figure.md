# Q8.7 — q8_7_noise_figure

- **Topic:** T8.2 SNR, Noise Figure and Noise Temperature
- **Circuit / Question:** An amplifier has e_n = 4 nV/√Hz and i_n = 1 pA/√Hz. How does its noise figure vary with source resistance, where is it best, and why is it worse at both ends?
- **Simulink Model File:** [`q8_7_noise_figure.slx`](../../../../simulations/models/q8_7_noise_figure.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch08.m`](../../../../simulations/make_waveforms_ch08.m) (`q7`)
- **Reference Waveform:** [`q8_7.png`](../../../../diagrams/waveforms/q8_7.png)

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
| `E11` | `voltage_source` | `PSD` | `1.6e-17 V^2/Hz` |
| `E11` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E11` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E11` | `voltage_source` | `user_seed` | `301 1` |
| `E11` | `voltage_source` | `auto_seed` | `3922919431 1` |
| `E11` | `voltage_source` | `i` | `0 A` |
| `E11` | `voltage_source` | `v` | `0 V` |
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
| `E21` | `voltage_source` | `PSD` | `1.6e-17 V^2/Hz` |
| `E21` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E21` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E21` | `voltage_source` | `user_seed` | `302 1` |
| `E21` | `voltage_source` | `auto_seed` | `2348838240 1` |
| `E21` | `voltage_source` | `i` | `0 A` |
| `E21` | `voltage_source` | `v` | `0 V` |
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
| `E31` | `voltage_source` | `PSD` | `1.6e-17 V^2/Hz` |
| `E31` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E31` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E31` | `voltage_source` | `user_seed` | `303 1` |
| `E31` | `voltage_source` | `auto_seed` | `4168664255 1` |
| `E31` | `voltage_source` | `i` | `0 A` |
| `E31` | `voltage_source` | `v` | `0 V` |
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
| `E41` | `voltage_source` | `PSD` | `1.6e-17 V^2/Hz` |
| `E41` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E41` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E41` | `voltage_source` | `user_seed` | `304 1` |
| `E41` | `voltage_source` | `auto_seed` | `609397185 1` |
| `E41` | `voltage_source` | `i` | `0 A` |
| `E41` | `voltage_source` | `v` | `0 V` |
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
| `E51` | `voltage_source` | `PSD` | `1.6e-17 V^2/Hz` |
| `E51` | `voltage_source` | `sample_time` | `1e-05 s` |
| `E51` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `E51` | `voltage_source` | `user_seed` | `305 1` |
| `E51` | `voltage_source` | `auto_seed` | `4120988592 1` |
| `E51` | `voltage_source` | `i` | `0 A` |
| `E51` | `voltage_source` | `v` | `0 V` |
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
| `I11` | `current_source` | `PSD` | `1e-24 A^2/Hz` |
| `I11` | `current_source` | `sample_time` | `1e-05 s` |
| `I11` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I11` | `current_source` | `user_seed` | `201 1` |
| `I11` | `current_source` | `auto_seed` | `545404223 1` |
| `I11` | `current_source` | `i` | `0 A` |
| `I11` | `current_source` | `v` | `0 V` |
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
| `I21` | `current_source` | `PSD` | `1e-24 A^2/Hz` |
| `I21` | `current_source` | `sample_time` | `1e-05 s` |
| `I21` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I21` | `current_source` | `user_seed` | `202 1` |
| `I21` | `current_source` | `auto_seed` | `1196140742 1` |
| `I21` | `current_source` | `i` | `0 A` |
| `I21` | `current_source` | `v` | `0 V` |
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
| `I31` | `current_source` | `PSD` | `1e-24 A^2/Hz` |
| `I31` | `current_source` | `sample_time` | `1e-05 s` |
| `I31` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I31` | `current_source` | `user_seed` | `203 1` |
| `I31` | `current_source` | `auto_seed` | `676943032 1` |
| `I31` | `current_source` | `i` | `0 A` |
| `I31` | `current_source` | `v` | `0 V` |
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
| `I41` | `current_source` | `PSD` | `1e-24 A^2/Hz` |
| `I41` | `current_source` | `sample_time` | `1e-05 s` |
| `I41` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I41` | `current_source` | `user_seed` | `204 1` |
| `I41` | `current_source` | `auto_seed` | `3437178441 1` |
| `I41` | `current_source` | `i` | `0 A` |
| `I41` | `current_source` | `v` | `0 V` |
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
| `I51` | `current_source` | `PSD` | `1e-24 A^2/Hz` |
| `I51` | `current_source` | `sample_time` | `1e-05 s` |
| `I51` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `I51` | `current_source` | `user_seed` | `205 1` |
| `I51` | `current_source` | `auto_seed` | `3402504572 1` |
| `I51` | `current_source` | `i` | `0 A` |
| `I51` | `current_source` | `v` | `0 V` |
| `R10n` | `voltage_source` | `BlockRotation` | `270` |
| `R10n` | `voltage_source` | `BlockMirror` | `on` |
| `R10n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R10n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R10n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R10n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R10n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R10n` | `voltage_source` | `SchemaVersion` | `1` |
| `R10n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R10n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R10n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R10n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R10n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R10n` | `voltage_source` | `PSD` | `1.6465619974e-18 V^2/Hz` |
| `R10n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R10n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R10n` | `voltage_source` | `user_seed` | `102 1` |
| `R10n` | `voltage_source` | `auto_seed` | `3499211588 1` |
| `R10n` | `voltage_source` | `i` | `0 A` |
| `R10n` | `voltage_source` | `v` | `0 V` |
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
| `R11n` | `voltage_source` | `user_seed` | `103 1` |
| `R11n` | `voltage_source` | `auto_seed` | `3890346746 1` |
| `R11n` | `voltage_source` | `i` | `0 A` |
| `R11n` | `voltage_source` | `v` | `0 V` |
| `R20n` | `voltage_source` | `BlockRotation` | `270` |
| `R20n` | `voltage_source` | `BlockMirror` | `on` |
| `R20n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R20n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R20n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R20n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R20n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R20n` | `voltage_source` | `SchemaVersion` | `1` |
| `R20n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R20n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R20n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R20n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R20n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R20n` | `voltage_source` | `PSD` | `1.6465619974e-17 V^2/Hz` |
| `R20n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R20n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R20n` | `voltage_source` | `user_seed` | `104 1` |
| `R20n` | `voltage_source` | `auto_seed` | `2715962282 1` |
| `R20n` | `voltage_source` | `i` | `0 A` |
| `R20n` | `voltage_source` | `v` | `0 V` |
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
| `R21n` | `voltage_source` | `user_seed` | `105 1` |
| `R21n` | `voltage_source` | `auto_seed` | `418932850 1` |
| `R21n` | `voltage_source` | `i` | `0 A` |
| `R21n` | `voltage_source` | `v` | `0 V` |
| `R30n` | `voltage_source` | `BlockRotation` | `270` |
| `R30n` | `voltage_source` | `BlockMirror` | `on` |
| `R30n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R30n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R30n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R30n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R30n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R30n` | `voltage_source` | `SchemaVersion` | `1` |
| `R30n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R30n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R30n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R30n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R30n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R30n` | `voltage_source` | `PSD` | `6.5862479896e-17 V^2/Hz` |
| `R30n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R30n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R30n` | `voltage_source` | `user_seed` | `106 1` |
| `R30n` | `voltage_source` | `auto_seed` | `4112460543 1` |
| `R30n` | `voltage_source` | `i` | `0 A` |
| `R30n` | `voltage_source` | `v` | `0 V` |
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
| `R31n` | `voltage_source` | `PSD` | `6.5862479896e-17 V^2/Hz` |
| `R31n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R31n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R31n` | `voltage_source` | `user_seed` | `107 1` |
| `R31n` | `voltage_source` | `auto_seed` | `4144164703 1` |
| `R31n` | `voltage_source` | `i` | `0 A` |
| `R31n` | `voltage_source` | `v` | `0 V` |
| `R40n` | `voltage_source` | `BlockRotation` | `270` |
| `R40n` | `voltage_source` | `BlockMirror` | `on` |
| `R40n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R40n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R40n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R40n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R40n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R40n` | `voltage_source` | `SchemaVersion` | `1` |
| `R40n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R40n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R40n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R40n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R40n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R40n` | `voltage_source` | `PSD` | `3.2931239948e-16 V^2/Hz` |
| `R40n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R40n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R40n` | `voltage_source` | `user_seed` | `108 1` |
| `R40n` | `voltage_source` | `auto_seed` | `4111000739 1` |
| `R40n` | `voltage_source` | `i` | `0 A` |
| `R40n` | `voltage_source` | `v` | `0 V` |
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
| `R41n` | `voltage_source` | `PSD` | `3.2931239948e-16 V^2/Hz` |
| `R41n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R41n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R41n` | `voltage_source` | `user_seed` | `109 1` |
| `R41n` | `voltage_source` | `auto_seed` | `2084672538 1` |
| `R41n` | `voltage_source` | `i` | `0 A` |
| `R41n` | `voltage_source` | `v` | `0 V` |
| `R50n` | `voltage_source` | `BlockRotation` | `270` |
| `R50n` | `voltage_source` | `BlockMirror` | `on` |
| `R50n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R50n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R50n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R50n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R50n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R50n` | `voltage_source` | `SchemaVersion` | `1` |
| `R50n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R50n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R50n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R50n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R50n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R50n` | `voltage_source` | `PSD` | `1.6465619974e-15 V^2/Hz` |
| `R50n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R50n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R50n` | `voltage_source` | `user_seed` | `110 1` |
| `R50n` | `voltage_source` | `auto_seed` | `1811450916 1` |
| `R50n` | `voltage_source` | `i` | `0 A` |
| `R50n` | `voltage_source` | `v` | `0 V` |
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
| `R51n` | `voltage_source` | `PSD` | `1.6465619974e-15 V^2/Hz` |
| `R51n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R51n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R51n` | `voltage_source` | `user_seed` | `111 1` |
| `R51n` | `voltage_source` | `auto_seed` | `3933054132 1` |
| `R51n` | `voltage_source` | `i` | `0 A` |
| `R51n` | `voltage_source` | `v` | `0 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (62 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `E11` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 2 | `E21` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 3 | `E31` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 4 | `E41` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 5 | `E51` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 6 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 7 | `I11` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 8 | `I21` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 9 | `I31` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 10 | `I41` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 11 | `I51` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 12 | `PS2S_v10` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 13 | `PS2S_v11` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 14 | `PS2S_v20` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 15 | `PS2S_v21` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 16 | `PS2S_v30` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 17 | `PS2S_v31` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 18 | `PS2S_v40` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 19 | `PS2S_v41` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 20 | `PS2S_v50` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 21 | `PS2S_v51` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 22 | `R10` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 23 | `R10n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 24 | `R11` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 25 | `R11n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 26 | `R20` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 27 | `R20n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 28 | `R21` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 29 | `R21n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 30 | `R30` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 31 | `R30n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 32 | `R31` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 33 | `R31n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 34 | `R40` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 35 | `R40n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 36 | `R41` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 37 | `R41n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 38 | `R50` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 39 | `R50n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 40 | `R51` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 41 | `R51n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 42 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 43 | `VS_v10` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 44 | `VS_v11` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 45 | `VS_v20` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 46 | `VS_v21` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 47 | `VS_v30` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 48 | `VS_v31` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 49 | `VS_v40` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 50 | `VS_v41` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 51 | `VS_v50` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 52 | `VS_v51` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 53 | `log_v10` | `ToWorkspace` | `ToWorkspace` | — |
| 54 | `log_v11` | `ToWorkspace` | `ToWorkspace` | — |
| 55 | `log_v20` | `ToWorkspace` | `ToWorkspace` | — |
| 56 | `log_v21` | `ToWorkspace` | `ToWorkspace` | — |
| 57 | `log_v30` | `ToWorkspace` | `ToWorkspace` | — |
| 58 | `log_v31` | `ToWorkspace` | `ToWorkspace` | — |
| 59 | `log_v40` | `ToWorkspace` | `ToWorkspace` | — |
| 60 | `log_v41` | `ToWorkspace` | `ToWorkspace` | — |
| 61 | `log_v50` | `ToWorkspace` | `ToWorkspace` | — |
| 62 | `log_v51` | `ToWorkspace` | `ToWorkspace` | — |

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
| `PSD` | `1.6e-17 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `301 1` |
| `auto_seed` | `3922919431 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 2. `E21` — `voltage_source`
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
| `user_seed` | `302 1` |
| `auto_seed` | `2348838240 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 3. `E31` — `voltage_source`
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
| `user_seed` | `303 1` |
| `auto_seed` | `4168664255 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 4. `E41` — `voltage_source`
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
| `user_seed` | `304 1` |
| `auto_seed` | `609397185 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 5. `E51` — `voltage_source`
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
| `user_seed` | `305 1` |
| `auto_seed` | `4120988592 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 6. `GND` — `reference`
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

#### 7. `I11` — `current_source`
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
| `user_seed` | `201 1` |
| `auto_seed` | `545404223 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 8. `I21` — `current_source`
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
| `user_seed` | `202 1` |
| `auto_seed` | `1196140742 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 9. `I31` — `current_source`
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
| `user_seed` | `203 1` |
| `auto_seed` | `676943032 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 10. `I41` — `current_source`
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
| `user_seed` | `204 1` |
| `auto_seed` | `3437178441 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 11. `I51` — `current_source`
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
| `user_seed` | `205 1` |
| `auto_seed` | `3402504572 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 12. `PS2S_v10` — `PS-Simulink Converter`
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

#### 13. `PS2S_v11` — `PS-Simulink Converter`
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

#### 14. `PS2S_v20` — `PS-Simulink Converter`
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

#### 15. `PS2S_v21` — `PS-Simulink Converter`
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

#### 16. `PS2S_v30` — `PS-Simulink Converter`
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

#### 17. `PS2S_v31` — `PS-Simulink Converter`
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

#### 18. `PS2S_v40` — `PS-Simulink Converter`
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

#### 19. `PS2S_v41` — `PS-Simulink Converter`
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

#### 20. `PS2S_v50` — `PS-Simulink Converter`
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

#### 21. `PS2S_v51` — `PS-Simulink Converter`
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

#### 22. `R10` — `resistor`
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

#### 23. `R10n` — `voltage_source`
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
| `user_seed` | `102 1` |
| `auto_seed` | `3499211588 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 24. `R11` — `resistor`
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

#### 25. `R11n` — `voltage_source`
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
| `user_seed` | `103 1` |
| `auto_seed` | `3890346746 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 26. `R20` — `resistor`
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

#### 27. `R20n` — `voltage_source`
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
| `user_seed` | `104 1` |
| `auto_seed` | `2715962282 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 28. `R21` — `resistor`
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

#### 29. `R21n` — `voltage_source`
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
| `user_seed` | `105 1` |
| `auto_seed` | `418932850 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 30. `R30` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `4000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 31. `R30n` — `voltage_source`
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
| `PSD` | `6.5862479896e-17 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `106 1` |
| `auto_seed` | `4112460543 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 32. `R31` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `4000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 33. `R31n` — `voltage_source`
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
| `PSD` | `6.5862479896e-17 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `107 1` |
| `auto_seed` | `4144164703 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 34. `R40` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `20000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 35. `R40n` — `voltage_source`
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
| `PSD` | `3.2931239948e-16 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `108 1` |
| `auto_seed` | `4111000739 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 36. `R41` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `20000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 37. `R41n` — `voltage_source`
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
| `PSD` | `3.2931239948e-16 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `109 1` |
| `auto_seed` | `2084672538 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 38. `R50` — `resistor`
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

#### 39. `R50n` — `voltage_source`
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
| `user_seed` | `110 1` |
| `auto_seed` | `1811450916 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 40. `R51` — `resistor`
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

#### 41. `R51n` — `voltage_source`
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
| `user_seed` | `111 1` |
| `auto_seed` | `3933054132 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 42. `Solver` — `Solver Configuration`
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

#### 43. `VS_v10` — `voltage`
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

#### 44. `VS_v11` — `voltage`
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

#### 45. `VS_v20` — `voltage`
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

#### 46. `VS_v21` — `voltage`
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

#### 47. `VS_v30` — `voltage`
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

#### 48. `VS_v31` — `voltage`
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

#### 49. `VS_v40` — `voltage`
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

#### 50. `VS_v41` — `voltage`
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

#### 51. `VS_v50` — `voltage`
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

#### 52. `VS_v51` — `voltage`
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

#### 53. `log_v10` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v10` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 54. `log_v11` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v11` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 55. `log_v20` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v20` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 56. `log_v21` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v21` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 57. `log_v30` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v30` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 58. `log_v31` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v31` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 59. `log_v40` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v40` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 60. `log_v41` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v41` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 61. `log_v50` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v50` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 62. `log_v51` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v51` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `GND [V]` ↔ `VS_v11 [n]`, `VS_v20 [n]`, `VS_v10 [n]`, `VS_v21 [n]`, `I31 [n]`, `VS_v31 [n]`, `VS_v40 [n]`, `VS_v41 [n]`, `I51 [n]`, `VS_v50 [n]`, `I11 [n]`, `VS_v51 [n]`, `I41 [n]`, `I21 [n]`, `Solver [rconn:1]`, `R11n [n]`, `R20n [n]`, `R30n [n]`, `R31n [n]`, `VS_v30 [n]`, `R10n [n]`, `R21n [n]`, `R40n [n]`, `R41n [n]`, `R50n [n]`, `R51n [n]`
2. Connect `VS_v21 [V]` ↔ `PS2S_v21 [lconn:1]`
3. Connect `VS_v51 [V]` ↔ `PS2S_v51 [lconn:1]`
4. Connect `VS_v31 [V]` ↔ `PS2S_v31 [lconn:1]`
5. Connect `VS_v50 [V]` ↔ `PS2S_v50 [lconn:1]`
6. Connect `VS_v10 [V]` ↔ `PS2S_v10 [lconn:1]`
7. Connect `VS_v11 [V]` ↔ `PS2S_v11 [lconn:1]`
8. Connect `VS_v20 [V]` ↔ `PS2S_v20 [lconn:1]`
9. Connect `R50 [n]` ↔ `R50n [p]`
10. Connect `I11 [p]` ↔ `R11 [p]`, `E11 [n]`
11. Connect `VS_v40 [V]` ↔ `PS2S_v40 [lconn:1]`
12. Connect `VS_v41 [V]` ↔ `PS2S_v41 [lconn:1]`
13. Connect `VS_v30 [V]` ↔ `PS2S_v30 [lconn:1]`
14. Connect `VS_v51 [p]` ↔ `E51 [p]`
15. Connect `I51 [p]` ↔ `R51 [p]`, `E51 [n]`
16. Connect `VS_v10 [p]` ↔ `R10 [p]`
17. Connect `R11 [n]` ↔ `R11n [p]`
18. Connect `VS_v50 [p]` ↔ `R50 [p]`
19. Connect `R10 [n]` ↔ `R10n [p]`
20. Connect `VS_v11 [p]` ↔ `E11 [p]`
21. Connect `VS_v21 [p]` ↔ `E21 [p]`
22. Connect `VS_v31 [p]` ↔ `E31 [p]`
23. Connect `VS_v20 [p]` ↔ `R20 [p]`
24. Connect `VS_v40 [p]` ↔ `R40 [p]`
25. Connect `I21 [p]` ↔ `R21 [p]`, `E21 [n]`
26. Connect `I31 [p]` ↔ `R31 [p]`, `E31 [n]`
27. Connect `I41 [p]` ↔ `R41 [p]`, `E41 [n]`
28. Connect `VS_v41 [p]` ↔ `E41 [p]`
29. Connect `VS_v30 [p]` ↔ `R30 [p]`
30. Connect `R51 [n]` ↔ `R51n [p]`
31. Connect `R41 [n]` ↔ `R41n [p]`
32. Connect `R40 [n]` ↔ `R40n [p]`
33. Connect `R20 [n]` ↔ `R20n [p]`
34. Connect `R31 [n]` ↔ `R31n [p]`
35. Connect `R21 [n]` ↔ `R21n [p]`
36. Connect `R30 [n]` ↔ `R30n [p]`

### Signal (Simulink) Connections

1. Route `PS2S_v50 [out:1]` → `log_v50 [in:1]`
2. Route `PS2S_v41 [out:1]` → `log_v41 [in:1]`
3. Route `PS2S_v10 [out:1]` → `log_v10 [in:1]`
4. Route `PS2S_v31 [out:1]` → `log_v31 [in:1]`
5. Route `PS2S_v20 [out:1]` → `log_v20 [in:1]`
6. Route `PS2S_v30 [out:1]` → `log_v30 [in:1]`
7. Route `PS2S_v40 [out:1]` → `log_v40 [in:1]`
8. Route `PS2S_v21 [out:1]` → `log_v21 [in:1]`
9. Route `PS2S_v51 [out:1]` → `log_v51 [in:1]`
10. Route `PS2S_v11 [out:1]` → `log_v11 [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q8_7_noise_figure.slx');
out = sim('q8_7_noise_figure');
```

![Waveform for q8_7_noise_figure](../../../../diagrams/waveforms/q8_7.png)
