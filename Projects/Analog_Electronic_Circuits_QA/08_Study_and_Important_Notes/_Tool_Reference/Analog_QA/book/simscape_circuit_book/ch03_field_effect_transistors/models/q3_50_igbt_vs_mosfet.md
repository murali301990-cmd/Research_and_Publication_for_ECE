# Q3.50 — q3_50_igbt_vs_mosfet

- **Topic:** T3.10 Power Switching Cautions; MOSFETs versus BJTs; IGBTs
- **Circuit / Question:** For a 600 V switch, compare the on-state drop of an IGBT (V_CE(sat) 1.8 V at 50 A) and a 0.1 Ω MOSFET from 0 to 50 A. Which would you choose at 5 A, and at 50 A?
- **Simulink Model File:** [`q3_50_igbt_vs_mosfet.slx`](../../../../simulations/models/q3_50_igbt_vs_mosfet.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch03.m`](../../../../simulations/make_waveforms_ch03.m) (`q50`)
- **Reference Waveform:** [`q3_50.png`](../../../../diagrams/waveforms/q3_50.png)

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
| `FW_ia` | `FromWorkspace` | `VariableName` | `u_ia` |
| `FW_ia` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_ib` | `FromWorkspace` | `VariableName` | `u_ib` |
| `FW_ib` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Ia` | `controlled_current` | `BlockRotation` | `270` |
| `Ia` | `controlled_current` | `BlockMirror` | `on` |
| `Ia` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Ia` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Ia` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Ia` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Ia` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Ia` | `controlled_current` | `SchemaVersion` | `1` |
| `Ib` | `controlled_current` | `BlockRotation` | `270` |
| `Ib` | `controlled_current` | `BlockMirror` | `on` |
| `Ib` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Ib` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Ib` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Ib` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Ib` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Ib` | `controlled_current` | `SchemaVersion` | `1` |
| `VG` | `dc_voltage` | `BlockRotation` | `270` |
| `VG` | `dc_voltage` | `BlockMirror` | `on` |
| `VG` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `VG` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `VG` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `VG` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `VG` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `VG` | `dc_voltage` | `SchemaVersion` | `1` |
| `VG` | `dc_voltage` | `v0` | `15 V` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_ia` | `Ia:R1` | `[0 0; 1 50]` | `A` |
| `u_ib` | `Ib:R1` | `[0 0; 1 50]` | `A` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (17 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `FW_ia` | `FromWorkspace` | `FromWorkspace` | — |
| 2 | `FW_ib` | `FromWorkspace` | `FromWorkspace` | — |
| 3 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 4 | `Ia` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 5 | `Ib` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 6 | `M` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 7 | `PS2S_vm` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `PS2S_vt` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 9 | `S2PS_ia` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 10 | `S2PS_ib` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 11 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 12 | `T` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel IGBT` | `G`, `C`, `E` |
| 13 | `VG` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 14 | `VS_vm` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 15 | `VS_vt` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 16 | `log_vm` | `ToWorkspace` | `ToWorkspace` | — |
| 17 | `log_vt` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `FW_ia` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_ia` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 2. `FW_ib` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_ib` |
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

#### 4. `Ia` — `controlled_current`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Current Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `ComponentVariantNames` | `["controlled_current"]` |
| `SchemaVersion` | `1` |

#### 5. `Ib` — `controlled_current`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Current Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `ComponentVariantNames` | `["controlled_current"]` |
| `SchemaVersion` | `1` |

#### 6. `M` — `Simscape variant`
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
| `Beta` | `0 A/V^2` |
| `Rds` | `0.1 Ohm` |
| `Id` | `20 A` |
| `Vgs` | `10 V` |
| `Vth` | `4 V` |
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
| `RD` | `0.001 Ohm` |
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
| `C_iss` | `3000 pF` |
| `C_rss` | `100 pF` |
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

#### 7. `PS2S_vm` — `PS-Simulink Converter`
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

#### 8. `PS2S_vt` — `PS-Simulink Converter`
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

#### 9. `S2PS_ia` — `Simulink-PS Converter`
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
| `Unit` | `A` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 10. `S2PS_ib` — `Simulink-PS Converter`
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
| `Unit` | `A` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 11. `Solver` — `Solver Configuration`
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

#### 12. `T` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/N-Channel IGBT`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.n_igbt` |
| `ComponentPath` | `ee.semiconductors.n_igbt` |
| `ComponentVariants` | `["ee.semiconductors.n_igbt","ee.semiconductors.n_igbt_thermal","ee.semiconductors.igbt_event_based","ee.semiconductors.igbt_event_based_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:n_igbt_sscx:fullIVAndCapacitanceCharacteristicsNoThermalPort","physmod:ee:library:comments:semiconductors:n_igbt_sscx:fullIVAndCapacitanceCharacteristicsShowThermalPort","physmod:ee:library:comments:semiconductors:n_igbt_sscx:simplifiedIVCharacteristicsAndEventbasedTimingNoThermalPort","physmod:ee:library:comments:semiconductors:n_igbt_sscx:simplifiedIVCharacteristicsAndEventbasedTimingShowThermalPort"]` |
| `SchemaVersion` | `1` |
| `model_type` | `ee.enum.igbt.parameterization.equation 1` |
| `Ices` | `1e-3 mA` |
| `Vces` | `600 V` |
| `Vth` | `6 V` |
| `Vce_sat` | `1.8 V` |
| `Ice_sat` | `50 A` |
| `Vge_sat` | `15 V` |
| `Tmeas` | `25 degC` |
| `Vge_vec` | `[-1, 0, 2, 3, 5, 6, 7, 8, 10, 12, 15, 18, 20] V` |
| `Vce_vec` | `[0, .25, .5, .75, 1, 1.26, 1.51, 1.76, 2.01, 2.26, 2.51, 2.76, 3.01, 3.27, 3.52, 3.77, 4.02, 4.27, 4.52, 4.77] V` |
| `T_vec` | `[25, 125] degC` |
| `Ic_mat` | `[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, .81, 3.13, 4.97, 6.03, 6.53, 6.84, 7.01, 7.19, 7.32, 7.44, 7.55, 7.67, 7.78, 7.89, 8, 8.07, 8.07; 0, 0, 0, 1.07, 5.5, 12.93, 22.09, 29.14, 35.27, 38.97, 41.37, 43.08, 44.52, 45.45, 46.28, 46.85, 47.41, 47.76, 48.06, 48.36; 0, 0, 0, 1.1, 6.99, 16.51, 28.38, 41.53, 55.76, 69.08, 80.5, 89.56, 96.13, 101.45, 105.15, 107.99, 110.09, 111.87, 113.54, 114.95; 0, 0, 0, 1.36, 6.26, 17.43, 33.6, 50.43, 71.75, 93.61, 114.64, 134.42, 151.44, 164.25, 177.06, 189.88, 202.69, 215.51, 228.32, 241.14; 0, 0, 0, 1.42, 6.4, 18.7, 36.19, 55.23, 79.71, 106.22, 131.28, 156.62, 182.79, 208.97, 235.15, 261.32, 287.5, 313.67, 339.85, 366.02; 0, 0, 0, 1.45, 6.81, 20.01, 39.61, 60.63, 88.74, 117.7, 147.16, 191.87, 237.14, 282.42, 327.69, 372.96, 418.23, 463.5, 508.77, 554.04; 0, 0, 0, 1.49, 6.97, 20.55, 41.34, 64.15, 94.91, 126.1, 170.16, 233.77, 297.38, 360.98, 424.59, 488.19, 551.8, 615.4, 679.01, 742.62; 0, 0, 0, 1.5, 7.5, 20.96, 42.17, 66.19, 98.34, 131.14, 187.84, 263.46, 339.09, 414.72, 490.34, 565.97, 641.6, 717.22, 792.85, 868.48] A` |
| `Ic_mat_3D` | `zeros(13, 20, 2) A` |
| `C_param` | `ee.enum.igbt.capacitanceParam.fixedciss 1` |
| `C_GE` | `23.7 nF` |
| `C_GC` | `2.7 nF` |
| `C_CE` | `0 nF` |
| `C_ies` | `26.4 nF` |
| `C_res` | `2.7 nF` |
| `C_oes` | `0 nF` |
| `C_GE_vec` | `[25, 31, 26.5, 24.9, 25, 24.9, 24.6, 24.7, 24.8] nF` |
| `C_GC_vec` | `[55, 9, 5.5, 3.1, 2.5, 2.1, 1.9, 1.8, 1.7] nF` |
| `C_Vge_vec` | `0 V` |
| `C_CE_vec` | `[5, 11, 6.5, 4.9, 3.5, 2.7, 2.1, 1.7, 1.4] nF` |
| `C_ies_vec` | `[80, 40, 32, 28, 27.5, 27, 26.5, 26.5, 26.5] nF` |
| `C_res_vec` | `[55, 9, 5.5, 3.1, 2.5, 2.1, 1.9, 1.8, 1.7] nF` |
| `C_oes_vec` | `[60, 20, 12, 8, 6, 4.8, 4, 3.5, 3.1] nF` |
| `C_Vce_vec` | `[0, 1, 2, 5, 10, 15, 20, 25, 30] V` |
| `charge_linearity_param` | `ee.enum.igbt.cgcLinearity.constant 1` |
| `C_OX` | `20 nF` |
| `V_C_OX` | `-5 V` |
| `TF` | `0 us` |
| `TT` | `0 us` |
| `LeadRc` | `0 Ohm` |
| `LeadRe` | `0 Ohm` |
| `LeadRg` | `0 Ohm` |
| `LC` | `0 nH` |
| `LE` | `0 nH` |
| `LG` | `0 nH` |
| `ec` | `1 1` |
| `VAF` | `200 V` |
| `RC` | `0.001 Ohm` |
| `RE` | `0.001 Ohm` |
| `RG` | `0.001 Ohm` |
| `BF` | `50 1` |
| `T_param` | `ee.enum.igbt.temperatureParameterization.none 1` |
| `Ices_T2` | `100 mA` |
| `EG` | `1.11 eV` |
| `Vce_sat_T2` | `3 V` |
| `Tmeas2` | `125 degC` |
| `XTI` | `3 1` |
| `BEX` | `-1.5 1` |
| `RG_alpha` | `0 1/K` |
| `Tdevice` | `300 K` |
| `Tdevice_3D` | `25 degC` |
| `ig` | `0 A` |
| `ic` | `0 A` |
| `vge` | `0 V` |
| `vce` | `0 V` |
| `v_Cge_priority` | `High` |
| `v_Cge` | `0 V` |
| `v_Cce_priority` | `High` |
| `v_Cce` | `0 V` |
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
| `Ic_vec1` | `[0, 10, 50, 100, 200, 400, 600] A` |
| `Vce_vec1` | `[0, 1.1, 1.3, 1.45, 1.75, 2.25, 2.7] V` |
| `Rmiller` | `0.1 Ohm` |
| `Goff` | `1e-5 1/Ohm` |
| `t_on` | `0.07 us` |
| `t_rise` | `0.7 us` |
| `t_off` | `0.2 us` |
| `t_fall` | `0.5 us` |
| `v_meas` | `300 V` |
| `vStartTurnOn` | `1 V` |
| `tStartTurnOn` | `0 s` |
| `vStartTurnOff` | `0.5 V` |
| `tStartTurnOff` | `0 s` |
| `Tj_vec1` | `[298.15, 398.15] K` |
| `Vce_mat1` | `[0, 1.1, 1.3, 1.45, 1.75, 2.25, 2.7; 0, 1, 1.15, 1.35, 1.7, 2.35, 3] V` |
| `Tj_vec_loss` | `[298.15, 398.15] K` |
| `Ic_vec_loss` | `[0, 10, 50, 100, 200, 400, 600] A` |
| `E_turn_on_mat1` | `[0, .2, 1, 2, 4, 8, 15; 0, .3, 1.3, 2.5, 5, 11, 18] * 1e-3 J` |
| `E_turn_off_mat1` | `[0, .3, 1.5, 3, 6, 15, 25; 0, .7, 3.3, 6.5, 13, 25, 35] * 1e-3 J` |
| `iStartTurnOff` | `0 A` |

#### 13. `VG` — `dc_voltage`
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
| `v0` | `15 V` |

#### 14. `VS_vm` — `voltage`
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

#### 15. `VS_vt` — `voltage`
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

#### 16. `log_vm` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vm` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 17. `log_vt` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vt` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `GND [V]`
2. Connect `S2PS_ia [rconn:1]` ↔ `Ia [iT]`
3. Connect `S2PS_ib [rconn:1]` ↔ `Ib [iT]`
4. Connect `VS_vt [V]` ↔ `PS2S_vt [lconn:1]`
5. Connect `VS_vm [V]` ↔ `PS2S_vm [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_ia [out:1]` → `S2PS_ia [in:1]`
2. Route `FW_ib [out:1]` → `S2PS_ib [in:1]`
3. Route `PS2S_vt [out:1]` → `log_vt [in:1]`
4. Route `PS2S_vm [out:1]` → `log_vm [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q3_50_igbt_vs_mosfet.slx');
out = sim('q3_50_igbt_vs_mosfet');
```

![Waveform for q3_50_igbt_vs_mosfet](../../../../diagrams/waveforms/q3_50.png)
