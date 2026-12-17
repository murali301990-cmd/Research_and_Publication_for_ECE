# Q8.20 — q8_20_transformer_stepup

- **Topic:** T8.4 Low-Noise Design with BJTs and JFETs; the BJT–FET Shootout
- **Circuit / Question:** A 10 Ω source (a moving-coil pickup, a low-impedance sensor) feeds an amplifier with 2 nV/√Hz and 0.5 pA/√Hz. Why does a 1:10 step-up transformer improve the SNR by about 13 dB?
- **Simulink Model File:** [`q8_20_transformer_stepup.slx`](../../../../simulations/models/q8_20_transformer_stepup.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch08.m`](../../../../simulations/make_waveforms_ch08.m) (`q20`)
- **Reference Waveform:** [`q8_20.png`](../../../../diagrams/waveforms/q8_20.png)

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
| `En1` | `voltage_source` | `PSD` | `4e-18 V^2/Hz` |
| `En1` | `voltage_source` | `sample_time` | `5e-05 s` |
| `En1` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `En1` | `voltage_source` | `user_seed` | `981 1` |
| `En1` | `voltage_source` | `auto_seed` | `3237241810 1` |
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
| `En2` | `voltage_source` | `PSD` | `4e-18 V^2/Hz` |
| `En2` | `voltage_source` | `sample_time` | `5e-05 s` |
| `En2` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `En2` | `voltage_source` | `user_seed` | `982 1` |
| `En2` | `voltage_source` | `auto_seed` | `325791693 1` |
| `En2` | `voltage_source` | `i` | `0 A` |
| `En2` | `voltage_source` | `v` | `0 V` |
| `FW_vs1` | `FromWorkspace` | `VariableName` | `u_vs1` |
| `FW_vs1` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_vs2` | `FromWorkspace` | `VariableName` | `u_vs2` |
| `FW_vs2` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `In1` | `current_source` | `BlockRotation` | `270` |
| `In1` | `current_source` | `BlockMirror` | `on` |
| `In1` | `current_source` | `LibraryVersion` | `26002000.3` |
| `In1` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `In1` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `In1` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `In1` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `In1` | `current_source` | `SchemaVersion` | `1` |
| `In1` | `current_source` | `dc_current` | `0 A` |
| `In1` | `current_source` | `ac_current` | `0 A` |
| `In1` | `current_source` | `ac_shift` | `0 rad` |
| `In1` | `current_source` | `ac_frequency` | `60 Hz` |
| `In1` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `In1` | `current_source` | `PSD` | `2.5e-25 A^2/Hz` |
| `In1` | `current_source` | `sample_time` | `5e-05 s` |
| `In1` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `In1` | `current_source` | `user_seed` | `971 1` |
| `In1` | `current_source` | `auto_seed` | `3252150220 1` |
| `In1` | `current_source` | `i` | `0 A` |
| `In1` | `current_source` | `v` | `0 V` |
| `In2` | `current_source` | `BlockRotation` | `270` |
| `In2` | `current_source` | `BlockMirror` | `on` |
| `In2` | `current_source` | `LibraryVersion` | `26002000.3` |
| `In2` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `In2` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `In2` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `In2` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `In2` | `current_source` | `SchemaVersion` | `1` |
| `In2` | `current_source` | `dc_current` | `0 A` |
| `In2` | `current_source` | `ac_current` | `0 A` |
| `In2` | `current_source` | `ac_shift` | `0 rad` |
| `In2` | `current_source` | `ac_frequency` | `60 Hz` |
| `In2` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `In2` | `current_source` | `PSD` | `2.5e-25 A^2/Hz` |
| `In2` | `current_source` | `sample_time` | `5e-05 s` |
| `In2` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `In2` | `current_source` | `user_seed` | `972 1` |
| `In2` | `current_source` | `auto_seed` | `2438775377 1` |
| `In2` | `current_source` | `i` | `0 A` |
| `In2` | `current_source` | `v` | `0 V` |
| `Rs1n` | `voltage_source` | `BlockRotation` | `270` |
| `Rs1n` | `voltage_source` | `BlockMirror` | `on` |
| `Rs1n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Rs1n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Rs1n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Rs1n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Rs1n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Rs1n` | `voltage_source` | `SchemaVersion` | `1` |
| `Rs1n` | `voltage_source` | `dc_voltage` | `0 V` |
| `Rs1n` | `voltage_source` | `ac_voltage` | `0 V` |
| `Rs1n` | `voltage_source` | `ac_shift` | `0 rad` |
| `Rs1n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Rs1n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Rs1n` | `voltage_source` | `PSD` | `1.6465619974e-19 V^2/Hz` |
| `Rs1n` | `voltage_source` | `sample_time` | `5e-05 s` |
| `Rs1n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Rs1n` | `voltage_source` | `user_seed` | `961 1` |
| `Rs1n` | `voltage_source` | `auto_seed` | `1227669238 1` |
| `Rs1n` | `voltage_source` | `i` | `0 A` |
| `Rs1n` | `voltage_source` | `v` | `0 V` |
| `Rs2n` | `voltage_source` | `BlockRotation` | `270` |
| `Rs2n` | `voltage_source` | `BlockMirror` | `on` |
| `Rs2n` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `Rs2n` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `Rs2n` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `Rs2n` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `Rs2n` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `Rs2n` | `voltage_source` | `SchemaVersion` | `1` |
| `Rs2n` | `voltage_source` | `dc_voltage` | `0 V` |
| `Rs2n` | `voltage_source` | `ac_voltage` | `0 V` |
| `Rs2n` | `voltage_source` | `ac_shift` | `0 rad` |
| `Rs2n` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `Rs2n` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Rs2n` | `voltage_source` | `PSD` | `1.6465619974e-19 V^2/Hz` |
| `Rs2n` | `voltage_source` | `sample_time` | `5e-05 s` |
| `Rs2n` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Rs2n` | `voltage_source` | `user_seed` | `962 1` |
| `Rs2n` | `voltage_source` | `auto_seed` | `1634002471 1` |
| `Rs2n` | `voltage_source` | `i` | `0 A` |
| `Rs2n` | `voltage_source` | `v` | `0 V` |
| `Vs1` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vs1` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vs1` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vs1` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vs1` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vs1` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vs1` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vs1` | `controlled_voltage` | `SchemaVersion` | `1` |
| `Vs2` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vs2` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vs2` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vs2` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vs2` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vs2` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vs2` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vs2` | `controlled_voltage` | `SchemaVersion` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (23 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `En1` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 2 | `En2` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 3 | `FW_vs1` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `FW_vs2` | `FromWorkspace` | `FromWorkspace` | — |
| 5 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 6 | `In1` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 7 | `In2` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 8 | `PS2S_v1` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 9 | `PS2S_v2` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 10 | `Rs1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 11 | `Rs1n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 12 | `Rs2` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 13 | `Rs2n` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 14 | `S2PS_vs1` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 15 | `S2PS_vs2` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 16 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 17 | `T1` | `ideal_transformer` | `fl_lib/Electrical/Electrical Elements/Ideal Transformer` | `p1`, `n1`, `p2`, `n2` |
| 18 | `VS_v1` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 19 | `VS_v2` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 20 | `Vs1` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 21 | `Vs2` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 22 | `log_v1` | `ToWorkspace` | `ToWorkspace` | — |
| 23 | `log_v2` | `ToWorkspace` | `ToWorkspace` | — |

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
| `PSD` | `4e-18 V^2/Hz` |
| `sample_time` | `5e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `981 1` |
| `auto_seed` | `3237241810 1` |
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
| `PSD` | `4e-18 V^2/Hz` |
| `sample_time` | `5e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `982 1` |
| `auto_seed` | `325791693 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 3. `FW_vs1` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_vs1` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 4. `FW_vs2` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_vs2` |
| `OutputAfterFinalValue` | `Holding final value` |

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

#### 6. `In1` — `current_source`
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
| `PSD` | `2.5e-25 A^2/Hz` |
| `sample_time` | `5e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `971 1` |
| `auto_seed` | `3252150220 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 7. `In2` — `current_source`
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
| `PSD` | `2.5e-25 A^2/Hz` |
| `sample_time` | `5e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `972 1` |
| `auto_seed` | `2438775377 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 8. `PS2S_v1` — `PS-Simulink Converter`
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

#### 9. `PS2S_v2` — `PS-Simulink Converter`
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

#### 10. `Rs1` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `10 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 11. `Rs1n` — `voltage_source`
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
| `PSD` | `1.6465619974e-19 V^2/Hz` |
| `sample_time` | `5e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `961 1` |
| `auto_seed` | `1227669238 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 12. `Rs2` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `10 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 13. `Rs2n` — `voltage_source`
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
| `PSD` | `1.6465619974e-19 V^2/Hz` |
| `sample_time` | `5e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `962 1` |
| `auto_seed` | `1634002471 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 14. `S2PS_vs1` — `Simulink-PS Converter`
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

#### 15. `S2PS_vs2` — `Simulink-PS Converter`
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

#### 17. `T1` — `ideal_transformer`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Ideal Transformer`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.ideal_transformer` |
| `ComponentPath` | `foundation.electrical.elements.ideal_transformer` |
| `ComponentVariants` | `["foundation.electrical.elements.ideal_transformer"]` |
| `ComponentVariantNames` | `["ideal_transformer"]` |
| `SchemaVersion` | `1` |
| `n` | `0.1 1` |
| `i1` | `0 A` |
| `v1` | `0 V` |
| `i2` | `0 A` |
| `v2` | `0 V` |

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

#### 20. `Vs1` — `controlled_voltage`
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

#### 21. `Vs2` — `controlled_voltage`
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

#### 22. `log_v1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 23. `log_v2` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v2` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `VS_v1 [V]` ↔ `PS2S_v1 [lconn:1]`
2. Connect `Rs2 [p]` ↔ `T1 [p1]`
3. Connect `S2PS_vs2 [rconn:1]` ↔ `Vs2 [vT]`
4. Connect `VS_v2 [p]` ↔ `En2 [p]`
5. Connect `S2PS_vs1 [rconn:1]` ↔ `Vs1 [vT]`
6. Connect `GND [V]` ↔ `Solver [rconn:1]`, `Vs1 [n]`, `In1 [n]`, `VS_v1 [n]`, `Vs2 [n]`, `VS_v2 [n]`, `T1 [n2]`, `T1 [n1]`, `In2 [n]`
7. Connect `VS_v2 [V]` ↔ `PS2S_v2 [lconn:1]`
8. Connect `VS_v1 [p]` ↔ `En1 [p]`
9. Connect `Rs2 [n]` ↔ `Rs2n [p]`
10. Connect `Vs2 [p]` ↔ `Rs2n [n]`
11. Connect `In2 [p]` ↔ `En2 [n]`, `T1 [p2]`
12. Connect `Vs1 [p]` ↔ `Rs1n [n]`
13. Connect `In1 [p]` ↔ `Rs1 [p]`, `En1 [n]`
14. Connect `Rs1 [n]` ↔ `Rs1n [p]`

### Signal (Simulink) Connections

1. Route `PS2S_v2 [out:1]` → `log_v2 [in:1]`
2. Route `PS2S_v1 [out:1]` → `log_v1 [in:1]`
3. Route `FW_vs2 [out:1]` → `S2PS_vs2 [in:1]`
4. Route `FW_vs1 [out:1]` → `S2PS_vs1 [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q8_20_transformer_stepup.slx');
out = sim('q8_20_transformer_stepup');
```

![Waveform for q8_20_transformer_stepup](../../../../diagrams/waveforms/q8_20.png)
