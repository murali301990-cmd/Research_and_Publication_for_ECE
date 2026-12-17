# Q8.13 — q8_13_speaker_mic_1

- **Topic:** T8.3 BJT Amplifier Noise: e_n, i_n and Noise from NF Specifications
- **Circuit / Question:** You use a loudspeaker (8 Ω) as a microphone with a BJT preamp at 10 mA. For EMC, someone adds a 100 Ω series resistor and a capacitor at the input. What does that do to the noise, and how would you build the front end instead?
- **Simulink Model File:** [`q8_13_speaker_mic_1.slx`](../../../../simulations/models/q8_13_speaker_mic_1.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch08.m`](../../../../simulations/make_waveforms_ch08.m) (`q13`)
- **Reference Waveform:** [`q8_13.png`](../../../../diagrams/waveforms/q8_13.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.35` |
| `MaxStep` | `5e-06` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_vt` | `FromWorkspace` | `VariableName` | `u_vt` |
| `FW_vt` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Iee` | `current_source` | `BlockRotation` | `270` |
| `Iee` | `current_source` | `BlockMirror` | `on` |
| `Iee` | `current_source` | `LibraryVersion` | `26002000.3` |
| `Iee` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `Iee` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `Iee` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `Iee` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `Iee` | `current_source` | `SchemaVersion` | `1` |
| `Iee` | `current_source` | `dc_current` | `0.0101 A` |
| `Iee` | `current_source` | `ac_current` | `0 A` |
| `Iee` | `current_source` | `ac_shift` | `0 rad` |
| `Iee` | `current_source` | `ac_frequency` | `60 Hz` |
| `Iee` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Disabled 1` |
| `Iee` | `current_source` | `PSD` | `0 A^2/Hz` |
| `Iee` | `current_source` | `sample_time` | `1e-3 s` |
| `Iee` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.NotRepeatable 1` |
| `Iee` | `current_source` | `user_seed` | `0 1` |
| `Iee` | `current_source` | `auto_seed` | `3499211588 1` |
| `Iee` | `current_source` | `i` | `0 A` |
| `Iee` | `current_source` | `v` | `0 V` |
| `Inb1` | `current_source` | `BlockRotation` | `270` |
| `Inb1` | `current_source` | `BlockMirror` | `on` |
| `Inb1` | `current_source` | `LibraryVersion` | `26002000.3` |
| `Inb1` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `Inb1` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `Inb1` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `Inb1` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `Inb1` | `current_source` | `SchemaVersion` | `1` |
| `Inb1` | `current_source` | `dc_current` | `0 A` |
| `Inb1` | `current_source` | `ac_current` | `0 A` |
| `Inb1` | `current_source` | `ac_shift` | `0 rad` |
| `Inb1` | `current_source` | `ac_frequency` | `60 Hz` |
| `Inb1` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Inb1` | `current_source` | `PSD` | `0 A^2/Hz` |
| `Inb1` | `current_source` | `sample_time` | `2e-05 s` |
| `Inb1` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Inb1` | `current_source` | `user_seed` | `731 1` |
| `Inb1` | `current_source` | `auto_seed` | `2715962282 1` |
| `Inb1` | `current_source` | `i` | `0 A` |
| `Inb1` | `current_source` | `v` | `0 V` |
| `Inc1` | `current_source` | `BlockRotation` | `270` |
| `Inc1` | `current_source` | `BlockMirror` | `on` |
| `Inc1` | `current_source` | `LibraryVersion` | `26002000.3` |
| `Inc1` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `Inc1` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `Inc1` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `Inc1` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `Inc1` | `current_source` | `SchemaVersion` | `1` |
| `Inc1` | `current_source` | `dc_current` | `0 A` |
| `Inc1` | `current_source` | `ac_current` | `0 A` |
| `Inc1` | `current_source` | `ac_shift` | `0 rad` |
| `Inc1` | `current_source` | `ac_frequency` | `60 Hz` |
| `Inc1` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Inc1` | `current_source` | `PSD` | `0 A^2/Hz` |
| `Inc1` | `current_source` | `sample_time` | `2e-05 s` |
| `Inc1` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Inc1` | `current_source` | `user_seed` | `721 1` |
| `Inc1` | `current_source` | `auto_seed` | `3922919431 1` |
| `Inc1` | `current_source` | `i` | `0 A` |
| `Inc1` | `current_source` | `v` | `0 V` |
| `Rbb1n` | `voltage_source` | `BlockRotation` | `270` |
| `Rbb1n` | `voltage_source` | `BlockMirror` | `on` |
| `Rbb1n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Rbb1n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Rbb1n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Rbb1n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Rbb1n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Rbb1n` | `voltage_source` | `SchemaVersion` | `1` |
| `Rbb1n` | `voltage_source` | `dc_voltage` | `0 V` |
| `Rbb1n` | `voltage_source` | `ac_voltage` | `0 V` |
| `Rbb1n` | `voltage_source` | `ac_shift` | `0 rad` |
| `Rbb1n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Rbb1n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Rbb1n` | `voltage_source` | `PSD` | `0 V^2/Hz` |
| `Rbb1n` | `voltage_source` | `sample_time` | `2e-05 s` |
| `Rbb1n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Rbb1n` | `voltage_source` | `user_seed` | `711 1` |
| `Rbb1n` | `voltage_source` | `auto_seed` | `545404223 1` |
| `Rbb1n` | `voltage_source` | `i` | `0 A` |
| `Rbb1n` | `voltage_source` | `v` | `0 V` |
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
| `Rsn` | `voltage_source` | `PSD` | `0 V^2/Hz` |
| `Rsn` | `voltage_source` | `sample_time` | `2e-05 s` |
| `Rsn` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Rsn` | `voltage_source` | `user_seed` | `700 1` |
| `Rsn` | `voltage_source` | `auto_seed` | `3890346746 1` |
| `Rsn` | `voltage_source` | `i` | `0 A` |
| `Rsn` | `voltage_source` | `v` | `0 V` |
| `Vcc` | `dc_voltage` | `BlockRotation` | `270` |
| `Vcc` | `dc_voltage` | `BlockMirror` | `on` |
| `Vcc` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vcc` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vcc` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vcc` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vcc` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vcc` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vcc` | `dc_voltage` | `v0` | `10 V` |
| `Vee` | `dc_voltage` | `BlockRotation` | `270` |
| `Vee` | `dc_voltage` | `BlockMirror` | `on` |
| `Vee` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vee` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vee` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vee` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vee` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vee` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vee` | `dc_voltage` | `v0` | `10 V` |
| `Vt` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vt` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vt` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vt` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vt` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vt` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vt` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vt` | `controlled_voltage` | `SchemaVersion` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (20 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Ce` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `FW_vt` | `FromWorkspace` | `FromWorkspace` | — |
| 3 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 4 | `Iee` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 5 | `Inb1` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 6 | `Inc1` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 7 | `PS2S_vc` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `Q1` | `Simscape variant` | `ee_lib/Semiconductors & Converters/NPN Bipolar Transistor` | `B`, `C`, `E` |
| 9 | `RC` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 10 | `Rbb1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 11 | `Rbb1n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 12 | `Rs` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 13 | `Rsn` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 14 | `S2PS_vt` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 15 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 16 | `VS_vc` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 17 | `Vcc` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 18 | `Vee` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 19 | `Vt` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 20 | `log_vc` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Ce` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `10 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `-0.714724 V` |

#### 2. `FW_vt` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_vt` |
| `OutputAfterFinalValue` | `Holding final value` |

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

#### 4. `Iee` — `current_source`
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
| `dc_current` | `0.0101 A` |
| `ac_current` | `0 A` |
| `ac_shift` | `0 rad` |
| `ac_frequency` | `60 Hz` |
| `noise_mode` | `ee.enum.sources.noise.Disabled 1` |
| `PSD` | `0 A^2/Hz` |
| `sample_time` | `1e-3 s` |
| `repeatability` | `ee.enum.sources.repeatability.NotRepeatable 1` |
| `user_seed` | `0 1` |
| `auto_seed` | `3499211588 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 5. `Inb1` — `current_source`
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
| `PSD` | `0 A^2/Hz` |
| `sample_time` | `2e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `731 1` |
| `auto_seed` | `2715962282 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 6. `Inc1` — `current_source`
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
| `PSD` | `0 A^2/Hz` |
| `sample_time` | `2e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `721 1` |
| `auto_seed` | `3922919431 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 7. `PS2S_vc` — `PS-Simulink Converter`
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

#### 8. `Q1` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/NPN Bipolar Transistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.bjt_npn` |
| `ComponentPath` | `ee.semiconductors.bjt_npn` |
| `ComponentVariants` | `["ee.semiconductors.bjt_npn","ee.semiconductors.bjt_npn_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:bjt_npn_sscx:noThermalPort","physmod:ee:library:comments:semiconductors:bjt_npn_sscx:showThermalPort"]` |
| `SchemaVersion` | `1` |
| `parameterization` | `2 1` |
| `BF` | `100 1` |
| `IS` | `1e-14 A` |
| `VAF` | `200 V` |
| `hfe` | `100 1` |
| `hoe` | `50e-6 1/Ohm` |
| `Ic_h` | `1 mA` |
| `Vce_h` | `5 V` |
| `V1` | `0.55 V` |
| `I1` | `0.5 mA` |
| `BR` | `1 1` |
| `Tmeas` | `25 degC` |
| `RC` | `0.01 Ohm` |
| `RE` | `1e-4 Ohm` |
| `RB` | `0.001 Ohm` |
| `C_BC` | `0.1 pF` |
| `C_BE` | `0.1 pF` |
| `TF` | `0 us` |
| `TR` | `0 us` |
| `prmDatasheet` | `1 1` |
| `prmEquCoeff` | `1 1` |
| `hfe_T2` | `125 1` |
| `XTB` | `0 1` |
| `V1_T2` | `0.45 V` |
| `I1_T2` | `0.5 mA` |
| `Tmeas2` | `125 degC` |
| `EG` | `1.11 eV` |
| `XTI` | `3 1` |
| `TdeviceDatasheet` | `25 degC` |
| `TdeviceEquCoeff` | `25 degC` |
| `ec` | `1 1` |
| `ib` | `0 A` |
| `ic` | `0 A` |
| `vce` | `0 V` |
| `vbe` | `0 V` |
| `Qbc_priority` | `High` |
| `Qbc` | `0 C` |
| `Qbe_priority` | `High` |
| `Qbe` | `0 C` |
| `thermal_network_parameterization` | `ee.enum.thermalNetworkTopology.junctionCase 1` |
| `Rth` | `[0, 10] K/W` |
| `Rth_Cauer` | `[1, 3, 10] K/W` |
| `Rth_Foster` | `[.08, .14, .22, .16] K/W` |
| `thermal_mass_parameterization` | `ee.enum.thermalNetwork.timeconstant 1` |
| `thermal_mass` | `[0, 1] J/K` |
| `thermal_mass_Cauer` | `[.1, .3, 1] J/K` |
| `thermal_mass_Foster` | `[.001, .005, .05, .5] J/K` |
| `thermal_time_constant` | `[0, 10] s` |
| `thermal_time_constant_Cauer` | `[1, 3, 10] s` |
| `thermal_time_constant_Foster` | `[7e-05, .0007, .01, .08] s` |
| `thermal_mass_initial_temperatures` | `[25, 25] degC` |
| `thermal_mass_initial_temperatures_Cauer` | `[25, 25, 25] degC` |
| `Tvec_initial_Foster` | `[25, 25, 25, 25] degC` |

#### 9. `RC` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `500 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 10. `Rbb1` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `40 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 11. `Rbb1n` — `voltage_source`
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
| `sample_time` | `2e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `711 1` |
| `auto_seed` | `545404223 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 12. `Rs` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `8 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 13. `Rsn` — `voltage_source`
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
| `sample_time` | `2e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `700 1` |
| `auto_seed` | `3890346746 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 14. `S2PS_vt` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 15. `Solver` — `Solver Configuration`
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

#### 16. `VS_vc` — `voltage`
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

#### 17. `Vcc` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `10 V` |

#### 18. `Vee` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `10 V` |

#### 19. `Vt` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 20. `log_vc` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vc` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `GND [V]` ↔ `Solver [rconn:1]`, `Vt [n]`, `VS_vc [n]`, `Vee [p]`, `Vcc [n]`, `Ce [n]`
2. Connect `Vcc [p]` ↔ `RC [p]`
3. Connect `S2PS_vt [rconn:1]` ↔ `Vt [vT]`
4. Connect `Rbb1n [n]` ↔ `Rs [p]`
5. Connect `VS_vc [V]` ↔ `PS2S_vc [lconn:1]`
6. Connect `VS_vc [p]` ↔ `Q1 [C]`, `Inc1 [p]`, `RC [n]`
7. Connect `Vt [p]` ↔ `Rsn [n]`
8. Connect `Q1 [E]` ↔ `Inb1 [n]`, `Inc1 [n]`, `Ce [p]`, `Iee [n]`
9. Connect `Inb1 [p]` ↔ `Q1 [B]`, `Rbb1 [p]`
10. Connect `Iee [p]` ↔ `Vee [n]`
11. Connect `Rbb1 [n]` ↔ `Rbb1n [p]`
12. Connect `Rs [n]` ↔ `Rsn [p]`

### Signal (Simulink) Connections

1. Route `FW_vt [out:1]` → `S2PS_vt [in:1]`
2. Route `PS2S_vc [out:1]` → `log_vc [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q8_13_speaker_mic_1.slx');
out = sim('q8_13_speaker_mic_1');
```

![Waveform for q8_13_speaker_mic_1](../../../../diagrams/waveforms/q8_13.png)
