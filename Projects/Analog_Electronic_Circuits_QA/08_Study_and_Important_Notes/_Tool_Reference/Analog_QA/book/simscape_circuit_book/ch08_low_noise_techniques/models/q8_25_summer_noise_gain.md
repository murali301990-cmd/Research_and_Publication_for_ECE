# Q8.25 — q8_25_summer_noise_gain

- **Topic:** T8.5 Noise in Op-Amp and Feedback Circuits; Choosing a Low-Noise Op-Amp
- **Circuit / Question:** An inverting summer adds 8 inputs through 10 kΩ resistors with a 10 kΩ feedback resistor and a 5 nV/√Hz op-amp. Why is the output noise 2.6× higher than for a single input, and how do you reduce it?
- **Simulink Model File:** [`q8_25_summer_noise_gain.slx`](../../../../simulations/models/q8_25_summer_noise_gain.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch08.m`](../../../../simulations/make_waveforms_ch08.m) (`q25`)
- **Reference Waveform:** [`q8_25.png`](../../../../diagrams/waveforms/q8_25.png)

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
| `En1` | `voltage_source` | `PSD` | `2.5e-17 V^2/Hz` |
| `En1` | `voltage_source` | `sample_time` | `1e-05 s` |
| `En1` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `En1` | `voltage_source` | `user_seed` | `1330 1` |
| `En1` | `voltage_source` | `auto_seed` | `2816384857 1` |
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
| `En2` | `voltage_source` | `PSD` | `2.5e-17 V^2/Hz` |
| `En2` | `voltage_source` | `sample_time` | `1e-05 s` |
| `En2` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `En2` | `voltage_source` | `user_seed` | `1360 1` |
| `En2` | `voltage_source` | `auto_seed` | `3254469079 1` |
| `En2` | `voltage_source` | `i` | `0 A` |
| `En2` | `voltage_source` | `v` | `0 V` |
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
| `Inn1` | `current_source` | `user_seed` | `1332 1` |
| `Inn1` | `current_source` | `auto_seed` | `3646982598 1` |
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
| `Inn2` | `current_source` | `user_seed` | `1362 1` |
| `Inn2` | `current_source` | `auto_seed` | `1684602222 1` |
| `Inn2` | `current_source` | `i` | `0 A` |
| `Inn2` | `current_source` | `v` | `0 V` |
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
| `Inp1` | `current_source` | `user_seed` | `1331 1` |
| `Inp1` | `current_source` | `auto_seed` | `153380492 1` |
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
| `Inp2` | `current_source` | `user_seed` | `1361 1` |
| `Inp2` | `current_source` | `auto_seed` | `3191729647 1` |
| `Inp2` | `current_source` | `i` | `0 A` |
| `Inp2` | `current_source` | `v` | `0 V` |
| `Rf1n` | `voltage_source` | `BlockRotation` | `270` |
| `Rf1n` | `voltage_source` | `BlockMirror` | `on` |
| `Rf1n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Rf1n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Rf1n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Rf1n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Rf1n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Rf1n` | `voltage_source` | `SchemaVersion` | `1` |
| `Rf1n` | `voltage_source` | `dc_voltage` | `0 V` |
| `Rf1n` | `voltage_source` | `ac_voltage` | `0 V` |
| `Rf1n` | `voltage_source` | `ac_shift` | `0 rad` |
| `Rf1n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Rf1n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Rf1n` | `voltage_source` | `PSD` | `1.6465619974e-16 V^2/Hz` |
| `Rf1n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `Rf1n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Rf1n` | `voltage_source` | `user_seed` | `1335 1` |
| `Rf1n` | `voltage_source` | `auto_seed` | `4011470453 1` |
| `Rf1n` | `voltage_source` | `i` | `0 A` |
| `Rf1n` | `voltage_source` | `v` | `0 V` |
| `Rf2n` | `voltage_source` | `BlockRotation` | `270` |
| `Rf2n` | `voltage_source` | `BlockMirror` | `on` |
| `Rf2n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Rf2n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Rf2n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Rf2n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Rf2n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Rf2n` | `voltage_source` | `SchemaVersion` | `1` |
| `Rf2n` | `voltage_source` | `dc_voltage` | `0 V` |
| `Rf2n` | `voltage_source` | `ac_voltage` | `0 V` |
| `Rf2n` | `voltage_source` | `ac_shift` | `0 rad` |
| `Rf2n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Rf2n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Rf2n` | `voltage_source` | `PSD` | `1.6465619974e-16 V^2/Hz` |
| `Rf2n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `Rf2n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Rf2n` | `voltage_source` | `user_seed` | `1365 1` |
| `Rf2n` | `voltage_source` | `auto_seed` | `2815256101 1` |
| `Rf2n` | `voltage_source` | `i` | `0 A` |
| `Rf2n` | `voltage_source` | `v` | `0 V` |
| `Ri1_1n` | `voltage_source` | `BlockRotation` | `270` |
| `Ri1_1n` | `voltage_source` | `BlockMirror` | `on` |
| `Ri1_1n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Ri1_1n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Ri1_1n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Ri1_1n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Ri1_1n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Ri1_1n` | `voltage_source` | `SchemaVersion` | `1` |
| `Ri1_1n` | `voltage_source` | `dc_voltage` | `0 V` |
| `Ri1_1n` | `voltage_source` | `ac_voltage` | `0 V` |
| `Ri1_1n` | `voltage_source` | `ac_shift` | `0 rad` |
| `Ri1_1n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Ri1_1n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Ri1_1n` | `voltage_source` | `PSD` | `1.6465619974e-16 V^2/Hz` |
| `Ri1_1n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `Ri1_1n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Ri1_1n` | `voltage_source` | `user_seed` | `1341 1` |
| `Ri1_1n` | `voltage_source` | `auto_seed` | `2915145293 1` |
| `Ri1_1n` | `voltage_source` | `i` | `0 A` |
| `Ri1_1n` | `voltage_source` | `v` | `0 V` |
| `Ri2_1n` | `voltage_source` | `BlockRotation` | `270` |
| `Ri2_1n` | `voltage_source` | `BlockMirror` | `on` |
| `Ri2_1n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Ri2_1n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Ri2_1n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Ri2_1n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Ri2_1n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Ri2_1n` | `voltage_source` | `SchemaVersion` | `1` |
| `Ri2_1n` | `voltage_source` | `dc_voltage` | `0 V` |
| `Ri2_1n` | `voltage_source` | `ac_voltage` | `0 V` |
| `Ri2_1n` | `voltage_source` | `ac_shift` | `0 rad` |
| `Ri2_1n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Ri2_1n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Ri2_1n` | `voltage_source` | `PSD` | `1.6465619974e-16 V^2/Hz` |
| `Ri2_1n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `Ri2_1n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Ri2_1n` | `voltage_source` | `user_seed` | `1371 1` |
| `Ri2_1n` | `voltage_source` | `auto_seed` | `735241226 1` |
| `Ri2_1n` | `voltage_source` | `i` | `0 A` |
| `Ri2_1n` | `voltage_source` | `v` | `0 V` |
| `Ri2_2n` | `voltage_source` | `BlockRotation` | `270` |
| `Ri2_2n` | `voltage_source` | `BlockMirror` | `on` |
| `Ri2_2n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Ri2_2n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Ri2_2n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Ri2_2n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Ri2_2n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Ri2_2n` | `voltage_source` | `SchemaVersion` | `1` |
| `Ri2_2n` | `voltage_source` | `dc_voltage` | `0 V` |
| `Ri2_2n` | `voltage_source` | `ac_voltage` | `0 V` |
| `Ri2_2n` | `voltage_source` | `ac_shift` | `0 rad` |
| `Ri2_2n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Ri2_2n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Ri2_2n` | `voltage_source` | `PSD` | `1.6465619974e-16 V^2/Hz` |
| `Ri2_2n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `Ri2_2n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Ri2_2n` | `voltage_source` | `user_seed` | `1372 1` |
| `Ri2_2n` | `voltage_source` | `auto_seed` | `3032444857 1` |
| `Ri2_2n` | `voltage_source` | `i` | `0 A` |
| `Ri2_2n` | `voltage_source` | `v` | `0 V` |
| `Ri2_3n` | `voltage_source` | `BlockRotation` | `270` |
| `Ri2_3n` | `voltage_source` | `BlockMirror` | `on` |
| `Ri2_3n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Ri2_3n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Ri2_3n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Ri2_3n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Ri2_3n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Ri2_3n` | `voltage_source` | `SchemaVersion` | `1` |
| `Ri2_3n` | `voltage_source` | `dc_voltage` | `0 V` |
| `Ri2_3n` | `voltage_source` | `ac_voltage` | `0 V` |
| `Ri2_3n` | `voltage_source` | `ac_shift` | `0 rad` |
| `Ri2_3n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Ri2_3n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Ri2_3n` | `voltage_source` | `PSD` | `1.6465619974e-16 V^2/Hz` |
| `Ri2_3n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `Ri2_3n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Ri2_3n` | `voltage_source` | `user_seed` | `1373 1` |
| `Ri2_3n` | `voltage_source` | `auto_seed` | `136721035 1` |
| `Ri2_3n` | `voltage_source` | `i` | `0 A` |
| `Ri2_3n` | `voltage_source` | `v` | `0 V` |
| `Ri2_4n` | `voltage_source` | `BlockRotation` | `270` |
| `Ri2_4n` | `voltage_source` | `BlockMirror` | `on` |
| `Ri2_4n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Ri2_4n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Ri2_4n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Ri2_4n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Ri2_4n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Ri2_4n` | `voltage_source` | `SchemaVersion` | `1` |
| `Ri2_4n` | `voltage_source` | `dc_voltage` | `0 V` |
| `Ri2_4n` | `voltage_source` | `ac_voltage` | `0 V` |
| `Ri2_4n` | `voltage_source` | `ac_shift` | `0 rad` |
| `Ri2_4n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Ri2_4n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Ri2_4n` | `voltage_source` | `PSD` | `1.6465619974e-16 V^2/Hz` |
| `Ri2_4n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `Ri2_4n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Ri2_4n` | `voltage_source` | `user_seed` | `1374 1` |
| `Ri2_4n` | `voltage_source` | `auto_seed` | `1189375164 1` |
| `Ri2_4n` | `voltage_source` | `i` | `0 A` |
| `Ri2_4n` | `voltage_source` | `v` | `0 V` |
| `Ri2_5n` | `voltage_source` | `BlockRotation` | `270` |
| `Ri2_5n` | `voltage_source` | `BlockMirror` | `on` |
| `Ri2_5n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Ri2_5n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Ri2_5n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Ri2_5n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Ri2_5n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Ri2_5n` | `voltage_source` | `SchemaVersion` | `1` |
| `Ri2_5n` | `voltage_source` | `dc_voltage` | `0 V` |
| `Ri2_5n` | `voltage_source` | `ac_voltage` | `0 V` |
| `Ri2_5n` | `voltage_source` | `ac_shift` | `0 rad` |
| `Ri2_5n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Ri2_5n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Ri2_5n` | `voltage_source` | `PSD` | `1.6465619974e-16 V^2/Hz` |
| `Ri2_5n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `Ri2_5n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Ri2_5n` | `voltage_source` | `user_seed` | `1375 1` |
| `Ri2_5n` | `voltage_source` | `auto_seed` | `198304613 1` |
| `Ri2_5n` | `voltage_source` | `i` | `0 A` |
| `Ri2_5n` | `voltage_source` | `v` | `0 V` |
| `Ri2_6n` | `voltage_source` | `BlockRotation` | `270` |
| `Ri2_6n` | `voltage_source` | `BlockMirror` | `on` |
| `Ri2_6n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Ri2_6n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Ri2_6n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Ri2_6n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Ri2_6n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Ri2_6n` | `voltage_source` | `SchemaVersion` | `1` |
| `Ri2_6n` | `voltage_source` | `dc_voltage` | `0 V` |
| `Ri2_6n` | `voltage_source` | `ac_voltage` | `0 V` |
| `Ri2_6n` | `voltage_source` | `ac_shift` | `0 rad` |
| `Ri2_6n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Ri2_6n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Ri2_6n` | `voltage_source` | `PSD` | `1.6465619974e-16 V^2/Hz` |
| `Ri2_6n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `Ri2_6n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Ri2_6n` | `voltage_source` | `user_seed` | `1376 1` |
| `Ri2_6n` | `voltage_source` | `auto_seed` | `417177824 1` |
| `Ri2_6n` | `voltage_source` | `i` | `0 A` |
| `Ri2_6n` | `voltage_source` | `v` | `0 V` |
| `Ri2_7n` | `voltage_source` | `BlockRotation` | `270` |
| `Ri2_7n` | `voltage_source` | `BlockMirror` | `on` |
| `Ri2_7n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Ri2_7n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Ri2_7n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Ri2_7n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Ri2_7n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Ri2_7n` | `voltage_source` | `SchemaVersion` | `1` |
| `Ri2_7n` | `voltage_source` | `dc_voltage` | `0 V` |
| `Ri2_7n` | `voltage_source` | `ac_voltage` | `0 V` |
| `Ri2_7n` | `voltage_source` | `ac_shift` | `0 rad` |
| `Ri2_7n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Ri2_7n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Ri2_7n` | `voltage_source` | `PSD` | `1.6465619974e-16 V^2/Hz` |
| `Ri2_7n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `Ri2_7n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Ri2_7n` | `voltage_source` | `user_seed` | `1377 1` |
| `Ri2_7n` | `voltage_source` | `auto_seed` | `3536724442 1` |
| `Ri2_7n` | `voltage_source` | `i` | `0 A` |
| `Ri2_7n` | `voltage_source` | `v` | `0 V` |
| `Ri2_8n` | `voltage_source` | `BlockRotation` | `270` |
| `Ri2_8n` | `voltage_source` | `BlockMirror` | `on` |
| `Ri2_8n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Ri2_8n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Ri2_8n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Ri2_8n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Ri2_8n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Ri2_8n` | `voltage_source` | `SchemaVersion` | `1` |
| `Ri2_8n` | `voltage_source` | `dc_voltage` | `0 V` |
| `Ri2_8n` | `voltage_source` | `ac_voltage` | `0 V` |
| `Ri2_8n` | `voltage_source` | `ac_shift` | `0 rad` |
| `Ri2_8n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Ri2_8n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Ri2_8n` | `voltage_source` | `PSD` | `1.6465619974e-16 V^2/Hz` |
| `Ri2_8n` | `voltage_source` | `sample_time` | `1e-05 s` |
| `Ri2_8n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Ri2_8n` | `voltage_source` | `user_seed` | `1378 1` |
| `Ri2_8n` | `voltage_source` | `auto_seed` | `2984266212 1` |
| `Ri2_8n` | `voltage_source` | `i` | `0 A` |
| `Ri2_8n` | `voltage_source` | `v` | `0 V` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_ipd` | `Ipd:R1` | `o.sig` | `A` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (38 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `En1` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 2 | `En2` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 3 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 4 | `Inn1` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 5 | `Inn2` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 6 | `Inp1` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 7 | `Inp2` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 8 | `PS2S_vo1` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 9 | `PS2S_vo2` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 10 | `Rf1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 11 | `Rf1n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 12 | `Rf2` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 13 | `Rf2n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 14 | `Ri1_1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 15 | `Ri1_1n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 16 | `Ri2_1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 17 | `Ri2_1n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 18 | `Ri2_2` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 19 | `Ri2_2n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 20 | `Ri2_3` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 21 | `Ri2_3n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 22 | `Ri2_4` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 23 | `Ri2_4n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 24 | `Ri2_5` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 25 | `Ri2_5n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 26 | `Ri2_6` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 27 | `Ri2_6n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 28 | `Ri2_7` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 29 | `Ri2_7n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 30 | `Ri2_8` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 31 | `Ri2_8n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 32 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 33 | `U1` | `bandlimited_opamp` | `ee_lib/Integrated Circuits/Band-Limited Op-Amp` | `p`, `n`, `out` |
| 34 | `U2` | `bandlimited_opamp` | `ee_lib/Integrated Circuits/Band-Limited Op-Amp` | `p`, `n`, `out` |
| 35 | `VS_vo1` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 36 | `VS_vo2` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 37 | `log_vo1` | `ToWorkspace` | `ToWorkspace` | — |
| 38 | `log_vo2` | `ToWorkspace` | `ToWorkspace` | — |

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
| `PSD` | `2.5e-17 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1330 1` |
| `auto_seed` | `2816384857 1` |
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
| `PSD` | `2.5e-17 V^2/Hz` |
| `sample_time` | `1e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `1360 1` |
| `auto_seed` | `3254469079 1` |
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

#### 4. `Inn1` — `current_source`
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
| `user_seed` | `1332 1` |
| `auto_seed` | `3646982598 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 5. `Inn2` — `current_source`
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
| `user_seed` | `1362 1` |
| `auto_seed` | `1684602222 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 6. `Inp1` — `current_source`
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
| `user_seed` | `1331 1` |
| `auto_seed` | `153380492 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 7. `Inp2` — `current_source`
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
| `user_seed` | `1361 1` |
| `auto_seed` | `3191729647 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 8. `PS2S_vo1` — `PS-Simulink Converter`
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

#### 9. `PS2S_vo2` — `PS-Simulink Converter`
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

#### 10. `Rf1` — `resistor`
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

#### 11. `Rf1n` — `voltage_source`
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
| `user_seed` | `1335 1` |
| `auto_seed` | `4011470453 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 12. `Rf2` — `resistor`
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

#### 13. `Rf2n` — `voltage_source`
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
| `user_seed` | `1365 1` |
| `auto_seed` | `2815256101 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 14. `Ri1_1` — `resistor`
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

#### 15. `Ri1_1n` — `voltage_source`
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
| `user_seed` | `1341 1` |
| `auto_seed` | `2915145293 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 16. `Ri2_1` — `resistor`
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

#### 17. `Ri2_1n` — `voltage_source`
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
| `user_seed` | `1371 1` |
| `auto_seed` | `735241226 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 18. `Ri2_2` — `resistor`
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

#### 19. `Ri2_2n` — `voltage_source`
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
| `user_seed` | `1372 1` |
| `auto_seed` | `3032444857 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 20. `Ri2_3` — `resistor`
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

#### 21. `Ri2_3n` — `voltage_source`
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
| `user_seed` | `1373 1` |
| `auto_seed` | `136721035 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 22. `Ri2_4` — `resistor`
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

#### 23. `Ri2_4n` — `voltage_source`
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
| `user_seed` | `1374 1` |
| `auto_seed` | `1189375164 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 24. `Ri2_5` — `resistor`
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

#### 25. `Ri2_5n` — `voltage_source`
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
| `user_seed` | `1375 1` |
| `auto_seed` | `198304613 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 26. `Ri2_6` — `resistor`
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

#### 27. `Ri2_6n` — `voltage_source`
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
| `user_seed` | `1376 1` |
| `auto_seed` | `417177824 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 28. `Ri2_7` — `resistor`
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

#### 29. `Ri2_7n` — `voltage_source`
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
| `user_seed` | `1377 1` |
| `auto_seed` | `3536724442 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 30. `Ri2_8` — `resistor`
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

#### 31. `Ri2_8n` — `voltage_source`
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
| `user_seed` | `1378 1` |
| `auto_seed` | `2984266212 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 32. `Solver` — `Solver Configuration`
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

#### 33. `U1` — `bandlimited_opamp`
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

#### 34. `U2` — `bandlimited_opamp`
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

#### 35. `VS_vo1` — `voltage`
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

#### 36. `VS_vo2` — `voltage`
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

#### 37. `log_vo1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vo1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 38. `log_vo2` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vo2` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `En2 [p]` ↔ `U2 [p]`, `Inp2 [p]`
2. Connect `GND [V]` ↔ `Solver [rconn:1]`, `Inp1 [n]`, `Inn1 [n]`, `Inn2 [n]`, `VS_vo2 [n]`, `En2 [n]`, `Ri1_1n [n]`, `En1 [n]`, `VS_vo1 [n]`, `Inp2 [n]`, `Ri2_1n [n]`, `Ri2_2n [n]`, `Ri2_6n [n]`, `Ri2_7n [n]`, `Ri2_5n [n]`, `Ri2_8n [n]`, `Ri2_3n [n]`, `Ri2_4n [n]`
3. Connect `VS_vo2 [V]` ↔ `PS2S_vo2 [lconn:1]`
4. Connect `Inn2 [p]` ↔ `Rf2 [p]`, `Ri2_5 [p]`, `Ri2_4 [p]`, `Ri2_6 [p]`, `Ri2_8 [p]`, `Ri2_3 [p]`, `U2 [n]`, `Ri2_2 [p]`, `Ri2_1 [p]`, `Ri2_7 [p]`
5. Connect `Inn1 [p]` ↔ `U1 [n]`, `Rf1 [p]`, `Ri1_1 [p]`
6. Connect `Inp1 [p]` ↔ `En1 [p]`, `U1 [p]`
7. Connect `Ri2_6 [n]` ↔ `Ri2_6n [p]`
8. Connect `VS_vo2 [p]` ↔ `U2 [out]`, `Rf2n [n]`
9. Connect `Ri2_3 [n]` ↔ `Ri2_3n [p]`
10. Connect `Ri2_5 [n]` ↔ `Ri2_5n [p]`
11. Connect `Ri2_1 [n]` ↔ `Ri2_1n [p]`
12. Connect `Ri2_4 [n]` ↔ `Ri2_4n [p]`
13. Connect `Ri2_8 [n]` ↔ `Ri2_8n [p]`
14. Connect `U1 [out]` ↔ `VS_vo1 [p]`, `Rf1n [n]`
15. Connect `Ri1_1 [n]` ↔ `Ri1_1n [p]`
16. Connect `Rf2 [n]` ↔ `Rf2n [p]`
17. Connect `Ri2_7 [n]` ↔ `Ri2_7n [p]`
18. Connect `Ri2_2 [n]` ↔ `Ri2_2n [p]`
19. Connect `Rf1 [n]` ↔ `Rf1n [p]`
20. Connect `VS_vo1 [V]` ↔ `PS2S_vo1 [lconn:1]`

### Signal (Simulink) Connections

1. Route `PS2S_vo2 [out:1]` → `log_vo2 [in:1]`
2. Route `PS2S_vo1 [out:1]` → `log_vo1 [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q8_25_summer_noise_gain.slx');
out = sim('q8_25_summer_noise_gain');
```

![Waveform for q8_25_summer_noise_gain](../../../../diagrams/waveforms/q8_25.png)
