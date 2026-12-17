# Digital Logic — Q&A

## T10.1 Logic States, Number Codes, Gates and Truth Tables

## Question 1: A CMOS inverter runs from 3.3 V. Where does it switch, what are V_IL and V_IH, and what noise margin is left against an LVTTL driver (V_OL ≤ 0.4 V, V_OH ≥ 2.4 V)? What changes at 5 V?

* **Source & Skill Tag:** [1] §10.1.2 Logic states (logic levels, noise immunity); §10.2.3 CMOS and bipolar characteristics | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A "logic level" is a voltage range, not a single voltage. A CMOS inverter is a PMOS pull-up and an NMOS pull-down driven by the same input. With matched transistors it switches at half the supply: the simulated transfer curve crosses V_out = V_in at **1.65 V** (3.3 V supply) and **2.50 V** (5 V supply). The input is safely LOW below V_IL and safely HIGH above V_IH. These are the points where the curve's slope is −1: **1.44 V and 1.86 V** at 3.3 V. Against an LVTTL driver the noise margins are **1.04 V** for LOW (1.44 − 0.4) but only **0.54 V** for HIGH (2.4 − 1.86). Near mid-rail both transistors conduct, so a **5.9 mA** "crowbar" current flows at 3.3 V and **23.6 mA** at 5 V. Inputs must never sit in this region.

* **2. Step-by-Step Calculation:**
1. Switching point: equal transistors with V_th = 0.8 V → V_M = V_DD/2 = **1.65 V** (simulated 1.65 V; 2.50 V at 5 V).
2. V_IL and V_IH where dV_out/dV_in = −1: simulated **1.44 V / 1.86 V** at 3.3 V, **2.08 V / 2.93 V** at 5 V.
3. Noise margin LOW: NM_L = V_IL − V_OL(driver) = 1.44 − 0.40 = **1.04 V**.
4. Noise margin HIGH: NM_H = V_OH(driver) − V_IH = 2.40 − 1.86 = **0.54 V**.
5. Crowbar current at V_M: both FETs in saturation, I = (β/2)(V_M − V_th)². It scales with (V_DD/2 − V_th)²: (2.5 − 0.8)²/(1.65 − 0.8)² = 4.0. Simulated 23.6 mA / 5.9 mA = **4.0**.

* **3. Tricky Points Top Companies Ask:**
- **Datasheet levels are guarantees, not typical values:** 74HC at 4.5 V guarantees V_IH = 3.15 V and V_IL = 1.35 V. The real switching point (≈ V_DD/2) is far inside these limits, which leaves room for process and temperature.
- **TTL-compatible CMOS (HCT, AHCT, LVC):** the input stage is skewed to switch at about 1.4 V, so V_IH = 2.0 V. That lets 3.3 V or TTL outputs drive 5 V parts.
- **Noise margin is two-sided and depends on the driver:** the HIGH margin against an LVTTL driver here is half the LOW margin. Ground bounce and supply sag eat into whichever margin is smaller.
- **Mid-rail inputs cost power:** a slowly rising edge or a floating input parks the gate in the crowbar region (see Q10.27 and Q10.28).
- **Transfer curves shift with V_DD:** V_IL and V_IH scale with supply, so a 3.3 V output into a 5 V CMOS input (V_IH = 2.93 V here) has almost no margin.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**CMOS flips at half the rail; guarantee 30 % / 70 %.**" Use the datasheet V_IL/V_IH for design, not the switching point.

* **5. Circuit Diagram:** ![KiCad schematic for Question 1](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_1.svg)
KiCad source: `schematics/kicad/q10_1.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: CMOS inverter transfer curves and crowbar current at 3.3 V and 5 V](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_1.png)

**Key points (from the simulation):**

- 3.3 V: switches at **1.65 V**; V_IL = 1.44 V, V_IH = 1.86 V (squares on the curve).
- 5 V: switches at **2.50 V**; V_IL = 2.08 V, V_IH = 2.93 V.
- Crowbar current peaks at mid-rail: **5.9 mA** (3.3 V) and **23.6 mA** (5 V).

## Question 2: An old board gates signals with diode-resistor AND gates (1N4148 + 10 kΩ pull-up, 5 V), three in cascade. The final LOW measures 1.9 V and a 74HC input misreads it. Why can't diode logic be cascaded?

* **Source & Skill Tag:** [1] §10.1.5 Discrete circuits for gates (diode logic, transistor gates) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A diode gate has no gain. Its output LOW is one diode drop above the input LOW that pulls it down. When the input is LOW, the pull-up current flows through the diode into the driver, so the gate output is V_in(LOW) + V_f. In a cascade, every stage adds another V_f. The simulation shows **0.68 V, 1.29 V and 1.90 V** after stages 1, 2 and 3. The third level sits inside the 74HC undefined band (1.5–3.5 V at 5 V). The first driver must also sink the sum of all pull-up currents (**1.11 mA**). An active gate (a transistor, or any IC gate) restores full levels at every stage. That level restoration is why real logic is built from amplifying elements.

* **2. Step-by-Step Calculation:**
1. Input LOW = 0.056 V (50 Ω driver sinking the pull-up currents).
2. Stage 1: 0.056 V + V_f ≈ 0.056 + 0.62 = **0.68 V** (V_f including I·R_on at ≈ 0.4 mA).
3. Stage 2: 0.68 + 0.61 = **1.29 V**; stage 3: 1.29 + 0.61 = **1.90 V** (simulated).
4. 74HC at 5 V: V_IL ≈ 1.5 V. Stage 3's LOW is **above V_IL** and therefore undefined.
5. Driver current: (5 − 0.68)/10 k + (5 − 1.29)/10 k + (5 − 1.90)/10 k ≈ 0.43 + 0.37 + 0.31 = **1.11 mA** (simulated).

* **3. Tricky Points Top Companies Ask:**
- **HIGH is fine, LOW degrades:** when the inputs are HIGH, all diodes are reverse-biased and every node pulls up to 5 V. Only LOW accumulates diode drops.
- **The driver carries every pull-up:** a long chain loads the first output, so its V_OL rises further.
- **Speed is set by the pull-ups:** the rising edge is 10 kΩ × node capacitance, the same weakness as any resistor pull-up (see Q10.4).
- **Diode-OR still has uses:** wired-OR of interrupt or reset lines, and OR-ing power rails. It works where one level is enough and nothing is cascaded.
- **Schottky diodes help but don't fix it:** a 0.3 V V_f allows one more stage, but there is still no gain or level restoration.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**No gain, no restore: each diode stage adds a V_f to LOW.**" One diode gate is fine; for two or more, use real gates.

* **5. Circuit Diagram:** ![KiCad schematic for Question 2](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_2.svg)
KiCad source: `schematics/kicad/q10_2.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: three cascaded diode-AND gates, output levels of each stage](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_2.png)

**Key points (from the simulation):**

- All stages reach **5.00 V** when input A is HIGH.
- LOW levels: **0.68 V → 1.29 V → 1.90 V**, one diode drop per stage.
- Stage 3 lands inside the 74HC undefined band (grey).

## Question 3: A 4-bit counter value crosses a connector to another board. The four lines have different loads (10–70 pF from a 50 Ω driver). When it counts 7 → 8 the receiver briefly reads 0. Why, and why would Gray code fix it?

* **Source & Skill Tag:** [1] §10.1.3 Number codes (Gray code, Exercise 10.6) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
In binary, 7 → 8 (0111 → 1000) changes **all four bits at once**. Each line is an RC (50 Ω × 10, 25, 45 or 70 pF), so each crosses the 1.65 V receiver threshold at a different time. Between the first and last crossing, the receiver sees intermediate codes. The simulation reads **7 → 6 → 4 → 0 → 8**, with a false **0 lasting 0.9 ns**, inside a 2.7 ns window. A clock edge or asynchronous sampler landing there gets a wildly wrong value. Gray code changes **exactly one bit** per count (7 = 0100 → 8 = 1100), so the receiver only ever sees 7 or 8. That makes Gray code the standard choice for asynchronous FIFO pointers, rotary encoders and any count sampled without a shared clock.

* **2. Step-by-Step Calculation:**
1. Threshold crossing of an RC edge at 50 %: t = 0.69·R·C.
2. bit 0 (10 pF): 0.69 × 50 × 10 p ≈ 0.35 ns, plus the 0.5 ns source edge ≈ **0.62 ns** (simulated).
3. bit 1 (25 pF) → **1.12 ns**; bit 2 (45 pF) → **1.81 ns**; bit 3 (70 pF, rising) → **2.68 ns**.
4. Codes in between: 0111 → 0110 (6) → 0100 (4) → 0000 (**0**) → 1000 (8).
5. False 0 duration = 2.68 − 1.81 = **0.87 ns** (≈ 0.9 ns); total skew window **2.1 ns**.

* **3. Tricky Points Top Companies Ask:**
- **Skew, not slow edges, causes it:** even perfectly fast lines show this if their lengths or loads differ. Matched routing only shrinks the window.
- **Synchronous buses avoid it by timing:** a shared clock samples after all bits settle (setup time). Gray code is for cases with no shared clock.
- **Async FIFO pointers:** each pointer is Gray-coded, then synchronized into the other clock domain. A Gray pointer is off by at most one count, never garbage.
- **Encoders:** absolute optical encoders use Gray tracks for the same reason; misaligned sensors otherwise give big position jumps.
- **Converting:** binary → Gray is g = b ⊕ (b >> 1) (one XOR per bit); Gray → binary is a running XOR from the MSB down.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Gray changes one bit, so skew can only cost one count.**" Use it whenever a multi-bit value is sampled asynchronously.

* **5. Circuit Diagram:** ![KiCad schematic for Question 3](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_3.svg)
KiCad source: `schematics/kicad/q10_3.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: four skewed bus lines and the value seen by the receiver, binary vs Gray](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_3.png)

**Key points (from the simulation):**

- The four binary lines cross 1.65 V at **0.62, 1.12, 1.81 and 2.68 ns**.
- The receiver decodes **7, 6, 4, 0, 8**: a false 0 for **0.9 ns**.
- The Gray-coded bus only ever reads **7 or 8**.

## Question 4: Why did CMOS replace resistor pull-up (NMOS-style) logic? Compare an NMOS inverter with a 1 kΩ or 10 kΩ pull-up against a CMOS inverter, all driving 20 pF at 1 MHz from 3.3 V.

* **Source & Skill Tag:** [1] §10.1.5 Discrete circuits for gates; §10.2.2 IC gate circuits | Power Electronics & BMS
* **1. Direct Answer:**
A pull-up resistor faces a trade-off that cannot be escaped. A small resistor wastes static power whenever the output is LOW: 3.3 V/1 kΩ = **3.2 mA**, for an average of **5.51 mW** at 50 % duty. A large resistor saves power (**0.75 mW** with 10 kΩ) but makes the rising edge slow: **451 ns** for 10–90 % with 20 pF. At 1 MHz the output only reaches **3.00 V** before the next fall. A CMOS inverter replaces the resistor with a PMOS switch that is on only when the output should be HIGH. It has **no static current** and a **2.3 ns** edge, and draws only the charging energy C·V²·f: **0.26 mW** simulated against 0.22 mW from C·V²·f. CMOS is fast and low-power at the same time, which is why it took over.

* **2. Step-by-Step Calculation:**
1. Static current with 1 kΩ when OUT = LOW: 3.3/1 k = 3.3 mA (simulated 3.2 mA with the NMOS drop).
2. Average power at 50 % duty: 3.3 × 3.2 mA × 0.5 + C·V²·f ≈ 5.3 + 0.2 = **5.5 mW** (simulated 5.51 mW).
3. Rise time 10–90 %: 2.2·R·C = 2.2 × 1 k × 20 p = **44 ns** (simulated 45 ns); with 10 kΩ: **440 ns** (simulated 451 ns).
4. CMOS dynamic power: C·V²·f = 20 p × 3.3² × 1 M = **0.218 mW**. Simulated 0.258 mW: the extra is crowbar and internal capacitance.
5. Power ratio 1 kΩ : CMOS ≈ 5.51/0.26 ≈ **21×**.

* **3. Tricky Points Top Companies Ask:**
- **Open-drain buses still use pull-ups:** I²C, interrupt lines and wired-AND resets accept the same trade-off. Pick R from the rise-time spec and the sink current.
- **Asymmetric edges:** the NMOS pulls LOW fast (25 Ω) but the resistor pulls HIGH slowly, so duty cycle distorts at high frequency.
- **CMOS power is not zero:** it grows with frequency and V² (Q10.26) and with slow input edges (Q10.27).
- **V_OL with a pull-up:** the LOW level is a divider of R_on and R. A strong pull-up raises V_OL (here only a few mV, but large with weak drivers).
- **Battery products:** a 1 kΩ pull-up held LOW in sleep is 3.3 mA, enough to drain a coin cell in days.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A pull-up trades power for speed; CMOS refuses the trade.**" Pull-ups cost 2.2·R·C in time and V²/R in power.

* **5. Circuit Diagram:** ![KiCad schematic for Question 4](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_4.svg)
KiCad source: `schematics/kicad/q10_4.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: NMOS pull-up inverters vs CMOS inverter, outputs and supply current](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_4.png)

**Key points (from the simulation):**

- 10 kΩ pull-up: t_r = **451 ns** and only **3.00 V** reached in a 0.5 µs half-period.
- 1 kΩ pull-up: **3.2 mA** whenever LOW, average **5.51 mW**.
- CMOS: current only in edge spikes, average **0.26 mW**.

## Question 5: A bipolar ADC (±1.024 V, 12-bit, two's complement) digitizes a 0.9 V sine. On the plot, the signal jumps to near full scale every time it crosses zero. What is the bug, and how do two's complement and offset binary differ?

* **Source & Skill Tag:** [1] §10.1.3 Number codes (signed numbers, two's complement, offset binary) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The firmware reads the 12 output bits as an **unsigned** number. In two's complement a small negative value has its MSB set: −22 is binary 1111 1110 1010, which as unsigned is **4074**. The trace therefore jumps from 536 to 4074 when the input goes from +0.27 V to −0.011 V. Fixes: **sign-extend** bit 11 into a 16-bit signed integer (OR with 0xF000 when bit 11 = 1), or convert to **offset binary** by inverting the MSB (code + 2048). Offset binary gives a smooth 0…4095 ramp centred at 2048 (here 2584 → 2026). The simulation passes a 0.9 V, 1 kHz sine through a sample-and-hold (100 Ω, 1 nF, 20 kS/s) and shows all three readings of the same samples.

* **2. Step-by-Step Calculation:**
1. LSB = 2.048 V/4096 = **0.5 mV**; full scale −2048 … +2047.
2. Peak code: 0.9 V/0.5 mV = **1800** (simulated ±1800).
3. Held sample −0.0108 V → round(−21.6) = **−22**.
4. Two's complement of −22 in 12 bits: 4096 − 22 = **4074** (what an unsigned read gives).
5. Offset binary: −22 + 2048 = **2026**; previous sample 536 + 2048 = **2584**: a smooth step.

* **3. Tricky Points Top Companies Ask:**
- **Know the ADC's output format:** many ADCs offer two's complement or offset binary (straight binary) by pin or register. Datasheets show it in the transfer-function figure.
- **Sign extension in C:** `int16_t v = (int16_t)(raw << 4) >> 4;` uses an arithmetic shift. Avoid relying on implementation-defined shifts in portable code.
- **The symptom is distinctive:** spikes to ± full scale exactly at zero crossings almost always mean a sign or format mismatch, not noise.
- **Unipolar ADCs with an offset:** a single-supply ADC with a mid-scale bias produces offset binary naturally; subtract 2048 to get signed values.
- **DACs too:** sending two's complement data to an offset-binary DAC produces a waveform with its halves swapped.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Offset binary = two's complement with the MSB flipped.**" Zero-crossing spikes to full scale point to the number format, not the hardware.

* **5. Circuit Diagram:** ![KiCad schematic for Question 5](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_5.svg)
KiCad source: `schematics/kicad/q10_5.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: sine through a sample-and-hold and the same codes read three ways](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_5.png)

**Key points (from the simulation):**

- Sample-and-hold output steps at 20 kS/s; the peak code is **±1800**.
- At the zero crossing the two's-complement value goes **536 → −22**; read as unsigned it becomes **4074**.
- Offset binary is smooth: **2584 → 2026**.

## Topic reference — T10.1: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §10.1.1 | Digital versus analog | 703–704 | background |
| §10.1.2 | Logic states | 704–705 | Q10.1 |
| §10.1.3 | Number codes | 705–708 | Q10.3, Q10.5 |
| §10.1.4 | Gates and truth tables | 708–711 | background |
| §10.1.5 | Discrete circuits for gates | 711–712 | Q10.2, Q10.4 |
| §10.1.6 | Gate-logic example | 712–713 | background |
| §10.1.7 | Assertion-level logic notation | 713–714 | background |
| §10.2.2 | IC gate circuits | 717–718 | Q10.4 |
| §10.2.3 | CMOS and bipolar ("TTL") characteristics | 718–720 | Q10.1 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T10.2 CMOS vs TTL Characteristics; Three-State and Open-Collector Outputs

## Question 6: Can a logic output drive a 20 mA LED directly? Compare V_OH and V_OL against load current for a 74HC-type output at 5 V and a 74LVC-type output at 3.3 V.

* **Source & Skill Tag:** [1] §10.2.3 CMOS and bipolar ("TTL") characteristics (output drive, V_OH/V_OL tables) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A CMOS output is a PMOS switch to V_DD and an NMOS switch to ground, so it behaves like a voltage source with an output resistance of tens of ohms. Load current costs voltage. In the simulation a 74HC-like output (about 50 Ω at 5 V) sourcing **20 mA** sags to **3.86 V**, and sinking 20 mA it sits at **1.14 V**, which is above a TTL V_IL of 0.8 V. An LED would light, but the pin is outside its logic-level guarantees, and other outputs sharing the supply pins see the drop. A 74LVC-like output (about 12 Ω at 3.3 V) is built for this: **3.00 V** at 24 mA sourcing and **0.30 V** sinking. For 20 mA loads use an LVC/AC-family driver, a buffer such as a 74LVC1G125, or a transistor switch, and always check the package's total V_DD and GND pin-current limits.

* **2. Step-by-Step Calculation:**
1. Output resistance from the simulation: HC, (5 − 4.80)/4 mA ≈ **50 Ω**; LVC, (3.3 − 3.25)/4 mA ≈ **12 Ω**.
2. HC at 20 mA: linear estimate 5 − 20 mA × 50 Ω = 4.0 V. Simulated **3.86 V**: the drop grows as the FET leaves its linear region.
3. HC sinking 20 mA: 20 mA × 50 Ω = 1.0 V; simulated **1.14 V**, above V_IL (0.8 V) of a TTL-level input.
4. LVC at 24 mA: V_OH = **3.00 V**, V_OL = **0.30 V** (the datasheet guarantees about 2.2 V / 0.55 V at 3.0 V supply).
5. Power in the HC output at 20 mA: 1.14 V × 20 mA ≈ **23 mW** per pin, which is significant for a small package.

* **3. Tricky Points Top Companies Ask:**
- **Datasheet V_OH/V_OL are given at stated currents** (e.g. 74HC: 4 mA at 4.5 V; 74LVC: 24 mA at 3.0 V). Beyond those, the level is not guaranteed.
- **Absolute-maximum output current (±25–50 mA) is not an operating point:** running at the limit heats the die and shifts the levels.
- **Total package current:** a gate driving eight LEDs through one GND pin causes ground bounce (Q10.31) and can exceed the pin limit.
- **Sourcing vs sinking:** older families (TTL) could sink far more than source, so LEDs went to V_CC. CMOS is roughly symmetric.
- **Logic thresholds still apply to the driven pin:** if the same net also feeds a logic input, a sagging V_OH may no longer read HIGH.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A logic pin is a source with tens of ohms: ΔV = I × R_on.**" Check V_OH/V_OL at the real load current, not at zero.

* **5. Circuit Diagram:** ![KiCad schematic for Question 6](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_6.svg)
KiCad source: `schematics/kicad/q10_6.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: V_OH and V_OL against load current for HC-like and LVC-like outputs](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_6.png)

**Key points (from the simulation):**

- 74HC-like at 5 V: V_OH **4.80 V / 3.86 V** at 4 / 20 mA; V_OL **0.20 V / 1.14 V**.
- 74LVC-like at 3.3 V: V_OH **3.25 V / 3.00 V** at 4 / 24 mA; V_OL **0.05 V / 0.30 V**.
- The HC output sinking 20 mA rises above the 0.8 V TTL V_IL line.

## Question 7: A 10 kΩ pull-down holds an unused input of a bipolar TTL gate LOW, yet the gate behaves as if the input were HIGH. Why, and what pull-down value would work?

* **Source & Skill Tag:** [1] §10.2.3 CMOS and bipolar characteristics (TTL input current); §10.2.2 IC gate circuits | Lab Debugging & Bring-Up
* **1. Direct Answer:**
A bipolar TTL input is the emitter of a transistor whose base is pulled up to 5 V through about 4 kΩ. A LOW input must **sink current out of the pin**: **1.08 mA** in the simulation. A pull-down resistor carries that current, so the input sits at I·R. The input reaches the 0.8 V V_IL limit at only **912 Ω**. With 10 kΩ the internal base node climbs until the base-collector and two base-emitter junctions conduct (about 2 V), and the input settles at **1.31 V**. The gate turns on as if the input were HIGH, which is why an open TTL input reads HIGH. Use a pull-down of a few hundred ohms (≤ 900 Ω here; 74LS inputs need less current), tie the input to ground, or use a CMOS gate, whose input draws essentially no current.

* **2. Step-by-Step Calculation:**
1. Input current when shorted to ground: (5 − 0.65)/4 kΩ ≈ **1.09 mA** (simulated 1.08 mA).
2. Largest pull-down for V_in ≤ 0.8 V: R ≤ 0.8 V / ((5 − 0.65 − 0.8)/4 kΩ) ≈ 0.8/0.89 mA ≈ **0.9 kΩ** (simulated 912 Ω).
3. With 1 kΩ: V_in = **0.87 V** (just past V_IL).
4. With 10 kΩ or open: the base clamps at three junction drops (≈ 1.95 V) and V_in = 1.95 − 0.65 ≈ **1.31 V** (simulated).
5. A CMOS input with any pull-down up to MΩ: V_in ≈ 0 V.

* **3. Tricky Points Top Companies Ask:**
- **TTL LOW is "current out", HIGH is "nothing":** the fan-out of a TTL output is set by how much LOW-state current it can sink (16 mA std TTL, 8 mA LS).
- **Floating TTL reads HIGH, but noisily:** tie unused TTL inputs HIGH through about 1 kΩ (or directly), never leave them open.
- **HCT/ACT parts have TTL thresholds but CMOS inputs:** a 10 kΩ pull-down works fine there. Know which you have.
- **Open-collector TTL buses** used this input current as part of the pull-up budget; mixing in CMOS changes the numbers.
- **Reverse lesson for pull-ups on CMOS:** with negligible input current a 100 kΩ pull-up is fine statically, but it is slow and noise-prone (Q10.9).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**TTL inputs push current out when LOW: pull them down with < 1 kΩ, or don't bother.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 7](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_7.svg)
KiCad source: `schematics/kicad/q10_7.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: input voltage of a TTL input versus pull-down resistor, compared with CMOS](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_7.png)

**Key points (from the simulation):**

- Input current with the input grounded: **1.08 mA**.
- V_IL = 0.8 V is reached at **912 Ω**; 1 kΩ gives 0.87 V.
- 10 kΩ and 100 kΩ both leave the input at **1.31 V**, which reads HIGH.

## Question 8: During a bus turnaround one three-state driver is enabled 30 ns before the other is released. What happens electrically, and how big is the problem with 15 Ω drivers on 3.3 V?

* **Source & Skill Tag:** [1] §10.2.4 Three-state and open-collector devices | Power Electronics & BMS
* **1. Direct Answer:**
For 30 ns both drivers are on: A pulls the bus HIGH through its PMOS and B pulls it LOW through its NMOS. A current of **75 mA** flows straight from V_DD through both output stages to ground, and the bus sits at **1.65 V**, which is neither 0 nor 1. That is **248 mW** while it lasts, or **7.2 nJ** per turnaround. A single event like this causes supply noise and ground bounce but no damage. It becomes destructive when it repeats at bus speed, or when a firmware bug leaves two drivers enabled permanently and 75 mA heats two output stages. Fix: **break-before-make** timing, where the old driver releases (t_PZ/t_PHZ, disable time) before the new one enables. Add a turnaround cycle on shared buses.

* **2. Step-by-Step Calculation:**
1. Contention current ≈ V_DD/(R_on,P + R_on,N) = 3.3/(15 + 15) = **110 mA** ideal. Simulated **75 mA**: the FETs are not fully on at mid-rail V_DS.
2. Bus voltage: equal drivers → V_DD/2 = **1.65 V**.
3. Power during contention: 3.3 V × 75 mA = **248 mW** (shared between the two output stages).
4. Energy per 30 ns overlap: 248 mW × 30 ns ≈ 7.4 nJ (simulated **7.18 nJ** including edges).
5. Repeated at 10 MHz: 7.2 nJ × 10 MHz = **72 mW** of pure waste plus heavy supply current pulses.

* **3. Tricky Points Top Companies Ask:**
- **Enable time vs disable time:** t_PZL/t_PZH (enable) and t_PLZ/t_PHZ (disable) differ between parts; budget the worst case so the old driver is off first.
- **Power-up contention:** before firmware configures pins, two devices may both drive a shared line. Use pull-ups/downs and default-input pins.
- **Symptoms on the bench:** a mid-rail plateau on the bus, current spikes on the supply, warm drivers, and data that depends on which driver is "stronger".
- **Open-drain buses (I²C) cannot contend:** they only pull LOW, which is why multi-master buses use them.
- **Series resistors (22–33 Ω)** at each driver limit contention current and also damp ringing.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Two drivers, one wire: V_DD over 2·R_on flows straight to ground.**" Release before you enable.

* **5. Circuit Diagram:** ![KiCad schematic for Question 8](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_8.svg)
KiCad source: `schematics/kicad/q10_8.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: bus voltage and driver currents during a 30 ns enable overlap](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_8.png)

**Key points (from the simulation):**

- During the 100–130 ns overlap the bus is stuck at **1.65 V**.
- **75 mA** flows from V_DD through driver A into driver B and to ground (**248 mW**).
- Outside the overlap the drivers only draw the brief charging spike of the 30 pF bus.

## Question 9: An open-drain interrupt line (100 pF, 4.7 kΩ pull-up) runs next to a 25 MHz clock trace. The receiver sometimes counts several interrupts per event, always on the release (rising) edge. Why, and what fixes it?

* **Source & Skill Tag:** [1] §10.2.4 Three-state and open-collector devices (pull-up resistor, wired-AND) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
An open-drain output pulls LOW actively, through a few-ohm transistor, but the HIGH transition relies on the pull-up charging the line: τ = 4.7 kΩ × 100 pF = 470 ns. The line takes **321 ns** to reach the 1.65 V threshold and crawls through it at only about 3.5 mV/ns. The 10 pF coupled from the clock trace adds a ±0.15 V ripple, large compared with the slope over one clock half-period, so the plain CMOS receiver crosses its threshold **5 times** on one release. The active falling edge crosses once. Fixes: a stronger pull-up (**1 kΩ** gives 4.7× faster edges and only **1** crossing), a Schmitt-trigger receiver, less coupling (spacing, ground between traces), or push-pull drive where the bus allows it.

* **2. Step-by-Step Calculation:**
1. Rise time constant: τ = R·C = 4.7 k × 100 p = **470 ns**; time to 50 %: 0.69τ = 325 ns (simulated **321 ns**).
2. Slope at threshold: (3.3 − 1.65)/τ = 1.65/470 ns ≈ **3.5 mV/ns** → 70 mV per 20 ns clock half-period.
3. Coupled step: 3.3 V × 10 p/(100 p + 10 p) ≈ **0.30 V** per clock edge, so the ripple is larger than the per-half-period rise → multiple crossings (5 simulated).
4. With 1 kΩ: τ = 100 ns, slope ≈ 16.5 mV/ns → 330 mV per half-period > ripple → **1** crossing.
5. Pull-up current when LOW: 3.3/1 k = 3.3 mA (within the sink rating of open-drain parts).

* **3. Tricky Points Top Companies Ask:**
- **Edge asymmetry is inherent:** fast fall, slow rise. Interrupt and reset logic should trigger on the falling (active) edge where possible.
- **Choosing R:** maximum from the rise-time spec (t_r = 0.85 RC for 30–70 % in I²C), minimum from the sink current at V_OL.
- **Active pull-ups / rise-time accelerators** (e.g. on long I²C buses) switch in a strong pull-up only during the rising edge.
- **Schmitt inputs** with 0.3–0.7 V hysteresis tolerate slow, noisy edges. Many MCU GPIOs offer them as an option.
- **Wired-AND is the feature:** any device can pull the shared line LOW, which is why interrupts, resets and I²C use open-drain.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Open-drain: fast down, slow up. Slow up + noise = extra edges.**" Make the pull-up stronger or the receiver hysteretic.

* **5. Circuit Diagram:** ![KiCad schematic for Question 9](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_9.svg)
KiCad source: `schematics/kicad/q10_9.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: open-drain line with 4.7 k and 1 k pull-ups and coupled clock noise](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_9.png)

**Key points (from the simulation):**

- 4.7 kΩ: the receiver sees **5 edges** after release; the threshold is reached **321 ns** after release.
- 1 kΩ: only **1 edge**.
- The actively driven falling edge gives **1** clean edge in both cases.

## Question 10: A three-state bus is released and floats. What does a bus-hold ("keeper") circuit do, why do 74LVCH parts include it, and why can a 47 kΩ pull-down no longer set the bus's default state?

* **Source & Skill Tag:** [1] §10.2.4 Three-state and open-collector devices (floating buses) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A released bus is a capacitor charged through leakage. With 10 µA of leakage on 50 pF it drifts at 0.2 V/µs, crosses mid-rail **11.8 µs** after release, and keeps going (−0.62 V after 25 µs in the simulation). While it passes mid-rail every receiver draws crowbar current (**5.9 mA** for one gate) and its output may toggle. A bus-hold cell is a weak latch (two inverters, the feedback one through ~10 kΩ) that holds the last driven level: the bus stays at **3.20 V**. The catch is that a keeper also fights resistors. A 47 kΩ pull-down meant to define a default LOW only drags the bus to **2.56 V**, still HIGH, and both parts waste **54 µA**. With bus-hold parts, remove the pull resistors or make them strong enough to overdrive the keeper (datasheet I_BHLO/I_BHHO overdrive currents, typically up to 500 µA).

* **2. Step-by-Step Calculation:**
1. Drift rate: dV/dt = I/C = 10 µA/50 pF = **0.2 V/µs**; from 3.3 V to 1.65 V: 1.65/0.2 = 8.3 µs after the 2 µs release + ramp ≈ **11.8 µs** (simulated).
2. Keeper holding: 3.3 V − 10 µA × 10 kΩ = **3.2 V** (simulated 3.20 V).
3. Keeper vs 47 kΩ pull-down: divider 3.3 × 47/(47 + 10 + R_on) ≈ 2.7 V (simulated **2.56 V**) → reads HIGH.
4. Static current: 2.56 V/47 kΩ = **54 µA** (simulated).
5. Pull-down needed to win: drop the bus below ~1 V → R < 1 V/((3.3 − 1)/10 k) ≈ **4.3 kΩ**.

* **3. Tricky Points Top Companies Ask:**
- **Why keepers exist:** CMOS inputs must not float. A keeper is cheaper than a resistor on every line and draws no static current once the bus is settled.
- **Keepers slow drivers slightly:** each driver must overdrive the keeper's current at every edge (small for strong drivers).
- **Not for multi-level or analog use:** a keeper fights any signal that should sit mid-rail.
- **Power-up state is undefined:** a keeper holds whatever it powers up to; use explicit pull resistors (strong enough) where a defined default is needed.
- **Datasheet terms:** "bus hold" (74LVCH, ALVCH) vs plain parts; I_BHL, I_BHH (hold) and I_BHLO, I_BHHO (overdrive) currents.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A keeper remembers the last value, and argues with any resistor.**" Don't combine bus-hold with weak pull-ups.

* **5. Circuit Diagram:** ![KiCad schematic for Question 10](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_10.svg)
KiCad source: `schematics/kicad/q10_10.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: released bus without keeper, with keeper, and with keeper plus pull-down](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_10.png)

**Key points (from the simulation):**

- No keeper: the bus crosses mid-rail at **11.8 µs** and the receiver draws a **5.9 mA** crowbar current there.
- Keeper: the bus holds at **3.20 V**.
- Keeper + 47 kΩ pull-down: **2.56 V**, still HIGH, with **54 µA** wasted.

## Topic reference — T10.2: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §10.2.1 | Catalog of common gates | 715–717 | background |
| §10.2.2 | IC gate circuits | 717–718 | Q10.7 |
| §10.2.3 | CMOS and bipolar ("TTL") characteristics | 718–720 | Q10.6, Q10.7 |
| §10.2.4 | Three-state and open-collector devices | 720–722 | Q10.8, Q10.9, Q10.10 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T10.3 Combinational Logic and Karnaugh Maps

## Question 11: F = A·B + A'·C is built from NAND gates. With B = C = 1 the output should stay at 1, but a fast scope shows a dip whenever A falls. Explain the static hazard and how a K-map removes it.

* **Source & Skill Tag:** [1] §10.3.1 Logic identities; §10.3.2 Minimization and Karnaugh maps | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Logically, with B = C = 1, F = A + A' = 1 always. Physically, A reaches the two product terms by different paths: directly into the first NAND, and through a **15 ns inverter** into the second. When A falls, (A·B)' rises after one NAND delay, but (A'·C)' only falls after the inverter plus a NAND delay. For about one inverter delay both NAND outputs are 1, so the final NAND outputs 0: a **10.7 ns glitch down to 0.75 V**. This is a **static-1 hazard**. On a K-map it shows up as two adjacent 1-cells covered by different groups. The fix is to add the **consensus term B·C**, the group that bridges them. F = A·B + A'·C + B·C has the same truth table, but B·C holds F at 1 during the transition: the fixed output never drops below **2.68 V**.

* **2. Step-by-Step Calculation:**
1. A falls at t = 50 ns. (A·B)' rises after the NAND delay: about 56 ns.
2. (A'·C)' falls after inverter (15 ns) + NAND (6 ns): about 71 ns.
3. Window with both NAND outputs HIGH: about 56 to 71 ns → F = (1·1)' = 0 for about one inverter delay.
4. Simulated glitch at the 1.65 V threshold: **59.6 to 70.4 ns = 10.7 ns**, minimum **0.75 V** (the gate's output edges round it).
5. Consensus theorem: A·B + A'·C = A·B + A'·C + B·C. With B = C = 1, the B·C term is 1 throughout, so F stays 1 (simulated minimum 2.68 V).

* **3. Tricky Points Top Companies Ask:**
- **Hazards only matter where glitches are seen:** synchronous logic samples after settling, so glitches between clock edges are harmless.
- **Where they hurt:** asynchronous resets, clock or enable inputs, chip selects (Q10.12) and anything edge-sensitive (Q10.15).
- **Synthesis tools remove "redundant" consensus terms:** in an FPGA you cannot rely on hazard-free logic; register the output instead.
- **Dynamic hazards** (several glitches on a 0→1 change) arise in multi-level logic with several path lengths.
- **The general fix is a register:** feed combinational outputs into a flip-flop and use its output as the clean signal.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Adjacent 1s in different K-map loops = glitch; add the bridging loop.**" Better still, register the output.

* **5. Circuit Diagram:** ![KiCad schematic for Question 11](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_11.svg)
KiCad source: `schematics/kicad/q10_11.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: NAND implementation of A·B + A'·C, the hazard glitch and the consensus fix](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_11.png)

**Key points (from the simulation):**

- The (A'·C)' output switches late because it waits for the inverter.
- F glitches LOW for **10.7 ns**, down to **0.75 V**.
- With the consensus term B·C, F stays at 1 (minimum **2.68 V**).

## Question 12: An address decoder (74HC138-style) generates chip selects. When the address changes from 01 to 10, a scope on CS3 shows a short LOW pulse. Why, and how do designs avoid selecting the wrong chip?

* **Source & Skill Tag:** [1] §10.3.3 Combinational functions available as ICs (decoders, enable inputs) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
Two address lines change at once, but not at the same instant. Here A0 drives 200 pF (a long, heavily loaded trace) and falls slowly, while A1 rises quickly. For a few nanoseconds the decoder sees **11** and asserts **CS3'** for **6.1 ns** (down to **1.19 V**), selecting a chip that should stay idle. For a memory or peripheral, a CS pulse can start a write or drive the data bus (contention). The cure is the decoder's **enable** input: drive it with a strobe (G' or E1') that only goes active after the address has settled, and release it before the address changes. With the strobe LOW from 70 to 110 ns, the gated CS3' never moves. Microprocessor buses do exactly this with address-valid/chip-enable timing.

* **2. Step-by-Step Calculation:**
1. A1 (10 pF, 50 Ω): τ = 0.5 ns, crosses V_IH almost at once.
2. A0 (200 pF, 50 Ω): τ = 10 ns, reaches V_IL (1.0 V) after τ·ln(3.3/1.0) ≈ **12 ns**.
3. During that window the decoder input is 11 → CS3' active (low) for the overlap minus gate filtering: simulated **6.1 ns** (crossings at 44.1 and 50.2 ns).
4. Strobe timing: enable at 70 ns, about 30 ns after the address change (> 5τ settling), and disable at 110 ns, before the next change.
5. Gated output: CS3' = OR(raw CS3', strobe') stays HIGH whenever the strobe is inactive → no false select.

* **3. Tricky Points Top Companies Ask:**
- **Skew sources:** different trace lengths and loads, different driver strengths, and different gate paths inside the decoder.
- **Glitches on active-low selects are easy to miss** with a slow scope (Q10.15) but very visible to a memory chip.
- **Write strobes:** memories latch on WE' edges; a glitch on WE' during an address change corrupts a random location.
- **Synchronous alternative:** register the decoded selects on a clock edge after the address settles.
- **Gray-coded addresses** (Q10.3) avoid multi-bit changes, but only for sequential access.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Decode while the address moves, select only when it's still.**" Gate decoders with a strobe.

* **5. Circuit Diagram:** ![KiCad schematic for Question 12](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_12.svg)
KiCad source: `schematics/kicad/q10_12.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: skewed address lines, false chip select and strobe-gated chip select](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_12.png)

**Key points (from the simulation):**

- A1 rises in about 1 ns; A0 takes over 10 ns to fall.
- CS3' pulses LOW for **6.1 ns** (min **1.19 V**) during an 01 → 10 change.
- Gated by the strobe, CS3' stays HIGH.

## Question 13: Minimize F(A,B,C) = Σm(0,1,4,5,6) with a Karnaugh map. How much logic and delay does minimization save compared with the canonical sum of products?

* **Source & Skill Tag:** [1] §10.3.2 Minimization and Karnaugh maps | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
On a 3-variable K-map the 1s at m0, m1, m4 and m5 form a quad where B = 0, so that group is **B'**. The remaining 1 at m6 (A = 1, C = 0) pairs with m4 into **A·C'**. So **F = B' + A·C'**. The canonical form needs five 3-input ANDs, a 5-input OR and three inverters: **17 two-input gates in 6 levels**. The minimized form needs **4 gates in 3 levels**. The simulation runs both through all eight input codes: identical truth tables (1 1 0 0 1 1 1 0), with an output delay of **9.9 ns** for the canonical circuit against **6.3 ns** for the minimized one (5 ns gates). Fewer levels also mean fewer path-length mismatches, so fewer hazards (Q10.11) and less glitch power (Q10.14).

* **2. Step-by-Step Calculation:**
1. Map (rows A, columns BC = 00, 01, 11, 10): A = 0: 1 1 0 0; A = 1: 1 1 0 1.
2. Quad: columns BC = 00 and 01, both rows → B' (A and C eliminated).
3. Pair: A = 1, BC = 00 and 10 → A·C' (B eliminated).
4. Gate count (2-input): canonical 3 NOT + 10 AND + 4 OR = **17**; minimized 2 NOT + 1 AND + 1 OR = **4**.
5. Delay: canonical 6 levels; minimized 3 levels. Simulated **9.9 ns vs 6.3 ns** at the 1.65 V threshold (the logic blocks' outputs overlap their delays, so the ratio is less than 2).

* **3. Tricky Points Top Companies Ask:**
- **Don't-cares (X)** can join any group: use them to make bigger groups (common in BCD decoders).
- **Product of sums:** group the 0s to get F' and invert; sometimes cheaper.
- **Beyond 4–5 variables** K-maps become unwieldy: tools use Quine–McCluskey or Espresso, and synthesis does it automatically.
- **Minimal is not always best:** hazard-free logic needs consensus terms that minimization removes (Q10.11).
- **In FPGAs** any function of up to 4–6 inputs fits one LUT with the same delay, so minimization matters for logic depth, not gate count.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Biggest power-of-two loops, fewest loops.**" Each doubling of a loop removes one variable.

* **5. Circuit Diagram:** ![KiCad schematic for Question 13](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_13.svg)
KiCad source: `schematics/kicad/q10_13.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: canonical vs minimized logic over all eight input codes](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_13.png)

**Key points (from the simulation):**

- Both circuits give the truth table **1 1 0 0 1 1 1 0** for inputs 000…111.
- Delay after the 001 → 010 input change: canonical **9.9 ns**, minimized **6.3 ns**.
- 17 gates / 6 levels vs 4 gates / 3 levels.

## Question 14: An 8-bit parity generator can be a chain of seven XOR gates or a balanced tree. Both give the same answer — so why does the tree use less power when the inputs arrive with a few nanoseconds of skew?

* **Source & Skill Tag:** [1] §10.3.3 Combinational functions available as ICs (parity generators) | Power Electronics & BMS
* **1. Direct Answer:**
Dynamic power is set by how many node transitions occur, not just by how many are logically needed. In a chain, input b7 passes through seven gates and b0 through one, so inputs arriving at different times (0–7 ns skew here) make intermediate nodes switch several times per input vector. Each spurious transition charges a node capacitance. Over 11 random vectors the chain's seven nodes make **91 transitions** against **48** for the tree. The chain's output toggles **16 times** where only **6** real parity changes occur. At 10 pF per node that is **4.95 nJ vs 2.61 nJ**, nearly twice the switching energy for the same function. A balanced tree has equal path depths (3 levels), so skewed inputs produce fewer glitches. It is also faster (3 gate delays instead of 7).

* **2. Step-by-Step Calculation:**
1. Energy per transition pair on a node: C·V² (½C·V² charging + ½C·V² discharging); here E = n/2 × 10 pF × 3.3².
2. Chain: 91 transitions → 91/2 × 10 p × 10.9 = **4.95 nJ**.
3. Tree: 48 transitions → **2.61 nJ**.
4. Ratio: 91/48 ≈ **1.9×** more switching in the chain.
5. Output glitches: chain 16 output edges for 6 needed changes; tree 10.

* **3. Tricky Points Top Companies Ask:**
- **Glitch power is often 10–40 % of dynamic power** in arithmetic logic (adders, multipliers), where paths are unbalanced.
- **Balancing paths** (tree structures, retiming, pipelining) reduces both delay and glitch power.
- **Activity factor α** in P = α·C·V²·f includes glitches; power-analysis tools need timing-accurate simulation to see them.
- **Registering inputs** (all bits launched by one clock edge) removes input skew, but internal path differences remain.
- **Clock gating and operand isolation** stop activity in unused blocks entirely: bigger savings than fine-tuning gates.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Unequal paths make glitches, and glitches cost C·V² each.**" Balance the tree.

* **5. Circuit Diagram:** ![KiCad schematic for Question 14](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_14.svg)
KiCad source: `schematics/kicad/q10_14.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: XOR chain vs balanced tree outputs and the chain's internal nodes](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_14.png)

**Key points (from the simulation):**

- Output edges: chain **16**, tree **10**; real parity changes **6**.
- Internal transitions: chain **91**, tree **48**.
- Switching energy at 10 pF/node: **4.95 nJ vs 2.61 nJ**.

## Question 15: A counter clocked by a combinational signal counts extra pulses, but neither the 20 MHz-limited scope channel nor the 100 MS/s logic analyzer shows any glitch. What is going on?

* **Source & Skill Tag:** [1] §10.3.1 Logic identities; §10.3.2 Minimization and Karnaugh maps (hazards) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The clock line carries a hazard glitch (the circuit of Q10.11 with 2–4 ns gates) only **2.5 ns** wide. The flip-flop sees every one: its input bandwidth is hundreds of MHz, and a few nanoseconds below threshold is a valid clock edge. It toggles **3 times** for 3 glitches. The measurement tools miss it. The scope's 20 MHz bandwidth limit (an RC of about 8 ns) turns the full-swing glitch into a **0.8 V dip** that still looks HIGH, and the analyzer sampling every 10 ns landed on it **0 times**. Debug with full scope bandwidth (and a short probe ground), use the analyzer's glitch-capture mode, or trigger on pulse width < 5 ns. The design fix: never clock from combinational logic; register the signal and use a synchronous enable.

* **2. Step-by-Step Calculation:**
1. Glitch width ≈ inverter delay − NAND delay difference: simulated **2.5 ns** at 1.65 V.
2. 20 MHz probe model: RC = 800 Ω × 10 pF = 8 ns; attenuation of a 2.5 ns pulse ≈ 1 − e^(−2.5/8) ≈ 0.27 → about 0.9 V dip (simulated **0.8 V**, minimum 2.53 V).
3. Sampling: a 2.5 ns pulse is caught by 10 ns sampling with probability 2.5/10 = 25 % per glitch; this run caught **0 of 3**.
4. Flip-flop: needs a pulse of only about 1–2 ns (minimum clock pulse width) → toggles **3 times**.
5. Required scope bandwidth for a 2.5 ns feature: BW ≥ 0.35/t_r with t_r about 1 ns → ≥ 350 MHz.

* **3. Tricky Points Top Companies Ask:**
- **The logic always "sees" more than your instruments:** if behaviour is impossible, suspect glitches faster than your measurement bandwidth.
- **Analyzer timing mode vs state mode:** state mode samples on the design's clock (hides glitches); timing mode with glitch capture flags pulses between samples.
- **Scope trigger on runt or narrow pulses** (pulse-width < 5 ns) finds rare glitches directly.
- **Probe ground leads** add ringing and can create or hide glitches. Use a spring ground tip at high bandwidth.
- **Design rule:** asynchronous inputs (clocks, resets, chip selects) must come from registers or glitch-free sources.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**If the counter counts what the scope can't see, the scope is too slow.**" Bandwidth ≥ 0.35 / (fastest edge).

* **5. Circuit Diagram:** ![KiCad schematic for Question 15](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_15.svg)
KiCad source: `schematics/kicad/q10_15.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: a 2.5 ns glitch seen at full bandwidth, through a 20 MHz limit, by an analyzer and by a flip-flop](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_15.png)

**Key points (from the simulation):**

- Full bandwidth: three **2.5 ns** glitches, one per falling edge of A.
- 20 MHz limit: only a **0.8 V** dip; the 100 MS/s analyzer samples never land on a glitch.
- The flip-flop clocked by F toggles **3 times**.

## Topic reference — T10.3: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §10.3.1 | Logic identities | 722–723 | Q10.11, Q10.15 |
| §10.3.2 | Minimization and Karnaugh maps | 723–724 | Q10.11, Q10.13, Q10.15 |
| §10.3.3 | Combinational functions available as ICs | 724–728 | Q10.12, Q10.14 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T10.4 Flip-Flops, Setup/Hold Time, Synchronizers and Metastability

## Question 16: How does a cross-coupled NAND (S'–R') latch debounce a single-pole double-throw switch, and why can't it debounce a simple pushbutton?

* **Source & Skill Tag:** [1] §10.4.1 Devices with memory: flip-flops (SR latch, switch debouncing) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Two NANDs with cross-coupled outputs form a latch. A LOW on S' sets Q = 1, a LOW on R' resets it, and with both inputs HIGH it remembers. An SPDT switch has two contacts with pull-ups. When thrown, the common contact leaves NC (R' goes HIGH, the latch just remembers) and travels about a millisecond before touching NO (S' LOW, the latch sets). Contact bounce only repeats "S' LOW" pulses, which change nothing because Q is already 1. In the simulation the NO contact makes **5 edges** of bounce and the NC contact **3 edges** on release, yet Q makes **exactly one clean edge at 2.00 ms and one at 7.00 ms**. A pushbutton has only one contact, so there is no second state for the latch to hold. It needs RC + Schmitt (see Chapter 1) or a software/counter debounce.

* **2. Step-by-Step Calculation:**
1. Truth table: S' = 0, R' = 1 → Q = 1; S' = 1, R' = 0 → Q = 0; S' = R' = 1 → hold; S' = R' = 0 → forbidden (both outputs 1).
2. Break-before-make: the contact leaves NC at 1.0 ms and reaches NO at 2.0 ms, so S' and R' are never both LOW.
3. Bounce on make (2.0–2.5 ms): S' toggles, but each LOW only re-sets Q = 1 → no change after the first.
4. Release: NO opens at 6.0 ms (S' HIGH, hold), NC makes at 7.0 ms with bounce → Q resets once at **7.00 ms**.
5. Pull-up current per contact: 3.3 V/10 k = **0.33 mA** while closed.

* **3. Tricky Points Top Companies Ask:**
- **It needs break-before-make (SPDT).** A make-before-break switch would assert S' and R' together (the forbidden state).
- **Many MCU designs debounce in software** (sample every 1–5 ms, accept after N equal samples). It's cheaper, but needs a timer.
- **Contact wetting current:** some switches need a minimum current (a few mA) to break through oxide; 10 kΩ may be too weak for gold-flash contacts in harsh environments.
- **ESD and long wires:** front-panel switches need series resistors and TVS diodes before the latch inputs.
- **The same latch structure** is inside every flip-flop; its metastability (Q10.17) is the price of memory.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**SPDT + SR latch = debounced: bounce only repeats what it already knows.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 16](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_16.svg)
KiCad source: `schematics/kicad/q10_16.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: bouncing SPDT contacts and the latch output](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_16.png)

**Key points (from the simulation):**

- S' (NO contact) bounces with **5 edges** on make; R' (NC) shows **3 edges** on release.
- Latch output: one clean edge at **2.00 ms**, one at **7.00 ms**.
- Over the whole throw-and-release the contacts produce 12 edges; the latch passes 2.

## Question 17: What is metastability? Two cross-coupled CMOS inverters are released almost exactly at their balance point. How long do they take to decide, and how does that time depend on the initial imbalance?

* **Source & Skill Tag:** [1] §10.4.4 Synchronizer (metastability); §10.4.2 Clocked flip-flops | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A latch is two inverters in a loop: a bistable circuit with an unstable balance point at about V_DD/2. If data changes inside the setup/hold window, the latch can be left near that point. It then amplifies the small difference ΔV between its nodes **exponentially**: ΔV(t) = ΔV₀·e^(t/τ), where τ ≈ C/g_m is the regeneration time constant. In the simulation the latch decides (|V_x − V_y| > 1.65 V) after **2.49 ns** for a 100 mV start and **10.5 ns** for 10 µV. That is **1.99 ns more per decade** of smaller ΔV₀, giving **τ = 0.86 ns**. Because ΔV₀ can be arbitrarily small, the resolution time has no upper bound; it only becomes improbable. That's why synchronizers give extra time (another flip-flop stage) instead of trying to "fix" metastability.

* **2. Step-by-Step Calculation:**
1. Linearized loop: C·dV/dt = g_m·V → V(t) = ΔV₀·e^(t/τ), τ = C/g_m.
2. Time to reach a decision level V_D: t = τ·ln(V_D/ΔV₀).
3. Simulated: 2.49, 4.48, 6.47, 8.46, 10.5 ns for ΔV₀ = 10⁻¹ … 10⁻⁵ V → slope **1.99 ns per decade**.
4. τ = 1.99 ns / ln(10) = **0.86 ns** (node capacitance 100 fF plus device capacitances, 1 kΩ-class transistors).
5. Extrapolation: ΔV₀ = 1 nV would need about 18.5 ns; the probability of such a small ΔV₀ shrinks proportionally.

* **3. Tricky Points Top Companies Ask:**
- **ΔV₀ comes from timing:** if data changes Δt before the clock, ΔV₀ ≈ slope × Δt. So P(t_res > t) ∝ e^(−t/τ) (Q10.18 MTBF).
- **τ is a technology number:** tens of ps in modern FPGAs, about 1 ns in old 74HC parts. Datasheets or app notes give τ and T₀.
- **A metastable output may sit mid-rail, oscillate, or resolve late** (looks like a long clock-to-Q). Downstream logic may read different values.
- **Lower V_DD or cold/hot corners increase τ:** check synchronizers at the worst corner.
- **You cannot filter or detect it reliably:** only waiting (pipelining) makes it statistically negligible.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Every τ of waiting multiplies safety by e; every 2.3 τ by 10.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 17](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_17.svg)
KiCad source: `schematics/kicad/q10_17.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: latch imbalance growing exponentially and resolution time against initial imbalance](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_17.png)

**Key points (from the simulation):**

- On a log scale the imbalance grows as straight lines: pure exponential regeneration.
- Resolution time: **2.49 ns** (100 mV) … **10.5 ns** (10 µV).
- **τ = 0.86 ns**: each 10× smaller start adds **1.99 ns**.

## Question 18: An asynchronous signal feeds two flip-flops of a state machine through different routes. Rarely, the state machine jumps to an illegal state. Why, and what is the right synchronizer structure (and its MTBF)?

* **Source & Skill Tag:** [1] §10.4.4 Synchronizer; §10.4.3 Combining memory and gates: sequential logic | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The two flip-flops sample the same edge at slightly different times: different routing delays (here 1 ns and 3.5 ns RC) and clock skew. If the asynchronous edge lands between their sampling instants, one sees the new value and the other the old. In the simulation the edge reaches FF A at **108.5 ns** and FF B at **111.0 ns**, straddling the **110 ns** clock edge. A and B **disagree for one full clock (20 ns)**, and a state machine whose next state uses both bits jumps to a state that should be unreachable. This can happen even with no metastability at all. The fix is to synchronize **once**: two flip-flops in series (the first may go metastable; the second samples a clock period later), then fan out the single synchronized copy. Its output rises cleanly at **136.5 ns**, one clock later, and every consumer sees the same value.

* **2. Step-by-Step Calculation:**
1. Arrival times: A at 108.5 ns (before the 110 ns edge, setup met) → captured; B at 111.0 ns → missed until the 130 ns edge.
2. Disagreement: FF A output at 113.5 ns, FF B at 133.9 ns → **20.5 ns** (one 20 ns clock).
3. Synchronizer MTBF = e^(t_r/τ)/(T₀·f_clk·f_data). With τ = 0.86 ns (Q10.17), T₀ = 1 ns, f_clk = 50 MHz, f_data = 1 MHz:
4. One flip-flop, t_r ≈ 20 − 5 (t_CQ, setup) = 15 ns: e^(17.4)/(1e−9 × 5e7 × 1e6) = 3.7e7/5e4 ≈ **12 min**.
5. Two flip-flops, t_r ≈ 35 ns: e^(40.7)/5e4 ≈ 4.5e17/5e4 ≈ 9e12 s ≈ **300 000 years**.

* **3. Tricky Points Top Companies Ask:**
- **Never fan out an asynchronous signal before synchronizing it**, not even to two flip-flops.
- **Multi-bit values:** synchronizing each bit separately gives incoherent words. Use Gray code (Q10.3), a handshake, or an async FIFO.
- **Pulses shorter than a clock period** may be missed entirely: use a toggle/handshake synchronizer.
- **Mark synchronizer flip-flops** (FPGA `ASYNC_REG`) so tools place them close together and don't duplicate or retime them.
- **Reset deassertion is asynchronous too:** use an async-assert, sync-deassert reset synchronizer.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**One async signal, one synchronizer, then fan out.**" Two flops in series buy MTBF exponentially.

* **5. Circuit Diagram:** ![KiCad schematic for Question 18](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_18.svg)
KiCad source: `schematics/kicad/q10_18.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: async input reaching two flip-flops at different times vs a two-flop synchronizer](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_18.png)

**Key points (from the simulation):**

- The input arrives at FF A at **108.5 ns** and at FF B at **111.0 ns**; the clock edge is at 110 ns.
- FF A and FF B disagree for **20 ns** (one clock).
- The 2-flop synchronizer output rises once, at **136.5 ns**.

## Question 19: In a two-stage shift register the clock reaches the second flip-flop 8 ns late (long trace plus a buffer). With t_CQ = 5 ns, what goes wrong, and why is "clock skew causes hold violations" true even at low clock frequency?

* **Source & Skill Tag:** [1] §10.4.2 Clocked flip-flops (setup and hold); §10.5.3 Shift registers | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
Each flip-flop must sample its D input **before** the previous stage's output changes. Q1 changes t_CQ = 5 ns after the clock edge at FF1. If the clock reaches FF2 more than t_CQ − t_hold after FF1's clock, FF2 sees Q1's **new** value and copies it in the same cycle. One bit is lost and the register "skips" a stage. The simulation shows it: with the clock **8 ns late**, Q2 equals Q1 in the same cycle (sequence 0 1 0 1 1 0 0 instead of a one-clock delay). With the FF2 clock **1 ns early**, Q2 is a clean one-clock copy (0 0 1 0 1 1 0). This is a **hold violation**, and lowering the clock frequency doesn't help because the race happens within one edge. Fixes: route the clock so the downstream flip-flop gets it first or at the same time, add delay in the data path, use a clock tree or buffer, or clock both from the same low-skew net.

* **2. Step-by-Step Calculation:**
1. Hold condition: t_CQ(min) + t_logic(min) ≥ t_hold + t_skew.
2. Here: 5 ns + 0 ≥ 2 ns + t_skew → t_skew ≤ **3 ns**.
3. Skew = 8 ns → violated by 5 ns: FF2 captures Q1's new value (same-cycle copy).
4. Skew = −1 ns (FF2 clocked first): 5 ≥ 2 − 1 → met with 4 ns margin → correct shifting.
5. Setup check is separate: t_CQ + t_logic + t_setup ≤ T_clk − t_skew. Slowing the clock fixes setup, never hold.

* **3. Tricky Points Top Companies Ask:**
- **Hold violations can't be fixed in the lab by slowing the clock:** they need a board or design change, so check them before tape-out or layout.
- **A trace propagation delay of about 6–7 ns/m** on FR-4 means 1 ns of skew per 15 cm of extra clock trace.
- **Daisy-chained clocks** (shift registers, LED drivers, 74HC595 chains) are classic victims: route the clock against the data direction, or re-time data with a negative-edge stage.
- **Clock buffers add delay:** buffered clocks to some flip-flops and not others create skew.
- **FPGA tools report hold slack:** negative hold slack is fixed by the router adding delay.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Setup is about the clock period; hold is about skew. Slowing the clock never fixes hold.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 19](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_19.svg)
KiCad source: `schematics/kicad/q10_19.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: shift register outputs with the second clock 1 ns early vs 8 ns late](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_19.png)

**Key points (from the simulation):**

- Q1 (sampled each cycle): **0 1 0 1 1 0 0**.
- FF2 clock 1 ns early: Q2 = **0 0 1 0 1 1 0**, a correct one-clock delay.
- FF2 clock 8 ns late: Q2 = **0 1 0 1 1 0 0**, the same as Q1; a bit is lost.

## Question 20: An MCU uses an RC power-on reset (10 kΩ, 1 µF) into a Schmitt-trigger reset pin. It works on the bench supply but sometimes fails to start from a slow battery charger. Why?

* **Source & Skill Tag:** [1] §10.4.5 Monostable multivibrator; §10.8.1 dc problems (power-up states) | Power Electronics & BMS
* **1. Direct Answer:**
An RC reset is a timer that starts when V_DD starts, not when V_DD becomes valid. With a fast (1 ms) supply ramp the RC node passes the Schmitt threshold (0.6 V_DD) after about one τ: RESET' releases at **10.7 ms** with V_DD = **3.30 V**, so the MCU starts properly. With a slow (50 ms) ramp the RC node simply follows V_DD with a lag of τ·slope ≈ 0.66 V. It crosses 0.6·V_DD at **23.3 ms**, when V_DD is only **1.47 V**. The MCU leaves reset in a brown-out condition (flash, oscillator and logic not specified there) and may lock up. The fix is a **voltage supervisor** (reset IC) that holds reset until V_DD exceeds a fixed threshold (e.g. 2.93 V) and then adds a delay. Alternatively, enable the MCU's internal brown-out reset. The diode across R discharges C quickly at power-down so short dropouts still reset.

* **2. Step-by-Step Calculation:**
1. Fast ramp: V_RC(t) = 3.3(1 − e^(−t/τ)), τ = 10 ms; threshold 0.6 × 3.3 = 1.98 V → t = τ·ln(1/0.4) = **9.2 ms** after the ramp (simulated release at 10.7 ms, V_DD 3.30 V).
2. Slow ramp, slope S = 3.3 V/50 ms = 66 V/s: the RC node lags by τ·S = 10 ms × 66 = **0.66 V**.
3. Release when V_DD − 0.66 ≥ 0.6·V_DD → V_DD ≥ 1.65 V. Simulated: **1.47 V at 23.3 ms** (the lag is less than τ·S early in the ramp).
4. MCU minimum V_DD 3.0 V → reset released about 1.5 V too early.
5. Supervisor: threshold accuracy ±1.5 %, timeout 1–200 ms, independent of ramp rate.

* **3. Tricky Points Top Companies Ask:**
- **Slow ramps come from** batteries, supercaps, soft-start regulators and current-limited supplies: always specify the ramp range.
- **Brown-out:** a dip that doesn't discharge the RC fully won't reset at all; supervisors and internal BOR handle dips.
- **The diode matters:** without it, C discharges only through R and V_DD's load, so a quick off-on may skip reset.
- **Reset pins with internal pull-ups** change the RC values (the internal 30–50 kΩ parallels the external R).
- **Several chips on one reset:** each needs a valid supply when reset releases; supervise the last rail to come up.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**An RC reset measures time; a supervisor measures voltage.**" Slow ramps need the supervisor.

* **5. Circuit Diagram:** ![KiCad schematic for Question 20](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_20.svg)
KiCad source: `schematics/kicad/q10_20.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: RC reset node against the Schmitt threshold with a 1 ms and a 50 ms supply ramp](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_20.png)

**Key points (from the simulation):**

- 1 ms ramp: reset released at **10.7 ms** with V_DD = **3.30 V**.
- 50 ms ramp: released at **23.3 ms** with V_DD = only **1.47 V**.
- The RC node tracks a slow ramp instead of delaying it.

## Topic reference — T10.4: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §10.4.1 | Devices with memory: flip-flops | 728–730 | Q10.16 |
| §10.4.2 | Clocked flip-flops | 730–734 | Q10.17, Q10.19 |
| §10.4.3 | Combining memory and gates: sequential logic | 734–737 | Q10.18 |
| §10.4.4 | Synchronizer | 737–739 | Q10.17, Q10.18 |
| §10.4.5 | Monostable multivibrator | 739 | Q10.20 |
| §10.4.6 | Single-pulse generation with flip-flops and counters | 739–740 | background |
| §10.5.3 | Shift registers | 744–745 | Q10.19 |
| §10.8.1 | dc problems | 755–756 | Q10.20 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T10.5 Registers, Counters and Shift Registers

## Question 21: Why shouldn't you decode the outputs of a ripple counter? Show what a 3-bit ripple counter outputs when it wraps from 7 to 0.

* **Source & Skill Tag:** [1] §10.5.2 Counters (ripple vs synchronous) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
In a ripple counter only the first flip-flop sees the clock. Each later stage is clocked by the previous stage's output, so the bits change **one after another**, each 8 ns after the previous one in this simulation. At the 7 → 0 wrap (111 → 000) the outputs pass through **7 → 6 → 4 → 0** over **16 ns**. Any logic decoding the count, such as "count = 4 → fire", sees those false codes and may glitch or trigger. A ripple counter is fine as a frequency divider or a slow event counter read when it is idle. For decoded or high-speed counting use a **synchronous counter** (all flip-flops on one clock, Q10.24), and register any decoded output.

* **2. Step-by-Step Calculation:**
1. Stage delay t_CQ = 8 ns; Q0 toggles 8 ns after the clock's falling edge.
2. Wrap 111 → 000: Q0 falls (→ 110 = 6), 8 ns later Q1 falls (→ 100 = 4), 8 ns later Q2 falls (→ 000 = 0).
3. False-code window: (N − 1) × t_CQ = 2 × 8 = **16 ns** for 3 bits (simulated).
4. 16-bit ripple counter: 15 × 8 = 120 ns of settling: readable only well after the last clock.
5. Max clock of a ripple counter is still set by the first stage alone (it divides), not by the total ripple delay.

* **3. Tricky Points Top Companies Ask:**
- **Reading a ripple counter from a CPU:** latch or read twice and compare, or stop the clock first.
- **Ripple counters use less power** (each stage runs at half the previous frequency); common in low-power timers and prescalers.
- **Clock domains:** each stage is effectively a new clock domain; timing tools treat ripple outputs as generated clocks.
- **Asynchronous reset** of a ripple counter clears all stages at once, but releasing it near a clock edge can still glitch.
- **The same ripple happens in a synchronous counter's adder carry chain,** but it is hidden by the clocked register.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Ripple counters count fine but lie while they ripple.**" Decode only synchronous counters.

* **5. Circuit Diagram:** ![KiCad schematic for Question 21](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_21.svg)
KiCad source: `schematics/kicad/q10_21.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 3-bit ripple counter outputs and the decoded count around the 7 → 0 wrap](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_21.png)

**Key points (from the simulation):**

- Q0, Q1, Q2 each change 8 ns after the previous stage.
- The 7 → 0 wrap reads **7 → 6 → 4 → 0**.
- The false codes last **16 ns**.

## Question 22: A daisy chain of shift registers is clocked over a 20 cm, 60 Ω trace by a strong 5 Ω driver, and data shifts by two positions now and then. Why?

* **Source & Skill Tag:** [1] §10.5.3 Shift registers; §10.8.2 Switching problems (clock ringing) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
At 1.2 ns of propagation delay with 0.5 ns edges, the trace is a transmission line. A 5 Ω source into 60 Ω launches nearly the full step, the open (high-impedance) receiver doubles it, and the source reflection (ρ = −0.85) sends it back inverted. The receiver rings: **6.8 V** overshoot (clamped in a real part), then a ring-back to **0.21 V**, below V_IL, and up again. The flip-flop sees **two clock edges per real edge**: a toggle flip-flop at the end made **8 toggles for 2 clock edges**, so a shift register shifts twice. A **series termination** resistor near the driver (50 Ω, so 5 + 50 Ω ≈ Z₀) absorbs the reflection: one clean edge, **2 toggles**. Clock lines are where ringing hurts most, because every threshold crossing counts.

* **2. Step-by-Step Calculation:**
1. Launch step: 3.3 × 60/(60 + 5) = 3.05 V; at the open far end it doubles: **6.1 V** (simulated peak 6.8 V including LC overshoot).
2. Source reflection coefficient ρ_s = (5 − 60)/(5 + 60) = **−0.85**.
3. Next arrival: 6.1 V + 2 × (−0.85) × 3.05 ≈ 0.9 V → below V_IL (1.0 V): simulated **0.21 V**.
4. Ring period = 4 × t_d = 4 × 1.2 = 4.8 ns; the dip lasts about 2 ns, longer than the flip-flop's minimum clock pulse.
5. Series termination: R_s = Z₀ − R_drv = 60 − 5 ≈ 55 Ω (50 Ω used): ρ_s ≈ 0 → a single clean edge.

* **3. Tricky Points Top Companies Ask:**
- **When is a trace a transmission line?** When the edge time is < 2–3 × the round-trip delay; here 0.5 ns vs 2.4 ns → yes.
- **Series termination suits point-to-point clocks;** for daisy chains (several loads along the line) the mid-line loads see a half-amplitude step until the reflection returns, so route a star or use buffers.
- **Fast logic families** (LVC, AUC) have sub-ns edges even at 1 MHz clock rates; ringing depends on edge speed, not frequency.
- **Schmitt clock inputs** help with slow edges but not with ringing that crosses both thresholds.
- **Scope probe:** a long ground lead adds its own ringing; use a spring ground to measure clock overshoot honestly.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Every threshold crossing of a clock is a clock edge.**" Terminate clock lines in series at the source.

* **5. Circuit Diagram:** ![KiCad schematic for Question 22](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_22.svg)
KiCad source: `schematics/kicad/q10_22.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: clock at the receiver with and without series termination and the flip-flop toggles](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_22.png)

**Key points (from the simulation):**

- Unterminated: **6.8 V** overshoot, ring-back to **0.21 V** (below V_IL).
- The toggle flip-flop makes **8 toggles** for 2 clock edges without termination.
- With 5 + 50 Ω series termination: **2 toggles**, one per edge.

## Question 23: A 4-digit LED display is multiplexed at 1 kHz. Why does each segment need about four times the current of a static display, and what does that do to the digit driver?

* **Source & Skill Tag:** [1] §10.6.2 Multiplexed LED digital display | Power Electronics & BMS
* **1. Direct Answer:**
Each digit is lit only a quarter of the time, and the eye averages the light. To look as bright as a static display at about 9 mA, each segment must carry about 4 × 9 mA while it is on. With a 68 Ω segment resistor from 5 V the simulation shows **39.2 mA peaks**, averaging **9.42 mA** (duty 24 %), matching a static drive through 330 Ω (**9.17 mA**). The consequence is in the digit switch: it carries the sum of all lit segments, **8 × 39 = 314 mA** for "8." on one digit. That is far beyond any GPIO, so it needs a MOSFET/transistor (or a driver IC) with low R_on so it doesn't drop significant voltage. LED pulse-current ratings and segment-driver current also limit how many digits can be multiplexed.

* **2. Step-by-Step Calculation:**
1. Peak segment current: (5 − 1.9 − R_on·I)/(68 + 8 + 2 + 1) ≈ 3.1/79 Ω ≈ **39 mA** (simulated 39.2 mA).
2. Average: 39.2 mA × (240 µs/1000 µs) ≈ **9.4 mA** (simulated 9.42 mA).
3. Static equivalent: (5 − 1.9)/(330 + 8) ≈ **9.2 mA** (simulated 9.17 mA).
4. Digit switch current, 8 segments: 8 × 39.2 = **314 mA**; with a 0.5 Ω MOSFET the drop is 0.16 V (acceptable), with a GPIO's 30 Ω it is impossible.
5. Power in the segment resistors per digit: 8 × (39 mA)² × 68 Ω × ¼ ≈ **21 mW** average.

* **3. Tricky Points Top Companies Ask:**
- **Scan rate:** above about 100 Hz per digit (frame > 100 Hz) avoids flicker; much faster scanning adds switching losses and ghosting.
- **Ghosting:** turn off the old digit before changing segments (blanking interval) or faint "ghost" segments appear.
- **LED efficiency vs current:** perceived brightness is not exactly linear in current; multiplexed displays may need slightly more average current.
- **Pin count saved:** 4 digits × 8 segments = 32 lines static, but 8 + 4 = 12 multiplexed.
- **EMI:** fast edges on 300 mA digit switches radiate; add gate resistors or slew control.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**N digits multiplexed → N× peak current, and the digit switch carries every segment.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 23](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_23.svg)
KiCad source: `schematics/kicad/q10_23.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: segment current of two multiplexed digits vs static drive](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_23.png)

**Key points (from the simulation):**

- Multiplexed segment: **39.2 mA** peak for 250 µs of every 1 ms.
- Average **9.4 mA**, the same as **9.2 mA** static through 330 Ω.
- A fully lit digit means **314 mA** through its digit switch.

## Question 24: What limits the maximum clock frequency of a synchronous counter? A 2-bit counter has t_CQ = 10 ns, an XOR in the next-state logic of 15 ns and t_setup = 5 ns. Show it at 25 MHz and at 40 MHz.

* **Source & Skill Tag:** [1] §10.6.1 Modulo-n counter: a timing example; §10.5.2 Counters | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
In synchronous logic, every flip-flop's D input must settle before the next clock edge. The critical path is clock → Q (10 ns) → next-state logic (XOR, 15 ns) → setup (5 ns): **30 ns minimum period, 33 MHz maximum**. At **25 MHz** (40 ns) the counter counts correctly **2, 3, 0, 1, 2, 3, 0, 1**. At **40 MHz** (25 ns), Q1's D input (Q1 ⊕ Q0) arrives 5 ns after the setup deadline. The flip-flop keeps the old value, Q1 never toggles, and the "count" just alternates **1, 0, 0, 1, 0, 1 …**. Speeding up means a shorter critical path (faster logic, pipelining, one-hot or Gray encoding) or a faster family. Hold and skew must also be checked (Q10.19).

* **2. Step-by-Step Calculation:**
1. T_min = t_CQ + t_logic + t_setup (+ t_skew) = 10 + 15 + 5 = **30 ns** → f_max = **33 MHz**.
2. 25 MHz: T = 40 ns → slack = 10 ns → counts correctly.
3. 40 MHz: T = 25 ns → slack = −5 ns → setup violated on FF1.
4. FF0's path (Q0 → inverter → D0) is short, so Q0 still toggles at 40 MHz; only the XOR path fails.
5. Margin practice: design for 20–30 % slack over worst-case datasheet delays (temperature, V_DD, process).

* **3. Tricky Points Top Companies Ask:**
- **Use worst-case (max) delays for setup and min delays for hold.** Typical values hide failures.
- **Clock skew and jitter subtract from the period:** T_min = t_CQ + t_logic + t_su + t_skew + t_jitter.
- **The failure looks like wrong counting,** not a crash: the classic symptom of a timing violation.
- **Static timing analysis** in FPGA/ASIC tools does exactly this calculation for every path.
- **Asynchronous loads/clears on counters (74HC161-style)** create their own glitch paths; prefer synchronous loads.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Period ≥ clock-to-Q + logic + setup.**" The slowest flip-flop-to-flip-flop path sets the clock.

* **5. Circuit Diagram:** ![KiCad schematic for Question 24](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_24.svg)
KiCad source: `schematics/kicad/q10_24.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 2-bit synchronous counter at 25 MHz and at 40 MHz](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_24.png)

**Key points (from the simulation):**

- 25 MHz: the count runs **2, 3, 0, 1, 2, 3, 0, 1, 2**.
- 40 MHz: Q1 never toggles; the count is **1, 0, 0, 1, 0, 1, …**.
- Limit: 10 + 15 + 5 = **30 ns**.

## Question 25: An SPI flash reads correctly at 1 MHz but returns shifted data at 20 MHz. The slave sits behind a digital isolator on a short cable. What is the timing problem?

* **Source & Skill Tag:** [1] §10.5.3 Shift registers (serial data); §10.6.1 Modulo-n counter: a timing example | Lab Debugging & Bring-Up
* **1. Direct Answer:**
In SPI mode 0 the slave shifts out its next bit on the SCK **falling** edge and the master samples on the next **rising** edge, half a clock period later. The data must make a round trip within T/2: SCK through the isolator to the slave, the slave's clock-to-output, MISO back through the isolator, and the cable RC. Here that is about **40 ns + 6 ns**. At 1 MHz (T/2 = 500 ns) the master reads **0xA5** correctly. At 20 MHz (T/2 = 25 ns) each bit arrives after the master has already sampled, so it reads the previous bit: **0xD2** (0xA5 shifted right by one with the MSB repeated). Fixes: lower SCK, sample late (MCU "delayed sampling" or mode with sampling on the next edge), use an isolator or SPI controller with a clock-return or loopback for timing compensation, or shorten the delay.

* **2. Step-by-Step Calculation:**
1. Round-trip delay: t_iso(SCK) + t_CO + t_iso(MISO) + R·C ≈ 40 ns (slave + isolators) + 100 Ω × 60 pF (6 ns) = **≈ 46 ns**.
2. Available time: T/2 = 500 ns at 1 MHz (OK), 25 ns at 20 MHz (too short by about 21 ns).
3. Maximum SCK: T/2 ≥ 46 ns → f ≤ 1/(2 × 46 ns) ≈ **10.8 MHz** (minus master setup time).
4. Read value at 20 MHz: each sample sees the previous bit → 1 1 0 1 0 0 1 0 = **0xD2** (simulated).
5. With delayed sampling (sample at the next falling edge, T = 50 ns budget): works up to about 20 MHz.

* **3. Tricky Points Top Companies Ask:**
- **Writes work, reads fail:** MOSI timing is one-way (master launches and slave samples together), MISO is a round trip. Classic symptom.
- **Isolator delays are 10–30 ns each way,** plus channel-to-channel skew; budget both directions.
- **The shifted-by-one pattern** (0xA5 → 0xD2) is diagnostic: data is late by exactly one sample.
- **Cable capacitance and series resistors** slow MISO edges; check with the scope at the master pin, not at the slave.
- **QSPI/SDR flashes** document "read data delay" or "sample delay" settings for exactly this reason.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**SPI MISO must make a round trip in half a clock.**" Shifted-by-one data means it didn't.

* **5. Circuit Diagram:** ![KiCad schematic for Question 25](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_25.svg)
KiCad source: `schematics/kicad/q10_25.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: MISO at the master and the sampling points at 20 MHz](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_25.png)

**Key points (from the simulation):**

- Sent byte **0xA5**; read **0xA5** at 1 MHz.
- At 20 MHz every sample lands before the new bit arrives: read **0xD2**.
- Round trip ≈ 40 ns slave and isolators + 6 ns cable RC > 25 ns half-period.

## Topic reference — T10.5: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §10.5.1 | Latches and registers | 740–741 | background |
| §10.5.2 | Counters | 741–744 | Q10.21, Q10.24 |
| §10.5.3 | Shift registers | 744–745 | Q10.22, Q10.25 |
| §10.5.4 | Programmable logic devices | 745–746 | background |
| §10.5.5 | Miscellaneous sequential functions | 746–748 | background |
| §10.6.1 | Modulo-n counter: a timing example | 748–751 | Q10.24, Q10.25 |
| §10.6.2 | Multiplexed LED digital display | 751–752 | Q10.23 |
| §10.6.3 | An n-pulse generator | 752–753 | background |
| §10.8.2 | Switching problems | 756–758 | Q10.22 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T10.6 Micropower CMOS Design

## Question 26: Where does a CMOS gate's power go? Check P = C·V²·f for an output driving 15 pF at 1, 10 and 20 MHz from 3.3 V, and at 10 MHz from 1.8 V.

* **Source & Skill Tag:** [1] §10.7 Micropower digital design; §10.7.1 Keeping CMOS low power | Power Electronics & BMS
* **1. Direct Answer:**
A CMOS output draws supply current only when it switches. Each rising edge takes the charge C·V from the supply, and the energy C·V² per cycle is dissipated half in the PMOS (charging) and half in the NMOS (discharging). So P = C·V²·f, linear in frequency and quadratic in voltage. The transistor-level simulation into 15 pF gives **0.202 / 2.02 / 4.04 mW** at 1 / 10 / 20 MHz (3.3 V), exactly proportional to f. C·V²·f alone predicts 0.163 / 1.63 / 3.27 mW; the extra ~24 % is crowbar current and the inverter's own capacitance. At 1.8 V and 10 MHz it drops to **0.606 mW**, 3.3× less, because (3.3/1.8)² = 3.4. That is why low-power designs lower V_DD first, then reduce switching activity (clock gating, lower f, smaller C).

* **2. Step-by-Step Calculation:**
1. C·V²·f at 3.3 V, 10 MHz: 15 pF × 10.89 × 10 MHz = **1.63 mW** (simulated 2.02 mW).
2. Ratio 20 MHz / 10 MHz: 4.04/2.02 = **2.0**, linear in f.
3. Ratio 3.3 V / 1.8 V at 10 MHz: 2.02/0.606 = **3.3** (theory (3.3/1.8)² = 3.36).
4. Average supply current at 3.3 V, 10 MHz: P/V = 2.02/3.3 = **0.61 mA** (= C·V·f + crowbar).
5. A 32-bit bus toggling at 50 MHz with 10 pF per line at 3.3 V and activity α = 0.5: 32 × 0.5 × 10 p × 10.9 × 50 M ≈ **87 mW**.

* **3. Tricky Points Top Companies Ask:**
- **The energy per transition does not depend on R_on:** a weaker driver is slower but burns the same ½C·V² in its transistor.
- **Activity factor α:** a clock toggles every cycle (α = 1); data lines average about 0.1–0.5. Clocks often dominate.
- **Static power** (leakage, pull-up resistors, mid-rail inputs) dominates in sleep; dynamic power dominates when running.
- **Voltage scaling also slows logic:** DVFS lowers V and f together for roughly cubic power savings.
- **I/O pins with long traces** (10–30 pF each) can dominate an MCU's dynamic power. Slow or disable unused outputs.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**P = C V² f: halve V, quarter the power.**" Lower the voltage first, then the toggling.

* **5. Circuit Diagram:** ![KiCad schematic for Question 26](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_26.svg)
KiCad source: `schematics/kicad/q10_26.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: supply current pulses and average power against C·V²·f](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_26.png)

**Key points (from the simulation):**

- Each rising output edge draws a charge pulse from V_DD; falling edges draw almost nothing.
- Simulated power: **0.202 / 2.02 / 4.04 mW** (1 / 10 / 20 MHz, 3.3 V); **0.606 mW** at 1.8 V, 10 MHz.
- C·V²·f predicts 0.163 / 1.63 / 3.27 / 0.486 mW.

## Question 27: Why do slow input edges waste power in CMOS? Measure the energy per cycle of an inverter (1 pF load) driven with 1 ns, 10 ns, 100 ns and 1 µs edges.

* **Source & Skill Tag:** [1] §10.7.1 Keeping CMOS low power (slow inputs); §10.8.3 Congenital weaknesses of TTL and CMOS | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
While the input passes through the region between V_th(N) and V_DD − |V_th(P)|, both transistors conduct and a crowbar current flows from V_DD to ground. The current against input voltage has the same shape for any edge speed, peaking at about **4–6 mA** near mid-rail. The energy is that current integrated over **time**, so a slow edge sits in the crowbar region longer. Per full input cycle (rise + fall) the simulation gives **38.6 pJ** with 1 ns edges, **90 pJ** with 10 ns, **688 pJ** with 100 ns and **6700 pJ** with 1 µs edges. The useful C·V² for the 1 pF load is only **10.9 pJ**. Fixes: keep edges fast (< 10–50 ns, datasheets give a maximum input rise time), use Schmitt-trigger inputs for slow signals, and never let analog or RC-filtered signals drive plain CMOS inputs.

* **2. Step-by-Step Calculation:**
1. Crowbar region: V_th = 0.8 V to V_DD − 0.8 = 2.5 V: about 1.7 V of the 3.3 V swing.
2. Time spent in it per edge: (1.7/3.3)·t_r ≈ 0.5·t_r.
3. Average crowbar current in the region ≈ 3 mA → energy per edge ≈ 3.3 V × 3 mA × 0.5·t_r ≈ 5·t_r pJ/ns.
4. For t_r = 1 µs: ≈ 5000 pJ per edge; simulated **6700 pJ** per cycle (two edges, lower average current).
5. Ratio 1 µs to 1 ns edges: 6700/38.6 ≈ **170×** the energy for the same logic function.

* **3. Tricky Points Top Companies Ask:**
- **Datasheet "Δt/ΔV" limits** (e.g. 74HC: 500 ns/V at 4.5 V) exist for this reason and for oscillation risk (Q10.35).
- **RC delays, crystal oscillator buffers and analog comparators** often produce slow edges: buffer them with Schmitt inputs.
- **The 1 ns case includes gate-charge and Miller current,** which is why its energy is above C·V² even with negligible crowbar.
- **In sleep mode,** an input stuck mid-rail is a slow edge that never ends (Q10.28).
- **Wide bus drivers** with slow inputs also add ground bounce from simultaneous crowbar currents.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Crowbar energy ∝ time spent near mid-rail.**" Fast edges or Schmitt inputs.

* **5. Circuit Diagram:** ![KiCad schematic for Question 27](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_27.svg)
KiCad source: `schematics/kicad/q10_27.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: crowbar current against input voltage and energy per cycle against edge time](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_27.png)

**Key points (from the simulation):**

- The crowbar current peaks at about 4–6 mA near 1.7 V for every edge speed.
- Energy per cycle: **38.6 / 90 / 688 / 6700 pJ** for 1 ns / 10 ns / 100 ns / 1 µs edges.
- The load itself needs only C·V² = **10.9 pJ**.

## Question 28: A battery device sleeps at 2 mA instead of 20 µA. A 5 V CMOS gate on the board is driven by a 3.3 V MCU output, and another of its inputs is unconnected. Explain both leaks.

* **Source & Skill Tag:** [1] §10.7.1 Keeping CMOS low power (input levels, floating inputs) | Power Electronics & BMS
* **1. Direct Answer:**
A CMOS input draws static current only at 0 V or V_DD. Anywhere in between, both transistors are partly on. A 3.3 V "HIGH" on a 5 V gate leaves the PMOS with V_GS = −1.7 V, above its threshold, so the gate draws **1.95 mA** continuously (simulated, one gate). An unconnected input drifts towards mid-rail, where the current peaks at **7.0 mA**. At 0 V or 5 V it is only nanoamps of leakage. A 220 mAh coin cell lasts about **113 hours** at 1.95 mA instead of years. Fixes: tie every unused input to a rail; level-shift 3.3 V signals into 5 V CMOS (or use an HCT/AHCT/LVC part with TTL-level, tolerant inputs); and in sleep drive GPIOs to a defined level rather than high-Z.

* **2. Step-by-Step Calculation:**
1. PMOS overdrive with V_in = 3.3 V on V_DD = 5 V: V_SG = 1.7 V > |V_th| = 0.8 V → the PMOS conducts.
2. Simulated static current at 3.3 V input: **1.95 mA**; at 2.5 V (floating near mid-rail): **6.96 mA**.
3. Battery life: 220 mAh / 1.95 mA ≈ **113 h** (under 5 days).
4. Target sleep budget 20 µA → this one gate is 100× over budget.
5. An HCT input (switching threshold about 1.4 V) at 3.3 V still draws a datasheet ΔI_CC of about 0.5 mA per input. Only "tolerant" or level-shifted inputs are clean.

* **3. Tricky Points Top Companies Ask:**
- **Measure sleep current with every GPIO state documented:** each floating or mismatched pin can cost milliamps.
- **ΔI_CC (per-input supply current at TTL levels)** is the datasheet parameter for this effect.
- **Internal pull-ups and pull-downs of MCUs** (30–50 kΩ) fix floating inputs at about 100 µA if pulled the "wrong" way.
- **Power-domain crossings:** a powered MCU driving a sleeping peripheral's input can back-power it (Q10.29).
- **Use a µA-range meter with low burden voltage** (or a shunt + amplifier) to see sleep currents; a DMM on mA range hides them.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**CMOS inputs sleep only at the rails.**" No floating, no 3.3 V into 5 V CMOS.

* **5. Circuit Diagram:** ![KiCad schematic for Question 28](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_28.svg)
KiCad source: `schematics/kicad/q10_28.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: static supply current of a 5 V CMOS input against input voltage, log scale](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_28.png)

**Key points (from the simulation):**

- Input at 0 V or 5 V: leakage only (below 10 µA here; nA in real parts).
- Driven by 3.3 V logic: **1.95 mA** static.
- Floating near mid-rail: up to **7.0 mA**.

## Question 29: An MCU's UART TX line connects to a module that is powered off to save energy. The module's power rail measures 2.7 V even though its regulator is off, and sometimes it won't restart properly. What's happening?

* **Source & Skill Tag:** [1] §10.7.1 Keeping CMOS low power; §10.8.3 Congenital weaknesses of TTL and CMOS (input protection diodes) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Every CMOS input has protection diodes to its own V_DD and GND. When the module is unpowered, its V_DD is roughly 0 V, and the idle-HIGH TX line (3.3 V) forward-biases the upper diode. The MCU then powers the module through its input pin. In the simulation an inrush of **90 mA** charges the module's 10 µF rail capacitor, which settles at **2.68 V** with **0.8 mA** continuously supplying the module's load. The module sits half-powered: its regulator may not start cleanly, its POR may not trigger (Q10.20), and the pin current can exceed absolute-maximum ratings or trigger latch-up (Q10.34). A **1 kΩ series resistor** lowers the rail to **1.87 V** but doesn't stop it. Real fixes: drive TX LOW (or high-Z with a pull-down) before cutting power, use parts with **I_off / power-off-protected** inputs (74LVC1G125-type, "partial power-down"), or isolate with a buffer powered from the module's rail.

* **2. Step-by-Step Calculation:**
1. Diode path: 3.3 V − V_f (0.6 V) − I·R → rail ≈ 2.7 V with a light load (simulated **2.68 V**).
2. Load current at 2.68 V through 3.3 kΩ: **0.81 mA**, supplied by the MCU pin (simulated 0.8 mA).
3. Inrush peak: (3.3 − 0.6)/(25 Ω + 5 Ω) ≈ **90 mA** (simulated): far above a GPIO's rating.
4. With 1 kΩ series: steady state 1.87 V (0.80 mA), inrush limited to about 2.7 mA.
5. A typical absolute-maximum input clamp current is ±20 mA, so the direct connection violates it for the first millisecond.

* **3. Tricky Points Top Companies Ask:**
- **Symptoms:** LEDs glowing faintly on an "off" board, rails that never fall to 0 V, devices that fail to reset after power cycling.
- **I_off specification:** "partial power-down" parts guarantee no current path when V_CC = 0.
- **I²C pull-ups to an unpowered rail** pull the bus LOW and back-power the same way.
- **Sequencing:** power the I/O-driving side last, or gate signals with load switches.
- **Debug:** measure the "off" rail; break the signals one by one to find the feeding pin.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A HIGH into an unpowered chip powers the chip.**" Drive LOW or use I_off parts before switching rails off.

* **5. Circuit Diagram:** ![KiCad schematic for Question 29](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_29.svg)
KiCad source: `schematics/kicad/q10_29.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: unpowered rail voltage and clamp-diode current when TX idles HIGH](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_29.png)

**Key points (from the simulation):**

- With TX driving the pin directly, the "off" rail rises to **2.68 V** within about 1 ms.
- Inrush through the clamp diode peaks at **90 mA**, then about **0.8 mA** flows continuously.
- With 1 kΩ in series the rail still reaches **1.87 V**.

## Question 30: Many MCUs offer a "low drive / slow slew" GPIO setting. Compare a 10 MHz output into 20 pF with fast (15 Ω) and slow (150 Ω) drive: what changes in the time domain and in the spectrum?

* **Source & Skill Tag:** [1] §10.7.1 Keeping CMOS low power (drive strength); §10.8.2 Switching problems | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The switching energy C·V²·f is the same either way. What changes is the edge rate. With 15 Ω the 20 pF load swings in **0.99 ns**; with 150 Ω in **9.79 ns**. A trapezoidal waveform's harmonic envelope falls at 20 dB/decade up to f = 1/(π·t_r), then at 40 dB/decade. Slowing the edge 10× moves that corner from about 320 MHz down to about 33 MHz. In the simulation the **110 MHz** harmonic drops from −14.7 to −27.9 dBV (13 dB) and the **310 MHz** harmonic from −25.7 to −42.2 dBV (**16.5 dB**). Less high-frequency content means less radiated EMI, less crosstalk, less ground bounce and less ringing. Use the slowest edge the timing allows: at 10 MHz a 10 ns edge still leaves 40 ns flat tops.

* **2. Step-by-Step Calculation:**
1. 10–90 % rise time: 2.2·R·C = 2.2 × 15 × 20 p = 0.66 ns + device edge → **0.99 ns** simulated; 2.2 × 150 × 20 p = **6.6 ns** (simulated 9.79 ns including the slower FET).
2. Spectral corner: f_c = 1/(π·t_r) → 320 MHz (fast) vs 33 MHz (slow).
3. Odd harmonics of 10 MHz: 110 MHz, −14.7 vs −27.9 dBV → **13.2 dB** lower.
4. 310 MHz: −25.7 vs −42.2 dBV → **16.5 dB** lower.
5. Timing cost: the output delay grows by about half the extra rise time (≈ 4 ns), which is fine for slow buses, not for 100 MHz SPI.

* **3. Tricky Points Top Companies Ask:**
- **EMI is set by edges, not clock frequency:** a 1 MHz clock with 0.5 ns edges radiates at hundreds of MHz.
- **Series resistors (22–100 Ω)** at the driver do the same as slow-slew modes and also damp ringing.
- **Ground bounce scales with di/dt:** slower edges directly reduce simultaneous switching noise (Q10.31).
- **Don't slow clocks into receivers without hysteresis:** slow edges plus noise cause multiple clocking (Q10.35).
- **Measure EMI with a near-field probe** on a spectrum analyzer; the drive-strength setting is a quick experiment.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Spectrum corner at 1/(π t_r): slow the edge, push the corner down.**" Use the slowest edge the timing allows.

* **5. Circuit Diagram:** ![KiCad schematic for Question 30](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_30.svg)
KiCad source: `schematics/kicad/q10_30.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: GPIO edges with fast and slow drive and their odd-harmonic spectrum](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_30.png)

**Key points (from the simulation):**

- Rise time **0.99 ns** (15 Ω) vs **9.79 ns** (150 Ω).
- Harmonic at 110 MHz: −14.7 vs −27.9 dBV; at 310 MHz: −25.7 vs −42.2 dBV.
- The slow edge is **16.5 dB** quieter at 310 MHz.

## Topic reference — T10.6: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §10.7 | Micropower digital design | 753–754 | Q10.26 |
| §10.7.1 | Keeping CMOS low power | 754–755 | Q10.26, Q10.27, Q10.28, Q10.29, Q10.30 |
| §10.8.2 | Switching problems | 756–758 | Q10.30 |
| §10.8.3 | Congenital weaknesses of TTL and CMOS | 758–763 | Q10.27, Q10.29 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T10.7 Logic Pathology: Ground Bounce, Ringing and Floating Inputs

## Question 31: Eight outputs of one logic package switch HIGH → LOW together into 30 pF each. A ninth output of the same package, sitting LOW, clocks a downstream counter falsely. How?

* **Source & Skill Tag:** [1] §10.8.2 Switching problems (ground bounce, simultaneous switching) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
All outputs in a package share the die's ground, connected to the board through bond wires and a pin with a few nH of inductance. When eight outputs discharge 30 pF loads at once, about 1 A flows through that inductance in a few ns, and V = L·di/dt lifts the chip's internal ground. A quiet output that is LOW is referenced to that internal ground, so it rises with it. The simulation shows **1.23 V** on the "LOW" output with one 5 nH ground bond, close to the 1.65 V threshold of the clock input it drives. Any extra noise makes it a false clock edge. With three ground bonds (1.7 nH) the spike is **0.83 V**. Fixes: fewer simultaneously switching outputs per package, more ground pins (low-inductance packages), slower edges or series resistors, and decoupling right at the pins.

* **2. Step-by-Step Calculation:**
1. Load current per output: C·dV/dt = 30 pF × 3.3 V/1 ns ≈ 0.1 A; eight outputs ≈ **0.8 A** in about 1 ns (limited by 15 Ω outputs).
2. Bounce estimate: V = L·di/dt = 5 nH × 0.8 A/2 ns ≈ **2 V** (simulated 1.23 V: R_on limits di/dt).
3. Three bonds: L/3 → simulated **0.83 V** (less than 3× smaller because the R_on limit then dominates).
4. Ringing period: L with eight 30 pF loads → 2π√(5 nH × 240 pF) ≈ 7 ns, as in the plot.
5. Margin to the receiver threshold: 1.65 − 1.23 = **0.42 V**, easily used up by supply noise.

* **3. Tricky Points Top Companies Ask:**
- **"Simultaneous switching outputs" (SSO) limits** appear in FPGA and logic datasheets: maximum outputs per bank per ground pin.
- **V_OLP / V_OLV** (quiet-output LOW peak and valley) are measured specs on logic datasheets.
- **Supply bounce (V_DD sag)** is the mirror image on LOW → HIGH transitions; quiet HIGH outputs dip.
- **Package choice:** flip-chip, QFN with exposed pad and many ground balls have far less inductance than old DIPs.
- **Don't route clocks from a busy bank:** put clocks and asynchronous signals on quiet pins or a separate package.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Shared ground pin + simultaneous edges = moving ground: 1 nH × 1 A/ns = 1 V.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 31](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_31.svg)
KiCad source: `schematics/kicad/q10_31.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: switching output and the quiet LOW output with one vs three ground bonds](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_31.png)

**Key points (from the simulation):**

- The switching outputs ring below ground because of the shared ground inductance.
- The quiet LOW output spikes to **1.23 V** with one ground bond.
- With three ground bonds: **0.83 V**.

## Question 32: A 10 Ω CMOS driver sends a fast edge down an unterminated 15 cm, 50 Ω trace to a CMOS input. The scope shows 4 V and −0.7 V. Is that dangerous, and what is the fix?

* **Source & Skill Tag:** [1] §10.8.2 Switching problems (ringing, overshoot); §12.10.2 Far-end termination | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
With a 1 ns trace delay and sub-ns edges the trace is a transmission line. The near-open far end doubles the edge and the low-impedance source reflects it back inverted, so the receiver would overshoot to about 6 V and undershoot below ground. The input's **protection diodes clamp** it at **4.00 V** (V_DD + one diode) and **−0.70 V**, but only by conducting about **33 mA** into the rails on every edge. That current is the danger: it can exceed the pin's ±20 mA clamp rating, inject charge into the substrate (latch-up risk, Q10.34), and disturb neighbouring circuits through the supply. The signal still logically "works", which is why it goes unnoticed. A **series termination** of 39 Ω (10 + 39 ≈ 50 Ω) at the driver matches the line: maximum **3.46 V**, minimum **−0.16 V**, no clamp current.

* **2. Step-by-Step Calculation:**
1. Launch amplitude: 3.3 × 50/(50 + 10) = 2.75 V; doubled at the open end: **5.5 V** without clamps.
2. Source reflection ρ_s = (10 − 50)/(10 + 50) = −0.67 → ringing.
3. Clamp: V_DD + V_f = 3.3 + 0.6 = 3.9 V + I·R_on → **4.00 V** (simulated).
4. Clamp current ≈ (5.5 − 4.0)/(Z₀ ≈ 50 Ω) ≈ 30 mA (simulated **32.8 mA** upper, **33 mA** lower).
5. Series termination: R_s = Z₀ − R_drv = 40 Ω (39 Ω E24) → max 3.46 V (small residual from component tolerance).

* **3. Tricky Points Top Companies Ask:**
- **Rule for needing termination:** trace delay > t_r/6 (some use t_r/4); for a 0.5 ns edge that is about 1.3 cm.
- **Series termination suits point-to-point;** parallel (far-end) termination suits buses with loads along the line but costs DC current.
- **Undershoot below ground is worse than overshoot** in many CMOS processes (substrate injection).
- **Scope measurement:** 10× passive probes with long ground leads add ringing; measure with a spring ground or active probe.
- **IBIS models + an SI simulator** predict this before layout; many failures are found only at hot/fast corners.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Clamped overshoot = current into the rails.**" Match the source: R_s = Z₀ − R_out.

* **5. Circuit Diagram:** ![KiCad schematic for Question 32](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_32.svg)
KiCad source: `schematics/kicad/q10_32.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: receiver voltage and clamp currents with and without series termination](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_32.png)

**Key points (from the simulation):**

- Unterminated: clamped at **4.00 V** and **−0.70 V**.
- Clamp current about **33 mA** into V_DD and out of GND.
- Series-terminated (10 + 39 Ω): **3.46 V** maximum, **−0.16 V** minimum, no clamping.

## Question 33: The status LED on a prototype flickers when you move your hand near it, and the board's current is higher than expected. The LED is driven by a spare gate whose input was left unconnected. Explain.

* **Source & Skill Tag:** [1] §10.8.1 dc problems (floating inputs); §10.8.3 Congenital weaknesses of TTL and CMOS | Lab Debugging & Bring-Up
* **1. Direct Answer:**
An unconnected CMOS input is a few picofarads with gigohms of leakage: an antenna. Its DC level is set by random leakage (here near mid-rail), and any stray coupling moves it. In the simulation just **0.06 pF** of coupling to mains wiring (230 V, 50 Hz) swings the input between **−0.36 V and 3.25 V**. The gate's output toggles with the 50 Hz hum (**3 edges in 38 ms**), and each slow passage through mid-rail draws a **5.9 mA** crowbar spike, raising the average supply current to **about 1 mA** for one idle gate. A hand nearby changes the coupling, so the LED flickers. Fix: tie every unused input to V_DD or GND (directly or through a resistor), including spare gates in multi-gate packages and unused MCU pins (set as outputs or with pulls).

* **2. Step-by-Step Calculation:**
1. Capacitive divider: 325 V peak × 0.06 pF/(0.06 + 5 pF) ≈ **3.9 V** peak swing at the input (simulated −0.36 … 3.25 V around about 1.65 V).
2. Leakage time constant: 10 GΩ ∥ 10 GΩ × 5 pF = 25 ms, comparable to the 20 ms mains period, so the input "floats".
3. Threshold crossings: about 2 per 20 ms cycle → **3 edges** in the 2–40 ms window.
4. Crowbar peak per crossing: **5.9 mA** (same as the transfer curve, Q10.1); average **≈ 1 mA**.
5. A 10 kΩ tie to ground: the hum current (2π·50·0.06 pF·230 V ≈ 4 nA) gives 40 µV, harmless.

* **3. Tricky Points Top Companies Ask:**
- **Spare gates in 74xx packages** are the classic culprit: their inputs must be tied even though the outputs are unused.
- **Symptoms:** behaviour that changes with a hand, a scope probe or humidity; extra supply current; random resets.
- **Attaching a scope probe "fixes" the problem** (its 10 MΩ defines the level), which is diagnostic.
- **MCU pins at reset are inputs:** add pull resistors where the default level matters before firmware runs.
- **TTL floating inputs read HIGH** (Q10.7) but are still noise-sensitive; CMOS ones are undefined.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**No input left behind: every CMOS input goes somewhere.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 33](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_33.svg)
KiCad source: `schematics/kicad/q10_33.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: floating input swung by 50 Hz coupling, gate output and supply current](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_33.png)

**Key points (from the simulation):**

- The floating input swings **−0.36 … 3.25 V** at 50 Hz from 0.06 pF of coupling.
- The gate output toggles with the hum (**3 edges** in 38 ms).
- **5.9 mA** crowbar spikes at each crossing; about **1 mA** average.

## Question 34: After an ESD event (or a signal applied before power), a CMOS chip draws over 1 A and gets hot, and only a power cycle recovers it. What is latch-up?

* **Source & Skill Tag:** [1] §10.8.3 Congenital weaknesses of TTL and CMOS (SCR latch-up) | Power Electronics & BMS
* **1. Direct Answer:**
The p+ and n+ diffusions, the n-well and the p-substrate of every CMOS chip form a parasitic **PNP–NPN pair: a thyristor (SCR)** between V_DD and GND. Normally both transistors are off. If current is injected into the substrate or well (an input driven beyond the rails, an ESD pulse, supply sequencing), one transistor turns on, its collector current turns on the other, and the loop gain β_P·β_N > 1 makes it **self-sustaining**. In the simulation a **30 mA, 10 µs** injection switches the supply current from **10 mA** to **1.72 A** (limited only by the 1 Ω supply resistance), and V_DD collapses to **1.58 V**. It **stays** latched after the trigger is gone, until the supply is removed, after which the chip draws 10 mA again. Unchecked, the current destroys bond wires or metal. Prevention: keep inputs within the rails (series resistors, clamps), correct power sequencing, current-limited supplies, and latch-up-tested parts (JESD78).

* **2. Step-by-Step Calculation:**
1. Trigger: injected current through R_sub (500 Ω) raises the NPN base by 30 mA × 500 Ω = 15 V-equivalent drive → the NPN saturates.
2. NPN collector current pulls the n-well down through R_nw (1 kΩ) → the PNP turns on → it feeds the NPN base: positive feedback.
3. Holding: once latched, V_DD − V_SCR(on) ≈ 3.3 − 1.6 V across the 1 Ω supply resistance → **1.72 A** (simulated), V_DD = **1.58 V**.
4. Power in the chip: 1.58 V × 1.72 A ≈ **2.7 W**, enough to burn a small package in seconds.
5. Recovery: only by reducing the current below the holding current, i.e. a power cycle (simulated back to **10 mA**).

* **3. Tricky Points Top Companies Ask:**
- **Common triggers:** signals applied before V_DD (Q10.29), inductive kick on outputs, cable ESD, hot-plugging.
- **Series resistors (100 Ω–1 kΩ)** on external inputs limit injection current below the latch-up threshold (often > 100 mA in modern parts, but not in all).
- **Current-limited supplies or polyfuses** let a latched part survive long enough for a power cycle.
- **Symptom:** a sudden supply-current jump and a hot chip, cured by power-off. Firmware watchdogs can't fix it.
- **Process mitigation:** guard rings, epitaxial substrates and SOI; the datasheet's "latch-up immune" claims refer to JESD78 test levels.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Every CMOS chip hides a thyristor; don't fire it.**" Keep pins inside the rails and limit injection current.

* **5. Circuit Diagram:** ![KiCad schematic for Question 34](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_34.svg)
KiCad source: `schematics/kicad/q10_34.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: supply current and chip V_DD before, during and after latch-up](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_34.png)

**Key points (from the simulation):**

- Normal supply current **10 mA**.
- After a 10 µs, 30 mA injection: **1.72 A** that persists; V_DD collapses to **1.58 V**.
- Power cycled at 2.0–2.5 ms: back to **10 mA**.

## Question 35: A clock derived from an RC network has a 2 µs rise time and 200 mV of 20 MHz noise on it. A counter clocked by it counts several times per edge. Why, and why does a Schmitt-trigger input fix it?

* **Source & Skill Tag:** [1] §10.8.2 Switching problems (slow edges, multiple clocking); §10.4.2 Clocked flip-flops | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A plain CMOS input has a single threshold and very high gain around it. On a 2 µs ramp the input crawls through the switching region at 1.65 V/µs, only **41 mV per noise half-period** (25 ns), while the noise is **200 mV p-p**. The input therefore crosses the threshold back and forth, and the output makes **5 edges** between 1.47 and 1.55 µs. Each one is a clock edge for the counter. A Schmitt-trigger input has two thresholds (here 1.3 V and 2.0 V, **0.7 V hysteresis**): once it switches, the input must move back by more than the hysteresis to switch again, which noise of 0.2 V p-p cannot do. Result: exactly **1** clean edge. Any slow or noisy signal that clocks or interrupts logic should go through a Schmitt input (74LVC1G14, MCU "Schmitt" pin mode).

* **2. Step-by-Step Calculation:**
1. Ramp slope: 3.3 V/2 µs = **1.65 V/µs** → 41 mV per 25 ns noise half-period.
2. Noise amplitude 100 mV (200 mV p-p) > 41 mV → multiple threshold crossings: simulated **5**.
3. Duration of the chatter window ≈ 2 × noise amplitude / slope = 0.2 V / 1.65 V/µs ≈ **120 ns** (simulated 1.465–1.549 µs, 84 ns).
4. Schmitt condition for one edge: hysteresis > noise p-p: 0.7 V > 0.2 V → **1** edge (simulated).
5. Without a Schmitt: required edge rate > noise p-p / (noise half-period) = 0.2 V/25 ns = 8 V/µs, i.e. t_r < 0.4 µs.

* **3. Tricky Points Top Companies Ask:**
- **Hysteresis costs delay and a little accuracy;** the switching point depends on direction, which is fine for clocks.
- **Even without external noise,** a slow edge can make a gate oscillate through its own ground bounce: the output edge shifts its own threshold.
- **Datasheet maximum input transition rate** (Δt/ΔV) is there to prevent this; violating it is a design error.
- **Comparators need hysteresis for the same reason** (Chapter 12): high gain + slow input + noise = chatter.
- **Debug signature:** counters that over-count, interrupts that fire in bursts, triggered only on certain boards or temperatures.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Slow edge + noise + one threshold = many edges; hysteresis > noise = one.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 35](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q10_35.svg)
KiCad source: `schematics/kicad/q10_35.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: slow noisy edge into a plain CMOS input and a Schmitt-trigger input](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q10_35.png)

**Key points (from the simulation):**

- Input: 2 µs ramp with 200 mV p-p, 20 MHz noise.
- Plain CMOS input: **5 output edges** between 1.47 and 1.55 µs.
- Schmitt input (0.7 V hysteresis): **1** clean edge.

## Topic reference — T10.7: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §10.8 | Logic pathology (introduction) | 755 | background |
| §10.8.1 | dc problems | 755–756 | Q10.33 |
| §10.8.2 | Switching problems | 756–758 | Q10.31, Q10.32, Q10.35 |
| §10.8.3 | Congenital weaknesses of TTL and CMOS | 758–763 | Q10.33, Q10.34 |
| §10.4.2 | Clocked flip-flops | 730–734 | Q10.35 |
| §12.10.2 | The right way – I: Far-end termination | 860–864 | Q10.32 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.
