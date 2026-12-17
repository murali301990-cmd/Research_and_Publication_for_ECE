# Q13.53 — q13_53_prbs_eye

- **Circuit / Question:** 1 Gb/s link over a lossy trace: eye diagram with PRBS7 vs a 1010 clock pattern
- **Simulink Model File:** [`q13_53_prbs_eye.slx`](../../../../simulations/models/q13_53_prbs_eye.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch13.m`](../../../../simulations/make_waveforms_ch13.m) (`q53`)
- **Reference Waveform:** [`q13_53.png`](../../../../diagrams/waveforms/q13_53.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `1.056e-07` |
| `MaxStep` | `4e-12` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_da` | `FromWorkspace` | `VariableName` | `u_da` |
| `FW_da` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_db` | `FromWorkspace` | `VariableName` | `u_db` |
| `FW_db` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Vda` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vda` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vda` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vda` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vda` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vda` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vda` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vda` | `controlled_voltage` | `SchemaVersion` | `1` |
| `Vdb` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vdb` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vdb` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vdb` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vdb` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vdb` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vdb` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vdb` | `controlled_voltage` | `SchemaVersion` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (54 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Ct1a` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Ct1b` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `Ct2a` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 4 | `Ct2b` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 5 | `Ct3a` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 6 | `Ct3b` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 7 | `Ct4a` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 8 | `Ct4b` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 9 | `Ct5a` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 10 | `Ct5b` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 11 | `Ct6a` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 12 | `Ct6b` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 13 | `FW_da` | `FromWorkspace` | `FromWorkspace` | — |
| 14 | `FW_db` | `FromWorkspace` | `FromWorkspace` | — |
| 15 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 16 | `Lt1a` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 17 | `Lt1b` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 18 | `Lt2a` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 19 | `Lt2b` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 20 | `Lt3a` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 21 | `Lt3b` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 22 | `Lt4a` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 23 | `Lt4b` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 24 | `Lt5a` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 25 | `Lt5b` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 26 | `Lt6a` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 27 | `Lt6b` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 28 | `PS2S_ra` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 29 | `PS2S_rb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 30 | `Rla` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 31 | `Rlb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 32 | `Rsa` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 33 | `Rsb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 34 | `Rt1a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 35 | `Rt1b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 36 | `Rt2a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 37 | `Rt2b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 38 | `Rt3a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 39 | `Rt3b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 40 | `Rt4a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 41 | `Rt4b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 42 | `Rt5a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 43 | `Rt5b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 44 | `Rt6a` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 45 | `Rt6b` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 46 | `S2PS_da` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 47 | `S2PS_db` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 48 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 49 | `VS_ra` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 50 | `VS_rb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 51 | `Vda` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 52 | `Vdb` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 53 | `log_ra` | `ToWorkspace` | `ToWorkspace` | — |
| 54 | `log_rb` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Ct1a` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.6e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 2. `Ct1b` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.6e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 3. `Ct2a` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.6e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 4. `Ct2b` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.6e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 5. `Ct3a` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.6e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 6. `Ct3b` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.6e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 7. `Ct4a` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.6e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 8. `Ct4b` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.6e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 9. `Ct5a` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.6e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 10. `Ct5b` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.6e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 11. `Ct6a` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.6e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 12. `Ct6b` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `0.6e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 13. `FW_da` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_da` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 14. `FW_db` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_db` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 15. `GND` — `reference`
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

#### 16. `Lt1a` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `1.5e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 17. `Lt1b` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `1.5e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 18. `Lt2a` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `1.5e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 19. `Lt2b` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `1.5e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 20. `Lt3a` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `1.5e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 21. `Lt3b` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `1.5e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 22. `Lt4a` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `1.5e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 23. `Lt4b` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `1.5e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 24. `Lt5a` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `1.5e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 25. `Lt5b` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `1.5e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 26. `Lt6a` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `1.5e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 27. `Lt6b` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `1.5e-9 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 28. `PS2S_ra` — `PS-Simulink Converter`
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

#### 29. `PS2S_rb` — `PS-Simulink Converter`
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

#### 30. `Rla` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `50 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 31. `Rlb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `50 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 32. `Rsa` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `50 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 33. `Rsb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `50 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 34. `Rt1a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `15 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 35. `Rt1b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `15 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 36. `Rt2a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `15 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 37. `Rt2b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `15 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 38. `Rt3a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `15 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 39. `Rt3b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `15 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 40. `Rt4a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `15 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 41. `Rt4b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `15 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 42. `Rt5a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `15 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 43. `Rt5b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `15 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 44. `Rt6a` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `15 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 45. `Rt6b` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `15 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 46. `S2PS_da` — `Simulink-PS Converter`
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

#### 47. `S2PS_db` — `Simulink-PS Converter`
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

#### 48. `Solver` — `Solver Configuration`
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

#### 49. `VS_ra` — `voltage`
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

#### 50. `VS_rb` — `voltage`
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

#### 51. `Vda` — `controlled_voltage`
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

#### 52. `Vdb` — `controlled_voltage`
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

#### 53. `log_ra` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ra` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 54. `log_rb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `rb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Vdb [p]` ↔ `Rsb [p]`
2. Connect `S2PS_db [rconn:1]` ↔ `Vdb [vT]`
3. Connect `S2PS_da [rconn:1]` ↔ `Vda [vT]`
4. Connect `Lt5b [n]` ↔ `Ct5b [p]`, `Rt6b [p]`
5. Connect `Lt3a [n]` ↔ `Ct3a [p]`, `Rt4a [p]`
6. Connect `GND [V]` ↔ `Solver [rconn:1]`, `Vda [n]`, `Vdb [n]`, `VS_rb [n]`, `Ct1a [n]`, `Ct2a [n]`, `Ct4a [n]`, `Ct5a [n]`, `Ct6a [n]`, `Rla [n]`, `VS_ra [n]`, `Ct1b [n]`, `Ct3a [n]`, `Ct2b [n]`, `Ct5b [n]`, `Ct4b [n]`, `Rlb [n]`, `Ct3b [n]`, `Ct6b [n]`
7. Connect `Lt4b [n]` ↔ `Ct4b [p]`, `Rt5b [p]`
8. Connect `VS_ra [V]` ↔ `PS2S_ra [lconn:1]`
9. Connect `Rt5a [n]` ↔ `Lt5a [p]`
10. Connect `VS_rb [V]` ↔ `PS2S_rb [lconn:1]`
11. Connect `Rt2b [n]` ↔ `Lt2b [p]`
12. Connect `Vda [p]` ↔ `Rsa [p]`
13. Connect `Rt5b [n]` ↔ `Lt5b [p]`
14. Connect `VS_ra [p]` ↔ `Ct6a [p]`, `Rla [p]`, `Lt6a [n]`
15. Connect `VS_rb [p]` ↔ `Rlb [p]`, `Lt6b [n]`, `Ct6b [p]`
16. Connect `Rt2a [n]` ↔ `Lt2a [p]`
17. Connect `Rt1b [n]` ↔ `Lt1b [p]`
18. Connect `Rsb [n]` ↔ `Rt1b [p]`
19. Connect `Rt1a [n]` ↔ `Lt1a [p]`
20. Connect `Rsa [n]` ↔ `Rt1a [p]`
21. Connect `Rt6b [n]` ↔ `Lt6b [p]`
22. Connect `Lt1b [n]` ↔ `Ct1b [p]`, `Rt2b [p]`
23. Connect `Lt1a [n]` ↔ `Ct1a [p]`, `Rt2a [p]`
24. Connect `Lt2b [n]` ↔ `Ct2b [p]`, `Rt3b [p]`
25. Connect `Lt2a [n]` ↔ `Ct2a [p]`, `Rt3a [p]`
26. Connect `Rt3b [n]` ↔ `Lt3b [p]`
27. Connect `Rt3a [n]` ↔ `Lt3a [p]`
28. Connect `Lt4a [n]` ↔ `Ct4a [p]`, `Rt5a [p]`
29. Connect `Lt3b [n]` ↔ `Ct3b [p]`, `Rt4b [p]`
30. Connect `Rt4b [n]` ↔ `Lt4b [p]`
31. Connect `Rt4a [n]` ↔ `Lt4a [p]`
32. Connect `Lt5a [n]` ↔ `Ct5a [p]`, `Rt6a [p]`
33. Connect `Rt6a [n]` ↔ `Lt6a [p]`

### Signal (Simulink) Connections

1. Route `FW_db [out:1]` → `S2PS_db [in:1]`
2. Route `FW_da [out:1]` → `S2PS_da [in:1]`
3. Route `PS2S_ra [out:1]` → `log_ra [in:1]`
4. Route `PS2S_rb [out:1]` → `log_rb [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q13_53_prbs_eye.slx');
out = sim('q13_53_prbs_eye');
```

![Waveform for q13_53_prbs_eye](../../../../diagrams/waveforms/q13_53.png)
