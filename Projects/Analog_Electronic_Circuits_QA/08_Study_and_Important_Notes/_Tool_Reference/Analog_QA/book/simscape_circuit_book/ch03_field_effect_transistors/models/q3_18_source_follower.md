# Q3.18 — q3_18_source_follower

- **Topic:** T3.4 FET Amplifiers, Differential Pairs and Source Followers
- **Circuit / Question:** A JFET source follower with a 10 kΩ resistor to −12 V has an output offset of about +1 V and a gain of 0.96. How does a matched JFET current-source load fix both?
- **Simulink Model File:** [`q3_18_source_follower.slx`](../../../../simulations/models/q3_18_source_follower.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch03.m`](../../../../simulations/make_waveforms_ch03.m) (`q18`)
- **Reference Waveform:** [`q3_18.png`](../../../../diagrams/waveforms/q3_18.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.004` |
| `MaxStep` | `2e-6` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_vi` | `FromWorkspace` | `VariableName` | `u_vi` |
| `FW_vi` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `VN` | `dc_voltage` | `BlockRotation` | `270` |
| `VN` | `dc_voltage` | `BlockMirror` | `on` |
| `VN` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `VN` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `VN` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `VN` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `VN` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `VN` | `dc_voltage` | `SchemaVersion` | `1` |
| `VN` | `dc_voltage` | `v0` | `12 V` |
| `VP` | `dc_voltage` | `BlockRotation` | `270` |
| `VP` | `dc_voltage` | `BlockMirror` | `on` |
| `VP` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `VP` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `VP` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `VP` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `VP` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `VP` | `dc_voltage` | `SchemaVersion` | `1` |
| `VP` | `dc_voltage` | `v0` | `12 V` |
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
| `u_vi` | `Vi:R1` | `[t sin(2*pi*1000*t)]` | `V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (22 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `FW_vi` | `FromWorkspace` | `FromWorkspace` | — |
| 2 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 3 | `J1` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel JFET` | `G`, `D`, `S` |
| 4 | `J2` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel JFET` | `G`, `D`, `S` |
| 5 | `Ja` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel JFET` | `G`, `D`, `S` |
| 6 | `PS2S_vin` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 7 | `PS2S_voa` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `PS2S_vob` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 9 | `R1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 10 | `R2` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 11 | `RL` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 12 | `S2PS_vi` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 13 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 14 | `VN` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 15 | `VP` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 16 | `VS_vin` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 17 | `VS_voa` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 18 | `VS_vob` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 19 | `Vi` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 20 | `log_vin` | `ToWorkspace` | `ToWorkspace` | — |
| 21 | `log_voa` | `ToWorkspace` | `ToWorkspace` | — |
| 22 | `log_vob` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `FW_vi` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_vi` |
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

#### 3. `J1` — `Simscape variant`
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
| `Lchannel` | `0.005 1/V` |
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

#### 4. `J2` — `Simscape variant`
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
| `Lchannel` | `0.005 1/V` |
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

#### 5. `Ja` — `Simscape variant`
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
| `Lchannel` | `0.005 1/V` |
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

#### 6. `PS2S_vin` — `PS-Simulink Converter`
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

#### 7. `PS2S_voa` — `PS-Simulink Converter`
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

#### 8. `PS2S_vob` — `PS-Simulink Converter`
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

#### 9. `R1` — `resistor`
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

#### 10. `R2` — `resistor`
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

#### 11. `RL` — `resistor`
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

#### 12. `S2PS_vi` — `Simulink-PS Converter`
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

#### 13. `Solver` — `Solver Configuration`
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

#### 14. `VN` — `dc_voltage`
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
| `v0` | `12 V` |

#### 15. `VP` — `dc_voltage`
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
| `v0` | `12 V` |

#### 16. `VS_vin` — `voltage`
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

#### 17. `VS_voa` — `voltage`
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

#### 18. `VS_vob` — `voltage`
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

#### 19. `Vi` — `controlled_voltage`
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

#### 20. `log_vin` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vin` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 21. `log_voa` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `voa` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 22. `log_vob` — `ToWorkspace`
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
2. Connect `VS_vin [p]` ↔ `Ja [G]`, `Vi [p]`, `J1 [G]`
3. Connect `VS_vin [V]` ↔ `PS2S_vin [lconn:1]`
4. Connect `S2PS_vi [rconn:1]` ↔ `Vi [vT]`
5. Connect `RL [n]` ↔ `VN [n]`
6. Connect `VS_voa [V]` ↔ `PS2S_voa [lconn:1]`
7. Connect `J1 [S]` ↔ `R1 [p]`
8. Connect `J2 [S]` ↔ `R2 [p]`
9. Connect `VS_vob [V]` ↔ `PS2S_vob [lconn:1]`

### Signal (Simulink) Connections

1. Route `PS2S_vin [out:1]` → `log_vin [in:1]`
2. Route `FW_vi [out:1]` → `S2PS_vi [in:1]`
3. Route `PS2S_voa [out:1]` → `log_voa [in:1]`
4. Route `PS2S_vob [out:1]` → `log_vob [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q3_18_source_follower.slx');
out = sim('q3_18_source_follower');
```

![Waveform for q3_18_source_follower](../../../../diagrams/waveforms/q3_18.png)
