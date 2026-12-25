# Circuit 001: RC snubber across a hard-switched MOSFET

Files in this folder:

| File | What it is |
|---|---|
| `Circuit_001_HandsOn.m` | **Start here to learn:** build the circuit yourself, one section at a time. The PDF guide is `08_Study_and_Important_Notes/PDF/Circuit_001_RC_Snubber_HandsOn_RevA.pdf` |
| `build_Circuit_001.m` | Creates, masks, runs and checks the model |
| `Circuit_001_RC_Snubber.slx` | The model the script builds (re-running overwrites it) |
| `Circuit_001_waveforms.png` | The four channels, both models overlaid |

Interactive version of the same circuit: `09_Interactive_Sandboxes/rc_snubber_lab.html`.

---

## 1. Circuit theory and hand calculations

### 1.1 What happens

When Q1 turns off, the current in the commutation loop inductance L has to go somewhere. With only the MOSFET output capacitance C_oss to receive it, L and C_oss ring and the drain voltage overshoots the DC bus. The series R_s-C_s branch gives that current a damped path.

```
              R_par     L_loop          drain (+)
  v_in  o-----/\/\/-----(((((------+---------+---------+
  (switch-node drive)              |         |         |
                                   Q1      C_oss     R_snub
                                   |         |         |
                                   |         |       C_snub
  return o-------------------------+---------+---------+---  (-) = reference, 0 V
```

`v_in` stands for the other half of the half-bridge: it ramps from 0 V to V_bus in t_r when Q1 turns off, and returns to 0 V when Q1 turns on. The lab makes the same simplification.

### 1.2 Given values

| V_bus | L_loop | R_par | C_oss | R_on | R_s | C_s | f_sw | t_r |
|---|---|---|---|---|---|---|---|---|
| 300 V | 45 nH | 0.5 Ω | 450 pF | 0.05 Ω | 10 Ω | 2.2 nF | 100 kHz | 8 ns |

### 1.3 Calculations, step by step

**Step 1. Characteristic impedance of the parasitic loop**

$$Z_0=\sqrt{L/C_{oss}}=\sqrt{45\,\text{nH}/450\,\text{pF}}=10.0\ \Omega$$

**Step 2. Ring frequency without a snubber**

$$f_0=\frac{1}{2\pi\sqrt{LC_{oss}}}=\frac{1}{2\pi\cdot 4.5\,\text{ns}}=35.37\ \text{MHz}\qquad(\text{period }28.3\ \text{ns})$$

**Step 3. Peak voltage without a snubber**

The loop alone has ζ = R_par / (2 Z_0) = 0.025, so it is barely damped. An ideal step would give

$$V_{pk,step}=V_{bus}\left(1+e^{-\pi\zeta/\sqrt{1-\zeta^2}}\right)=300\,(1+0.924)=577\ \text{V}$$

A real edge takes time. For a ramp of length t_r, with x = t_r·f_0 = 0.283, the ringing is scaled by sin(πx)/(πx) = 0.873:

$$V_{pk}=300\,(1+0.873\times0.924)=542\ \text{V}$$

**Step 4. Choose the snubber**

- Capacitor: C_s of at least 3 to 4 times C_oss = 1.35 to 1.8 nF. Choose 2.2 nF (4.9 × C_oss).
- Resistor: R_s ≈ Z_0 = 10 Ω.

**Step 5. Transfer function with the snubber**

The drain node has admittance $Y=sC_{oss}+\dfrac{sC_s}{1+sR_sC_s}$, fed through $R_{par}+sL$. Therefore

$$\frac{V_{DS}(s)}{V_{in}(s)}=\frac{1+sR_sC_s}{a_3s^3+a_2s^2+a_1s+1}$$

| Coefficient | Expression | Value |
|---|---|---|
| a₃ | L·C_oss·R_s·C_s | 4.455e-25 s³ |
| a₂ | L(C_oss+C_s) + R_par·C_oss·R_s·C_s | 1.242e-16 s² |
| a₁ | R_par(C_oss+C_s) + R_s·C_s | 2.333e-8 s |

Zero: −1/(R_sC_s) = −4.55e7 rad/s. Poles: −5.64e7 and −1.11e8 ± j1.66e8 rad/s. The complex pair has ζ = 0.56 (Q = 0.90), against Q = 20 for the bare loop.

**Step 6. Peak voltage with the snubber**

A third-order response has no short closed form, so the script solves the three linear equations numerically: **376.3 V**, which is 25.4 % overshoot. The lab's own limit is 30 % (390 V), so it passes.

**Step 7. Losses and stresses**

| Quantity | Formula | Value |
|---|---|---|
| R_s power (first estimate) | C_s·V²·f_sw | 19.8 W |
| R_s power (simulated) | ∫i²R_s dt × f_sw | 20.4 W (part of the C_oss charging loss also lands in R_s) |
| R_s RMS current | √(P/R_s) | 1.43 A |
| Discharge time constant | R_s·C_s | 22 ns, so Q1 must stay on for at least 5τ = 110 ns |
| Discharge peak at turn-on | V_bus/(R_s+R_on) | 29.85 A (simulated 29.6 A) |
| Capacitor dv/dt | I_pk/C_s | about 13.5 V/ns |

**Step 8. Fault cases**

- **Snubber open:** back to the bare loop, 542 V and ringing at 35 MHz.
- **C_s shorted:** R_s sits across the switch. V_DS settles at V_bus·R_s/(R_s+R_par) = 285.7 V while Q1 is off, so R_s takes 285.7²/10 = 8.2 kW during that time. The average is 8.2 kW times the off-time fraction (3.3 kW at 40 %). The resistor burns out. The lab displays V_bus²/R_s = 9 kW, which is the case of Q1 off all the time.

### 1.4 Component choice

The lab does not name a MOSFET rating. **I assumed a 650 V part**: 376 V is 58 % of it, and the open-snubber 542 V is 83 %, above a common 80 % derating target (520 V).

| Part | Choose |
|---|---|
| C_s | C0G/NP0 or polypropylene film, 630 V or more, dv/dt above 20 V/ns, placed directly drain to source |
| R_s | Non-inductive, pulse-rated, 40 W or more with heatsinking (twice the simulated 20.4 W) |

### 1.5 Safety limits (IEC 62368-1, UL 62368-1)

| Energy source class | Voltage limit (below 1 kHz) |
|---|---|
| ES1 | 30 V rms, 42.4 V peak, 60 V d.c. |
| ES2 | 50 V rms, 70.7 V peak, 120 V d.c. |
| ES3 | above ES2 |

The 300 V bus here is **ES3**. Classification also considers current, and the figures above come from a [Littelfuse technical paper](https://www.LittelFuse.com/~/media/electronics/technical_papers/littelfuse_birth_of_a_safety_standard_the_iec_62368_1_technical_paper.pdf.pdf), not from the standard itself, so check Clause 5 before any compliance decision. The standard sets **no drain-voltage limit for a snubber**; the 30 % overshoot figure is a design rule of this lab.

On the bench: use a differential probe on V_DS (never clip a grounded probe to a switch node), discharge and measure the bus before touching it, and expect R_s to be hot.

### 1.6 What the model leaves out

- C_oss is constant. In a real MOSFET it falls steeply as V_DS rises, so use the datasheet value near your operating voltage.
- The snubber parts have no ESL or ESR.
- The switch-node edge is forced by `v_in`; there is no gate-charge or Miller behavior.

---

## 2. Mask table

| Parameter name | Symbol | Default | Unit | Physical meaning | Mask initialization formula |
|---|---|---|---|---|---|
| `V_bus` | V_bus | 300 | V | DC bus voltage | used as is |
| `L_loop_nH` | L | 45 | nH | Commutation loop inductance | `L = L_loop_nH*1e-9` |
| `R_par` | R_par | 0.5 | Ω | Loop resistance | used as is |
| `C_oss_pF` | C_oss | 450 | pF | MOSFET output capacitance | `Coss = C_oss_pF*1e-12` |
| `R_on` | R_on | 0.05 | Ω | MOSFET on-resistance | used as is |
| `R_s` | R_s | 10 | Ω | Snubber resistance | used as is |
| `C_s_nF` | C_s | 2.2 | nF | Snubber capacitance | `Cs = C_s_nF*1e-9` |
| `f_sw_kHz` | f_sw | 100 | kHz | Switching frequency, for the power figure only | read by the script |
| `t_off_ns` | t_off | 100 | ns | Q1 turn-off instant | `t_off = t_off_ns*1e-9` |
| `t_on_ns` | t_on | 300 | ns | Q1 turn-on instant | `t_on = t_on_ns*1e-9` |
| `T_edge_ns` | t_r | 8 | ns | Switch-node rise time | `T_edge = T_edge_ns*1e-9` |
| `T_win_ns` | T_win | 500 | ns | Repetition period of the event | `T_win = T_win_ns*1e-9` |
| `fault_mode` | | Snubber open | | Fault applied while `fault_cmd` = 1 | `F_open_en = double(fault_mode == 2)`, `F_short_en = double(fault_mode == 3)` |

Derived variables, also set in the initialization code:

```matlab
PW       = t_on - t_off - T_edge;           % 192 ns, flat top of the drive pulse
duty_pct = 100*(t_on - t_off)/T_win;        % 40, Q1 off-time in percent of the window
assert(PW > 0 && t_on < T_win, 'Need t_off + rise time < turn-on < window.');
```

---

## 3. Port and signal interface

Masked block `RC_Snubber_Cell`:

| Port | Type | Signal | Range and sign |
|---|---|---|---|
| `fault_cmd` | Simulink input | Fault trigger | 0 healthy, 1 apply `fault_mode` |
| `V_DS_beh`, `V_DS_ee` | Simulink outputs 1, 2 | Drain to return voltage | V, drain positive |
| `V_GS` | Simulink output 3 | Gate drive | 0 or 12 V |
| `I_snub_beh`, `I_snub_ee` | Simulink outputs 4, 5 | Snubber current | A, positive from drain into R_s |
| `V_Csnub_beh`, `V_Csnub_ee` | Simulink outputs 6, 7 | C_s voltage | V, R_s side positive |
| `+` | Physical conserving port | Drain (switch node) | Electrical domain, left open in the test bench |
| `-` | Physical conserving port | Source and return | Electrical domain, **reference ground** |

`beh` is the Simulink model, `ee` the Simscape model. Inside the cell, both get the same three inputs: `gate` (1 = Q1 on), `F_open` and `F_short` (0 or 1).

---

## 4. Simulink behavioral model, block by block

### 4.1 Equations (g = gate, 1 when Q1 is on)

$$L\,\frac{di_L}{dt}=v_{in}-R_{par}i_L-v_{DS}$$

$$C_{oss}\,\frac{dv_{DS}}{dt}=i_L-i_{snub}-\frac{g\,v_{DS}}{R_{on}}$$

$$C_s\,\frac{dv_{Cs}}{dt}=i_{snub},\qquad i_{snub}=\frac{v_{DS}-v_{Cs}}{R_s}\,(1-F_{open})$$

While `F_short` = 1, v_Cs is held at 0. All initial conditions are zero.

### 4.2 Gate and fault logic (in the cell)

| Block | Library | Setting | Input |
|---|---|---|---|
| `Off_window` | Sources / Pulse Generator | Time based, amplitude 1, period `T_win`, width `duty_pct`, delay `t_off` | none |
| `gate` | Math Operations / Add `+-` | | `1 - Off_window` |
| `F_open` | Math Operations / Gain | `F_open_en` | `fault_cmd` |
| `F_short` | Math Operations / Gain | `F_short_en` | `fault_cmd` |
| `V_GS_level` | Math Operations / Gain | 12 | `gate` |

### 4.3 Model (inside `Behavioral_Simulink`), wire in this order

| # | Block | Type and setting | Inputs |
|---|---|---|---|
| 1 | `Edge_shape` | Repeating Sequence: time `[0 t_off t_off+T_edge t_on t_on+1e-12 T_win]`, output `[0 0 1 1 0 0]` | none |
| 2 | `V_bus_gain` | Gain `V_bus` | `Edge_shape` |
| 3 | `Sum_vL` | Add `+--` | `V_bus_gain`, `R_par_gain`, `Int_vDS` |
| 4 | `inv_L`, `Int_iL` | Gain `1/L`, then Integrator | `Sum_vL` |
| 5 | `R_par_gain` | Gain `R_par` | `Int_iL` |
| 6 | `gate_x_vDS`, `inv_Ron` | Product, then Gain `1/R_on` | `gate`, `Int_vDS` |
| 7 | `Sum_iC` | Add `+--` | `Int_iL`, `i_snub`, `inv_Ron` |
| 8 | `inv_Coss`, `Int_vDS` | Gain `1/Coss`, then Integrator | `Sum_iC` |
| 9 | `Sum_vRs`, `inv_Rs` | Add `+-`, then Gain `1/R_s` | `Int_vDS`, `Int_vCs` |
| 10 | `not_open`, `i_snub` | `1 - F_open`, then Product | `inv_Rs`, `not_open` |
| 11 | `inv_Cs`, `Int_vCs` | Gain `1/Cs`, then Integrator with external reset `level` | `i_snub`; reset from `F_short` |
| 12 | Outports | `V_DS`, `I_snub`, `V_Csnub` | `Int_vDS`, `i_snub`, `Int_vCs` |

### 4.4 Solver and fault injection

- Solver `ode23t`, max step `2e-10` s (40 points on the 8 ns edge), relative tolerance `1e-6`, stop time `1e-6` s. With `1e-4` the shorted-capacitor peak came out 1.2 V too low, so tighten the tolerance and rerun before trusting a new result.
- Fault injection: a Step block, 0 to 1 at **500 ns**, drives `fault_cmd`. The first 500 ns are healthy and the second 500 ns are faulted, so one run shows both.

---

## 5. Simscape Electrical model, block by block

### 5.1 Blocks and library paths

| Block | Library path | Setting |
|---|---|---|
| `V_edge` | `ee_lib/Sources/Pulse Voltage Source` | V1 0, V2 `V_bus`, TD `t_off`, TR `T_edge`, TF 1 ps, PW `PW`, PER `T_win` |
| `R_par`, `R_snub` | `ee_lib/Passive/Resistor` | `R_par`, `R_s` |
| `L_loop` | `ee_lib/Passive/Inductor` | `L` |
| `C_oss`, `C_snub` | `ee_lib/Passive/Capacitor` | `Coss`, `Cs` |
| `Q1` | `ee_lib/Semiconductors & Converters/MOSFET (Ideal, Switching)` | Rds `R_on`, physical-signal gate, default body diode |
| `F_open_switch`, `F_short_switch` | `ee_lib/Switches & Breakers/SPST Switch` | R closed 1 mΩ, G open 1 nS, threshold 0.5 |
| `I_sense` | `ee_lib/Sensors & Transducers/Current Sensor` | |
| `VS_DS`, `VS_Cs` | `ee_lib/Sensors & Transducers/Voltage Sensor` | |
| `Electrical_Reference` | `ee_lib/Connectors & References/Electrical Reference` | top level |
| `Solver_Configuration` | `nesl_utility/Solver Configuration` | top level, same node as the reference |
| `S2PS_gate`, `S2PS_open`, `S2PS_short` | `nesl_utility/Simulink-PS Converter` | |
| `PS2S_V_DS`, `PS2S_I_snub`, `PS2S_V_Csnub` | `nesl_utility/PS-Simulink Converter` | units V, A, V |
| `+`, `-` | `nesl_utility/Connection Port` | |

The sensors and the Electrical Reference in `ee_lib` are links to Foundation Library blocks. Some library names contain line breaks; the `LIB` struct at the top of the script shows the exact strings for `add_block`.

### 5.2 Which port is which (checked in R2026b)

| Block | Ports |
|---|---|
| MOSFET | LConn1 gate (physical signal), RConn1 drain, RConn2 source |
| SPST Switch | LConn1 control, LConn2 and RConn1 contacts |
| Voltage and current sensors | LConn1 `+`, RConn1 physical-signal output, RConn2 `-` |
| Pulse Voltage Source | LConn1 `+`, RConn1 `-` |

### 5.3 Wiring order

1. **Drain rail:** `V_edge(+)` → `R_par` → `L_loop` → drain node. The drain node joins `Q1` drain, `C_oss`, `VS_DS(+)`, one contact of `F_open_switch` and port `+`. The other contact of the switch feeds the snubber branch.
2. **Snubber branch:** `F_open_switch` → `I_sense` → `R_snub` → `C_snub`, with `F_short_switch` and `VS_Cs` across `C_snub`.
3. **Return rail:** `V_edge(-)`, `Q1` source, `C_oss`, `VS_DS(-)`, `C_snub`, `F_short_switch`, `VS_Cs(-)`, port `-`.
4. **Controls:** `gate × 12` → `S2PS_gate` → Q1 gate; `1 - F_open` → `S2PS_open` → open-fault switch; `F_short` → `S2PS_short` → short-fault switch.
5. **Measurements:** each sensor output → its PS-Simulink Converter → outport.
6. **Top level:** Electrical Reference and Solver Configuration on the cell's `-` port.

> **Do not use Auto Arrange on this subsystem.** While building it, `arrangeSystem` in R2026b left `C_oss` and `Q1` cut off from the return node. The model still simulated, with wrong waveforms. Comparing it with the behavioral model showed which parts carried no current.

---

## 6. Build script

In MATLAB, from this folder:

```matlab
build_Circuit_001;
```

It builds both models inside the masked block, adds the 4-channel Scope (CH1 V_DS, CH2 V_GS, CH3 I_snub, CH4 V_Csnub), runs 1 µs, prints this table and saves the plot:

| Quantity | Hand | Behavioral | Simscape |
|---|---|---|---|
| Peak V_DS, healthy [V] | 376.27 | 376.28 | 376.26 |
| R_s power at f_sw [W] | 19.80 | 20.44 | 20.44 |
| Turn-on discharge peak [A] | 29.85 | 29.64 | 29.64 |
| Peak V_DS, snubber open [V] | 542.23 | 542.43 | 542.39 |
| Ring frequency, snubber open [MHz] | 35.37 | 35.35 | 35.35 |

The two models differ by 0.018 % of V_bus (rms) in V_DS. The "hand" 376.27 V is the numerical solution from step 6.

![Four channels, healthy then snubber open](Circuit_001_waveforms.png)

**What to look for**

- CH1: one overshoot, then flat at 300 V; after the fault, sustained ringing.
- CH3: +25.6 A while C_s charges, −29.6 A when Q1 turns on; zero after an open fault.
- CH4: rises to 300 V, then empties with a 22 ns time constant.

**Try the lab's presets** (double-click the block, change values, press Run):

| Case | Change | Peak V_DS (both models) | Lab's own solver |
|---|---|---|---|
| Optimum R | defaults | 376.3 V | 376.3 V |
| R too high | R_s 33, C_s 4.7 | 446.6 V | 446.6 V |
| High L | V_bus 400, L 120, R_s 16 | 515.9 V (763.6 V if the snubber opens) | 515.9 V |
| C_s shorted | fault popup | 323.8 V, settles at 285.7 V | 323.9 V |

---

## Check yourself

A better layout cuts L_loop to 20 nH, with C_oss unchanged. What R_s would you choose now, and what happens to the ring frequency and the unsnubbed peak (same 8 ns edge)?

<details><summary>Answer</summary>

Z_0 = √(20 nH / 450 pF) = 6.7 Ω, so R_s ≈ 6.8 Ω. f_0 rises to 53.1 MHz. The unsnubbed peak falls to about 494 V, because the 8 ns edge is now a larger share of the shorter ring period. Reducing the loop inductance is the first fix; the snubber is the second.

</details>
