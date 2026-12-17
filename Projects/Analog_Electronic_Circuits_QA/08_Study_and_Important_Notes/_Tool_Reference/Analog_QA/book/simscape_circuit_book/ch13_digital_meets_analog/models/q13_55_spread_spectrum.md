# Q13.55 — q13_55_spread_spectrum

- **Circuit / Question:** Spread-spectrum switching: 500 kHz buck with fixed vs PRBS-dithered (+/-5 %) frequency; input-current spectrum
- **Simulink Model File:** [`q13_55_spread_spectrum.slx`](../../../../simulations/models/q13_55_spread_spectrum.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch13.m`](../../../../simulations/make_waveforms_ch13.m) (`q55`)
- **Reference Waveform:** [`q13_55.png`](../../../../diagrams/waveforms/q13_55.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.002` |
| `MaxStep` | `2e-8` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_ga` | `FromWorkspace` | `VariableName` | `u_ga` |
| `FW_ga` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_gb` | `FromWorkspace` | `VariableName` | `u_gb` |
| `FW_gb` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Vba` | `dc_voltage` | `BlockRotation` | `270` |
| `Vba` | `dc_voltage` | `BlockMirror` | `on` |
| `Vba` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vba` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vba` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vba` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vba` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vba` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vba` | `dc_voltage` | `v0` | `12 V` |
| `Vbb` | `dc_voltage` | `BlockRotation` | `270` |
| `Vbb` | `dc_voltage` | `BlockMirror` | `on` |
| `Vbb` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vbb` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vbb` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vbb` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vbb` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vbb` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vbb` | `dc_voltage` | `v0` | `12 V` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_vac` | `Vac:R1` | `[t vrms*sqrt(2)*sin(2*pi*50*t)]` | `V` |
| `u_vs` | `Vs:R1` | `[t 230*sqrt(2)*sin(2*pi*50*t)]` | `V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (30 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Cna` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Cnb` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `Coa` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 4 | `Cob` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 5 | `Da` | `pwl_diode` | `fl_lib/Electrical/Electrical Elements/Diode` | `p`, `n` |
| 6 | `Db` | `pwl_diode` | `fl_lib/Electrical/Electrical Elements/Diode` | `p`, `n` |
| 7 | `FW_ga` | `FromWorkspace` | `FromWorkspace` | — |
| 8 | `FW_gb` | `FromWorkspace` | `FromWorkspace` | — |
| 9 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 10 | `IS_ia` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 11 | `IS_ib` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 12 | `Lna` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 13 | `Lnb` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 14 | `Loa` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 15 | `Lob` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 16 | `PS2S_ia` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 17 | `PS2S_ib` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 18 | `Rla` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 19 | `Rlb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 20 | `Rna` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 21 | `Rnb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 22 | `S2PS_ga` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 23 | `S2PS_gb` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 24 | `Sa` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 25 | `Sb` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 26 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 27 | `Vba` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 28 | `Vbb` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 29 | `log_ia` | `ToWorkspace` | `ToWorkspace` | — |
| 30 | `log_ib` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Cna` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `10e-6 F` |
| `r` | `0.01 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `12 V` |

#### 2. `Cnb` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `10e-6 F` |
| `r` | `0.01 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `12 V` |

#### 3. `Coa` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `47e-6 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `5 V` |

#### 4. `Cob` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `47e-6 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `5 V` |

#### 5. `Da` — `pwl_diode`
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
| `Ron` | `0.02 Ohm` |
| `Goff` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 6. `Db` — `pwl_diode`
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
| `Ron` | `0.02 Ohm` |
| `Goff` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 7. `FW_ga` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_ga` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 8. `FW_gb` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_gb` |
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

#### 10. `IS_ia` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 11. `IS_ib` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 12. `Lna` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `1e-6 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 13. `Lnb` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `1e-6 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 14. `Loa` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `10e-6 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_specify` | `on` |
| `i_L_priority` | `High` |
| `i_L` | `1 A` |

#### 15. `Lob` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `10e-6 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_specify` | `on` |
| `i_L_priority` | `High` |
| `i_L` | `1 A` |

#### 16. `PS2S_ia` — `PS-Simulink Converter`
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

#### 17. `PS2S_ib` — `PS-Simulink Converter`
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

#### 18. `Rla` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `5 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 19. `Rlb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `5 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 20. `Rna` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `0.05 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 21. `Rnb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `0.05 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 22. `S2PS_ga` — `Simulink-PS Converter`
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
| `Unit` | `1` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 23. `S2PS_gb` — `Simulink-PS Converter`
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
| `Unit` | `1` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 24. `Sa` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `0.02 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 25. `Sb` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `0.02 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 26. `Solver` — `Solver Configuration`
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

#### 27. `Vba` — `dc_voltage`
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

#### 28. `Vbb` — `dc_voltage`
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

#### 29. `log_ia` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ia` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 30. `log_ib` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ib` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Db [n]` ↔ `Sb [n]`, `Lob [p]`
2. Connect `Rlb [n]` ↔ `Solver [rconn:1]`, `Vbb [n]`, `Vba [n]`, `GND [V]`, `Cna [n]`, `Coa [n]`, `Rla [n]`, `Cnb [n]`, `Cob [n]`, `Da [p]`, `Db [p]`
3. Connect `S2PS_gb [rconn:1]` ↔ `Sb [vT]`
4. Connect `Vbb [p]` ↔ `IS_ib [p]`
5. Connect `Vba [p]` ↔ `IS_ia [p]`
6. Connect `Da [n]` ↔ `Loa [p]`, `Sa [n]`
7. Connect `S2PS_ga [rconn:1]` ↔ `Sa [vT]`
8. Connect `IS_ib [I]` ↔ `PS2S_ib [lconn:1]`
9. Connect `IS_ib [n]` ↔ `Rnb [p]`
10. Connect `Loa [n]` ↔ `Coa [p]`, `Rla [p]`
11. Connect `Lob [n]` ↔ `Rlb [p]`, `Cob [p]`
12. Connect `IS_ia [I]` ↔ `PS2S_ia [lconn:1]`
13. Connect `IS_ia [n]` ↔ `Rna [p]`
14. Connect `Sb [p]` ↔ `Cnb [p]`, `Lnb [n]`
15. Connect `Sa [p]` ↔ `Lna [n]`, `Cna [p]`
16. Connect `Rnb [n]` ↔ `Lnb [p]`
17. Connect `Rna [n]` ↔ `Lna [p]`

### Signal (Simulink) Connections

1. Route `FW_gb [out:1]` → `S2PS_gb [in:1]`
2. Route `FW_ga [out:1]` → `S2PS_ga [in:1]`
3. Route `PS2S_ia [out:1]` → `log_ia [in:1]`
4. Route `PS2S_ib [out:1]` → `log_ib [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q13_55_spread_spectrum.slx');
out = sim('q13_55_spread_spectrum');
```

![Waveform for q13_55_spread_spectrum](../../../../diagrams/waveforms/q13_55.png)
