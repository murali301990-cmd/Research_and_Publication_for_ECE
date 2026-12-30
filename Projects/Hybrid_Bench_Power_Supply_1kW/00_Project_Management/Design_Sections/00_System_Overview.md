# Section 0: System Overview & Hierarchical Control Architecture

> **Read the tested guide first:** `08_Study_and_Important_Notes/PDF/HBPS_S0_System_Overview_RevA.pdf`. Where this draft differs, the guide and `HBPS_Parameter_Register.csv` hold. Decided on 2026-12-29: one controller (D2 not used) and every Tier 1 trip stops everything (D3 not used).

**Status:** Section 0 approved on 2026-12-29 (tested guide). This file is the earlier draft A, calculated by hand and by script.
**Numbers:** [section0_numbers.py](../../02_Simulations_and_Calculations/Python/section0_numbers.py) prints every figure used here.
**Source of the requirements:** [Master_Prompt.md](../Master_Prompt.md). Original flowcharts: [Prompt_1_Baseline_and_Flowcharts.md](../Prompt_1_Baseline_and_Flowcharts.md).

> **How to read the marks.** "Spec" is your number, unchanged. "Proposed" is a change or an added value that needs your yes; all of them are listed in [0.5](#05-decisions-waiting-for-you).

## 0.1 System Power-Flow Block Diagram

```mermaid
flowchart LR
    AC["Mains<br/>85-265 V AC"] --> EMI["EMI filter,<br/>surge, inrush"] --> PFC["Stage 1<br/>CCM PFC 65 kHz"] --> B400(["VBUS400<br/>400 V DC"])
    B400 --> LLC["Stage 2<br/>Half-bridge LLC<br/>100-250 kHz"]
    LLC -->|"3 kVrms isolation"| B48(["VBUS48<br/>48 V DC"])
    B48 --> CHG["Stage 3<br/>Pack charger"] --> PACK["16S LiFePO4<br/>40-58.4 V"]
    PACK --> ORF["Discharge FETs<br/>held off on grid"] --> B48
    B48 --> PRE["Stage 4<br/>4-switch buck-boost<br/>130 kHz"] --> LIN["Linear stage<br/>or bypass"] --> OUT["Bench output<br/>0-60 V, 0-20 A"]
    B48 --> AUX["Stage 5<br/>Isolated aux"] --> R["+/-15 V 1.5 A<br/>5 V / 3.3 V 5 A"]
    B48 --> PD["Stage 5<br/>USB-C PD 100 W"]
    B400 --> BP["AUX_P bias<br/>flyback"]
    PACK --> BS["AUX_S bias"]
    BP -->|"isolated winding"| BS
```

### Power budget at the 48 V bus

Assumed efficiencies, to be replaced by calculated ones in each stage's section: bench 94 %, aux 87 %, USB-PD 95 %, charger 95 %, LLC 96 %, PFC 95 %.

| Load | Output power | Input power, $P_{in} = P_{out}/\eta$ |
|---|---|---|
| Bench channel | 600 W | 600 / 0.94 = 638.3 W |
| ±15 V and 5 V / 3.3 V | 2 × 15 × 1.5 + 5 × 5 = 70 W | 70 / 0.87 = 80.5 W |
| USB-PD | 100 W | 100 / 0.95 = 105.3 W |
| **Total at 48 V** | 770 W | **824.0 W**, or 824.0 / 48 = **17.2 A** |
| **Left for charging** | | 1000 − 824.0 = **176 W** |

- **Charging at full load:** 176 × 0.95 = 167 W into the pack, or 3.0 A at 55.2 V.
- **Add-On 3A needs a correction (proposed).** $P_{chg} = 1000 - P_{bench} - P_{aux}$ with *output* powers gives 230 W, which overloads the LLC by 54 W. Use power measured *at the 48 V bus*, then limit it to the pack's charge rating.
- **On battery:** 824 / 51.2 = 16.1 A nominal and 824 / 40 = 20.6 A at the lowest pack voltage. Ideal run time at full load is 37 min for 10 Ah and 75 min for 20 Ah.

### Mains side

$P_{400} = 1000/0.96 = 1042\ \text{W}$, $P_{in} = 1042/0.95 = 1096\ \text{W}$, $I_{in} = P_{in}/(V_{ac}\cdot PF)$ with PF = 0.99.

| Mains | Current (RMS) |
|---|---|
| 85 V | 13.0 A |
| 120 V | 9.2 A |
| 230 V | 4.8 A |

**Carry forward to Section 1:** 13.0 A is above the 10 A IEC rating of a common C14 inlet. Either fit a C20 inlet or reduce power at low line.

## 0.2 Four-Tier Logic Hierarchy

| Tier | Job | Runs in | Time budget | May it turn a stage on? |
|---|---|---|---|---|
| 1A | Fast trips: PWM overcurrent, shoot-through interlock, bus and output overvoltage detect | Comparators, `74LVC` logic, PWM trip inputs | < 500 ns (Spec) | No, only off |
| 1B | Independent slower hardware: pack short-circuit, cell cut-off, crowbar, output relay | Comparator latch, BMS front end, relay | Microseconds to about 10 ms | No, only off |
| 2 | Sequencing, grid or battery choice, charger power, fault log | 1 kHz task | 1 ms | Yes, only if Tier 1 allows |
| 3 | Current and voltage loops, CC/CV/CP selection | 65 kHz and 6.5 kHz interrupts | 15.38 µs and 153.8 µs | No, sets duty only |
| 4 | eFuse, list mode, triggers, fan, telemetry | Background and 1 kHz task | ≥ 1 ms | No, requests through Tier 2 |

**Rule:** a lower tier number always wins. Firmware can request; hardware decides.

**Why Tier 1 is split (proposed).** Not every hardware protection can meet 500 ns. TI specifies the BQ76952 short-circuit delay as either "fastest" or 15 to 450 µs in 15 µs steps [6], and a relay needs milliseconds. Your Prot 3.2, a comparator latch under 10 µs, is the right solution for the pack.

### Tier 1A latency allocation

These are design allocations. Each will be checked against a datasheet when the part is chosen.

| Step | Allocation |
|---|---|
| Sense filter | 100 ns |
| Comparator | 10 ns |
| Logic and isolator | 30 ns |
| PWM trip path (asynchronous) | 50 ns |
| Gate driver | 50 ns |
| MOSFET turn-off | 100 ns |
| **Total** | **340 ns** |

A fault that is present at turn-on is not seen until blanking ends, so blanking must be added:

- Longest blanking that still meets 500 ns: 500 − 340 = **160 ns**.
- With the specified 0–2 µs blanking: 340 + 2000 = **2340 ns**, which misses the limit.
- At the 265 V mains peak the PFC switch is on for only (1 − 374.8/400) × 15.38 = **0.97 µs**, so 2 µs of blanking would hide the whole pulse.

Proposed: **LEB = 150 ns**, tuned on the bench. Section 6 will draw the timing.

### Which controller does what

Neither named part is dual-core. The TMS320F280039C has one 120 MHz C28x CPU plus a control accelerator (CLA) [7], and the STM32G474 has one 170 MHz Cortex-M4 [8]. The PFC also sits on the mains side, while the bench output is on the isolated side.

Proposed split, one controller per side:

| Controller | Side | Owns | Senses |
|---|---|---|---|
| `MCU_P` | Mains | PFC, inrush relay, AC metering | `VAC_RECT`, `IL_PFC`, `VBUS400` |
| `MCU_S` | Isolated | LLC and SR, charger, bench channel, aux, supervisor, BMS link | `VBUS48`, `VBAT`, `VOUT`, `IOUT`, tank current through a current transformer |

`MCU_S` drives the LLC primary switches through reinforced isolated gate drivers, so the 48 V loop and the SR timing stay in one device. An isolated serial link carries set-points and telemetry. The enable and fault lines have their own isolator channels and never depend on that link.

## 0.3 Flowchart 0: Power Sequencing, UPS Arbitration & Fault Lockout

### As specified

```mermaid
flowchart TD
    A[Enable Aux Bias] --> B{Is AC Valid?}
    B -->|Yes - Grid Mode| C[Stage 1 PFC Soft-Start]
    B -->|No - UPS Mode| D{Is Battery Healthy?}
    D -->|Yes - Backup Mode| F[Stage 3 BMS OR-ing]
    D -->|No - Depleted| Z[System Fault Lockout]
    C -->|Vbus > 385V| E[Stage 2 LLC Conversion]
    E -->|48V Bus Ready| F
    F --> G[Stage 4 Bench Channel]
    F --> H[Stage 5 Aux Rails]
    G --> I{Any Hardware Fault?}
    I -->|Yes - Trip Active| Z
    I -->|No - Normal| G
```

### Working version (proposed)

```mermaid
flowchart TD
    A["Start bias: AUX_P from mains, AUX_S from pack or mains"] --> B{"AC_OK and PFC, LLC not latched?"}
    B -->|"Yes"| C["PFC pre-charge and soft-start"]
    C --> C1{"PFC_RUN and VBUS400 > 385 V?"}
    C1 -->|"Yes"| E["LLC sweep 250 to 120 kHz"]
    E --> E1{"LLC_RUN and VBUS48 > 44 V?"}
    E1 -->|"Yes"| G["RUN_GRID: discharge FETs off and armed, charger on"]
    C1 -->|"Time-out"| Y["Latch PFC and LLC off only"]
    E1 -->|"Time-out"| Y
    Y --> D
    B -->|"No"| D{"BATT_OK?"}
    D -->|"Yes"| H["RUN_BATT: discharge FETs on, 60 A limit"]
    D -->|"No"| W["WAIT: bias only, loads off"]
    W --> B
    G --> G1{"VBUS48 < 46 V?"}
    G1 -->|"Yes, by hardware"| H
    G1 -->|"No"| G
    H --> K{"AC_OK for 3 s and PFC, LLC not latched?"}
    K -->|"Yes, loads stay on"| C
    K -->|"No"| L{"VBAT < 40.5 V?"}
    L -->|"No"| H
    L -->|"Yes"| W
    G --> S["Bench and aux enabled"]
    H --> S
    S --> X{"Class A fault?"}
    X -->|"No"| S
    X -->|"Yes"| Z["Global lockout: all stages off, log saved"]
    Z -->|"Operator clears"| A
```

| Change | Why the original does not work as drawn |
|---|---|
| Discharge FETs held off on grid | A resting pack is near 16 × 3.3 = 52.8 V, above the 48 V bus. A plain ideal diode would discharge it all the time and hold the bus above 49.5 V, so the "Regen Active" test would always be true |
| `PFC_RUN` added to the 385 V test | At 272 V AC or more, the bus passes 385 V through the diodes alone, with the PFC off. Lockout is only at 275 V |
| `LLC_RUN` added to the 44 V test | On battery the pack already holds the bus above 44 V, so the test would pass with the LLC off |
| Second bias supply from the pack | Without mains there is no `AUX_P`, so UPS mode could not start |
| Path from battery back to grid | The original has none, so one mains dip would leave the unit on battery until it was empty |
| An empty pack waits instead of locking out | An empty battery with no mains is a normal condition. It should start by itself when mains returns |

### Start-up with mains present

Times are design targets, to be confirmed by simulation in Sections 1 and 2.

| Step | Action | Condition to move on | Target | Time-out |
|---|---|---|---|---|
| 1 | `AUX_P` and `AUX_S` start | Both `AUX_OK` | 100 ms | 500 ms |
| 2 | Pre-charge through the NTC | `VBUS400` ≥ 85 % of the AC peak (Spec) | 300 ms | 1 s |
| 3 | Close bypass relay at a zero crossing | Weld and contact check passed | 20 ms | 100 ms |
| 4 | PFC soft-start | `PFC_RUN` and `VBUS400` > 385 V (Spec) | 200 ms | 1 s |
| 5 | LLC sweep 250 → 120 kHz (Spec) | `LLC_RUN` and `VBUS48` > 44 V (Spec) | 100 ms | 500 ms |
| 6 | Arm battery take-over, start charger | `BATT_OK` | 1 ms | none |
| 7 | Enable aux, then bench if requested | Rails in tolerance | 50 ms | 200 ms |

### Losing the mains at full load

```text
time (not to scale)
 AC        ~~~~~~|_______________________________________________
 VBUS400   400 V |----.____ 370 V                                  worst case 7.5 ms
 LLC       RUN   |---------|_____________ off
 VBUS48    48 V  |---------|\  46 V  /---- pack voltage            0.23 ms to 46 V
 DSG FETs  off   |-----------|~~~~~~~ on, 60 A limit               < 10 us (Spec)
 Bench out ===== |============================================     stays on
```

1. **400 V bus.** $t = \tfrac12 C (V_1^2 - V_2^2)/P$ with C = 820 µF (your PFC Guide 8) and P = 1042 W. From the ripple trough of 394.9 V down to 370 V this gives **7.5 ms**. The LLC then needs a gain of 400/370 = 1.08.
2. **48 V bus.** It falls at 17.2 A / 2000 µF = 8.6 V/ms, so it takes **0.23 ms** to go from 48 V to 46 V.
3. **Take-over.** During the 10 µs switching time the bus drops only another 86 mV.

**Result:** a missing half-cycle at 50 Hz takes up to 10 ms to recognise, but the bus lasts 7.5 ms. Firmware is therefore too late, and a **46 V hardware comparator on `VBUS48`** must do the take-over.

**The connection must be current-limited.** A full pack at 58.4 V meeting a 46 V bus through about 20 mΩ would draw 12.4 / 0.020 = 620 A. With a 60 A limit the bus is held up at once and reaches pack voltage in 0.58 ms. The FETs absorb about 0.22 J, to be checked against their safe operating area in Section 3.

### Returning to the mains

1. AC valid for 3 s without a break.
2. PFC and LLC start while the battery still carries the load. The LLC delivers no power yet, because the pack holds the bus above 48 V. The synchronous rectifiers must block reverse current.
3. Turn the discharge FETs off. The bus falls to 48 V and the LLC picks up the load.
4. If the bus drops below 46 V, the battery takes over again. After three failed tries, stay on battery and log it.

Step 3 is the riskiest moment: the LLC has about 0.23 ms to respond. **It needs its own simulation in Section 2.**

## 0.4 Global `FAULT_N` Bus & Cascaded Hardware Enables

### Fault classes (proposed)

The first prompt latches every stage off on any Tier 1 trip. That would shut the whole unit down whenever a cycle-by-cycle current limit acts, which is normal behaviour in a bench supply.

| Class | Meaning | Action | Pulls `FAULT_N`? | Recovery |
|---|---|---|---|---|
| A | Danger, or cause unknown | All stages off, discharge FETs off, log saved | Yes | Operator clears after the cause is gone |
| B | One stage has failed | That stage latches off, the rest continue | No | Operator or remote command |
| C | Normal limiting | End this PWM pulse, or freeze an integrator | No | Automatic at the next cycle |

| Event | Class |
|---|---|
| `VBUS48` overvoltage, pack short-circuit, isolation link lost, `AUX_S` out of range, internal over-temperature | A |
| Output above $V_{set}$ + 10 % or 63 V (Spec) | A |
| PFC or LLC latched overcurrent, `VBUS400` overvoltage | B, continue on battery |
| Aux or USB-PD eFuse, bench eFuse or I²t trip | B, that output only |
| Cell over- or undervoltage, cell temperature | B, pack disconnected; continue on mains |
| Single overcurrent pulse, CC limit, short mains sag | C |
| The same Class C overcurrent on 64 pulses in a row (about 1 ms) outside commanded CC mode | Becomes B |

### The fault line

- **Two lines, one per side.** `FAULT_P_N` (mains side) and `FAULT_N` (isolated side) are linked by two one-way isolator channels. A single two-way link could hold itself low forever.
- **Pull-up 4.7 kΩ to 3.3 V:** 3.3 / 4700 = 0.70 mA when low. Any stage can pull it down.
- **A broken wire must also trip.** Each receiver has a 100 kΩ pull-down. With five receivers (20 kΩ in parallel) the normal high level is 3.3 × 20 / 24.7 = **2.67 V**, above the 2.0 V input-high level of `74LVC` logic at 3.3 V.
- **Speed:** the falling edge is the one that matters, and it is driven. The rising edge takes about 1.3 µs with 150 pF.
- **Latch:** a hardware latch holds the fault until `FAULT_CLR`. A processor reset must not clear it.

### Hardware enable chain

`AND` gates on each side. Names ending in `_N` are active low, so they must be high to allow the stage to run.

```text
EN_PFC    = AUX_OK_P  AND AC_OK    AND RELAY_CLOSED AND FAULT_P_N
VBUS400_OK= PFC_RUN   AND (VBUS400 > 385 V, drops out at 370 V)
EN_LLC    = AUX_OK_S  AND VBUS400_OK               AND FAULT_N
LLC_OK    = LLC_RUN   AND (VBUS48 > 44 V)
BATT_MODE = SET by (ARMED AND VBUS48 < 46 V) or by the supervisor; CLEARED by the supervisor only
EN_DSG    = BATT_OK   AND BATT_MODE                AND FAULT_N
EN_CHG    = BATT_OK   AND LLC_OK   AND FAULT_N     AND NOT BATT_MODE
VBUS48_OK = VBUS48 > 44 V, drops out at 40.5 V
EN_AUX    = VBUS48_OK AND FAULT_N
EN_BENCH  = VBUS48_OK AND FAULT_N  AND REMOTE_INHIBIT_N AND OUTPUT_ON
```

`AC_OK` crosses the barrier through its own isolator channel. `ARMED` is set only in RUN_GRID, so the battery does not connect during a normal cold start. `BATT_MODE` is a hardware latch: without it, the FETs would switch off again as soon as the pack lifted the bus above 46 V.

### Threshold and ADC register

All later sections use these names and values. Scaling is 0–3.3 V into 12 bits: code = 4095 × $V$ / full scale.

| Signal | Full scale | Gain | Threshold | ADC pin | Code | Origin |
|---|---|---|---|---|---|---|
| `VBUS400` | 500 V | 0.00660 | 385 V on | 2.541 V | 3153 | Spec |
| `VBUS400` | 500 V | 0.00660 | 370 V off | 2.442 V | 3030 | Proposed |
| `VBUS400` | 500 V | 0.00660 | 430 V overvoltage | 2.838 V | 3522 | Proposed |
| `VBUS48` | 75 V | 0.04400 | 44 V on | 1.936 V | 2402 | Spec |
| `VBUS48` | 75 V | 0.04400 | 40.5 V off | 1.782 V | 2211 | Proposed |
| `VBUS48` | 75 V | 0.04400 | 46 V battery take-over | 2.024 V | 2512 | Proposed |
| `VBUS48` | 75 V | 0.04400 | 49.5 V regeneration, RUN_GRID only | 2.178 V | 2703 | Spec |
| `VBUS48` | 75 V | 0.04400 | 60 V overvoltage | 2.640 V | 3276 | Proposed |
| `VOUT` | 75 V | 0.04400 | 63 V overvoltage | 2.772 V | 3440 | Spec |
| `IOUT` | 25 A | 0.13200 | 20 A full load | 2.640 V | 3276 | Spec |
| `VAC_RECT` | 450 V | 0.00733 | 75 V RMS (106.1 V peak) | 0.778 V | 965 | Spec |
| `VAC_RECT` | 450 V | 0.00733 | 275 V RMS (388.9 V peak) | 2.852 V | 3539 | Spec |

**Carry forward to Section 4:** 12 bits over 75 V is 18.3 mV per step, and over 25 A it is 6.1 mA. The specified 10 mV and 1 mA need at least 7,500 and 25,000 steps, so the bench channel needs external converters of 16 bits or more.

## 0.5 Decisions Waiting for You

Section 0 already uses the proposals marked "here". Reject any of them and I will change this section first.

| No. | Proposal | Replaces | Used in |
|---|---|---|---|
| D1 | Battery held off on grid, current-limited take-over at 46 V, separate charger | Always-on ideal-diode OR-ing | here, 3 |
| D2 | Two controllers, one per side of the barrier | One "dual-core" MCU | here, 1, 2, 6, 7 |
| D3 | Fault classes A, B and C | Every Tier 1 trip shuts everything down | here, 7 |
| D4 | Pack-fed bias supply and automatic return to mains | Not in the original | here, 7 |
| D5 | Blanking 150 ns | 0–2 µs | here, 6 |
| D6 | 1 kHz supervisor has its own 65-count | Test nested inside the 10th-cycle branch, which runs at 500 Hz with free-running counters | 6 |
| D7 | Charger formula uses power at the 48 V bus | Output powers | here, 3 |
| D8 | USB-PD port gets its own isolation | Fed directly from the 48 V bus, so an earthed computer would earth the bench output | 5 |

**One open question for Sections 3 and 4:** where does the regenerated energy come from? The bench channel is specified as 0–20 A source only, and Prot 4.2 blocks back-feed into it. If the bench output should also *sink* current, both must change.

## Library documents for this section

Chosen by title and subject. Open a document before using a number from it.

<!-- app-notes:start -->
| id | Document | Official title | Key ICs | Use it for | Opened when verified? |
|---|---|---|---|---|---|
| PFC-TI-009 | [TIDA-010062](https://www.ti.com/tool/TIDA-010062) | 1-kW, 80+ titanium, GaN CCM totem pole bridgeless PFC and half-bridge LLC with LFU reference design | LMG341x, INA180 | Closest whole system: 1 kW PFC followed by a half-bridge LLC | Yes |
| ACDC-TI-009 | [TIDA-010015](https://www.ti.com/tool/TIDA-010015) | 94.5% Efficiency, 500W industrial AC-DC reference design | UCC28064A, UCC256301, UCC24612 | PFC plus LLC partition at 500 W | Yes |
| BMS-TI-012 | [TIDA-010208](https://www.ti.com/tool/TIDA-010208) | 10s-16s battery pack reference design with accurate cell measurement and high-side MOSFET control | BQ76952, BQ77216 | 16-cell pack block with high-side FET control | Yes |
| DCAC-TI-011 | [TIDA-01540](https://www.ti.com/tool/TIDA-01540) | Three-Phase Inverter Reference Design Using Gate Driver With Built-in Dead Time Insertion | UCC21520, AMC1301, AMC1311 | Isolated gate drive and isolated sensing across the mains barrier | Yes |
| SMPS-ADI-007 | [AN155](https://www.analog.com/media/en/technical-documentation/application-notes/an155f.pdf) | Fault Log Decoding with Linduino PSM | LTC2974, LTC2980 | How a fault log is stored and decoded | No, listing only |
<!-- app-notes:end -->

## Sources

Calculations are this project's own. [1]–[5] are the library rows above, in the order listed.

- [6] Texas Instruments, *BQ76952 Technical Reference Manual*, SLUUBY2B. <https://www.ti.com/lit/ug/sluuby2b/sluuby2b.pdf>
- [7] Texas Instruments, *TMS320F28003x Real-Time Microcontrollers* datasheet, Rev. C. <https://www.ti.com/lit/ds/symlink/tms320f280039c.pdf>
- [8] STMicroelectronics, *STM32G474xB/xC/xE* datasheet, DS12288. <https://www.st.com/resource/en/datasheet/stm32g474cb.pdf>
