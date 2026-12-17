# Q10.31 — q10_31_package_ground_bounce

- **Topic:** T10.7 Logic Pathology: Ground Bounce, Ringing and Floating Inputs
- **Circuit / Question:** Eight outputs of one logic package switch HIGH → LOW together into 30 pF each. A ninth output of the same package, sitting LOW, clocks a downstream counter falsely. How?
- **Simulink Model File:** [`q10_31_package_ground_bounce.slx`](../../../../simulations/models/q10_31_package_ground_bounce.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch10.m`](../../../../simulations/make_waveforms_ch10.m) (`q31`)
- **Reference Waveform:** [`q10_31.png`](../../../../diagrams/waveforms/q10_31.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `2.5e-08` |
| `MaxStep` | `1e-11` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_in` | `FromWorkspace` | `VariableName` | `u_in` |
| `FW_in` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `VDD` | `dc_voltage` | `BlockRotation` | `270` |
| `VDD` | `dc_voltage` | `BlockMirror` | `on` |
| `VDD` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `VDD` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `VDD` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `VDD` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `VDD` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `VDD` | `dc_voltage` | `SchemaVersion` | `1` |
| `VDD` | `dc_voltage` | `v0` | `3.3 V` |
| `V_in` | `controlled_voltage` | `BlockRotation` | `270` |
| `V_in` | `controlled_voltage` | `BlockMirror` | `on` |
| `V_in` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `V_in` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `V_in` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `V_in` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `V_in` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `V_in` | `controlled_voltage` | `SchemaVersion` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (82 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `CLa1` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `CLa2` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `CLa3` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 4 | `CLa4` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 5 | `CLa5` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 6 | `CLa6` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 7 | `CLa7` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 8 | `CLa8` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 9 | `CLb1` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 10 | `CLb2` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 11 | `CLb3` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 12 | `CLb4` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 13 | `CLb5` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 14 | `CLb6` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 15 | `CLb7` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 16 | `CLb8` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 17 | `Cgia` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 18 | `Cgib` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 19 | `Cqa` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 20 | `Cqb` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 21 | `FW_in` | `FromWorkspace` | `FromWorkspace` | — |
| 22 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 23 | `Lga` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 24 | `Lgb` | `inductor` | `fl_lib/Electrical/Electrical Elements/Inductor` | `p`, `n` |
| 25 | `MNa1` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 26 | `MNa2` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 27 | `MNa3` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 28 | `MNa4` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 29 | `MNa5` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 30 | `MNa6` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 31 | `MNa7` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 32 | `MNa8` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 33 | `MNb1` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 34 | `MNb2` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 35 | `MNb3` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 36 | `MNb4` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 37 | `MNb5` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 38 | `MNb6` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 39 | `MNb7` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 40 | `MNb8` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 41 | `MNqa` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 42 | `MNqb` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `G`, `D`, `S` |
| 43 | `MPa1` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 44 | `MPa2` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 45 | `MPa3` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 46 | `MPa4` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 47 | `MPa5` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 48 | `MPa6` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 49 | `MPa7` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 50 | `MPa8` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 51 | `MPb1` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 52 | `MPb2` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 53 | `MPb3` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 54 | `MPb4` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 55 | `MPb5` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 56 | `MPb6` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 57 | `MPb7` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 58 | `MPb8` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 59 | `MPqa` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 60 | `MPqb` | `Simscape variant` | `ee_lib/Semiconductors & Converters/P-Channel MOSFET` | `G`, `S`, `D` |
| 61 | `PS2S_gia` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 62 | `PS2S_gib` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 63 | `PS2S_oa` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 64 | `PS2S_ob` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 65 | `PS2S_qa` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 66 | `PS2S_qb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 67 | `S2PS_in` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 68 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 69 | `VDD` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 70 | `VS_gia` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 71 | `VS_gib` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 72 | `VS_oa` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 73 | `VS_ob` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 74 | `VS_qa` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 75 | `VS_qb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 76 | `V_in` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 77 | `log_gia` | `ToWorkspace` | `ToWorkspace` | — |
| 78 | `log_gib` | `ToWorkspace` | `ToWorkspace` | — |
| 79 | `log_oa` | `ToWorkspace` | `ToWorkspace` | — |
| 80 | `log_ob` | `ToWorkspace` | `ToWorkspace` | — |
| 81 | `log_qa` | `ToWorkspace` | `ToWorkspace` | — |
| 82 | `log_qb` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `CLa1` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `3e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 2. `CLa2` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `3e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 3. `CLa3` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `3e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 4. `CLa4` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `3e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 5. `CLa5` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `3e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 6. `CLa6` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `3e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 7. `CLa7` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `3e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 8. `CLa8` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `3e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 9. `CLb1` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `3e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 10. `CLb2` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `3e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 11. `CLb3` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `3e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 12. `CLb4` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `3e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 13. `CLb5` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `3e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 14. `CLb6` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `3e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 15. `CLb7` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `3e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 16. `CLb8` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `3e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 17. `Cgia` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `2e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 18. `Cgib` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `2e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 19. `Cqa` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 20. `Cqb` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 21. `FW_in` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_in` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 22. `GND` — `reference`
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

#### 23. `Lga` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `5e-09 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_specify` | `on` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 24. `Lgb` — `inductor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Inductor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.inductor` |
| `ComponentPath` | `foundation.electrical.elements.inductor` |
| `ComponentVariants` | `["foundation.electrical.elements.inductor"]` |
| `ComponentVariantNames` | `["inductor"]` |
| `SchemaVersion` | `1` |
| `l` | `1.6667e-09 H` |
| `r` | `0 Ohm` |
| `g` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `i_L_specify` | `on` |
| `i_L_priority` | `High` |
| `i_L` | `0 A` |

#### 25. `MNa1` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `0.0066667 A` |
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

#### 26. `MNa2` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `0.0066667 A` |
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

#### 27. `MNa3` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `0.0066667 A` |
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

#### 28. `MNa4` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `0.0066667 A` |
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

#### 29. `MNa5` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `0.0066667 A` |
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

#### 30. `MNa6` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `0.0066667 A` |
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

#### 31. `MNa7` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `0.0066667 A` |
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

#### 32. `MNa8` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `0.0066667 A` |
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

#### 33. `MNb1` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `0.0066667 A` |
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

#### 34. `MNb2` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `0.0066667 A` |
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

#### 35. `MNb3` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `0.0066667 A` |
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

#### 36. `MNb4` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `0.0066667 A` |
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

#### 37. `MNb5` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `0.0066667 A` |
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

#### 38. `MNb6` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `0.0066667 A` |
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

#### 39. `MNb7` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `0.0066667 A` |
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

#### 40. `MNb8` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `0.0066667 A` |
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

#### 41. `MNqa` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `0.0066667 A` |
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

#### 42. `MNqb` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `0.0066667 A` |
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

#### 43. `MPa1` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `-0.0066667 A` |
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

#### 44. `MPa2` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `-0.0066667 A` |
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

#### 45. `MPa3` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `-0.0066667 A` |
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

#### 46. `MPa4` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `-0.0066667 A` |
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

#### 47. `MPa5` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `-0.0066667 A` |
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

#### 48. `MPa6` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `-0.0066667 A` |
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

#### 49. `MPa7` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `-0.0066667 A` |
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

#### 50. `MPa8` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `-0.0066667 A` |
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

#### 51. `MPb1` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `-0.0066667 A` |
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

#### 52. `MPb2` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `-0.0066667 A` |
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

#### 53. `MPb3` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `-0.0066667 A` |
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

#### 54. `MPb4` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `-0.0066667 A` |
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

#### 55. `MPb5` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `-0.0066667 A` |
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

#### 56. `MPb6` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `-0.0066667 A` |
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

#### 57. `MPb7` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `-0.0066667 A` |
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

#### 58. `MPb8` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `-0.0066667 A` |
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

#### 59. `MPqa` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `-0.0066667 A` |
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

#### 60. `MPqb` — `Simscape variant`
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
| `Rds` | `15 Ohm` |
| `Id` | `-0.0066667 A` |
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

#### 61. `PS2S_gia` — `PS-Simulink Converter`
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

#### 62. `PS2S_gib` — `PS-Simulink Converter`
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

#### 63. `PS2S_oa` — `PS-Simulink Converter`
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

#### 64. `PS2S_ob` — `PS-Simulink Converter`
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

#### 65. `PS2S_qa` — `PS-Simulink Converter`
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

#### 66. `PS2S_qb` — `PS-Simulink Converter`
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

#### 67. `S2PS_in` — `Simulink-PS Converter`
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

#### 68. `Solver` — `Solver Configuration`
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

#### 69. `VDD` — `dc_voltage`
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

#### 70. `VS_gia` — `voltage`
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

#### 71. `VS_gib` — `voltage`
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

#### 72. `VS_oa` — `voltage`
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

#### 73. `VS_ob` — `voltage`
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

#### 74. `VS_qa` — `voltage`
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

#### 75. `VS_qb` — `voltage`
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

#### 76. `V_in` — `controlled_voltage`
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

#### 77. `log_gia` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `gia` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 78. `log_gib` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `gib` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 79. `log_oa` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `oa` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 80. `log_ob` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ob` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 81. `log_qa` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `qa` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 82. `log_qb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `qb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `GND [V]`
2. Connect `S2PS_in [rconn:1]` ↔ `V_in [vT]`
3. Connect `MPa1 [G]` ↔ `V_in [p]`
4. Connect `MPa1 [D]` ↔ `VDD [p]`
5. Connect `MPa1 [S]` ↔ `CLa1 [p]`
6. Connect `MPqa [S]` ↔ `Cqa [p]`
7. Connect `VS_qa [V]` ↔ `PS2S_qa [lconn:1]`
8. Connect `VS_gia [V]` ↔ `PS2S_gia [lconn:1]`
9. Connect `VS_oa [V]` ↔ `PS2S_oa [lconn:1]`
10. Connect `MPb1 [S]` ↔ `CLb1 [p]`
11. Connect `MPqb [S]` ↔ `Cqb [p]`
12. Connect `VS_qb [V]` ↔ `PS2S_qb [lconn:1]`
13. Connect `VS_gib [V]` ↔ `PS2S_gib [lconn:1]`
14. Connect `VS_ob [V]` ↔ `PS2S_ob [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_in [out:1]` → `S2PS_in [in:1]`
2. Route `PS2S_qa [out:1]` → `log_qa [in:1]`
3. Route `PS2S_gia [out:1]` → `log_gia [in:1]`
4. Route `PS2S_oa [out:1]` → `log_oa [in:1]`
5. Route `PS2S_qb [out:1]` → `log_qb [in:1]`
6. Route `PS2S_gib [out:1]` → `log_gib [in:1]`
7. Route `PS2S_ob [out:1]` → `log_ob [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q10_31_package_ground_bounce.slx');
out = sim('q10_31_package_ground_bounce');
```

![Waveform for q10_31_package_ground_bounce](../../../../diagrams/waveforms/q10_31.png)
