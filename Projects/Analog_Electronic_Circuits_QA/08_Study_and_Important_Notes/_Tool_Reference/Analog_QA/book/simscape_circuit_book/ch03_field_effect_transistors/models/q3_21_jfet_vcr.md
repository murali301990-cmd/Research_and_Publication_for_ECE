# Q3.21 — q3_21_jfet_vcr

- **Topic:** T3.5 FETs as Variable Resistors; FET Gate Current
- **Circuit / Question:** How do you use a JFET as a voltage-controlled resistor, and why does its resistance change with the signal? Show how feeding half the drain voltage back to the gate linearizes it.
- **Simulink Model File:** [`q3_21_jfet_vcr.slx`](../../../../simulations/models/q3_21_jfet_vcr.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch03.m`](../../../../simulations/make_waveforms_ch03.m) (`q21`)
- **Reference Waveform:** [`q3_21.png`](../../../../diagrams/waveforms/q3_21.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `1` |
| `MaxStep` | `1e-3` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_vd` | `FromWorkspace` | `VariableName` | `u_vd` |
| `FW_vd` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `VD` | `controlled_voltage` | `BlockRotation` | `270` |
| `VD` | `controlled_voltage` | `BlockMirror` | `on` |
| `VD` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `VD` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `VD` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `VD` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `VD` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `VD` | `controlled_voltage` | `SchemaVersion` | `1` |
| `VGla` | `dc_voltage` | `BlockRotation` | `270` |
| `VGla` | `dc_voltage` | `BlockMirror` | `on` |
| `VGla` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `VGla` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `VGla` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `VGla` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `VGla` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `VGla` | `dc_voltage` | `SchemaVersion` | `1` |
| `VGla` | `dc_voltage` | `v0` | `0 V` |
| `VGlb` | `dc_voltage` | `BlockRotation` | `270` |
| `VGlb` | `dc_voltage` | `BlockMirror` | `on` |
| `VGlb` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `VGlb` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `VGlb` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `VGlb` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `VGlb` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `VGlb` | `dc_voltage` | `SchemaVersion` | `1` |
| `VGlb` | `dc_voltage` | `v0` | `-1 V` |
| `VGlc` | `dc_voltage` | `BlockRotation` | `270` |
| `VGlc` | `dc_voltage` | `BlockMirror` | `on` |
| `VGlc` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `VGlc` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `VGlc` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `VGlc` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `VGlc` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `VGlc` | `dc_voltage` | `SchemaVersion` | `1` |
| `VGlc` | `dc_voltage` | `v0` | `-2 V` |
| `VGpa` | `dc_voltage` | `BlockRotation` | `270` |
| `VGpa` | `dc_voltage` | `BlockMirror` | `on` |
| `VGpa` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `VGpa` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `VGpa` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `VGpa` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `VGpa` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `VGpa` | `dc_voltage` | `SchemaVersion` | `1` |
| `VGpa` | `dc_voltage` | `v0` | `0 V` |
| `VGpb` | `dc_voltage` | `BlockRotation` | `270` |
| `VGpb` | `dc_voltage` | `BlockMirror` | `on` |
| `VGpb` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `VGpb` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `VGpb` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `VGpb` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `VGpb` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `VGpb` | `dc_voltage` | `SchemaVersion` | `1` |
| `VGpb` | `dc_voltage` | `v0` | `-0.5 V` |
| `VGpc` | `dc_voltage` | `BlockRotation` | `270` |
| `VGpc` | `dc_voltage` | `BlockMirror` | `on` |
| `VGpc` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `VGpc` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `VGpc` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `VGpc` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `VGpc` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `VGpc` | `dc_voltage` | `SchemaVersion` | `1` |
| `VGpc` | `dc_voltage` | `v0` | `-1 V` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_vd` | `VD:R1` | `[0 -0.55; 1 0.55]` | `V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (44 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `FW_vd` | `FromWorkspace` | `FromWorkspace` | — |
| 2 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 3 | `IS_ila` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 4 | `IS_ilb` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 5 | `IS_ilc` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 6 | `IS_ipa` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 7 | `IS_ipb` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 8 | `IS_ipc` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 9 | `La` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel JFET` | `G`, `D`, `S` |
| 10 | `Lb` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel JFET` | `G`, `D`, `S` |
| 11 | `Lc` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel JFET` | `G`, `D`, `S` |
| 12 | `PS2S_ila` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 13 | `PS2S_ilb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 14 | `PS2S_ilc` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 15 | `PS2S_ipa` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 16 | `PS2S_ipb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 17 | `PS2S_ipc` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 18 | `PS2S_vds` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 19 | `Pa` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel JFET` | `G`, `D`, `S` |
| 20 | `Pb` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel JFET` | `G`, `D`, `S` |
| 21 | `Pc` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel JFET` | `G`, `D`, `S` |
| 22 | `R1a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 23 | `R1b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 24 | `R1c` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 25 | `R2a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 26 | `R2b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 27 | `R2c` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 28 | `S2PS_vd` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 29 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 30 | `VD` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 31 | `VGla` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 32 | `VGlb` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 33 | `VGlc` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 34 | `VGpa` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 35 | `VGpb` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 36 | `VGpc` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 37 | `VS_vds` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 38 | `log_ila` | `ToWorkspace` | `ToWorkspace` | — |
| 39 | `log_ilb` | `ToWorkspace` | `ToWorkspace` | — |
| 40 | `log_ilc` | `ToWorkspace` | `ToWorkspace` | — |
| 41 | `log_ipa` | `ToWorkspace` | `ToWorkspace` | — |
| 42 | `log_ipb` | `ToWorkspace` | `ToWorkspace` | — |
| 43 | `log_ipc` | `ToWorkspace` | `ToWorkspace` | — |
| 44 | `log_vds` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `FW_vd` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_vd` |
| `OutputAfterFinalValue` | `Holding final value` |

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

#### 3. `IS_ila` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 4. `IS_ilb` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 5. `IS_ilc` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 6. `IS_ipa` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 7. `IS_ipb` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 8. `IS_ipc` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 9. `La` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/N-Channel JFET`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.n_jfet` |
| `ComponentPath` | `ee.semiconductors.n_jfet` |
| `ComponentVariants` | `["ee.semiconductors.n_jfet","ee.semiconductors.n_jfet_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:n_jfet_sscx:noThermalPort","physmod:ee:library:comments:semiconductors:n_jfet_sscx:showThermalPort"]` |
| `SchemaVersion` | `1` |
| `parameterization` | `ee.enum.semiconductors.paramJFET.equationParameters 1` |
| `Beta` | `0.00125 A/V^2` |
| `IS` | `1e-14 A` |
| `Tmeas` | `25 degC` |
| `Vt0` | `-2 V` |
| `Lchannel` | `0 1/V` |
| `Idss` | `3 mA` |
| `Idss_v` | `[0, 15] V` |
| `ssig` | `[3000, 10] uS` |
| `ssig_v` | `[0, 15] V` |
| `RS` | `0.0001 Ohm` |
| `RD` | `0.01 Ohm` |
| `C_param` | `ee.enum.semiconductors.paramJFET.dataSheet 1` |
| `C_GS` | `3 pF` |
| `C_GD` | `1.5 pF` |
| `C_iss` | `4.5 pF` |
| `C_rss` | `1.5 pF` |
| `prmDatasheet` | `ee.enum.semiconductors.paramJFETTemperature.none 1` |
| `prmEquCoeff` | `ee.enum.semiconductors.paramJFETTemperature.none 1` |
| `Igss_T2` | `-200 nA` |
| `Idss_T2` | `2.5 mA` |
| `Tmeas2` | `125 degC` |
| `TdeviceDatasheet` | `25 degC` |
| `BEXDatasheet` | `-1.5 1` |
| `EG` | `1.11 eV` |
| `XTI` | `3 1` |
| `dVt0_dT` | `-2 mV/K` |
| `BEXEquCoeff` | `-1.5 1` |
| `TdeviceEquCoeff` | `25 degC` |
| `Igss` | `-1 nA` |
| `i_g` | `0 A` |
| `i_d` | `0 A` |
| `vgs` | `0 V` |
| `vgd` | `0 V` |
| `v_Cgs_priority` | `High` |
| `v_Cgs` | `0 V` |
| `v_Cgd_priority` | `High` |
| `v_Cgd` | `0 V` |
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

#### 10. `Lb` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/N-Channel JFET`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.n_jfet` |
| `ComponentPath` | `ee.semiconductors.n_jfet` |
| `ComponentVariants` | `["ee.semiconductors.n_jfet","ee.semiconductors.n_jfet_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:n_jfet_sscx:noThermalPort","physmod:ee:library:comments:semiconductors:n_jfet_sscx:showThermalPort"]` |
| `SchemaVersion` | `1` |
| `parameterization` | `ee.enum.semiconductors.paramJFET.equationParameters 1` |
| `Beta` | `0.00125 A/V^2` |
| `IS` | `1e-14 A` |
| `Tmeas` | `25 degC` |
| `Vt0` | `-2 V` |
| `Lchannel` | `0 1/V` |
| `Idss` | `3 mA` |
| `Idss_v` | `[0, 15] V` |
| `ssig` | `[3000, 10] uS` |
| `ssig_v` | `[0, 15] V` |
| `RS` | `0.0001 Ohm` |
| `RD` | `0.01 Ohm` |
| `C_param` | `ee.enum.semiconductors.paramJFET.dataSheet 1` |
| `C_GS` | `3 pF` |
| `C_GD` | `1.5 pF` |
| `C_iss` | `4.5 pF` |
| `C_rss` | `1.5 pF` |
| `prmDatasheet` | `ee.enum.semiconductors.paramJFETTemperature.none 1` |
| `prmEquCoeff` | `ee.enum.semiconductors.paramJFETTemperature.none 1` |
| `Igss_T2` | `-200 nA` |
| `Idss_T2` | `2.5 mA` |
| `Tmeas2` | `125 degC` |
| `TdeviceDatasheet` | `25 degC` |
| `BEXDatasheet` | `-1.5 1` |
| `EG` | `1.11 eV` |
| `XTI` | `3 1` |
| `dVt0_dT` | `-2 mV/K` |
| `BEXEquCoeff` | `-1.5 1` |
| `TdeviceEquCoeff` | `25 degC` |
| `Igss` | `-1 nA` |
| `i_g` | `0 A` |
| `i_d` | `0 A` |
| `vgs` | `0 V` |
| `vgd` | `0 V` |
| `v_Cgs_priority` | `High` |
| `v_Cgs` | `0 V` |
| `v_Cgd_priority` | `High` |
| `v_Cgd` | `0 V` |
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

#### 11. `Lc` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/N-Channel JFET`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.n_jfet` |
| `ComponentPath` | `ee.semiconductors.n_jfet` |
| `ComponentVariants` | `["ee.semiconductors.n_jfet","ee.semiconductors.n_jfet_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:n_jfet_sscx:noThermalPort","physmod:ee:library:comments:semiconductors:n_jfet_sscx:showThermalPort"]` |
| `SchemaVersion` | `1` |
| `parameterization` | `ee.enum.semiconductors.paramJFET.equationParameters 1` |
| `Beta` | `0.00125 A/V^2` |
| `IS` | `1e-14 A` |
| `Tmeas` | `25 degC` |
| `Vt0` | `-2 V` |
| `Lchannel` | `0 1/V` |
| `Idss` | `3 mA` |
| `Idss_v` | `[0, 15] V` |
| `ssig` | `[3000, 10] uS` |
| `ssig_v` | `[0, 15] V` |
| `RS` | `0.0001 Ohm` |
| `RD` | `0.01 Ohm` |
| `C_param` | `ee.enum.semiconductors.paramJFET.dataSheet 1` |
| `C_GS` | `3 pF` |
| `C_GD` | `1.5 pF` |
| `C_iss` | `4.5 pF` |
| `C_rss` | `1.5 pF` |
| `prmDatasheet` | `ee.enum.semiconductors.paramJFETTemperature.none 1` |
| `prmEquCoeff` | `ee.enum.semiconductors.paramJFETTemperature.none 1` |
| `Igss_T2` | `-200 nA` |
| `Idss_T2` | `2.5 mA` |
| `Tmeas2` | `125 degC` |
| `TdeviceDatasheet` | `25 degC` |
| `BEXDatasheet` | `-1.5 1` |
| `EG` | `1.11 eV` |
| `XTI` | `3 1` |
| `dVt0_dT` | `-2 mV/K` |
| `BEXEquCoeff` | `-1.5 1` |
| `TdeviceEquCoeff` | `25 degC` |
| `Igss` | `-1 nA` |
| `i_g` | `0 A` |
| `i_d` | `0 A` |
| `vgs` | `0 V` |
| `vgd` | `0 V` |
| `v_Cgs_priority` | `High` |
| `v_Cgs` | `0 V` |
| `v_Cgd_priority` | `High` |
| `v_Cgd` | `0 V` |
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

#### 12. `PS2S_ila` — `PS-Simulink Converter`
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
| `Unit` | `A` |
| `AffineConversion` | `off` |

#### 13. `PS2S_ilb` — `PS-Simulink Converter`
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
| `Unit` | `A` |
| `AffineConversion` | `off` |

#### 14. `PS2S_ilc` — `PS-Simulink Converter`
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
| `Unit` | `A` |
| `AffineConversion` | `off` |

#### 15. `PS2S_ipa` — `PS-Simulink Converter`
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
| `Unit` | `A` |
| `AffineConversion` | `off` |

#### 16. `PS2S_ipb` — `PS-Simulink Converter`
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
| `Unit` | `A` |
| `AffineConversion` | `off` |

#### 17. `PS2S_ipc` — `PS-Simulink Converter`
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
| `Unit` | `A` |
| `AffineConversion` | `off` |

#### 18. `PS2S_vds` — `PS-Simulink Converter`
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

#### 19. `Pa` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/N-Channel JFET`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.n_jfet` |
| `ComponentPath` | `ee.semiconductors.n_jfet` |
| `ComponentVariants` | `["ee.semiconductors.n_jfet","ee.semiconductors.n_jfet_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:n_jfet_sscx:noThermalPort","physmod:ee:library:comments:semiconductors:n_jfet_sscx:showThermalPort"]` |
| `SchemaVersion` | `1` |
| `parameterization` | `ee.enum.semiconductors.paramJFET.equationParameters 1` |
| `Beta` | `0.00125 A/V^2` |
| `IS` | `1e-14 A` |
| `Tmeas` | `25 degC` |
| `Vt0` | `-2 V` |
| `Lchannel` | `0 1/V` |
| `Idss` | `3 mA` |
| `Idss_v` | `[0, 15] V` |
| `ssig` | `[3000, 10] uS` |
| `ssig_v` | `[0, 15] V` |
| `RS` | `0.0001 Ohm` |
| `RD` | `0.01 Ohm` |
| `C_param` | `ee.enum.semiconductors.paramJFET.dataSheet 1` |
| `C_GS` | `3 pF` |
| `C_GD` | `1.5 pF` |
| `C_iss` | `4.5 pF` |
| `C_rss` | `1.5 pF` |
| `prmDatasheet` | `ee.enum.semiconductors.paramJFETTemperature.none 1` |
| `prmEquCoeff` | `ee.enum.semiconductors.paramJFETTemperature.none 1` |
| `Igss_T2` | `-200 nA` |
| `Idss_T2` | `2.5 mA` |
| `Tmeas2` | `125 degC` |
| `TdeviceDatasheet` | `25 degC` |
| `BEXDatasheet` | `-1.5 1` |
| `EG` | `1.11 eV` |
| `XTI` | `3 1` |
| `dVt0_dT` | `-2 mV/K` |
| `BEXEquCoeff` | `-1.5 1` |
| `TdeviceEquCoeff` | `25 degC` |
| `Igss` | `-1 nA` |
| `i_g` | `0 A` |
| `i_d` | `0 A` |
| `vgs` | `0 V` |
| `vgd` | `0 V` |
| `v_Cgs_priority` | `High` |
| `v_Cgs` | `0 V` |
| `v_Cgd_priority` | `High` |
| `v_Cgd` | `0 V` |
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

#### 20. `Pb` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/N-Channel JFET`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.n_jfet` |
| `ComponentPath` | `ee.semiconductors.n_jfet` |
| `ComponentVariants` | `["ee.semiconductors.n_jfet","ee.semiconductors.n_jfet_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:n_jfet_sscx:noThermalPort","physmod:ee:library:comments:semiconductors:n_jfet_sscx:showThermalPort"]` |
| `SchemaVersion` | `1` |
| `parameterization` | `ee.enum.semiconductors.paramJFET.equationParameters 1` |
| `Beta` | `0.00125 A/V^2` |
| `IS` | `1e-14 A` |
| `Tmeas` | `25 degC` |
| `Vt0` | `-2 V` |
| `Lchannel` | `0 1/V` |
| `Idss` | `3 mA` |
| `Idss_v` | `[0, 15] V` |
| `ssig` | `[3000, 10] uS` |
| `ssig_v` | `[0, 15] V` |
| `RS` | `0.0001 Ohm` |
| `RD` | `0.01 Ohm` |
| `C_param` | `ee.enum.semiconductors.paramJFET.dataSheet 1` |
| `C_GS` | `3 pF` |
| `C_GD` | `1.5 pF` |
| `C_iss` | `4.5 pF` |
| `C_rss` | `1.5 pF` |
| `prmDatasheet` | `ee.enum.semiconductors.paramJFETTemperature.none 1` |
| `prmEquCoeff` | `ee.enum.semiconductors.paramJFETTemperature.none 1` |
| `Igss_T2` | `-200 nA` |
| `Idss_T2` | `2.5 mA` |
| `Tmeas2` | `125 degC` |
| `TdeviceDatasheet` | `25 degC` |
| `BEXDatasheet` | `-1.5 1` |
| `EG` | `1.11 eV` |
| `XTI` | `3 1` |
| `dVt0_dT` | `-2 mV/K` |
| `BEXEquCoeff` | `-1.5 1` |
| `TdeviceEquCoeff` | `25 degC` |
| `Igss` | `-1 nA` |
| `i_g` | `0 A` |
| `i_d` | `0 A` |
| `vgs` | `0 V` |
| `vgd` | `0 V` |
| `v_Cgs_priority` | `High` |
| `v_Cgs` | `0 V` |
| `v_Cgd_priority` | `High` |
| `v_Cgd` | `0 V` |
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

#### 21. `Pc` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/N-Channel JFET`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.n_jfet` |
| `ComponentPath` | `ee.semiconductors.n_jfet` |
| `ComponentVariants` | `["ee.semiconductors.n_jfet","ee.semiconductors.n_jfet_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:n_jfet_sscx:noThermalPort","physmod:ee:library:comments:semiconductors:n_jfet_sscx:showThermalPort"]` |
| `SchemaVersion` | `1` |
| `parameterization` | `ee.enum.semiconductors.paramJFET.equationParameters 1` |
| `Beta` | `0.00125 A/V^2` |
| `IS` | `1e-14 A` |
| `Tmeas` | `25 degC` |
| `Vt0` | `-2 V` |
| `Lchannel` | `0 1/V` |
| `Idss` | `3 mA` |
| `Idss_v` | `[0, 15] V` |
| `ssig` | `[3000, 10] uS` |
| `ssig_v` | `[0, 15] V` |
| `RS` | `0.0001 Ohm` |
| `RD` | `0.01 Ohm` |
| `C_param` | `ee.enum.semiconductors.paramJFET.dataSheet 1` |
| `C_GS` | `3 pF` |
| `C_GD` | `1.5 pF` |
| `C_iss` | `4.5 pF` |
| `C_rss` | `1.5 pF` |
| `prmDatasheet` | `ee.enum.semiconductors.paramJFETTemperature.none 1` |
| `prmEquCoeff` | `ee.enum.semiconductors.paramJFETTemperature.none 1` |
| `Igss_T2` | `-200 nA` |
| `Idss_T2` | `2.5 mA` |
| `Tmeas2` | `125 degC` |
| `TdeviceDatasheet` | `25 degC` |
| `BEXDatasheet` | `-1.5 1` |
| `EG` | `1.11 eV` |
| `XTI` | `3 1` |
| `dVt0_dT` | `-2 mV/K` |
| `BEXEquCoeff` | `-1.5 1` |
| `TdeviceEquCoeff` | `25 degC` |
| `Igss` | `-1 nA` |
| `i_g` | `0 A` |
| `i_d` | `0 A` |
| `vgs` | `0 V` |
| `vgd` | `0 V` |
| `v_Cgs_priority` | `High` |
| `v_Cgs` | `0 V` |
| `v_Cgd_priority` | `High` |
| `v_Cgd` | `0 V` |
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

#### 22. `R1a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `100e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 23. `R1b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `100e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 24. `R1c` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `100e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 25. `R2a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `100e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 26. `R2b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `100e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 27. `R2c` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `100e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 28. `S2PS_vd` — `Simulink-PS Converter`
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

#### 29. `Solver` — `Solver Configuration`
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
| `DoDC` | `on` |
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

#### 30. `VD` — `controlled_voltage`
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

#### 31. `VGla` — `dc_voltage`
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
| `v0` | `0 V` |

#### 32. `VGlb` — `dc_voltage`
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
| `v0` | `-1 V` |

#### 33. `VGlc` — `dc_voltage`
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
| `v0` | `-2 V` |

#### 34. `VGpa` — `dc_voltage`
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
| `v0` | `0 V` |

#### 35. `VGpb` — `dc_voltage`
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
| `v0` | `-0.5 V` |

#### 36. `VGpc` — `dc_voltage`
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
| `v0` | `-1 V` |

#### 37. `VS_vds` — `voltage`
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

#### 38. `log_ila` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ila` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 39. `log_ilb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ilb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 40. `log_ilc` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ilc` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 41. `log_ipa` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ipa` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 42. `log_ipb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ipb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 43. `log_ipc` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ipc` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 44. `log_vds` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vds` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `GND [V]`
2. Connect `S2PS_vd [rconn:1]` ↔ `VD [vT]`
3. Connect `VS_vds [p]` ↔ `IS_ipa [p]`, `IS_ila [p]`, `IS_ipb [p]`, `IS_ilb [p]`, `IS_ipc [p]`, `VD [p]`, `IS_ilc [p]`
4. Connect `VS_vds [V]` ↔ `PS2S_vds [lconn:1]`
5. Connect `VGpa [p]` ↔ `Pa [G]`
6. Connect `IS_ipa [n]` ↔ `Pa [D]`
7. Connect `IS_ipa [I]` ↔ `PS2S_ipa [lconn:1]`
8. Connect `VGla [p]` ↔ `R2a [p]`
9. Connect `IS_ila [I]` ↔ `PS2S_ila [lconn:1]`
10. Connect `VGpb [p]` ↔ `Pb [G]`
11. Connect `IS_ipb [n]` ↔ `Pb [D]`
12. Connect `IS_ipb [I]` ↔ `PS2S_ipb [lconn:1]`
13. Connect `VGlb [p]` ↔ `R2b [p]`
14. Connect `IS_ilb [I]` ↔ `PS2S_ilb [lconn:1]`
15. Connect `VGpc [p]` ↔ `Pc [G]`
16. Connect `IS_ipc [n]` ↔ `Pc [D]`
17. Connect `IS_ipc [I]` ↔ `PS2S_ipc [lconn:1]`
18. Connect `VGlc [p]` ↔ `R2c [p]`
19. Connect `IS_ilc [I]` ↔ `PS2S_ilc [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_vd [out:1]` → `S2PS_vd [in:1]`
2. Route `PS2S_vds [out:1]` → `log_vds [in:1]`
3. Route `PS2S_ipa [out:1]` → `log_ipa [in:1]`
4. Route `PS2S_ila [out:1]` → `log_ila [in:1]`
5. Route `PS2S_ipb [out:1]` → `log_ipb [in:1]`
6. Route `PS2S_ilb [out:1]` → `log_ilb [in:1]`
7. Route `PS2S_ipc [out:1]` → `log_ipc [in:1]`
8. Route `PS2S_ilc [out:1]` → `log_ilc [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q3_21_jfet_vcr.slx');
out = sim('q3_21_jfet_vcr');
```

![Waveform for q3_21_jfet_vcr](../../../../diagrams/waveforms/q3_21.png)
