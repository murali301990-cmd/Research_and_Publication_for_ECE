# Q3.34 — q3_34_switch_in_gain_path

- **Topic:** T3.7 FET Analog Switches and Their Limitations (R_ON, Feedthrough, Charge Injection)
- **Circuit / Question:** A programmable-gain amplifier selects gain resistors with a CMOS switch. With 1 kΩ resistors the gain is 2.9 % low; a colleague suggests scaling the resistors to 100 kΩ. Explain, and say where the switch should go.
- **Simulink Model File:** [`q3_34_switch_in_gain_path.slx`](../../../../simulations/models/q3_34_switch_in_gain_path.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch03.m`](../../../../simulations/make_waveforms_ch03.m) (`q34`)
- **Reference Waveform:** [`q3_34.png`](../../../../diagrams/waveforms/q3_34.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.005` |
| `MaxStep` | `2e-6` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_vi` | `FromWorkspace` | `VariableName` | `u_vi` |
| `FW_vi` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `GN` | `dc_voltage` | `BlockRotation` | `270` |
| `GN` | `dc_voltage` | `BlockMirror` | `on` |
| `GN` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `GN` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `GN` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `GN` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `GN` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `GN` | `dc_voltage` | `SchemaVersion` | `1` |
| `GN` | `dc_voltage` | `v0` | `5 V` |
| `GP` | `dc_voltage` | `BlockRotation` | `270` |
| `GP` | `dc_voltage` | `BlockMirror` | `on` |
| `GP` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `GP` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `GP` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `GP` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `GP` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `GP` | `dc_voltage` | `SchemaVersion` | `1` |
| `GP` | `dc_voltage` | `v0` | `5 V` |
| `Vi` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vi` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vi` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vi` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vi` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vi` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vi` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vi` | `controlled_voltage` | `SchemaVersion` | `1` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_vi` | `Vi:R1` | `[t 4*sin(2*pi*1000*t)]` | `V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (26 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Aa` | `bandlimited_opamp` | `ee_lib/Integrated Circuits/Band-Limited Op-Amp` | `p`, `n`, `out` |
| 2 | `Ab` | `bandlimited_opamp` | `ee_lib/Integrated Circuits/Band-Limited Op-Amp` | `p`, `n`, `out` |
| 3 | `FW_vi` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `GN` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 5 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 6 | `GP` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 7 | `Na` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 8 | `Nb` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 9 | `PS2S_vin` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 10 | `PS2S_voa` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 11 | `PS2S_vob` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 12 | `Pa` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 13 | `Pb` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 14 | `Rfa` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 15 | `Rfb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 16 | `Ria` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 17 | `Rib` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 18 | `S2PS_vi` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 19 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 20 | `VS_vin` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 21 | `VS_voa` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 22 | `VS_vob` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 23 | `Vi` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 24 | `log_vin` | `ToWorkspace` | `ToWorkspace` | — |
| 25 | `log_voa` | `ToWorkspace` | `ToWorkspace` | — |
| 26 | `log_vob` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Aa` — `bandlimited_opamp`
- **Library Path:** `ee_lib/Integrated Circuits/Band-Limited Op-Amp`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.bandlimited_opamp` |
| `ComponentPath` | `ee.ic.bandlimited_opamp` |
| `ComponentVariants` | `["ee.ic.bandlimited_opamp"]` |
| `ComponentVariantNames` | `["bandlimited_opamp"]` |
| `SchemaVersion` | `1` |
| `A` | `1e5 1` |
| `Rin` | `1e6 Ohm` |
| `Rout` | `10 Ohm` |
| `Vmin` | `-10 V` |
| `Vmax` | `10 V` |
| `Vdotmax` | `1e7 V/s` |
| `f` | `10 Hz` |
| `V0` | `0 V` |

#### 2. `Ab` — `bandlimited_opamp`
- **Library Path:** `ee_lib/Integrated Circuits/Band-Limited Op-Amp`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.bandlimited_opamp` |
| `ComponentPath` | `ee.ic.bandlimited_opamp` |
| `ComponentVariants` | `["ee.ic.bandlimited_opamp"]` |
| `ComponentVariantNames` | `["bandlimited_opamp"]` |
| `SchemaVersion` | `1` |
| `A` | `1e5 1` |
| `Rin` | `1e6 Ohm` |
| `Rout` | `10 Ohm` |
| `Vmin` | `-10 V` |
| `Vmax` | `10 V` |
| `Vdotmax` | `1e7 V/s` |
| `f` | `10 Hz` |
| `V0` | `0 V` |

#### 3. `FW_vi` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_vi` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 4. `GN` — `dc_voltage`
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
| `v0` | `5 V` |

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

#### 6. `GP` — `dc_voltage`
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
| `v0` | `5 V` |

#### 7. `Na` — `Simscape variant`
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
| `parameterization` | `ee.enum.mosfet.parameterization.equation 1` |
| `Beta` | `0.004 A/V^2` |
| `Rds` | `0.025 Ohm` |
| `Id` | `6.0 A` |
| `Vgs` | `10 V` |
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
| `C_iss` | `5 pF` |
| `C_rss` | `1 pF` |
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

#### 8. `Nb` — `Simscape variant`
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
| `parameterization` | `ee.enum.mosfet.parameterization.equation 1` |
| `Beta` | `0.004 A/V^2` |
| `Rds` | `0.025 Ohm` |
| `Id` | `6.0 A` |
| `Vgs` | `10 V` |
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
| `C_iss` | `5 pF` |
| `C_rss` | `1 pF` |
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

#### 9. `PS2S_vin` — `PS-Simulink Converter`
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

#### 10. `PS2S_voa` — `PS-Simulink Converter`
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

#### 11. `PS2S_vob` — `PS-Simulink Converter`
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

#### 12. `Pa` — `Simscape variant`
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
| `parameterization` | `ee.enum.mosfet.parameterization.equation 1` |
| `Beta` | `0.004 A/V^2` |
| `Rds` | `0.167 Ohm` |
| `Id` | `-2.5 A` |
| `Vgs` | `-4.5 V` |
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
| `C_iss` | `5 pF` |
| `C_rss` | `1 pF` |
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

#### 13. `Pb` — `Simscape variant`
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
| `parameterization` | `ee.enum.mosfet.parameterization.equation 1` |
| `Beta` | `0.004 A/V^2` |
| `Rds` | `0.167 Ohm` |
| `Id` | `-2.5 A` |
| `Vgs` | `-4.5 V` |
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
| `C_iss` | `5 pF` |
| `C_rss` | `1 pF` |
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

#### 14. `Rfa` — `resistor`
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

#### 15. `Rfb` — `resistor`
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

#### 16. `Ria` — `resistor`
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

#### 17. `Rib` — `resistor`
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

#### 18. `S2PS_vi` — `Simulink-PS Converter`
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

#### 19. `Solver` — `Solver Configuration`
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

#### 20. `VS_vin` — `voltage`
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

#### 21. `VS_voa` — `voltage`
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

#### 22. `VS_vob` — `voltage`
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

#### 23. `Vi` — `controlled_voltage`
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

#### 24. `log_vin` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vin` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 25. `log_voa` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `voa` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 26. `log_vob` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vob` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `GND [V]`
2. Connect `VS_vin [p]` ↔ `Na [D]`, `Pa [D]`, `Nb [D]`, `Vi [p]`, `Pb [D]`
3. Connect `VS_vin [V]` ↔ `PS2S_vin [lconn:1]`
4. Connect `S2PS_vi [rconn:1]` ↔ `Vi [vT]`
5. Connect `VS_voa [V]` ↔ `PS2S_voa [lconn:1]`
6. Connect `VS_vob [V]` ↔ `PS2S_vob [lconn:1]`

### Signal (Simulink) Connections

1. Route `PS2S_vin [out:1]` → `log_vin [in:1]`
2. Route `FW_vi [out:1]` → `S2PS_vi [in:1]`
3. Route `PS2S_voa [out:1]` → `log_voa [in:1]`
4. Route `PS2S_vob [out:1]` → `log_vob [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q3_34_switch_in_gain_path.slx');
out = sim('q3_34_switch_in_gain_path');
```

![Waveform for q3_34_switch_in_gain_path](../../../../diagrams/waveforms/q3_34.png)
