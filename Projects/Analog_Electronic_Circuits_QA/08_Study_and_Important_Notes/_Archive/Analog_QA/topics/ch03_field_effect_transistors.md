# Field-Effect Transistors — Q&A

## T3.1 FET Characteristics and Types: JFET, MOSFET, Enhancement and Depletion

## Question 1: Sketch the drain curves (I_D versus V_DS) of a small n-channel enhancement MOSFET with V_th = 1.6 V and k = 26 mA/V², at V_GS = 2.0, 2.25 and 2.5 V. Where does it act as a resistor and where as a current source, and what are the numbers?

* **Source & Skill Tag:** [1] §3.1.1 FET characteristics (Figure 3.2), §3.1.4 FET drain characteristics (Figure 3.13) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A MOSFET has two regions. Below `V_DS = V_GS − V_th` it is in the **linear (ohmic) region**. There the channel behaves like a resistor whose value is set by the gate, `r_DS = 1/[2k(V_GS − V_th)]`, and it conducts in both directions. Above that voltage the channel "pinches off" at the drain end, and the FET is in **saturation**. There it is a fairly good current source, `I_D = k(V_GS − V_th)²`, almost independent of V_DS. The simulation of a 2N7000-class part gives **4.4, 11.5 and 22.1 mA** in saturation (at V_DS = 5 V) for the three gate voltages, and **48, 30 and 21 Ω** near V_DS = 0. The edge between the two regions moves out to **0.4, 0.65 and 0.9 V** as V_GS rises. Note the naming trap: MOSFET "saturation" corresponds to the BJT's *active* region, not to a saturated switch.

* **2. Step-by-Step Calculation:**
1. Overdrive `V_GS − V_th` = 0.4, 0.65 and 0.9 V.
2. Saturation current `k(V_GS − V_th)²` = 26 × 0.16 = **4.16 mA**, 26 × 0.4225 = **10.98 mA**, 26 × 0.81 = **21.06 mA**.
3. The model has a small channel-length modulation (λ = 0.01 /V), so at V_DS = 5 V the current is 5 % higher: simulated **4.37, 11.53, 22.11 mA**.
4. Resistance near the origin: `r_DS = 1/(2k(V_GS − V_th))` = 1/(0.052 × 0.4) = **48.1 Ω**, **29.6 Ω**, **21.4 Ω**. The simulation measures exactly these values from the slope between −50 mV and +50 mV.
5. Region edge: `V_DS = V_GS − V_th`. On that line `I_D = k·V_DS²`, the dashed parabola in the plot.

* **3. Tricky Points Top Companies Ask:**
- **"Saturation" means two different things:** for a BJT it means a fully-on switch; for a FET it means the *current-source* region. When you use a MOSFET as a switch, you want it in the **linear** region with V_DS far below V_GS − V_th.
- **The square law is only approximate.** Real power MOSFETs follow it only near threshold. At high current, velocity saturation makes I_D almost linear in V_GS. Use datasheet curves, not `k(V_GS − V_th)²`, for large overdrive.
- **The channel conducts in both directions.** In the linear region a MOSFET is a resistor for negative V_DS too. This is why it can be used as an analog switch or as a "synchronous rectifier" that replaces a diode.
- **Output resistance (λ, or g_os) limits amplifier gain,** just as the Early effect does in a BJT. A 1/λ of 100 V at 20 mA gives r_o = 5 kΩ.
- **V_th is defined at a tiny current** (often 250 µA or 1 mA). A part with "V_th = 2 V" may need 4.5–10 V to reach its rated R_DS(on).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Below the knee it's a resistor, above the knee it's a current source; the knee sits at V_GS − V_th.**" Twice the overdrive gives four times the current but half the resistance.

* **5. Circuit Diagram:** ![KiCad schematic for Question 1](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_1.svg)
KiCad source: `schematics/kicad/q3_1.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: MOSFET drain curves for three gate voltages and the zoom around V_DS = 0](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_1.png)

**Key points (from the simulation):**

- Saturation currents at V_DS = 5 V: **4.4 mA, 11.5 mA, 22.1 mA**, matching `k(V_GS − V_th)²` = 4.2, 11.0, 21.1 mA plus the 5 % λ term.
- The curves flatten where they cross the dashed parabola `I_D = k·V_DS²`, at 0.4, 0.65 and 0.9 V.
- Around zero the curves are straight lines through the origin: **r_DS = 48, 30, 21 Ω**, including negative V_DS.

## Question 2: A 2N7000 switches a 10 V, 0.1 A lamp. In a lecture demo the gate is driven from 10 V through a 10 MΩ resistor, and then the gate wire is cut. What happens? And what if the gate drive is only 2.5 V?

* **Source & Skill Tag:** [1] §3.1.1 FET characteristics (Figure 3.3, MOSFET power switch) | Power Electronics & BMS
* **1. Direct Answer:**
A MOSFET gate draws no DC current. It is a capacitor (C_iss ≈ 50 pF here), so even 10 MΩ drives it, only slowly: the gate charges with `τ = 10 MΩ × 50 pF ≈ 0.5 ms`. It passes V_th after **0.09 ms** and the lamp is fully on (> 90 mA) after **0.31 ms**. Fully driven, the channel is about **2.3 Ω**, so the MOSFET drops **0.23 V** and dissipates only **22 mW**. When the gate wire is cut, the charge on C_iss stays, so **the lamp stays on** (in practice for minutes, limited by gate leakage). With only **2.5 V** on the gate the FET is in its current-source region. It passes only **21 mA**, the drain sits at **7.9 V**, and the MOSFET dissipates **166 mW**, seven times more than when fully on, while the lamp barely glows. The fix is to drive the gate well above threshold (10 V for a standard part, or use a logic-level part) and to give it a defined pull-down.

* **2. Step-by-Step Calculation:**
1. Gate time constant: `τ = R·C_iss = 10 MΩ × 50 pF = 0.5 ms`. Time to reach V_th: `τ·ln(10/(10 − 1.6)) = 0.5 × 0.174 = 0.087 ms` (simulated **0.087 ms**).
2. Full drive: `r_DS = 1/(2k(V_GS − V_th)) = 1/(0.052 × 8.4) = 2.29 Ω`; `I = 10/(100 + 2.29) = 97.8 mA`; `V_DS = 0.224 V` (simulated **0.228 V**); `P = 0.228 × 0.098 = 22 mW`.
3. Partial drive (V_GS = 2.5 V): saturation current `k(0.9)² = 21.1 mA` (simulated **21.1 mA**). `V_DS = 10 − 0.0211 × 100 = 7.89 V`; `P = 7.89 × 0.0211 = 166 mW`.
4. Floating gate: after the wire is cut, only a 10¹² Ω leakage path remains, so `τ = 10¹² × 50 pF = 50 s`. The simulation shows V_GS still at **9.999 V** 6 ms later.

* **3. Tricky Points Top Companies Ask:**
- **"Infinite current gain" is not "no drive needed".** In steady state the gate takes nothing, but switching takes charge (`Q_g`). Fast switching therefore needs amps of peak gate current (see T3.9).
- **A floating gate is a design error,** not a feature. Add a pull-down (10 k–100 k) so the FET is off when the driver is high-impedance, during reset or when a connector is unplugged.
- **Half-on is the dangerous state.** A FET that is either fully on or fully off dissipates little. In between it dissipates a lot, and its die temperature can run away (see T3.11).
- **Cold lamp resistance** is about 10× lower than hot, so the turn-on surge is roughly 10× the rated current. The FET must handle that pulse (check the SOA curve).
- **Gate–source rating:** typically ±20 V for power parts. A 10 MΩ gate resistor and a floating gate pick up static charge easily; ESD-sensitive.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A MOSFET gate is a capacitor with a threshold: charge it fully or it cooks.**" Fully on or fully off; never park it in between.

* **5. Circuit Diagram:** ![KiCad schematic for Question 2](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_2.svg)
KiCad source: `schematics/kicad/q3_2.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: gate charging through 10 MΩ, floating gate holding the lamp on, and the 2.5 V half-on case](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_2.png)

**Key points (from the simulation):**

- Through 10 MΩ the gate reaches V_th after **0.09 ms**; the lamp is above 90 mA after **0.31 ms**.
- Fully on: **V_DS = 0.23 V**, **22 mW** in the MOSFET.
- Gate wire cut at 6 ms: V_GS stays at **10.0 V** and the lamp stays on.
- V_GS = 2.5 V: **21 mA**, **V_DS = 7.9 V**, **166 mW**: the FET is a current source, not a switch.

## Question 3: Compare the I_D–V_GS transfer curves of an enhancement n-MOSFET, a depletion n-MOSFET and an n-channel JFET. Why can a MOSFET gate go positive but a JFET gate cannot?

* **Source & Skill Tag:** [1] §3.1.2 FET types (Figures 3.8–3.10), §3.1.3 Universal FET characteristics (Figure 3.12) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
All three follow the same square law, `I_D = k(V_GS − V_th)²`, and differ only in **where the curve sits on the V_GS axis**. The **enhancement** MOSFET is off at V_GS = 0 (**0 mA**) and needs the gate above V_th (+1.6 V). The **depletion** MOSFET is already conducting at V_GS = 0 (**7.8 mA**) and needs a *negative* gate (−2.5 V) to turn off. The **JFET** is also a depletion device: it carries its maximum current I_DSS = **5.0 mA** at V_GS = 0 and pinches off at V_P = −2 V. The difference at positive V_GS is the gate structure. A MOSFET gate is insulated by oxide, so it can go ± 20 V with zero current. A JFET gate is a **p–n junction** with the channel, so at about **+0.6 V** it becomes a forward-biased diode. The simulation shows the JFET gate clamping at **0.68 V** with **3.3 mA** of gate current, and the drain current stops rising there.

* **2. Step-by-Step Calculation:**
1. All three use k = 1.25 mA/V² (Simscape β = 2k = 2.5 mA/V²).
2. Enhancement, V_th = +1.6 V: `I_D(0) = 0`; `I_D(4 V) = 1.25 × (2.4)² = 7.2 mA` (simulated **7.20 mA**).
3. Depletion, V_th = −2.5 V: `I_D(0) = 1.25 × 2.5² = 7.81 mA` (simulated **7.81 mA**).
4. JFET, V_P = −2 V: `I_DSS = k·V_P² = 1.25 × 4 = 5.0 mA` (simulated **5.00 mA**).
5. JFET gate at +4 V drive through 1 kΩ: the junction clamps at ≈ 0.68 V, so `I_G = (4 − 0.68)/1 k = 3.3 mA` (simulated **3.32 mA**).

* **3. Tricky Points Top Companies Ask:**
- **JFETs are always depletion mode.** Their gate cannot be forward-biased, so there's no "enhancement JFET". MOSFETs come in both modes; enhancement is by far the most common.
- **Depletion MOSFETs are useful:** a depletion part with a source resistor is a 2-terminal current source that works up to hundreds of volts (start-up circuits in off-line supplies, see T3.11).
- **V_th (MOSFET) and V_P or V_GS(off) (JFET)** are the same idea: the gate voltage where the channel just closes. Datasheets define them at a small current (1 nA to 1 mA), so compare definitions before comparing numbers.
- **A JFET with its gate accidentally forward-biased** becomes a diode clamp: the input impedance collapses from 10¹² Ω to tens of ohms. Input protection and biasing must keep the gate reverse-biased.
- **p-channel versions** mirror all of this with signs reversed; they usually have lower k (hole mobility is about 2–3× lower than electron mobility).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Same parabola, different parking spot.**" Enhancement: off at zero; depletion and JFET: on at zero. MOSFET gate: an insulator; JFET gate: a diode.

* **5. Circuit Diagram:** ![KiCad schematic for Question 3](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_3.svg)
KiCad source: `schematics/kicad/q3_3.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: I_D versus V_GS for enhancement and depletion MOSFETs and a JFET, with JFET gate current](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_3.png)

**Key points (from the simulation):**

- At V_GS = 0: enhancement **0 mA**, depletion **7.8 mA**, JFET **I_DSS = 5.0 mA**.
- The three curves have the same shape, shifted along V_GS.
- The JFET gate clamps at **0.68 V** with **3.3 mA** of gate current; the MOSFET gates draw no current at any V_GS.

## Question 4: On a new board, a 12 V load driven by a low-side MOSFET flickers on and the MOSFET gets hot for a moment every time the 12 V rail is switched on, before the MCU has even booted. The gate is driven straight from a GPIO pin. What is going on?

* **Source & Skill Tag:** [1] §3.1.1 FET characteristics (gate capacitance, Figure 3.3 discussion), §3.1.2 FET types | Lab Debugging & Bring-Up
* **1. Direct Answer:**
During reset the GPIO pin is **high-impedance**, so the gate is floating. When the 12 V rail ramps up, the drain rises with it, and the gate–drain capacitance (C_rss = 80 pF) pushes charge into the gate. With nothing to remove it, the gate follows a capacitive divider `C_gd/C_iss × 12 V ≈ 2.7 V`, well above V_th = 1.7 V. The MOSFET turns on, which pulls the drain down. The result settles into a **half-on** state: in the simulation the gate parks at **1.96 V**, the load draws **0.28 A** and the MOSFET dissipates **2.4 W**. It stays like that until the firmware drives the pin. A **100 kΩ pull-down** limits the gate kick to **0.90 V**, and **10 kΩ** to **0.10 V**. In both cases the load stays off.

* **2. Step-by-Step Calculation:**
1. Floating-gate divider (before the FET reacts): `ΔV_G = 12 V × C_gd/(C_gs + C_gd) = 12 × 80/350 = 2.74 V` > V_th → it must turn on.
2. Feedback: as the FET conducts, the drain voltage falls and pulls the gate back down through C_gd. The circuit settles where these balance: V_G = **1.96 V**, I = **0.284 A**, V_DS = **8.6 V**, `P = 8.6 × 0.284 = 2.44 W`.
3. With pull-down R: the C_gd current during the ramp is `C·dV/dt = 80 pF × 12 V/100 µs = 9.6 µA`.
4. 100 kΩ: `9.6 µA × 100 kΩ = 0.96 V` maximum (simulated **0.90 V**, the RC with C_iss takes some of it).
5. 10 kΩ: `9.6 µA × 10 kΩ = 0.096 V` (simulated **0.10 V**).

* **3. Tricky Points Top Companies Ask:**
- **Faster rail edges are worse.** Hot-plugging a 12 V cable can ramp the drain in microseconds, so `C·dV/dt` is 100× bigger. Size the pull-down for the fastest edge you expect.
- **The same mechanism causes false turn-on in half-bridges** (dV/dt-induced "Miller turn-on"). There the answer is a low-impedance driver that holds the gate off, sometimes with a negative off-voltage (see T3.9).
- **MCU internal pull-downs** are often 30–100 kΩ and are not active during reset or brown-out on every part. Use an external resistor on any power-switch gate.
- **The symptom points at the cause:** a MOSFET that gets warm with "nothing driving it", or a load that glitches on at power-up, means a floating gate. Measure the gate with a 10× probe; a 1 MΩ DMM itself acts as a pull-down and can hide the fault.
- **Gate resistor plus pull-down:** put the pull-down on the FET side of the series gate resistor, so it holds the gate even if the driver trace is open.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Every MOSFET gate needs a defined voltage at every moment, including reset.**" A 10–100 kΩ resistor from gate to source costs nothing.

* **5. Circuit Diagram:** ![KiCad schematic for Question 4](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_4.svg)
KiCad source: `schematics/kicad/q3_4.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: gate voltage and load current at power-up with a floating gate and with 100 kΩ and 10 kΩ pull-downs](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_4.png)

**Key points (from the simulation):**

- Floating gate: pulled up to **1.96 V** during the 100 µs rail ramp and parked there.
- Load current **0.28 A** (a 12 Ω load would draw 1 A when fully on), MOSFET dissipation **2.4 W**, continuously.
- 100 kΩ pull-down: gate peak **0.90 V**; 10 kΩ: **0.10 V**. Both keep the load off.

## Question 5: A MOSFET switches 10 A from 24 V with a 4.7 Ω gate resistor. The gate driver's return goes to power ground, through the 5 nH of the package source lead. Why does this slow the switching, and what does a "Kelvin source" pin fix?

* **Source & Skill Tag:** [1] §3.1.1 FET characteristics (the FET as a transconductance device: V_GS programs I_D) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
A MOSFET responds to the voltage between its gate and the **die** source. If the source lead or PCB trace inductance L_S also carries the gate-drive current, then every change in drain current induces `L_S·di/dt` in the gate loop. That voltage **opposes** the change: it subtracts from V_GS during turn-on and adds to it during turn-off. It acts as negative feedback that slows the edge. With 5 nH shared, the simulation shows the current rise going from **5.2 ns to 8.4 ns** and the fall from **5.6 ns to 15.9 ns**. Switching energy rises from **0.41 + 0.54 µJ** to **0.56 + 1.02 µJ** per cycle. At 100 kHz that is **0.16 W instead of 0.095 W**. A **Kelvin source** pin (4-pin TO-247, 7-pin D²PAK) gives the driver its own return to the die, so the power current's L_S is no longer in the gate loop.

* **2. Step-by-Step Calculation:**
1. di/dt at turn-on (Kelvin case): `10 A / 5.2 ns ≈ 1.9 A/ns`.
2. Induced voltage if L_S were in the gate loop: `5 nH × 1.9 A/ns ≈ 9.6 V`, larger than the 12 V − 4 V of available gate overdrive. So the edge *must* slow down until `L_S·di/dt` is a few volts.
3. Simulated (shared L_S): rise **8.4 ns**, fall **15.9 ns**; E_on **0.56 µJ**, E_off **1.02 µJ**.
4. Simulated (Kelvin): rise **5.2 ns**, fall **5.6 ns**; E_on **0.41 µJ**, E_off **0.54 µJ**.
5. Loss at 100 kHz: `(0.56 + 1.02) µJ × 100 kHz = 0.158 W` versus `(0.41 + 0.54) × 100 k = 0.095 W`: 40 % less with Kelvin.

* **3. Tricky Points Top Companies Ask:**
- **It's the shared part of the loop that matters.** Inductance only in the drain path doesn't enter the gate loop. Inductance in the source path that carries both currents does.
- **PCB layout version:** route the gate-driver return as a separate trace from the MOSFET source pad, not from the ground plane next to the bulk capacitor. On a 4-layer board, give the gate loop its own small area.
- **Turn-off is hit harder** because the gate voltage then sits on the low Miller plateau, so the opposing `L·di/dt` is a larger fraction of the drive.
- **Too fast isn't free either:** a Kelvin source raises di/dt and dV/dt, which raises ringing and EMI. Designers then add gate resistance back in a controlled way.
- **Common-source inductance can also cause oscillation** in paralleled MOSFETs; use individual gate resistors and symmetric source connections.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**The gate loop and the power loop should meet only at the die.**" Every nanohenry they share is negative feedback on switching speed.

* **5. Circuit Diagram:** ![KiCad schematic for Question 5](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_5.svg)
KiCad source: `schematics/kicad/q3_5.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: turn-on and turn-off of a 10 A MOSFET with shared source inductance versus a Kelvin source connection](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_5.png)

**Key points (from the simulation):**

- Turn-on: current rise **8.4 ns** (shared) versus **5.2 ns** (Kelvin); E_on **0.56 µJ** versus **0.41 µJ**.
- Turn-off: fall **15.9 ns** versus **5.6 ns**; E_off **1.02 µJ** versus **0.54 µJ**.
- The dotted V_GS traces show the gate voltage held down at turn-on and up at turn-off by `L_S·di/dt`.

## Topic reference — T3.1: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §3.1.1 | FET characteristics | 131–134 | Q3.1, Q3.2, Q3.4, Q3.5 |
| §3.1.2 | FET types | 134–136 | Q3.3, Q3.4 |
| §3.1.3 | Universal FET characteristics | 136–137 | Q3.3 |
| §3.1.4 | FET drain characteristics | 137–138 | Q3.1 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T3.2 Manufacturing Spread of FET Parameters; Basic FET Circuits

## Question 6: You bias a JFET from a family whose datasheet allows I_DSS = 2–10 mA and V_P = −0.8 to −4 V. Compare a fixed gate bias of V_GS = −0.6 V with a 470 Ω source-resistor self-bias. How much does the drain current vary from part to part?

* **Source & Skill Tag:** [1] §3.1.5 Manufacturing spread of FET characteristics (Figures 3.15–3.17), §3.2.2 JFET current sources (Figure 3.25) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
FET parameters spread far more than BJT parameters: a 5:1 range of I_DSS and V_P in one part number is normal. With a **fixed V_GS** the drain current follows each part's own transfer curve, so it varies wildly: **0.13, 2.45 and 7.22 mA** for the three corner parts, a **58:1** spread. The weakest part is almost pinched off. With a **source resistor** (gate at ground, `V_GS = −I_D·R_S`) the bias point is where the transfer curve meets the load line `I_D = −V_GS/R_S`. A part that conducts more makes V_GS more negative, which is negative feedback. The spread drops to **0.70, 1.74 and 3.48 mA** (**5:1**). For a tight current you still need a trimmed R_S, a selected part, or an op-amp loop. Never design a FET bias around the "typical" curve alone.

* **2. Step-by-Step Calculation:**
1. JFET law: `I_D = I_DSS(1 − V_GS/V_P)²`, so k = I_DSS/V_P² = 3.13, 1.25 and 0.625 mA/V².
2. Fixed −0.6 V: part A `3.13 × (0.8 − 0.6)² = 0.125 mA`; B `1.25 × 1.4² = 2.45 mA`; C `0.625 × 3.4² = 7.23 mA` (simulated **0.125 / 2.450 / 7.225 mA**).
3. Self-bias, part B: solve `I_D = 1.25 mA/V² × (2 − 470·I_D)²` → **1.74 mA** at V_GS = **−0.82 V** (simulated 1.739 mA, −0.821 V).
4. Parts A and C: simulated **0.695 mA** (V_GS −0.33 V) and **3.485 mA** (V_GS −1.64 V).
5. Ratio: 7.225/0.125 = 58 for fixed bias; 3.485/0.695 = 5.0 for self-bias.

* **3. Tricky Points Top Companies Ask:**
- **Bigger R_S means more feedback and less spread,** but less current. The source resistor also lowers the stage gain unless it is bypassed with a capacitor.
- **A negative supply helps:** returning R_S to −V (with the gate at ground) makes the resistor behave more like a current source, so the spread shrinks further (§3.2.3).
- **MOSFET V_th spreads too** (typically ±0.5–1 V), and it drifts with temperature (about −2 to −6 mV/K). The same feedback ideas apply.
- **Production test:** don't trim around one lab sample. Build with min/max-sorted parts, or simulate the corners, before release.
- **Matching inside one package is much better** than between packages: dual JFETs are specified to a few mV of ΔV_GS.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Never bias a FET with a voltage; bias it with feedback.**" A source resistor turns a 58:1 spread into 5:1; an op-amp loop makes it 1:1.

* **5. Circuit Diagram:** ![KiCad schematic for Question 6](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_6.svg)
KiCad source: `schematics/kicad/q3_6.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: transfer curves of three corner-case JFETs with the fixed-bias line and the 470 Ω self-bias load line](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_6.png)

**Key points (from the simulation):**

- Fixed V_GS = −0.6 V: **0.13 / 2.45 / 7.22 mA**, a 58:1 spread.
- 470 Ω self-bias: **0.70 / 1.74 / 3.48 mA**, a 5:1 spread; each part finds its own V_GS (−0.33, −0.82, −1.64 V).
- The bias points are where the dashed load line crosses each curve.

## Question 7: A 3.3 V GPIO drives a MOSFET that switches a 12 V, 12 Ω load (1 A). The datasheet gives V_th = 1.0 V min, 1.8 V typ, 2.5 V max. Will every board work?

* **Source & Skill Tag:** [1] §3.1.5 Manufacturing spread of FET characteristics (threshold spread), §3.1.4 FET drain characteristics | Power Electronics & BMS
* **1. Direct Answer:**
No. The **typical** part, with 1.5 V of overdrive, is well into its linear region: **0.97 A**, V_DS **0.38 V**, **0.37 W**. The **minimum-V_th** part is even better (**0.23 W**). But a **maximum-V_th** part has only 0.8 V of overdrive at 3.3 V. Its saturation current, `k·0.8² = 0.64 A`, is below what the load wants, so it stays in the current-source region. The load gets **0.64 A**, the drain sits at **4.3 V**, and the MOSFET dissipates **2.77 W**. A small SOT-23 part would overheat. (On the way through, every part briefly passes the worst case of **3 W** at V_DS = 6 V.) The fix: choose a logic-level MOSFET whose **R_DS(on) is specified at V_GS = 2.5 V** (or lower), or add a gate driver or level shifter to get 10 V of drive.

* **2. Step-by-Step Calculation:**
1. Model: k = 1 A/V² for all three parts; the load would draw 12 V/12 Ω = 1 A.
2. V_th = 2.5 V: overdrive 0.8 V → `I_sat = 1 × 0.8² = 0.64 A` (simulated **0.640 A**); `V_DS = 12 − 0.64 × 12 = 4.32 V`; `P = 4.32 × 0.64 = 2.77 W`.
3. V_th = 1.8 V: `r_DS ≈ 1/(2k × 1.5) = 0.33 Ω` → about 0.97 A; simulated **0.969 A, 0.378 V, 0.366 W**.
4. V_th = 1.0 V: simulated **0.981 A, 0.234 V, 0.229 W**.
5. Worst-case transition: maximum power when V_DS = V/2: `(6 V)²/12 Ω = 3.0 W` (simulated peak **3.00 W** for all three parts).

* **3. Tricky Points Top Companies Ask:**
- **V_th is not the "turn-on voltage".** It's where the FET just starts to conduct (250 µA). Look for the R_DS(on) line at your actual V_GS; if the datasheet doesn't list one at 2.5 V or 3.3 V, the part isn't guaranteed to work there.
- **Temperature helps and hurts:** V_th drops when hot (more current), but R_DS(on) rises about 0.5 %/K. At low temperature V_th rises, so cold start is the worst case for a weak gate drive.
- **The GPIO itself sags under load,** and a battery-powered MCU at 2.8 V makes things worse. Use the minimum V_OH, not 3.3 V.
- **Slow edges from a GPIO** (tens of ns with gate capacitance) are fine at low frequency, but each edge passes through the 3 W region. In PWM above a few kHz, that switching loss counts.
- **Bench symptom:** one board in twenty has a warm MOSFET and a dim load. Measure V_DS when on; anything over a few hundred mV at full load means insufficient gate drive.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Design to V_th(max), not V_th(typ).**" Gate drive must exceed V_th(max) by enough to reach the specified R_DS(on).

* **5. Circuit Diagram:** ![KiCad schematic for Question 7](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_7.svg)
KiCad source: `schematics/kicad/q3_7.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: load current and MOSFET dissipation versus gate voltage for V_th = 1.0, 1.8 and 2.5 V parts](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_7.png)

**Key points (from the simulation):**

- At V_GS = 3.3 V: min-V_th **0.98 A / 0.23 W**, typ **0.97 A / 0.37 W**, max-V_th **0.64 A / 2.77 W**.
- The max-V_th part is still in its current-source region; it is fully on only above about V_GS = 3.5 V.
- All three parts pass through a **3.0 W** peak on the way on.

## Question 8: How do you measure a MOSFET's threshold voltage on the bench, and why does your number differ from a colleague's by 70 mV?

* **Source & Skill Tag:** [1] §3.1.4 FET drain characteristics (Figure 3.14, extrapolated threshold), §3.1.5 Manufacturing spread of FET characteristics | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Tie the gate to the drain ("diode-connected") and force a current into it from a current source; then read V_GS. With V_DS = V_GS the FET is always in saturation, so `I_D = k(V_GS − V_th)²`. The difference comes from the **definition**. A datasheet defines V_th as V_GS at a small current (here 250 µA): the simulation gives **2.171 V**. At 1 mA it reads **2.241 V**. The physical threshold of the square-law model is found by plotting **√I_D against V_GS**: it is a straight line whose intercept is **V_th = 2.100 V** and whose slope squared is **k = 50 mA/V²**. So two "V_th" measurements at different currents, or one by extrapolation, legitimately differ by 70 mV.

* **2. Step-by-Step Calculation:**
1. From `I_D = k(V_GS − V_th)²`: `V_GS = V_th + √(I_D/k)`.
2. At 250 µA: `2.100 + √(0.25/50) = 2.100 + 0.071 = 2.171 V` (simulated **2.171 V**).
3. At 1 mA: `2.100 + 0.141 = 2.241 V`; at 10 mA: `2.100 + 0.447 = 2.547 V` (simulated **2.241 V**, **2.547 V**).
4. Straight-line fit of √I_D versus V_GS between 2 and 8 mA: intercept **2.100 V**, slope² **50.0 mA/V²**.

* **3. Tricky Points Top Companies Ask:**
- **Use a current source, not a voltage source.** Sweeping V_GS on a power MOSFET can let I_D run away, and heating changes V_th during the measurement. A current source with short pulses keeps the die cold.
- **Temperature matters:** V_th falls about 2–6 mV/K. A part that self-heats by 20 K reads 50–100 mV low. Pulse the measurement, or let it settle and record the case temperature.
- **Subthreshold leakage:** below V_th the current falls exponentially, not to zero. In µA circuits, a FET "below threshold" still conducts.
- **Curve tracers and SMUs** do this automatically. With only a bench supply, a large series resistor (10 kΩ from 12 V) is a crude ~1 mA current source.
- **The same diode connection is the reference side of a MOSFET current mirror.**

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Diode-connect it, force current, read V_GS; plot √I to find the true V_th.**" Always state the current with the number.

* **5. Circuit Diagram:** ![KiCad schematic for Question 8](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_8.svg)
KiCad source: `schematics/kicad/q3_8.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: V_GS of a diode-connected MOSFET versus forced current, and the √I_D extrapolation to V_th](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_8.png)

**Key points (from the simulation):**

- V_GS = **2.171 V** at 250 µA, **2.241 V** at 1 mA, **2.547 V** at 10 mA.
- √I_D versus V_GS is a straight line: intercept **V_th = 2.100 V**, slope² **k = 50 mA/V²**.

## Question 9: A MOSFET differential pair in a precision front-end shows an 8 mV input offset on some boards, but not on the bench prototype. A 2 W regulator sits 5 mm from the pair. What is going on, and how do IC designers lay out matched pairs?

* **Source & Skill Tag:** [1] §3.1.5 Manufacturing spread of FET characteristics (matching, Figure 3.18) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
A differential pair only cancels what is **identical** in its two halves. A temperature difference between the two FETs shifts their thresholds differently (V_th falls a few mV per kelvin). A hot regulator close to one side of a discrete pair can easily give **2 K** between the two, so **ΔV_th ≈ 8 mV**. That appears directly as an **8 mV input offset**: with a differential gain of about **32**, the output already sits at **0.25 V** with zero input. The fixes: keep heat sources away, place the pair symmetrically about any gradient, or use a dual in one package, thermally coupled. Inside ICs, designers use **interdigitated** or **common-centroid** (ABBA) layouts, so a linear gradient affects both devices equally; in the simulation that leaves **0.5 mV**.

* **2. Step-by-Step Calculation:**
1. Each FET carries 1 mA (2 mA tail), k = 10 mA/V²: `g_m = 2√(k·I_D) = 2√(10 m × 1 m) = 6.32 mS`.
2. Differential gain `g_m·R_D = 6.32 mS × 5 kΩ = 31.6` (simulated **31.6**).
3. Gradient: 2 K × about −4 mV/K ≈ 8 mV of ΔV_th.
4. Output offset at V_in = 0: `8 mV × 31.6 = 0.253 V` (simulated **0.253 V**); input-referred offset **8.0 mV**.
5. Common-centroid residual 0.5 mV → 16 mV at the output (simulated **0.016 V**).

* **3. Tricky Points Top Companies Ask:**
- **Thermal gradients come from your own board:** regulators, power resistors, even the output stage of the same op-amp. Draw the isotherms on the layout and place matched parts on one.
- **Common-centroid** cancels a *linear* gradient; non-linear gradients (a hot spot right next to the pair) still leave some error.
- **Mechanical stress** on the die (package stress, board flexing) also unbalances matched pairs. Precision parts are sensitive to how they are soldered and mounted.
- **Air currents** create slowly varying gradients: an offset that wanders when someone walks past is thermal. Cover the circuit or add a small shield.
- **Thermocouple effects** at copper–solder–lead junctions add µV-level offsets that also need a symmetric layout.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A matched pair is only matched at the same temperature.**" About 1 K of difference is a few millivolts of offset; place pairs on an isotherm, or interleave them.

* **5. Circuit Diagram:** ![KiCad schematic for Question 9](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_9.svg)
KiCad source: `schematics/kicad/q3_9.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: differential-pair output versus input with 0, 8 mV and 0.5 mV threshold mismatch](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_9.png)

**Key points (from the simulation):**

- Differential gain **31.6** for the matched pair.
- 8 mV of ΔV_th: the zero crossing moves to **−8.0 mV**; output **0.25 V** at zero input.
- Common-centroid residual of 0.5 mV: offset **0.50 mV**.

## Question 10: A common-source stage runs at I_D = 1 mA with a 10 kΩ drain resistor. What gain do you get with a JFET (I_DSS 5 mA, V_P −2 V), a 2N7000-class MOSFET, and an npn BJT? Why are FET stages less linear than you'd hope?

* **Source & Skill Tag:** [1] §3.1.6 Basic FET circuits, §3.1.1 FET characteristics (transconductance) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The voltage gain of a common-source stage is `g_m·R_D`, so it comes down to transconductance at 1 mA. A BJT has `g_m = I_C/V_T = 40 mS`, gain **400**. A square-law FET has `g_m = 2I_D/(V_GS − V_th)`, which is much smaller, because its "overdrive" is hundreds of millivolts instead of 25 mV. The JFET gives **2.24 mS → gain 22.4**, the 2N7000-class MOSFET **10.2 mS → gain 102**. The square law also distorts: with 50 mV peak in, the MOSFET drain swings **−5.4 V / +4.8 V**, about 6 % second harmonic. FETs are chosen for their nearly infinite input impedance and low current noise, not for gain.

* **2. Step-by-Step Calculation:**
1. JFET bias for 1 mA: `V_GS = V_P(1 − √(I_D/I_DSS)) = −2 × (1 − 0.447) = −1.106 V`.
2. JFET `g_m = 2√(I_DSS·I_D)/|V_P| = 2√(5 m × 1 m)/2 = 2.24 mS` → gain `2.24 m × 10 k = 22.4` (simulated **22.4**).
3. MOSFET (k = 26 mA/V²): `V_GS − V_th = √(1/26) = 0.196 V`; `g_m = 2√(k·I_D) = 10.2 mS` → gain **102** (simulated **102.0**).
4. BJT: `g_m = 1 mA / 25 mV = 40 mS` → gain 400.
5. Distortion: `i_d = g_m·v + k·v²`; relative 2nd harmonic `k·v/(2g_m) = 0.026 × 0.05/(2 × 0.0102) = 6.4 %`. Simulated swing **+4.77 / −5.42 V** → (5.42 − 4.77)/2 ÷ 5.1 = 6.4 %.

* **3. Tricky Points Top Companies Ask:**
- **A FET's g_m grows only as √I_D** (linearly for a BJT). Quadrupling the current only doubles the FET's gain.
- **At very low currents (subthreshold) a MOSFET behaves like a BJT,** with an exponential law and g_m ≈ I_D/(n·V_T). Micropower CMOS circuits exploit this.
- **The square law distorts less at larger overdrive:** the JFET (larger V_GS − V_P for the same current) gives only ~1.4 % with 50 mV in (simulated +1.10/−1.13 V). Source degeneration linearizes further at the cost of gain.
- **The DC operating point shifts with signal,** because the average of v² isn't zero: the MOSFET drain moved from 9.99 V to 9.68 V. Watch for this in DC-coupled chains.
- **High gain from FETs** needs an active (current-source) load or a cascode, or a FET input stage followed by a BJT or op-amp (the hybrid circuits of §3.2.3).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**BJT g_m = I/25 mV; FET g_m = 2I/(V_GS − V_th), and V_GS − V_th is hundreds of mV.**" FETs give 5–20× less gain at the same current.

* **5. Circuit Diagram:** ![KiCad schematic for Question 10](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_10.svg)
KiCad source: `schematics/kicad/q3_10.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: common-source output for a JFET and a MOSFET at 1 mA, and square-law distortion with 50 mV input](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_10.png)

**Key points (from the simulation):**

- 10 mV peak in: JFET **0.22 V** peak out (gain **22.4**); MOSFET **1.02 V** (gain **102**).
- 50 mV peak into the MOSFET: **−5.4 V / +4.8 V** swing, an asymmetric, square-law waveform.
- The npn BJT reference at the same current would give a gain of 400.

## Topic reference — T3.2: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §3.1.4 | FET drain characteristics | 137–138 | Q3.7, Q3.8 |
| §3.1.5 | Manufacturing spread of FET characteristics | 138–140 | Q3.6, Q3.7, Q3.8, Q3.9 |
| §3.1.6 | Basic FET circuits | 140–141 | Q3.10 |
| §3.2.2 | JFET current sources | 142–146 | Q3.6 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T3.3 JFET Current Sources

## Question 11: A JFET with its gate tied to its source makes a two-terminal current source. How good is it, and what changes when you add a 1 kΩ source resistor (gate to the bottom of the resistor)? Give current, output resistance and compliance.

* **Source & Skill Tag:** [1] §3.2.2 JFET current sources (Figures 3.20, 3.21, 3.23) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
With **V_GS = 0** the JFET passes **I_DSS** as soon as it is in saturation, i.e. above `V_DS = V_GS − V_P = 2 V`. The simulated part (I_DSS 5 mA, λ = 0.005 /V) gives **5.25 mA** at 10 V with an output resistance of only **40 kΩ** (`1/λI`). The current is set by the part's I_DSS, which spreads 5:1, so it isn't programmable. With a **1 kΩ source resistor**, the current settles where `V_GS = −I·R_S`: **1.09 mA**. The resistor is local negative feedback, so the output resistance rises to **651 kΩ** (about `r_o(1 + g_m·R_S)`), and the source regulates from just **0.87 V**. The price: you get less than I_DSS, and the exact value still depends on the part (Q3.6), so trim R_S if you need accuracy.

* **2. Step-by-Step Calculation:**
1. V_GS = 0: `I = I_DSS(1 + λV_DS) = 5 mA × 1.05 = 5.25 mA` at 10 V (simulated **5.250 mA**); `r_o = 1/(λ·I) = 1/(0.005 × 5 m) = 40 kΩ` (simulated **40 kΩ**).
2. With R_S = 1 kΩ: `I = 1.25 mA/V² × (2 − 1000·I)²` → `1.25I² − 6I + 5 = 0` (I in mA) → **1.07 mA**; with λ at 10 V the simulation gives **1.087 mA**.
3. Transconductance there: `g_m = 2√(I_DSS·I)/|V_P| = 2√(5 × 1.09)/2 = 2.33 mS`; `r_o = 1/(0.005 × 1.09 m) = 183 kΩ`.
4. Output resistance: `r_o(1 + g_m·R_S) ≈ 183 k × 3.33 ≈ 610 kΩ` (simulated **651 kΩ**).
5. Compliance: saturation starts at `V_DS = V_GS − V_P` = 2 V (R_S = 0) and `−1.13 + 2 = 0.87 V` (R_S = 1 k).

* **3. Tricky Points Top Companies Ask:**
- **"Current regulator diodes"** (1N5283–1N5314 family) are exactly this: a JFET with its gate tied to the source, selected and graded by current.
- **The bigger R_S, the lower and more stable the current** (better r_out, lower tempco near the zero-TC point of Q3.13), but the smaller the current for a given I_DSS.
- **A cascode** (Q3.15) or an op-amp loop is the way to get MΩ to GΩ output resistance; a single JFET gives tens to hundreds of kΩ.
- **Breakdown sets the top of the compliance range:** typically 25–40 V for small JFETs. Above that the gate–drain junction avalanches.
- **Bench check:** sweep the voltage across the source with a lab supply and measure the current; the slope above the knee is 1/r_out.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Gate to source: I_DSS, whatever it happens to be. Add R_S: less current, much flatter.**" Feedback (R_S, cascode, op-amp) buys output resistance.

* **5. Circuit Diagram:** ![KiCad schematic for Question 11](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_11.svg)
KiCad source: `schematics/kicad/q3_11.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: current versus voltage of a JFET current sink with V_GS = 0 and with a 1 kΩ source resistor](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_11.png)

**Key points (from the simulation):**

- V_GS = 0: **5.25 mA** at 10 V, r_out **40 kΩ**; needs **2 V** to regulate.
- R_S = 1 kΩ: **1.09 mA**, r_out **651 kΩ**, regulates from **0.87 V**.
- From 10 V to 20 V the current changes by 4.8 % without R_S and by 1.4 % with it.

## Question 12: An indicator LED must look the same on a 9 V and a 24 V version of a product. Compare a 4.7 kΩ series resistor with a JFET current regulator (JFET + 560 Ω). What does the regulator dissipate?

* **Source & Skill Tag:** [1] §3.2.2 JFET current sources (Figure 3.22, current regulator diode) | Power Electronics & BMS
* **1. Direct Answer:**
With a resistor the LED current follows the supply: **1.50 mA** at 9 V, **4.68 mA** at 24 V, **3.1×** brighter. A JFET with a 560 Ω source resistor is a two-terminal current regulator. Once it has about 2 V across it, the current hardly moves: **1.61 mA** at 9 V and **1.69 mA** at 24 V (**+5 %**). The regulator absorbs the extra voltage, so it dissipates **37 mW** at 24 V, trivial for a SOT-23 part. The same idea gives constant LED current from a battery that sags from 4.2 V to 3.0 V, constant bias current in a sensor, or a constant trickle current from a wide-range bus. For more than ~10 mA, use a transistor or IC current regulator.

* **2. Step-by-Step Calculation:**
1. Self-bias current: `I = 1.25 mA/V² × (2 − 0.56 k·I)²` → `0.392I² − 3.8I + 5 = 0` (mA) → **1.57 mA**; simulated **1.61 mA** at 9 V including λ.
2. LED (V_f ≈ 1.9 V) with 4.7 kΩ: `(9 − 2.0)/4.7 k ≈ 1.5 mA` and `(24 − 2.0)/4.7 k ≈ 4.7 mA` (simulated **1.50 / 4.68 mA**).
3. Regulator voltage at 24 V: `24 − 1.9 − 0.03 ≈ 22 V`; `P = 22 V × 1.69 mA = 37 mW` (simulated **37.2 mW**).
4. Current change 9 → 24 V: `1.687/1.607 = +5.0 %` (λ = 0.01 /V in the model).

* **3. Tricky Points Top Companies Ask:**
- **Headroom:** the regulator needs `V_LED + ~2 V` to work; below about 4 V the LED dims and then goes out. For low supplies use an LDO-style current source or a small switching LED driver.
- **Tolerance is the JFET's I_DSS spread** (Q3.6). Current-regulator diodes are sold pre-selected (±10 %); a discrete JFET needs R_S trimmed or a part-sorting step.
- **Power at the highest voltage** sets the package: 50 V × 2 mA = 100 mW is fine; 50 V × 20 mA = 1 W is not.
- **Brightness depends on current, not voltage,** so a current source also cancels LED V_f spread and temperature drift.
- **Reverse polarity:** the JFET's gate–channel diode conducts backwards, so add a series diode if the supply can be reversed.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A resistor sets voltage over resistance; a current regulator sets current, period.**" Needs ~2 V of headroom, dissipates (V_supply − V_load) × I.

* **5. Circuit Diagram:** ![KiCad schematic for Question 12](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_12.svg)
KiCad source: `schematics/kicad/q3_12.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: LED current versus supply voltage with a JFET current regulator and with a resistor, and the regulator's dissipation](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_12.png)

**Key points (from the simulation):**

- JFET regulator: **1.61 mA** at 9 V, **1.69 mA** at 24 V (+5 %).
- 4.7 kΩ resistor: **1.50 mA** at 9 V, **4.68 mA** at 24 V (×3.1).
- Regulator dissipation at 24 V: **37 mW**.

## Question 13: A JFET current source passes the room-temperature test, but in the 75 °C box test its current has moved 12 %. Why, and is there a bias current at which the drift disappears?

* **Source & Skill Tag:** [1] §3.2.2 JFET current sources (temperature behaviour), §3.3.1 Drain current versus gate voltage | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Two effects with opposite signs change the JFET current with temperature. The pinch-off voltage magnitude grows by about **2.2 mV/K**, which raises the current at a fixed V_GS. The channel mobility falls (roughly as T^−1.5), which lowers it. Near **I_DSS** mobility wins: **−0.23 %/K**, so at V_GS = 0 the current falls from 4.95 to 4.37 mA between 25 °C and 75 °C (−12 %). Near **pinch-off** the threshold shift wins: **+1.8 %/K**. In between they cancel at a **zero-temperature-coefficient point**: here **V_GS = −1.11 V**, i.e. about **0.89 V above pinch-off**, at **I_D ≈ 1.0 mA**. Choose R_S so the source runs there (≈ 1.1 kΩ for this part) and the drift nearly vanishes. Each part has its own ZTC current, so precision designs trim per part or use an op-amp-based source.

* **2. Step-by-Step Calculation:**
1. Model: `I_D = β(V_GS − V_P)²` with `V_P(T) = −2 − 0.0022(T − 25)` and `β ∝ (T/298 K)^−1.5`.
2. Fractional change: `dI/I = dβ/β + 2·d(V_GS − V_P)/(V_GS − V_P)`. With `dβ/β = −1.5/298 = −0.50 %/K` and `dV_P = −2.2 mV/K`: zero when `V_GS − V_P = 2 × 2.2 mV / 0.005 = 0.88 V`.
3. Simulated crossing: **V_GS = −1.108 V** → `V_GS − V_P = 0.89 V`; `I_D = 1.25 mA/V² × 0.89² = 0.99 mA` (simulated **0.995 mA**).
4. At V_GS = 0: 25 °C **4.95 mA**, 75 °C **4.37 mA** → −0.23 %/K. At V_GS = −1.8 V: **+1.81 %/K**.
5. R_S for the ZTC point: `1.108 V / 0.995 mA ≈ 1.1 kΩ`.

* **3. Tricky Points Top Companies Ask:**
- **MOSFETs have the same crossover** (Q3.52, T3.11): below it the current rises with temperature, which can cause thermal runaway in linear power stages.
- **Self-heating counts as temperature too:** a JFET source dropping 20 V at 2 mA warms itself by several kelvin. Measure after it settles.
- **Box-test discipline:** log the current against the DUT temperature, not the chamber set point, and let the board soak.
- **The ZTC current is low** (well below I_DSS), so a zero-drift source gives less current than you might want; parallel parts or a different JFET give more.
- **Gate leakage also doubles every ~10 °C** (T3.5), which matters for high-impedance JFET circuits at high temperature.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**JFET current falls with heat near I_DSS and rises near pinch-off; about 0.6–0.9 V above V_P it stands still.**" Bias there for a stable source.

* **5. Circuit Diagram:** ![KiCad schematic for Question 13](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_13.svg)
KiCad source: `schematics/kicad/q3_13.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: JFET transfer curves at 25 °C and 75 °C crossing at the zero-tempco point, and the current tempco versus V_GS](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_13.png)

**Key points (from the simulation):**

- The 25 °C and 75 °C curves cross at **V_GS = −1.11 V, I_D = 0.99 mA**.
- At I_DSS: **−0.23 %/K** (4.95 → 4.37 mA over 50 K).
- Near pinch-off (V_GS = −1.8 V): **+1.8 %/K**.

## Question 14: An npn emitter follower drives 100 pF of trace and input capacitance. Its rising edges are 8 ns but its falling edges take about 200 ns. Why, and why is a JFET current sink a better pull-down than an emitter resistor?

* **Source & Skill Tag:** [1] §3.2.2 JFET current sources (Figures 3.24, 3.26, design example: follower with JFET pull-down) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
A follower is **asymmetric**. On a rising edge the transistor sources as much current as the load needs, so the edge is fast (**8 ns** here). On a falling edge the transistor turns off, and only the pull-down discharges the capacitance: `dV/dt = I/C`. With a **JFET 2 mA sink** the current stays constant, so the output ramps linearly at **20 V/µs** and falls 4.5 V in **191 ns**. A **7.5 kΩ resistor** to −10 V gives the same 2 mA at the top, but its current falls as the output falls, so the edge takes **263 ns**. To match the JFET you would need a smaller resistor, which wastes more current all the time. For fast falling edges into capacitive loads, use a push-pull output stage instead of a single follower.

* **2. Step-by-Step Calculation:**
1. JFET sink current (J1 with 330 Ω): ≈ 2.1 mA → `dV/dt = 2.1 mA / 100 pF = 21 V/µs` (simulated average slew **20.9 V/µs**).
2. Output swing −0.45 V to 4.53 V; JFET fall (10–90 %) **191 ns**.
3. Resistor: current `(V_out + 10)/7.5 k` falls from 1.93 mA (at 4.5 V) to 1.27 mA (at −0.45 V); simulated fall **263 ns**, average slew **15.2 V/µs**.
4. To get 2 mA at the bottom (−0.45 V) with a resistor: `9.55 V/2 mA = 4.8 kΩ`, which draws 3 mA at the top: 50 % more standing current.
5. Rising edge: limited only by the npn and the source, **8 ns**.

* **3. Tricky Points Top Companies Ask:**
- **Slew asymmetry is a classic follower bug:** a scope on the output shows a fast rise and a slow, straight (current-limited) fall. That straight ramp is the signature of a current-starved node.
- **Long traces and cables are capacitance:** 100 pF is about 1 m of coax or a long PCB trace with several inputs on it.
- **Push-pull** (complementary followers, or an op-amp/buffer IC) fixes it; the JFET sink only makes the single follower more efficient.
- **Bias current in the follower** also sets its output impedance and its distortion at high frequency.
- **Logic analogue:** open-drain buses (I²C) have the same asymmetry in reverse: fast fall (transistor), slow rise (pull-up resistor, RC). Active pull-ups/current sources are the cure there too.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A follower pushes hard one way and only lets go the other way.**" Falling slew = pull-down current / load capacitance.

* **5. Circuit Diagram:** ![KiCad schematic for Question 14](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_14.svg)
KiCad source: `schematics/kicad/q3_14.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: emitter-follower output into 100 pF with a resistor pull-down and with a JFET current sink](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_14.png)

**Key points (from the simulation):**

- Rising edge **8 ns** in both cases.
- Falling edge: JFET sink **191 ns**, a straight ramp at **20.9 V/µs**; resistor **263 ns**, an exponential tail.
- Output swings from **−0.45 V** to **4.53 V** (one V_BE below the input).

## Question 15: How does a cascode improve a JFET current sink? Compare a single JFET with 1 kΩ source resistor and the same with a second JFET stacked on top, over 5–25 V.

* **Source & Skill Tag:** [1] §3.2.2 JFET current sources (Figure 3.27, cascode JFET current sink) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A single JFET's current still rises with drain voltage, because the channel shortens (λ) and its drain–gate capacitance and leakage see the whole voltage swing. In a **cascode**, a second JFET (with a *larger* pinch-off voltage) sits on top with its gate at the bottom of the source resistor. It holds the lower JFET's drain at a nearly constant `|V_GS2|`, **2.70–2.76 V** here, whatever the load voltage. The lower JFET then sees almost no change, and the upper one adds its own feedback. The simulated output resistance goes from **0.67 MΩ** to **209 MΩ**. The current changes by **+2.8 %** from 5 to 25 V for the single device, and **+0.01 %** for the cascode. The cost is about 2–3 V more compliance and a second, carefully chosen part.

* **2. Step-by-Step Calculation:**
1. Single JFET + 1 kΩ: simulated **1.095 mA** at 15 V, r_out **0.67 MΩ**: `20 V / 0.67 MΩ ≈ 30 µA` change over 5–25 V (+2.8 %).
2. Cascode: lower JFET drain moves only from 2.70 to 2.76 V (60 mV) for a 20 V change at the top: the upper JFET attenuates the swing by about 330×.
3. Output resistance ≈ `r_out(single) × (1 + g_m2·r_o2)`-type gain: simulated **209 MΩ** (+0.009 % current change).
4. Condition: `|V_P2| > |V_GS1| + V_DS(sat)1`, i.e. the top JFET (V_P −4 V) must give the bottom one at least ~2 V of drain voltage.

* **3. Tricky Points Top Companies Ask:**
- **The cascode also removes the Miller effect** in amplifiers: the lower device's drain doesn't move, so its C_gd isn't multiplied (§3.2.3, Q3.28 idea).
- **Choose the parts:** the upper JFET needs a larger |V_P| (or I_DSS) than the lower one, or the lower one is pushed out of saturation.
- **Compliance cost:** minimum voltage across the cascode ≈ 2.7 V + the upper JFET's own saturation voltage; budget it in low-voltage designs.
- **At high frequency** the output impedance is set by capacitance, not by the DC r_out; 209 MΩ ∥ 1 pF is only 160 kΩ at 1 MHz.
- **Measuring 200 MΩ** needs care: the current changes by nanoamps, below most DMMs' resolution and comparable to leakage; use a picoammeter or a differential method.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Stack a second FET to hold the first one's drain still.**" A cascode multiplies output resistance by about the top device's gain (×100–1000).

* **5. Circuit Diagram:** ![KiCad schematic for Question 15](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_15.svg)
KiCad source: `schematics/kicad/q3_15.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: current versus voltage of a single JFET sink and a cascode JFET sink (zoomed current axis)](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_15.png)

**Key points (from the simulation):**

- Single JFET + 1 kΩ: r_out **0.67 MΩ**, **+2.8 %** current change from 5 V to 25 V.
- Cascode: r_out **209 MΩ**, **+0.01 %**.
- The lower JFET's drain stays at **2.70–2.76 V** across the whole sweep.

## Topic reference — T3.3: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §3.2.1 | Some representative JFETs: a brief tour | 141–142 | background |
| §3.2.2 | JFET current sources | 142–146 | Q3.11, Q3.12, Q3.13, Q3.14, Q3.15 |
| §3.3.1 | Drain current versus gate voltage | 165–166 | Q3.13 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T3.4 FET Amplifiers, Differential Pairs and Source Followers

## Question 16: A JFET common-source stage runs at about 1.1 mA with R_D = 8.2 kΩ and a 1 kΩ self-bias source resistor. What is its gain with and without a bypass capacitor across the source resistor?

* **Source & Skill Tag:** [1] §3.2.3 FET amplifiers (Figures 3.28–3.30, common-source amplifier) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The source resistor sets the bias (`V_GS = −I_D·R_S`, about −1.1 V here), and it also acts as **source degeneration** for the signal. **Bypassed** by a large capacitor, the source is an AC ground and the gain is the full `g_m·R_D`: the simulation gives **18.8** (g_m ≈ 2.3 mS). **Unbypassed**, the source follows the gate partly, and the gain drops to `R_D/(R_S + 1/g_m)` = **5.7**. That is a lower gain, but much more predictable (it depends mostly on resistor ratios) and more linear. A common compromise is to bypass only part of R_S. The drain sits at **11.1 V**, near the middle of the 20 V supply, which leaves room to swing both ways.

* **2. Step-by-Step Calculation:**
1. Drain current from the simulated drain voltage: `(20 − 11.07)/8.2 k = 1.09 mA`.
2. `g_m = 2√(I_DSS·I_D)/|V_P| = 2√(5 m × 1.09 m)/2 = 2.33 mS`; `1/g_m = 429 Ω`.
3. Bypassed: `A = g_m·(R_D ∥ r_o) ≈ 2.33 mS × 8.0 kΩ ≈ 18.7` (simulated **18.8**).
4. Unbypassed: `A = R_D/(R_S + 1/g_m) = 8.2 k/(1 k + 0.429 k) = 5.74` (simulated **5.70**).
5. Bypass capacitor: its reactance must be small compared with `R_S ∥ 1/g_m = 300 Ω` at the lowest frequency: 100 µF gives 1.6 Ω at 1 kHz; the low-frequency corner is `1/(2π × 300 Ω × 100 µF) ≈ 5 Hz`.

* **3. Tricky Points Top Companies Ask:**
- **Gain depends on g_m, which depends on the part:** with the bypass cap, gain spreads with I_DSS and V_P. Unbypassed (or with an op-amp loop) the gain is set mainly by resistors.
- **The bypass cap creates a low-frequency pole/zero pair;** a too-small cap gives a gain that rises with frequency and a slow settling after overloads.
- **Inverting stage:** the output is 180° out of phase with the input, as the plot shows.
- **Headroom:** the drain must stay above `V_S + (V_GS − V_P)` to keep the JFET in saturation; with 11.1 V on the drain and 1.1 V on the source there is plenty here.
- **A FET input is chosen for its input impedance (10¹² Ω, pA bias current),** not for its gain. A FET stage followed by a BJT or op-amp stage gets both (§3.2.3 hybrid amplifiers).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Bypassed: g_m·R_D. Unbypassed: R_D/(R_S + 1/g_m).**" Degeneration trades gain for predictability and linearity.

* **5. Circuit Diagram:** ![KiCad schematic for Question 16](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_16.svg)
KiCad source: `schematics/kicad/q3_16.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: JFET common-source output with the source resistor bypassed and unbypassed](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_16.png)

**Key points (from the simulation):**

- Bias: I_D ≈ **1.09 mA**, drain at **11.1 V**.
- 20 mV pk in: **0.38 V** pk out bypassed (gain **18.8**), **0.11 V** unbypassed (gain **5.7**).
- Both outputs are inverted relative to the input.

## Question 17: The same JFET stage (gain ≈ 19) is driven once from a 1 kΩ source and once from a 1 MΩ sensor. The JFET has only 4.5 pF input and 1.5 pF feedback capacitance. Why does the bandwidth drop from MHz to about 5 kHz?

* **Source & Skill Tag:** [1] §3.2.3 FET amplifiers (Figures 3.31–3.32, measured gain versus frequency, input capacitance) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The gate–drain capacitance C_gd sits between the input and an output that swings **A times larger and inverted**. Seen from the gate, it looks like `(1 + A)·C_gd`: the **Miller effect**. With A ≈ 19, the 1.5 pF becomes about 30 pF, so the total input capacitance is about **32 pF**. From a **1 kΩ** source that is irrelevant: the input pole is above 5 MHz, and the bandwidth (**2.58 MHz**) is set by R_D and the drain capacitance. From a **1 MΩ** source the input pole is `1/(2π × 1 MΩ × 32 pF)` = **5.0 kHz**. That is a 500× bandwidth loss from a 1.5 pF capacitor. The fixes: a **cascode** (keeps the drain still, so no Miller multiplication), a source-follower buffer first, a lower-gain first stage, or bootstrapping. On the PCB, keep the high-impedance gate trace short, guarded, and far from the drain.

* **2. Step-by-Step Calculation:**
1. Mid-band gain: simulated **18.8** (25.5 dB).
2. Miller capacitance: `C_in = C_gs + (1 + A)·C_gd = 3 pF + 19.8 × 1.5 pF ≈ 32.7 pF`.
3. With 1 MΩ: `f_3dB = 1/(2π × 1 MΩ × 32 pF) ≈ 5.0 kHz` (simulated **4.98 kHz**, which implies C_in = **31.9 pF**).
4. With 1 kΩ: the input pole would be at 5 MHz; the output node (8.2 kΩ with C_gd, 2 pF of probe/next stage and the device output capacitance, ≈ 7.5 pF) sets `f ≈ 1/(2π × 8.2 k × 7.5 p) ≈ 2.6 MHz` (simulated **2.58 MHz**).
5. At high frequency with 1 MΩ the response flattens at about −6 dB: C_gd now feeds the signal straight through, a feed-forward path.

* **3. Tricky Points Top Companies Ask:**
- **PCB capacitance multiplies too:** 0.5 pF of trace coupling from drain to gate is Miller-multiplied just like the device's C_gd. Layout of high-impedance amplifier inputs matters as much as the part choice.
- **The datasheet "C_iss" is not the input capacitance in circuit;** with gain, C_rss (= C_gd) dominates.
- **Cascode or bootstrapped circuits** keep the drain (or the whole JFET) from moving relative to the gate, so the effective capacitance stays a few pF.
- **Photodiodes and piezo sensors** (high-impedance sources) are where Miller effect bites hardest; transimpedance amplifiers are designed around it.
- **Probe loading:** a 10 MΩ / 10 pF scope probe on the gate of such a stage changes both its gain and its bandwidth. Probe the output, or use an active FET probe.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Feedback capacitance looks (1 + gain) times bigger from the input.**" High source impedance + gain = Miller pole; a cascode cures it.

* **5. Circuit Diagram:** ![KiCad schematic for Question 17](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_17.svg)
KiCad source: `schematics/kicad/q3_17.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: gain versus frequency of the JFET stage from a 1 kΩ and a 1 MΩ source](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_17.png)

**Key points (from the simulation):**

- Mid-band gain **18.8** (25.5 dB) in both cases.
- 1 kΩ source: **f_3dB = 2.58 MHz**, set by the drain node.
- 1 MΩ source: **f_3dB = 5.0 kHz**, i.e. C_in ≈ **32 pF** = C_gs + (1 + A)C_gd.

## Question 18: A JFET source follower with a 10 kΩ resistor to −12 V has an output offset of about +1 V and a gain of 0.96. How does a matched JFET current-source load fix both?

* **Source & Skill Tag:** [1] §3.2.6 Source followers (Figures 3.40–3.43, output impedance and the matched current-source follower) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
A source follower's output sits one V_GS away from its input. For a JFET V_GS is negative, so the output is *above* the input by `|V_GS|`, here **+1.01 V**, and that offset depends on the part's I_DSS and V_P. Its gain is `g_m·R/(1 + g_m·R)`, only **0.961** with g_m ≈ 2.5 mS and 10 kΩ, because the current (and so V_GS) changes as the output swings across the resistor. The cure (Figure 3.43): load the follower with a **matched JFET current source** whose source resistor equals the follower's. Both JFETs carry the same current with the same `V_GS = −I·R`, so the follower's offset **cancels to 0 mV**, and because the current no longer changes, the gain rises to **0.996**. It only works with a well-matched pair (a dual JFET in one package).

* **2. Step-by-Step Calculation:**
1. Resistor load: the operating point satisfies `I = (V_out + 12)/10 k` and `I = 1.25 mA/V² × (V_GS + 2)²` with `V_GS = V_in − V_out`.
2. At V_in = 0: V_GS ≈ −1.0 V → I ≈ 1.25 mA → output **+1.01 V** (simulated offset **1.007 V**).
3. Gain: `g_m = 2√(5 m × 1.25 m)/2 = 2.5 mS`; `g_m·R/(1 + g_m·R) = 25/26 = 0.962` (simulated **0.961**).
4. Matched source: J2 with R2 = R1 = 1 kΩ sets `I` such that `V_GS2 = −I·R2`. J1 carries the same I, so `V_GS1 = −I·R1` and `V_out = V_in` exactly (simulated offset **0.0 mV**).
5. The remaining gain error (simulated **0.9957**) comes from the finite output resistance of the current source (λ).

* **3. Tricky Points Top Companies Ask:**
- **Offset drifts with temperature** in the simple follower (V_GS tempco, Q3.13); the matched version cancels that drift as well, as long as both JFETs share the same temperature.
- **Output impedance** of a JFET follower is `1/g_m` (≈ 400 Ω here), far higher than a BJT follower's 25 Ω at 1 mA. Drive heavy loads with a BJT follower after the JFET.
- **Distortion** in the resistor-loaded follower comes from the changing current; the current-source load makes it nearly linear.
- **Bench symptom:** "the buffer adds a volt" is not a fault, it's V_GS. Unmatched replacement parts change it.
- **Supply headroom:** the input can only swing until the follower JFET leaves saturation (V_DS < V_GS − V_P) or the current-source JFET runs out of voltage.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A FET follower is offset by V_GS; a matched FET below it cancels V_GS.**" Same current, same R, same V_GS.

* **5. Circuit Diagram:** ![KiCad schematic for Question 18](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_18.svg)
KiCad source: `schematics/kicad/q3_18.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: JFET source follower output with a resistor load and with a matched current-source load](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_18.png)

**Key points (from the simulation):**

- Resistor load: offset **+1.01 V**, gain **0.961**.
- Matched JFET current source: offset **0.0 mV**, gain **0.996**; the output lies exactly on the input.

## Question 19: An n-channel MOSFET source follower, with its gate held at 7.5 V, feeds a load from a 12 V rail. How well does it regulate from 0.1 A to 2 A, and what does it dissipate?

* **Source & Skill Tag:** [1] §3.2.6 Source followers (output impedance 1/g_m), §3.1.1 FET characteristics | Power Electronics & BMS
* **1. Direct Answer:**
A source follower is the simplest linear pass element: the output is the gate voltage minus V_GS. But V_GS must grow with the load current (`V_GS = V_th + √(I/k)`), so the output sags: **5.27 V at 0.1 A, 4.79 V at 1 A, 4.50 V at 2 A**. That is equivalent to an output impedance of `1/g_m` ≈ **0.35 Ω** at 1 A, much worse than a regulator with feedback. The MOSFET drops the difference between 12 V and the output: **7.2 W at 1 A and 15 W at 2 A**, so it needs a real heat sink. An n-channel follower also needs its gate above the output by V_GS: from a 5 V rail it could not make 5 V out without a higher gate supply (charge pump). Real linear regulators close a loop around the pass device with an op-amp (Q4.3, T4.3).

* **2. Step-by-Step Calculation:**
1. Model: k = 2 A/V², V_th = 2 V.
2. At 0.1 A: `V_GS = 2 + √(0.1/2) = 2.22 V` → `V_out = 7.5 − 2.22 = 5.28 V` (simulated **5.27 V**).
3. At 1 A: `V_GS = 2 + 0.71 = 2.71 V` → **4.79 V**; at 2 A: `V_GS = 3.0 V` → **4.50 V** (simulated 4.791 V, 4.499 V).
4. Output impedance: `g_m = 2√(k·I) = 2√(2 × 1) = 2.83 S` → `1/g_m = 0.35 Ω` (simulated **0.353 Ω**).
5. Dissipation: `(12 − 4.79) × 1.0 A ≈ 7.2 W`; `(12 − 4.50) × 2.0 A = 15.0 W` (simulated **7.24 W**, **15.04 W**).

* **3. Tricky Points Top Companies Ask:**
- **N-channel versus p-channel pass devices:** an n-channel follower has low output impedance and is naturally stable, but needs gate drive above the output (high dropout without a charge pump). A p-channel common-source pass device gives low dropout but needs more careful loop compensation (LDOs).
- **Thermal design:** 15 W in a TO-220 needs about 4 K/W of total thermal resistance for a 60 K rise; a linear pass element in a high-ratio drop is a heater.
- **SOA:** a MOSFET in linear service at high V_DS must be checked against its DC SOA curve, which is often far below the "power rating" (T3.11).
- **Without feedback, V_th's temperature drift (−2 to −6 mV/K) moves the output up as the MOSFET heats.**
- **Paralleling followers** for more current needs source ballast resistors (Q3.51).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Follower out = gate − V_GS(I); Z_out = 1/g_m; heat = (V_in − V_out)·I.**" Add an op-amp loop to make it a regulator.

* **5. Circuit Diagram:** ![KiCad schematic for Question 19](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_19.svg)
KiCad source: `schematics/kicad/q3_19.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: MOSFET source-follower output voltage and dissipation versus load current](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_19.png)

**Key points (from the simulation):**

- V_out = **5.27 V** at 0.1 A, **4.79 V** at 1 A, **4.50 V** at 2 A.
- Output impedance **0.35 Ω** at 1 A (= 1/g_m).
- MOSFET dissipation **7.2 W** at 1 A, **15.0 W** at 2 A.

## Question 20: A JFET differential pair has a 1 % mismatch in its drain resistors. Compare a 6.55 kΩ tail resistor with a JFET current-source tail: how much does a ±3 V common-mode input leak into the differential output?

* **Source & Skill Tag:** [1] §3.2.4 Differential amplifiers (Figures 3.36–3.37, JFET differential amplifiers) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A differential pair rejects common-mode signals only if its tail current stays constant: then a common-mode input moves both sources together and nothing changes. With a **resistor tail**, a common-mode input changes the voltage across the resistor, so the tail current moves (**0.88 mA over ±3 V**). With mismatched drain resistors that current change becomes a differential output: common-mode gain **3.5 × 10⁻³**, CMRR **70 dB**. A **JFET current-source tail** holds the current within **0.015 mA**, so the common-mode gain falls to **5.5 × 10⁻⁵** and CMRR rises to **106 dB**, a 36 dB improvement with one extra part. The differential gain (`g_m·R_D` ≈ 11.2) is the same in both cases. The −48 mV static offset is the 1 % resistor mismatch itself.

* **2. Step-by-Step Calculation:**
1. Differential gain: `g_m·R_D = 2.24 mS × 5.025 kΩ = 11.2` (each JFET at 1 mA).
2. Resistor tail: `ΔI_tail ≈ ΔV_CM/R_tail = 6 V/6.55 kΩ = 0.92 mA` (simulated **0.88 mA**).
3. Common-mode gain from the mismatch: each drain moves by `ΔI_tail/2 × R_D`, and the two moves differ by the 1 %: `A_cm ≈ ΔR_D/(2R_tail) = 50/(2 × 6550) = 3.8 × 10⁻³` (simulated **−3.5 × 10⁻³**); `CMRR = 20 log(11.2/0.0035) = 70 dB`.
4. Current-source tail (r_out ≈ hundreds of kΩ): tail change **0.015 mA**; `A_cm = 5.5 × 10⁻⁵` → CMRR **106 dB**.
5. Static output at V_CM = 0: `1 mA × 50 Ω ≈ 50 mV` from the 1 % mismatch (simulated −48 mV).

* **3. Tricky Points Top Companies Ask:**
- **CMRR has two parts:** the tail impedance and the matching of the two halves. A perfect tail with mismatched halves still converts *some* common mode; perfect matching with a poor tail also does.
- **Common-mode range:** at the top of the range the JFETs leave saturation (the curve's corner at about +3.6 V); this is the "input common-mode range" limit of an op-amp input stage.
- **At high frequency** the current source's capacitance lowers its impedance, so CMRR falls with frequency, as in every op-amp datasheet.
- **Tail resistors waste headroom** (they need a large voltage across them to approximate a current source); a current source does better with a few volts.
- **Matched dual JFETs** (and op-amps with JFET inputs) exist precisely to make this stage work with low offset.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A diff pair is only as good as its tail.**" Replace the tail resistor with a current source and CMRR improves by 30–40 dB.

* **5. Circuit Diagram:** ![KiCad schematic for Question 20](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_20.svg)
KiCad source: `schematics/kicad/q3_20.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: tail current and differential output versus common-mode input for a resistor tail and a JFET current-source tail](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_20.png)

**Key points (from the simulation):**

- Tail current over ±3 V of common mode: resistor **0.88 mA** change; JFET source **0.015 mA**.
- CMRR: **70 dB** with the resistor tail, **106 dB** with the current-source tail.
- Differential gain **11.2** in both cases; the 1 % drain-resistor mismatch gives a **−48 mV** static output offset.

## Topic reference — T3.4: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §3.2.3 | FET amplifiers | 146–152 | Q3.16, Q3.17 |
| §3.2.4 | Differential amplifiers | 152–155 | Q3.20 |
| §3.2.5 | Oscillators | 155–156 | background |
| §3.2.6 | Source followers | 156–161 | Q3.18, Q3.19 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T3.5 FETs as Variable Resistors; FET Gate Current

## Question 21: How do you use a JFET as a voltage-controlled resistor, and why does its resistance change with the signal? Show how feeding half the drain voltage back to the gate linearizes it.

* **Source & Skill Tag:** [1] §3.2.7 FETs as variable resistors (Figures 3.46–3.47) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Near V_DS = 0 a JFET's channel is a resistor whose value is set by the gate: `r_DS = 1/[2k(V_GS − V_P)]`. For the simulated part that is **200 Ω at V_GS = 0, 267 Ω at −0.5 V and 400 Ω at −1 V**. But the linear-region law has a `−V_DS²/2` term, so the resistance changes with the signal itself. At ±0.5 V the current is **12.5 %, 16.7 % and 25 %** off the straight line, which distorts any signal passing through. The classic fix: drive the gate with `(V_ctrl + V_DS)/2` through two equal resistors (100 kΩ each). The added `V_DS/2` on the gate exactly cancels the square term, so the I–V curve becomes a straight line: the simulated error at ±0.5 V drops to **0.0–0.8 %** for the same three resistances (with V_ctrl = 2·V_GS).

* **2. Step-by-Step Calculation:**
1. Linear region: `I_D = 2k[(V_GS − V_P)V_DS − V_DS²/2]` with k = I_DSS/V_P² = 1.25 mA/V².
2. Small-signal resistance: `r_DS = 1/(2k(V_GS − V_P))` = 1/(2.5 mA/V² × 2) = **200 Ω**; × 1.5 V → **267 Ω**; × 1 V → **400 Ω** (simulated 200, 267, 400 Ω).
3. Relative error at V_DS: `−V_DS/[2(V_GS − V_P)]` → at +0.5 V: −0.5/4 = **−12.5 %**, −0.5/3 = **−16.7 %**, −0.5/2 = **−25 %** (simulated exactly these; the sign flips at −0.5 V).
4. Linearized: `V_GS = V_ctrl/2 + V_DS/2` → `I_D = 2k(V_ctrl/2 − V_P)·V_DS`, no square term. Simulated residual **0.00 %, 0.27 %, 0.80 %**; part of it is simply the few µA flowing through the 200 kΩ divider.

* **3. Tricky Points Top Companies Ask:**
- **Keep the signal small:** even linearized, a JFET resistor works only while the channel stays in its linear region (|V_DS| well below |V_GS − V_P|) and the gate never forward-biases.
- **The divider must be high-impedance** compared with the controlled resistance, or it loads the signal; and the control voltage is now `2·V_GS`.
- **r_DS spreads with the part** (V_P, I_DSS) and drifts with temperature; use the JFET inside a feedback loop (AGC, oscillator amplitude control) where the loop sets the value.
- **MOSFETs work too,** with the same square-term problem; digital potentiometers and multiplying DACs have replaced many such circuits.
- **Classic application:** amplitude stabilization of a Wien-bridge oscillator (§3.2.5 background).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Feed half of V_DS to the gate and the JFET resistor straightens out.**" r_DS = 1/[2k(V_GS − V_P)] near zero.

* **5. Circuit Diagram:** ![KiCad schematic for Question 21](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_21.svg)
KiCad source: `schematics/kicad/q3_21.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: JFET I–V around zero with a plain and a linearized gate drive](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_21.png)

**Key points (from the simulation):**

- r_DS = **200 / 267 / 400 Ω** for V_GS = 0 / −0.5 / −1 V.
- Plain gate: **−12.5 / −16.7 / −25 %** deviation from a straight line at +0.5 V.
- Linearized gate: **0.00 / 0.27 / 0.80 %** for the same resistances.

## Question 22: An electronic attenuator uses a 1 kΩ resistor and a JFET (r_DS ≈ 400 Ω) as a voltage divider. The scope shows a lopsided sine at 1 V input. How bad is the distortion, and how does the linearizing gate network fix it?

* **Source & Skill Tag:** [1] §3.2.7 FETs as variable resistors (Figure 3.46, linearization) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The attenuation is set by `r_DS/(1 kΩ + r_DS)` ≈ **0.29**. But r_DS rises on one half-cycle and falls on the other (the `V_DS²` term), so the positive peak is taller than the negative one, i.e. **second-harmonic distortion**. It grows in proportion to the signal: **0.5 % at 0.1 V** in, **5.3 % at 1 V** in, plus 0.56 % third harmonic and a 15 mV DC shift. With the gate driven at `(V_ctrl + V_DS)/2` through two 100 kΩ resistors, the attenuation stays the same (**0.285**) but the simulated distortion falls below **0.01 %**. On the bench, a lopsided waveform from a JFET gain-control stage usually means the gate linearization network is missing or its resistors are mismatched.

* **2. Step-by-Step Calculation:**
1. r_DS at V_GS = −1 V: 400 Ω → divider `400/1400 = 0.286` (simulated 0.290 plain, 0.285 linearized).
2. Voltage across the JFET at 1 V in: ≈ 0.29 V pk. Fractional resistance change: `≈ V_DS/(2 × 1 V) = 14 %` at the peaks, in opposite directions on the two half-cycles.
3. That asymmetry produces mainly 2nd harmonic: simulated **H2 = 5.30 %** at 1 V and **0.51 %** at 0.1 V (scales with amplitude).
4. Linearized: H2 and H3 below 0.01 % (simulated 0.00 %).

* **3. Tricky Points Top Companies Ask:**
- **Distortion scales with signal amplitude:** keep the voltage across the FET small (tens of mV) if you can't linearize.
- **Second harmonic means asymmetry** (even-order); a balanced (push-pull) arrangement of two FETs also cancels it.
- **The DC shift** (15 mV) is the rectified 2nd harmonic; in a DC-coupled chain it looks like an offset that depends on signal level.
- **Matching of the two gate resistors matters:** a 10 % mismatch leaves part of the square term in.
- **Measuring it:** use the scope's FFT or an audio analyzer; a THD of a few percent is barely visible as asymmetry on a sine, but obvious in the spectrum.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A lopsided sine is second harmonic; the cure is symmetry.**" Linearize the gate, or keep the FET's voltage swing small.

* **5. Circuit Diagram:** ![KiCad schematic for Question 22](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_22.svg)
KiCad source: `schematics/kicad/q3_22.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: JFET attenuator output at 1 V input with a plain and a linearized gate](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_22.png)

**Key points (from the simulation):**

- Plain gate (V_GS = −1 V): H2 **0.51 %** at 0.1 V in, **5.30 %** at 1 V in (H3 0.56 %, 15 mV DC shift).
- Linearized gate: attenuation **0.285**, distortion **< 0.01 %**.

## Question 23: A sensor amplifier has a 1 GΩ bias resistor on a JFET input. At room temperature the offset is 10 mV; at 85 °C it is 640 mV, and on one board it is 160 mV even at 25 °C. Explain both, and how a guard ring helps.

* **Source & Skill Tag:** [1] §3.2.8 FET gate current (Figures 3.48–3.49, gate leakage versus temperature) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
A JFET gate is a reverse-biased diode, so its "input current" is diode leakage: about **10 pA** at 25 °C here, **doubling every 10 °C**. Through 1 GΩ that is **10 mV**; at 85 °C (64× more leakage, 640 pA) it is **640 mV**. The board with 160 mV at room temperature has a **surface leakage path**: about 100 GΩ (flux residue or moisture) from a +15 V trace to the input node injects 150 pA, i.e. **+150 mV**, and **782 mV** at 85 °C together with the gate leakage. A **guard ring**, a copper trace around the input node driven at the same voltage as the node (from the follower's output), intercepts that leakage. Because it has (almost) no voltage difference to the input, no current flows from it into the node, and the simulated offset returns to the gate-only curve.

* **2. Step-by-Step Calculation:**
1. Gate leakage: `I_G(T) = 10 pA × 2^((T − 25)/10)`: 10 pA at 25 °C, 640 pA at 85 °C.
2. Offset: `I × 1 GΩ`: **10.3 mV** at 25 °C and **640 mV** at 85 °C (simulated 10.35 / 639.6 mV).
3. Board leakage: `15 V / 100 GΩ = 150 pA` → +150 mV: simulated **159 mV** at 25 °C and **782 mV** at 85 °C.
4. Guarded: the leakage resistor sees `V_guard − V_node ≈ 0`, so it adds nothing (simulated identical to gate-only).

* **3. Tricky Points Top Companies Ask:**
- **"Input current is constant" is false for JFETs:** it doubles every 10 °C and also rises steeply with drain–gate voltage (impact ionization). Keep V_DG low in electrometer inputs.
- **Clean the board:** flux residue and fingerprints give 10⁹–10¹¹ Ω paths. Wash, bake, and conformal-coat high-impedance areas.
- **Guard on both sides of the board,** and use a guard trace on the top layer around the input pad and the bias resistor pads; air-wire or PTFE standoffs for the ultimate.
- **CMOS-input op-amps** have femtoamp bias at 25 °C but their ESD diodes leak too, also doubling per 10 °C.
- **Bench test:** heat the board with a hot-air gun while watching the offset; leakage-dominated offsets rise exponentially, while resistor-ratio offsets don't.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Gate leakage doubles every 10 °C; board leakage doesn't care about the part.**" Guard the node at its own voltage and the board leakage has nowhere to go.

* **5. Circuit Diagram:** ![KiCad schematic for Question 23](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_23.svg)
KiCad source: `schematics/kicad/q3_23.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: offset at a 1 GΩ input node versus temperature for gate leakage only, added board leakage, and a guarded node](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_23.png)

**Key points (from the simulation):**

- Gate leakage alone: **10 mV** at 25 °C, **640 mV** at 85 °C.
- With a 100 GΩ path to +15 V: **159 mV** at 25 °C, **782 mV** at 85 °C.
- Guard ring at the node voltage: back to the gate-only curve.

## Question 24: A MOSFET gate "draws no current". So why does the gate driver need to deliver about 1 A, and what happens if you drive a 2 nF gate through 1 kΩ instead of 10 Ω?

* **Source & Skill Tag:** [1] §3.2.8 FET gate current (dynamic gate current, Figure 3.50) | Power Electronics & BMS
* **1. Direct Answer:**
The gate draws no **DC** current, but it is a capacitor that must be charged: `I = C·dV/dt`. With a 10 V step through **10 Ω** the gate current peaks at **0.97 A**, and the MOSFET switches its 5 A load in **18 ns** (the drain falls in 8.4 ns). Through **1 kΩ** the peak is only **10 mA**, and the same charge takes **1.74 µs**: the drain takes **850 ns** to fall, all the while carrying current at high voltage, so switching losses rise by about 100×. The slow part is the **Miller plateau** (here at 3.7 V): the gate voltage stops rising while the gate current charges C_gd through the whole 24 V drain swing. Total gate charge is about **25 nC**, the number to use when sizing a gate driver: `t ≈ Q_g/I_gate`.

* **2. Step-by-Step Calculation:**
1. Peak gate current: `10 V / 10 Ω = 1 A` (simulated **0.974 A**); `10 V / 1 kΩ = 10 mA`.
2. Gate charge: `Q ≈ C_iss·V_plateau + C_rss·ΔV_D + C_iss·(10 − V_plateau) = 2 nF × 3.74 + 0.2 nF × 24 + 2 nF × 6.26 ≈ 24.8 nC` (simulated **24.8 nC**).
3. Miller plateau with 10 Ω: `I = (10 − 3.74)/10 = 0.63 A`; `t = Q_gd/I = 4.8 nC/0.63 A = 7.7 ns` (simulated drain fall **8.4 ns**).
4. With 1 kΩ: `I = 6.3 mA` → `4.8 nC / 6.3 mA = 770 ns` (simulated **850 ns**); full turn-on **1.74 µs**.
5. Driver power at 100 kHz: `Q_g·V·f = 25 nC × 10 V × 100 kHz = 25 mW`, independent of R_G.

* **3. Tricky Points Top Companies Ask:**
- **A 20 mA GPIO driving a power MOSFET** directly is effectively the 1 kΩ case: fine at 100 Hz, terrible at 100 kHz.
- **Gate resistor trade-off:** smaller R_G gives faster edges and lower switching loss, but more di/dt, dV/dt, ringing and EMI (T3.9, T3.10).
- **Driver ICs** (TC4420, UCC27511 class) provide 2–9 A peaks and are placed right at the MOSFET to keep the loop inductance small.
- **The plateau voltage depends on the load current** (V_th + I_D/g_m), so heavier loads give longer plateaus at the same R_G.
- **Turn-off is usually the critical edge:** the driver must sink the same charge, and a pull-down-only driver (open drain with a resistor pull-up) is asymmetric.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Switching time ≈ gate charge / gate current.**" 25 nC at 1 A is 25 ns; at 10 mA it is 2.5 µs.

* **5. Circuit Diagram:** ![KiCad schematic for Question 24](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_24.svg)
KiCad source: `schematics/kicad/q3_24.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: gate current and drain voltage of a power MOSFET driven through 10 Ω and 1 kΩ](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_24.png)

**Key points (from the simulation):**

- 10 Ω: gate current **0.97 A** peak, on in **18 ns** (drain fall 8.4 ns).
- 1 kΩ: **10 mA** peak, on after **1.74 µs** (drain fall 850 ns).
- Miller plateau at **3.7 V** in both cases; total gate charge **≈ 25 nC**.

## Question 25: To save the loss of a shunt resistor, a design measures load current from the voltage across a 10 mΩ MOSFET's R_DS(on). It reads correctly on the bench but 44 % high in the field. Why?

* **Source & Skill Tag:** [1] §3.2.7 FETs as variable resistors (the ON channel as a resistor), §3.1.1 FET characteristics | Power Electronics & BMS
* **1. Direct Answer:**
A fully-on MOSFET is a resistor, so `V_DS = I·R_DS(on)` does measure current. But R_DS(on) is a poor current-sense resistor: it rises by roughly **0.4–0.5 %/K** (silicon mobility falls with temperature) and also varies ±20–30 % from part to part and with gate drive. At 5 A the simulation gives **49.5 mV** at T_j = 25 °C, but **71.4 mV** at 125 °C (R_DS(on) × 1.45). Calibrated cold, the controller reads **7.2 A instead of 5 A (+44 %)**. A 50 ppm/K metal shunt would drift only **0.5 %** over the same range. R_DS(on) sensing is acceptable for over-current *protection* (with margin) or when compensated by a temperature sensor on the MOSFET; precise measurement (BMS coulomb counting, current-mode control) needs a real shunt or a sense-FET.

* **2. Step-by-Step Calculation:**
1. Cold: `V_DS = 5 A × 9.9 mΩ = 49.5 mV` (simulated **49.5 mV**; datasheet 10 mΩ minus lead resistance).
2. Hot (125 °C): R_DS(on) ≈ `10 mΩ × (1 + 0.0045 × 100) = 14.5 mΩ` → **71.4 mV**.
3. Indicated current with a cold calibration: `71.4/49.5 × 5 A = 7.21 A` → **+44 %**.
4. Metal-element shunt, 50 ppm/K: `50e-6 × 100 K = 0.5 %`.
5. Loss comparison at 5 A: 10 mΩ shunt adds `25 × 0.01 = 0.25 W`; R_DS(on) sensing adds nothing extra.

* **3. Tricky Points Top Companies Ask:**
- **Self-heating makes it worse:** the hotter the MOSFET runs (high current), the more it over-reads, which can make over-current trips happen early (safe side) but makes metering useless.
- **Gate-drive dependence:** R_DS(on) at 4.5 V drive can be 30–50 % higher than at 10 V; a sagging gate supply changes the reading.
- **Kelvin sensing:** measure at the die (source pin), not at the ground plane; a few mΩ of copper equals the whole R_DS(on).
- **Sense-FETs** (a small mirror section of the power MOSFET, current ratio 1:1000) give a much better-tracking measurement.
- **Synchronous buck controllers** use low-side R_DS(on) sensing for current limit with a temperature-compensated threshold; read how the IC compensates before trusting it.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**R_DS(on) is a thermometer pretending to be a shunt.**" +0.45 %/K: 100 K hotter reads 45 % high.

* **5. Circuit Diagram:** ![KiCad schematic for Question 25](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_25.svg)
KiCad source: `schematics/kicad/q3_25.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: MOSFET V_DS versus load current at 25 °C and 125 °C junction temperature](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_25.png)

**Key points (from the simulation):**

- 5 A: **49.5 mV** at 25 °C, **71.4 mV** at 125 °C.
- Calibrated cold, the hot reading is **7.21 A (+44 %)**.
- A 50 ppm/K shunt would change by only **0.5 %**.

## Topic reference — T3.5: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §3.2.7 | FETs as variable resistors | 161–163 | Q3.21, Q3.22, Q3.25 |
| §3.2.8 | FET gate current | 163–165 | Q3.23, Q3.24 |
| §3.2.5 | Oscillators | 155–156 | background |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T3.6 A Closer Look at JFETs: g_m versus I_D, Output Conductance, Capacitance

## Question 26: How does a JFET's transconductance depend on drain current, and how does it compare with a BJT at 0.1 mA, 1 mA and 5 mA?

* **Source & Skill Tag:** [1] §3.3.3 Transconductance versus drain current (Figures 3.53–3.54), §3.3.1 Drain current versus gate voltage | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
From the square law, `g_m = dI_D/dV_GS = 2√(I_DSS·I_D)/|V_P|`: it grows only as the **square root** of current. A BJT's `g_m = I_C/V_T` grows **linearly**. For the simulated JFET (I_DSS 5 mA, V_P −2 V): **0.71 mS at 0.1 mA**, **2.24 mS at 1 mA**, **5.0 mS at 5 mA**. A BJT gives **4, 40 and 200 mS**: **5.7×, 18× and 40×** more. The gap widens with current, because a BJT gains 26 mV of "overdrive" per e-fold of current while a FET needs a quadratic increase. So at equal current a JFET stage has far less gain; its virtues are near-zero input current, low current noise and high input impedance. (At very low currents, below the square-law region, real JFETs approach exponential behaviour and their g_m/I_D ratio approaches a BJT's; the simple model used here doesn't include that.)

* **2. Step-by-Step Calculation:**
1. `g_m = 2√(I_DSS·I_D)/|V_P|` with I_DSS = 5 mA, |V_P| = 2 V.
2. 0.1 mA: `2√(5 × 0.1)/2 = 0.707 mS`; 1 mA: `2√5/2 = 2.236 mS`; 5 mA: `2 × 5/2 = 5.0 mS` (simulated **0.707, 2.236, 4.995 mS**, from the slope of the swept transfer curve).
3. BJT: `I/25 mV` = 4, 40, 200 mS.
4. Ratios: 5.7, 17.9, 40.0.
5. Equivalent "g_m/I" efficiency: JFET at 1 mA has 2.24 V⁻¹ versus 40 V⁻¹ for the BJT.

* **3. Tricky Points Top Companies Ask:**
- **Higher-I_DSS parts give more g_m at the same current** (`g_m ∝ √I_DSS/|V_P|`); choose large-geometry JFETs (high I_DSS, low |V_P|) for low-noise, high-g_m inputs.
- **Noise follows g_m:** JFET voltage noise ∝ 1/√g_m, so low-noise JFET front-ends run several mA through big devices.
- **Maximum g_m is at V_GS = 0** (g_m0 = 2I_DSS/|V_P|); you can't go beyond it because the gate would forward-bias.
- **MOSFETs** follow the same square law above threshold and an exponential law in weak inversion; micropower CMOS designs run in weak inversion for the best g_m per microamp.
- **"Gain = g_m·R_D" comparisons** must be made at equal *voltage drop* too, see Q3.29.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**BJT g_m ∝ I; JFET g_m ∝ √I.**" At 1 mA: 40 mS versus about 2 mS.

* **5. Circuit Diagram:** ![KiCad schematic for Question 26](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_26.svg)
KiCad source: `schematics/kicad/q3_26.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: JFET transconductance versus drain current compared with an ideal BJT, log-log](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_26.png)

**Key points (from the simulation):**

- JFET g_m: **0.71 mS** at 0.1 mA, **2.24 mS** at 1 mA, **5.0 mS** at 5 mA (slope ½ on the log-log plot).
- BJT g_m: 4, 40, 200 mS (slope 1); the BJT advantage grows from **5.7×** to **40×**.

## Question 27: You build a JFET amplifier with an ideal current-source load expecting huge gain, but measure only about 100. What limits it?

* **Source & Skill Tag:** [1] §3.3.2 Drain current versus drain-source voltage: output conductance (Figure 3.21, 3.55 discussion) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The drain curves are not flat: above the knee the current still rises with V_DS. The slope is the **output conductance** `g_os = 1/r_o ≈ λ·I_D`. With an ideal current-source load the only load is r_o itself, so the maximum gain of a single FET is its **intrinsic gain** `μ = g_m·r_o = g_m/g_os`. The simulated JFET (λ = 0.02 /V) gives **r_o = 10, 18 and 40 kΩ** and **μ = 60, 80 and 120** at V_GS = 0, −0.5 and −1 V. Note that μ *rises* at lower current, because g_os falls as I while g_m falls only as √I. To get more than ~100 per stage, use a **cascode** (Q3.15, Q3.28) to multiply the output resistance, or follow the JFET with a BJT or op-amp stage.

* **2. Step-by-Step Calculation:**
1. Drain current at 10 V: 6.0, 3.375, 1.5 mA (simulated).
2. Output conductance from the slope between 5 and 15 V: `g_os = 100, 56, 25 µS` → `r_o = 10, 18, 40 kΩ`.
3. Transconductance at those currents: 6.0, 4.5, 3.0 mS.
4. Intrinsic gain: `μ = g_m/g_os = 60, 80, 120` (simulated).
5. Analytically: `μ = 2/(λ·(V_GS − V_P))` = 2/(0.02 × 2) = 50 … 2/(0.02 × 1) = 100 at the I_DSS-normalised currents; the extra factor (1 + λV_DS) brings it to 60–120.

* **3. Tricky Points Top Companies Ask:**
- **"Current-source load" in practice is another transistor with its own r_o;** the gain is then g_m·(r_o1 ∥ r_o2), about half of μ.
- **Short-channel parts have larger λ** (lower μ); long-channel or cascoded devices are used in high-gain stages.
- **Measuring g_os:** step V_DS by a few volts at constant V_GS and divide ΔI_D by ΔV_DS; in an amplifier, the gain with an open-circuit (ideal) load reveals μ directly.
- **Self-heating can fake output conductance** (or make it negative) at high power; measure with short pulses.
- **The same limit appears in op-amp input stages,** which is why they use cascodes, folded cascodes and gain stages after the input pair.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**One FET can never give more than g_m·r_o.**" For small JFETs that is roughly 50–200; a cascode multiplies it.

* **5. Circuit Diagram:** ![KiCad schematic for Question 27](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_27.svg)
KiCad source: `schematics/kicad/q3_27.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: JFET drain curves with finite output conductance and the resulting intrinsic gain](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_27.png)

**Key points (from the simulation):**

- V_GS = 0: r_o **10 kΩ**, g_m 6.0 mS, μ = **60**.
- V_GS = −0.5 V: r_o **18 kΩ**, μ = **80**; V_GS = −1 V: r_o **40 kΩ**, μ = **120**.

## Question 28: The JFET stage of Q3.17 (gain 19) is driven from a 100 kΩ source. How much bandwidth does a cascode win, and why?

* **Source & Skill Tag:** [1] §3.3.5 JFET capacitance (Figure 3.57), §3.2.3 FET amplifiers (cascode) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
In the plain stage the input sees `C_gs + (1 + A)·C_gd`: about **36 pF** with A ≈ 19, so from 100 kΩ the bandwidth is only **45 kHz**. In a **cascode**, a second JFET sits on top of the first, with its gate at a fixed bias (4 V). The lower JFET's drain is held at about 6.7 V and barely moves: its voltage gain is only ≈ g_m1/g_m2 ≈ 1, so its C_gd is multiplied by about 2 instead of 20. The input capacitance drops to about **7 pF**, and the bandwidth rises to **218 kHz** (×4.9) with the same gain (**19.2**). The output still swings fully at the upper JFET's drain, where its C_gd goes to AC ground and is not multiplied.

* **2. Step-by-Step Calculation:**
1. Plain: `C_in ≈ 3 pF + (1 + 19) × 1.5 pF = 33 pF` → `f = 1/(2π × 100 kΩ × 33 pF) ≈ 48 kHz` (simulated **44.6 kHz**, implied C_in **35.7 pF**).
2. Cascode: lower-stage gain ≈ −1 → `C_in ≈ 3 + 2 × 1.5 = 6 pF` → `f ≈ 265 kHz` (simulated **218 kHz**, implied **7.3 pF**).
3. Gain: plain **18.8**, cascode **19.2** (slightly higher, because the cascode also raises the output resistance).
4. Bias check: J1 drain at `V_B + |V_GS2| = 4 + 2.7 = 6.7 V`, enough to keep J1 in saturation (needs > V_S1 + V_GS1 − V_P ≈ 2 V).

* **3. Tricky Points Top Companies Ask:**
- **The cascode needs headroom:** a few volts more supply than a single stage; on low-voltage rails a folded cascode is used instead.
- **Bias the cascode gate from a stiff, bypassed source;** an AC-floating cascode gate brings the Miller effect back and can oscillate.
- **Layout still matters:** keep the high-impedance input trace away from the output node; a 0.5 pF stray from output to input defeats the cascode (it is multiplied by the full gain of 19).
- **Cascodes also improve isolation** from output to input (reverse transmission), useful in RF and in sample-and-hold buffers.
- **The second pole moves too:** the cascode node adds a pole at roughly g_m2/C_node, normally far above the input pole.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Hold the drain still and C_gd stops being multiplied.**" A cascode turns (1 + A)·C_gd into ≈ 2·C_gd.

* **5. Circuit Diagram:** ![KiCad schematic for Question 28](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_28.svg)
KiCad source: `schematics/kicad/q3_28.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: gain versus frequency of a plain and a cascode JFET amplifier driven from 100 kΩ](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_28.png)

**Key points (from the simulation):**

- Plain common-source: gain **18.8**, f_3dB **45 kHz** (C_in ≈ 36 pF).
- Cascode: gain **19.2**, f_3dB **218 kHz** (C_in ≈ 7 pF).

## Question 29: A battery-powered JFET preamp must run from 9 V with 5 V across its drain resistor. Compare bias currents from 0.25 mA to 2 mA: gain, bandwidth and battery life.

* **Source & Skill Tag:** [1] §3.3.3 Transconductance versus drain current, §3.3.6 Why JFET (versus MOSFET) amplifiers? | Power Electronics & BMS
* **1. Direct Answer:**
With a fixed voltage across R_D, the gain is `g_m·R_D = [2√(I_DSS·I)/|V_P|] × (5 V/I)`, which goes as **1/√I**: lower current gives *more* gain. The simulation gives **22.4 at 0.25 mA** and **7.9 at 2 mA**. The price is speed and noise. R_D is 8× larger at the low current, so with the same 10 pF load the output pole drops from **6.4 MHz to 0.8 MHz**, and the JFET's voltage noise rises (∝ 1/√g_m). Battery life scales the other way: a 500 mAh 9 V battery lasts about **2000 h** at 0.25 mA and **250 h** at 2 mA. For an audio-band sensor preamp the low current is the right choice; for a wideband or lowest-noise front-end, spend the current.

* **2. Step-by-Step Calculation:**
1. Bias: `V_GS = V_P(1 − √(I/I_DSS))`; R_S = −V_GS/I: 6.21 kΩ (0.25 mA), 2.74 kΩ, 1.11 kΩ, 368 Ω (2 mA); R_D = 5 V/I = 20, 10, 5, 2.5 kΩ.
2. Gain: `2√(5 m × I)/2 × 5/I = 5√(5 mA/I)`: 0.25 mA → **22.4**; 0.5 mA → **15.8**; 1 mA → **11.2**; 2 mA → **7.9** (simulated identical).
3. Output pole with 10 pF: `1/(2π·R_D·10 pF)` = **0.80, 1.59, 3.18, 6.37 MHz**.
4. Battery life: `500 mAh / I` = 2000, 1000, 500, 250 h.

* **3. Tricky Points Top Companies Ask:**
- **Gain-bandwidth stays roughly constant** for a fixed voltage drop: `A × f_p ≈ g_m/(2πC) ∝ √I`, so higher current still buys a better GBW, just slowly.
- **Noise:** e_n ∝ 1/√g_m ∝ I^(−1/4); halving the current costs only about 19 % more voltage noise.
- **Headroom on a sagging battery:** 9 V → 6 V end-of-life leaves less room above the 5 V drop; bias with a current source rather than R_S if the gain must stay constant.
- **JFET versus MOSFET:** JFETs have much lower 1/f noise and no gate-oxide ESD fragility, which is why they persist in low-noise audio and sensor front-ends (§3.3.6).
- **Switch off the preamp** between measurements (duty-cycling) when the application allows; it beats any bias optimization.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Fixed headroom: gain ∝ 1/√I, bandwidth ∝ I, battery life ∝ 1/I.**" Spend current only where bandwidth or noise needs it.

* **5. Circuit Diagram:** ![KiCad schematic for Question 29](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_29.svg)
KiCad source: `schematics/kicad/q3_29.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: gain and output-pole frequency of a JFET preamp versus bias current at fixed 5 V drop](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_29.png)

**Key points (from the simulation):**

- Gain **22.4 / 15.8 / 11.2 / 7.9** at 0.25 / 0.5 / 1 / 2 mA.
- Output pole (10 pF): **0.8 → 6.4 MHz**.
- 500 mAh battery: **2000 h → 250 h**.

## Question 30: With only a 15 V supply, a decade resistor box and two meters, how do you measure a JFET's I_DSS and V_P?

* **Source & Skill Tag:** [1] §3.3.1 Drain current versus gate voltage (Figures 3.51–3.52), §3.3.2 Drain current versus drain-source voltage | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Ground the gate and put the decade box between source and ground. With **R_S = 0** the ammeter in the drain reads **I_DSS** directly: **5.38 mA** here (including the λ effect at 15 V). As R_S increases the JFET biases itself further toward pinch-off: **1 kΩ → 1.10 mA at V_GS = −1.10 V**, **10 kΩ → 0.165 mA at −1.65 V**. At **R_S = 10 MΩ** only 0.2 µA flows, so the source voltage is essentially the pinch-off voltage: **V_GS = −1.988 V ≈ V_P (−2 V)**. Each setting gives one point (V_GS = −V_S, I_D = V_S/R_S) of the transfer curve. The voltmeter must have a high input resistance (10 MΩ DMM loading on a 10 MΩ R_S would halve it): use ≥1 GΩ or an electrometer mode.

* **2. Step-by-Step Calculation:**
1. R_S = 0: `I_DSS(1 + λ·15 V) = 5 mA × 1.075 = 5.375 mA` (simulated **5.375 mA**).
2. R_S = 1 kΩ: solve `I = 1.25 mA/V² × (2 − 1000·I)²(1.075)` → **1.095 mA**, V_GS **−1.095 V**.
3. R_S = 1 MΩ: **1.96 µA**, V_GS **−1.962 V**; R_S = 10 MΩ: **0.20 µA**, **−1.988 V**.
4. Error of the V_P estimate at 10 MΩ: `√(I/β) = √(0.2 µA/1.34 mA/V²) ≈ 12 mV` above V_P.

* **3. Tricky Points Top Companies Ask:**
- **V_P definitions differ:** datasheets specify V_GS(off) at a small current (1 nA–10 µA); state the current you used.
- **Real JFETs don't cut off abruptly;** below pinch-off they conduct exponentially (subthreshold), so the reading keeps creeping down with larger R_S. The ideal model here stops at V_P.
- **Gate leakage** flows through R_S too at 10 MΩ (pA × 10 MΩ = µV, negligible at room temperature, not at 125 °C).
- **Self-heating at I_DSS** (15 V × 5 mA = 80 mW in a SOT-23) shifts the reading over seconds; read quickly or use a lower V_DS that is still above the knee.
- **Sorting parts:** this two-reading test (I_DSS, V_P) is exactly how matched pairs and current-source JFETs are binned in production.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**R_S = 0 gives I_DSS; R_S = 10 MΩ gives V_P.**" Everything in between traces the transfer curve.

* **5. Circuit Diagram:** ![KiCad schematic for Question 30](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_30.svg)
KiCad source: `schematics/kicad/q3_30.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: drain current and V_GS of a JFET versus source resistance from 0 to 10 MΩ](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_30.png)

**Key points (from the simulation):**

- R_S = 0: **I_DSS = 5.38 mA**.
- R_S = 1 kΩ: **1.10 mA**, V_GS **−1.10 V**.
- R_S = 10 MΩ: V_GS **−1.988 V**, within 12 mV of V_P = −2 V.

## Topic reference — T3.6: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §3.3.1 | Drain current versus gate voltage | 165–166 | Q3.26, Q3.30 |
| §3.3.2 | Drain current versus drain-source voltage: output conductance | 166–168 | Q3.27, Q3.30 |
| §3.3.3 | Transconductance versus drain current | 168–170 | Q3.26, Q3.29 |
| §3.3.4 | Transconductance versus drain voltage | 170 | background |
| §3.3.5 | JFET capacitance | 170 | Q3.28 |
| §3.3.6 | Why JFET (versus MOSFET) amplifiers? | 170–171 | Q3.29 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T3.7 FET Analog Switches and Their Limitations (R_ON, Feedthrough, Charge Injection)

## Question 31: Why is a CMOS analog switch built from an n-MOSFET and a p-MOSFET in parallel? Show how its ON resistance varies with the signal voltage at 5 V and at 2.5 V supply.

* **Source & Skill Tag:** [1] §3.4.1 FET analog switches (Figures 3.59–3.61), §3.4.2 Limitations of FET switches (Figure 3.68, R_ON versus supply) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A single n-MOSFET with its gate at V_DD conducts well only for signals near ground: its gate overdrive `V_DD − V_in − V_th` shrinks as the signal rises, and it turns off near `V_DD − V_th`. A p-MOSFET with its gate at 0 V is the mirror image, good near V_DD. In parallel they cover the whole range: at **V_DD = 5 V** the simulated R_ON is **60 Ω at the rails and 74 Ω mid-supply**, flat within 14 Ω. At **V_DD = 2.5 V** both FETs have only 0.45 V of overdrive in the middle, and R_ON peaks at **278 Ω**, 4× higher. Below about 2·V_th of supply there is a gap where *neither* FET conducts. That's why low-voltage analog switches use special low-threshold processes or charge-pumped gates.

* **2. Step-by-Step Calculation:**
1. Each FET in the linear region: `R = 1/[2k(V_GS − V_th)]` with 2k = 4 mA/V², V_th = 0.8 V.
2. V_DD = 5 V, V_in = 2.5 V: each overdrive `2.5 − 0.8 = 1.7 V` → `R = 1/(4m × 1.7) = 147 Ω`; parallel → **74 Ω** (simulated 74 Ω).
3. V_in = 0: n-FET overdrive 4.2 V → 60 Ω; p-FET off → **60 Ω** (simulated 60 Ω).
4. While both conduct, the total conductance is `2k[(V_DD − V_in − V_th) + (V_in − V_th)] = 2k(V_DD − 2V_th)`: independent of V_in, hence the flat middle.
5. V_DD = 2.5 V: `1/[4m × (2.5 − 1.6)] = 278 Ω` (simulated **278 Ω**).

* **3. Tricky Points Top Companies Ask:**
- **Body effect** raises each FET's V_th as the signal moves away from its substrate potential, so real switches are less flat than this ideal model; datasheets show an R_ON "bathtub" or "hump".
- **R_ON flatness matters more than R_ON** for distortion: a varying R_ON in series with a load is a signal-dependent divider (Q3.34).
- **Signals beyond the supplies** forward-bias the switch's body diodes and can latch it up; use fault-protected switches or series resistors (§3.4.2).
- **Lower R_ON means bigger FETs,** which means more capacitance and more charge injection (Q3.33): there's always a trade-off.
- **Leakage when OFF** (pA–nA, doubling every 10 °C) matters in sample-and-hold and high-impedance circuits.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**n for the bottom, p for the top, both for the whole range.**" R_ON in the middle ∝ 1/(V_DD − 2V_th): halve the supply and R_ON can quadruple.

* **5. Circuit Diagram:** ![KiCad schematic for Question 31](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_31.svg)
KiCad source: `schematics/kicad/q3_31.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: ON resistance of n-, p- and parallel CMOS switch versus signal at 5 V and 2.5 V supply](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_31.png)

**Key points (from the simulation):**

- V_DD = 5 V: **60 Ω** at the rails, **74 Ω** mid-supply.
- V_DD = 2.5 V: **151 Ω** at the rails, **278 Ω** mid-supply.
- Each FET alone runs off toward infinite resistance at the opposite rail; the pair stays bounded.

## Question 32: An "OFF" analog switch in an RF test fixture still passes signal at 10 MHz. Why, and how do the load impedance and a T-switch arrangement change the isolation?

* **Source & Skill Tag:** [1] §3.4.2 Limitations of FET switches (Figures 3.74–3.76, high-frequency feedthrough, cascaded and T switches) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
An open switch is not an open circuit: its drain–source capacitance (here **1 pF**, plus PCB stray) couples the signal through, and the feedthrough rises at **20 dB/decade**. Into a **1 kΩ** load the isolation is only **−24 dB at 10 MHz**. A **50 Ω** load (lower impedance node) improves it to **−50 dB**, because the capacitor's reactance (16 kΩ at 10 MHz) works against a smaller resistor. The best trick is the **T-switch**: two OFF switches in series with the middle node shorted to ground by a third, ON switch (100 Ω). Whatever leaks through the first capacitor is dumped to ground, giving **−68 dB** into 1 kΩ at 10 MHz. The same capacitor-divider logic applies to PCB layout: keep the input and output traces of an off switch apart, put ground between them, and terminate in a low impedance.

* **2. Step-by-Step Calculation:**
1. 1 pF at 10 MHz: `X_C = 1/(2π × 10 MHz × 1 pF) = 15.9 kΩ`.
2. Into 1 kΩ (plus 50 Ω source): `|H| ≈ 1 k/15.9 k = 0.063` → **−24 dB** (simulated −24.1 dB).
3. Into 50 Ω: `|H| ≈ 50/15.9 k = 0.0031` → **−50 dB** (simulated −50.1 dB).
4. T-switch: first stage into 100 Ω ON resistance `≈ 100/15.9 k` (−44 dB), second stage into 1 kΩ from 100 Ω source `≈ 1 k/15.9 k` (−24 dB): total ≈ −68 dB (simulated **−68.3 dB**).
5. Every decade of frequency costs 20 dB (single) or 40 dB (T-switch at low frequency).

* **3. Tricky Points Top Companies Ask:**
- **Datasheet "off isolation" is specified at a given frequency and load** (often 1 MHz, 50 Ω); scale it by 20 dB/decade and by load impedance for your case.
- **Crosstalk between channels** of a multiplexer is the same mechanism, through package and die capacitance between adjacent pins.
- **Layout can be worse than the switch:** 0.5 pF between parallel traces 1 cm long is easy; route inputs and outputs on opposite sides of a ground plane gap.
- **At very high frequency the T-switch's ON resistance and package inductance limit it** (the blue curve rises steeply above 10 MHz).
- **RF switches** use series–shunt (T or π) structures by design for exactly this reason.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**An open switch is a 1 pF capacitor.**" Isolation = load resistance / X_C; lower the load impedance or shunt the middle to ground.

* **5. Circuit Diagram:** ![KiCad schematic for Question 32](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_32.svg)
KiCad source: `schematics/kicad/q3_32.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: feedthrough of an OFF switch versus frequency into 1 kΩ, into 50 Ω, and for a T-switch](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_32.png)

**Key points (from the simulation):**

- At 10 MHz: **−24 dB** (1 kΩ load), **−50 dB** (50 Ω load), **−68 dB** (T-switch into 1 kΩ).
- All three rise with frequency; the single switch at +20 dB/decade.

## Question 33: A sample-and-hold built with an n-MOSFET switch and a 100 pF hold capacitor always reads about 84 mV low. Why, and what are the fixes?

* **Source & Skill Tag:** [1] §3.4.2 Limitations of FET switches (Figures 3.78–3.81, charge injection), §3.4.3 Some FET analog switch examples (Figure 3.85, sample-and-hold) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
When the gate falls from 5 V to 0 V to open the switch, the gate–drain capacitance (2 pF) pushes charge onto the hold node: **charge injection**. Once the channel has turned off, that charge has nowhere to go but the hold capacitor, so the held voltage jumps by `Q/C_H`. The simulation shows **−84 mV with 100 pF** (≈ 8.4 pC) and **−9.8 mV with 1 nF** (10× larger C, ≈ 10× smaller error, but 10× slower acquisition). A **CMOS switch** with a p-MOSFET driven by the opposite edge injects opposite charge and cancels it; with matched capacitances the simulated step is **0 mV** (real parts cancel only partly, typically to a few pC). Other fixes: a low-charge-injection switch, a larger hold capacitor, a dummy (half-size, opposite-phase) switch, or a differential hold circuit where the injection appears as common mode.

* **2. Step-by-Step Calculation:**
1. Injected charge ≈ `C_gd × ΔV_gate` for the part of the gate swing after the channel closes: simulated `84.4 mV × 100 pF ≈ 8.4 pC`, i.e. about 2 pF × 4.2 V.
2. With 1 nF: `≈ 9.8 pC / 1 nF = 9.8 mV` (simulated **9.8 mV**).
3. Acquisition: R_ON (≈ 60 Ω) × C_H: 6 ns for 100 pF, 60 ns for 1 nF (×7 for 0.1 % settling).
4. CMOS: p-FET gate rises 0 → 5 V while the n-FET gate falls; equal C_gd → equal and opposite charge → **0.0 mV**.

* **3. Tricky Points Top Companies Ask:**
- **Charge injection depends on the signal level** (channel charge and turn-off point change with V_in), so it is both an offset and a nonlinearity.
- **Faster gate edges inject more into the hold side;** slow edges let some charge return to the low-impedance source.
- **Datasheet Q (pC) versus C_H tells you the error directly:** 5 pC on 1 nF is 5 mV.
- **On a scope, injection looks like a step at the hold instant** that doesn't decay (unlike droop, which ramps).
- **ADC inputs (switched-capacitor sampling)** do this to your driver: the charge "kickback" must settle before the next sample (T-driver/RC filter in front of SAR ADCs).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Hold step = injected charge / hold capacitance.**" Bigger C or cancelling (CMOS, dummy switch) charge; never both small and fast for free.

* **5. Circuit Diagram:** ![KiCad schematic for Question 33](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_33.svg)
KiCad source: `schematics/kicad/q3_33.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: held voltage after the switch opens for 100 pF, 1 nF and a CMOS switch](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_33.png)

**Key points (from the simulation):**

- n-MOS switch, 100 pF: **−84.4 mV** hold step.
- n-MOS switch, 1 nF: **−9.8 mV**.
- CMOS switch (opposite gate edges), 100 pF: **0.0 mV**.

## Question 34: A programmable-gain amplifier selects gain resistors with a CMOS switch. With 1 kΩ resistors the gain is 2.9 % low; a colleague suggests scaling the resistors to 100 kΩ. Explain, and say where the switch should go.

* **Source & Skill Tag:** [1] §3.4.2 Limitations of FET switches (Figure 3.71, finessing R_ON variation), §3.4.3 Some FET analog switch examples (Figure 3.84) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The switch's ON resistance is in series with the input resistor, so the gain becomes `R_f/(R_in + R_ON)`. With **R_in = R_f = 1 kΩ** and R_ON ≈ 30 Ω, the simulated gain is **0.971 (−2.9 %)**. Scaling both resistors to **100 kΩ** makes the same 30 Ω negligible: **−0.03 %**. The general rules: keep R_ON (and its variation with signal and temperature) small compared with the resistance it sits beside; or put the switch where it carries no current, e.g. at the op-amp's inverting input inside the feedback loop, or in series with a high-impedance non-inverting input, so its resistance doesn't enter the gain at all. In this ideal model the parallel n/p pair has a constant R_ON over ±4 V, so it shows no distortion; real switches (body effect, mismatch) vary by tens of ohms with signal, which adds harmonic distortion in the 1 kΩ design.

* **2. Step-by-Step Calculation:**
1. R_ON of the pair with ±5 V gates, both FETs on: `1/[2k(V_G+ − V_G− − 2V_th)] = 1/[4 mA/V² × (10 − 1.6)] = 29.8 Ω`, independent of the signal.
2. 1 kΩ design: `1000/(1000 + 29.8) = 0.971` (simulated **0.9711**, −2.89 %).
3. 100 kΩ design: `100 k/(100 k + 29.8) = 0.9997` (simulated **0.9997**, −0.03 %).
4. The cost of large resistors: more thermal noise (`√(4kTR)`: 4 nV/√Hz at 1 kΩ, 40 nV/√Hz at 100 kΩ), more sensitivity to bias current and stray capacitance.

* **3. Tricky Points Top Companies Ask:**
- **Kelvin-style switch placement:** in instrumentation PGAs, a second switch senses the voltage after the first one, so the first switch's R_ON is inside the loop.
- **R_ON tempco** (≈ +0.4 %/K) makes a 1 kΩ-based gain drift; a 100 kΩ design drifts 100× less from the switch.
- **Op-amp phase lag** also produces a quadrature error (the blue trace's small sinusoid is the 1 MHz GBW op-amp, not the switch).
- **Multiplexed gain selection:** charge injection when switching gain causes a glitch; settle before sampling.
- **Bench check:** measure the gain at two signal levels; a level-dependent gain points at R_ON variation.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**R_ON error = R_ON / R_beside.**" 30 Ω beside 1 kΩ is 3 %; beside 100 kΩ it is 0.03 %; inside the loop it is zero.

* **5. Circuit Diagram:** ![KiCad schematic for Question 34](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_34.svg)
KiCad source: `schematics/kicad/q3_34.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: gain error of a unity-gain inverter with a CMOS switch in series with 1 kΩ and with 100 kΩ resistors](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_34.png)

**Key points (from the simulation):**

- R_in = R_f = 1 kΩ: gain error **−2.89 %** (≈ 115 mV of error at 4 V peak).
- R_in = R_f = 100 kΩ: **−0.03 %**.
- The ideal n/p pair has a constant 30 Ω over ±4 V, so harmonic distortion is negligible here.

## Question 35: Build a −5 V supply from +5 V with four switches and two capacitors. What output voltage and output impedance do you get at 10 kHz with 5 Ω switches and 10 µF capacitors?

* **Source & Skill Tag:** [1] §3.4.3 Some FET analog switch examples (Figure 3.86, flying-capacitor voltage inverter) | Power Electronics & BMS
* **1. Direct Answer:**
In phase 1, S1 and S2 charge the flying capacitor to +5 V. In phase 2, S3 and S4 connect it upside-down across the output capacitor, so the output is pumped to **about −5 V**. This is the charge-pump inverter (ICL7660 class). It behaves like a **−5 V source with an output resistance** of about `1/(f·C_fly) + 4·R_ON`: the simulation gives **−4.78 V at 4.8 mA** (1 kΩ load) and **−3.44 V at 38 mA** (with an extra 100 Ω load), i.e. **R_out ≈ 41 Ω**. The output ripple is set by the output capacitor carrying the load for half of each cycle: **189 mV p-p** at 38 mA. Raise the frequency or the capacitors to lower R_out and ripple; at high frequency R_ON dominates. These are good for a few mA of bias supply (op-amp negative rail, LCD bias), not for power.

* **2. Step-by-Step Calculation:**
1. Switched-capacitor resistance: `1/(f·C) = 1/(10 kHz × 10 µF) = 10 Ω`.
2. Switch resistance: four switches, two in each phase, each phase active half the time → ≈ `4 × 5 Ω = 20 Ω` effective.
3. Estimate `R_out ≈ 30 Ω`; simulated **40.8 Ω** (the 4 % dead time and the large ripple add to it).
4. Load step: `ΔV = 1.35 V for ΔI = 33 mA` → 41 Ω.
5. Ripple: `I/(2f·C_out) = 38 mA/(2 × 10 kHz × 10 µF) = 190 mV` (simulated **189 mV p-p**).

* **3. Tricky Points Top Companies Ask:**
- **Charge pumps are not regulators:** the output follows the input and sags with load; add an LDO after it, or use a regulated charge pump.
- **Capacitor ESR adds directly to R_out** (×4 roughly for the flying cap); use ceramics.
- **Inrush and start-up:** at power-on the output capacitor charges from zero through the switches, a large current spike from the 5 V rail.
- **EMI:** the switching frequency and its harmonics appear on both rails; filter the input and keep the flying-cap loop small.
- **Efficiency** is high at light load but the inverter can't avoid `I²·R_out` loss; at 38 mA it wastes 1.35 V × 38 mA = 51 mW.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Charge pump R_out ≈ 1/(f·C) + switch resistance.**" Ripple ≈ I/(2f·C_out).

* **5. Circuit Diagram:** ![KiCad schematic for Question 35](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_35.svg)
KiCad source: `schematics/kicad/q3_35.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: flying-capacitor inverter output start-up, load step and ripple](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_35.png)

**Key points (from the simulation):**

- **−4.78 V** at 4.8 mA; **−3.44 V** at 38 mA → R_out ≈ **41 Ω**.
- Ripple **41 mV p-p** (light load) and **189 mV p-p** (heavy load).
- Start-up to −4.7 V takes about 1.5 ms (≈ 15 cycles).

## Topic reference — T3.7: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §3.4.1 | FET analog switches | 171–174 | Q3.31 |
| §3.4.2 | Limitations of FET switches | 174–182 | Q3.31, Q3.32, Q3.33, Q3.34 |
| §3.4.3 | Some FET analog switch examples | 182–184 | Q3.33, Q3.34, Q3.35 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T3.8 MOSFET Logic Switches: the CMOS Inverter

## Question 36: Sketch the transfer curve and supply current of a CMOS inverter on 5 V with matched n- and p-MOSFETs (V_th ±1 V). Where does it switch, and when does it draw current?

* **Source & Skill Tag:** [1] §3.4.4 MOSFET logic switches (Figures 3.90, 3.93, CMOS inverter and its supply current) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A CMOS inverter is a p-MOSFET from V_DD to the output and an n-MOSFET from the output to ground, with both gates on the input. At either logic level one FET is fully on and the other fully off, so the output sits at a rail and the **static supply current is essentially zero** (pA leakage). In between, both conduct. With matched devices the output switches at **V_DD/2 = 2.50 V**, very steeply (input thresholds V_IL ≈ 2.13 V, V_IH ≈ 2.87 V where the gain exceeds 1). At that point a **shoot-through current** of **2.25 mA** flows straight from V_DD to ground. That is why CMOS inputs must never sit between logic levels for long (Q3.38), and why slow input edges waste power.

* **2. Step-by-Step Calculation:**
1. Switching point: equal currents `k_n(V_in − V_th)² = k_p(V_DD − V_in − V_th)²` → with k_n = k_p: `V_in = V_DD/2 = 2.5 V` (simulated **2.500 V**).
2. Peak shoot-through: both in saturation at 2.5 V: `k(2.5 − 1)² = 1 mA/V² × 2.25 V² = 2.25 mA` (simulated **2.250 mA**).
3. Current flows only for `V_th < V_in < V_DD − V_th`, i.e. 1 V to 4 V.
4. Static current at V_in = 0.5 V: simulated **2.5 × 10⁻¹¹ A** (leakage only).

* **3. Tricky Points Top Companies Ask:**
- **Mismatched k** (p-channel mobility is about 2–3× lower) moves the switching point toward ground unless the p-FET is made wider; real CMOS inverters are sized for a V_DD/2 threshold.
- **Low supply voltage:** at V_DD < V_th(n) + |V_th(p)| there is no shoot-through at all, but speed drops sharply (subthreshold logic).
- **Hysteresis:** a plain inverter has none, so a slow or noisy input makes the output chatter; use Schmitt-trigger inputs (74HC14).
- **Input protection diodes** clamp signals beyond the rails into V_DD and GND; a signal on an unpowered chip can back-power it through them.
- **Output is "rail to rail"** only at light load; with current the output drops by I·R_DS(on) of the conducting FET.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**CMOS draws current only while it is changing its mind.**" Static current ≈ 0; peak current at V_DD/2.

* **5. Circuit Diagram:** ![KiCad schematic for Question 36](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_36.svg)
KiCad source: `schematics/kicad/q3_36.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: CMOS inverter transfer curve and supply current versus input voltage](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_36.png)

**Key points (from the simulation):**

- Switching point **2.50 V**; V_IL ≈ **2.13 V**, V_IH ≈ **2.87 V**.
- Supply current peaks at **2.25 mA** at V_in = 2.5 V and is zero below 1 V and above 4 V.

## Question 37: A CMOS output drives 15 pF from 5 V. How much supply current and power does it take at 1 MHz and at 10 MHz, and why doesn't it depend on the transistors?

* **Source & Skill Tag:** [1] §3.4.4 MOSFET logic switches (Figure 3.92, capacitive charging current) | Power Electronics & BMS
* **1. Direct Answer:**
Each rising output edge charges the load capacitance from the supply, taking a charge `Q = C·V_DD`; each falling edge dumps it to ground. So the average supply current is `C·V·f` and the power is **`P = C·V²·f`**, whatever the size of the FETs (they only set how fast it happens, through the current pulses: **165 mA** peaks here). For 15 pF at 5 V that is **75 µA per MHz** for the load alone. The simulation measures **114 µA at 1 MHz (0.57 mW)** and **1134 µA at 10 MHz (5.67 mW)**: about 50 % more, because the inverter's own drain capacitances (C_gd is Miller-doubled) and the shoot-through during each edge add to the load. The power scales with frequency and with the **square** of the supply, which is why lowering V_DD from 5 V to 1.2 V cut digital power by 17×.

* **2. Step-by-Step Calculation:**
1. Charge per cycle: `Q = 15 pF × 5 V = 75 pC`.
2. Average current: `I = Q·f = 75 pC × 1 MHz = 75 µA`; at 10 MHz **750 µA**.
3. Power: `P = C·V²·f = 15 p × 25 × 1 M = 0.375 mW` (load only).
4. Simulated: **113.5 µA / 1134 µA**, i.e. an effective capacitance `I/(V·f) = 22.7 pF`: 15 pF load + ≈ 7.7 pF of the inverter's own capacitance and shoot-through charge.
5. Half the energy (`½CV²` per edge) is dissipated in the p-FET on charging, the other half in the n-FET on discharging.

* **3. Tricky Points Top Companies Ask:**
- **Dynamic power dominates in CMOS**; static (leakage) power matters only in deep-submicron or sleep modes.
- **Supply decoupling** must deliver the 165 mA peaks locally: an 100 nF capacitor next to the pin supplies the charge, the regulator only the average.
- **Bus capacitance multiplies:** 32 data lines toggling at 100 MHz into 15 pF each at 3.3 V is `32 × 15 p × 10.9 × 50 M (average toggle rate) ≈ 0.26 W`.
- **Slow input edges** lengthen the shoot-through window and add power; drive CMOS inputs with clean, fast edges.
- **Energy per operation** (C·V²) is the figure of merit for low-power design; frequency scaling saves power only if you can sleep afterwards.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**P = C·V²·f.**" Double the clock, double the power; halve the supply, quarter the power.

* **5. Circuit Diagram:** ![KiCad schematic for Question 37](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_37.svg)
KiCad source: `schematics/kicad/q3_37.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: CMOS inverter output and supply current pulses at 10 MHz into 15 pF](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_37.png)

**Key points (from the simulation):**

- Average supply current **114 µA at 1 MHz**, **1134 µA at 10 MHz** (exactly 10×).
- Power **0.57 mW** and **5.67 mW**; the load alone accounts for 75 / 750 µA.
- Supply current flows in **165 mA** pulses on each rising output edge.

## Question 38: A battery product's sleep current is 2 mA instead of 20 µA, but only some time after power-up. The culprit turns out to be an unused CMOS gate input left unconnected. Explain the timing and the current.

* **Source & Skill Tag:** [1] §3.4.4 MOSFET logic switches (Figure 3.93, current at intermediate input voltage; floating inputs) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
A CMOS input is an insulated gate: with nothing connected, its voltage is set only by leakage currents (here modelled as 1 GΩ to each rail) and stray capacitance (100 pF). At power-up it sits near 0 V, then drifts toward **mid-supply** with a time constant of tens of ms. As it passes the threshold region, both FETs turn on: the simulated supply current rises to **2.23 mA** and the output settles at an undefined **3.7 V**, neither high nor low. The output only drops below 4.5 V after **120 ms**, which is why the fault appears "some time after power-up". With dozens of floating inputs this flattens a battery, can cause oscillation, and can latch up. The fix is cheap: tie unused inputs to GND or V_DD (directly, or via 10–100 kΩ if a pin might later be used); with a **100 kΩ pull-down** the simulated current stays at **0 mA**.

* **2. Step-by-Step Calculation:**
1. Thevenin of the leakage: 2.5 V through 0.5 GΩ; `τ = 0.5 GΩ × 100 pF = 50 ms`.
2. Input reaches 1 V (the n-FET threshold) at `−τ·ln(1 − 1/2.5) = 25 ms` (simulated **22 ms**).
3. Final input `≈ 2.49 V` → both FETs near saturation: `I ≈ k(2.49 − 1)² = 1 mA/V² × 2.22 = 2.2 mA` (simulated **2.23 mA**).
4. With 100 kΩ to GND the input sees 100 kΩ ∥ 1 GΩ: `5 V × 100 k/1 G = 0.5 mV`, far below threshold → **0 mA**.

* **3. Tricky Points Top Companies Ask:**
- **Unused gates in a multi-gate package** (the 4th gate of a 74HC00) are the classic case; their outputs can also oscillate and inject noise.
- **Floating MCU pins** behave the same: configure unused GPIOs as outputs or enable pull-ups; leave nothing as a floating input in low-power modes.
- **The drift depends on humidity, contamination and touch,** which makes the fault intermittent and board-specific.
- **Bench check:** touch the suspect pin with a grounded probe and watch the supply current fall.
- **Latch-up risk:** intermediate voltages plus supply transients can trigger the parasitic thyristor in CMOS chips; defined inputs help avoid it.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Every CMOS input must be driven or tied, never floating.**" A floating input drifts to mid-rail, where CMOS burns current.

* **5. Circuit Diagram:** ![KiCad schematic for Question 38](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_38.svg)
KiCad source: `schematics/kicad/q3_38.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: floating CMOS input drifting to mid-supply, output voltage and supply current, versus a tied input](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_38.png)

**Key points (from the simulation):**

- Floating input reaches 1 V after **22 ms** and settles at **2.49 V**.
- Output drops below 4.5 V after **120 ms** and settles at an invalid **3.7 V**.
- Supply current **2.23 mA**, permanently; with a 100 kΩ pull-down, **0 mA**.

## Question 39: Eight outputs of a 3.3 V logic chip switch low together, each into 30 pF, and a ninth output that is held low reads as a glitch "high" at the receiver. Explain with numbers.

* **Source & Skill Tag:** [1] §3.4.4 MOSFET logic switches (CMOS output current pulses, Figure 3.92) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
When eight outputs fall at once, they dump 8 × 30 pF = 240 pF of charge into the chip's ground within a nanosecond or two. That current flows through the package's ground pin and bond wire (**5 nH** here), and `L·di/dt` lifts the chip's internal ground: **+1.71 V** in the simulation, followed by ringing at about 145 MHz (5 nH with 240 pF) down to **−1.95 V**. A quiet output driven "low" is referenced to that internal ground, so at the receiver (on board ground) it shows **1.53 V**, well above V_IL(max) = 0.8 V, a false high. The rising edge causes a smaller bounce (**0.42 V**, from shoot-through). This is **ground bounce** (simultaneous switching noise). Fixes: more and shorter ground pins and vias, slower edges (series resistors, slew-rate-limited outputs), splitting outputs across banks, low-inductance packages, and decoupling right at the pins.

* **2. Step-by-Step Calculation:**
1. Charge moved: `240 pF × 3.3 V = 0.79 nC`.
2. If it moves in about 1 ns, average `I ≈ 0.8 A` and `di/dt ≈ 0.8 A/ns`.
3. Bounce estimate: `V = L·di/dt ≈ 5 nH × 0.4 A/ns ≈ 2 V` (simulated peak **+1.71 V**).
4. Ringing frequency: `1/(2π√(5 nH × 240 pF)) = 145 MHz` (period ≈ 7 ns, as in the plot).
5. Quiet output at the receiver: **1.53 V** > 0.8 V → logic error.

* **3. Tricky Points Top Companies Ask:**
- **Power bounce** is the same effect on the V_DD pin when outputs rise; it disturbs inputs referenced to V_DD.
- **Inputs see it too:** a chip whose ground bounces 1 V reads its own inputs wrongly; latches and clocks can double-clock.
- **Datasheet hints:** "max number of simultaneously switching outputs (SSO)" and package inductance per pin.
- **Measure it on the bench** by probing a quiet low output with a short ground spring while the bus toggles; long ground leads on the probe add their own L·di/dt and exaggerate it.
- **Series termination resistors** (22–33 Ω) at outputs slow the edges and damp the ringing; they are also good transmission-line practice.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Ground bounce = L·di/dt of the shared pin.**" Many outputs × big loads × fast edges × one ground pin = false logic levels.

* **5. Circuit Diagram:** ![KiCad schematic for Question 39](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_39.svg)
KiCad source: `schematics/kicad/q3_39.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: eight outputs switching through a 5 nH ground pin, chip ground bounce and a quiet output](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_39.png)

**Key points (from the simulation):**

- Outputs falling: chip ground **+1.71 V**, ringing to **−1.95 V** at ≈ 145 MHz.
- The quiet low output reads **1.53 V** at the receiver (V_IL(max) 0.8 V).
- Outputs rising: only **0.42 V** of bounce.

## Question 40: Compare an n-MOSFET with a 10 kΩ pull-up (open-drain output) and a CMOS push-pull output, both driving 20 pF on 3.3 V. Why does I²C need strong pull-ups at high speed?

* **Source & Skill Tag:** [1] §3.4.4 MOSFET logic switches (Figures 3.88–3.89, nMOS inverter with resistive load) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The n-MOSFET pulls the output low hard, so the falling edge is fast (**2.1 ns**). But the rising edge is only the pull-up resistor charging the load capacitance: an RC curve that takes **483 ns** (10–90 %). And while the output is low, **329 µA** flows through the pull-up continuously. The CMOS push-pull output has an active p-FET for the rising edge: **2.2 ns** both ways, and no static current. Open-drain outputs are still used where several devices share a wire (I²C, interrupt lines, wired-OR) or where levels differ, but the pull-up sets the speed–power trade-off: I²C Fast-mode (400 kHz) with 200 pF of bus needs about 1–2 kΩ, not 10 kΩ, at the cost of 2–3 mA when low.

* **2. Step-by-Step Calculation:**
1. Rise time with a resistor: `t_r(10–90 %) = 2.2·R·C = 2.2 × 10 kΩ × 20 pF = 440 ns` (simulated **483 ns**, including the FET's own capacitance).
2. Static current when low: `3.3 V/10 kΩ = 330 µA` (simulated **329 µA**); V_OL = **6 mV**.
3. CMOS: both edges limited by R_DS(on) × C: simulated **2.2 ns** rise and fall.
4. I²C: maximum rise time 300 ns (Fast-mode) → `R ≤ 300 ns/(0.85 × C_bus)` → with 200 pF, R ≤ 1.8 kΩ.

* **3. Tricky Points Top Companies Ask:**
- **The rise is exponential,** so it crosses the receiver threshold late and slowly; noise during the slow edge can cause double-clocking without Schmitt inputs.
- **Too strong a pull-up** violates the drivers' V_OL at their rated sink current (3 mA for I²C).
- **Active pull-ups / rise-time accelerators** (current sources switched on during the rising edge) solve long-bus I²C.
- **Wired-OR is the point:** two CMOS outputs fighting (one high, one low) short the supply through their FETs; open-drain outputs can't fight.
- **Level shifting** comes for free: the pull-up can go to a different rail than the driver (within the FET's voltage rating).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Open-drain: falls by transistor, rises by RC.**" t_r ≈ 2.2·R_pull-up·C_bus; static current V/R when low.

* **5. Circuit Diagram:** ![KiCad schematic for Question 40](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_40.svg)
KiCad source: `schematics/kicad/q3_40.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: open-drain output with a 10 kΩ pull-up versus a CMOS output, both into 20 pF](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_40.png)

**Key points (from the simulation):**

- Open drain: fall **2.1 ns**, rise **483 ns**; **329 µA** while low, V_OL 6 mV.
- CMOS push-pull: **2.2 ns** rise and fall, no static current.

## Topic reference — T3.8: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §3.4.4 | MOSFET logic switches | 184–187 | Q3.36, Q3.37, Q3.38, Q3.39, Q3.40 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T3.9 Power MOSFETs: Switching Parameters, Gate Charge, Logic-Level Drive

## Question 41: Explain a power MOSFET's gate-charge curve: Q_GS, Q_GD (the Miller plateau) and Q_G. Measure them by driving the gate with a constant 1 mA while it switches 5 A at 24 V.

* **Source & Skill Tag:** [1] §3.5.2 Power MOSFET switching parameters, §3.5.4B Gate charge (Figures 3.101–3.102) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
With a constant gate current, time is charge (`Q = 1 mA × t`), so V_GS versus time *is* the gate-charge curve. First the gate charges C_gs up to the threshold region and the drain current builds up: **Q_GS = 6.4 nC**, ending at the **plateau voltage of 3.2 V**, where the FET carries the full 5 A. Then V_GS almost stops rising while the drain falls from 24 V to 0: all the gate current goes into C_gd (the **Miller plateau**), taking **Q_GD = 7.3 nC**. Finally the gate charges on to 10 V, for a total **Q_G(10 V) = 24.8 nC**. These three numbers size a gate driver: switching speed `≈ Q_GD/I_gate`, total turn-on `≈ Q_G/I_gate`, and driver power `Q_G·V·f`. They are more useful than C_iss, because C_gd changes strongly with drain voltage.

* **2. Step-by-Step Calculation:**
1. Plateau voltage: `V_th + I_D/g_m`-ish; with this model, 3.17 V at 5 A (simulated).
2. Q_GS ≈ `C_iss × V_plateau = 2 nF × 3.2 V = 6.4 nC` (simulated **6.4 nC**).
3. Q_GD ≈ `C_rss × ΔV_DS = 200 pF × 24 V = 4.8 nC`; simulated **7.3 nC** (the plateau slopes upward here, adding C_gs charge).
4. Q_G(10 V) ≈ `6.4 + 7.3 + 2 nF × (10 − 4.1) V ≈ 25 nC` (simulated **24.8 nC**).
5. With a 1 A driver: drain transition `7.3 nC/1 A ≈ 7 ns`; with 1 mA: 7.3 µs.

* **3. Tricky Points Top Companies Ask:**
- **Real C_gd rises steeply at low V_DS** (C_rss can increase 10× below a few volts), so the datasheet Q_GD is usually larger than C_rss·ΔV suggests; use the datasheet curve.
- **Q_GD grows with drain voltage**, so a 400 V converter needs much more drive per transition than a 24 V one.
- **The plateau voltage depends on load current:** at higher I_D it is higher, leaving less gate overdrive for a weak driver.
- **"Logic-level" parts** have lower V_th and plateau voltages, but their total Q_G at 4.5 V is what matters for a 5 V driver.
- **Figure of merit:** R_DS(on) × Q_G. Lower R_DS(on) usually means a bigger die and more gate charge.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Charge the gate, hit the plateau, flip the drain, then finish.**" Switching time ≈ Q_GD / gate current.

* **5. Circuit Diagram:** ![KiCad schematic for Question 41](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_41.svg)
KiCad source: `schematics/kicad/q3_41.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: V_GS and V_DS versus gate charge for a MOSFET driven by 1 mA](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_41.png)

**Key points (from the simulation):**

- Q_GS = **6.4 nC**, plateau at **3.17 V**.
- Q_GD = **7.3 nC** while the drain falls 24 V → 0.
- Q_G(10 V) = **24.8 nC**.

## Question 42: A MOSFET hard-switches a 5 A inductive load at 24 V and 100 kHz. Compare driving its gate through 150 Ω (a GPIO-class driver) and through 2.2 Ω (a gate-driver IC).

* **Source & Skill Tag:** [1] §3.5.3 Power switching from logic levels (Figures 3.96–3.97, MOSFET drivers) | Power Electronics & BMS
* **1. Direct Answer:**
With an inductive (current-source) load, the full load current flows while the drain voltage is still high during each edge, because the clamp diode keeps the current going: switching loss is roughly `½·V·I·(t_rise + t_fall)·f`. Through **150 Ω** the gate current on the Miller plateau is only about 45 mA, so each edge takes ~150 ns. The simulation gives **E_on = 11.5 µJ, E_off = 14.8 µJ**, i.e. **2.6 W at 100 kHz**, five times the 0.49 W conduction loss. Through **2.2 Ω** (a 4 A driver) the edges take a few ns: **E_on = 1.4 µJ, E_off ≈ 0**, i.e. **0.14 W**. A logic output can switch a power MOSFET at low frequency, but a PWM stage needs a proper gate driver (and the driver must sit close to the MOSFET, Q3.5 and Q3.43).

* **2. Step-by-Step Calculation:**
1. Plateau current with 150 Ω: `(10 − 3.2)/150 ≈ 45 mA` → drain transition `≈ 7.3 nC/45 mA ≈ 160 ns` (simulated turn-on and turn-off ramps of 150–170 ns).
2. Energy estimate: `½ × 24 V × 5 A × 160 ns ≈ 9.6 µJ` per edge (simulated **11.5** and **14.8 µJ**; turn-off is slower because the plateau is close to the 0 V drive level).
3. Switching loss: `(11.5 + 14.8) µJ × 100 kHz = 2.63 W` (simulated **2.63 W**).
4. With 2.2 Ω: plateau current ≈ 3 A → transitions of a few ns → **1.42 µJ + ≈0** → **0.14 W**.
5. Conduction: `I²·R_DS(on)` at 50 % duty ≈ 0.49 W (simulated **490–496 mW**) in both cases.

* **3. Tricky Points Top Companies Ask:**
- **Turn-off is the critical edge** with a weak driver: the plateau voltage (~3 V) leaves only ~3 V to pull current out of the gate, versus 7 V on turn-on.
- **The simulated E_off ≈ 0 with 2.2 Ω** is an idealization: this model has no output capacitance, so a fast gate turns the channel off before the drain rises. Real parts lose about `½C_oss·V²` and more; don't expect zero on the bench.
- **Faster isn't free:** higher dV/dt and di/dt create ringing, EMI and Miller turn-on of the other FET (Q3.44); designers often use separate turn-on and turn-off gate resistors.
- **Measure switching loss** with a high-bandwidth current probe and voltage probe, deskewed; a few ns of probe skew can double or zero the computed energy.
- **Driver supply:** 25 nC × 10 V × 100 kHz = 25 mW from the driver supply, plus driver quiescent current.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Switching loss ≈ ½·V·I·t_edge per edge, times f.**" Shorten t_edge with gate current, not with hope.

* **5. Circuit Diagram:** ![KiCad schematic for Question 42](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_42.svg)
KiCad source: `schematics/kicad/q3_42.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: drain voltage and MOSFET power during hard switching with 150 Ω and 2.2 Ω gate drive](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_42.png)

**Key points (from the simulation):**

- 150 Ω: E_on **11.5 µJ**, E_off **14.8 µJ** → **2.6 W** at 100 kHz.
- 2.2 Ω: E_on **1.4 µJ**, E_off ≈ 0 → **0.14 W**.
- Conduction loss ≈ **0.49 W** in both cases.

## Question 43: A gate driver connects to a MOSFET through a long PCB trace (about 20 nH of loop inductance). With a 0.5 Ω gate resistor, a scope shows V_GS overshooting past the ±20 V rating. Why, and what does a 10 Ω resistor do?

* **Source & Skill Tag:** [1] §3.5.3 Power switching from logic levels (gate drive), §3.5.4 Power switching cautions (gate-source breakdown) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The gate loop is a **series RLC circuit**: 20 nH of trace and package inductance, the gate resistance, and the 2 nF input capacitance. Its resonance is `1/(2π√(LC))` ≈ **25 MHz**, and its damping `ζ = (R/2)·√(C/L)`. With **0.5 Ω**, ζ ≈ 0.08: a 12 V step overshoots to **22.4 V** (beyond a ±20 V gate rating), rings for hundreds of ns, and swings to **−9.4 V** at turn-off, which can also briefly re-enhance or stress the gate oxide. With **10 Ω**, ζ ≈ 1.6: the gate rises cleanly to **12.0 V** with no overshoot. The real fix is layout: put the driver within a few mm of the MOSFET with a tight gate–source loop (driver return to the Kelvin source), then choose the gate resistor for the edge speed you need, typically 2–10 Ω.

* **2. Step-by-Step Calculation:**
1. Resonance: `f = 1/(2π√(20 nH × 2 nF)) = 25 MHz`; characteristic impedance `Z₀ = √(L/C) = √(20n/2n) = 3.16 Ω`.
2. Damping: `ζ = R/(2Z₀)`: 0.5 Ω → **0.08**; 10 Ω → **1.6**.
3. Overshoot of an underdamped step: `e^(−πζ/√(1−ζ²)) ≈ e^(−0.25) = 0.78` → `12 V × 1.78 ≈ 21.4 V` (simulated **22.4 V**, with the extra kick from C_gd as the drain falls).
4. Critical damping needs `R ≥ 2Z₀ ≈ 6.3 Ω`; 10 Ω gives a clean edge.

* **3. Tricky Points Top Companies Ask:**
- **Probing the gate** needs a short ground spring at the MOSFET source pin; a 15 cm scope ground lead adds its own ringing and can show "overshoot" that isn't there (or hide it).
- **Gate–source zener or TVS** clamps protect the oxide but add capacitance and don't stop the ringing itself.
- **Ferrite beads in series with the gate** damp HF ringing (and parasitic oscillation in paralleled FETs) without slowing the main edge much.
- **Negative ringing at turn-off** can push V_GS below its −20 V rating in high-voltage designs, and positive ring-back can turn the FET on again.
- **The MOSFET's internal gate resistance** (R_G(int), 1–3 Ω) is part of the damping; include it in the calculation.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Gate loop = series LC; damp it with R ≥ 2√(L/C).**" Short loop first, gate resistor second.

* **5. Circuit Diagram:** ![KiCad schematic for Question 43](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_43.svg)
KiCad source: `schematics/kicad/q3_43.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: gate voltage through 20 nH of loop inductance with 0.5 Ω and 10 Ω gate resistors](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_43.png)

**Key points (from the simulation):**

- 0.5 Ω: V_GS peaks at **22.4 V** and dips to **−9.4 V**, ringing at ≈ 25 MHz.
- 10 Ω: clean **12.0 V**, no overshoot.

## Question 44: In a half-bridge, the low-side MOSFET is supposed to be off while the high side switches the node from 0 to 48 V in 50 ns. During bring-up, before the gate driver's supply is up, the bridge draws huge current spikes. Explain.

* **Source & Skill Tag:** [1] §3.5.2 Power MOSFET switching parameters (drain–gate capacitance), §3.5.3 Power switching from logic levels | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The rising switch node drives a displacement current `C_gd·dV/dt` (200 pF × ~1 V/ns ≈ 0.2 A) into the OFF FET's gate. A powered driver holding the gate through **2 Ω** absorbs it: V_GS rises only to **0.38 V**, and the only current is the 0.2 A that charges the FET's capacitance. With the driver unpowered and only a **1 kΩ pull-down**, the same current lifts the gate to **4.6 V**, above the 3 V threshold. The "off" FET turns on and **shoot-through** current flows straight from the 48 V node to ground: **9.5 A peak**, tailing off as the 1 kΩ slowly discharges the gate (2.5 µC in total). That is the bring-up symptom. Fixes: make sure the low-side driver is powered and holding the gate before the high side switches (UVLO and sequencing); keep the gate pull-down impedance low; use a **negative off-bias** (the −5 V case stays at −4.6 V); slow the dV/dt; or choose parts with a low C_gd/C_gs ratio.

* **2. Step-by-Step Calculation:**
1. dV/dt: `48 V / 50 ns = 0.96 V/ns`; Miller current `200 pF × 0.96 V/ns = 0.19 A` (simulated **0.19 A** in the safe cases).
2. 2 Ω driver: `0.19 A × 2 Ω ≈ 0.38 V` (simulated **0.38 V**).
3. 1 kΩ only: the gate is effectively a capacitive divider `C_gd/C_iss × 48 V = 0.1 × 48 = 4.8 V` (simulated **4.55 V**) > V_th.
4. Shoot-through then limited only by the 0.2 Ω test resistance and the FET: **9.5 A** peak.
5. −5 V bias: `−5 + 0.38 ≈ −4.6 V` (simulated **−4.62 V**), well below V_th.

* **3. Tricky Points Top Companies Ask:**
- **Ratio rule:** a part with C_gd/C_gs larger than about V_th/V_bus will self-turn-on with a weak hold-off; check this at the planned dV/dt.
- **Driver sink resistance and layout:** the hold-off path (driver output → gate → Kelvin source) must be low impedance *and* low inductance.
- **Bootstrap gate drivers** have their own start-up sequence; the high side must not switch before the low side is driven.
- **Symptom on the scope:** a gate bump coincident with the other switch's edge, and a current spike in the shunt; a thermal camera shows both FETs warm.
- **SiC and GaN** devices, with low thresholds and very high dV/dt, almost always use negative off-bias or Miller-clamp drivers.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**dV/dt × C_gd × R_hold must stay well below V_th.**" Hold the off gate hard, or bias it negative.

* **5. Circuit Diagram:** ![KiCad schematic for Question 44](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_44.svg)
KiCad source: `schematics/kicad/q3_44.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: gate voltage and current of an OFF low-side MOSFET when the switch node rises 48 V in 50 ns](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_44.png)

**Key points (from the simulation):**

- Driver holding with 2 Ω: V_GS **0.38 V**, only **0.19 A** of capacitive current.
- 1 kΩ pull-down only: V_GS **4.6 V**, shoot-through **9.5 A** peak.
- −5 V off-bias: V_GS stays at **−4.6 V**.

## Question 45: How does a p-channel MOSFET protect a 12 V, 5 A load against a reversed battery, and why is it better than a series Schottky diode?

* **Source & Skill Tag:** [1] §3.5.3 Power switching from logic levels (Figure 3.98, simple MOSFET applications), §3.5.1 High impedance, thermal stability | Power Electronics & BMS
* **1. Direct Answer:**
Put a p-MOSFET in the positive supply line with its **drain toward the battery** and its gate to ground (through 10 kΩ). With the battery connected correctly, the body diode conducts first and lifts the source to about 11 V, so V_GS ≈ −11 V and the channel turns fully on: the drop is just `I·R_DS(on)`, **41 mV and 0.20 W** at 5 A. Reversed, the body diode is reverse-biased and V_GS is positive, so the FET stays off: **0 A**. A **Schottky** in series also blocks, but drops **0.46 V** and dissipates **2.2 W** at 5 A, needs a heat sink, and costs 4 % of the supply voltage. The MOSFET version is the standard "ideal diode" for reverse protection; add a 12–15 V zener from gate to source if the input can exceed the ±20 V gate rating.

* **2. Step-by-Step Calculation:**
1. Load: 12 V/2.4 Ω = 5 A.
2. MOSFET drop: `5 A × ~8 mΩ (at V_GS ≈ −12 V) ≈ 41 mV` (simulated **41 mV**); `P = 0.041 × 4.98 = 0.20 W` (simulated **0.203 W**).
3. Schottky: simulated drop **0.458 V** (0.4 V + 12 mΩ × 4.8 A); `P = 0.458 × 4.81 = 2.20 W`; load current only **4.81 A**.
4. Reversed battery: both block (simulated leakage ~10 µA for the diode, ~nA for the MOSFET).

* **3. Tricky Points Top Companies Ask:**
- **Orientation is everything:** mount it backwards (source toward the battery) and the body diode conducts in reverse, so the "protection" protects nothing; the first simulation run of this question did exactly that.
- **It doesn't block reverse current when ON:** if the load side can be held up (a big capacitor, a second source), current can flow backwards through the on channel. True "ideal diode" controllers sense direction and turn the gate off.
- **Low battery:** below about |V_th| + a volt, the channel isn't enhanced and the body diode carries the load (the kink at ~2 V in the plot).
- **N-channel in the ground return** is cheaper and has lower R_DS(on), but it breaks the ground reference of the load.
- **Automotive transients** (load dump, reverse pulses) need TVS protection in addition.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Drain to battery, gate to ground: a diode with 40 mV of drop.**" Body diode turns it on; reversal turns it off.

* **5. Circuit Diagram:** ![KiCad schematic for Question 45](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_45.svg)
KiCad source: `schematics/kicad/q3_45.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: load current and protection loss versus battery voltage for a Schottky diode and a p-MOSFET](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_45.png)

**Key points (from the simulation):**

- +12 V: p-MOSFET **4.98 A**, 41 mV, **0.20 W**; Schottky **4.81 A**, 0.46 V, **2.2 W**.
- Battery reversed: **0 A** with either.

## Topic reference — T3.9: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §3.5.1 | High impedance, thermal stability | 187–192 | Q3.45 |
| §3.5.2 | Power MOSFET switching parameters | 192 | Q3.41, Q3.44 |
| §3.5.3 | Power switching from logic levels | 192–196 | Q3.42, Q3.43, Q3.44, Q3.45 |
| §3.5.4 | Power switching cautions (gate charge, gate breakdown) | 196–201 | Q3.41, Q3.43 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T3.10 Power Switching Cautions; MOSFETs versus BJTs; IGBTs

## Question 46: In a 24 V half-bridge carrying 5 A, why must there be dead time between turning one MOSFET off and the other on? What happens during the dead time, and what happens with a 20 ns overlap instead?

* **Source & Skill Tag:** [1] §3.5.4 Power switching cautions (E. Body diode, Figure 3.104) | Power Electronics & BMS
* **1. Direct Answer:**
If both MOSFETs are on at the same time, the 24 V bus is shorted through them: with a **20 ns overlap** the simulation shows a **315 A** shoot-through spike and the switch node stuck at 8 V halfway. That destroys parts or at least wastes huge energy every cycle. So a controller inserts **dead time** with both gates off. The inductor current can't stop, so during the dead time it flows through the low-side MOSFET's **body diode**: the switch node sits at **−0.77 V**, and the diode dissipates about `V_f·I·2·t_dead·f` ≈ **0.45 W** at 500 kHz with 100 ns dead times. The body diode also has reverse-recovery charge, so when the high side turns on again the bus sees a recovery spike (**42 A** peak in this model). Good designs use the shortest dead time that is still safe over temperature and part spread, and sometimes a Schottky in parallel with the low-side FET.

* **2. Step-by-Step Calculation:**
1. Dead-time diode loss: `0.9 V × 5 A × 2 × 100 ns × 500 kHz = 0.45 W`.
2. Simulated switch node during dead time: **−0.77 V** (body diode at 5 A).
3. Overlap: both channels in series across 24 V; only their R_DS(on) (2 × 20 mΩ, plus saturation) limit the current → simulated **315 A** peak.
4. Energy per overlap ≈ `24 V × ~300 A × 20 ns ≈ 0.14 mJ` → 70 W at 500 kHz, impossible to sustain.

* **3. Tricky Points Top Companies Ask:**
- **Dead time must cover the worst-case turn-off delay** (slow gate discharge, hot parts, weak driver), not the typical one.
- **Body diodes are slow,** so reverse recovery adds loss and EMI; that's why synchronous converters minimise the time spent in the diode.
- **Adaptive dead-time drivers** sense the switch node or gate voltage and switch the other side on as soon as it is safe.
- **Measure it** by probing the switch node: a short step to −0.7 V before each low-side turn-on is diode conduction; spikes on the bus current at each edge are recovery or shoot-through.
- **GaN FETs have no body diode** but reverse-conduct at a higher voltage (2–3 V), making dead time even more costly.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Never both on; never off longer than needed.**" Dead time costs V_f·I·t_dead·2f; overlap costs the parts.

* **5. Circuit Diagram:** ![KiCad schematic for Question 46](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_46.svg)
KiCad source: `schematics/kicad/q3_46.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: half-bridge switch node and bus current with 100 ns dead time and with 20 ns overlap](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_46.png)

**Key points (from the simulation):**

- 100 ns dead time: switch node **−0.77 V** while the body diode carries 5 A (≈ 0.45 W at 500 kHz).
- 20 ns overlap: **315 A** shoot-through from the 24 V bus.
- With dead time, the body diode's reverse recovery still causes a **42 A** spike at the next turn-on.

## Question 47: A board resets every time firmware enables a p-MOSFET load switch that feeds a 470 µF peripheral rail. The 12 V supply has about 0.2 Ω of source and wiring resistance. Explain, and fix it.

* **Source & Skill Tag:** [1] §3.5.6 Some power MOSFET circuit examples (A. basic power switches, Figure 3.106), §3.5.4 Power switching cautions | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Switched on hard (gate pulled down through 100 Ω), the MOSFET connects the empty 470 µF capacitor directly to the supply. The only limits are the 0.2 Ω source, the capacitor's ESR and the switch: the simulation shows a **34 A** inrush spike, and the 12 V rail at the board dips to **5.2 V**, enough to brown out the MCU and reset it. The fix is to **control the slew rate**: a 47 nF capacitor from gate to drain plus a 100 kΩ gate resistor turns the MOSFET into a Miller integrator, so the output ramps linearly at about 2 V/ms. The inrush becomes just `C·dV/dt` ≈ **1.3 A**, the rail dips only ~0.3 V, and the output is ready in **7 ms** instead of 0.26 ms. Integrated load-switch ICs and hot-swap controllers do the same with a programmable ramp and current limit.

* **2. Step-by-Step Calculation:**
1. Hard switch: peak current ≈ `12 V/(0.2 Ω + ESR + R_DS(on)) ≈ 12/0.24 ≈ 50 A` ideal; simulated **34 A** (limited by the FET's channel during its own turn-on).
2. Rail dip: `34 A × 0.2 Ω ≈ 6.8 V` → rail at about **5.2 V** (simulated minimum 5.19 V).
3. Slew control: gate current on the plateau `≈ (12 − 2.5)/100 kΩ ≈ 0.1 mA`; `dV/dt = I/C_gd = 0.1 mA/47 nF ≈ 2 V/ms`.
4. Inrush `= C·dV/dt = 470 µF × 2 V/ms ≈ 1 A`, plus the 0.5 A load → simulated **1.34 A**; 12 V in ≈ 6 ms (simulated 90 % after **6.95 ms**).

* **3. Tricky Points Top Companies Ask:**
- **SOA during the ramp:** a slow ramp means the MOSFET dissipates `(V_in − V_out)·I` for milliseconds; check the pulsed SOA curve (here roughly 6 V × 1.3 A = 8 W for a few ms).
- **The resetting part may be on the *upstream* rail:** the dip appears on everything sharing the supply wiring.
- **Measure** the inrush with a current probe or a small shunt and a single-shot capture triggered on the enable.
- **Turn-off matters too:** inductive cables on the switched rail can kick back; add a TVS or keep a path for the current.
- **Hot-plug** (connector insertion) has the same problem with no firmware involved; that's what hot-swap controllers are for.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Inrush = C·dV/dt: control dV/dt and you control the inrush.**" A gate–drain capacitor makes a MOSFET a ramp generator.

* **5. Circuit Diagram:** ![KiCad schematic for Question 47](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_47.svg)
KiCad source: `schematics/kicad/q3_47.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: inrush current and switched-rail voltage for a hard-switched and a slew-controlled p-MOSFET load switch](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_47.png)

**Key points (from the simulation):**

- Hard switch: **34 A** inrush, rail dips to **5.2 V**, output ready in **0.26 ms**.
- Slew-controlled: **1.34 A** inrush, output 90 % after **6.95 ms**.

## Question 48: Compare a saturated npn BJT and a logic-level MOSFET switching 2 A from 12 V, both driven from 5 V logic. Where does the power go in each?

* **Source & Skill Tag:** [1] §3.5.5 MOSFETs versus BJTs as high-current switches | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A BJT needs base current to stay saturated: with a forced beta of about 20 (to guarantee saturation over β spread and temperature), 2 A needs ~**100 mA** of base current. In the simulation V_CE(sat) is only **0.11 V**, so the transistor itself dissipates just **0.22 W**, but the base circuit draws **0.49 W** from the 5 V supply (mostly lost in the 43 Ω resistor): **0.71 W** in total, and a logic pin can't supply 100 mA anyway. The MOSFET needs no steady gate current: with 50 mΩ it drops **83 mV** and dissipates **0.16 W**, with nothing lost in the drive. At high current and low voltage the MOSFET wins clearly. BJTs remain competitive at high voltage with modest current, or where a fixed ~0.2 V drop beats `I²·R` at very high current, and they are cheap and ESD-robust.

* **2. Step-by-Step Calculation:**
1. Base current: `(5 − 0.75 V)/43 Ω = 99 mA` (simulated **98.8 mA**); forced β = 1.98 A / 0.099 A ≈ **20**.
2. BJT switch loss: `1.98 A × 0.108 V = 0.21 W`; base–emitter `0.099 × 0.75 = 0.07 W` → device **0.29 W**.
3. Base supply power: `5 V × 99 mA = 0.49 W` → total **0.71 W**.
4. MOSFET: `I·R ≈ 2 × 0.042 Ω ≈ 83 mV` (simulated **83 mV**) → `0.083 × 1.99 = 0.165 W`.

* **3. Tricky Points Top Companies Ask:**
- **Thermal behaviour:** BJT V_BE falls with temperature (current hogging, second breakdown); MOSFET R_DS(on) rises with temperature, which helps paralleled switches share current (though not in linear mode, T3.11).
- **Storage time:** a deeply saturated BJT takes µs to turn off; a MOSFET's switching is set by gate charge and drive current.
- **Darlingtons** reduce base current but saturate at ~1 V, so they dissipate more at high current.
- **MOSFET drive** isn't free at high frequency (`Q_G·V·f`), but it is zero at DC.
- **ESD and gate oxide:** MOSFET gates need protection in exposed positions; BJTs are more forgiving.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**BJT: pay in base current. MOSFET: pay in gate charge (only when switching).**" For DC power switching, the MOSFET wins.

* **5. Circuit Diagram:** ![KiCad schematic for Question 48](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_48.svg)
KiCad source: `schematics/kicad/q3_48.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: power breakdown of a saturated npn BJT and a MOSFET switching 2 A](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_48.png)

**Key points (from the simulation):**

- BJT: V_CE(sat) **0.11 V**, I_B **99 mA**, switch loss 0.22 W + base drive 0.49 W = **0.71 W**.
- MOSFET: V_DS **83 mV**, **0.16 W**, no gate current.

## Question 49: When a MOSFET turns off 5 A at 24 V, the drain overshoots to about 37 V and rings at 50 MHz. Where does that come from, and how do you design an RC snubber?

* **Source & Skill Tag:** [1] §3.5.4 Power switching cautions (C. MOSFET drain capacitances, D. current and power ratings) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The current in the power loop's stray inductance (**20 nH** of PCB trace and package) can't stop instantly. When the channel opens, that current charges the MOSFET's output capacitance (**500 pF C_oss**) and they form an LC tank: the drain overshoots to **36.5 V** and rings at `1/(2π√(LC))` = **50 MHz**, a strong EMI source and a stress on the voltage rating. An **RC snubber** across drain–source damps the tank: make R about equal to the tank's characteristic impedance `√(L/C)` = 6.3 Ω (here 6.8 Ω), and C several times C_oss (2.2 nF) so the resistor, not the capacitor, dominates at the ring frequency. The simulated drain then rises cleanly, with a first peak of **22.6 V** and no ringing. The price is about `C·V²·f` of extra loss (≈ 0.13 W at 100 kHz). The first fix, though, is layout: a smaller power loop (decoupling capacitor right next to the FET) lowers L and both the overshoot and the ring.

* **2. Step-by-Step Calculation:**
1. Ring frequency: `f = 1/(2π√(20 nH × 500 pF)) = 50 MHz`.
2. Characteristic impedance: `Z₀ = √(L/C) = √(20n/500p) = 6.3 Ω`.
3. Overshoot estimate: `ΔV ≈ I·Z₀ = 5 A × 6.3 Ω ≈ 32 V` (undamped); simulated peak **36.5 V** (the FET's turn-off time and losses reduce it from 24 + 32 V).
4. Snubber: `R ≈ Z₀ → 6.8 Ω`; `C ≈ 3–4 × C_oss → 2.2 nF`; simulated first peak **22.6 V**.
5. Snubber loss: the capacitor is charged and discharged each cycle: `C·V²·f = 2.2 nF × 576 × 100 kHz ≈ 0.13 W`.

* **3. Tricky Points Top Companies Ask:**
- **Find L and C on the bench:** measure the ring frequency f₁, add a known capacitor C_add across the FET, measure f₂; then `C_oss = C_add/((f₁/f₂)² − 1)` and L follows.
- **The snubber must be at the FET,** with its own short loop; a snubber 2 cm away has its own inductance and doesn't damp the ring.
- **Ringing couples into everything:** 50 MHz harmonics show up in conducted and radiated EMI scans; it's often the reason a converter fails EMC.
- **Too big a snubber C** just adds loss (and slows the edge); too small leaves the ring.
- **Probe carefully:** a long ground lead on the scope probe creates its own 100 MHz ring; use a tip-and-barrel or a coax probe adapter.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Snubber R ≈ √(L/C_oss), C ≈ 3–4 × C_oss.**" Shrink the loop first; snub what's left.

* **5. Circuit Diagram:** ![KiCad schematic for Question 49](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_49.svg)
KiCad source: `schematics/kicad/q3_49.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: drain voltage at turn-off with 20 nH loop inductance, without and with an RC snubber](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_49.png)

**Key points (from the simulation):**

- No snubber: drain peaks at **36.5 V**, rings at **50 MHz**.
- 6.8 Ω + 2.2 nF snubber: first peak **22.6 V**, settles to 24 V without ringing.

## Question 50: For a 600 V switch, compare the on-state drop of an IGBT (V_CE(sat) 1.8 V at 50 A) and a 0.1 Ω MOSFET from 0 to 50 A. Which would you choose at 5 A, and at 50 A?

* **Source & Skill Tag:** [1] §3.5.7 IGBTs and other power semiconductors (Figure 3.110), §3.5.5 MOSFETs versus BJTs as high-current switches | Power Electronics & BMS
* **1. Direct Answer:**
An IGBT is a MOSFET driving a bipolar output: it has a diode-like knee (here about 0.5 V) and then a shallow slope, because the injected minority carriers make its high-voltage drift region conduct well. A MOSFET is a pure resistor, `I·R_DS(on)`. At **5 A** the MOSFET wins easily: **0.23 V versus 0.65 V**. At **50 A** the IGBT wins: **1.8 V (89 W) versus 2.6 V (129 W)**. The curves cross at **≈ 23 A**. At high voltage (≥ 600 V) MOSFET R_DS(on) grows steeply with voltage rating (roughly V^2.5 for silicon), which is why IGBTs dominate high-current, high-voltage drives (motor inverters, welders, induction heating). The IGBT's catch is switching: its stored charge gives a "tail current" at turn-off, so it is limited to ~20–50 kHz, where silicon carbide MOSFETs now compete.

* **2. Step-by-Step Calculation:**
1. MOSFET: `V = I × 0.1 Ω`: 0.5 V at 5 A by formula; simulated **0.23 V** at 5 A, **0.96 V** at 20 A, **2.57 V** at 50 A (the datasheet model's R_DS(on) rises with current).
2. IGBT: simulated **0.65 V** at 5 A, **1.03 V** at 20 A, **1.79 V** at 50 A.
3. Crossover: simulated **22.7 A**.
4. Losses at 50 A: IGBT `1.79 × 50 = 89 W`; MOSFET `2.57 × 50 = 129 W`.

* **3. Tricky Points Top Companies Ask:**
- **No body diode:** most IGBTs need a separate (co-packed) anti-parallel diode for inductive loads.
- **Tail current** at turn-off adds switching loss that grows with frequency; IGBT datasheets give E_off including the tail.
- **Paralleling:** IGBTs with a negative tempco of V_CE(sat) (older punch-through types) don't share current well; modern field-stop IGBTs have a positive tempco and parallel better.
- **Short-circuit rating:** IGBTs typically survive 5–10 µs of short circuit, and drivers use desaturation detection to turn them off in time.
- **Light-load efficiency** suffers with IGBTs because of the knee: a converter that spends most of its time at low current may prefer MOSFETs (or SiC).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**MOSFET = resistor, IGBT = diode + small resistor.**" Low current, low voltage, high frequency: MOSFET. High current, high voltage, low frequency: IGBT.

* **5. Circuit Diagram:** ![KiCad schematic for Question 50](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_50.svg)
KiCad source: `schematics/kicad/q3_50.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: on-state voltage drop versus current for a 600 V IGBT and a 0.1 Ω MOSFET](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_50.png)

**Key points (from the simulation):**

- 5 A: IGBT **0.65 V**, MOSFET **0.23 V**.
- 50 A: IGBT **1.8 V (89 W)**, MOSFET **2.6 V (129 W)**.
- The curves cross at **≈ 23 A**.

## Topic reference — T3.10: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §3.5.4 | Power switching cautions | 196–201 | Q3.46, Q3.47, Q3.49 |
| §3.5.5 | MOSFETs versus BJTs as high-current switches | 201–202 | Q3.48, Q3.50 |
| §3.5.6 | Some power MOSFET circuit examples | 202–207 | Q3.47 |
| §3.5.7 | IGBTs and other power semiconductors | 207–208 | Q3.50 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T3.11 MOSFETs in Linear Service: Paralleling, Thermal Runaway, SOA

## Question 51: Two MOSFETs are paralleled to share 2 A in a linear (not switching) circuit with one common gate drive. Their thresholds are 3.0 V and 3.3 V. How is the current shared, and what do source ballast resistors do?

* **Source & Skill Tag:** [1] §3.6.3 Paralleling MOSFETs (Figure 3.117, source ballasting) | Power Electronics & BMS
* **1. Direct Answer:**
In linear service the current is set by `V_GS − V_th`, so a few hundred mV of threshold difference matters a lot. With a common gate the low-threshold part takes **1.30 A** and the other **0.70 A** (65/35 %), so one FET dissipates almost twice the power. Worse, the hotter FET's threshold falls further, and below the zero-tempco point (Q3.52) that makes the imbalance grow. **Source ballast resistors** (0.5 Ω each) add local negative feedback: a FET that takes more current gets a larger source voltage and less V_GS. Sharing improves to **1.15 / 0.85 A**. The most robust solution is one op-amp (or current-sense loop) per MOSFET (Figure 3.117B). In *switching* service paralleling is easy, because a fully-on MOSFET's R_DS(on) rises with temperature and spreads the current; it is the linear region that is dangerous.

* **2. Step-by-Step Calculation:**
1. k = 1 A/V² for both; 2 A total needs `k[(V − 3.0)² + (V − 3.3)²] = 2` → V_GS ≈ 4.14 V.
2. Currents: `(1.14)² = 1.30 A` and `(0.84)² = 0.70 A` (simulated **1.30 / 0.70 A**).
3. With R_S = 0.5 Ω, each FET's effective transconductance drops to `g_m/(1 + g_m R_S)`; the mismatch ΔV_th is now shared between the FETs and the resistors: simulated **1.15 / 0.85 A**.
4. At 8 A total (no ballast) the split is 4.60 / 3.40 A: the ratio improves at higher current (closer to the ZTC point), but the absolute imbalance is larger.

* **3. Tricky Points Top Companies Ask:**
- **Ballast resistors cost voltage and power:** 0.5 Ω × 1 A = 0.5 V and 0.5 W each; size them for at least a few hundred mV of drop at full current to swamp V_th mismatch.
- **Match parts or bin them** by V_th when paralleling in linear amplifiers and electronic loads.
- **Separate gate resistors** are needed even in switching applications, to stop parasitic oscillation between paralleled FETs.
- **Thermal coupling** (a shared heat sink) helps: a common temperature removes the tempco-driven part of the imbalance.
- **Audio amplifiers with lateral MOSFETs** were designed to have a negative tempco at their bias current, which is why they can be paralleled without ballast; vertical power MOSFETs generally can't.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Linear paralleling needs feedback per device; switching paralleling mostly doesn't.**" Ballast with enough I·R to swamp ΔV_th.

* **5. Circuit Diagram:** ![KiCad schematic for Question 51](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_51.svg)
KiCad source: `schematics/kicad/q3_51.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: current in each of two paralleled MOSFETs with different thresholds, without and with source ballast](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_51.png)

**Key points (from the simulation):**

- 2 A total, no ballast: **1.30 A / 0.70 A**.
- With 0.5 Ω source resistors: **1.15 A / 0.85 A**.
- At 8 A total, no ballast: 4.60 / 3.40 A.

## Question 52: What is a power MOSFET's zero-temperature-coefficient (ZTC) point, and why does operating below it in linear service risk thermal runaway?

* **Source & Skill Tag:** [1] §3.6.4 Thermal runaway (Figures 3.118, 3.120) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Two temperature effects compete in a MOSFET: the threshold voltage falls (about −5 mV/K here, more current) and the carrier mobility falls (less current). At low gate drive the threshold effect wins, so **a hotter MOSFET conducts more**; at high gate drive mobility wins and **a hotter MOSFET conducts less**. The transfer curves for 25 °C and 125 °C cross at the **ZTC point: V_GS = 5.06 V, I_D = 4.3 A** in this model. At V_GS = 4 V the hot device carries **1.5× more** current, so any hot spot on the die (or the hotter of two paralleled parts) takes more current and heats further: thermal runaway and current crowding, the reason modern MOSFETs' DC SOA curves fall steeply at high voltage. Above the ZTC point (6.5 V) the hot device carries **15 % less**, which is self-limiting and is why fully-on switches share current well.

* **2. Step-by-Step Calculation:**
1. Model: 25 °C: k = 1 A/V², V_th = 3.0 V; 125 °C: V_th = 2.5 V (−5 mV/K × 100 K), k reduced by `(398/298)^−1.5 = 0.648`.
2. Crossing: `(V − 3.0)² = 0.648 (V − 2.5)²` → `V − 3.0 = 0.805 (V − 2.5)` → **V = 5.06 V**; `I_D = (2.06)² = 4.25 A` (simulated **5.06 V, 4.26 A**).
3. At 4 V: cold `(1.0)² = 1.0 A`, hot `0.648 × (1.5)² = 1.46 A` → **1.46×**.
4. At 6.5 V: cold 12.25 A, hot `0.648 × 16 = 10.4 A` → **0.85×**.

* **3. Tricky Points Top Companies Ask:**
- **Trench MOSFETs have a high ZTC current** (often tens of amps), so almost all linear operation is below it; older planar parts were more forgiving.
- **The DC SOA line** on modern datasheets bends down at high V_DS because of this hot-spotting (the "Spirito effect"); trust the curve, not `P = V·I` limits.
- **In linear amplifiers and electronic loads** choose parts specified for linear mode (with a flat, published DC SOA) or derate heavily.
- **Feedback per device** (Q3.51, Q3.53) controls the *average* current, but not hot spots within one die.
- **Switching through the linear region quickly** keeps the transient energy small; slow gate drive (Q3.47) must be checked against the pulsed SOA.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Below ZTC, heat makes more current; above ZTC, heat makes less.**" Linear service lives below ZTC: that is where MOSFETs run away.

* **5. Circuit Diagram:** ![KiCad schematic for Question 52](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_52.svg)
KiCad source: `schematics/kicad/q3_52.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: MOSFET transfer curves at 25 °C and 125 °C crossing at the zero-temperature-coefficient point](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_52.png)

**Key points (from the simulation):**

- ZTC at **V_GS = 5.06 V, I_D = 4.3 A**.
- At V_GS = 4 V the hot device conducts **1.5×** more; at 6.5 V, **15 % less**.

## Question 53: A home-built electronic load (op-amp + MOSFET + 0.1 Ω sense resistor) is set to 2 A on a 30 V supply. The MOSFET is rated 150 W, yet it fails after about half a minute on a small heat sink. Why?

* **Source & Skill Tag:** [1] §3.6.4 Thermal runaway (SOA, heat sinking), §3.6.3 Paralleling MOSFETs (Figure 3.117B, current-sensing feedback) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The loop works perfectly: it forces 0.2 V across the sense resistor, so the current is **2.00 A**, and the MOSFET drops the rest: `(30 − 0.2) × 2 = 59.6 W`, continuously. The "150 W" rating assumes the case is held at 25 °C, which no real heat sink can do. With a total junction-to-ambient resistance of **3.5 K/W** (small heat sink) the junction heads for **234 °C** and passes the 150 °C limit after **37 s**, which matches the failure. A **2.0 K/W** heat sink with a fan gives **144 °C**: marginal. And in linear mode at 30 V the DC SOA (Q3.52) may allow far less than P_tot even when the temperature looks fine. The fixes: spread the power over several MOSFETs (each with its own sense resistor and loop), add series power resistors to take part of the voltage, use a bigger heat sink with forced air, and choose MOSFETs specified for linear operation.

* **2. Step-by-Step Calculation:**
1. Current: `0.2 V/0.1 Ω = 2.00 A` (simulated **2.000 A**).
2. Power: `(30 − 0.2) × 2 = 59.6 W` (simulated **59.6 W**).
3. Junction temperature: `T_j = 25 + P·R_th`: 2.0 K/W → `25 + 119 = 144 °C`; 3.5 K/W → `25 + 209 = 234 °C` (simulated **144 / 234 °C**).
4. Time to 150 °C with τ = 40 s: `t = −τ ln(1 − 125/209) = 40 × 0.91 = 37 s` (simulated **37 s**).
5. Per-FET budget for T_j ≤ 125 °C at 2 K/W: 50 W → use two FETs at 30 W each, or a series resistor taking 10–15 V.

* **3. Tricky Points Top Companies Ask:**
- **R_th(j-c) is only the start:** add case-to-sink (thermal pad, 0.2–1 K/W) and sink-to-air; the total, not the datasheet's 0.5 K/W, sets T_j.
- **The loop hides the problem:** the current reading stays perfect right up to failure; monitor temperature (an NTC on the heat sink) and add a thermal cutoff.
- **Op-amp stability:** a power MOSFET's gate capacitance with the op-amp's output resistance adds a pole; a small gate resistor and a feedback capacitor are usually needed.
- **Fail-short:** MOSFETs usually fail short drain-to-source, turning the load into a dead short on the supply under test; fuse the input.
- **Pulse testing** (low duty cycle) allows much higher peak power; use the transient thermal impedance curve.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Linear power = (V_in − V_out) × I, all of it, all the time.**" T_j = T_a + P·R_th(total); the datasheet P_tot assumes a 25 °C case.

* **5. Circuit Diagram:** ![KiCad schematic for Question 53](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_53.svg)
KiCad source: `schematics/kicad/q3_53.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: junction temperature of an electronic-load MOSFET dissipating 60 W with two heat sinks](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_53.png)

**Key points (from the simulation):**

- The loop holds **2.00 A**; the MOSFET dissipates **59.6 W**.
- 2.0 K/W: T_j settles at **144 °C**; 3.5 K/W: passes **150 °C after 37 s**, heading for **234 °C**.

## Question 54: An off-line power supply needs a few mA from its 400 V bus to start its controller. How does a depletion-mode MOSFET with one resistor do this, and what does it cost?

* **Source & Skill Tag:** [1] §3.6.2 Some depletion-mode circuits (Figures 3.112–3.115) | Power Electronics & BMS
* **1. Direct Answer:**
A depletion-mode MOSFET conducts at V_GS = 0, so with a resistor in its source and the gate tied to the bottom of that resistor it is a **two-terminal current source**, just like the JFET of Q3.11, but rated for hundreds of volts. With V_th = −2 V and 1 kΩ it settles at V_GS ≈ −1 V and **1.0 mA**: **1.01 mA at 50 V** and **1.06 mA at 400 V**, nearly independent of the bus. That current charges the controller's 12 V supply capacitor (clamped here by a 12 V zener) until the converter starts and its auxiliary winding takes over. The cost is dissipation: **0.41 W at 400 V**, wasted for as long as it runs, so good designs switch it off after start-up (or use a controller with an integrated high-voltage start-up switch). Compared with a 400 kΩ start-up resistor, it gives the same current at 50 V and 400 V, so start-up time doesn't depend on line voltage.

* **2. Step-by-Step Calculation:**
1. Self-bias: `I = k(V_GS − V_th)²` with `V_GS = −I·R`: `1 mA/V² × (2 − 1000·I)² = I` → `(2 − i)² = i` (mA) → **i = 1.0 mA**.
2. Simulated: **1.006 mA** at 50 V, **1.030 mA** at 200 V, **1.058 mA** at 400 V (small λ).
3. Dissipation at 400 V: `(400 − 13) V × 1.06 mA ≈ 0.41 W` (simulated **410 mW**).
4. Start-up time for a 10 µF supply cap to 12 V: `C·V/I = 10 µF × 12 V / 1 mA = 120 ms`.
5. A plain resistor giving 1 mA at 50 V (37 kΩ) would give 10 mA and 3.7 W at 400 V.

* **3. Tricky Points Top Companies Ask:**
- **Voltage rating and creepage:** the MOSFET must be rated above the bus peak with margin (surge), and the PCB spacing must meet safety creepage for 400 V.
- **SOA at high V_DS:** 0.4 W at 400 V is a low-current, high-voltage point; check the DC SOA line, not just P_tot.
- **Depletion MOSFETs are normally on:** they conduct with no gate drive, which is the point here but a hazard if used as a switch.
- **Turning it off:** pulling the gate below V_th (e.g. with a transistor from the auxiliary supply) cuts the current to leakage.
- **Other uses:** current-limiting a telecom line, high-voltage constant-current LED strings, protecting inputs from overvoltage (Figure 3.112 idea).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Depletion FET + source resistor = a high-voltage current source in two parts.**" Constant start-up current at any line voltage; pay V·I while it runs.

* **5. Circuit Diagram:** ![KiCad schematic for Question 54](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_54.svg)
KiCad source: `schematics/kicad/q3_54.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: start-up current and MOSFET dissipation of a depletion-mode current source versus bus voltage](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_54.png)

**Key points (from the simulation):**

- Current **1.01 mA at 50 V**, **1.06 mA at 400 V**.
- Dissipation **0.41 W** at 400 V.

## Question 55: A D-PAK MOSFET dissipates 2 W on an FR-4 board. With the minimum footprint pad its junction runs too hot. How much does a large copper area with thermal vias help, and how long does it take to heat up?

* **Source & Skill Tag:** [1] §3.6.4 Thermal runaway (heat sinking and thermal resistance), §3.5.4 Power switching cautions (D. current and power ratings) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
Without a heat sink, the PCB copper *is* the heat sink. The thermal path is junction → case (about 3 K/W) → pad and copper → air. With the **minimum pad**, the board-to-air resistance is about 58 K/W, so the junction reaches `25 + 2 × 61 =` **147 °C**, over a 125 °C design limit. With **6 cm² of 2 oz copper plus thermal vias** to inner planes it drops to about 23 K/W, giving **77 °C**. The board's heat capacity sets the time constant: about **3.5 min** for the small pad and **4.3 min** for the large copper. So a short burst can be fine where a continuous load is not, but you can't rely on that for a steady load. Layout rules: big copper pour on the tab, many vias (0.3 mm, 1 mm pitch) under the pad, inner planes to spread heat, and nothing heat-sensitive (electrolytics, references) nearby.

* **2. Step-by-Step Calculation:**
1. Small pad: `R_th(j-a) = 3 + 58 = 61 K/W` → `T_j = 25 + 2 × 61 = 147 °C` (simulated **147.0 °C**).
2. Large copper: `3 + 23 = 26 K/W` → `25 + 52 = 77 °C` (simulated **77.0 °C**).
3. Time constants: `τ ≈ R_ba × C_board`: 58 K/W × 3 J/K ≈ 174 s and 23 K/W × 12 J/K ≈ 276 s (simulated 63 % times **208 s** and **260 s**).
4. Power allowed for T_j ≤ 125 °C: small pad `100/61 = 1.6 W`; large copper `100/26 = 3.8 W`.

* **3. Tricky Points Top Companies Ask:**
- **Datasheet R_th(j-a)** is measured on a specific test board (often 1 in² of 2 oz copper); your board can be much better or much worse.
- **Thermal vias** need to be filled or tented carefully to avoid solder wicking away from the pad during reflow.
- **Neighbouring hot parts add up:** two 2 W parts close together on the same copper see each other's heat.
- **Measure it:** a thermocouple on the tab or a thermal camera (with emissivity correction) under the real enclosure, not on an open bench.
- **Enclosure and altitude** reduce convection; a sealed box at 50 °C ambient changes everything.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**On a PCB, copper area is your heat sink: T_j = T_a + P × (R_jc + R_board).**" Roughly 50–60 K/W for a bare pad, 20–30 K/W with a few cm² and vias.

* **5. Circuit Diagram:** ![KiCad schematic for Question 55](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q3_55.svg)
KiCad source: `schematics/kicad/q3_55.kicad_sch`

* **6. Circuit Waveform:** ![Simscape thermal model: junction temperature of a 2 W D-PAK MOSFET on a minimum pad and on a large copper area](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q3_55.png)

**Key points (from the simulation):**

- Minimum pad: T_j **147 °C** (τ ≈ 3.5 min).
- Large copper + vias: T_j **77 °C** (τ ≈ 4.3 min).

## Topic reference — T3.11: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §3.6.1 | High-voltage piezo amplifier | 208–209 | background |
| §3.6.2 | Some depletion-mode circuits | 209–212 | Q3.54 |
| §3.6.3 | Paralleling MOSFETs | 212–214 | Q3.51, Q3.53 |
| §3.6.4 | Thermal runaway | 214–222 | Q3.52, Q3.53, Q3.55 |
| §3.5.4 | Power switching cautions (ratings) | 196–201 | Q3.55 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.
