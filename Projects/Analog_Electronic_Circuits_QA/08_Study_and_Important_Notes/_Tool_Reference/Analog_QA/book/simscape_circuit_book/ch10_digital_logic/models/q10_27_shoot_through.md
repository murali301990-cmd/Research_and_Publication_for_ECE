# Q10.27 — q10_27_shoot_through

- **Topic:** T10.6 Micropower CMOS Design
- **Circuit / Question:** Why do slow input edges waste power in CMOS? Measure the energy per cycle of an inverter (1 pF load) driven with 1 ns, 10 ns, 100 ns and 1 µs edges.
- **Simulink Model File:** [`q10_27_shoot_through.slx`](../../../../simulations/models/q10_27_shoot_through.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch10.m`](../../../../simulations/make_waveforms_ch10.m) (`q27`)
- **Reference Waveform:** [`q10_27.png`](../../../../diagrams/waveforms/q10_27.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `2.5e-06` |
| `MaxStep` | `2e-10` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_in1` | `FromWorkspace` | `VariableName` | `u_in1` |
| `FW_in1` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_in2` | `FromWorkspace` | `VariableName` | `u_in2` |
| `FW_in2` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_in3` | `FromWorkspace` | `VariableName` | `u_in3` |
| `FW_in3` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_in4` | `FromWorkspace` | `VariableName` | `u_in4` |
| `FW_in4` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `VDD` | `dc_voltage` | `BlockRotation` | `270` |
| `VDD` | `dc_voltage` | `BlockMirror` | `on` |
| `VDD` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `VDD` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `VDD` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `VDD` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `VDD` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `VDD` | `dc_voltage` | `SchemaVersion` | `1` |
| `VDD` | `dc_voltage` | `v0` | `3.3 V` |
| `V_in1` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_in1` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_in1` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_in1` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_in1` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_in1` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_in1` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_in1` | `controlled_voltage` | `SchemaVersion` | `1` |
| `V_in2` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_in2` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_in2` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_in2` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_in2` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_in2` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_in2` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_in2` | `controlled_voltage` | `SchemaVersion` | `1` |
| `V_in3` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_in3` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_in3` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_in3` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_in3` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_in3` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_in3` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_in3` | `controlled_voltage` | `SchemaVersion` | `1` |
| `V_in4` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_in4` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_in4` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_in4` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_in4` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_in4` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_in4` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_in4` | `controlled_voltage` | `SchemaVersion` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (51 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `CL1` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `CL2` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `CL3` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 4 | `CL4` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 5 | `FW_in1` | `FromWorkspace` | `FromWorkspace` | — |
| 6 | `FW_in2` | `FromWorkspace` | `FromWorkspace` | — |
| 7 | `FW_in3` | `FromWorkspace` | `FromWorkspace` | — |
| 8 | `FW_in4` | `FromWorkspace` | `FromWorkspace` | — |
| 9 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 10 | `IS_i1` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 11 | `IS_i2` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 12 | `IS_i3` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 13 | `IS_i4` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 14 | `MN1` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 15 | `MN2` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 16 | `MN3` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 17 | `MN4` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 18 | `MP1` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 19 | `MP2` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 20 | `MP3` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 21 | `MP4` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 22 | `PS2S_i1` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 23 | `PS2S_i2` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 24 | `PS2S_i3` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 25 | `PS2S_i4` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 26 | `PS2S_vi1` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 27 | `PS2S_vi2` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 28 | `PS2S_vi3` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 29 | `PS2S_vi4` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 30 | `S2PS_in1` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 31 | `S2PS_in2` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 32 | `S2PS_in3` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 33 | `S2PS_in4` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 34 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 35 | `VDD` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 36 | `VS_vi1` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 37 | `VS_vi2` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 38 | `VS_vi3` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 39 | `VS_vi4` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 40 | `V_in1` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 41 | `V_in2` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 42 | `V_in3` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 43 | `V_in4` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 44 | `log_i1` | `ToWorkspace` | `ToWorkspace` | — |
| 45 | `log_i2` | `ToWorkspace` | `ToWorkspace` | — |
| 46 | `log_i3` | `ToWorkspace` | `ToWorkspace` | — |
| 47 | `log_i4` | `ToWorkspace` | `ToWorkspace` | — |
| 48 | `log_vi1` | `ToWorkspace` | `ToWorkspace` | — |
| 49 | `log_vi2` | `ToWorkspace` | `ToWorkspace` | — |
| 50 | `log_vi3` | `ToWorkspace` | `ToWorkspace` | — |
| 51 | `log_vi4` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `CL1` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 2. `CL2` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 3. `CL3` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 4. `CL4` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 5. `FW_in1` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_in1` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 6. `FW_in2` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_in2` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 7. `FW_in3` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_in3` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 8. `FW_in4` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_in4` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 9. `GND` — `reference`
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

#### 10. `IS_i1` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 11. `IS_i2` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 12. `IS_i3` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 13. `IS_i4` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 14. `MN1` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/N-Channel MOSFET`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.n_mosfet` |
| `ComponentPath` | `ee.semiconductors.n_mosfet` |
| `ComponentVariants` | `["ee.semiconductors.n_mosfet","ee.semiconductors.n_mosfet_thermal","ee.semiconductors.sp_nmos","ee.semiconductors.sp_nmos_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:n_mosfet_sscx:thresholdbased","physmod:ee:library:comments:semiconductors:n_mosfet_sscx:thresholdbasedWithThermal","physmod:ee:library:comments:semiconductors:n_mosfet_sscx:surfacepotentialbased","physmod:ee:library:comments:semiconductors:n_mosfet_sscx:surfacepotentialbasedWithThermal"]` |
| `SchemaVersion` | `1` |
| `paramTerminal` | `ee.enum.mosfet.numberOfTerminals.three 1` |
| `parameterization` | `ee.enum.mosfet.parameterization.datasheet 1` |
| `Beta` | `5.0 A/V^2` |
| `Rds` | `25 Ohm` |
| `Id` | `0.004 A` |
| `Vgs` | `3.3 V` |
| `Vth` | `0.8 V` |
| `Vth0` | `1.7 V` |
| `lam` | `0 1/V` |
| `gamma_vth` | `0.5 V^(1/2)` |
| `phib` | `0.5 V` |
| `Vth1` | `1.9071 V` |
| `Vbs1` | `-1 V` |
| `Vth2` | `2.066 V` |
| `Vbs2` | `-2 V` |
| `Tmeas` | `25 degC` |
| `Vgs_vec` | `[-1, -.5, 2, 3, 4, 5] V` |
| `Vds_vec` | `[0, 2, 4, 8, 12, 16, 20] V` |
| `Vbs_vec` | `[0, -4, -6, -12] V` |
| `T_vec` | `[25, 125] degC` |
| `Vth_vec` | `[.4, 1.2, 1.4, 1.45] V` |
| `Vth_mat` | `[.4, .35; 1.2, 1.15; 1.4, 1.35; 1.45, 1.4] V` |
| `Ids_mat` | `[0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0; 0, .003, .0038, .0043, .0046, .0048, .0049; 0, .0055, .008, .009, .0095, .01, .0101; 0, .0115, .016, .018, .019, .0195, .02; 0, .0152, .0225, .0265, .028, .0295, .03] A` |
| `Ids_mat0` | `[0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0; 0, .003, .0038, .0043, .0046, .0048, .0049; 0, .0055, .008, .009, .0095, .01, .0101; 0, .0115, .016, .018, .019, .0195, .02; 0, .0152, .0225, .0265, .028, .0295, .03] A` |
| `Ids_mat_3D` | `zeros(6, 7, 2) A` |
| `Ids_mat_3D0` | `zeros(6, 7, 2) A` |
| `IV_table_symmetry` | `ee.enum.mosfet.symmetricNIV.no 1` |
| `RS` | `0.0001 Ohm` |
| `RD` | `0.01 Ohm` |
| `RB` | `0.001 Ohm` |
| `LeadRs` | `0 Ohm` |
| `LeadRd` | `0 Ohm` |
| `LeadRg` | `0 Ohm` |
| `LeadRb` | `0 Ohm` |
| `LS` | `0 nH` |
| `LD` | `0 nH` |
| `LG` | `0 nH` |
| `LB` | `0 nH` |
| `C_param` | `ee.enum.mosfet.capacitanceParam.fixedciss 1` |
| `C_GS` | `270 pF` |
| `C_GD` | `80 pF` |
| `C_GB` | `0 pF` |
| `C_DS` | `0 pF` |
| `C_iss` | `2 pF` |
| `C_rss` | `0.5 pF` |
| `C_oss` | `0 pF` |
| `C_iss_vec` | `[720, 700, 590, 470, 390, 310] pF` |
| `C_rss_vec` | `[450, 400, 300, 190, 95, 55] pF` |
| `C_oss_vec` | `[900, 810, 690, 420, 270, 170] pF` |
| `C_GS_vec` | `[270, 300, 290, 280, 295, 255] pF` |
| `C_GD_vec` | `[450, 400, 300, 190, 95, 55] pF` |
| `C_GB_vec` | `[270, 300, 290, 280, 295, 255] pF` |
| `C_Vgs_vec` | `0 V` |
| `C_DS_vec` | `[450, 410, 390, 230, 175, 115] pF` |
| `C_Vds_vec` | `[.1, .3, 1, 3, 10, 30] V` |
| `V_GS_for_cap_data` | `0 V` |
| `charge_linearity_param` | `ee.enum.mosfet.cgdLinearity.constant 1` |
| `C_OX` | `200 pF` |
| `V_C_OX` | `-0.5 V` |
| `charge_linearity_param_vgb` | `ee.enum.mosfet.cgbLinearity.instantly 1` |
| `charge_linearity_param_with_vgb` | `ee.enum.mosfet.cgbLinearityWithSeparateCgb.instantly 1` |
| `Di_param` | `ee.enum.mosfet.diodeParam.no 1` |
| `IsDiode` | `1e-12 A` |
| `Vbi` | `0.6 V` |
| `n` | `1 1` |
| `Cj0Diode` | `0 pF` |
| `TT` | `50e-9 s` |
| `Tmeas_dio` | `25 degC` |
| `TableTypeNoT` | `ee.enum.mosfet.tableType.IfMat 1` |
| `TableType` | `ee.enum.diode.tableType.IfMat 1` |
| `IfVec` | `[.07, .12, .19, 1.75, 4.24, 7.32, 11.2] A` |
| `IfMat` | `[.07, .12, .19, 1.75, 4.24, 7.32, 11.2; .16, .3, .72, 2.14, 4.02, 6.35, 9.12] A` |
| `VfVecV` | `[.9, 1.15, 1.25, 1.5, 1.75, 2.17, 2.6, 2.85] V` |
| `VfMatV` | `[.9, 1.15, 1.25, 1.5, 1.75, 2.17, 2.6, 2.85; .58, .68, .75, 1.1, 1.38, 1.77, 2.27, 2.7] V` |
| `TjVec` | `[25, 125] degC` |
| `VfVec` | `[.5, .7, .9, 1.3, 1.7, 2.1, 2.5] V` |
| `IfVecV` | `[.1, .2, .5, 1, 2, 4, 7, 10] A` |
| `diode_Goff` | `1e-12 1/Ohm` |
| `prmDatasheet` | `ee.enum.temperatureParameterization.none 1` |
| `prmEquCoeff` | `ee.enum.temperatureParameterization.none 1` |
| `dVth_dT` | `-6 mV/K` |
| `dVth0_dT` | `-6 mV/K` |
| `Rds_T2` | `0.037 Ohm` |
| `BEXDatasheet` | `-1.5 1` |
| `BEXEquCoeff` | `-1.5 1` |
| `etaisDatasheet` | `3 1` |
| `etaisEquCoeff` | `3 1` |
| `Tmeas2` | `125 degC` |
| `etaisTabulated` | `3 1` |
| `TdeviceDatasheet` | `25 degC` |
| `TdeviceEquCoeff` | `25 degC` |
| `TdeviceTabulated` | `25 degC` |
| `i_g` | `0 A` |
| `i_d` | `0 A` |
| `i_b` | `0 A` |
| `voltage_gs` | `0 V` |
| `voltage_ds` | `0 V` |
| `voltage_bs` | `0 V` |
| `v_Cgs_priority` | `High` |
| `v_Cgs` | `0 V` |
| `v_Cds_priority` | `High` |
| `v_Cds` | `0 V` |
| `v_Cbs_priority` | `High` |
| `v_Cbs` | `0 V` |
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
| `betaref` | `18 A/V^2` |
| `Vfbref` | `-1.1 V` |
| `gamma` | `3.5 V^(1/2)` |
| `phib2ref` | `1 V` |
| `thesatref` | `0.4 1/V` |
| `alpha` | `0 1` |
| `Vp` | `5e-2 V` |
| `thesrref` | `0 1/V` |
| `m` | `8 1` |
| `Tref` | `25 degC` |
| `Rsref` | `2e-3 Ohm` |
| `Rdref` | `0.17 Ohm` |
| `Rgref` | `8.4 Ohm` |
| `Rbref` | `2e-3 Ohm` |
| `Cox` | `1500 pF` |
| `Cgso` | `100 pF` |
| `Cgdo` | `14 pF` |
| `Isref` | `5.2e-13 A` |
| `Cj0` | `480 pF` |
| `Tprm` | `ee.enum.temperatureParameterization.none 1` |
| `etabet` | `1.3 1` |
| `Stvfb` | `5e-4 V/K` |
| `Stphib` | `-8.5e-4 V/K` |
| `etasat` | `1.04 1` |
| `etasr` | `0.65 1` |
| `etar` | `0.95 1` |
| `etais` | `3 1` |
| `Tsim` | `25 degC` |
| `Ig` | `0 A` |
| `Ids` | `0 A` |
| `Ib` | `0 A` |
| `V_gs` | `0 V` |
| `V_ds` | `0 V` |
| `V_bs` | `0 V` |
| `QGoverCox` | `0 V` |
| `QDoverCox` | `0 V` |
| `QBoverCox` | `0 V` |
| `T0` | `[25, 25] degC` |
| `T0_Cauer` | `[25, 25, 25] degC` |

#### 15. `MN2` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/N-Channel MOSFET`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.n_mosfet` |
| `ComponentPath` | `ee.semiconductors.n_mosfet` |
| `ComponentVariants` | `["ee.semiconductors.n_mosfet","ee.semiconductors.n_mosfet_thermal","ee.semiconductors.sp_nmos","ee.semiconductors.sp_nmos_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:n_mosfet_sscx:thresholdbased","physmod:ee:library:comments:semiconductors:n_mosfet_sscx:thresholdbasedWithThermal","physmod:ee:library:comments:semiconductors:n_mosfet_sscx:surfacepotentialbased","physmod:ee:library:comments:semiconductors:n_mosfet_sscx:surfacepotentialbasedWithThermal"]` |
| `SchemaVersion` | `1` |
| `paramTerminal` | `ee.enum.mosfet.numberOfTerminals.three 1` |
| `parameterization` | `ee.enum.mosfet.parameterization.datasheet 1` |
| `Beta` | `5.0 A/V^2` |
| `Rds` | `25 Ohm` |
| `Id` | `0.004 A` |
| `Vgs` | `3.3 V` |
| `Vth` | `0.8 V` |
| `Vth0` | `1.7 V` |
| `lam` | `0 1/V` |
| `gamma_vth` | `0.5 V^(1/2)` |
| `phib` | `0.5 V` |
| `Vth1` | `1.9071 V` |
| `Vbs1` | `-1 V` |
| `Vth2` | `2.066 V` |
| `Vbs2` | `-2 V` |
| `Tmeas` | `25 degC` |
| `Vgs_vec` | `[-1, -.5, 2, 3, 4, 5] V` |
| `Vds_vec` | `[0, 2, 4, 8, 12, 16, 20] V` |
| `Vbs_vec` | `[0, -4, -6, -12] V` |
| `T_vec` | `[25, 125] degC` |
| `Vth_vec` | `[.4, 1.2, 1.4, 1.45] V` |
| `Vth_mat` | `[.4, .35; 1.2, 1.15; 1.4, 1.35; 1.45, 1.4] V` |
| `Ids_mat` | `[0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0; 0, .003, .0038, .0043, .0046, .0048, .0049; 0, .0055, .008, .009, .0095, .01, .0101; 0, .0115, .016, .018, .019, .0195, .02; 0, .0152, .0225, .0265, .028, .0295, .03] A` |
| `Ids_mat0` | `[0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0; 0, .003, .0038, .0043, .0046, .0048, .0049; 0, .0055, .008, .009, .0095, .01, .0101; 0, .0115, .016, .018, .019, .0195, .02; 0, .0152, .0225, .0265, .028, .0295, .03] A` |
| `Ids_mat_3D` | `zeros(6, 7, 2) A` |
| `Ids_mat_3D0` | `zeros(6, 7, 2) A` |
| `IV_table_symmetry` | `ee.enum.mosfet.symmetricNIV.no 1` |
| `RS` | `0.0001 Ohm` |
| `RD` | `0.01 Ohm` |
| `RB` | `0.001 Ohm` |
| `LeadRs` | `0 Ohm` |
| `LeadRd` | `0 Ohm` |
| `LeadRg` | `0 Ohm` |
| `LeadRb` | `0 Ohm` |
| `LS` | `0 nH` |
| `LD` | `0 nH` |
| `LG` | `0 nH` |
| `LB` | `0 nH` |
| `C_param` | `ee.enum.mosfet.capacitanceParam.fixedciss 1` |
| `C_GS` | `270 pF` |
| `C_GD` | `80 pF` |
| `C_GB` | `0 pF` |
| `C_DS` | `0 pF` |
| `C_iss` | `2 pF` |
| `C_rss` | `0.5 pF` |
| `C_oss` | `0 pF` |
| `C_iss_vec` | `[720, 700, 590, 470, 390, 310] pF` |
| `C_rss_vec` | `[450, 400, 300, 190, 95, 55] pF` |
| `C_oss_vec` | `[900, 810, 690, 420, 270, 170] pF` |
| `C_GS_vec` | `[270, 300, 290, 280, 295, 255] pF` |
| `C_GD_vec` | `[450, 400, 300, 190, 95, 55] pF` |
| `C_GB_vec` | `[270, 300, 290, 280, 295, 255] pF` |
| `C_Vgs_vec` | `0 V` |
| `C_DS_vec` | `[450, 410, 390, 230, 175, 115] pF` |
| `C_Vds_vec` | `[.1, .3, 1, 3, 10, 30] V` |
| `V_GS_for_cap_data` | `0 V` |
| `charge_linearity_param` | `ee.enum.mosfet.cgdLinearity.constant 1` |
| `C_OX` | `200 pF` |
| `V_C_OX` | `-0.5 V` |
| `charge_linearity_param_vgb` | `ee.enum.mosfet.cgbLinearity.instantly 1` |
| `charge_linearity_param_with_vgb` | `ee.enum.mosfet.cgbLinearityWithSeparateCgb.instantly 1` |
| `Di_param` | `ee.enum.mosfet.diodeParam.no 1` |
| `IsDiode` | `1e-12 A` |
| `Vbi` | `0.6 V` |
| `n` | `1 1` |
| `Cj0Diode` | `0 pF` |
| `TT` | `50e-9 s` |
| `Tmeas_dio` | `25 degC` |
| `TableTypeNoT` | `ee.enum.mosfet.tableType.IfMat 1` |
| `TableType` | `ee.enum.diode.tableType.IfMat 1` |
| `IfVec` | `[.07, .12, .19, 1.75, 4.24, 7.32, 11.2] A` |
| `IfMat` | `[.07, .12, .19, 1.75, 4.24, 7.32, 11.2; .16, .3, .72, 2.14, 4.02, 6.35, 9.12] A` |
| `VfVecV` | `[.9, 1.15, 1.25, 1.5, 1.75, 2.17, 2.6, 2.85] V` |
| `VfMatV` | `[.9, 1.15, 1.25, 1.5, 1.75, 2.17, 2.6, 2.85; .58, .68, .75, 1.1, 1.38, 1.77, 2.27, 2.7] V` |
| `TjVec` | `[25, 125] degC` |
| `VfVec` | `[.5, .7, .9, 1.3, 1.7, 2.1, 2.5] V` |
| `IfVecV` | `[.1, .2, .5, 1, 2, 4, 7, 10] A` |
| `diode_Goff` | `1e-12 1/Ohm` |
| `prmDatasheet` | `ee.enum.temperatureParameterization.none 1` |
| `prmEquCoeff` | `ee.enum.temperatureParameterization.none 1` |
| `dVth_dT` | `-6 mV/K` |
| `dVth0_dT` | `-6 mV/K` |
| `Rds_T2` | `0.037 Ohm` |
| `BEXDatasheet` | `-1.5 1` |
| `BEXEquCoeff` | `-1.5 1` |
| `etaisDatasheet` | `3 1` |
| `etaisEquCoeff` | `3 1` |
| `Tmeas2` | `125 degC` |
| `etaisTabulated` | `3 1` |
| `TdeviceDatasheet` | `25 degC` |
| `TdeviceEquCoeff` | `25 degC` |
| `TdeviceTabulated` | `25 degC` |
| `i_g` | `0 A` |
| `i_d` | `0 A` |
| `i_b` | `0 A` |
| `voltage_gs` | `0 V` |
| `voltage_ds` | `0 V` |
| `voltage_bs` | `0 V` |
| `v_Cgs_priority` | `High` |
| `v_Cgs` | `0 V` |
| `v_Cds_priority` | `High` |
| `v_Cds` | `0 V` |
| `v_Cbs_priority` | `High` |
| `v_Cbs` | `0 V` |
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
| `betaref` | `18 A/V^2` |
| `Vfbref` | `-1.1 V` |
| `gamma` | `3.5 V^(1/2)` |
| `phib2ref` | `1 V` |
| `thesatref` | `0.4 1/V` |
| `alpha` | `0 1` |
| `Vp` | `5e-2 V` |
| `thesrref` | `0 1/V` |
| `m` | `8 1` |
| `Tref` | `25 degC` |
| `Rsref` | `2e-3 Ohm` |
| `Rdref` | `0.17 Ohm` |
| `Rgref` | `8.4 Ohm` |
| `Rbref` | `2e-3 Ohm` |
| `Cox` | `1500 pF` |
| `Cgso` | `100 pF` |
| `Cgdo` | `14 pF` |
| `Isref` | `5.2e-13 A` |
| `Cj0` | `480 pF` |
| `Tprm` | `ee.enum.temperatureParameterization.none 1` |
| `etabet` | `1.3 1` |
| `Stvfb` | `5e-4 V/K` |
| `Stphib` | `-8.5e-4 V/K` |
| `etasat` | `1.04 1` |
| `etasr` | `0.65 1` |
| `etar` | `0.95 1` |
| `etais` | `3 1` |
| `Tsim` | `25 degC` |
| `Ig` | `0 A` |
| `Ids` | `0 A` |
| `Ib` | `0 A` |
| `V_gs` | `0 V` |
| `V_ds` | `0 V` |
| `V_bs` | `0 V` |
| `QGoverCox` | `0 V` |
| `QDoverCox` | `0 V` |
| `QBoverCox` | `0 V` |
| `T0` | `[25, 25] degC` |
| `T0_Cauer` | `[25, 25, 25] degC` |

#### 16. `MN3` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/N-Channel MOSFET`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.n_mosfet` |
| `ComponentPath` | `ee.semiconductors.n_mosfet` |
| `ComponentVariants` | `["ee.semiconductors.n_mosfet","ee.semiconductors.n_mosfet_thermal","ee.semiconductors.sp_nmos","ee.semiconductors.sp_nmos_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:n_mosfet_sscx:thresholdbased","physmod:ee:library:comments:semiconductors:n_mosfet_sscx:thresholdbasedWithThermal","physmod:ee:library:comments:semiconductors:n_mosfet_sscx:surfacepotentialbased","physmod:ee:library:comments:semiconductors:n_mosfet_sscx:surfacepotentialbasedWithThermal"]` |
| `SchemaVersion` | `1` |
| `paramTerminal` | `ee.enum.mosfet.numberOfTerminals.three 1` |
| `parameterization` | `ee.enum.mosfet.parameterization.datasheet 1` |
| `Beta` | `5.0 A/V^2` |
| `Rds` | `25 Ohm` |
| `Id` | `0.004 A` |
| `Vgs` | `3.3 V` |
| `Vth` | `0.8 V` |
| `Vth0` | `1.7 V` |
| `lam` | `0 1/V` |
| `gamma_vth` | `0.5 V^(1/2)` |
| `phib` | `0.5 V` |
| `Vth1` | `1.9071 V` |
| `Vbs1` | `-1 V` |
| `Vth2` | `2.066 V` |
| `Vbs2` | `-2 V` |
| `Tmeas` | `25 degC` |
| `Vgs_vec` | `[-1, -.5, 2, 3, 4, 5] V` |
| `Vds_vec` | `[0, 2, 4, 8, 12, 16, 20] V` |
| `Vbs_vec` | `[0, -4, -6, -12] V` |
| `T_vec` | `[25, 125] degC` |
| `Vth_vec` | `[.4, 1.2, 1.4, 1.45] V` |
| `Vth_mat` | `[.4, .35; 1.2, 1.15; 1.4, 1.35; 1.45, 1.4] V` |
| `Ids_mat` | `[0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0; 0, .003, .0038, .0043, .0046, .0048, .0049; 0, .0055, .008, .009, .0095, .01, .0101; 0, .0115, .016, .018, .019, .0195, .02; 0, .0152, .0225, .0265, .028, .0295, .03] A` |
| `Ids_mat0` | `[0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0; 0, .003, .0038, .0043, .0046, .0048, .0049; 0, .0055, .008, .009, .0095, .01, .0101; 0, .0115, .016, .018, .019, .0195, .02; 0, .0152, .0225, .0265, .028, .0295, .03] A` |
| `Ids_mat_3D` | `zeros(6, 7, 2) A` |
| `Ids_mat_3D0` | `zeros(6, 7, 2) A` |
| `IV_table_symmetry` | `ee.enum.mosfet.symmetricNIV.no 1` |
| `RS` | `0.0001 Ohm` |
| `RD` | `0.01 Ohm` |
| `RB` | `0.001 Ohm` |
| `LeadRs` | `0 Ohm` |
| `LeadRd` | `0 Ohm` |
| `LeadRg` | `0 Ohm` |
| `LeadRb` | `0 Ohm` |
| `LS` | `0 nH` |
| `LD` | `0 nH` |
| `LG` | `0 nH` |
| `LB` | `0 nH` |
| `C_param` | `ee.enum.mosfet.capacitanceParam.fixedciss 1` |
| `C_GS` | `270 pF` |
| `C_GD` | `80 pF` |
| `C_GB` | `0 pF` |
| `C_DS` | `0 pF` |
| `C_iss` | `2 pF` |
| `C_rss` | `0.5 pF` |
| `C_oss` | `0 pF` |
| `C_iss_vec` | `[720, 700, 590, 470, 390, 310] pF` |
| `C_rss_vec` | `[450, 400, 300, 190, 95, 55] pF` |
| `C_oss_vec` | `[900, 810, 690, 420, 270, 170] pF` |
| `C_GS_vec` | `[270, 300, 290, 280, 295, 255] pF` |
| `C_GD_vec` | `[450, 400, 300, 190, 95, 55] pF` |
| `C_GB_vec` | `[270, 300, 290, 280, 295, 255] pF` |
| `C_Vgs_vec` | `0 V` |
| `C_DS_vec` | `[450, 410, 390, 230, 175, 115] pF` |
| `C_Vds_vec` | `[.1, .3, 1, 3, 10, 30] V` |
| `V_GS_for_cap_data` | `0 V` |
| `charge_linearity_param` | `ee.enum.mosfet.cgdLinearity.constant 1` |
| `C_OX` | `200 pF` |
| `V_C_OX` | `-0.5 V` |
| `charge_linearity_param_vgb` | `ee.enum.mosfet.cgbLinearity.instantly 1` |
| `charge_linearity_param_with_vgb` | `ee.enum.mosfet.cgbLinearityWithSeparateCgb.instantly 1` |
| `Di_param` | `ee.enum.mosfet.diodeParam.no 1` |
| `IsDiode` | `1e-12 A` |
| `Vbi` | `0.6 V` |
| `n` | `1 1` |
| `Cj0Diode` | `0 pF` |
| `TT` | `50e-9 s` |
| `Tmeas_dio` | `25 degC` |
| `TableTypeNoT` | `ee.enum.mosfet.tableType.IfMat 1` |
| `TableType` | `ee.enum.diode.tableType.IfMat 1` |
| `IfVec` | `[.07, .12, .19, 1.75, 4.24, 7.32, 11.2] A` |
| `IfMat` | `[.07, .12, .19, 1.75, 4.24, 7.32, 11.2; .16, .3, .72, 2.14, 4.02, 6.35, 9.12] A` |
| `VfVecV` | `[.9, 1.15, 1.25, 1.5, 1.75, 2.17, 2.6, 2.85] V` |
| `VfMatV` | `[.9, 1.15, 1.25, 1.5, 1.75, 2.17, 2.6, 2.85; .58, .68, .75, 1.1, 1.38, 1.77, 2.27, 2.7] V` |
| `TjVec` | `[25, 125] degC` |
| `VfVec` | `[.5, .7, .9, 1.3, 1.7, 2.1, 2.5] V` |
| `IfVecV` | `[.1, .2, .5, 1, 2, 4, 7, 10] A` |
| `diode_Goff` | `1e-12 1/Ohm` |
| `prmDatasheet` | `ee.enum.temperatureParameterization.none 1` |
| `prmEquCoeff` | `ee.enum.temperatureParameterization.none 1` |
| `dVth_dT` | `-6 mV/K` |
| `dVth0_dT` | `-6 mV/K` |
| `Rds_T2` | `0.037 Ohm` |
| `BEXDatasheet` | `-1.5 1` |
| `BEXEquCoeff` | `-1.5 1` |
| `etaisDatasheet` | `3 1` |
| `etaisEquCoeff` | `3 1` |
| `Tmeas2` | `125 degC` |
| `etaisTabulated` | `3 1` |
| `TdeviceDatasheet` | `25 degC` |
| `TdeviceEquCoeff` | `25 degC` |
| `TdeviceTabulated` | `25 degC` |
| `i_g` | `0 A` |
| `i_d` | `0 A` |
| `i_b` | `0 A` |
| `voltage_gs` | `0 V` |
| `voltage_ds` | `0 V` |
| `voltage_bs` | `0 V` |
| `v_Cgs_priority` | `High` |
| `v_Cgs` | `0 V` |
| `v_Cds_priority` | `High` |
| `v_Cds` | `0 V` |
| `v_Cbs_priority` | `High` |
| `v_Cbs` | `0 V` |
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
| `betaref` | `18 A/V^2` |
| `Vfbref` | `-1.1 V` |
| `gamma` | `3.5 V^(1/2)` |
| `phib2ref` | `1 V` |
| `thesatref` | `0.4 1/V` |
| `alpha` | `0 1` |
| `Vp` | `5e-2 V` |
| `thesrref` | `0 1/V` |
| `m` | `8 1` |
| `Tref` | `25 degC` |
| `Rsref` | `2e-3 Ohm` |
| `Rdref` | `0.17 Ohm` |
| `Rgref` | `8.4 Ohm` |
| `Rbref` | `2e-3 Ohm` |
| `Cox` | `1500 pF` |
| `Cgso` | `100 pF` |
| `Cgdo` | `14 pF` |
| `Isref` | `5.2e-13 A` |
| `Cj0` | `480 pF` |
| `Tprm` | `ee.enum.temperatureParameterization.none 1` |
| `etabet` | `1.3 1` |
| `Stvfb` | `5e-4 V/K` |
| `Stphib` | `-8.5e-4 V/K` |
| `etasat` | `1.04 1` |
| `etasr` | `0.65 1` |
| `etar` | `0.95 1` |
| `etais` | `3 1` |
| `Tsim` | `25 degC` |
| `Ig` | `0 A` |
| `Ids` | `0 A` |
| `Ib` | `0 A` |
| `V_gs` | `0 V` |
| `V_ds` | `0 V` |
| `V_bs` | `0 V` |
| `QGoverCox` | `0 V` |
| `QDoverCox` | `0 V` |
| `QBoverCox` | `0 V` |
| `T0` | `[25, 25] degC` |
| `T0_Cauer` | `[25, 25, 25] degC` |

#### 17. `MN4` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/N-Channel MOSFET`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.n_mosfet` |
| `ComponentPath` | `ee.semiconductors.n_mosfet` |
| `ComponentVariants` | `["ee.semiconductors.n_mosfet","ee.semiconductors.n_mosfet_thermal","ee.semiconductors.sp_nmos","ee.semiconductors.sp_nmos_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:n_mosfet_sscx:thresholdbased","physmod:ee:library:comments:semiconductors:n_mosfet_sscx:thresholdbasedWithThermal","physmod:ee:library:comments:semiconductors:n_mosfet_sscx:surfacepotentialbased","physmod:ee:library:comments:semiconductors:n_mosfet_sscx:surfacepotentialbasedWithThermal"]` |
| `SchemaVersion` | `1` |
| `paramTerminal` | `ee.enum.mosfet.numberOfTerminals.three 1` |
| `parameterization` | `ee.enum.mosfet.parameterization.datasheet 1` |
| `Beta` | `5.0 A/V^2` |
| `Rds` | `25 Ohm` |
| `Id` | `0.004 A` |
| `Vgs` | `3.3 V` |
| `Vth` | `0.8 V` |
| `Vth0` | `1.7 V` |
| `lam` | `0 1/V` |
| `gamma_vth` | `0.5 V^(1/2)` |
| `phib` | `0.5 V` |
| `Vth1` | `1.9071 V` |
| `Vbs1` | `-1 V` |
| `Vth2` | `2.066 V` |
| `Vbs2` | `-2 V` |
| `Tmeas` | `25 degC` |
| `Vgs_vec` | `[-1, -.5, 2, 3, 4, 5] V` |
| `Vds_vec` | `[0, 2, 4, 8, 12, 16, 20] V` |
| `Vbs_vec` | `[0, -4, -6, -12] V` |
| `T_vec` | `[25, 125] degC` |
| `Vth_vec` | `[.4, 1.2, 1.4, 1.45] V` |
| `Vth_mat` | `[.4, .35; 1.2, 1.15; 1.4, 1.35; 1.45, 1.4] V` |
| `Ids_mat` | `[0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0; 0, .003, .0038, .0043, .0046, .0048, .0049; 0, .0055, .008, .009, .0095, .01, .0101; 0, .0115, .016, .018, .019, .0195, .02; 0, .0152, .0225, .0265, .028, .0295, .03] A` |
| `Ids_mat0` | `[0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0; 0, .003, .0038, .0043, .0046, .0048, .0049; 0, .0055, .008, .009, .0095, .01, .0101; 0, .0115, .016, .018, .019, .0195, .02; 0, .0152, .0225, .0265, .028, .0295, .03] A` |
| `Ids_mat_3D` | `zeros(6, 7, 2) A` |
| `Ids_mat_3D0` | `zeros(6, 7, 2) A` |
| `IV_table_symmetry` | `ee.enum.mosfet.symmetricNIV.no 1` |
| `RS` | `0.0001 Ohm` |
| `RD` | `0.01 Ohm` |
| `RB` | `0.001 Ohm` |
| `LeadRs` | `0 Ohm` |
| `LeadRd` | `0 Ohm` |
| `LeadRg` | `0 Ohm` |
| `LeadRb` | `0 Ohm` |
| `LS` | `0 nH` |
| `LD` | `0 nH` |
| `LG` | `0 nH` |
| `LB` | `0 nH` |
| `C_param` | `ee.enum.mosfet.capacitanceParam.fixedciss 1` |
| `C_GS` | `270 pF` |
| `C_GD` | `80 pF` |
| `C_GB` | `0 pF` |
| `C_DS` | `0 pF` |
| `C_iss` | `2 pF` |
| `C_rss` | `0.5 pF` |
| `C_oss` | `0 pF` |
| `C_iss_vec` | `[720, 700, 590, 470, 390, 310] pF` |
| `C_rss_vec` | `[450, 400, 300, 190, 95, 55] pF` |
| `C_oss_vec` | `[900, 810, 690, 420, 270, 170] pF` |
| `C_GS_vec` | `[270, 300, 290, 280, 295, 255] pF` |
| `C_GD_vec` | `[450, 400, 300, 190, 95, 55] pF` |
| `C_GB_vec` | `[270, 300, 290, 280, 295, 255] pF` |
| `C_Vgs_vec` | `0 V` |
| `C_DS_vec` | `[450, 410, 390, 230, 175, 115] pF` |
| `C_Vds_vec` | `[.1, .3, 1, 3, 10, 30] V` |
| `V_GS_for_cap_data` | `0 V` |
| `charge_linearity_param` | `ee.enum.mosfet.cgdLinearity.constant 1` |
| `C_OX` | `200 pF` |
| `V_C_OX` | `-0.5 V` |
| `charge_linearity_param_vgb` | `ee.enum.mosfet.cgbLinearity.instantly 1` |
| `charge_linearity_param_with_vgb` | `ee.enum.mosfet.cgbLinearityWithSeparateCgb.instantly 1` |
| `Di_param` | `ee.enum.mosfet.diodeParam.no 1` |
| `IsDiode` | `1e-12 A` |
| `Vbi` | `0.6 V` |
| `n` | `1 1` |
| `Cj0Diode` | `0 pF` |
| `TT` | `50e-9 s` |
| `Tmeas_dio` | `25 degC` |
| `TableTypeNoT` | `ee.enum.mosfet.tableType.IfMat 1` |
| `TableType` | `ee.enum.diode.tableType.IfMat 1` |
| `IfVec` | `[.07, .12, .19, 1.75, 4.24, 7.32, 11.2] A` |
| `IfMat` | `[.07, .12, .19, 1.75, 4.24, 7.32, 11.2; .16, .3, .72, 2.14, 4.02, 6.35, 9.12] A` |
| `VfVecV` | `[.9, 1.15, 1.25, 1.5, 1.75, 2.17, 2.6, 2.85] V` |
| `VfMatV` | `[.9, 1.15, 1.25, 1.5, 1.75, 2.17, 2.6, 2.85; .58, .68, .75, 1.1, 1.38, 1.77, 2.27, 2.7] V` |
| `TjVec` | `[25, 125] degC` |
| `VfVec` | `[.5, .7, .9, 1.3, 1.7, 2.1, 2.5] V` |
| `IfVecV` | `[.1, .2, .5, 1, 2, 4, 7, 10] A` |
| `diode_Goff` | `1e-12 1/Ohm` |
| `prmDatasheet` | `ee.enum.temperatureParameterization.none 1` |
| `prmEquCoeff` | `ee.enum.temperatureParameterization.none 1` |
| `dVth_dT` | `-6 mV/K` |
| `dVth0_dT` | `-6 mV/K` |
| `Rds_T2` | `0.037 Ohm` |
| `BEXDatasheet` | `-1.5 1` |
| `BEXEquCoeff` | `-1.5 1` |
| `etaisDatasheet` | `3 1` |
| `etaisEquCoeff` | `3 1` |
| `Tmeas2` | `125 degC` |
| `etaisTabulated` | `3 1` |
| `TdeviceDatasheet` | `25 degC` |
| `TdeviceEquCoeff` | `25 degC` |
| `TdeviceTabulated` | `25 degC` |
| `i_g` | `0 A` |
| `i_d` | `0 A` |
| `i_b` | `0 A` |
| `voltage_gs` | `0 V` |
| `voltage_ds` | `0 V` |
| `voltage_bs` | `0 V` |
| `v_Cgs_priority` | `High` |
| `v_Cgs` | `0 V` |
| `v_Cds_priority` | `High` |
| `v_Cds` | `0 V` |
| `v_Cbs_priority` | `High` |
| `v_Cbs` | `0 V` |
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
| `betaref` | `18 A/V^2` |
| `Vfbref` | `-1.1 V` |
| `gamma` | `3.5 V^(1/2)` |
| `phib2ref` | `1 V` |
| `thesatref` | `0.4 1/V` |
| `alpha` | `0 1` |
| `Vp` | `5e-2 V` |
| `thesrref` | `0 1/V` |
| `m` | `8 1` |
| `Tref` | `25 degC` |
| `Rsref` | `2e-3 Ohm` |
| `Rdref` | `0.17 Ohm` |
| `Rgref` | `8.4 Ohm` |
| `Rbref` | `2e-3 Ohm` |
| `Cox` | `1500 pF` |
| `Cgso` | `100 pF` |
| `Cgdo` | `14 pF` |
| `Isref` | `5.2e-13 A` |
| `Cj0` | `480 pF` |
| `Tprm` | `ee.enum.temperatureParameterization.none 1` |
| `etabet` | `1.3 1` |
| `Stvfb` | `5e-4 V/K` |
| `Stphib` | `-8.5e-4 V/K` |
| `etasat` | `1.04 1` |
| `etasr` | `0.65 1` |
| `etar` | `0.95 1` |
| `etais` | `3 1` |
| `Tsim` | `25 degC` |
| `Ig` | `0 A` |
| `Ids` | `0 A` |
| `Ib` | `0 A` |
| `V_gs` | `0 V` |
| `V_ds` | `0 V` |
| `V_bs` | `0 V` |
| `QGoverCox` | `0 V` |
| `QDoverCox` | `0 V` |
| `QBoverCox` | `0 V` |
| `T0` | `[25, 25] degC` |
| `T0_Cauer` | `[25, 25, 25] degC` |

#### 18. `MP1` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/P-Channel MOSFET`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.p_mosfet` |
| `ComponentPath` | `ee.semiconductors.p_mosfet` |
| `ComponentVariants` | `["ee.semiconductors.p_mosfet","ee.semiconductors.p_mosfet_thermal","ee.semiconductors.sp_pmos","ee.semiconductors.sp_pmos_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:p_mosfet_sscx:thresholdbased","physmod:ee:library:comments:semiconductors:p_mosfet_sscx:thresholdbasedWithThermal","physmod:ee:library:comments:semiconductors:p_mosfet_sscx:surfacepotentialbased","physmod:ee:library:comments:semiconductors:p_mosfet_sscx:surfacepotentialbasedWithThermal"]` |
| `SchemaVersion` | `1` |
| `paramTerminal` | `ee.enum.mosfet.numberOfTerminals.three 1` |
| `parameterization` | `ee.enum.mosfet.parameterization.datasheet 1` |
| `Beta` | `2.0 A/V^2` |
| `Rds` | `25 Ohm` |
| `Id` | `-0.004 A` |
| `Vgs` | `-3.3 V` |
| `Vth` | `-0.8 V` |
| `Vth0` | `-1.4 V` |
| `lam` | `0 1/V` |
| `gamma_vth` | `0.5 V^(1/2)` |
| `phib` | `0.5 V` |
| `Vth1` | `-1.6071 V` |
| `Vbs1` | `1 V` |
| `Vth2` | `-1.7660 V` |
| `Vbs2` | `2 V` |
| `Tmeas` | `25 degC` |
| `Vsg_vec` | `[-1, -.5, 2, 3, 4, 5] V` |
| `Vsd_vec` | `[0, 2, 4, 8, 12, 16, 20] V` |
| `Vsb_vec` | `[0, -4, -6, -12] V` |
| `T_vec` | `[25, 125] degC` |
| `Vth_vec` | `[-.4, -1.2, -1.4, -1.45] V` |
| `Vth_mat` | `[-.4, -.35; -1.2, -1.15; -1.4, -1.35; -1.45, -1.4] V` |
| `Isd_mat` | `[0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0; 0, .003, .0038, .0043, .0046, .0048, .0049; 0, .0055, .008, .009, .0095, .01, .0101; 0, .0115, .016, .018, .019, .0195, .02; 0, .0152, .0225, .0265, .028, .0295, .03] A` |
| `Isd_mat0` | `[0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0; 0, .003, .0038, .0043, .0046, .0048, .0049; 0, .0055, .008, .009, .0095, .01, .0101; 0, .0115, .016, .018, .019, .0195, .02; 0, .0152, .0225, .0265, .028, .0295, .03] A` |
| `Isd_mat_3D` | `zeros(6, 7, 2) A` |
| `Isd_mat_3D0` | `zeros(6, 7, 2) A` |
| `IV_table_symmetry` | `ee.enum.mosfet.symmetricPIV.no 1` |
| `RS` | `0.0001 Ohm` |
| `RD` | `0.01 Ohm` |
| `RB` | `0.001 Ohm` |
| `LeadRs` | `0 Ohm` |
| `LeadRd` | `0 Ohm` |
| `LeadRg` | `0 Ohm` |
| `LeadRb` | `0 Ohm` |
| `LS` | `0 nH` |
| `LD` | `0 nH` |
| `LG` | `0 nH` |
| `LB` | `0 nH` |
| `C_param` | `ee.enum.mosfet.capacitanceParam.fixedciss 1` |
| `C_GS` | `158 pF` |
| `C_GD` | `24 pF` |
| `C_GB` | `0 pF` |
| `C_DS` | `0 pF` |
| `C_iss` | `2 pF` |
| `C_rss` | `0.5 pF` |
| `C_oss` | `0 pF` |
| `C_iss_vec` | `[225, 210, 200, 185, 175, 170] pF` |
| `C_rss_vec` | `[75, 60, 50, 35, 25, 20] pF` |
| `C_oss_vec` | `[180, 160, 125, 80, 60, 45] pF` |
| `C_GS_vec` | `[150, 150, 150, 150, 150, 150] pF` |
| `C_GD_vec` | `[75, 60, 50, 35, 25, 20] pF` |
| `C_GB_vec` | `[450, 400, 300, 190, 95, 55] pF` |
| `C_Vsg_vec` | `0 V` |
| `C_DS_vec` | `[105, 100, 75, 45, 35, 25] pF` |
| `C_Vsd_vec` | `[.1, .3, 1, 3, 10, 30] V` |
| `V_GS_for_cap_data` | `0 V` |
| `charge_linearity_param` | `ee.enum.mosfet.cgdLinearity.constant 1` |
| `C_OX` | `200 pF` |
| `V_C_OX` | `0.5 V` |
| `charge_linearity_param_vgb` | `ee.enum.mosfet.cgbLinearity.instantly 1` |
| `charge_linearity_param_with_vgb` | `ee.enum.mosfet.cgbLinearityWithSeparateCgb.instantly 1` |
| `Di_param` | `ee.enum.mosfet.diodeParam.no 1` |
| `IsDiode` | `1e-12 A` |
| `Vbi` | `0.6 V` |
| `n` | `1 1` |
| `Cj0Diode` | `0 pF` |
| `TT` | `50e-9 s` |
| `Tmeas_dio` | `25 degC` |
| `TableTypeNoT` | `ee.enum.mosfet.tableType.IfMat 1` |
| `TableType` | `ee.enum.diode.tableType.IfMat 1` |
| `IfVec` | `[.07, .12, .19, 1.75, 4.24, 7.32, 11.2] A` |
| `IfMat` | `[.07, .12, .19, 1.75, 4.24, 7.32, 11.2; .16, .3, .72, 2.14, 4.02, 6.35, 9.12] A` |
| `VfVecV` | `[.9, 1.15, 1.25, 1.5, 1.75, 2.17, 2.6, 2.85] V` |
| `VfMatV` | `[.9, 1.15, 1.25, 1.5, 1.75, 2.17, 2.6, 2.85; .58, .68, .75, 1.1, 1.38, 1.77, 2.27, 2.7] V` |
| `TjVec` | `[25, 125] degC` |
| `VfVec` | `[.5, .7, .9, 1.3, 1.7, 2.1, 2.5] V` |
| `IfVecV` | `[.1, .2, .5, 1, 2, 4, 7, 10] A` |
| `diode_Goff` | `1e-12 1/Ohm` |
| `prmDatasheet` | `ee.enum.temperatureParameterization.none 1` |
| `prmEquCoeff` | `ee.enum.temperatureParameterization.none 1` |
| `dVth_dT` | `2 mV/K` |
| `dVth0_dT` | `2 mV/K` |
| `Rds_T2` | `0.25 Ohm` |
| `BEXDatasheet` | `-1.5 1` |
| `BEXEquCoeff` | `-1.5 1` |
| `etaisDatasheet` | `3 1` |
| `etaisEquCoeff` | `3 1` |
| `Tmeas2` | `125 degC` |
| `etaisTabulated` | `3 1` |
| `TdeviceDatasheet` | `25 degC` |
| `TdeviceEquCoeff` | `25 degC` |
| `TdeviceTabulated` | `25 degC` |
| `i_g` | `0 A` |
| `i_d` | `0 A` |
| `i_b` | `0 A` |
| `voltage_gs` | `0 V` |
| `voltage_ds` | `0 V` |
| `voltage_bs` | `0 V` |
| `v_Cgs_priority` | `High` |
| `v_Cgs` | `0 V` |
| `v_Cds_priority` | `High` |
| `v_Cds` | `0 V` |
| `v_Cbs_priority` | `High` |
| `v_Cbs` | `0 V` |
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
| `betaref` | `18 A/V^2` |
| `Vfbref` | `-1.1 V` |
| `gamma` | `3.5 V^(1/2)` |
| `phib2ref` | `1 V` |
| `thesatref` | `0.4 1/V` |
| `alpha` | `0 1` |
| `Vp` | `5e-2 V` |
| `thesrref` | `0 1/V` |
| `m` | `8 1` |
| `Tref` | `25 degC` |
| `Rsref` | `2e-3 Ohm` |
| `Rdref` | `0.17 Ohm` |
| `Rgref` | `8.4 Ohm` |
| `Rbref` | `2e-3 Ohm` |
| `Cox` | `1500 pF` |
| `Cgso` | `100 pF` |
| `Cgdo` | `14 pF` |
| `Isref` | `5.2e-13 A` |
| `Cj0` | `480 pF` |
| `Tprm` | `ee.enum.temperatureParameterization.none 1` |
| `etabet` | `1.3 1` |
| `Stvfb` | `5e-4 V/K` |
| `Stphib` | `-8.5e-4 V/K` |
| `etasat` | `1.04 1` |
| `etasr` | `0.65 1` |
| `etar` | `0.95 1` |
| `etais` | `3 1` |
| `Tsim` | `25 degC` |
| `Ig` | `0 A` |
| `Ids` | `0 A` |
| `Ib` | `0 A` |
| `V_gs` | `0 V` |
| `V_ds` | `0 V` |
| `V_bs` | `0 V` |
| `QGoverCox` | `0 V` |
| `QDoverCox` | `0 V` |
| `QBoverCox` | `0 V` |
| `T0` | `[25, 25] degC` |
| `T0_Cauer` | `[25, 25, 25] degC` |

#### 19. `MP2` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/P-Channel MOSFET`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.p_mosfet` |
| `ComponentPath` | `ee.semiconductors.p_mosfet` |
| `ComponentVariants` | `["ee.semiconductors.p_mosfet","ee.semiconductors.p_mosfet_thermal","ee.semiconductors.sp_pmos","ee.semiconductors.sp_pmos_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:p_mosfet_sscx:thresholdbased","physmod:ee:library:comments:semiconductors:p_mosfet_sscx:thresholdbasedWithThermal","physmod:ee:library:comments:semiconductors:p_mosfet_sscx:surfacepotentialbased","physmod:ee:library:comments:semiconductors:p_mosfet_sscx:surfacepotentialbasedWithThermal"]` |
| `SchemaVersion` | `1` |
| `paramTerminal` | `ee.enum.mosfet.numberOfTerminals.three 1` |
| `parameterization` | `ee.enum.mosfet.parameterization.datasheet 1` |
| `Beta` | `2.0 A/V^2` |
| `Rds` | `25 Ohm` |
| `Id` | `-0.004 A` |
| `Vgs` | `-3.3 V` |
| `Vth` | `-0.8 V` |
| `Vth0` | `-1.4 V` |
| `lam` | `0 1/V` |
| `gamma_vth` | `0.5 V^(1/2)` |
| `phib` | `0.5 V` |
| `Vth1` | `-1.6071 V` |
| `Vbs1` | `1 V` |
| `Vth2` | `-1.7660 V` |
| `Vbs2` | `2 V` |
| `Tmeas` | `25 degC` |
| `Vsg_vec` | `[-1, -.5, 2, 3, 4, 5] V` |
| `Vsd_vec` | `[0, 2, 4, 8, 12, 16, 20] V` |
| `Vsb_vec` | `[0, -4, -6, -12] V` |
| `T_vec` | `[25, 125] degC` |
| `Vth_vec` | `[-.4, -1.2, -1.4, -1.45] V` |
| `Vth_mat` | `[-.4, -.35; -1.2, -1.15; -1.4, -1.35; -1.45, -1.4] V` |
| `Isd_mat` | `[0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0; 0, .003, .0038, .0043, .0046, .0048, .0049; 0, .0055, .008, .009, .0095, .01, .0101; 0, .0115, .016, .018, .019, .0195, .02; 0, .0152, .0225, .0265, .028, .0295, .03] A` |
| `Isd_mat0` | `[0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0; 0, .003, .0038, .0043, .0046, .0048, .0049; 0, .0055, .008, .009, .0095, .01, .0101; 0, .0115, .016, .018, .019, .0195, .02; 0, .0152, .0225, .0265, .028, .0295, .03] A` |
| `Isd_mat_3D` | `zeros(6, 7, 2) A` |
| `Isd_mat_3D0` | `zeros(6, 7, 2) A` |
| `IV_table_symmetry` | `ee.enum.mosfet.symmetricPIV.no 1` |
| `RS` | `0.0001 Ohm` |
| `RD` | `0.01 Ohm` |
| `RB` | `0.001 Ohm` |
| `LeadRs` | `0 Ohm` |
| `LeadRd` | `0 Ohm` |
| `LeadRg` | `0 Ohm` |
| `LeadRb` | `0 Ohm` |
| `LS` | `0 nH` |
| `LD` | `0 nH` |
| `LG` | `0 nH` |
| `LB` | `0 nH` |
| `C_param` | `ee.enum.mosfet.capacitanceParam.fixedciss 1` |
| `C_GS` | `158 pF` |
| `C_GD` | `24 pF` |
| `C_GB` | `0 pF` |
| `C_DS` | `0 pF` |
| `C_iss` | `2 pF` |
| `C_rss` | `0.5 pF` |
| `C_oss` | `0 pF` |
| `C_iss_vec` | `[225, 210, 200, 185, 175, 170] pF` |
| `C_rss_vec` | `[75, 60, 50, 35, 25, 20] pF` |
| `C_oss_vec` | `[180, 160, 125, 80, 60, 45] pF` |
| `C_GS_vec` | `[150, 150, 150, 150, 150, 150] pF` |
| `C_GD_vec` | `[75, 60, 50, 35, 25, 20] pF` |
| `C_GB_vec` | `[450, 400, 300, 190, 95, 55] pF` |
| `C_Vsg_vec` | `0 V` |
| `C_DS_vec` | `[105, 100, 75, 45, 35, 25] pF` |
| `C_Vsd_vec` | `[.1, .3, 1, 3, 10, 30] V` |
| `V_GS_for_cap_data` | `0 V` |
| `charge_linearity_param` | `ee.enum.mosfet.cgdLinearity.constant 1` |
| `C_OX` | `200 pF` |
| `V_C_OX` | `0.5 V` |
| `charge_linearity_param_vgb` | `ee.enum.mosfet.cgbLinearity.instantly 1` |
| `charge_linearity_param_with_vgb` | `ee.enum.mosfet.cgbLinearityWithSeparateCgb.instantly 1` |
| `Di_param` | `ee.enum.mosfet.diodeParam.no 1` |
| `IsDiode` | `1e-12 A` |
| `Vbi` | `0.6 V` |
| `n` | `1 1` |
| `Cj0Diode` | `0 pF` |
| `TT` | `50e-9 s` |
| `Tmeas_dio` | `25 degC` |
| `TableTypeNoT` | `ee.enum.mosfet.tableType.IfMat 1` |
| `TableType` | `ee.enum.diode.tableType.IfMat 1` |
| `IfVec` | `[.07, .12, .19, 1.75, 4.24, 7.32, 11.2] A` |
| `IfMat` | `[.07, .12, .19, 1.75, 4.24, 7.32, 11.2; .16, .3, .72, 2.14, 4.02, 6.35, 9.12] A` |
| `VfVecV` | `[.9, 1.15, 1.25, 1.5, 1.75, 2.17, 2.6, 2.85] V` |
| `VfMatV` | `[.9, 1.15, 1.25, 1.5, 1.75, 2.17, 2.6, 2.85; .58, .68, .75, 1.1, 1.38, 1.77, 2.27, 2.7] V` |
| `TjVec` | `[25, 125] degC` |
| `VfVec` | `[.5, .7, .9, 1.3, 1.7, 2.1, 2.5] V` |
| `IfVecV` | `[.1, .2, .5, 1, 2, 4, 7, 10] A` |
| `diode_Goff` | `1e-12 1/Ohm` |
| `prmDatasheet` | `ee.enum.temperatureParameterization.none 1` |
| `prmEquCoeff` | `ee.enum.temperatureParameterization.none 1` |
| `dVth_dT` | `2 mV/K` |
| `dVth0_dT` | `2 mV/K` |
| `Rds_T2` | `0.25 Ohm` |
| `BEXDatasheet` | `-1.5 1` |
| `BEXEquCoeff` | `-1.5 1` |
| `etaisDatasheet` | `3 1` |
| `etaisEquCoeff` | `3 1` |
| `Tmeas2` | `125 degC` |
| `etaisTabulated` | `3 1` |
| `TdeviceDatasheet` | `25 degC` |
| `TdeviceEquCoeff` | `25 degC` |
| `TdeviceTabulated` | `25 degC` |
| `i_g` | `0 A` |
| `i_d` | `0 A` |
| `i_b` | `0 A` |
| `voltage_gs` | `0 V` |
| `voltage_ds` | `0 V` |
| `voltage_bs` | `0 V` |
| `v_Cgs_priority` | `High` |
| `v_Cgs` | `0 V` |
| `v_Cds_priority` | `High` |
| `v_Cds` | `0 V` |
| `v_Cbs_priority` | `High` |
| `v_Cbs` | `0 V` |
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
| `betaref` | `18 A/V^2` |
| `Vfbref` | `-1.1 V` |
| `gamma` | `3.5 V^(1/2)` |
| `phib2ref` | `1 V` |
| `thesatref` | `0.4 1/V` |
| `alpha` | `0 1` |
| `Vp` | `5e-2 V` |
| `thesrref` | `0 1/V` |
| `m` | `8 1` |
| `Tref` | `25 degC` |
| `Rsref` | `2e-3 Ohm` |
| `Rdref` | `0.17 Ohm` |
| `Rgref` | `8.4 Ohm` |
| `Rbref` | `2e-3 Ohm` |
| `Cox` | `1500 pF` |
| `Cgso` | `100 pF` |
| `Cgdo` | `14 pF` |
| `Isref` | `5.2e-13 A` |
| `Cj0` | `480 pF` |
| `Tprm` | `ee.enum.temperatureParameterization.none 1` |
| `etabet` | `1.3 1` |
| `Stvfb` | `5e-4 V/K` |
| `Stphib` | `-8.5e-4 V/K` |
| `etasat` | `1.04 1` |
| `etasr` | `0.65 1` |
| `etar` | `0.95 1` |
| `etais` | `3 1` |
| `Tsim` | `25 degC` |
| `Ig` | `0 A` |
| `Ids` | `0 A` |
| `Ib` | `0 A` |
| `V_gs` | `0 V` |
| `V_ds` | `0 V` |
| `V_bs` | `0 V` |
| `QGoverCox` | `0 V` |
| `QDoverCox` | `0 V` |
| `QBoverCox` | `0 V` |
| `T0` | `[25, 25] degC` |
| `T0_Cauer` | `[25, 25, 25] degC` |

#### 20. `MP3` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/P-Channel MOSFET`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.p_mosfet` |
| `ComponentPath` | `ee.semiconductors.p_mosfet` |
| `ComponentVariants` | `["ee.semiconductors.p_mosfet","ee.semiconductors.p_mosfet_thermal","ee.semiconductors.sp_pmos","ee.semiconductors.sp_pmos_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:p_mosfet_sscx:thresholdbased","physmod:ee:library:comments:semiconductors:p_mosfet_sscx:thresholdbasedWithThermal","physmod:ee:library:comments:semiconductors:p_mosfet_sscx:surfacepotentialbased","physmod:ee:library:comments:semiconductors:p_mosfet_sscx:surfacepotentialbasedWithThermal"]` |
| `SchemaVersion` | `1` |
| `paramTerminal` | `ee.enum.mosfet.numberOfTerminals.three 1` |
| `parameterization` | `ee.enum.mosfet.parameterization.datasheet 1` |
| `Beta` | `2.0 A/V^2` |
| `Rds` | `25 Ohm` |
| `Id` | `-0.004 A` |
| `Vgs` | `-3.3 V` |
| `Vth` | `-0.8 V` |
| `Vth0` | `-1.4 V` |
| `lam` | `0 1/V` |
| `gamma_vth` | `0.5 V^(1/2)` |
| `phib` | `0.5 V` |
| `Vth1` | `-1.6071 V` |
| `Vbs1` | `1 V` |
| `Vth2` | `-1.7660 V` |
| `Vbs2` | `2 V` |
| `Tmeas` | `25 degC` |
| `Vsg_vec` | `[-1, -.5, 2, 3, 4, 5] V` |
| `Vsd_vec` | `[0, 2, 4, 8, 12, 16, 20] V` |
| `Vsb_vec` | `[0, -4, -6, -12] V` |
| `T_vec` | `[25, 125] degC` |
| `Vth_vec` | `[-.4, -1.2, -1.4, -1.45] V` |
| `Vth_mat` | `[-.4, -.35; -1.2, -1.15; -1.4, -1.35; -1.45, -1.4] V` |
| `Isd_mat` | `[0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0; 0, .003, .0038, .0043, .0046, .0048, .0049; 0, .0055, .008, .009, .0095, .01, .0101; 0, .0115, .016, .018, .019, .0195, .02; 0, .0152, .0225, .0265, .028, .0295, .03] A` |
| `Isd_mat0` | `[0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0; 0, .003, .0038, .0043, .0046, .0048, .0049; 0, .0055, .008, .009, .0095, .01, .0101; 0, .0115, .016, .018, .019, .0195, .02; 0, .0152, .0225, .0265, .028, .0295, .03] A` |
| `Isd_mat_3D` | `zeros(6, 7, 2) A` |
| `Isd_mat_3D0` | `zeros(6, 7, 2) A` |
| `IV_table_symmetry` | `ee.enum.mosfet.symmetricPIV.no 1` |
| `RS` | `0.0001 Ohm` |
| `RD` | `0.01 Ohm` |
| `RB` | `0.001 Ohm` |
| `LeadRs` | `0 Ohm` |
| `LeadRd` | `0 Ohm` |
| `LeadRg` | `0 Ohm` |
| `LeadRb` | `0 Ohm` |
| `LS` | `0 nH` |
| `LD` | `0 nH` |
| `LG` | `0 nH` |
| `LB` | `0 nH` |
| `C_param` | `ee.enum.mosfet.capacitanceParam.fixedciss 1` |
| `C_GS` | `158 pF` |
| `C_GD` | `24 pF` |
| `C_GB` | `0 pF` |
| `C_DS` | `0 pF` |
| `C_iss` | `2 pF` |
| `C_rss` | `0.5 pF` |
| `C_oss` | `0 pF` |
| `C_iss_vec` | `[225, 210, 200, 185, 175, 170] pF` |
| `C_rss_vec` | `[75, 60, 50, 35, 25, 20] pF` |
| `C_oss_vec` | `[180, 160, 125, 80, 60, 45] pF` |
| `C_GS_vec` | `[150, 150, 150, 150, 150, 150] pF` |
| `C_GD_vec` | `[75, 60, 50, 35, 25, 20] pF` |
| `C_GB_vec` | `[450, 400, 300, 190, 95, 55] pF` |
| `C_Vsg_vec` | `0 V` |
| `C_DS_vec` | `[105, 100, 75, 45, 35, 25] pF` |
| `C_Vsd_vec` | `[.1, .3, 1, 3, 10, 30] V` |
| `V_GS_for_cap_data` | `0 V` |
| `charge_linearity_param` | `ee.enum.mosfet.cgdLinearity.constant 1` |
| `C_OX` | `200 pF` |
| `V_C_OX` | `0.5 V` |
| `charge_linearity_param_vgb` | `ee.enum.mosfet.cgbLinearity.instantly 1` |
| `charge_linearity_param_with_vgb` | `ee.enum.mosfet.cgbLinearityWithSeparateCgb.instantly 1` |
| `Di_param` | `ee.enum.mosfet.diodeParam.no 1` |
| `IsDiode` | `1e-12 A` |
| `Vbi` | `0.6 V` |
| `n` | `1 1` |
| `Cj0Diode` | `0 pF` |
| `TT` | `50e-9 s` |
| `Tmeas_dio` | `25 degC` |
| `TableTypeNoT` | `ee.enum.mosfet.tableType.IfMat 1` |
| `TableType` | `ee.enum.diode.tableType.IfMat 1` |
| `IfVec` | `[.07, .12, .19, 1.75, 4.24, 7.32, 11.2] A` |
| `IfMat` | `[.07, .12, .19, 1.75, 4.24, 7.32, 11.2; .16, .3, .72, 2.14, 4.02, 6.35, 9.12] A` |
| `VfVecV` | `[.9, 1.15, 1.25, 1.5, 1.75, 2.17, 2.6, 2.85] V` |
| `VfMatV` | `[.9, 1.15, 1.25, 1.5, 1.75, 2.17, 2.6, 2.85; .58, .68, .75, 1.1, 1.38, 1.77, 2.27, 2.7] V` |
| `TjVec` | `[25, 125] degC` |
| `VfVec` | `[.5, .7, .9, 1.3, 1.7, 2.1, 2.5] V` |
| `IfVecV` | `[.1, .2, .5, 1, 2, 4, 7, 10] A` |
| `diode_Goff` | `1e-12 1/Ohm` |
| `prmDatasheet` | `ee.enum.temperatureParameterization.none 1` |
| `prmEquCoeff` | `ee.enum.temperatureParameterization.none 1` |
| `dVth_dT` | `2 mV/K` |
| `dVth0_dT` | `2 mV/K` |
| `Rds_T2` | `0.25 Ohm` |
| `BEXDatasheet` | `-1.5 1` |
| `BEXEquCoeff` | `-1.5 1` |
| `etaisDatasheet` | `3 1` |
| `etaisEquCoeff` | `3 1` |
| `Tmeas2` | `125 degC` |
| `etaisTabulated` | `3 1` |
| `TdeviceDatasheet` | `25 degC` |
| `TdeviceEquCoeff` | `25 degC` |
| `TdeviceTabulated` | `25 degC` |
| `i_g` | `0 A` |
| `i_d` | `0 A` |
| `i_b` | `0 A` |
| `voltage_gs` | `0 V` |
| `voltage_ds` | `0 V` |
| `voltage_bs` | `0 V` |
| `v_Cgs_priority` | `High` |
| `v_Cgs` | `0 V` |
| `v_Cds_priority` | `High` |
| `v_Cds` | `0 V` |
| `v_Cbs_priority` | `High` |
| `v_Cbs` | `0 V` |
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
| `betaref` | `18 A/V^2` |
| `Vfbref` | `-1.1 V` |
| `gamma` | `3.5 V^(1/2)` |
| `phib2ref` | `1 V` |
| `thesatref` | `0.4 1/V` |
| `alpha` | `0 1` |
| `Vp` | `5e-2 V` |
| `thesrref` | `0 1/V` |
| `m` | `8 1` |
| `Tref` | `25 degC` |
| `Rsref` | `2e-3 Ohm` |
| `Rdref` | `0.17 Ohm` |
| `Rgref` | `8.4 Ohm` |
| `Rbref` | `2e-3 Ohm` |
| `Cox` | `1500 pF` |
| `Cgso` | `100 pF` |
| `Cgdo` | `14 pF` |
| `Isref` | `5.2e-13 A` |
| `Cj0` | `480 pF` |
| `Tprm` | `ee.enum.temperatureParameterization.none 1` |
| `etabet` | `1.3 1` |
| `Stvfb` | `5e-4 V/K` |
| `Stphib` | `-8.5e-4 V/K` |
| `etasat` | `1.04 1` |
| `etasr` | `0.65 1` |
| `etar` | `0.95 1` |
| `etais` | `3 1` |
| `Tsim` | `25 degC` |
| `Ig` | `0 A` |
| `Ids` | `0 A` |
| `Ib` | `0 A` |
| `V_gs` | `0 V` |
| `V_ds` | `0 V` |
| `V_bs` | `0 V` |
| `QGoverCox` | `0 V` |
| `QDoverCox` | `0 V` |
| `QBoverCox` | `0 V` |
| `T0` | `[25, 25] degC` |
| `T0_Cauer` | `[25, 25, 25] degC` |

#### 21. `MP4` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/P-Channel MOSFET`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.p_mosfet` |
| `ComponentPath` | `ee.semiconductors.p_mosfet` |
| `ComponentVariants` | `["ee.semiconductors.p_mosfet","ee.semiconductors.p_mosfet_thermal","ee.semiconductors.sp_pmos","ee.semiconductors.sp_pmos_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:p_mosfet_sscx:thresholdbased","physmod:ee:library:comments:semiconductors:p_mosfet_sscx:thresholdbasedWithThermal","physmod:ee:library:comments:semiconductors:p_mosfet_sscx:surfacepotentialbased","physmod:ee:library:comments:semiconductors:p_mosfet_sscx:surfacepotentialbasedWithThermal"]` |
| `SchemaVersion` | `1` |
| `paramTerminal` | `ee.enum.mosfet.numberOfTerminals.three 1` |
| `parameterization` | `ee.enum.mosfet.parameterization.datasheet 1` |
| `Beta` | `2.0 A/V^2` |
| `Rds` | `25 Ohm` |
| `Id` | `-0.004 A` |
| `Vgs` | `-3.3 V` |
| `Vth` | `-0.8 V` |
| `Vth0` | `-1.4 V` |
| `lam` | `0 1/V` |
| `gamma_vth` | `0.5 V^(1/2)` |
| `phib` | `0.5 V` |
| `Vth1` | `-1.6071 V` |
| `Vbs1` | `1 V` |
| `Vth2` | `-1.7660 V` |
| `Vbs2` | `2 V` |
| `Tmeas` | `25 degC` |
| `Vsg_vec` | `[-1, -.5, 2, 3, 4, 5] V` |
| `Vsd_vec` | `[0, 2, 4, 8, 12, 16, 20] V` |
| `Vsb_vec` | `[0, -4, -6, -12] V` |
| `T_vec` | `[25, 125] degC` |
| `Vth_vec` | `[-.4, -1.2, -1.4, -1.45] V` |
| `Vth_mat` | `[-.4, -.35; -1.2, -1.15; -1.4, -1.35; -1.45, -1.4] V` |
| `Isd_mat` | `[0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0; 0, .003, .0038, .0043, .0046, .0048, .0049; 0, .0055, .008, .009, .0095, .01, .0101; 0, .0115, .016, .018, .019, .0195, .02; 0, .0152, .0225, .0265, .028, .0295, .03] A` |
| `Isd_mat0` | `[0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0; 0, .003, .0038, .0043, .0046, .0048, .0049; 0, .0055, .008, .009, .0095, .01, .0101; 0, .0115, .016, .018, .019, .0195, .02; 0, .0152, .0225, .0265, .028, .0295, .03] A` |
| `Isd_mat_3D` | `zeros(6, 7, 2) A` |
| `Isd_mat_3D0` | `zeros(6, 7, 2) A` |
| `IV_table_symmetry` | `ee.enum.mosfet.symmetricPIV.no 1` |
| `RS` | `0.0001 Ohm` |
| `RD` | `0.01 Ohm` |
| `RB` | `0.001 Ohm` |
| `LeadRs` | `0 Ohm` |
| `LeadRd` | `0 Ohm` |
| `LeadRg` | `0 Ohm` |
| `LeadRb` | `0 Ohm` |
| `LS` | `0 nH` |
| `LD` | `0 nH` |
| `LG` | `0 nH` |
| `LB` | `0 nH` |
| `C_param` | `ee.enum.mosfet.capacitanceParam.fixedciss 1` |
| `C_GS` | `158 pF` |
| `C_GD` | `24 pF` |
| `C_GB` | `0 pF` |
| `C_DS` | `0 pF` |
| `C_iss` | `2 pF` |
| `C_rss` | `0.5 pF` |
| `C_oss` | `0 pF` |
| `C_iss_vec` | `[225, 210, 200, 185, 175, 170] pF` |
| `C_rss_vec` | `[75, 60, 50, 35, 25, 20] pF` |
| `C_oss_vec` | `[180, 160, 125, 80, 60, 45] pF` |
| `C_GS_vec` | `[150, 150, 150, 150, 150, 150] pF` |
| `C_GD_vec` | `[75, 60, 50, 35, 25, 20] pF` |
| `C_GB_vec` | `[450, 400, 300, 190, 95, 55] pF` |
| `C_Vsg_vec` | `0 V` |
| `C_DS_vec` | `[105, 100, 75, 45, 35, 25] pF` |
| `C_Vsd_vec` | `[.1, .3, 1, 3, 10, 30] V` |
| `V_GS_for_cap_data` | `0 V` |
| `charge_linearity_param` | `ee.enum.mosfet.cgdLinearity.constant 1` |
| `C_OX` | `200 pF` |
| `V_C_OX` | `0.5 V` |
| `charge_linearity_param_vgb` | `ee.enum.mosfet.cgbLinearity.instantly 1` |
| `charge_linearity_param_with_vgb` | `ee.enum.mosfet.cgbLinearityWithSeparateCgb.instantly 1` |
| `Di_param` | `ee.enum.mosfet.diodeParam.no 1` |
| `IsDiode` | `1e-12 A` |
| `Vbi` | `0.6 V` |
| `n` | `1 1` |
| `Cj0Diode` | `0 pF` |
| `TT` | `50e-9 s` |
| `Tmeas_dio` | `25 degC` |
| `TableTypeNoT` | `ee.enum.mosfet.tableType.IfMat 1` |
| `TableType` | `ee.enum.diode.tableType.IfMat 1` |
| `IfVec` | `[.07, .12, .19, 1.75, 4.24, 7.32, 11.2] A` |
| `IfMat` | `[.07, .12, .19, 1.75, 4.24, 7.32, 11.2; .16, .3, .72, 2.14, 4.02, 6.35, 9.12] A` |
| `VfVecV` | `[.9, 1.15, 1.25, 1.5, 1.75, 2.17, 2.6, 2.85] V` |
| `VfMatV` | `[.9, 1.15, 1.25, 1.5, 1.75, 2.17, 2.6, 2.85; .58, .68, .75, 1.1, 1.38, 1.77, 2.27, 2.7] V` |
| `TjVec` | `[25, 125] degC` |
| `VfVec` | `[.5, .7, .9, 1.3, 1.7, 2.1, 2.5] V` |
| `IfVecV` | `[.1, .2, .5, 1, 2, 4, 7, 10] A` |
| `diode_Goff` | `1e-12 1/Ohm` |
| `prmDatasheet` | `ee.enum.temperatureParameterization.none 1` |
| `prmEquCoeff` | `ee.enum.temperatureParameterization.none 1` |
| `dVth_dT` | `2 mV/K` |
| `dVth0_dT` | `2 mV/K` |
| `Rds_T2` | `0.25 Ohm` |
| `BEXDatasheet` | `-1.5 1` |
| `BEXEquCoeff` | `-1.5 1` |
| `etaisDatasheet` | `3 1` |
| `etaisEquCoeff` | `3 1` |
| `Tmeas2` | `125 degC` |
| `etaisTabulated` | `3 1` |
| `TdeviceDatasheet` | `25 degC` |
| `TdeviceEquCoeff` | `25 degC` |
| `TdeviceTabulated` | `25 degC` |
| `i_g` | `0 A` |
| `i_d` | `0 A` |
| `i_b` | `0 A` |
| `voltage_gs` | `0 V` |
| `voltage_ds` | `0 V` |
| `voltage_bs` | `0 V` |
| `v_Cgs_priority` | `High` |
| `v_Cgs` | `0 V` |
| `v_Cds_priority` | `High` |
| `v_Cds` | `0 V` |
| `v_Cbs_priority` | `High` |
| `v_Cbs` | `0 V` |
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
| `betaref` | `18 A/V^2` |
| `Vfbref` | `-1.1 V` |
| `gamma` | `3.5 V^(1/2)` |
| `phib2ref` | `1 V` |
| `thesatref` | `0.4 1/V` |
| `alpha` | `0 1` |
| `Vp` | `5e-2 V` |
| `thesrref` | `0 1/V` |
| `m` | `8 1` |
| `Tref` | `25 degC` |
| `Rsref` | `2e-3 Ohm` |
| `Rdref` | `0.17 Ohm` |
| `Rgref` | `8.4 Ohm` |
| `Rbref` | `2e-3 Ohm` |
| `Cox` | `1500 pF` |
| `Cgso` | `100 pF` |
| `Cgdo` | `14 pF` |
| `Isref` | `5.2e-13 A` |
| `Cj0` | `480 pF` |
| `Tprm` | `ee.enum.temperatureParameterization.none 1` |
| `etabet` | `1.3 1` |
| `Stvfb` | `5e-4 V/K` |
| `Stphib` | `-8.5e-4 V/K` |
| `etasat` | `1.04 1` |
| `etasr` | `0.65 1` |
| `etar` | `0.95 1` |
| `etais` | `3 1` |
| `Tsim` | `25 degC` |
| `Ig` | `0 A` |
| `Ids` | `0 A` |
| `Ib` | `0 A` |
| `V_gs` | `0 V` |
| `V_ds` | `0 V` |
| `V_bs` | `0 V` |
| `QGoverCox` | `0 V` |
| `QDoverCox` | `0 V` |
| `QBoverCox` | `0 V` |
| `T0` | `[25, 25] degC` |
| `T0_Cauer` | `[25, 25, 25] degC` |

#### 22. `PS2S_i1` — `PS-Simulink Converter`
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

#### 23. `PS2S_i2` — `PS-Simulink Converter`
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

#### 24. `PS2S_i3` — `PS-Simulink Converter`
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

#### 25. `PS2S_i4` — `PS-Simulink Converter`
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

#### 26. `PS2S_vi1` — `PS-Simulink Converter`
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

#### 27. `PS2S_vi2` — `PS-Simulink Converter`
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

#### 28. `PS2S_vi3` — `PS-Simulink Converter`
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

#### 29. `PS2S_vi4` — `PS-Simulink Converter`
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

#### 30. `S2PS_in1` — `Simulink-PS Converter`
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
| `FilteringAndDerivatives` | `filter` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `1e-10` |
| `UdotUserProvided` | `0` |

#### 31. `S2PS_in2` — `Simulink-PS Converter`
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
| `FilteringAndDerivatives` | `filter` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `1e-10` |
| `UdotUserProvided` | `0` |

#### 32. `S2PS_in3` — `Simulink-PS Converter`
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
| `FilteringAndDerivatives` | `filter` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `1e-10` |
| `UdotUserProvided` | `0` |

#### 33. `S2PS_in4` — `Simulink-PS Converter`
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
| `FilteringAndDerivatives` | `filter` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `1e-10` |
| `UdotUserProvided` | `0` |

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

#### 35. `VDD` — `dc_voltage`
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
| `v0` | `3.3 V` |

#### 36. `VS_vi1` — `voltage`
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

#### 37. `VS_vi2` — `voltage`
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

#### 38. `VS_vi3` — `voltage`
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

#### 39. `VS_vi4` — `voltage`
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

#### 40. `V_in1` — `controlled_voltage`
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

#### 41. `V_in2` — `controlled_voltage`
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

#### 42. `V_in3` — `controlled_voltage`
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

#### 43. `V_in4` — `controlled_voltage`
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

#### 44. `log_i1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `i1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 45. `log_i2` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `i2` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 46. `log_i3` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `i3` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 47. `log_i4` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `i4` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 48. `log_vi1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vi1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 49. `log_vi2` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vi2` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 50. `log_vi3` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vi3` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 51. `log_vi4` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vi4` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `GND [V]`
2. Connect `IS_i1 [I]` ↔ `PS2S_i1 [lconn:1]`
3. Connect `S2PS_in1 [rconn:1]` ↔ `V_in1 [vT]`
4. Connect `MP1 [G]` ↔ `V_in1 [p]`
5. Connect `MP1 [D]` ↔ `IS_i1 [n]`
6. Connect `VS_vi1 [V]` ↔ `PS2S_vi1 [lconn:1]`
7. Connect `IS_i2 [I]` ↔ `PS2S_i2 [lconn:1]`
8. Connect `S2PS_in2 [rconn:1]` ↔ `V_in2 [vT]`
9. Connect `MP2 [G]` ↔ `V_in2 [p]`
10. Connect `MP2 [D]` ↔ `IS_i2 [n]`
11. Connect `VS_vi2 [V]` ↔ `PS2S_vi2 [lconn:1]`
12. Connect `IS_i3 [I]` ↔ `PS2S_i3 [lconn:1]`
13. Connect `S2PS_in3 [rconn:1]` ↔ `V_in3 [vT]`
14. Connect `MP3 [G]` ↔ `V_in3 [p]`
15. Connect `MP3 [D]` ↔ `IS_i3 [n]`
16. Connect `VS_vi3 [V]` ↔ `PS2S_vi3 [lconn:1]`
17. Connect `IS_i4 [I]` ↔ `PS2S_i4 [lconn:1]`
18. Connect `S2PS_in4 [rconn:1]` ↔ `V_in4 [vT]`
19. Connect `MP4 [G]` ↔ `V_in4 [p]`
20. Connect `MP4 [D]` ↔ `IS_i4 [n]`
21. Connect `VS_vi4 [V]` ↔ `PS2S_vi4 [lconn:1]`

### Signal (Simulink) Connections

1. Route `PS2S_i1 [out:1]` → `log_i1 [in:1]`
2. Route `FW_in1 [out:1]` → `S2PS_in1 [in:1]`
3. Route `PS2S_vi1 [out:1]` → `log_vi1 [in:1]`
4. Route `PS2S_i2 [out:1]` → `log_i2 [in:1]`
5. Route `FW_in2 [out:1]` → `S2PS_in2 [in:1]`
6. Route `PS2S_vi2 [out:1]` → `log_vi2 [in:1]`
7. Route `PS2S_i3 [out:1]` → `log_i3 [in:1]`
8. Route `FW_in3 [out:1]` → `S2PS_in3 [in:1]`
9. Route `PS2S_vi3 [out:1]` → `log_vi3 [in:1]`
10. Route `PS2S_i4 [out:1]` → `log_i4 [in:1]`
11. Route `FW_in4 [out:1]` → `S2PS_in4 [in:1]`
12. Route `PS2S_vi4 [out:1]` → `log_vi4 [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q10_27_shoot_through.slx');
out = sim('q10_27_shoot_through');
```

![Waveform for q10_27_shoot_through](../../../../diagrams/waveforms/q10_27.png)
