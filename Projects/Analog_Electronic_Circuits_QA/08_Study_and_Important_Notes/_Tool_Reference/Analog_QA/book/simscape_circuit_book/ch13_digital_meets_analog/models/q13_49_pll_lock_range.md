# Q13.49 — q13_49_pll_lock_range

- **Circuit / Question:** Lock range: VCO limited to 60-140 kHz; N = 10 locks, N = 15 (150 kHz) cannot
- **Simulink Model File:** [`q13_49_pll_lock_range.slx`](../../../../simulations/models/q13_49_pll_lock_range.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch13.m`](../../../../simulations/make_waveforms_ch13.m) (`q49`)
- **Reference Waveform:** [`q13_49.png`](../../../../diagrams/waveforms/q13_49.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.012` |
| `MaxStep` | `5e-7` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FWr1` | `FromWorkspace` | `VariableName` | `u_fr1` |
| `FWr1` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FWr2` | `FromWorkspace` | `VariableName` | `u_fr2` |
| `FWr2` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Icp1` | `controlled_current` | `BlockRotation` | `270` |
| `Icp1` | `controlled_current` | `BlockMirror` | `on` |
| `Icp1` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Icp1` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Icp1` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Icp1` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Icp1` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Icp1` | `controlled_current` | `SchemaVersion` | `1` |
| `Icp2` | `controlled_current` | `BlockRotation` | `270` |
| `Icp2` | `controlled_current` | `BlockMirror` | `on` |
| `Icp2` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Icp2` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Icp2` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Icp2` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Icp2` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Icp2` | `controlled_current` | `SchemaVersion` | `1` |
| `Vcl1` | `dc_voltage` | `BlockRotation` | `270` |
| `Vcl1` | `dc_voltage` | `BlockMirror` | `on` |
| `Vcl1` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vcl1` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vcl1` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vcl1` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vcl1` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vcl1` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vcl1` | `dc_voltage` | `v0` | `4.6 V` |
| `Vcl2` | `dc_voltage` | `BlockRotation` | `270` |
| `Vcl2` | `dc_voltage` | `BlockMirror` | `on` |
| `Vcl2` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vcl2` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vcl2` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vcl2` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vcl2` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vcl2` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vcl2` | `dc_voltage` | `v0` | `4.6 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (54 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `C11` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `C12` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `C21` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 4 | `C22` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 5 | `Dc1` | `pwl_diode` | `fl_lib/Electrical/Electrical Elements/Diode` | `p`, `n` |
| 6 | `Dc2` | `pwl_diode` | `fl_lib/Electrical/Electrical Elements/Diode` | `p`, `n` |
| 7 | `Df1` | `Sum` | `Sum` | — |
| 8 | `Df2` | `Sum` | `Sum` | — |
| 9 | `Dv1` | `Gain` | `Gain` | — |
| 10 | `Dv2` | `Gain` | `Gain` | — |
| 11 | `F01` | `Bias` | `Bias` | — |
| 12 | `F02` | `Bias` | `Bias` | — |
| 13 | `FWr1` | `FromWorkspace` | `FromWorkspace` | — |
| 14 | `FWr2` | `FromWorkspace` | `FromWorkspace` | — |
| 15 | `Flr1` | `Rounding` | `Rounding` | — |
| 16 | `Flr2` | `Rounding` | `Rounding` | — |
| 17 | `Flv1` | `Rounding` | `Rounding` | — |
| 18 | `Flv2` | `Rounding` | `Rounding` | — |
| 19 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 20 | `Gi1` | `Gain` | `Gain` | — |
| 21 | `Gi2` | `Gain` | `Gain` | — |
| 22 | `Icp1` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 23 | `Icp2` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 24 | `Ir1` | `Integrator` | `Integrator` | — |
| 25 | `Ir2` | `Integrator` | `Integrator` | — |
| 26 | `Iv1` | `Integrator` | `Integrator` | — |
| 27 | `Iv2` | `Integrator` | `Integrator` | — |
| 28 | `Kv1` | `Gain` | `Gain` | — |
| 29 | `Kv2` | `Gain` | `Gain` | — |
| 30 | `Lim1` | `Saturate` | `Saturate` | — |
| 31 | `Lim2` | `Saturate` | `Saturate` | — |
| 32 | `PS2S_vc1` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 33 | `PS2S_vc2` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 34 | `Ph1` | `Sum` | `Sum` | — |
| 35 | `Ph2` | `Sum` | `Sum` | — |
| 36 | `Rz1` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 37 | `Rz2` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 38 | `S2PSi1` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 39 | `S2PSi2` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 40 | `Sg1` | `Signum` | `Signum` | — |
| 41 | `Sg2` | `Signum` | `Signum` | — |
| 42 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 43 | `VS_vc1` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 44 | `VS_vc2` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 45 | `Vcl1` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 46 | `Vcl2` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 47 | `log_f1` | `ToWorkspace` | `ToWorkspace` | — |
| 48 | `log_f2` | `ToWorkspace` | `ToWorkspace` | — |
| 49 | `log_pe1` | `ToWorkspace` | `ToWorkspace` | — |
| 50 | `log_pe2` | `ToWorkspace` | `ToWorkspace` | — |
| 51 | `log_ph1` | `ToWorkspace` | `ToWorkspace` | — |
| 52 | `log_ph2` | `ToWorkspace` | `ToWorkspace` | — |
| 53 | `log_vc1` | `ToWorkspace` | `ToWorkspace` | — |
| 54 | `log_vc2` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `C11` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-07 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 2. `C12` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-07 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 3. `C21` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-08 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 4. `C22` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-08 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 5. `Dc1` — `pwl_diode`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Diode`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.pwl_diode` |
| `ComponentPath` | `foundation.electrical.elements.pwl_diode` |
| `ComponentVariants` | `["foundation.electrical.elements.pwl_diode"]` |
| `ComponentVariantNames` | `["pwl_diode"]` |
| `SchemaVersion` | `1` |
| `Vf` | `0.4 V` |
| `Ron` | `1 Ohm` |
| `Goff` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 6. `Dc2` — `pwl_diode`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Diode`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.pwl_diode` |
| `ComponentPath` | `foundation.electrical.elements.pwl_diode` |
| `ComponentVariants` | `["foundation.electrical.elements.pwl_diode"]` |
| `ComponentVariantNames` | `["pwl_diode"]` |
| `SchemaVersion` | `1` |
| `Vf` | `0.4 V` |
| `Ron` | `1 Ohm` |
| `Goff` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 7. `Df1` — `Sum`
- **Library Path:** `Sum`

| Mask / Block Parameter | Value |
|---|---|
| `Inputs` | `+-` |

#### 8. `Df2` — `Sum`
- **Library Path:** `Sum`

| Mask / Block Parameter | Value |
|---|---|
| `Inputs` | `+-` |

#### 9. `Dv1` — `Gain`
- **Library Path:** `Gain`

| Mask / Block Parameter | Value |
|---|---|
| `Gain` | `1/10` |

#### 10. `Dv2` — `Gain`
- **Library Path:** `Gain`

| Mask / Block Parameter | Value |
|---|---|
| `Gain` | `1/15` |

#### 11. `F01` — `Bias`
- **Library Path:** `Bias`

| Mask / Block Parameter | Value |
|---|---|
| `Bias` | `60000` |
| `SaturateOnIntegerOverflow` | `off` |

#### 12. `F02` — `Bias`
- **Library Path:** `Bias`

| Mask / Block Parameter | Value |
|---|---|
| `Bias` | `60000` |
| `SaturateOnIntegerOverflow` | `off` |

#### 13. `FWr1` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_fr1` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 14. `FWr2` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_fr2` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 15. `Flr1` — `Rounding`
- **Library Path:** `Rounding`
- **Parameters:** Default (no custom parameters)

#### 16. `Flr2` — `Rounding`
- **Library Path:** `Rounding`
- **Parameters:** Default (no custom parameters)

#### 17. `Flv1` — `Rounding`
- **Library Path:** `Rounding`
- **Parameters:** Default (no custom parameters)

#### 18. `Flv2` — `Rounding`
- **Library Path:** `Rounding`
- **Parameters:** Default (no custom parameters)

#### 19. `GND` — `reference`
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

#### 20. `Gi1` — `Gain`
- **Library Path:** `Gain`

| Mask / Block Parameter | Value |
|---|---|
| `Gain` | `0.0001` |

#### 21. `Gi2` — `Gain`
- **Library Path:** `Gain`

| Mask / Block Parameter | Value |
|---|---|
| `Gain` | `0.0001` |

#### 22. `Icp1` — `controlled_current`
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

#### 23. `Icp2` — `controlled_current`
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

#### 24. `Ir1` — `Integrator`
- **Library Path:** `Integrator`
- **Parameters:** Default (no custom parameters)

#### 25. `Ir2` — `Integrator`
- **Library Path:** `Integrator`
- **Parameters:** Default (no custom parameters)

#### 26. `Iv1` — `Integrator`
- **Library Path:** `Integrator`
- **Parameters:** Default (no custom parameters)

#### 27. `Iv2` — `Integrator`
- **Library Path:** `Integrator`
- **Parameters:** Default (no custom parameters)

#### 28. `Kv1` — `Gain`
- **Library Path:** `Gain`

| Mask / Block Parameter | Value |
|---|---|
| `Gain` | `20000` |

#### 29. `Kv2` — `Gain`
- **Library Path:** `Gain`

| Mask / Block Parameter | Value |
|---|---|
| `Gain` | `20000` |

#### 30. `Lim1` — `Saturate`
- **Library Path:** `Saturate`

| Mask / Block Parameter | Value |
|---|---|
| `UpperLimit` | `140000` |
| `LowerLimit` | `60000` |

#### 31. `Lim2` — `Saturate`
- **Library Path:** `Saturate`

| Mask / Block Parameter | Value |
|---|---|
| `UpperLimit` | `140000` |
| `LowerLimit` | `60000` |

#### 32. `PS2S_vc1` — `PS-Simulink Converter`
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

#### 33. `PS2S_vc2` — `PS-Simulink Converter`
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

#### 34. `Ph1` — `Sum`
- **Library Path:** `Sum`

| Mask / Block Parameter | Value |
|---|---|
| `Inputs` | `+-` |

#### 35. `Ph2` — `Sum`
- **Library Path:** `Sum`

| Mask / Block Parameter | Value |
|---|---|
| `Inputs` | `+-` |

#### 36. `Rz1` — `resistor`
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

#### 37. `Rz2` — `resistor`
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

#### 38. `S2PSi1` — `Simulink-PS Converter`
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

#### 39. `S2PSi2` — `Simulink-PS Converter`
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

#### 40. `Sg1` — `Signum`
- **Library Path:** `Signum`
- **Parameters:** Default (no custom parameters)

#### 41. `Sg2` — `Signum`
- **Library Path:** `Signum`
- **Parameters:** Default (no custom parameters)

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

#### 43. `VS_vc1` — `voltage`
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

#### 44. `VS_vc2` — `voltage`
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

#### 45. `Vcl1` — `dc_voltage`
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
| `v0` | `4.6 V` |

#### 46. `Vcl2` — `dc_voltage`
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
| `v0` | `4.6 V` |

#### 47. `log_f1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `f1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 48. `log_f2` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `f2` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 49. `log_pe1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `pe1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 50. `log_pe2` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `pe2` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 51. `log_ph1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ph1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 52. `log_ph2` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ph2` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 53. `log_vc1` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vc1` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 54. `log_vc2` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vc2` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Dc2 [n]` ↔ `Vcl2 [p]`
2. Connect `VS_vc2 [p]` ↔ `Rz2 [p]`, `Dc2 [p]`, `C22 [p]`, `Icp2 [head]`
3. Connect `GND [V]` ↔ `Solver [rconn:1]`, `VS_vc1 [n]`, `VS_vc2 [n]`, `Icp1 [tail]`, `Vcl1 [n]`, `C11 [n]`, `Icp2 [tail]`, `C12 [n]`, `C22 [n]`, `C21 [n]`, `Vcl2 [n]`
4. Connect `VS_vc1 [p]` ↔ `Rz1 [p]`, `Dc1 [p]`, `C21 [p]`, `Icp1 [head]`
5. Connect `VS_vc1 [V]` ↔ `PS2S_vc1 [lconn:1]`
6. Connect `VS_vc2 [V]` ↔ `PS2S_vc2 [lconn:1]`
7. Connect `Dc1 [n]` ↔ `Vcl1 [p]`
8. Connect `Rz1 [n]` ↔ `C11 [p]`
9. Connect `Rz2 [n]` ↔ `C12 [p]`
10. Connect `S2PSi1 [rconn:1]` ↔ `Icp1 [iT]`
11. Connect `S2PSi2 [rconn:1]` ↔ `Icp2 [iT]`

### Signal (Simulink) Connections

1. Route `Lim2 [out:1]` → `Iv2 [in:1]`, `log_f2 [in:1]`
2. Route `Dv1 [out:1]` → `Ph1 [in:2]`, `Flv1 [in:1]`
3. Route `Ir2 [out:1]` → `Ph2 [in:1]`, `Flr2 [in:1]`
4. Route `Gi2 [out:1]` → `S2PSi2 [in:1]`
5. Route `PS2S_vc1 [out:1]` → `log_vc1 [in:1]`, `Kv1 [in:1]`
6. Route `PS2S_vc2 [out:1]` → `log_vc2 [in:1]`, `Kv2 [in:1]`
7. Route `Dv2 [out:1]` → `Ph2 [in:2]`, `Flv2 [in:1]`
8. Route `Kv2 [out:1]` → `F02 [in:1]`
9. Route `Kv1 [out:1]` → `F01 [in:1]`
10. Route `F01 [out:1]` → `Lim1 [in:1]`
11. Route `F02 [out:1]` → `Lim2 [in:1]`
12. Route `Lim1 [out:1]` → `Iv1 [in:1]`, `log_f1 [in:1]`
13. Route `Flv2 [out:1]` → `Df2 [in:2]`
14. Route `FWr1 [out:1]` → `Ir1 [in:1]`
15. Route `Iv1 [out:1]` → `Dv1 [in:1]`
16. Route `Flr2 [out:1]` → `Df2 [in:1]`
17. Route `Iv2 [out:1]` → `Dv2 [in:1]`
18. Route `FWr2 [out:1]` → `Ir2 [in:1]`
19. Route `Ir1 [out:1]` → `Ph1 [in:1]`, `Flr1 [in:1]`
20. Route `Flr1 [out:1]` → `Df1 [in:1]`
21. Route `Df1 [out:1]` → `Sg1 [in:1]`, `log_pe1 [in:1]`
22. Route `Flv1 [out:1]` → `Df1 [in:2]`
23. Route `Ph1 [out:1]` → `log_ph1 [in:1]`
24. Route `Ph2 [out:1]` → `log_ph2 [in:1]`
25. Route `Df2 [out:1]` → `Sg2 [in:1]`, `log_pe2 [in:1]`
26. Route `Sg2 [out:1]` → `Gi2 [in:1]`
27. Route `Sg1 [out:1]` → `Gi1 [in:1]`
28. Route `Gi1 [out:1]` → `S2PSi1 [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q13_49_pll_lock_range.slx');
out = sim('q13_49_pll_lock_range');
```

![Waveform for q13_49_pll_lock_range](../../../../diagrams/waveforms/q13_49.png)
