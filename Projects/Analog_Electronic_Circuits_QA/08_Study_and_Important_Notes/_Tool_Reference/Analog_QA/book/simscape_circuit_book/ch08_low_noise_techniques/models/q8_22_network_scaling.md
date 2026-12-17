# Q8.22 — q8_22_network_scaling

- **Topic:** T8.5 Noise in Op-Amp and Feedback Circuits; Choosing a Low-Noise Op-Amp
- **Circuit / Question:** A gain-of-10 stage is built with 100 Ω / 900 Ω, 1 k / 9 k, 10 k / 90 k or 100 k / 900 k feedback. How does the choice change noise, loading and bandwidth?
- **Simulink Model File:** [`q8_22_network_scaling.slx`](../../../../simulations/models/q8_22_network_scaling.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch08.m`](../../../../simulations/make_waveforms_ch08.m) (`q22`)
- **Reference Waveform:** [`q8_22.png`](../../../../diagrams/waveforms/q8_22.png)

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
| `En1` | `voltage_source` | `user_seed` | `1110 1` |
| `En1` | `voltage_source` | `auto_seed` | `3499211588 1` |
| `En1` | `voltage_source` | `i` | `0 A` |
| `En1` | `voltage_source` | `v` | `0 V` |
| `En2` | `voltage_source` | `BlockRotation` | `270` |
| `En2` | `voltage_source` | `BlockMirror` | `on` |
| `En2` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `En2` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `En2` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `En2` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `En2` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `En2` | `voltage_source` | `SchemaVersion` | `1` |
| `En2` | `voltage_source` | `dc_voltage` | `0 V` |
| `En2` | `voltage_source` | `ac_voltage` | `0 V` |
| `En2` | `voltage_source` | `ac_shift` | `0 rad` |
| `En2` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `En2` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `En2` | `voltage_source` | `PSD` | `9e-18 V^2/Hz` |
| `En2` | `voltage_source` | `sample_time` | `1e-05 s` |
| `En2` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `En2` | `voltage_source` | `user_seed` | `1120 1` |
| `En2` | `voltage_source` | `auto_seed` | `418932850 1` |
| `En2` | `voltage_source` | `i` | `0 A` |
| `En2` | `voltage_source` | `v` | `0 V` |
| `En3` | `voltage_source` | `BlockRotation` | `270` |
| `En3` | `voltage_source` | `BlockMirror` | `on` |
| `En3` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `En3` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `En3` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `En3` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `En3` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `En3` | `voltage_source` | `SchemaVersion` | `1` |
| `En3` | `voltage_source` | `dc_voltage` | `0 V` |
| `En3` | `voltage_source` | `ac_voltage` | `0 V` |
| `En3` | `voltage_source` | `ac_shift` | `0 rad` |
| `En3` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `En3` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `En3` | `voltage_source` | `PSD` | `9e-18 V^2/Hz` |
| `En3` | `voltage_source` | `sample_time` | `1e-05 s` |
| `En3` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `En3` | `voltage_source` | `user_seed` | `1130 1` |
| `En3` | `voltage_source` | `auto_seed` | `676943032 1` |
| `En3` | `voltage_source` | `i` | `0 A` |
| `En3` | `voltage_source` | `v` | `0 V` |
| `En4` | `voltage_source` | `BlockRotation` | `270` |
| `En4` | `voltage_source` | `BlockMirror` | `on` |
| `En4` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `En4` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `En4` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `En4` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `En4` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `En4` | `voltage_source` | `SchemaVersion` | `1` |
| `En4` | `voltage_source` | `dc_voltage` | `0 V` |
| `En4` | `voltage_source` | `ac_voltage` | `0 V` |
| `En4` | `voltage_source` | `ac_shift` | `0 rad` |
| `En4` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `En4` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `En4` | `voltage_source` | `PSD` | `9e-18 V^2/Hz` |
| `En4` | `voltage_source` | `sample_time` | `1e-05 s` |
| `En4` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `En4` | `voltage_source` | `user_seed` | `1140 1` |
| `En4` | `voltage_source` | `auto_seed` | `609397185 1` |
| `En4` | `voltage_source` | `i` | `0 A` |
| `En4` | `voltage_source` | `v` | `0 V` |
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
| `Inn1` | `current_source` | `user_seed` | `1112 1` |
| `Inn1` | `current_source` | `auto_seed` | `545404223 1` |
| `Inn1` | `current_source` | `i` | `0 A` |
| `Inn1` | `current_source` | `v` | `0 V` |
| `Inn2` | `current_source` | `BlockRotation` | `270` |
| `Inn2` | `current_source` | `BlockMirror` | `on` |
| `Inn2` | `current_source` | `LibraryVersion` | `26002000.3` |
| `Inn2` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `Inn2` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `Inn2` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `Inn2` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `Inn2` | `current_source` | `SchemaVersion` | `1` |
| `Inn2` | `current_source` | `dc_current` | `0 A` |
| `Inn2` | `current_source` | `ac_current` | `0 A` |
| `Inn2` | `current_source` | `ac_shift` | `0 rad` |
| `Inn2` | `current_source` | `ac_frequency` | `60 Hz` |
| `Inn2` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Inn2` | `current_source` | `PSD` | `1e-24 A^2/Hz` |
| `Inn2` | `current_source` | `sample_time` | `1e-05 s` |
| `Inn2` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Inn2` | `current_source` | `user_seed` | `1122 1` |
| `Inn2` | `current_source` | `auto_seed` | `2348838240 1` |
| `Inn2` | `current_source` | `i` | `0 A` |
| `Inn2` | `current_source` | `v` | `0 V` |
| `Inn3` | `current_source` | `BlockRotation` | `270` |
| `Inn3` | `current_source` | `BlockMirror` | `on` |
| `Inn3` | `current_source` | `LibraryVersion` | `26002000.3` |
| `Inn3` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `Inn3` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `Inn3` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `Inn3` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `Inn3` | `current_source` | `SchemaVersion` | `1` |
| `Inn3` | `current_source` | `dc_current` | `0 A` |
| `Inn3` | `current_source` | `ac_current` | `0 A` |
| `Inn3` | `current_source` | `ac_shift` | `0 rad` |
| `Inn3` | `current_source` | `ac_frequency` | `60 Hz` |
| `Inn3` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Inn3` | `current_source` | `PSD` | `1e-24 A^2/Hz` |
| `Inn3` | `current_source` | `sample_time` | `1e-05 s` |
| `Inn3` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Inn3` | `current_source` | `user_seed` | `1132 1` |
| `Inn3` | `current_source` | `auto_seed` | `4111000739 1` |
| `Inn3` | `current_source` | `i` | `0 A` |
| `Inn3` | `current_source` | `v` | `0 V` |
| `Inn4` | `current_source` | `BlockRotation` | `270` |
| `Inn4` | `current_source` | `BlockMirror` | `on` |
| `Inn4` | `current_source` | `LibraryVersion` | `26002000.3` |
| `Inn4` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `Inn4` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `Inn4` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `Inn4` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `Inn4` | `current_source` | `SchemaVersion` | `1` |
| `Inn4` | `current_source` | `dc_current` | `0 A` |
| `Inn4` | `current_source` | `ac_current` | `0 A` |
| `Inn4` | `current_source` | `ac_shift` | `0 rad` |
| `Inn4` | `current_source` | `ac_frequency` | `60 Hz` |
| `Inn4` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Inn4` | `current_source` | `PSD` | `1e-24 A^2/Hz` |
| `Inn4` | `current_source` | `sample_time` | `1e-05 s` |
| `Inn4` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Inn4` | `current_source` | `user_seed` | `1142 1` |
| `Inn4` | `current_source` | `auto_seed` | `3933054132 1` |
| `Inn4` | `current_source` | `i` | `0 A` |
| `Inn4` | `current_source` | `v` | `0 V` |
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
| `Inp1` | `current_source` | `user_seed` | `1111 1` |
| `Inp1` | `current_source` | `auto_seed` | `3890346746 1` |
| `Inp1` | `current_source` | `i` | `0 A` |
| `Inp1` | `current_source` | `v` | `0 V` |
| `Inp2` | `current_source` | `BlockRotation` | `270` |
| `Inp2` | `current_source` | `BlockMirror` | `on` |
| `Inp2` | `current_source` | `LibraryVersion` | `26002000.3` |
| `Inp2` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `Inp2` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `Inp2` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `Inp2` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `Inp2` | `current_source` | `SchemaVersion` | `1` |
| `Inp2` | `current_source` | `dc_current` | `0 A` |
| `Inp2` | `current_source` | `ac_current` | `0 A` |
| `Inp2` | `current_source` | `ac_shift` | `0 rad` |
| `Inp2` | `current_source` | `ac_frequency` | `60 Hz` |
| `Inp2` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Inp2` | `current_source` | `PSD` | `1e-24 A^2/Hz` |
| `Inp2` | `current_source` | `sample_time` | `1e-05 s` |
| `Inp2` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Inp2` | `current_source` | `user_seed` | `1121 1` |
| `Inp2` | `current_source` | `auto_seed` | `1196140742 1` |
| `Inp2` | `current_source` | `i` | `0 A` |
| `Inp2` | `current_source` | `v` | `0 V` |
| `Inp3` | `current_source` | `BlockRotation` | `270` |
| `Inp3` | `current_source` | `BlockMirror` | `on` |
| `Inp3` | `current_source` | `LibraryVersion` | `26002000.3` |
| `Inp3` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `Inp3` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `Inp3` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `Inp3` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `Inp3` | `current_source` | `SchemaVersion` | `1` |
| `Inp3` | `current_source` | `dc_current` | `0 A` |
| `Inp3` | `current_source` | `ac_current` | `0 A` |
| `Inp3` | `current_source` | `ac_shift` | `0 rad` |
| `Inp3` | `current_source` | `ac_frequency` | `60 Hz` |
| `Inp3` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Inp3` | `current_source` | `PSD` | `1e-24 A^2/Hz` |
| `Inp3` | `current_source` | `sample_time` | `1e-05 s` |
| `Inp3` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Inp3` | `current_source` | `user_seed` | `1131 1` |
| `Inp3` | `current_source` | `auto_seed` | `4168664255 1` |
| `Inp3` | `current_source` | `i` | `0 A` |
| `Inp3` | `current_source` | `v` | `0 V` |
| `Inp4` | `current_source` | `BlockRotation` | `270` |
| `Inp4` | `current_source` | `BlockMirror` | `on` |
| `Inp4` | `current_source` | `LibraryVersion` | `26002000.3` |
| `Inp4` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `Inp4` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `Inp4` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `Inp4` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `Inp4` | `current_source` | `SchemaVersion` | `1` |
| `Inp4` | `current_source` | `dc_current` | `0 A` |
| `Inp4` | `current_source` | `ac_current` | `0 A` |
| `Inp4` | `current_source` | `ac_shift` | `0 rad` |
| `Inp4` | `current_source` | `ac_frequency` | `60 Hz` |
| `Inp4` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Inp4` | `current_source` | `PSD` | `1e-24 A^2/Hz` |
| `Inp4` | `current_source` | `sample_time` | `1e-05 s` |
| `Inp4` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Inp4` | `current_source` | `user_seed` | `1141 1` |
| `Inp4` | `current_source` | `auto_seed` | `1811450916 1` |
| `Inp4` | `current_source` | `i` | `0 A` |
| `Inp4` | `current_source` | `v` | `0 V` |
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
| `R11n` | `voltage_source` | `user_seed` | `1115 1` |
| `R11n` | `voltage_source` | `auto_seed` | `3922919431 1` |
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
| `R12n` | `voltage_source` | `PSD` | `1.6465619974e-17 V^2/Hz` |
| `R12n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R12n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R12n` | `voltage_source` | `user_seed` | `1125 1` |
| `R12n` | `voltage_source` | `auto_seed` | `4112460543 1` |
| `R12n` | `voltage_source` | `i` | `0 A` |
| `R12n` | `voltage_source` | `v` | `0 V` |
| `R13n` | `voltage_source` | `BlockRotation` | `270` |
| `R13n` | `voltage_source` | `BlockMirror` | `on` |
| `R13n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R13n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R13n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R13n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R13n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R13n` | `voltage_source` | `SchemaVersion` | `1` |
| `R13n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R13n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R13n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R13n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R13n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R13n` | `voltage_source` | `PSD` | `1.6465619974e-16 V^2/Hz` |
| `R13n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R13n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R13n` | `voltage_source` | `user_seed` | `1135 1` |
| `R13n` | `voltage_source` | `auto_seed` | `2084672538 1` |
| `R13n` | `voltage_source` | `i` | `0 A` |
| `R13n` | `voltage_source` | `v` | `0 V` |
| `R14n` | `voltage_source` | `BlockRotation` | `270` |
| `R14n` | `voltage_source` | `BlockMirror` | `on` |
| `R14n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R14n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R14n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R14n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R14n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R14n` | `voltage_source` | `SchemaVersion` | `1` |
| `R14n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R14n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R14n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R14n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R14n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R14n` | `voltage_source` | `PSD` | `1.6465619974e-15 V^2/Hz` |
| `R14n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R14n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R14n` | `voltage_source` | `user_seed` | `1145 1` |
| `R14n` | `voltage_source` | `auto_seed` | `3402504572 1` |
| `R14n` | `voltage_source` | `i` | `0 A` |
| `R14n` | `voltage_source` | `v` | `0 V` |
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
| `R21n` | `voltage_source` | `PSD` | `1.48190579766e-17 V^2/Hz` |
| `R21n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R21n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R21n` | `voltage_source` | `user_seed` | `1116 1` |
| `R21n` | `voltage_source` | `auto_seed` | `2715962282 1` |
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
| `R22n` | `voltage_source` | `PSD` | `1.48190579766e-16 V^2/Hz` |
| `R22n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R22n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R22n` | `voltage_source` | `user_seed` | `1126 1` |
| `R22n` | `voltage_source` | `auto_seed` | `4144164703 1` |
| `R22n` | `voltage_source` | `i` | `0 A` |
| `R22n` | `voltage_source` | `v` | `0 V` |
| `R23n` | `voltage_source` | `BlockRotation` | `270` |
| `R23n` | `voltage_source` | `BlockMirror` | `on` |
| `R23n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R23n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R23n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R23n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R23n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R23n` | `voltage_source` | `SchemaVersion` | `1` |
| `R23n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R23n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R23n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R23n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R23n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R23n` | `voltage_source` | `PSD` | `1.48190579766e-15 V^2/Hz` |
| `R23n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R23n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R23n` | `voltage_source` | `user_seed` | `1136 1` |
| `R23n` | `voltage_source` | `auto_seed` | `3437178441 1` |
| `R23n` | `voltage_source` | `i` | `0 A` |
| `R23n` | `voltage_source` | `v` | `0 V` |
| `R24n` | `voltage_source` | `BlockRotation` | `270` |
| `R24n` | `voltage_source` | `BlockMirror` | `on` |
| `R24n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `R24n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `R24n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `R24n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `R24n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `R24n` | `voltage_source` | `SchemaVersion` | `1` |
| `R24n` | `voltage_source` | `dc_voltage` | `0 V` |
| `R24n` | `voltage_source` | `ac_voltage` | `0 V` |
| `R24n` | `voltage_source` | `ac_shift` | `0 rad` |
| `R24n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `R24n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `R24n` | `voltage_source` | `PSD` | `1.48190579766e-14 V^2/Hz` |
| `R24n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `R24n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `R24n` | `voltage_source` | `user_seed` | `1146 1` |
| `R24n` | `voltage_source` | `auto_seed` | `4120988592 1` |
| `R24n` | `voltage_source` | `i` | `0 A` |
| `R24n` | `voltage_source` | `v` | `0 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (46 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `En1` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 2 | `En2` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 3 | `En3` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 4 | `En4` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 5 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 6 | `Inn1` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 7 | `Inn2` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 8 | `Inn3` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 9 | `Inn4` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 10 | `Inp1` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 11 | `Inp2` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 12 | `Inp3` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 13 | `Inp4` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 14 | `PS2S_vo1` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 15 | `PS2S_vo2` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 16 | `PS2S_vo3` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 17 | `PS2S_vo4` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 18 | `R11` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 19 | `R11n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 20 | `R12` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 21 | `R12n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 22 | `R13` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 23 | `R13n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 24 | `R14` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 25 | `R14n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 26 | `R21` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 27 | `R21n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 28 | `R22` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 29 | `R22n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 30 | `R23` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 31 | `R23n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 32 | `R24` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 33 | `R24n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 34 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 35 | `U1` | `bandlimited_opamp` | `ee_lib/Integrated Circuits/Band-Limited Op-Amp` | `p`, `n`, `out` |
| 36 | `U2` | `bandlimited_opamp` | `ee_lib/Integrated Circuits/Band-Limited Op-Amp` | `p`, `n`, `out` |
| 37 | `U3` | `bandlimited_opamp` | `ee_lib/Integrated Circuits/Band-Limited Op-Amp` | `p`, `n`, `out` |
| 38 | `U4` | `bandlimited_opamp` | `ee_lib/Integrated Circuits/Band-Limited Op-Amp` | `p`, `n`, `out` |
| 39 | `VS_vo1` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 40 | `VS_vo2` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 41 | `VS_vo3` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 42 | `VS_vo4` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 43 | `log_vo1` | `ToWorkspace` | `ToWorkspace` | — |
| 44 | `log_vo2` | `ToWorkspace` | `ToWorkspace` | — |
| 45 | `log_vo3` | `ToWorkspace` | `ToWorkspace` | — |
| 46 | `log_vo4` | `ToWorkspace` | `ToWorkspace` | — |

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
| `user_seed` | `1110 1` |
| `auto_seed` | `3499211588 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 2. `En2` — `voltage_source`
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
| `user_seed` | `1120 1` |
| `auto_seed` | `418932850 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 3. `En3` — `voltage_source`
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
| `user_seed` | `1130 1` |
| `auto_seed` | `676943032 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 4. `En4` — `voltage_source`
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
| `user_seed` | `1140 1` |
| `auto_seed` | `609397185 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 5. `GND` — `reference`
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

#### 6. `Inn1` — `current_source`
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
| `user_seed` | `1112 1` |
| `auto_seed` | `545404223 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 7. `Inn2` — `current_source`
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
| `user_seed` | `1122 1` |
| `auto_seed` | `2348838240 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 8. `Inn3` — `current_source`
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
| `user_seed` | `1132 1` |
| `auto_seed` | `4111000739 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 9. `Inn4` — `current_source`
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
| `user_seed` | `1142 1` |
| `auto_seed` | `3933054132 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 10. `Inp1` — `current_source`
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
| `user_seed` | `1111 1` |
| `auto_seed` | `3890346746 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 11. `Inp2` — `current_source`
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
| `user_seed` | `1121 1` |
| `auto_seed` | `1196140742 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 12. `Inp3` — `current_source`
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
| `user_seed` | `1131 1` |
| `auto_seed` | `4168664255 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 13. `Inp4` — `current_source`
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
| `user_seed` | `1141 1` |
| `auto_seed` | `1811450916 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 14. `PS2S_vo1` — `PS-Simulink Converter`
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

#### 15. `PS2S_vo2` — `PS-Simulink Converter`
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

#### 16. `PS2S_vo3` — `PS-Simulink Converter`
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

#### 17. `PS2S_vo4` — `PS-Simulink Converter`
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

#### 18. `R11` — `resistor`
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

#### 19. `R11n` — `voltage_source`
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
| `user_seed` | `1115 1` |
| `auto_seed` | `3922919431 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 20. `R12` — `resistor`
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

#### 21. `R12n` — `voltage_source`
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
| `user_seed` | `1125 1` |
| `auto_seed` | `4112460543 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 22. `R13` — `resistor`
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

#### 23. `R13n` — `voltage_source`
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
| `user_seed` | `1135 1` |
| `auto_seed` | `2084672538 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 24. `R14` — `resistor`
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

#### 25. `R14n` — `voltage_source`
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
| `user_seed` | `1145 1` |
| `auto_seed` | `3402504572 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 26. `R21` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `900 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 27. `R21n` — `voltage_source`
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
| `PSD` | `1.48190579766e-17 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1116 1` |
| `auto_seed` | `2715962282 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 28. `R22` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `9000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 29. `R22n` — `voltage_source`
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
| `PSD` | `1.48190579766e-16 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1126 1` |
| `auto_seed` | `4144164703 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 30. `R23` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `90000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 31. `R23n` — `voltage_source`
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
| `PSD` | `1.48190579766e-15 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1136 1` |
| `auto_seed` | `3437178441 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 32. `R24` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `900000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 33. `R24n` — `voltage_source`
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
| `PSD` | `1.48190579766e-14 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1146 1` |
| `auto_seed` | `4120988592 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 34. `Solver` — `Solver Configuration`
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

#### 35. `U1` — `bandlimited_opamp`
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

#### 36. `U2` — `bandlimited_opamp`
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

#### 37. `U3` — `bandlimited_opamp`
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

#### 38. `U4` — `bandlimited_opamp`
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

#### 39. `VS_vo1` — `voltage`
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

#### 40. `VS_vo2` — `voltage`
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

#### 41. `VS_vo3` — `voltage`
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

#### 42. `VS_vo4` — `voltage`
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

#### 43. `log_vo1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vo1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 44. `log_vo2` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vo2` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 45. `log_vo3` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vo3` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 46. `log_vo4` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vo4` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Inp2 [p]` ↔ `En2 [p]`, `U2 [p]`
2. Connect `GND [V]` ↔ `Solver [rconn:1]`, `Inn1 [n]`, `En1 [n]`, `VS_vo1 [n]`, `Inp2 [n]`, `Inp3 [n]`, `Inn3 [n]`, `VS_vo3 [n]`, `VS_vo2 [n]`, `VS_vo4 [n]`, `Inn2 [n]`, `Inn4 [n]`, `Inp1 [n]`, `En2 [n]`, `En3 [n]`, `R13n [n]`, `R11n [n]`, `En4 [n]`, `Inp4 [n]`, `R12n [n]`, `R14n [n]`
3. Connect `VS_vo2 [V]` ↔ `PS2S_vo2 [lconn:1]`
4. Connect `VS_vo1 [V]` ↔ `PS2S_vo1 [lconn:1]`
5. Connect `VS_vo3 [V]` ↔ `PS2S_vo3 [lconn:1]`
6. Connect `VS_vo4 [V]` ↔ `PS2S_vo4 [lconn:1]`
7. Connect `Inn2 [p]` ↔ `R12 [p]`, `R22 [p]`, `U2 [n]`
8. Connect `R22 [n]` ↔ `R22n [p]`
9. Connect `VS_vo2 [p]` ↔ `U2 [out]`, `R22n [n]`
10. Connect `VS_vo1 [p]` ↔ `U1 [out]`, `R21n [n]`
11. Connect `Inp4 [p]` ↔ `U4 [p]`, `En4 [p]`
12. Connect `R24 [n]` ↔ `R24n [p]`
13. Connect `VS_vo4 [p]` ↔ `U4 [out]`, `R24n [n]`
14. Connect `Inn1 [p]` ↔ `U1 [n]`, `R11 [p]`, `R21 [p]`
15. Connect `R21 [n]` ↔ `R21n [p]`
16. Connect `Inn4 [p]` ↔ `U4 [n]`, `R14 [p]`, `R24 [p]`
17. Connect `Inn3 [p]` ↔ `U3 [n]`, `R13 [p]`, `R23 [p]`
18. Connect `Inp3 [p]` ↔ `En3 [p]`, `U3 [p]`
19. Connect `En1 [p]` ↔ `U1 [p]`, `Inp1 [p]`
20. Connect `VS_vo3 [p]` ↔ `U3 [out]`, `R23n [n]`
21. Connect `R12 [n]` ↔ `R12n [p]`
22. Connect `R13 [n]` ↔ `R13n [p]`
23. Connect `R14 [n]` ↔ `R14n [p]`
24. Connect `R11 [n]` ↔ `R11n [p]`
25. Connect `R23 [n]` ↔ `R23n [p]`

### Signal (Simulink) Connections

1. Route `PS2S_vo1 [out:1]` → `log_vo1 [in:1]`
2. Route `PS2S_vo2 [out:1]` → `log_vo2 [in:1]`
3. Route `PS2S_vo3 [out:1]` → `log_vo3 [in:1]`
4. Route `PS2S_vo4 [out:1]` → `log_vo4 [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q8_22_network_scaling.slx');
out = sim('q8_22_network_scaling');
```

![Waveform for q8_22_network_scaling](../../../../diagrams/waveforms/q8_22.png)
