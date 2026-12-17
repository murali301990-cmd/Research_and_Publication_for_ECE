# Bipolar Transistors — Q&A

## T2.1 First Transistor Model: Current Amplifier, β

## Question 1: An NPN with β = 100 has 20 µA of base current. What collector current flows, how does it depend on V_CE, and where does the "I_C = β·I_B" model stop working?

* **Source & Skill Tag:** [1] §2.1.1 First transistor model: current amplifier (rules 1–4, Figure 2.7) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
As long as the collector is more than a few tenths of a volt above the emitter, the collector behaves like a **current sink controlled by the base current**: `I_C ≈ β·I_B`. With 20 µA in the base the simulation gives **2.09 mA at V_CE = 5 V** (β = 104, slightly above the nominal 100 because of the Early effect). The curve is almost flat: from 2 V to 10 V the current only rises from 2.03 to 2.19 mA, so the collector looks like a current source with about 50 kΩ in parallel, not like a resistor. The model breaks down in **saturation**: below about 0.2 V the transistor can't pull the collector any lower, and the current is set by the external circuit (at V_CE = 0.1 V only 0.63 mA flows). It also fails at very low and very high currents, where β itself changes (Q2.3), and whenever a maximum rating is exceeded.

* **2. Step-by-Step Calculation:**
1. Active region: `I_C = β·I_B = 100 × 20 µA = 2.0 mA` (simulated 2.09 mA at 5 V).
2. Early effect: `I_C = β·I_B·(1 + V_CE/V_A)` with V_A = 100 V → at 5 V: 2.0 × 1.05 = 2.10 mA.
3. Output resistance: `r_o = V_A/I_C ≈ 100 V/2 mA = 50 kΩ`; check: (10 − 2 V)/(2.19 − 2.03 mA) ≈ 50 kΩ.
4. Five base currents (10…50 µA) give 1.04, 2.09, 3.13, 4.17 and 5.22 mA: equal steps, i.e. a linear current amplifier.
5. Saturation (V_CE = 0.1 V): 0.31…1.57 mA, far below β·I_B. The base-collector junction is now forward-biased.

* **3. Tricky Points Top Companies Ask:**
- **The base-collector diode is reverse-biased in normal operation:** the collector current is "transistor action", not forward diode conduction. That's why it hardly changes with V_CE.
- **β is a bad parameter:** it varies from part to part (often 50–250 for one part number), with I_C, V_CE and temperature. A good circuit works with any β above a stated minimum (Q2.5).
- **Saturation is defined by the circuit, not the transistor:** if the load can't pass β·I_B, the collector drops to about 0.05–0.2 V and β "seems" lower. Datasheets quote V_CE(sat) at a forced β of 10 or 20.
- **Power rating:** in the active region the transistor dissipates `I_C·V_CE` (here 2 mA × 5 V = 10 mW); a power transistor in the active region at amps needs a heatsink (Q2.7).
- **For a PNP, reverse every polarity:** the emitter is the most positive terminal and base current flows out of the base.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Collector = current source of β·I_B, as long as V_CE > 0.2 V.**" Below that it's a closed switch, and β no longer applies.

* **5. Circuit Diagram:** ![KiCad schematic for Question 1](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_1.svg)
KiCad source: `schematics/kicad/q2_1.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: NPN output characteristics I_C vs V_CE for I_B = 10 to 50 µA, and I_C vs I_B at 5 V](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_1.png)

**Key points (from the simulation):**

- I_B = 20 µA at V_CE = 5 V: **I_C = 2.09 mA** (β = 104).
- The curves are flat (≈ 50 kΩ output resistance): 2.03 mA at 2 V, 2.19 mA at 10 V.
- Below about 0.2 V the transistor is saturated and I_C falls far below β·I_B.

## Question 2: You have an unmarked small transistor and a DMM. How do you find out if it's NPN or PNP and which pin is which, and what readings do you expect?

* **Source & Skill Tag:** [1] §2.1.1 First transistor model (rule 2: the junctions behave like diodes; Figure 2.2, "an ohmmeter's view") | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Use the DMM's **diode-test** range (about 1 mA, open-circuit voltage around 3 V) and try all six lead combinations. A good BJT looks like **two diodes back to back sharing the base**. For an NPN, the red (+) lead on the base gives a diode drop to both other pins: the simulation reads **0.686 V to the emitter and 0.679 V to the collector**. All other combinations read **"OL"**, including collector to emitter in both directions. The pin that conducts to both others is the **base**; red on the base means **NPN**, black on the base means PNP. The emitter usually reads a few millivolts *higher* than the collector (the collector junction is larger), which tells you C from E. A reading of a few ohms between any two pins means a shorted (blown) transistor; OL on both B-E directions means an open junction.

* **2. Step-by-Step Calculation:**
1. Test current: `(3 V − 0.69 V)/2.4 kΩ ≈ 0.96 mA`.
2. Diode drop at about 1 mA: `V = V_T·ln(I/I_S)` → about 0.65–0.70 V for a small-signal silicon junction (simulated 0.686 V B-E).
3. B-C junction: larger area, so a larger saturation current → about 7 mV lower (simulated 0.679 V).
4. Reverse readings: the junction blocks, the meter shows its open-circuit voltage → "OL".
5. C-E: in either direction one of the two junctions is reverse-biased → "OL" (unless the part is damaged or leaky).

* **3. Tricky Points Top Companies Ask:**
- **In-circuit testing lies:** a 100 Ω resistor from base to emitter, or a diode across the transistor, changes the readings. Lift a leg or compare with a known-good board.
- **Darlingtons and "digital" transistors (with built-in resistors)** give confusing readings: about 1.2 V for a Darlington B-E, or a resistor reading instead of a diode.
- **Power transistors often have a built-in C-E diode** (Darlingtons, some audio parts): the C-E pair then conducts one way.
- **The hFE socket on cheap meters** tests at one tiny current and V_CE; treat it only as a rough sign of life.
- **Package pinouts are not standard:** TO-92 parts come as EBC (2N3904) or CBE (BC547); always check the datasheet, not the shape (Q2.4).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**The base talks to both, C and E talk to nobody.**" Red on the base conducting means NPN; the emitter reads a hair higher than the collector.

* **5. Circuit Diagram:** ![KiCad schematic for Question 2](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_2.svg)
KiCad source: `schematics/kicad/q2_2.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: DMM diode-test readings for all six pin pairs of an NPN](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_2.png)

**Key points (from the simulation):**

- B(+) to E(−): **0.686 V**; B(+) to C(−): **0.679 V**.
- E→B, C→B, C→E and E→C: all **OL** (the meter's 3 V open-circuit voltage).
- Only the base conducts to both other pins, with the red lead on it: an NPN.

## Question 3: A power NPN must switch a 3 A solenoid. The datasheet says "h_FE = 25 min at 3 A", but the typical curve shows about 80. How much base current do you design for, and why?

* **Source & Skill Tag:** [1] §2.1.1 First transistor model (β is not a "good" parameter; Figure 2.4, β versus I_C) | Power Electronics & BMS
* **1. Direct Answer:**
β is far from constant: it peaks at a moderate current and **collapses at high current** (high-level injection and emitter crowding), and it also falls at very low current. In the simulated power transistor, β peaks at **80 at 155 mA**, is 59 at 1 A and only **33 at 3 A**. A typical part would just need 90 mA at 3 A, but the datasheet minimum (25) needs 120 mA, and to keep V_CE(sat) low you saturate the transistor with a forced β of 10–15, i.e. **200–300 mA** of base drive. That's more than a microcontroller pin can deliver, so you add a driver stage (a small transistor, a Darlington pair with its higher V_CE(sat), Q2.51) or, more often today, use a logic-level MOSFET.

* **2. Step-by-Step Calculation:**
1. Typical part at 3 A: `I_B = 3 A/33 = 90 mA` (simulated value).
2. Worst-case part: `I_B = 3 A/25 = 120 mA` just to stay at the edge of saturation.
3. Hard saturation, forced β = 10: `I_B = 300 mA`; a base resistor from a 12 V drive: `R_B = (12 − 1.2 V)/0.3 A ≈ 36 Ω`, dissipating about 3.2 W.
4. Compare at 1 A: β = 59 typical, so 1 A only needs about 17 mA (with the same 25 min, design for 40–100 mA).
5. Low current: at 2 mA β is only 42, which matters when the same part is used as a small-signal amplifier.

* **3. Tricky Points Top Companies Ask:**
- **Always design with the minimum β at the actual I_C, V_CE and temperature:** datasheet "typical" curves are often +100 %/−50 % from production parts.
- **β also falls at low V_CE:** in saturation there's no β at all; datasheets give V_CE(sat) at I_C/I_B = 10.
- **Base drive costs power:** 300 mA from 12 V is 3.6 W wasted in the drive circuit, one reason power BJTs lost to MOSFETs in switching.
- **Temperature helps β but hurts everything else:** β rises about 0.5–1 %/°C, but V_BE falls 2 mV/°C and leakage doubles every 10 °C.
- **Second breakdown:** a power BJT in the active region at high voltage and current can fail even below its power rating. Check the safe operating area (SOA) graph.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Design with β_min at your current, then saturate with I_B = I_C/10.**" Power transistors have β of 20–50 at their rated current, not 100.

* **5. Circuit Diagram:** ![KiCad schematic for Question 3](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_3.svg)
KiCad source: `schematics/kicad/q2_3.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: current gain β versus collector current for a power NPN (SPICE model)](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_3.png)

**Key points (from the simulation):**

- β peaks at **80 at 155 mA**, falls to 59 at 1 A and **33 at 3 A**.
- At low current β also falls (42 at 2 mA).
- 3 A needs 90 mA of base current with this typical part; design for the 25 minimum and a forced β of 10.

## Question 4: A board uses a BC547 where the layout has a 2N3904 footprint. The LED load (5 V, 220 Ω) glows dimly and the transistor gets warm. What happened?

* **Source & Skill Tag:** [1] §2.1.1 First transistor model (Figures 2.1 and 2.3, transistor packages and pinouts) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
Both are TO-92 NPNs, but the **pinouts differ**: the 2N3904 is E-B-C, the BC547 is C-B-E. On the wrong footprint the base still lands in the middle, but **collector and emitter are swapped**. A BJT is not symmetrical: run "backwards" (reverse-active mode), its current gain is only β_R ≈ 1–5 instead of 100–300. With the same 2.2 mA of base drive, the correct part saturates and passes **22.5 mA** with only **51 mV** across it. The swapped part passes only **4.3 mA** (β_R ≈ 2) and has **4.05 V** across it, so the LED is dim and the transistor dissipates about 17 mW instead of 1 mW. Fix: check pinouts against the footprint in the BOM review, use footprints named with the pin order (e.g. "TO-92_EBC"), and prefer SOT-23 parts, where the B-E-C assignment is nearly universal.

* **2. Step-by-Step Calculation:**
1. Base current: `I_B = (3.3 − 0.7 V)/1.2 kΩ ≈ 2.2 mA`.
2. Load needs: `(5 − 0.05 V)/220 Ω ≈ 22.5 mA` → forced β ≈ 10: saturates easily with β_F = 150.
3. Swapped: `I = β_R·I_B ≈ 2 × 2.17 mA = 4.3 mA` (simulated 4.32 mA).
4. Voltage across the part: `5 − 4.3 mA × 220 Ω ≈ 4.05 V`; power about 17 mW.
5. The load current now depends on the input voltage almost linearly (it's a poor current amplifier), so brightness changes with the logic level.

* **3. Tricky Points Top Companies Ask:**
- **The swapped transistor still "works" a little:** that's why such errors survive a quick smoke test. A DMM diode test (Q2.2) or a check of V_CE(sat) finds it quickly.
- **Reverse mode can also break the part:** the emitter-base junction then sees the supply in reverse, and it breaks down at only about 5–7 V.
- **SOT-23 is not fully standard either:** some parts use other orders, and some "digital transistors" have built-in resistors. Check the datasheet for every alternate part in the BOM.
- **Pick-and-place rotation:** a correct footprint can still be assembled rotated 180°; mark pin 1 or the emitter on the silkscreen.
- **Second sources:** "equivalent" parts from other makers sometimes come in different pinout variants (e.g. "-A/-B/-C" or suffix letters); lock the full part number.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A backwards BJT has β ≈ 2.**" Dim load plus a warm transistor plus several volts across it: check the pinout first.

* **5. Circuit Diagram:** ![KiCad schematic for Question 4](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_4.svg)
KiCad source: `schematics/kicad/q2_4.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: load current and transistor voltage vs logic input for correct and swapped C/E pinout](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_4.png)

**Key points (from the simulation):**

- Correct pinout: **22.5 mA**, saturated at **51 mV**.
- C and E swapped: **4.3 mA** (reverse β ≈ 2.0) with **4.05 V** across the part.
- The swapped circuit's current keeps rising with the input instead of switching cleanly.

## Question 5: A common-emitter stage is biased with a 1.43 MΩ resistor from +15 V to the base, R_C = 7.5 kΩ. It works on the prototype (β = 100), but fails in production. Why, and what is the robust way to bias it?

* **Source & Skill Tag:** [1] §2.1.1 First transistor model ("a circuit that depends on a particular value for beta is a bad circuit") | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The base resistor sets a fixed **base current** (10 µA), so the collector current is **β × 10 µA**, and the collector voltage moves with β. With β = 100 the design point is right (**7.47 V**), but β = 50 gives **11.2 V**, and β = 200 already **saturates** the stage (0.24 V), so it can't amplify at all. Production parts of one type easily span 50–300. The robust way: set the **base voltage** with a divider and put a resistor in the **emitter**. Then `I_C ≈ (V_B − 0.6 V)/R_E`, independent of β. With an 82 k/10 k divider and R_E = 1 kΩ the collector only moves between **7.9 and 8.8 V** over β = 50–300.

* **2. Step-by-Step Calculation:**
1. Fixed I_B: `I_B = (15 − 0.65)/1.43 MΩ ≈ 10 µA`; `V_C = 15 − 7.5 kΩ × β × 10 µA`.
2. β = 50: 15 − 3.75 = 11.25 V (sim 11.23 V); β = 100: 7.5 V (sim 7.47 V); β = 200: 15 − 15 = 0 → saturated (sim 0.24 V).
3. Divider bias: `V_TH = 15 × 10/92 = 1.63 V`, `R_TH = 82 k ∥ 10 k = 8.9 kΩ`.
4. `I_C ≈ (1.63 − 0.65)/(1 kΩ + 8.9 kΩ/β)`: β = 50 → 0.83 mA (V_C 8.8 V); β = 300 → 0.95 mA (V_C 7.9 V).
5. Rule: make `R_TH ≪ β·R_E` (here 8.9 k vs 50 k at β = 50) so the base current barely loads the divider.

* **3. Tricky Points Top Companies Ask:**
- **Temperature does the same as β:** β rises and V_BE falls with temperature, so a fixed-I_B stage drifts toward saturation when it warms up (T2.7, Q2.32).
- **The emitter resistor is negative feedback:** if I_C rises, V_E rises, V_BE shrinks, and the current is pulled back. Chapter T2.13 generalizes this.
- **Gain is lost unless R_E is bypassed** at signal frequencies (or split: part bypassed, part not), T2.7.
- **Collector-to-base feedback bias** (R from collector to base) is a cheap middle ground: it can't saturate, but still depends somewhat on β.
- **Simulate with β_min and β_max** (Monte Carlo or corners) before release; prototypes almost always use "typical" parts.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Bias with a voltage and an emitter resistor, never with a base current.**" I_C ≈ (V_B − 0.6)/R_E, whatever β is.

* **5. Circuit Diagram:** ![KiCad schematic for Question 5](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_5.svg)
KiCad source: `schematics/kicad/q2_5.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: quiescent collector voltage vs β for fixed-base-current bias and divider + emitter-resistor bias](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_5.png)

**Key points (from the simulation):**

- Fixed I_B: V_C = **11.2 V** (β 50), **7.47 V** (β 100), **0.24 V** (β 200, saturated).
- Divider + R_E: V_C stays between **7.9 and 8.8 V** for β = 50 to 300.
- Only the second design survives a production spread of β.

## Topic reference — T2.1: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §2.1 | Introduction (why transistor circuits are difficult) | 71–72 | background |
| §2.1.1 | First transistor model: current amplifier (rules 1–4, packages, β spread) | 72–73 | Q2.1, Q2.2, Q2.3, Q2.4, Q2.5 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T2.2 Transistor as a Switch: Base Drive, Saturation, Examples

## Question 6: A 3.3 V logic output drives an LED through a 2N3904: 10 kΩ base resistor, 330 Ω from 3.3 V to the LED. What LED current flows, and what minimum β does the transistor need?

* **Source & Skill Tag:** [1] §2.2.2A LED driver (Figure 2.9, Exercise 2.1) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
In a saturated switch the **collector resistor sets the load current**, not the transistor. The LED current is `(3.3 V − V_f − V_CE(sat))/330 Ω`, which is **4.06 mA** in the simulation (V_f ≈ 1.9 V, V_CE(sat) = 78 mV). The base current is `(3.3 − 0.65)/10 kΩ = 0.26 mA`, so the transistor needs **β ≥ about 16** just to reach saturation; designing for β ≥ 25 (a safe minimum for small-signal parts) gives margin. With β = 25 the result is nearly identical (4.00 mA, V_CE 98 mV); with β = 10 the transistor is not saturated, the LED only gets 2.62 mA, and 0.56 V sits across the transistor. The LED switch is the classic "transistor as a switch": choose the load resistor for the current, then give the base plenty of current (forced β of 10–20).

* **2. Step-by-Step Calculation:**
1. `I_B = (3.3 − 0.65 V)/10 kΩ = 0.265 mA` (simulated 0.261 mA).
2. `I_LED = (3.3 − 1.9 − 0.08)/330 Ω ≈ 4.0 mA` (simulated 4.06 mA).
3. Minimum β: `4.06 mA/0.261 mA ≈ 15.5`.
4. Forced β for design: `I_C/I_B ≈ 4/0.26 ≈ 15` → choose a part with β_min ≥ 25 at a few mA (2N3904: 100 typical).
5. Logic load: 0.26 mA from the GPIO, well inside its limits.

* **3. Tricky Points Top Companies Ask:**
- **Never put an LED (or any diode) directly across a voltage:** its current rises exponentially; the series resistor (or a current source, Q2.17) defines it.
- **Headroom:** from 3.3 V, a blue/white LED (V_f ≈ 3 V) leaves almost nothing for the resistor; drive those from 5 V.
- **Add a base pull-down (e.g. 10–100 kΩ)** if the GPIO can float during reset, so the transistor stays off.
- **A MOSFET is often simpler** here: no base current, no V_CE(sat) dependence on drive. A BJT is still fine and cheap for small loads.
- **Too much base resistor** is the common failure: a part that's "barely saturated" at 25 °C drops out of saturation at −20 °C, where β is lower.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Collector resistor sets the current, base resistor guarantees saturation (I_B ≈ I_C/10 to I_C/20).**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 6](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_6.svg)
KiCad source: `schematics/kicad/q2_6.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: LED current and V_CE vs logic input for β = 100, 25 and 10](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_6.png)

**Key points (from the simulation):**

- β = 100: **4.06 mA** in the LED, V_CE(sat) = **78 mV**; base current 0.26 mA.
- β = 25 still saturates (4.00 mA); the minimum β is about **16**.
- β = 10: only **2.62 mA** and 0.56 V across the transistor (not saturated).

## Question 7: An NPN switches a 12 V, 12 W lamp. With I_B = 49 mA (forced β = 20 at the 1 A running current) the transistor overheats at turn-on, although it's "saturated" in steady state. Explain.

* **Source & Skill Tag:** [1] §2.2.1 Transistor switch (Figure 2.5: a lamp draws more current when cold; overdrive the base) | Power Electronics & BMS
* **1. Direct Answer:**
A tungsten filament has about **one tenth of its hot resistance when cold** (1.2 Ω vs 12 Ω), so it wants **10 A** for the first few tens of milliseconds. The transistor can only pass `β·I_B = 40 × 49 mA ≈ 2 A`, so it **leaves saturation**: it becomes a current limiter with about 9 V across it. The simulation shows **2.06 A**, a transistor dissipation of up to **19.6 W**, and a filament that heats slowly at this limited current, so the transistor stays in this state for **505 ms** and absorbs **6.4 J**. That kills a TO-220 without a heatsink. With enough base drive for the cold filament (233 mA), the transistor stays saturated through a **9.1 A** inrush and the energy drops to **0.28 J**, almost all of it in the switching edge. The lesson: size base drive for the worst-case load current, not the steady state, or limit the inrush another way.

* **2. Step-by-Step Calculation:**
1. Hot: `12 V/12 Ω = 1 A`; cold: `12 V/1.2 Ω = 10 A`.
2. Drive A: `I_B = (5 − 0.8 V)/86 Ω = 49 mA` → limit `≈ 40 × 49 mA ≈ 2 A` (simulated 2.06 A).
3. Out of saturation: `V_CE = 12 − 2 A × 1.2 Ω ≈ 9.6 V` → `P ≈ 19.6 W` (simulated peak).
4. Filament heating at about 5–20 W instead of 120 W: it takes about 0.5 s to reach the 6 Ω where 2 A matches (simulated 505 ms, 6.4 J in the transistor).
5. Drive B: `I_B = 4.2 V/18 Ω = 233 mA` → limit 9.3 A > inrush; saturated after about 1 ms; energy 0.28 J.

* **3. Tricky Points Top Companies Ask:**
- **Lamps, motors and capacitive loads all have inrush:** a motor at stall draws 5–10× its running current; a capacitor bank looks like a short (Q2.9).
- **"Saturated in steady state" isn't enough:** check the transistor's state during every transient; a scope on V_CE at turn-on shows it immediately.
- **SOA:** 2 A at 10 V for 0.5 s is a steady-state (DC) SOA point for most parts, so the junction temperature, not just the rating, decides survival.
- **Alternatives:** a MOSFET (no β limit, but check its SOA too), an NTC thermistor in series, or a deliberate current limit with a timeout (as in smart high-side switches with lamp-load modes).
- **Warm-filament trick:** some designs keep the lamp at a low "pre-heat" current so the cold inrush never happens.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Size the base for the inrush: cold lamp = 10× hot current.**" If β·I_B < I_inrush, the transistor becomes a heater.

* **5. Circuit Diagram:** ![KiCad schematic for Question 7](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_7.svg)
KiCad source: `schematics/kicad/q2_7.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: lamp current, V_CE and transistor power after turn-on for 49 mA and 233 mA base drive](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_7.png)

**Key points (from the simulation):**

- I_B = 49 mA: current limited to **2.06 A**, V_CE ≈ 8.5–9.6 V, transistor dissipates up to **19.6 W** for **505 ms (6.4 J)**.
- I_B = 233 mA: a **9.1 A** cold inrush passes, the transistor saturates within 1 ms (**0.28 J**).
- Both end near the same 1–1.2 A once the filament is hot.

## Question 8: A saturated NPN switch (4.7 kΩ base resistor, 1 kΩ load at 5 V) is driven at 100 kHz, and the output pulses are noticeably longer than the input. Why, and how do you speed it up?

* **Source & Skill Tag:** [1] §2.2.1 Transistor switch (footnote: speed-up capacitor across the base resistor) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
In saturation the base-collector junction is also forward-biased, and the base region fills with **stored charge**. When the input falls, the transistor can't turn off until that charge is removed, and the only path is the 4.7 kΩ base resistor carrying a small reverse current. The simulation shows a **storage delay of 503 ns** after the input falls, against a turn-on delay of only 16 ns, so a 5 µs pulse grows by about 10 %. Two classic fixes: a **speed-up capacitor** (100 pF) across the base resistor, which yanks charge in and out on the edges (turn-off delay **20 ns**), or a **Schottky (Baker) clamp** from base to collector, which stops the transistor from saturating at all (**58 ns**, but V_CE(on) rises to **0.39 V**). Other options: a resistor from base to emitter, a lower forced β, or a MOSFET.

* **2. Step-by-Step Calculation:**
1. Base current on: `(5 − 0.7)/4.7 kΩ ≈ 0.9 mA`; collector: `5 V/1 kΩ = 5 mA` → forced β ≈ 5.5, deep saturation.
2. Excess base charge: roughly `Q ≈ τ_s·(I_B − I_C/β)`; with τ_s of a few hundred ns that's a few hundred pC.
3. Turn-off: the base is pulled to 0 V through 4.7 kΩ, so only about 0.15 mA removes the charge → hundreds of ns (simulated 503 ns).
4. Speed-up cap: a 5 V step into 100 pF delivers `Q = C·ΔV = 500 pC` almost instantly → the stored charge is cancelled (simulated 20 ns).
5. Baker clamp: the Schottky (0.3 V) diverts excess base current into the collector, holding V_CE ≈ 0.7 − 0.3 = 0.4 V (simulated 0.39 V).

* **3. Tricky Points Top Companies Ask:**
- **The speed-up cap can't be too big:** it makes a negative spike on the base at turn-off (watch the B-E reverse rating) and loads the driver with current spikes.
- **Storage time depends on how hard you saturate:** overdriving the base (good for V_CE(sat)) makes it slower. Use the forced β the datasheet quotes for t_s.
- **Measurement tip:** look at the base and the collector together; the collector stays low while the base is still above about 0.6 V.
- **Schottky TTL (74S, 74LS) used exactly this clamp** to make bipolar logic fast.
- **PWM duty error:** at high PWM frequency, a constant storage delay adds a fixed on-time error; at 100 kHz, 0.5 µs is 5 % of the period.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Saturation stores charge; take it out with a cap or don't saturate (Schottky clamp).**" Turn-on is fast, turn-off is the slow edge.

* **5. Circuit Diagram:** ![KiCad schematic for Question 8](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_8.svg)
KiCad source: `schematics/kicad/q2_8.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: collector voltage of a saturated switch with base resistor only, with speed-up capacitor, and with Schottky clamp](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_8.png)

**Key points (from the simulation):**

- Base resistor only: turn-off delay **503 ns** (turn-on 16 ns).
- + 100 pF speed-up capacitor: **20 ns**.
- + Schottky clamp: **58 ns**, but V_CE(on) = **0.39 V** instead of 0.05 V.

## Question 9: A PNP high-side switch (Q2 NPN level shifter, R2 = 220 Ω to Q3's base) turns on a sub-board with 47 µF on its input. The MCU on the same 5 V rail resets every time. Why, and how do you fix it without a new IC?

* **Source & Skill Tag:** [1] §2.2.2B Variations on a theme: switching the high side (Figure 2.10) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
An empty capacitor is a short circuit, so at turn-on the only current limit is the switch itself. A BJT limits its current to about **β·I_B**: with R2 = 220 Ω the PNP gets about 19 mA of base current and can pass about 2 A. The simulation shows a **1.77 A** inrush, which drops **0.9 V** across the 0.5 Ω of source and wiring impedance: the shared rail falls to **4.09 V**, below the MCU's 4.5 V brown-out. Since the transistor is a current source until it saturates, the fix is to **limit the base current**: with R2 = 3.3 kΩ the inrush is only **0.15 A**, the rail stays at **4.90 V**, and the 47 µF still charges in **2.15 ms**. In layout terms: give the switched load its own feed from the regulator, put enough bulk capacitance at the MCU, and treat "load switch inrush" as a power-integrity item.

* **2. Step-by-Step Calculation:**
1. Q3 base current with R2 = 220 Ω: `(5 − 0.7 − 0.05)/220 ≈ 19 mA` (R3 = 10 kΩ takes only 0.07 mA).
2. Current limit: `β·I_B ≈ 120 × 19 mA ≈ 2.3 A`, reduced by Q3's own drop and the source resistance → 1.77 A simulated.
3. Rail dip: `ΔV = 1.77 A × 0.5 Ω ≈ 0.9 V` → 4.09 V.
4. With R2 = 3.3 kΩ: `I_B ≈ 1.3 mA`, `I ≈ 120 × 1.3 mA ≈ 0.15 A`; dip 0.08 V.
5. Charge time: `t ≈ C·V/I = 47 µF × 4.8 V/0.15 A ≈ 1.5 ms` plus the 50 Ω load's share (simulated 2.15 ms to 90 %).

* **3. Tricky Points Top Companies Ask:**
- **The β-limited inrush varies with β:** a β = 300 part gives 2.5× the current of a β = 120 part. For a defined inrush, add a capacitor from Q3's collector to its base (a Miller ramp, T2.12) or use a load-switch IC with slew control.
- **R3's job is to turn Q3 off:** don't make it too small, or Q2's current goes into R3 instead of Q3's base (with R3 = 100 Ω Q3 wouldn't turn on at all).
- **Ground bounce too:** the same 1.8 A returns through the ground, so a shared ground trace moves the MCU's 0 V as well.
- **Turn-off:** the 47 µF discharges only through its load; with no load, the switched rail can stay up for seconds and back-power the sub-board through I/O pins.
- **V_CE(sat) of the PNP** (0.1–0.3 V at full load) is a direct loss on the switched rail; budget it in the sub-board's supply tolerance.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A BJT load switch limits inrush to β·I_B: pick I_B for the inrush you can afford.**" Inrush × source resistance = rail dip.

* **5. Circuit Diagram:** ![KiCad schematic for Question 9](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_9.svg)
KiCad source: `schematics/kicad/q2_9.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: load inrush current and shared 5 V rail when a PNP high-side switch turns on a 47 µF load](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_9.png)

**Key points (from the simulation):**

- R2 = 220 Ω: **1.77 A** inrush, rail dips to **4.09 V** (below a 4.5 V brown-out).
- R2 = 3.3 kΩ: **0.15 A**, rail stays at **4.90 V**, load charged in **2.15 ms**.
- Steady state is the same: the PNP is saturated and the sub-board gets about 4.8 V.

## Question 10: A slow, noisy signal (1 V/s) must produce clean logic edges. How does a two-transistor emitter-coupled Schmitt trigger work, and what are its thresholds?

* **Source & Skill Tag:** [1] §2.2.2E Pulse generator – III: the transistor Schmitt trigger (Figure 2.13) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Two transistors share one small **emitter resistor** (20 Ω). When the input is high, Q4 conducts about 5 mA through its 1 kΩ collector resistor, which holds Q5 off; the output is high. When the input falls below about 0.78 V, Q4 starts to turn off, its collector rises and turns Q5 on. Q5 then draws **more** current through the shared emitter resistor (its own 5 mA plus its base current), which raises the emitter voltage and pushes Q4 further off: positive feedback makes the switch **regenerative** and abrupt. Because the emitter voltage is different in the two states (177 mV vs 208 mV), the input thresholds differ: the output goes high when the input rises past **867 mV** and back low when it falls below **781 mV**, i.e. **86 mV of hysteresis**. Noise smaller than the hysteresis can't make the output chatter.

* **2. Step-by-Step Calculation:**
1. Q4 on (input high): `I ≈ (5 − 0.2 V)/1 kΩ ≈ 5 mA` through R7 → `V_E ≈ 5 mA × 20 Ω ≈ 0.1 V` plus Q4's base current share (simulated 177 mV with the 100 Ω input resistor).
2. Q5 on: about 5 mA collector + about 4 mA base current (through R7) → `V_E ≈ 9 mA × 20 Ω ≈ 0.2 V` (simulated 208 mV).
3. Thresholds ≈ `V_E + V_BE`: low ≈ 0.21 + 0.6 ≈ 0.8 V, high ≈ 0.18 + 0.68 ≈ 0.87 V (simulated 0.781 V and 0.867 V).
4. Hysteresis ≈ `ΔV_E` plus the V_BE difference: 86 mV.
5. To widen it, raise R9 (more ΔV_E) or make the two collector currents more different (R7 ≠ R8).

* **3. Tricky Points Top Companies Ask:**
- **Hysteresis must exceed the noise** at the threshold; otherwise you get bursts of edges, like a bouncing switch (Q1.66).
- **Thresholds drift with temperature** (V_BE −2 mV/°C): fine for logic cleanup, not for a precision level detector (use a comparator with a reference, Chapter 4).
- **The output low level isn't 0 V:** it's V_E + V_CE(sat) ≈ 0.2–0.3 V; check that the next stage reads it as low.
- **Same idea everywhere:** op-amp/comparator Schmitt triggers, 74HC14 inputs, and MCU pins with "Schmitt input" all add hysteresis with positive feedback.
- **Don't confuse with a slow-edge problem:** a plain CMOS gate fed with a 1 V/s edge can oscillate and draw shoot-through current; a Schmitt input is the cure.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Positive feedback = snap action + two thresholds.**" The shared emitter resistor moves the threshold the moment the circuit switches.

* **5. Circuit Diagram:** ![KiCad schematic for Question 10](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_10.svg)
KiCad source: `schematics/kicad/q2_10.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: two-transistor Schmitt trigger with a slow triangle input, and the output vs input hysteresis loop](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_10.png)

**Key points (from the simulation):**

- Output switches high at **867 mV** (rising input) and low at **781 mV** (falling input).
- Hysteresis **86 mV**; the emitter node sits at 177 mV (Q4 on) and 208 mV (Q5 on).
- The output edges are abrupt, although the input changes at only 1.5 V/s.

## Topic reference — T2.2: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §2.2.1 | Transistor switch (base overdrive, inductive loads, speed-up capacitor) | 73–75 | Q2.7, Q2.8 |
| §2.2.2A | Switching circuit examples: LED driver | 75–76 | Q2.6 |
| §2.2.2B | Variations on a theme: switching the high side | 76–77 | Q2.9 |
| §2.2.2C–D | Pulse generators I and II | 77–78 | background |
| §2.2.2E | Pulse generator III: Schmitt trigger | 78–79 | Q2.10 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T2.3 Emitter Follower: Impedance Transformation, Regulators and Biasing

## Question 11: A sensor with 10 kΩ output impedance must drive a 1 kΩ load. Connected directly, only 9 % of the signal arrives. How much does an emitter follower help, and what are its input and output impedances?

* **Source & Skill Tag:** [1] §2.2.3 Emitter follower (A. impedances of sources and loads; B. Z_in = (β+1)·Z_load, Z_out = Z_source/(β+1)) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Directly, the 10 kΩ source and 1 kΩ load form a divider: gain **0.091**. An emitter follower has a voltage gain of almost 1 but transforms impedances by β: the load seen from the base becomes `(β+1)·(R_E ∥ R_L) ≈ 83 kΩ`, and the source seen from the emitter becomes `R_s/(β+1) + r_e ≈ 99 + 21 ≈ 120 Ω`. In the simulation (±10 V supplies, R_E = 4.7 kΩ, β = 100) the base gets 90 % of the signal and the load gets **87 %**, almost 10× more than the direct connection. The follower has no voltage gain but large current gain, so it has **power gain**: that is the whole point of it. The rule of thumb behind it: keep each source impedance at least 10× smaller than the load it drives.

* **2. Step-by-Step Calculation:**
1. Direct: `1k/(10k + 1k) = 0.091` (simulated 0.091).
2. Bias: base ≈ 0 V, V_E ≈ −0.75 V (simulated); `I_E ≈ (−0.75 + 10)/4.7k − 0.75/1k ≈ 1.2 mA` → `r_e = 25 mV/1.2 mA ≈ 21 Ω`.
3. Load on the emitter: `R_E ∥ R_L = 4.7k ∥ 1k = 824 Ω` → `Z_in ≈ 101 × 824 ≈ 83 kΩ`.
4. Input divider: `83k/(10k + 83k) = 0.89` (simulated 0.90 at the base).
5. Emitter: `824/(824 + 21) = 0.975` → total ≈ 0.87 (simulated **0.870**).
6. Output impedance seen by the load: `r_e + R_s/(β+1) ≈ 120 Ω` → a 1 kΩ load drops the signal by only about 11 %.

* **3. Tricky Points Top Companies Ask:**
- **There's always a V_BE offset of about 0.6–0.7 V** between input and output, and it drifts with temperature (−2 mV/°C); a PNP follower in front of an NPN cancels most of it.
- **Z_out depends on the source impedance and β:** with a 0 Ω source it's just r_e = 25 Ω/I_E(mA); with a high-impedance source it's dominated by R_s/β.
- **The input impedance is limited by the bias network** too (Q2.15): divider resistors appear in parallel with β·R_E.
- **Small-signal vs large-signal:** low Z_out doesn't mean it can deliver large currents in both directions (Q2.12).
- **An op-amp follower** gives essentially zero offset and much lower Z_out, but the emitter follower still wins in speed, power and as an op-amp output booster.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A follower multiplies the load by β and divides the source by β.**" Gain ≈ 1, current gain ≈ β.

* **5. Circuit Diagram:** ![KiCad schematic for Question 11](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_11.svg)
KiCad source: `schematics/kicad/q2_11.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 10 kΩ source into a 1 kΩ load, connected directly and through an emitter follower](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_11.png)

**Key points (from the simulation):**

- Direct connection: gain **0.091**.
- Through the follower: **0.870** (0.90 at the base, 0.975 base to emitter).
- Emitter bias −0.75 V, about 1.2 mA quiescent current.

## Question 12: An NPN emitter follower on ±10 V supplies (R_E = 1 kΩ to −10 V) drives a 1 kΩ load to ground. With a 10 V peak sine at the input, the scope shows the negative half flattened at −5 V. Is the transistor bad?

* **Source & Skill Tag:** [1] §2.2.3D Important points about followers (current flow in one direction only, Figures 2.17 and 2.18; base-emitter breakdown, Figure 2.19) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
No, the circuit is doing exactly what an NPN follower can do. The transistor can **source** current into the load (positive swings: the output follows to **+9.23 V**) but it can't **sink** current: on negative swings it simply turns off, and the only path pulling the output down is R_E to −10 V. With the load to ground, R_E and R_L form a divider, so the output can't go below `−10 × 1k/(1k + 1k) = −5 V`. Clipping starts when the input goes below **−4.3 V**. While it's off, the base-emitter junction is **reverse-biased by 5 V**, close to the typical 6 V breakdown; with larger signals it would break down and slowly degrade β. Fixes: a smaller R_E (more quiescent current, more power), a push-pull output (T2.10), or an op-amp driven stage; add a diode to protect the B-E junction if big reverse swings are possible.

* **2. Step-by-Step Calculation:**
1. Positive peak: `V_out ≈ V_in − V_BE` → 10 − 0.7 ≈ 9.3 V (simulated 9.23 V).
2. Transistor off: `V_out = −10 V × R_L/(R_E + R_L) = −5.0 V` (simulated −5.000 V).
3. Turn-off point: `V_in = V_out + V_BE ≈ −5 + 0.7 = −4.3 V` (simulated −4.30 V).
4. Reverse B-E voltage at the negative input peak: `−10 − (−5) = −5 V` (simulated −5.0 V).
5. To swing to −9 V into 1 kΩ, R_E must sink 9 mA plus margin at −9 V: `R_E ≤ (10 − 9)/9 mA ≈ 110 Ω` → 90 mA quiescent current and about 1 W in R_E.

* **3. Tricky Points Top Companies Ask:**
- **Small-signal Z_out is low, large-signal Z_out is R_E:** the 25 Ω emitter resistance applies only while the transistor conducts.
- **Capacitive loads show the same asymmetry in time:** fast rising edges, RC-limited falling edges (Q2.14).
- **Regulators have it too:** a follower-type regulator output can't sink current if another supply back-drives its output.
- **B-E reverse breakdown (≈ 6 V)** doesn't destroy the part instantly but permanently lowers β and raises noise; a diode across B-E (reversed) prevents it.
- **Debug habit:** if one half of a waveform clips at a "nice" fraction of a supply, look for a resistive divider that takes over when a device turns off.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**NPN followers push, resistors pull.**" The negative swing is limited by R_E, not by the transistor.

* **5. Circuit Diagram:** ![KiCad schematic for Question 12](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_12.svg)
KiCad source: `schematics/kicad/q2_12.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: NPN emitter follower output and V_BE with a 10 V peak input; negative half clipped at −5 V](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_12.png)

**Key points (from the simulation):**

- Positive half follows the input to **+9.23 V**.
- Negative half is flat at **−5.00 V** (the R_E/R_L divider); clipping starts at an input of −4.3 V.
- The B-E junction is reverse-biased by up to **5.0 V** while the transistor is off.

## Question 13: You need +10 V at 0–100 mA from an unregulated 20–25 V. Compare a plain zener regulator with a zener plus emitter follower: output regulation, zener current and dissipation.

* **Source & Skill Tag:** [1] §2.2.4 Emitter followers as voltage regulators (Figures 2.20–2.22, Exercises 2.6 and 2.7) | Power Electronics & BMS
* **1. Direct Answer:**
A plain zener regulator must pass the *whole* load current through its series resistor, and whatever the load doesn't take flows through the zener. With 91 Ω from 20 V, the zener carries **104 mA at no load** (1.1 W, and about 1.6 W at 25 V) and only 9.9 mA at full load, so the output moves with the zener's dynamic resistance: **10.47 → 10.00 V**. Adding an emitter follower means the zener only supplies the **base current** (load/β). Now a 1.3 kΩ resistor is enough, the zener current stays between **7.2 and 5.7 mA**, it dissipates only about **77 mW**, and the output only moves **9.99 → 9.87 V** (mostly the V_BE change with current). The price: the transistor dissipates `(V_in − V_out)·I_load` (about 0.8 W at full load from 20 V, more at 25 V) and the output sits one V_BE below the zener, so you use a 10.6–11 V zener for 10 V. The collector resistor (22 Ω) limits the short-circuit current.

* **2. Step-by-Step Calculation:**
1. Plain zener, worst case (20 V in, 100 mA out, ≥ 10 mA zener): `R = (20 − 10)/110 mA ≈ 91 Ω`.
2. No load at 25 V: `I_Z = 15 V/91 Ω = 165 mA` → `P_Z ≈ 1.65 W` (simulated 104 mA, 1.08 W at 20 V).
3. Output change: `ΔV ≈ ΔI_Z × r_Z = 94 mA × 5 Ω ≈ 0.47 V` (simulated 10.47 → 10.00 V).
4. Follower: base current at full load `100 mA/50 = 2 mA`; `R = (20 − 10.6)/7 mA ≈ 1.3 kΩ`; I_Z ≈ 7.2 → 5.7 mA (simulated).
5. Output change: zener `1.5 mA × 5 Ω ≈ 8 mV` plus V_BE (60 mV/decade) plus r_e drops → 0.12 V simulated (9.99 → 9.87 V).
6. Transistor power at 25 V, 100 mA: `(25 − 2.2 − 9.9) × 0.1 ≈ 1.3 W` → TO-126/TO-220 with a small heatsink.

* **3. Tricky Points Top Companies Ask:**
- **Shunt regulators waste power at light load:** the zener dissipates most when the load needs least; series regulators (follower, LDO) waste power in proportion to the load.
- **Ripple rejection:** the follower copies the zener's ripple; filter the zener feed (RC or a current source, Figure 2.22) to improve it.
- **Temperature:** V_BE drops 2 mV/°C, partly cancelled by a positive-tempco zener above about 5.6 V.
- **The output can't sink current** (Q2.12): if the load back-feeds, the output rises.
- **Today you'd use an LDO** for most jobs; the zener-follower survives in high-voltage, rugged or very low-cost designs and as a pre-regulator.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Put a follower on the zener: the zener then carries I_load/β, not I_load.**" Zener power drops by about β.

* **5. Circuit Diagram:** ![KiCad schematic for Question 13](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_13.svg)
KiCad source: `schematics/kicad/q2_13.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: output voltage and zener current vs load current for a plain zener and a zener plus emitter follower](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_13.png)

**Key points (from the simulation):**

- Plain zener (91 Ω): V_out **10.47 → 10.00 V**, zener current **104 → 9.9 mA** (1.1 W at no load).
- Zener + follower: V_out **9.99 → 9.87 V**, zener current **7.2 → 5.7 mA** (77 mW).
- The pass transistor takes about 0.8 W at 100 mA from 20 V.

## Question 14: An emitter follower (R_E = 1 kΩ) drives a 1 m coax cable (≈ 100 pF) with a 4 V pulse. The rising edge takes 2 ns, the falling edge over 200 ns. Why the asymmetry, and how do you fix it?

* **Source & Skill Tag:** [1] §2.2.3D Important points about followers (current flow in one direction only); §2.3.3 The emitter follower revisited | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
On the rising edge the base goes up first and the transistor can supply almost any current to charge the cable capacitance, so the output follows within **2.3 ns**. On the falling edge the base drops, the B-E junction becomes reverse-biased and the transistor **turns off**: the only discharge path is R_E. The output then decays with `τ = R_E·C = 1 kΩ × 100 pF = 100 ns`, giving a 90 %-to-10 % fall time of **225 ns** (2.2 τ). With R_E = 220 Ω the fall is **51 ns**, but the quiescent current at the high level rises from 3.9 mA to 18 mA. Proper fixes: a push-pull (complementary) follower that can sink as well as source (T2.10), a buffer IC, or a properly terminated line (a series resistor matched to the cable and a defined load) so the edge isn't simply an RC.

* **2. Step-by-Step Calculation:**
1. Rising edge: for 100 pF slewing 4 V in a few ns, `I = C·dV/dt ≈ 100 pF × 4 V/3 ns ≈ 130 mA`, supplied through the transistor from the 5 V rail.
2. Falling edge: transistor off → `τ = 1 kΩ × 100 pF = 100 ns`; `t_f(90→10 %) = 2.2 τ = 220 ns` (simulated 225 ns).
3. R_E = 220 Ω: `2.2 × 22 ns = 48 ns` (simulated 51 ns).
4. Static current at the 3.9 V high level: 3.9 mA (1 kΩ) vs 17.8 mA (220 Ω).
5. Condition for symmetric edges: the pull-down current `V/R_E` must be at least the required `C·dV/dt`.

* **3. Tricky Points Top Companies Ask:**
- **A 1 m cable is a transmission line** for ns edges (5 ns delay): treating it as 100 pF is a first approximation. Real fixes include source termination (series R = Z₀) or end termination.
- **The fast edge with overshoot can ring** with the cable inductance; emitter followers driving capacitive loads can even oscillate (a 50–100 Ω "base stopper" or a small series output resistor helps).
- **Duty-cycle distortion:** at high frequency the slow edge shifts the threshold crossing, which looks like jitter or pulse-width error on a clock.
- **Same physics in open-collector/open-drain buses** (I²C): the pull-up resistor sets the slow edge (Q1.75).
- **EMI:** the fast edge holds most of the high-frequency energy; slowing the rising edge with a base resistor can help EMC if timing allows.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Follower edges: active up, passive down (τ = R_E·C).**" Need both edges fast? Use push-pull.

* **5. Circuit Diagram:** ![KiCad schematic for Question 14](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_14.svg)
KiCad source: `schematics/kicad/q2_14.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: emitter follower driving 100 pF; rising and falling edges for R_E = 1 kΩ and 220 Ω](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_14.png)

**Key points (from the simulation):**

- Rising edge: **2.3 ns** (both R_E values), with a small overshoot.
- Falling edge: **225 ns** with R_E = 1 kΩ, **51 ns** with 220 Ω (≈ 2.2·R_E·C).
- Faster falling edges cost static current: 3.9 mA → 17.8 mA at the high level.

## Question 15: Design an AC-coupled audio emitter follower on +15 V with about 1 mA. Why use a 130 k/150 k divider instead of a single 750 kΩ resistor from +15 V to the base?

* **Source & Skill Tag:** [1] §2.2.5 Emitter follower biasing (A. design example, Figure 2.25; C. bad biasing, Figure 2.28) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The base must sit near mid-supply so the emitter can swing symmetrically (V_E ≈ 7.5 V, R_E = 7.5 kΩ for 1 mA). A **stiff divider** (R1 ∥ R2 = 70 kΩ, well below β·R_E = 750 kΩ) fixes the base voltage almost independently of β: the simulated V_E stays between **6.32 and 7.18 V** for β = 50–300. A **single 750 kΩ resistor** sets the base *current*, so V_E follows β: **5.1 V** at β = 50, **10.9 V** at β = 300. With a 6 V peak signal at β = 300, the divider-biased stage swings cleanly from 1.2 to 13.1 V, while the 750 kΩ version **flat-tops at 15 V** because its quiescent point is too close to the supply. The coupling capacitors are then chosen for the 20 Hz corner: C1 ≈ 0.47 µF against the ≈ 63 kΩ input impedance, C2 ≈ 3.3 µF against a load of at least R_E.

* **2. Step-by-Step Calculation:**
1. `V_E = 7.5 V`, `R_E = 7.5 V/1 mA = 7.5 kΩ`; `V_B = 8.1 V` → R1:R2 ≈ 1:1.17 → 130 k/150 k (V_TH = 8.04 V).
2. Loading: `R_TH = 130k ∥ 150k = 70 kΩ`; base current about 9 µA → 0.6 V sag → V_E ≈ 6.8 V at β = 100 (simulated 6.81 V).
3. Single resistor: `V_E = 14.4 V × (β+1)R_E/(R_B + (β+1)R_E)` → β = 50: 5.1 V; β = 300: 10.8 V (simulated 5.13 and 10.85 V).
4. Input impedance: `Z_in = 70k ∥ (β·R_E ≈ 750k) ≈ 63 kΩ` → `C1 ≥ 1/(2π × 20 Hz × 63 kΩ) ≈ 0.13 µF` → 0.47 µF with margin for two cascaded high-pass corners.
5. Output: `C2 ≥ 1/(2π × 20 Hz × 7.5 kΩ) ≈ 1.1 µF` → 3.3 µF.

* **3. Tricky Points Top Companies Ask:**
- **"Stiff" means R_TH ≤ β_min·R_E/10:** the divider current should be about 10× the base current.
- **A stiff divider lowers Z_in:** here 63 kΩ instead of 750 kΩ. Bootstrapping the divider (T2.11) restores high input impedance at signal frequencies.
- **Large coupling capacitors take time to charge at power-up:** the 750 kΩ version needs about 2 s to settle (τ = 0.35 s); expect start-up thumps in audio.
- **Always give the base a DC path:** an AC-coupled base without bias resistors floats and drifts into cutoff (Figure 2.27).
- **Split supplies** (±15 V) let the base sit at 0 V and remove the input capacitor altogether.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Bias the base with a voltage that's 10× stiffer than β·R_E.**" Then β only moves the operating point by a few percent.

* **5. Circuit Diagram:** ![KiCad schematic for Question 15](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_15.svg)
KiCad source: `schematics/kicad/q2_15.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: quiescent emitter voltage vs β for divider bias and single-resistor bias, and a 6 V peak signal at β = 300](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_15.png)

**Key points (from the simulation):**

- Divider bias: V_E = **6.32–7.18 V** over β = 50–300.
- 750 kΩ bias: V_E = **5.1 V** (β 50) to **10.9 V** (β 300).
- At β = 300, a 6 V peak signal flat-tops at **15.0 V** with the single resistor; the divider version swings cleanly from 1.2 to 13.1 V.

## Topic reference — T2.3: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §2.2.3 | Emitter follower (impedances, follower drives switch, one-direction current, B-E breakdown) | 79–82 | Q2.11, Q2.12, Q2.14 |
| §2.2.4 | Emitter followers as voltage regulators | 82–83 | Q2.13 |
| §2.2.5 | Emitter follower biasing (design example, split supplies, bad biasing, offset cancelling) | 83–85 | Q2.15 |
| §2.3.3 | The emitter follower revisited (r_e in Z_out) | 93 | Q2.11, Q2.14 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T2.4 Transistor Current Source and Compliance

## Question 16: Design a 1 mA current sink from +10 V with one NPN. How constant is the current as the load changes, and what is the compliance range? Compare it with 10 V and a 10 kΩ resistor.

* **Source & Skill Tag:** [1] §2.2.6 Current source (B. transistor current source, Figure 2.31; C. biasing, Figure 2.32A; D. compliance) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Put a fixed voltage on the base (8.2 k/1.6 k divider → about 1.6 V) and a resistor in the emitter. The emitter sits one V_BE lower (0.97 V), so `I_E = V_E/R_E ≈ 0.97 mA`, and since `I_C ≈ I_E` the collector current doesn't depend on the collector voltage. The simulation gives **0.964 mA with a 1 kΩ load and 0.962 mA with 5 kΩ**: a 0.2 % change. A resistor "source" (10 V through 10 kΩ) drops from **0.91 to 0.67 mA** over the same loads. The transistor source keeps working until the collector gets within about 0.1–0.2 V of the emitter: here at **R_L ≈ 9.4 kΩ (V_C = 1.09 V)**. That range of load voltage (from about 1.1 V up to the supply, or beyond if the load has its own supply) is the **compliance**.

* **2. Step-by-Step Calculation:**
1. Base: `V_B = 10 × 1.6/(8.2 + 1.6) = 1.63 V`; divider impedance 1.34 kΩ ≪ β·R_E ≈ 100 kΩ (stiff).
2. `V_E = V_B − V_BE ≈ 1.63 − 0.66 = 0.97 V` (simulated 0.973 V) → `I ≈ 0.97 mA` (simulated 0.964 mA; a little goes into the base).
3. Compliance: collector must stay ≥ `V_E + 0.1…0.2 V ≈ 1.1 V` → `R_L(max) ≈ (10 − 1.1)/0.96 mA ≈ 9.3 kΩ` (simulated 9.4 kΩ).
4. Resistor source: `10 V/(10 k + R_L)` → 0.909 mA (1 kΩ), 0.667 mA (5 kΩ).
5. For a resistor source to stay within 1 % over 0–10 V of load voltage, its supply would need to be about 1000 V (Exercise 2.9-type reasoning): the transistor does the same from 10 V.

* **3. Tricky Points Top Companies Ask:**
- **"Source" vs "sink":** an NPN with its emitter to ground sinks current; a PNP from the positive rail sources current into a grounded load (Figure 2.32C).
- **Power and breakdown:** within the compliance range the transistor dissipates `I·V_CE`, and V_CE must stay below BV_CEO even if the load pulls the collector above the supply.
- **The base bias can be a zener, a reference IC, diodes or an LED** (Q2.17); diodes also give some V_BE temperature compensation.
- **Not perfect:** the Early effect and β changes give a finite output resistance (Q2.18), and V_BE drifts with temperature (Q2.20).
- **A current source charging a capacitor gives a linear ramp** (sawtooth and ramp generators), unlike an RC's exponential.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**I = (V_B − 0.6 V)/R_E, as long as V_C > V_E + 0.2 V.**" The collector is a current sink; the emitter resistor programs it.

* **5. Circuit Diagram:** ![KiCad schematic for Question 16](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_16.svg)
KiCad source: `schematics/kicad/q2_16.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: load current vs load resistance for a transistor current sink and a resistor source](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_16.png)

**Key points (from the simulation):**

- Transistor sink: **0.964 mA** (1 kΩ) and **0.962 mA** (5 kΩ).
- Compliance ends at **R_L ≈ 9.4 kΩ**, collector at **1.09 V**.
- Resistor source: **0.91 → 0.67 mA** for the same loads.

## Question 17: Two white LEDs in series must run at 20 mA from a car's 12 V rail, which really varies from 9 to 16 V. Why does a series resistor give poor results, and how does a one-transistor current sink fix it?

* **Source & Skill Tag:** [1] §2.2.6C Current-source biasing (Figure 2.32; a red LED as a convenient ≈ 1.6 V base reference) | Power Electronics & BMS
* **1. Direct Answer:**
With two white LEDs (about 6 V together) the series resistor only has 3–10 V across it, so its current follows the supply: a 260 Ω resistor sized for 20 mA at 12 V gives **11.4 mA at 9 V and 36.4 mA at 16 V**, i.e. dim during cranking and overstressed during charging. A transistor sink sets the current independently of the supply: a red LED (≈ 1.6 V) holds the base, the emitter resistor of 47 Ω sees about 0.95 V, and the LEDs get **19.1–19.7 mA over 9–16 V**. The excess voltage is dropped across the transistor (**175 mW at 16 V**), so it must be sized for that heat. The sink keeps regulating down to **8.0 V** of supply (two LEDs + V_CE(sat) + V_RE).

* **2. Step-by-Step Calculation:**
1. Resistor: `R = (12 − 2 × 2.9 − 2 × 0.2)/20 mA ≈ 260 Ω` (LED V_f ≈ 2.9 V + 10 Ω dynamic resistance).
2. At 9 V: `(9 − 6.0)/(260 + 20) ≈ 11 mA`; at 16 V: `(16 − 6.0)/280 ≈ 36 mA` (simulated 11.4 and 36.4 mA).
3. Sink: `I = (1.6 − 0.65)/47 Ω ≈ 20 mA` (simulated 19.1–19.7 mA; the slope comes from the reference LED current rising with supply).
4. Transistor power at 16 V: `V_CE ≈ 16 − 6.2 − 0.9 ≈ 8.9 V` → `8.9 V × 19.7 mA ≈ 175 mW` (SOT-23 is marginal; use SOT-89 or SOT-223 at high ambient).
5. Headroom: regulation starts at about `6.0 + 0.2 + 0.9 ≈ 7.1–8 V` (simulated 95 % at 8.04 V).

* **3. Tricky Points Top Companies Ask:**
- **Automotive rails have transients far beyond 16 V** (load dump, jump start): add a TVS and check the transistor's V_CEO and SOA.
- **The reference LED glows:** put it where it can't be seen, or use two silicon diodes / a zener / a TL431.
- **Temperature:** the red LED and V_BE both drift about −2 mV/°C and roughly cancel; a diode reference compensates even better.
- **Efficiency:** a linear sink wastes `(V_supply − V_LED)·I`; for strings of high-power LEDs use a switching LED driver.
- **PWM dimming:** switch the reference (or the base) with a logic signal; the current stays defined in every pulse.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Resistors set current only when they have plenty of voltage; a transistor sink needs only about 1 V.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 17](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_17.svg)
KiCad source: `schematics/kicad/q2_17.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: LED current vs supply voltage with a series resistor and with a transistor current sink](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_17.png)

**Key points (from the simulation):**

- 260 Ω resistor: **11.4 mA at 9 V**, 22.1 mA at 12 V, **36.4 mA at 16 V**.
- Transistor sink: **19.1–19.7 mA** over 9–16 V; regulating from 8.0 V up.
- The transistor dissipates **175 mW** at 16 V.

## Question 18: A 1 mA current sink's output changes by about 1 % between 5 V and 20 V of collector voltage. Where does that come from, and how do you make it stiffer?

* **Source & Skill Tag:** [1] §2.2.6F Deficiencies of current sources (finite output resistance); §2.3.7A Early effect | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The collector current rises slowly with V_CE because of the **Early effect** (base-width modulation): a bare transistor at 1 mA with V_A = 50 V has `r_o = V_A/I_C = 50 kΩ`. Emitter degeneration helps a lot, because a rise in current raises V_E and pulls the base drive back. With **1 V across R_E** (V_B = 1.65 V, R_E = 1 kΩ) the simulated sink goes from 0.9918 to 1.0000 mA between 5 and 20 V: **R_out ≈ 1.9 MΩ**. With **5 V across R_E** (V_B = 5.65 V, R_E = 5 kΩ) it's **4.4 MΩ**, but the compliance shrinks (the collector must now stay above about 5.1 V instead of 1.1 V). The limit of this trick is about β·r_o; beyond that, use a cascode, a Wilson mirror (T2.8) or an op-amp current source.

* **2. Step-by-Step Calculation:**
1. Bare transistor: `r_o = 50 V/1 mA = 50 kΩ` → 15 V change = 30 % change in current.
2. With degeneration: `R_out ≈ r_o·(1 + g_m·R_E')`, where R_E' = R_E ∥ (r_π + R_B)… limited to about `β·r_o ≈ 5 MΩ`.
3. R_E = 1 kΩ: simulated `ΔV/ΔI = 10 V/5.15 µA ≈ 1.94 MΩ`.
4. R_E = 5 kΩ: simulated 4.43 MΩ (approaching β·r_o).
5. Compliance cost: `V_C(min) ≈ V_E + 0.1…0.2 V` → 1.1 V vs 5.1 V.

* **3. Tricky Points Top Companies Ask:**
- **The Early voltage varies widely** (20–200 V); small-signal high-voltage parts often have low V_A.
- **β also changes with V_CE**, which shifts the base current and therefore I_C, another small output-conductance term.
- **Self-heating:** a higher V_CE heats the transistor, V_BE drops and the current rises, which at low frequency looks like extra output conductance.
- **Measure R_out with a sweep, not one point:** step the load voltage and record ΔI (here a few µA, so use a precision shunt).
- **Where it matters:** active loads in high-gain stages (gain ∝ R_out), tails of differential pairs (CMRR, T2.9), and precision ramps.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**More volts across R_E = stiffer current, but less compliance.**" A few tenths of a volt to a few volts is the usual compromise.

* **5. Circuit Diagram:** ![KiCad schematic for Question 18](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_18.svg)
KiCad source: `schematics/kicad/q2_18.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: sink current vs collector voltage for 1 V and 5 V across the emitter resistor, Early voltage 50 V](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_18.png)

**Key points (from the simulation):**

- 1 V across R_E: 0.9918 → 1.0000 mA from 5 to 20 V, **R_out ≈ 1.94 MΩ**, compliance from 1.1 V.
- 5 V across R_E: **R_out ≈ 4.4 MΩ**, compliance only from 5.1 V.
- A bare transistor would give only V_A/I_C = 50 kΩ.

## Question 19: A sensor 200 m away must send its reading to a controller. Why does industry use a 4–20 mA current loop instead of a 0–5 V signal, and how does a transistor current sink do it?

* **Source & Skill Tag:** [1] §2.2.6 Current source (current sources as signal sources; compliance with loads that contain their own supplies) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
A voltage signal arrives with every error added in series: cable resistance drop, and above all the **ground-potential difference** between the two ends. In the simulation, 1 V peak of 50 Hz between the two grounds appears directly on a 3 V voltage signal: **2000 mV p-p** of hum. A current loop sends the value as a current from a transistor sink (here about 12 mA, set by V_B and R_E); the same current flows through every element in the series loop, so the receiver's 250 Ω reads **2.90 V (11.60 mA)** whether the cable has **2 Ω or 500 Ω**, and the 1 V of ground noise moves it by only **0.94 mV p-p**, because the transistor's very high output resistance absorbs the voltage change. The loop also carries the sensor's power, has a "live zero" (4 mA = 0 %, 0 mA = broken wire), and only needs two wires.

* **2. Step-by-Step Calculation:**
1. Transmitter: `I ≈ (3.05 − 0.73 V)/200 Ω ≈ 11.6 mA` (simulated 11.604 mA).
2. Receiver: `V = 11.6 mA × 250 Ω = 2.90 V` (a 4–20 mA loop gives 1–5 V across 250 Ω).
3. Compliance budget: 24 V supply − 2.9 V (receiver) − 2 × 250 Ω × 11.6 mA (5.8 V cable) − 2.3 V (sink) leaves ≈ 13 V margin.
4. Ground noise: 1 V across a sink with R_out of several MΩ → `ΔI ≈ 1 V/5 MΩ ≈ 0.2 µA` → `0.2 µA × 250 Ω ≈ 0.05 mV` ideal (simulated 0.94 mV p-p including the base-reference path).
5. Voltage link: the noise source is in series with the signal → full 2 V p-p at the receiver.

* **3. Tricky Points Top Companies Ask:**
- **Loop compliance limits the cable length:** maximum loop resistance = (supply − transmitter minimum − receiver drop)/20 mA.
- **Receiver resistor precision and tempco** set the accuracy (use 0.1 %, 25 ppm/°C); put it close to the ADC.
- **Protection:** loops run in harsh environments; add TVS diodes, reverse-polarity diodes and current limiting.
- **Galvanic isolation** is still used where ground differences reach tens of volts, beyond the transistor's compliance.
- **Differential voltage links** (instrumentation amplifier, RS-485 for data) are the other way to reject ground noise.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A current doesn't care about series resistance or series noise; a voltage does.**" That's why 4–20 mA survives on factory floors.

* **5. Circuit Diagram:** ![KiCad schematic for Question 19](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_19.svg)
KiCad source: `schematics/kicad/q2_19.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: received signal for a 3 V voltage link and a 12 mA current loop with 1 V of 50 Hz ground noise, 2 Ω and 500 Ω cables](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_19.png)

**Key points (from the simulation):**

- Voltage link: **2000 mV p-p** of ground noise on a 3 V signal; 500 Ω of cable also loses 73 mV into the 10 kΩ input.
- Current loop: **11.60 mA**, noise **0.94 mV p-p** (2 Ω cable) and 11.59 mA, 1.01 mV p-p (500 Ω cable).
- Cable resistance and ground noise are absorbed by the transistor's compliance.

## Question 20: A 1 mA current sink drifts by almost 10 % between 0 and 80 °C. Why, and how does the V_BE-cancelling circuit with a PNP follower help?

* **Source & Skill Tag:** [1] §2.2.6E Cancelling the offset – II (Figure 2.33) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The current is set by the voltage across R_E, which is `V_B − V_BE`, and V_BE falls about **2 mV/°C**. With only about 1 V across R_E, 2 mV/°C is a 0.2 %/°C drift: the simulated sink (fixed V_B = 1.65 V, R_E = 1 kΩ) runs from **949 µA at 0 °C to 1089 µA at 80 °C** (1760 ppm/°C, +9.7 % at 80 °C from its 25 °C value). Putting a **PNP emitter follower** in front of the NPN cancels the V_BE: the PNP's emitter sits one V_BE *above* the input, the NPN's emitter one V_BE *below* its base, so the voltage across R_E is about V_in. With V_in = 1.0 V and R2 = 1 kΩ the simulated current is **1.000 mA**, drifting only **+0.18 % over 0–80 °C** (33 ppm/°C). The leftover drift comes from the two transistors running at different currents. Other fixes: more voltage across R_E, a diode in series with the base reference, or an op-amp current source.

* **2. Step-by-Step Calculation:**
1. Plain: `I = (1.65 − V_BE)/1 kΩ`; `dI/dT = 2 mV/°C/1 kΩ ≈ 2 µA/°C` (simulated 1.75 µA/°C).
2. Relative: `1.75 µA/0.99 mA ≈ 1760 ppm/°C` → 80 °C span ≈ 14 %.
3. Compensated: `V_R2 = V_in + V_EB(Q1) − V_BE(Q2) ≈ V_in` → I = 1.0 V/1 kΩ = 1.00 mA.
4. Residual: Q1 at about 1.4 mA (R1 = 10 kΩ from 15 V), Q2 at 1 mA → ΔV_BE ≈ 9 mV, with a tempco of about 30 µV/°C → ≈ 30 ppm/°C (simulated 33 ppm/°C).
5. Doubling the voltage across R_E halves the plain drift (I ∝ 1/V_RE).

* **3. Tricky Points Top Companies Ask:**
- **Warm-up drift on the bench** often comes from exactly this: the transistor heats itself (I·V_CE) and the current creeps for minutes.
- **Thermal coupling matters for compensation:** the two transistors should be at the same temperature (a dual transistor or close placement, Q2.39).
- **The PNP follower needs its own current** (R1); make Q1's current similar to Q2's for the best cancellation.
- **β also drifts (+0.5 %/°C)**, which changes the base current drawn from the reference; keep the reference stiff.
- **Test it properly:** use a heat gun or freeze spray on one transistor at a time to see which part drives the drift.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**−2 mV/°C divided by the volts across R_E = the current tempco.**" Cancel V_BE with a matching junction, or use more volts.

* **5. Circuit Diagram:** ![KiCad schematic for Question 20](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_20.svg)
KiCad source: `schematics/kicad/q2_20.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: current-sink drift from 0 to 80 °C with a fixed base voltage and with PNP-follower V_BE compensation](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_20.png)

**Key points (from the simulation):**

- Fixed V_B = 1.65 V: **949 → 1089 µA** over 0–80 °C (**1764 ppm/°C**).
- PNP-follower compensation: **998.9 → 1001.5 µA** (33 ppm/°C, +0.18 % at 80 °C).
- The residual comes from the different currents in the two transistors.

## Topic reference — T2.4: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §2.2.6A–B | Current source: resistor plus voltage source; transistor current source | 85–86 | Q2.16 |
| §2.2.6C | Current-source biasing | 86–87 | Q2.16, Q2.17, Q2.19 |
| §2.2.6D | Compliance | 86 | Q2.16, Q2.19 |
| §2.2.6E | Cancelling the offset – II | 87 | Q2.20 |
| §2.2.6F | Deficiencies of current sources | 87 | Q2.18 |
| §2.3.7A | Current-mirror limitations due to the Early effect | 101 | Q2.18 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T2.5 Common-Emitter Amplifier, Phase Splitter, Transconductance

## Question 21: Analyse the common-emitter amplifier: +20 V, 110 k/10 k base divider, R_C = 10 kΩ, R_E = 1 kΩ, 0.1 µF input capacitor. What are the operating point, gain, input impedance and low-frequency corner?

* **Source & Skill Tag:** [1] §2.2.7 Common-emitter amplifier (Figures 2.34 and 2.35; A. input and output impedances) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Think of it as a current source with a resistor as its load. The divider puts about 1.6 V on the base, so the emitter sits at 0.95 V and **I_C ≈ 0.94 mA**; that drops 9.4 V across R_C, leaving the collector at **10.6 V**, nicely mid-supply. A signal wiggle at the base appears at the emitter, makes an emitter-current wiggle `v_in/R_E`, and nearly the same collector-current wiggle produces `−v_in·R_C/R_E` at the collector: the gain is about **−10**. The simulation gives **−9.59** from base to collector (the small difference is r_e ≈ 27 Ω in series with R_E) and −9.42 from the source. The input impedance is 110k ∥ 10k ∥ β·R_E ≈ **8.6 kΩ**, so the 0.1 µF capacitor gives a high-pass corner of about 190 Hz; the output impedance is just R_C = 10 kΩ.

* **2. Step-by-Step Calculation:**
1. `V_B ≈ 20 × 10/120 = 1.67 V` minus base-current loading → 1.59 V (simulated 1.593 V).
2. `V_E = 1.59 − 0.65 = 0.95 V` → `I_C ≈ 0.94 mA` (simulated 0.939 mA).
3. `V_C = 20 − 0.94 mA × 10 kΩ = 10.6 V` (simulated 10.61 V).
4. Gain: `−R_C/(R_E + r_e) = −10k/(1000 + 27) ≈ −9.7` (simulated −9.59).
5. `Z_in = 110k ∥ 10k ∥ (100 × 1k) ≈ 8.4 kΩ` (simulated 8.6 kΩ) → `f_c = 1/(2π × 8.6 kΩ × 0.1 µF) ≈ 185 Hz`.
6. Maximum symmetric swing: about ±9 V at the collector before cutoff (20 V) or saturation (≈ 1.2 V).

* **3. Tricky Points Top Companies Ask:**
- **The gain −R_C/R_E is set by resistors, not β:** emitter degeneration is negative feedback (T2.13).
- **Z_out = R_C is high:** a 10 kΩ load halves the gain; follow the stage with an emitter follower if it must drive anything.
- **Coupling-capacitor corners:** input C with Z_in, output C with the load; put them well below the lowest signal frequency (cascaded corners add).
- **Without R_E the gain is −g_m·R_C ≈ −400, but nonlinear and drifty** (T2.7, Q2.31).
- **Quiescent point at mid-supply** gives the largest symmetric swing; Q2.25 shows how to check it with a DMM.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**CE gain = −R_C/R_E: collector resistor over emitter resistor.**" Z_in ≈ divider ∥ β·R_E, Z_out ≈ R_C.

* **5. Circuit Diagram:** ![KiCad schematic for Question 21](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_21.svg)
KiCad source: `schematics/kicad/q2_21.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: CE amplifier input, emitter and collector waveforms with a 0.5 V peak 1 kHz input](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_21.png)

**Key points (from the simulation):**

- Quiescent point: V_B 1.59 V, V_E 0.95 V, **V_C 10.61 V**, I_C 0.94 mA.
- Gain **−9.59** base→collector, −9.42 source→collector.
- Input impedance **8.6 kΩ**; the emitter follows the input.

## Question 22: A unity-gain phase splitter (R_C = R_E = 4.99 kΩ) gives perfectly equal, opposite outputs on the bench, but when you connect a 10 kΩ load to each output they're no longer equal. Why?

* **Source & Skill Tag:** [1] §2.2.8 Unity-gain phase splitter (Figure 2.36; outputs must see equal or very high load impedances); §2.2.8A Phase shifter | Lab Debugging & Bring-Up
* **1. Direct Answer:**
With R_C = R_E the collector current wiggle produces equal voltage swings across both resistors: the collector output is inverted, the emitter output in phase. Unloaded, the simulation gives **2.15 V and 2.17 V peak** for a 2 V peak input. The two outputs, however, have very different **output impedances**: the emitter is a follower output (tens of ohms), the collector looks like R_C = **4.99 kΩ**. With a 10 kΩ load on *each* output the stage stays close to balanced, because the emitter load also lowers the emitter impedance and raises the gain: the collector gives **2.00 V**, the emitter **2.16 V** (7 % mismatch, now limited by r_e). A load on only one output is much worse: 10 kΩ on the collector alone would cut its gain to `R_C∥R_L/R_E ≈ 0.67`. That's why the outputs must see **equal or very high** impedances. Fixes: buffer each output with a follower, or load both identically.

* **2. Step-by-Step Calculation:**
1. Bias: divider 150 k/62 k → V_B ≈ 3.6 V, V_E ≈ 3.03 V, I ≈ 0.6 mA, V_C ≈ 17.0 V (0.75·V_CC for symmetric swing, simulated 17.00 V).
2. Unloaded gains: emitter `R_E/(R_E + r_e) ≈ 0.99`, collector `−R_C/(R_E + r_e) ≈ −0.99` (plus the coupling of the input network, simulated 2.17/2.15 V peak).
3. Both loaded: collector gain `−(R_C ∥ R_L)/(R_E ∥ R_L + r_e) = −3.33k/(3.33k + 43) ≈ −0.99`, minus the base-side loss → simulated 2.00 V peak (−7 %).
4. Emitter loaded: `Z_out(E) ≈ r_e + (R_s ∥ R_B)/β` ≈ 40 Ω → `10k/(10k + 40) ≈ 0.996` → 2.16 V.
5. Swing limits: collector 10–20 V, emitter 0–10 V → ±5 V each at most.

* **3. Tricky Points Top Companies Ask:**
- **"High impedance at the collector, low at the emitter"** is the key BJT fact: the same current, two very different source impedances.
- **Phase shifter (Figure 2.37):** an RC across the two outputs gives a constant-amplitude, adjustable-phase output, but only if the RC load is light compared with R_C.
- **Use 1 % resistors** for R_C and R_E; their ratio sets the balance.
- **Differential drivers** for ADCs or balanced lines are better built with a fully differential amplifier or two op-amps.
- **At high frequency** the collector output also rolls off earlier (C_cb and load capacitance against R_C).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Collector output = R_C source impedance; emitter output ≈ r_e.**" Load the splitter lightly, or buffer it.

* **5. Circuit Diagram:** ![KiCad schematic for Question 22](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_22.svg)
KiCad source: `schematics/kicad/q2_22.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: phase-splitter collector and emitter outputs, unloaded and with 10 kΩ on each output](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_22.png)

**Key points (from the simulation):**

- Unloaded: collector **2.15 V**, emitter **2.17 V** peak, opposite phase.
- 10 kΩ on each: collector **2.00 V**, emitter **2.16 V** peak (7 % mismatch); a load on one output only would unbalance it far more.
- Quiescent: V_C = 17.00 V, V_E = 3.03 V.

## Question 23: The CE amplifier of Q2.21 runs from a +20 V rail with 100 mV of 100 Hz ripple, and the output hums. How much ripple reaches the output, and what does an RC supply filter do?

* **Source & Skill Tag:** [1] §2.2.7 Common-emitter amplifier (V_C = V_CC − I_C·R_C: the collector is referenced to the supply) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The collector voltage is `V_CC − I_C·R_C`, and I_C is fixed by the base bias, so any ripple on V_CC appears at the output **almost 1:1**: the simulation shows **98 mV** of 100 Hz on the output, comparable to the 96 mV of wanted signal (10 mV × gain). The divider also couples ripple into the base (1/12) but the degeneration keeps that small. The fix is to give the stage its own filtered supply: a **100 Ω + 470 µF RC filter** (corner 3.4 Hz) cuts the supply ripple to **3.4 mV** and the output ripple to **3.3 mV**, while the signal stays at 96 mV. On a PCB this is the classic "local decoupling for analog stages": a series resistor or ferrite plus a bulk capacitor at each sensitive stage, fed from the clean end of the supply.

* **2. Step-by-Step Calculation:**
1. Output ripple without filter: `ΔV_out ≈ ΔV_CC × (1 − small base-coupling term) ≈ 100 mV` (simulated 98.1 mV).
2. Filter attenuation at 100 Hz: `|H| = 1/√(1 + (2π × 100 × 100 Ω × 470 µF)²) ≈ 1/29.5` → 100 mV → 3.4 mV (simulated 3.38 mV).
3. DC cost: the stage draws about 1.1 mA → 0.11 V drop across 100 Ω (bias shifts slightly).
4. Signal: `10 mV × 9.6 ≈ 96 mV` peak in both cases (simulated 96.0 mV).
5. Ripple-to-signal ratio: −0.1 dB (unfiltered) → −29 dB (filtered).

* **3. Tricky Points Top Companies Ask:**
- **Single-ended stages have poor PSRR:** differential stages and op-amps reject supply ripple much better (T2.9).
- **Ground returns matter as much as the supply:** return the filter capacitor and the emitter resistor to the stage's local ground, not through a path shared with high currents (Q2.35).
- **Switching-regulator ripple** (100 kHz–2 MHz) needs low-ESR/ESL capacitors and often a ferrite bead; the RC must work at those frequencies too.
- **Capacitance multiplier:** an emitter follower whose base is RC-filtered gives a large effective capacitance with little DC drop (a regulator trick).
- **Watch start-up:** a large RC filter delays the stage's supply by several τ (here 47 ms); check power-up thumps.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**R_C hangs from the rail: rail ripple = output ripple.**" Give every sensitive stage its own RC- (or ferrite-) filtered supply.

* **5. Circuit Diagram:** ![KiCad schematic for Question 23](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_23.svg)
KiCad source: `schematics/kicad/q2_23.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: CE amplifier output with 100 mV of 100 Hz supply ripple, without and with an RC supply filter](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_23.png)

**Key points (from the simulation):**

- Rail ripple **100 mV** → **98 mV** at the unfiltered output.
- With 100 Ω + 470 µF: supply ripple 3.4 mV, output ripple **3.3 mV**.
- The 1 kHz signal stays at **96 mV** peak in both cases.

## Question 24: Drive a 6 Ω solenoid coil with a current proportional to a 0–3 V control voltage using one power NPN and a 1 Ω emitter resistor. What is the transconductance, where does it saturate, and how hot does the transistor get?

* **Source & Skill Tag:** [1] §2.2.9 Transconductance (g_m = Δi_out/Δv_in = 1/R_E; the CE stage as a voltage-to-current converter, Figure 2.39) | Power Electronics & BMS
* **1. Direct Answer:**
The degenerated transistor is a **voltage-controlled current source**: `I_C ≈ (V_in − V_BE)/R_E`, i.e. a transconductance of `1/R_E = 1 A/V` ideally. The coil is just the "transresistance" load. In the simulation the current is **0.275 A at 1.0 V and 0.675 A at 1.5 V**, a measured **g_m of 0.80 A/V** (lower than 1 A/V because the base current flows through the 10 Ω drive resistor and r_e adds to R_E). The stage saturates at **1.67 A** when the coil plus R_E take the whole 12 V (V_in ≈ 2.73 V). The transistor dissipation `I·(12 − 7 Ω·I)` peaks at **5.1 W near 0.85 A**, about half of full current: a heatsink is mandatory. For accurate current control put the sense resistor inside an op-amp loop (Chapter 4), and remember the flyback diode across the coil.

* **2. Step-by-Step Calculation:**
1. Ideal: `I = (V_in − 0.75 V)/1 Ω` → 1.5 V gives 0.75 A.
2. With base drive: `I = (V_in − V_BE)/(R_E + r_e + R_B/β) ≈ (1.5 − 0.8)/(1 + 0.03 + 10/60)` ≈ 0.58–0.68 A (simulated 0.675 A).
3. Measured g_m at 1.2 V: 0.80 A/V.
4. Saturation: `I_max ≈ (12 − V_CE(sat))/(6 + 1) ≈ 1.67 A` (simulated 1.668 A).
5. Power: `P(I) = I(12 − 7I)` → maximum at `I = 12/14 = 0.86 A`: `P = 12²/28 = 5.1 W` (simulated 5.13 W at 0.854 A).

* **3. Tricky Points Top Companies Ask:**
- **Linear current drive wastes power:** a PWM-switched coil with a current-sense loop dissipates a fraction of this.
- **Inductive kick:** the coil's current can't stop instantly; without a flyback diode the collector flies far above 12 V when the control drops (Q1.44).
- **The sense resistor needs a power rating:** 1.67² × 1 Ω = 2.8 W at full current; also its tempco sets the current accuracy.
- **SOA:** at 6 V and 0.85 A the transistor is in its hottest DC point; check the SOA curve at the expected case temperature.
- **β droop at high current** (Q2.3) increases the base current; the drive circuit must supply it without sagging.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Degenerated transistor = transconductor: g_m ≈ 1/R_E.**" Peak heat is at half current, P = V²/(4R_load).

* **5. Circuit Diagram:** ![KiCad schematic for Question 24](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_24.svg)
KiCad source: `schematics/kicad/q2_24.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: coil current and transistor dissipation vs control voltage for an NPN transconductance coil driver](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_24.png)

**Key points (from the simulation):**

- 0.275 A at 1.0 V, 0.675 A at 1.5 V: **g_m ≈ 0.80 A/V** (ideal 1/R_E = 1 A/V).
- Saturates at **1.67 A** (V_in ≈ 2.73 V).
- Transistor dissipation peaks at **5.13 W** at 0.85 A.

## Question 25: A CE amplifier board is dead. With a DMM you measure the base, emitter and collector DC voltages. What readings would each common fault give?

* **Source & Skill Tag:** [1] §2.2.7 Common-emitter amplifier (quiescent point: V_B, V_E = V_B − 0.6 V, V_C = V_CC − I_C·R_C) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The three DC voltages tell you almost everything. A good board (the Q2.21 stage) reads **B 1.6 V, E 0.9 V, C 10.7 V**: V_BE ≈ 0.65 V and V_C near mid-supply. Each fault leaves a fingerprint: **R2 open** pulls the base up (2.6 V), the transistor saturates (C 2.0 V ≈ E); **R1 open** leaves no base drive: everything at 0 V and the collector at the 20 V rail; **R_E open**: base and emitter both at 1.7 V (no current, V_BE ≈ 0) and the collector at 20 V; **C-E short**: C = E = 1.8 V and V_BE ≈ 0 or negative; **R_C open**: the collector floats low (0.1 V) with the base at only 0.7 V because the base current now flows out the emitter. Compare V_BE first (0.6–0.7 V means the junction conducts), then where V_C sits.

* **2. Step-by-Step Calculation:**
1. Good: `V_B ≈ 1.6 V`, `V_E = V_B − 0.65 = 0.94 V`, `I ≈ 0.94 mA`, `V_C = 20 − 9.4 = 10.7 V` (simulated 1.59/0.94/10.67 V).
2. R2 open: base pulled by 110 kΩ; saturation: `I ≈ 20 V/(10 k + 1 k) ≈ 1.8 mA` → V_E ≈ 2.0 V, V_C ≈ V_E + 0.07 V (simulated 2.63/1.96/2.03 V).
3. R1 open: no bias → cutoff, `V_C = 20 V` (simulated 0/0/20 V).
4. R_E open: divider unloaded `20 × 10/120 = 1.67 V`, emitter follows with no current (simulated 1.67/1.67/20 V).
5. C-E short (0.5 Ω): `I ≈ 20/11 kΩ ≈ 1.8 mA` → V_E ≈ V_C ≈ 1.8 V, base below emitter (simulated 1.67/1.82/1.82 V).
6. R_C open: only base current flows: E ≈ 0.1 V, B ≈ 0.7 V, C ≈ E (simulated 0.71/0.10/0.12 V).

* **3. Tricky Points Top Companies Ask:**
- **Measure to ground, then compute V_BE and V_CE:** V_BE = 0.6–0.7 V means "on"; V_CE < 0.3 V means "saturated".
- **A DMM loads high-impedance nodes:** 10 MΩ on the base divider is fine; on a megohm bias network it isn't.
- **A capacitor can mimic a fault:** a leaky input coupling capacitor shifts the base like a changed divider.
- **Thermal faults:** if readings drift as the board warms, suspect bias stability (T2.7) rather than a dead part.
- **Signal tracing next:** once DC is right, inject a small sine and follow it with a scope; DC wrong means fix the bias first.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Check V_BE ≈ 0.65 V, then V_C: at the rail = no current, near V_E = saturated, mid-supply = healthy.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 25](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_25.svg)
KiCad source: `schematics/kicad/q2_25.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: DC base, emitter and collector voltages of a CE stage for a good board and five common faults](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_25.png)

**Key points (from the simulation):**

- Good board: **1.59 / 0.94 / 10.67 V** (B / E / C).
- Saturation faults (R2 open, C-E short): collector ≈ emitter ≈ 2 V.
- Cutoff faults (R1 open, R_E open): collector at the **20 V** rail; R_C open: everything near 0 V.

## Topic reference — T2.5: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §2.2.7 | Common-emitter amplifier (A. input and output impedances) | 87–88 | Q2.21, Q2.23, Q2.25 |
| §2.2.8 | Unity-gain phase splitter (A. phase shifter) | 88–89 | Q2.22 |
| §2.2.9 | Transconductance (A. limits of the simple model; B. the "four topologies") | 89–90 | Q2.24 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T2.6 Ebers–Moll Model and BJT Rules of Thumb (g_m, r_e, V_BE Tempco)

## Question 26: A small-signal NPN needs about 0.65 V of V_BE for 1 mA. What V_BE gives 100 µA and 10 mA, and what do "60 mV per decade" and "doubling every 18 mV" mean in practice?

* **Source & Skill Tag:** [1] §2.3.2 Consequences of the Ebers–Moll model: rules of thumb for transistor design (eqs. 2.8–2.13, Figure 2.41) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The collector current is set by the base-emitter voltage, not by the base current: `I_C = I_S·e^(V_BE/V_T)`. Because it is an exponential, every fixed step in V_BE multiplies the current by a fixed factor. In the simulation (I_S = 10⁻¹⁴ A, 25 °C) **0.5916 V gives 100 µA, 0.6508 V gives 1 mA and 0.7100 V gives 10 mA**: **59.3 mV per decade** of current, and the current **doubles every 17.8 mV** (2 mA at 0.6686 V). The same law gives the two small-signal numbers you use all the time: **g_m = I_C/V_T = 38.9 mS** and **r_e = V_T/I_C = 25.7 Ω** at 1 mA. The *absolute* V_BE changes from device to device (it depends on I_S), but the *ratios* do not, so the rules transfer to any silicon transistor.

* **2. Step-by-Step Calculation:**
1. Thermal voltage at 25 °C: `V_T = kT/q ≈ 25.7 mV`.
2. One decade of current: `ΔV_BE = V_T·ln 10 = 25.7 mV × 2.303 ≈ 59 mV` (simulated 59.3 mV).
3. 100 µA: `0.6508 V − 0.059 V ≈ 0.592 V` (simulated 0.5916 V); 10 mA: `0.6508 V + 0.059 V ≈ 0.710 V` (simulated 0.7100 V).
4. Doubling: `ΔV_BE = V_T·ln 2 = 17.8 mV` (simulated 17.8 mV; 2 mA at 0.6686 V).
5. Transconductance: `g_m = I_C/V_T = 1 mA / 25.7 mV = 38.9 mS` and `r_e = 1/g_m = 25.7 Ω` (the simulated values).
6. Base current: `I_B = I_C/β = 10 µA` at 1 mA (β = 100.0 measured in the model).

* **3. Tricky Points Top Companies Ask:**
- **Why "0.6 V" is only a rough number:** it ranges from about 0.55 V to 0.75 V across devices and currents; only the *change* in V_BE with current is predictable. That is why bias circuits must not depend on an exact V_BE (Q2.32).
- **Current rises about 4 % per millivolt of V_BE:** a 10 mV error in a base divider is a 47 % error in collector current (Q2.28).
- **High-current limit:** above roughly tens of milliamps, the base and emitter series resistances add an ohmic drop, so V_BE grows faster than 60 mV/decade and g_m falls below I_C/V_T.
- **Low-current limit:** at nanoamps the recombination current makes the base current fall more slowly, so β droops (Q2.3).
- **Ideality:** a plain diode behaves like the transistor with V_T multiplied by a factor between 1 and 2, so the "60 mV per decade" becomes 60–120 mV for a diode.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**60 mV per decade, 18 mV per doubling, g_m = 40 mS per mA, r_e = 25 Ω per mA.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 26](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_26.svg)
KiCad source: `schematics/kicad/q2_26.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: collector and base current versus V_BE on a log scale for an NPN, with the 100 µA, 1 mA and 10 mA points marked](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_26.png)

**Key points (from the simulation):**

- **0.5916 / 0.6508 / 0.7100 V** for 100 µA / 1 mA / 10 mA.
- **59.3 mV per decade**, doubling every **17.8 mV**.
- At 1 mA: **g_m = 38.9 mS, r_e = 25.7 Ω, β = 100**.

## Question 27: A power NPN carries 50 mA from 10 V and sits on a heatsink of 40 K/W. Why does it run away when its base is held at a fixed voltage, and how does a 2 Ω emitter resistor stop it?

* **Source & Skill Tag:** [1] §2.3.2 Consequences of the Ebers–Moll model (item C, temperature dependence of V_BE, about −2 mV/°C) | Power Electronics & BMS
* **1. Direct Answer:**
At a constant collector current, V_BE falls with temperature. So with the base held at a fixed voltage the collector current rises as the transistor warms, and the rising current makes it warm further: **positive thermal feedback**. In the simulation (base voltages chosen to give 50 mA at 25 °C) the fixed-V_BE transistor's current **doubles every 10.1 °C**: it is already **894 mA at 75 °C** (18× more) and **6.6 A at 150 °C**, so in practice it destroys itself. With **2 Ω of emitter resistance** the circuit is stable: at 150 °C junction temperature the current is only **148 mA**, and the heating curve crosses the junction-temperature line at **T_j = 52.9 °C with I_C = 70.9 mA**, a stable operating point. The emitter resistor makes a rise in current subtract from the effective V_BE: negative feedback.

* **2. Step-by-Step Calculation:**
1. Doubling interval: `I_C(75 °C)/I_C(25 °C) = 894/50 ≈ 18 → 2^4.2`, so current doubles every `50 °C/4.2 ≈ 12 °C` on average, and **10.1 °C** near 25 °C (the exponential keeps steepening as it heats).
2. Loop gain at 25 °C: `dI/dT ≈ 50 mA × ln2/10.1 °C ≈ 3.4 mA/°C` → `dP/dT = 10 V × 3.4 mA/°C ≈ 34 mW/°C` → temperature rise per °C `= 40 K/W × 34 mW/°C ≈ 1.4`. A loop gain above 1 means **runaway**.
3. With the emitter resistor: `dI/dT ≈ (2 mV/°C)/(R_E + r_e) = 2 mV/(2 Ω + 0.5 Ω) ≈ 0.8 mA/°C` → loop gain `≈ 10 V × 0.8 mA/°C × 40 K/W ≈ 0.3` (below 1: stable).
4. Equilibrium: `T_j = T_a + R_th·P = 25 °C + 40 K/W × (10 V × 70.9 mA) ≈ 53 °C` (simulated 52.9 °C at 70.9 mA).

* **3. Tricky Points Top Companies Ask:**
- **Stability test:** runaway happens when the slope of "heat produced vs T_j" exceeds the slope of "heat removed" (1/R_th). Draw both curves; the red curve in the plot never meets the line.
- **A bigger heatsink is not the cure by itself:** it only delays runaway; the transistor must be biased so that the current falls (or stays put) as T rises.
- **Ballast resistors:** the same trick makes paralleled BJTs share current (T2.11); a few tens of millivolts across each emitter resistor is enough.
- **Second breakdown:** BJTs can also fail by local hot spots inside the die even with an average temperature below the limit: check the SOA, not only the heatsink.
- **Linear pass elements in BMS and chargers:** a power transistor in a linear regulator fed by a battery sees the full V_CE × I as heat; thermal foldback or a thermistor-controlled drive prevents runaway at high ambient.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Hold V_BE and the current doubles every ~10 °C; hold the emitter current with R_E and it settles.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 27](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_27.svg)
KiCad source: `schematics/kicad/q2_27.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: collector current versus junction temperature for a fixed-V_BE and a 2 Ω emitter-resistor power transistor, and the heat-balance construction](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_27.png)

**Key points (from the simulation):**

- Fixed V_BE: **50 mA at 25 °C → 894 mA at 75 °C → 6.6 A at 150 °C**; current doubles every **10.1 °C**.
- With 2 Ω: **148 mA at 150 °C**; stable at **T_j = 52.9 °C, I_C = 70.9 mA**.

## Question 28: The small-signal model says a 1 mA transistor has g_m = 39 mS. How big a base-emitter signal can you apply before the collector current visibly distorts?

* **Source & Skill Tag:** [1] §2.3.2 Consequences of the Ebers–Moll model (item B, r_e and g_m, eqs. 2.12–2.13) and §2.3.4 The common-emitter amplifier revisited (nonlinearity) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The model `i_c = g_m·v_be` is the first term of an exponential, so it holds only while `v_be ≪ V_T = 25.7 mV`. In the simulation a 1 mA transistor gets a sine added to its base bias: with **1 mV peak** the collector current swings **0.9623 to 1.0401 mA** (+4.0 % / −3.8 %), almost exactly the **38.9 µA** that g_m × 1 mV predicts and nearly symmetric. With **10 mV peak** it swings **0.6780 to 1.4762 mA** (+47.6 % / −32.2 %): visibly lopsided, and the **average current rises to 1.0386 mA** because the exponential rectifies the signal. A good working rule is that second-harmonic distortion is about **v_be/(4V_T)**: roughly 1 % at 1 mV and 10 % at 10 mV. To handle bigger signals, give the transistor an emitter resistor (Q2.31).

* **2. Step-by-Step Calculation:**
1. Small signal: `ΔI_C = g_m·v_be = 38.9 mS × 1 mV = 38.9 µA = 3.9 %` (simulated +4.0 % / −3.8 %).
2. Large signal: `I_C/I_C0 = e^(±10 mV/25.7 mV) = e^(±0.389) = 1.476 / 0.678` → +47.6 % / −32.2 % (matches the simulation).
3. Second-order expansion: `I_C ≈ I_C0·(1 + x + x²/2)` with `x = v_be/V_T`. The x²/2 term is the second harmonic (amplitude `x²/4`) plus a DC rise of the same size: at 10 mV, `0.389²/4 = 3.8 %`, simulated mean +3.9 % (1.0386 mA).
4. Distortion ratio second harmonic / fundamental `= x/4`: 1 mV → 0.97 %, 10 mV → 9.7 %.

* **3. Tricky Points Top Companies Ask:**
- **"Small" means millivolts, not volts:** a transistor driven straight from a 100 mV source without emitter degeneration is not small-signal at all.
- **DC shift from AC:** the exponential raises the mean current when a large signal is applied. That is also how a transistor demodulates RF (Q2.29) and why bias points move when the signal level changes.
- **Even harmonics dominate:** the distortion is mainly second harmonic (asymmetric waveform); a differential pair cancels it (T2.9).
- **Emitter resistance linearises:** with R_E ≫ r_e the gain is set by resistors, and the exponential is hidden (Q2.31).
- **Measurement habit:** when someone quotes a gain from a 5 V signal on a transistor stage, ask what the base signal amplitude was.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Keep the base-emitter swing under a couple of millivolts or add emitter resistance.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 28](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_28.svg)
KiCad source: `schematics/kicad/q2_28.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: collector current of a 1 mA NPN for a 1 mV and a 10 mV sinusoidal base-emitter drive](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_28.png)

**Key points (from the simulation):**

- **1 mV peak:** I_C = 0.9623–1.0401 mA (+4.0 % / −3.8 %), g_m = 38.9 mS.
- **10 mV peak:** I_C = 0.6780–1.4762 mA (**+47.6 % / −32.2 %**), mean 1.0386 mA.

## Question 29: A 1 mA common-emitter stage on your board picks up a 1 kHz buzz from a nearby AM transmitter, although nothing audio is connected to the input. Why does the transistor demodulate RF, and how do you fix it?

* **Source & Skill Tag:** [1] §2.3.2 Consequences of the Ebers–Moll model (the exponential V_BE–I_C law, eq. 2.8) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The base-emitter junction is an exponential, and an exponential is a detector: a high-frequency signal on the base is rectified, and the **envelope** of the radio signal appears as a change in collector current. In the simulation a **20 mV, 1 MHz carrier amplitude-modulated 80 % at 1 kHz** is coupled to the base of a 1 mA stage with a bypassed emitter. The collector carries a **285 mV peak demodulated 1 kHz tone** (DC collector voltage shifted to 5.458 V): the RF itself is gone, the audio is not. Adding a **1 kΩ + 2.2 nF low-pass filter right at the base** attenuates the RF at 1 MHz by about 14× (to 1.4 mV) and the demodulated tone falls to **6.8 mV peak** (a 42× reduction). The cure is always the same: **filter the RF before the first junction**, with the filter's ground return as short as possible.

* **2. Step-by-Step Calculation:**
1. Rectification: for a carrier of amplitude A, `I_C,avg ≈ I_C0·(1 + (A/V_T)²/4)`: with `A = 20 mV` the average current rises by about 15 % before the bias network pushes back, and when the envelope varies at 1 kHz that increase varies with it.
2. The 1 kHz component of collector current times R_C (4.7 kΩ) gives the output: simulated **285 mV peak**, unfiltered.
3. Filter corner: `f_c = 1/(2π·1 kΩ·2.2 nF) = 72 kHz`. At 1 MHz the amplitude falls to `1/√(1 + (1 MHz/72 kHz)²) = 0.072` → 20 mV becomes about 1.4 mV.
4. Square-law rectification predicts the audio product to fall roughly as the square of the RF amplitude (about 190×); the simulated reduction is **42×** (285 → 6.8 mV) because the loaded stage compresses the unfiltered case. Use the simulated number as the design guide.

* **3. Tricky Points Top Companies Ask:**
- **Every junction detects RF:** op-amp inputs, ESD diodes and ADC front-ends all do it; "a 217 Hz buzz in the audio" is the classic GSM-burst symptom.
- **The signal can arrive on any wire:** an unshielded input cable, a long trace or a supply line is an antenna; the board can't tell RF from a signal once it reaches the junction.
- **Place the filter at the connector:** an RC or ferrite bead and a small capacitor to the ground plane at the entry point, not at the transistor; otherwise the trace between them radiates and picks up.
- **Bypass capacitors work for RF only if their leads and vias are short:** use 100 pF–1 nF with a 0402/0603 package and a via at the pad; the 100 nF part has a higher self-resonance impedance at hundreds of MHz.
- **Debug trick:** if the buzz disappears when you touch the base with a 1 nF capacitor to ground, it is RF pickup.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A junction is a diode detector: keep RF out of the base with an RC placed at the entry point.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 29](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_29.svg)
KiCad source: `schematics/kicad/q2_29.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: RF-modulated input and the demodulated 1 kHz output of a CE stage with and without a base RC filter](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_29.png)

**Key points (from the simulation):**

- 20 mV, 1 MHz carrier, 80 % AM at 1 kHz: **285.4 mV peak** of demodulated 1 kHz at the output.
- With 1 kΩ + 2.2 nF at the base: **6.81 mV peak** (42× smaller).

## Question 30: You need a cheap temperature sensor on a board and have one transistor and two current sources. Why does the *difference* of two V_BE values measure absolute temperature, and what do you read at 0, 25 and 125 °C?

* **Source & Skill Tag:** [1] §2.3.2 Consequences of the Ebers–Moll model (item C: V_BE tempco −2.1 mV/°C; k_BT/q is "PTAT", proportional to absolute temperature) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
One V_BE is a poor thermometer because it depends on the transistor's saturation current I_S as well as on temperature. But **two V_BE values at different current densities share the same I_S**, so it cancels in the difference: `ΔV_BE = (kT/q)·ln(I₁/I₂)`. With a 10:1 current ratio this is `(kT/q)·ln 10`, strictly proportional to absolute temperature. In the simulation (10 µA and 100 µA in the same transistor) **ΔV_BE = 54.20 mV at 0 °C, 59.16 mV at 25 °C and 79.00 mV at 125 °C**, equal to the formula to four digits, with a slope of **+0.1984 mV/°C**. Each individual V_BE falls by **2.03 mV/°C** (0.6410 V at 0 °C to 0.3876 V at 125 °C at 100 µA). The price of the ΔV_BE method is a small signal (0.2 mV per degree) that needs amplification and a well-defined current ratio.

* **2. Step-by-Step Calculation:**
1. `ΔV_BE = (kT/q)·ln(I₁/I₂)`; at 25 °C, `V_T = 25.69 mV`, so `25.69 mV × ln 10 = 59.15 mV` (simulated 59.16 mV).
2. Slope: `(k/q)·ln 10 = 0.08617 mV/K × 2.3026 = 0.1984 mV/K` (simulated +0.1984 mV/°C).
3. Read temperature: `T = ΔV_BE / 0.19841 mV/K`: `79.00 mV / 0.19841 = 398.2 K = 125.0 °C`; `54.20 mV → 273.2 K = 0.0 °C`.
4. V_BE tempco: `(0.6410 − 0.3876)/125 °C = 2.03 mV/°C`, a falling signal (CTAT).
5. Bring-up check of a part: two V_BE readings one decade apart should differ by 59–60 mV at room temperature.

* **3. Tricky Points Top Companies Ask:**
- **Current ratio accuracy:** a 1 % error in the ratio gives an error of `V_T × 0.01 = 0.26 mV` (about 1.3 °C), so the ratio must be defined by matched mirrors or resistors, not by two unrelated sources.
- **Base resistance and β:** series resistance adds `ΔI·r_bb` to the difference; use small collector currents and place the diode-connected transistor with low-ohmic leads.
- **Self-heating:** at 100 µA and 1 V the dissipation is 0.1 mW: negligible, unlike a power sensor.
- **Chip temperature sensors and bandgap references** use exactly this; the CTAT V_BE plus a scaled PTAT ΔV_BE gives a zero-temperature-coefficient reference of about 1.2 V.
- **Counterfeit or damaged device check:** a transistor whose V_BE difference per decade is far from 60 mV (large series resistance, leakage) is suspect.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**V_BE falls 2 mV/°C; ΔV_BE for a 10:1 current ratio rises 0.2 mV/°C and reads 59 mV at room temperature.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 30](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_30.svg)
KiCad source: `schematics/kicad/q2_30.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: V_BE at 10 µA and 100 µA versus temperature, and the difference compared with (kT/q) ln 10](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_30.png)

**Key points (from the simulation):**

- **ΔV_BE = 54.20 / 59.16 / 79.00 mV** at 0 / 25 / 125 °C; slope **+0.1984 mV/°C**.
- Single V_BE (100 µA): **0.6410 V → 0.3876 V**, **−2.03 mV/°C**.

## Topic reference — T2.6: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §2.3.1 | Improved transistor model: transconductance amplifier | 89–91 | Q2.26 |
| §2.3.2 | Consequences of the Ebers–Moll model: rules of thumb for transistor design (A. steepness of the curve; B. r_e and g_m; C. temperature dependence of V_BE) | 91–93 | Q2.26, Q2.27, Q2.28, Q2.29, Q2.30 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T2.7 CE Amplifier Revisited: Gain, Degeneration, Biasing for Stability

## Question 31: A grounded-emitter stage (R_C = 5 kΩ, +10 V, 1 mA) amplifies a triangle wave, and the output is a lopsided "barn roof". Why does the gain change along the waveform, and how much does a 225 Ω emitter resistor help?

* **Source & Skill Tag:** [1] §2.3.4 The common-emitter amplifier revisited (A. shortcomings of the grounded-emitter amplifier: nonlinearity; Figures 2.44–2.47) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The small-signal gain of a grounded-emitter stage is `−R_C/r_e = −V_drop/V_T`, where V_drop is the instantaneous voltage across R_C. As the output falls, the voltage across R_C grows, the collector current increases, r_e decreases and the gain rises; at the top of the swing the opposite happens. The simulation shows it: with a 15 mV triangle the output goes **1.04 V to 7.21 V** with an average gain of **206**, but the *local* gain is **139 near the top** (low I_C) and **320 near the bottom** (high I_C), more than a factor of two. Adding **225 Ω** of emitter resistance reduces the gain to an average of **19.5** and flattens it to **18.5 at the top and 20.4 at the bottom** (±5 %), so a 150 mV triangle is reproduced with an output of **1.97 to 7.83 V** that is almost straight. You lose a factor of 10 in gain and gain predictability and linearity in return.

* **2. Step-by-Step Calculation:**
1. Grounded emitter: `G = −I_C·R_C/V_T = −V_drop/V_T`. At V_C = 5 V, `5 V/25.7 mV ≈ 195` (simulated average 206).
2. Top of the swing (V_C ≈ 6.5 V, drop 3.5 V): `3.5/0.0257 ≈ 136` (simulated 139); bottom (V_C ≈ 1.8 V, drop 8.2 V): `8.2/0.0257 ≈ 319` (simulated 320).
3. With R_E = 225 Ω: `G = −R_C/(R_E + r_e) = −5000/(225 + 25.7) ≈ −19.9` (simulated average 19.5).
4. Nonlinearity is reduced by `r_e/(r_e + R_E) = 25.7/250 ≈ 10 %`: the local gain varies by `±5 %` instead of by a factor of 2.3.
5. Bias voltages: V_B = 0.6508 V without R_E, 0.8780 V with 225 Ω (the extra 0.227 V is the drop across R_E at 1 mA).

* **3. Tricky Points Top Companies Ask:**
- **Barn-roof signature:** the bottom of the output (high current) is compressed less than the top because the gain is highest there; recognise it on a scope as an asymmetric triangle.
- **Gain is traded for linearity and stability:** `G = R_C/(R_E + r_e)` depends on resistor ratios and is independent of β, temperature and I_C to the extent that R_E ≫ r_e.
- **A bypass capacitor restores gain but not linearity:** at signal frequencies the emitter bypassed to ground again leaves the full r_e in the circuit.
- **Distortion estimate:** `ΔG/G ≈ (ΔV_out/V_drop)·r_e/(r_e + R_E)`: for a 1 V swing across a 5 V drop, 20 % with no degeneration and about 2 % with it.
- **Output headroom:** with large gain, the output also clips against saturation (V_C → V_E) on the negative half.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Grounded-emitter gain = voltage across R_C / 25 mV: it changes with the signal, so degenerate or keep the swing tiny.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 31](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_31.svg)
KiCad source: `schematics/kicad/q2_31.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: collector voltage of a grounded-emitter stage and a 225 Ω degenerated stage driven by triangle waves, with local gains marked](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_31.png)

**Key points (from the simulation):**

- Grounded emitter, 15 mV triangle: output **1.04–7.21 V**, average gain **206**, local gain **139 (top) to 320 (bottom)**.
- With 225 Ω, 150 mV triangle: output **1.97–7.83 V**, average gain **19.5**, local **18.5 / 20.4**.

## Question 32: A grounded-emitter stage biased with a base divider is perfect at 25 °C, but the collector voltage wanders when the board warms up in the field. How far does it move, and how much does a bypassed 1 kΩ emitter resistor reduce the drift?

* **Source & Skill Tag:** [1] §2.3.5 Biasing the common-emitter amplifier (the temperature dependence of V_BE makes voltage-set bias useless; stable bias with an emitter resistor) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
V_BE falls about 2 mV for each °C, and a base divider does not compensate for that. In the simulation the divider (R1 trimmed to 261.5 kΩ so that V_C = 10.00 V at 25 °C) leaves a grounded-emitter stage with a collector at **13.61 V at 0 °C, 7.10 V at 45 °C and 4.96 V at 60 °C**: more than 3 V off at 0 °C and 2.9 V at 45 °C, enough to lose half the headroom, and it keeps going. The same stage with a **1 kΩ emitter resistor** (bypassed with a capacitor so that the gain is the same at signal frequencies) moves only from **11.07 V at 0 °C to 10.67 V at 25 °C and 10.11 V at 60 °C**: about **16 mV/°C instead of 145 mV/°C**, a 9× improvement. It is a perfect heat-gun / freeze-spray test: a circuit whose DC levels change visibly with a fingertip has a bias problem, not a signal problem.

* **2. Step-by-Step Calculation:**
1. Drift of the base-emitter voltage at fixed current: ≈ −2 mV/°C.
2. Grounded emitter, divider source resistance `R_B = 261.5k ‖ 10k ≈ 9.6 kΩ`: `ΔI_C/ΔT ≈ 2 mV/(r_e + R_B/β) = 2 mV/(26 Ω + 96 Ω) ≈ 16 µA/°C` → `ΔV_C = 16 µA × 10 kΩ ≈ 160 mV/°C` (simulated: `(13.61 − 10.00)/25 = 144 mV/°C` below 25 °C).
3. With 1 kΩ in the emitter: `ΔI_C/ΔT ≈ 2 mV/(1000 Ω + 96 Ω + 26 Ω) ≈ 1.8 µA/°C` → `≈ 18 mV/°C` (simulated `(11.07 − 10.11)/60 = 16 mV/°C`).
4. Rule of thumb for how much resistance: make the drop across the emitter resistor at least about one-tenth of the supply drop across R_C (here 1 V vs 10 V); the larger the drop, the lower the drift but the less the output swing.

* **3. Tricky Points Top Companies Ask:**
- **The divider helps by its own source resistance:** a high-impedance divider acts partly as current bias, which is why the simulated drift (1.4 %/°C) is less than the 9 %/°C that a stiff base-voltage source would give.
- **Quantify before the thermal chamber:** the DC voltage change per °C is `R_C·ΔV_BE/(R_E + r_e + R_B/β)`.
- **Self-heating counts:** a power stage that warms itself can shift its own bias; the base resistors should come from the same thermal environment.
- **Compensation alternative:** a second transistor with a matched V_BE (Q2.5-style compensation) in the bias path cancels the drift to first order; not covered by this question.
- **Check at the corners:** specify the quiescent V_C over the full operating temperature, not just at 25 °C.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A fixed base voltage drifts the collector current ~2 mV/°C ÷ (R_E + r_e + R_B/β): the emitter resistor is the lever.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 32](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_32.svg)
KiCad source: `schematics/kicad/q2_32.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: quiescent collector voltage versus temperature for a grounded-emitter stage and a stage with a bypassed 1 kΩ emitter resistor](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_32.png)

**Key points (from the simulation):**

- Grounded emitter: **13.61 V (0 °C), 10.00 V (25 °C), 7.10 V (45 °C), 4.96 V (60 °C)**.
- With 1 kΩ bypassed R_E: **11.07 V, 10.67 V, 10.11 V (60 °C)**.

## Question 33: Design a common-emitter stage with a gain of about 50 at 1 mA from +20 V, with a stable bias and a flat response from 20 Hz to 20 kHz. How do you split the emitter resistor, and where does the gain curve roll off?

* **Source & Skill Tag:** [1] §2.3.5 Biasing the common-emitter amplifier (gain-of-50 stage with a split emitter resistor, Figures 2.49–2.50) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Use two emitter resistors in series. The **unbypassed** one sets the signal gain, `G ≈ R_C/(r_e + R_E1)`; the **bypassed** one provides the DC drop needed for a stable bias but disappears at signal frequencies. With R_C = 10 kΩ, **R_E1 = 180 Ω, R_E2 = 820 Ω** bypassed by **100 µF** and a 110 k/10 k base divider, the simulation gives a quiescent **V_C = 10.67 V** (mid-supply) and a **mid-band gain of 47.3 (33.5 dB)** at 10 kHz. The response is **−3 dB at 10.8 Hz** (the bypass capacitor) and at **3.3 MHz** (the transistor's capacitances, Miller effect, T2.12). At 1 Hz the gain has dropped to **4.5** because the bypass no longer helps, and (with the input coupling capacitor) the stage is nearly an unbypassed 1 kΩ degenerated stage.

* **2. Step-by-Step Calculation:**
1. Bias: `V_B ≈ 1.59 V`, `V_E ≈ 0.94 V`, `I_C ≈ 0.93 mA`, `V_C = 20 − 9.3 = 10.67 V` (the same operating point as Q2.25).
2. Signal gain: `r_e = 25.7 mV/0.933 mA = 27.5 Ω`; `G = 10 kΩ/(180 Ω + 27.5 Ω) = 48.2` (simulated 47.3).
3. Low-frequency corner: the bypass capacitor sees `R_E2 ‖ (R_E1 + r_e) = 820 ‖ 207.5 ≈ 165 Ω`; `f = 1/(2π × 165 Ω × 100 µF) = 9.6 Hz` (simulated 10.8 Hz).
4. DC gain with the bypass open: `R_C/(R_E1 + R_E2 + r_e) = 10 kΩ/1.0275 kΩ ≈ 9.7` (the plot shows the gain tending toward about 10 at low frequency).
5. Input impedance at mid-band: `β(r_e + R_E1) ≈ 100 × 207 Ω = 21 kΩ`, in parallel with the divider (9.6 kΩ): about 6.6 kΩ.

* **3. Tricky Points Top Companies Ask:**
- **Gain comes from R_C and R_E1 only:** R_E2 sets the bias stability (Q2.32) and does not affect the mid-band gain; change R_E1 to change the gain.
- **The bypass cap must be low impedance compared with R_E1 + r_e, not compared with R_E2:** choose it for the lowest frequency of interest.
- **The gain isn't exactly 50:** it depends on r_e, which depends on I_C. For a precise gain use more degeneration and more voltage gain in later stages with feedback (T2.13).
- **Upper corner:** the high gain stage drives its own Miller capacitance, so the bandwidth shrinks as the gain rises (gain × bandwidth is roughly constant).
- **Electrolytic polarity and ESR:** the bypass capacitor is an electrolytic part; observe its polarity (emitter at a positive DC level) and expect its ESR to limit the effectiveness at high frequency.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Gain = R_C / (r_e + unbypassed R_E); bias stability = the bypassed part. Corner at 1/(2π·C_E·[R_E2 ‖ (R_E1 + r_e)]).**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 33](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_33.svg)
KiCad source: `schematics/kicad/q2_33.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: frequency response of a gain-of-50 common-emitter stage with a split, partially bypassed emitter resistor](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_33.png)

**Key points (from the simulation):**

- Quiescent **V_C = 10.67 V**; mid-band gain **47.3 (33.5 dB)**.
- **−3 dB at 10.8 Hz and at 3.3 MHz**; gain at 1 Hz is **4.5**.

## Question 34: A sensor amplifier runs straight from a Li-ion cell, which falls from 4.2 V (full) to 3.0 V (empty). Why does a divider-biased stage lose its bias across that range, and how does collector-to-base feedback bias do better?

* **Source & Skill Tag:** [1] §2.3.5 Biasing the common-emitter amplifier (C. feedback at dc, Figure 2.53) | Power Electronics & BMS
* **1. Direct Answer:**
A base divider makes the base voltage proportional to the battery voltage, but the collector current depends *exponentially* on V_BE, so the current changes by a large factor over the battery range. In the simulation (R_C = 3 kΩ, β = 150) the **divider-biased stage (39 k/10 k, 220 Ω emitter)** has a collector voltage of **2.73 V at 3.0 V, 2.33 V at 3.7 V and 1.87 V at 4.2 V**: near empty it is almost cut off (only 0.27 V below the battery, about 0.09 mA), near full it draws about 0.78 mA. With **collector-to-base feedback bias (R_F = 220 kΩ)** the collector sits at **1.40, 1.63 and 1.80 V**: it follows the battery, and the current changes by only 1.5× (0.53 → 0.80 mA). The price is that the same feedback acts at signal frequencies and lowers the input impedance.

* **2. Step-by-Step Calculation:**
1. Divider: `V_B = V_bat × 10/49 = 0.61 V` at 3.0 V (less than a V_BE, so the transistor is almost off) and 0.86 V at 4.2 V.
2. Collector currents from the printed voltages: divider `(3.0 − 2.73)/3 kΩ = 0.09 mA`, `(3.7 − 2.33)/3 kΩ = 0.46 mA`, `(4.2 − 1.87)/3 kΩ = 0.78 mA`: about 9×.
3. Feedback bias: `V_C = V_BE + I_B·R_F`. A rising battery voltage raises I_C, which lowers V_C relative to the battery and reduces the base current: the collector settles at 1.40 / 1.63 / 1.80 V, currents `0.53 / 0.69 / 0.80 mA`.
4. Signal impact: the feedback resistor, seen from the base, behaves as `R_F/(1 + G)`: with a gain of about 100 only a few kΩ (use an emitter resistor or split R_F with a capacitor to ground if you need high input impedance).

* **3. Tricky Points Top Companies Ask:**
- **Bias is a battery-range problem:** specify performance at both 3.0 V and 4.2 V (and for the load-sag voltage), not at nominal 3.7 V.
- **Feedback bias lowers headroom and distorts the symmetry:** the collector sits near V_bat/2 minus a small amount; the available swing shrinks with the battery.
- **A regulated rail avoids all this:** an LDO or a reference-derived bias gives the analog stage a stable supply; use it when the battery range is wide and the stage must keep its gain.
- **A BMS cut-off at 3.0 V doesn't guarantee the circuit works at 3.0 V:** check the analog front end at the lowest voltage the cells reach under load.
- **Current in the stage = battery drain:** for µA-class designs, the stage's quiescent current at 4.2 V matters for runtime.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Divider bias follows V_bat exponentially; feedback bias follows V_bat linearly: use feedback (or a regulator) on a battery.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 34](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_34.svg)
KiCad source: `schematics/kicad/q2_34.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: quiescent collector voltage versus battery voltage for a divider-biased stage and a collector-feedback-biased stage](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_34.png)

**Key points (from the simulation):**

- Divider bias: **2.73 / 2.33 / 1.87 V** at 3.0 / 3.7 / 4.2 V.
- Feedback bias (220 kΩ): **1.40 / 1.63 / 1.80 V**.

## Question 35: The emitter bypass capacitor of a gain-of-50 stage is returned to a ground trace shared with a noisy digital load, and the output now carries a noise square wave. How big is it, and what does the star-ground fix change?

* **Source & Skill Tag:** [1] §2.3.5 Biasing the common-emitter amplifier (the emitter bypass capacitor; gain-of-50 stage, Figure 2.50) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
At signal frequencies the bypass capacitor ties the emitter to the node it is returned to. If that node moves (a voltage drop on a shared ground trace) the emitter moves with it, and since the base is referenced to the quiet ground, the transistor sees that motion as an **input signal**. In the simulation, **4 mV p-p of 10 kHz ground noise** produces **134 mV p-p at the collector** when C_E is returned through the shared trace: the noise is amplified **33×** (10 kHz gain 32.8). With the capacitor returned to the stage's own (input) ground, the output stays flat at **2.06 mV p-p** residual in the same simulation. The stage's quiescent V_C is **10.67 V** in both cases. The fix is a layout rule: **the bypass capacitor, the base divider and the signal source share one local ground point**, and the noisy return current goes elsewhere.

* **2. Step-by-Step Calculation:**
1. Ground drop: for example 10 mΩ of trace carrying a 0.4 A digital current step gives `0.4 A × 10 mΩ = 4 mV`.
2. Gain from emitter-node motion: `G = R_C/(r_e + R_E1 + R_B/β)`, where `R_B = 110k ‖ 10k = 9.2 kΩ` is the source resistance seen at the base: `10 kΩ/(27.5 + 180 + 92) ≈ 33` (simulated 32.8).
3. Output noise: `4 mV p-p × 33 ≈ 132 mV p-p` (simulated 134 mV p-p).
4. Star return: no ground-noise voltage appears between the base reference and the emitter, so the noise gain falls to nearly zero (simulated 2.06 mV p-p residual; the trace is a flat line on the plot).

* **3. Tricky Points Top Companies Ask:**
- **Which node is "ground" for the capacitor matters:** a decoupling or bypass capacitor works only relative to its return; a capacitor to a noisy node injects that noise.
- **The same holds on op-amp and ADC circuits:** the reference of the input and of the bypass must be one node.
- **Use the ground plane and keep digital return currents away from the analog corner:** partition the board, or route the return path so the high-current loop does not cross the analog area.
- **Resistance, not just inductance:** at 10 kHz the 10 mΩ of a thin trace dominates the 10 nH of its inductance (0.6 mΩ); at tens of MHz the inductance takes over.
- **Debug:** scope the output with the input shorted; if the noise follows the digital activity, put a probe between the analog reference and the bypass return, and look for a millivolt-level step.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Return the emitter bypass to the same ground as the input: any voltage between them is amplified as a signal.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 35](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_35.svg)
KiCad source: `schematics/kicad/q2_35.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: ground-trace noise and the collector noise of a gain-of-50 stage with the bypass capacitor returned through the shared trace or to the input ground](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_35.png)

**Key points (from the simulation):**

- **4 mV p-p** ground noise → **134 mV p-p** at the output (gain **32.8** at 10 kHz).
- Star return: **2.06 mV p-p** residual; quiescent **V_C = 10.67 V**.

## Topic reference — T2.7: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §2.3.4 | The common-emitter amplifier revisited (A. shortcomings of the grounded-emitter amplifier; B. emitter resistor as feedback) | 93–96 | Q2.31 |
| §2.3.5 | Biasing the common-emitter amplifier (A. a gain-of-50 stage; B. compensated V_BE biasing; C. feedback at dc) | 96–99 | Q2.32, Q2.33, Q2.34, Q2.35 |
| §2.3.6 | An aside: the perfect transistor | 99–100 | background |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T2.8 Current Mirrors

## Question 36: Program a 1 mA current with a 14.4 kΩ resistor from +15 V and copy it with a two-transistor NPN mirror. How accurate is the copy, and how does it change with the output voltage?

* **Source & Skill Tag:** [1] §2.3.7 Current mirrors (matched base-emitter biasing, programming with a resistor, Figure 2.58) and A. Current-mirror limitations due to the Early effect | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Tie the collector of Q1 to its own base (a diode-connected transistor) and connect its base to the base of an identical Q2: both transistors then have the same V_BE, so they carry the same collector current. A resistor from the supply sets the programming current: `I_P = (15 V − 0.65 V)/14.4 kΩ = 0.9965 mA` (simulated, with V_B = 0.650 V). The copy is good but not perfect. With a plain 1:1 mirror and a typical Early voltage of 74 V the output current is **0.9816 mA at 1 V, 1.0344 mA at 5 V, 1.1004 mA at 10 V and 1.1664 mA at 15 V**: a rise of **18.8 %** from 1 V to 15 V, i.e. an output resistance of **76 kΩ**. The output stays a current source down to about **0.15 V** (0.972 mA at 0.3 V), because there is no emitter resistor to eat compliance. The reason for the slope is that Q1's collector sits at one V_BE while Q2's collector is free to move, and the collector current rises with V_CE (Early effect).

* **2. Step-by-Step Calculation:**
1. Programming: `I_P = (V_CC − V_BE)/R = (15 − 0.65)/14.4 k = 0.9965 mA`.
2. Both transistors have the same V_BE → `I_out ≈ I_P` at equal collector voltages. The base currents (about 2·I_P/β = 2 %) are taken from the programming current, which lowers the copy by about 2 %.
3. Early effect: `I_C ∝ (1 + V_CE/V_A)`. At V_out = 5 V: `(1 + 5/74)/(1 + 0.65/74) = 1.058`; subtract the 2 % base-current loss: `≈ 1.038`, matching the simulated 1.0344/0.9965 = 1.038.
4. Output resistance: `r_out ≈ V_A/I_C = 74 V/1 mA = 74 kΩ` (simulated 76 kΩ: `10 V/(1.1664 − 1.0344) mA`).
5. Compliance: the output must stay above V_CE(sat) ≈ 0.1–0.2 V (simulated 0.15 V).

* **3. Tricky Points Top Companies Ask:**
- **The two transistors must match:** use a monolithic dual pair or two transistors from the same reel placed together (Q2.39); different types or different I_S change the ratio directly (Q2.40).
- **Base-current error:** the copy is low by `2/(β+2)`, which is a few percent at β = 100 and large for low-β devices (Q2.38).
- **Programming resistor accuracy sets absolute current:** the mirror copies; it does not regulate. `I_P` depends on the supply, so a supply change of 10 % changes the output by about 10 %.
- **Better than a resistor-biased sink at compliance:** the mirror reaches within a few tenths of a volt of the supply.
- **Interview line:** "A mirror copies currents, not sets them; its error is Early, β and temperature."

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Same V_BE, same current; copy error ≈ 2/β plus V_CE/V_A.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 36](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_36.svg)
KiCad source: `schematics/kicad/q2_36.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: output current of a simple NPN current mirror versus output voltage, with the programming current and the saturation edge marked](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_36.png)

**Key points (from the simulation):**

- Programming current **0.9965 mA** (V_B = 0.650 V).
- Output **0.9816 / 1.0344 / 1.1004 / 1.1664 mA** at 1 / 5 / 10 / 15 V: **+18.8 %**, **r_out = 76 kΩ**.
- Stays a current source down to **0.15 V**.

## Question 37: A battery-powered board must drive a 4 mA indicator LED but a controller pin provides a 1 mA programming current. How do unbalanced emitter resistors turn the mirror into a 1:4 current multiplier, and why does the ratio only hold near the design current?

* **Source & Skill Tag:** [1] §2.3.7 Current mirrors (unbalanced emitter resistors set the ratio; Figures 2.61 and 2.62: ΔV_BE for unequal currents) | Power Electronics & BMS
* **1. Direct Answer:**
Put a resistor in each emitter and make them unequal: `R_E1 = 1 kΩ`, `R_E2 = 250 Ω`. The mirror forces the voltage drops `I_C1·R_E1 + V_BE1 = I_C2·R_E2 + V_BE2` to be equal, so `I_C2/I_C1 ≈ R_E1/R_E2 = 4` as long as the resistor drops are much larger than the *difference* of V_BE values. In the simulation (supply 12 V, load node at 3 V) the ratio is **3.68 at I_P = 1 mA**: the output is 3.68 mA, 8 % below the ideal 4, because Q2 carries a higher current and therefore has a higher V_BE (`ΔV_BE = V_T·ln(I₂/I₁)`, about 34 mV out of the 0.98 V across R_E1). The ratio gets worse at lower currents (**2.77 at 100 µA, 1.80 at 30 µA**) where the resistor drops shrink to the same size as the V_BE difference, and improves at higher currents (**3.74 at 2 mA**). The plain 1:1 mirror has a ratio of **0.98** over the whole range. Design the ratio for the programming current you really use, and trim R_E2 for the exact current.

* **2. Step-by-Step Calculation:**
1. Voltage balance: `I₁R_E1 + V_BE1 = I₂R_E2 + V_BE2`, so `I₂ = (I₁R_E1 − ΔV_BE)/R_E2` with `ΔV_BE = V_T·ln(I₂/I₁)`.
2. At 1 mA: `I₁R_E1 ≈ 0.98 V`, `ΔV_BE ≈ 25.7 mV × ln(3.7) = 34 mV` → `I₂ ≈ (0.98 − 0.034)/250 Ω = 3.8 mA` (simulated 3.68 mA).
3. At 100 µA: `I₁R_E1 ≈ 0.098 V`, `ΔV_BE ≈ 25.7 mV × ln(2.8) = 26 mV` → `I₂ ≈ (0.098 − 0.026)/250 = 0.29 mA` (simulated 0.277 mA, ratio 2.77).
4. At 30 µA: `0.029 − 0.015 = 0.014 V` → `I₂ ≈ 56 µA` (simulated 1.80 × 30 µA ≈ 54 µA).
5. Power budget: an indicator LED at 4 mA from 3.3 V costs 13 mW; the 1 mA programming current costs 3.3 mW of the same battery.

* **3. Tricky Points Top Companies Ask:**
- **"Matched" transistors and 1 % resistors:** the ratio depends on R_E1/R_E2 and on the V_BE difference, which varies with temperature (about 0.25 mV per percent at 25 °C).
- **Do not use the ratio over a wide programming range:** the ratio of the 1:1 mirror is independent of current, the resistor-ratio mirror is not (the plot).
- **Output compliance shrinks by the emitter drop:** here the LED node must stay above about 1.1 V (R_E2 drop 0.9 V plus V_CE(sat)).
- **Alternative for large ratios:** use several parallel output transistors (area ratio), whose V_BE differs by the same ΔV_BE but without emitter resistors.
- **Battery-powered designs:** a current-ratio mirror lets a microcontroller output at 1 mA drive a 4 mA LED while the LED current is set by a resistor rather than by supply voltage.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Ratio ≈ R_E1/R_E2, corrected by ΔV_BE = 26 mV × ln(ratio); keep the emitter drops ≥ 0.5 V.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 37](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_37.svg)
KiCad source: `schematics/kicad/q2_37.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: output-to-programming current ratio versus programming current for a 1:4 emitter-resistor mirror and a plain 1:1 mirror](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_37.png)

**Key points (from the simulation):**

- 1:4 mirror ratio: **1.80 / 2.77 / 3.68 / 3.74** at 30 µA / 100 µA / 1 mA / 2 mA.
- Plain 1:1 mirror: **0.98** over the whole range.

## Question 38: The simple mirror's output current changes by 19 % over the output voltage range and by tens of percent for low-β transistors. What does the Wilson mirror do about it?

* **Source & Skill Tag:** [1] §2.3.7 Current mirrors, B. Wilson mirror (Figure 2.61: Q3 holds Q1's collector fixed and cancels the base-current error) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The Wilson mirror adds a third transistor Q3 in the output path: Q3 passes the output current to the load and holds the collector of Q1 at a constant two V_BE drops, so **both current-setting transistors (Q1 and Q2) run at fixed collector voltage** and the Early effect no longer moves the current. The base current of Q3 (about the same size as the base currents of Q1 and Q2 that the simple mirror loses) is taken from the programming current in such a way that the errors cancel. In the simulation with β = 100: the simple mirror's output changes by **+18.8 % from 1 V to 15 V** (0.9850 → 1.1705 of the programming current), the Wilson mirror's by only **+0.33 % from 2 V to 15 V** (0.9881 → 0.9913). With a poor β of 10 the simple mirror is **11.8 % low** and the Wilson mirror only **1.6 % low**. The price is more compliance voltage: the Wilson output needs about **0.8 V** above ground (a V_BE plus a V_CE(sat)), versus 0.15 V for the simple mirror.

* **2. Step-by-Step Calculation:**
1. Simple mirror error from base currents: `I_out/I_P = 1/(1 + 2/β)`: β = 10 → 0.833; β = 100 → 0.980.
2. Wilson mirror error: `I_out/I_P ≈ 1 − 2/(β² + 2β)`: β = 10 → 0.983 (simulated 0.9843), β = 100 → 0.9998 (simulated 0.992: Q1's collector sits at two V_BE, Q2's at one, and that 0.65 V difference in V_CE costs `0.65 V/74 V ≈ 0.9 %` through the Early effect).
3. Output resistance: the simple mirror has `r_o ≈ V_A/I = 74 kΩ`; the Wilson mirror raises it by about `β/2`, which is why its curve is flat.
4. Compliance: `V_out(min) = V_BE(Q2) + V_CE(sat) ≈ 0.65 + 0.15 = 0.8 V`.

* **3. Tricky Points Top Companies Ask:**
- **Q3 doesn't have to match Q1 and Q2:** if it has the same β you get the exact base-current cancellation, otherwise only the Early-effect cancellation.
- **The Wilson mirror is a feedback circuit:** it can oscillate with a capacitive load at high frequency; a small capacitor in the loop or a series resistor helps.
- **Emitter resistors** (about 100 mV of drop) reduce errors from V_BE mismatch in either type.
- **Cascode alternative:** a cascode mirror gives the same output resistance, but the programming node sits at 2 V_BE instead of one, which spoils the matching.
- **Where it matters:** current-source loads of high-gain stages and bias distribution in discrete analog designs.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Simple mirror: error 2/β and a 74 kΩ slope. Wilson: error 2/β², slope β/2 times flatter, 0.7 V more compliance.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 38](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_38.svg)
KiCad source: `schematics/kicad/q2_38.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: output-current error versus β and versus output voltage for a simple and a Wilson current mirror](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_38.png)

**Key points (from the simulation):**

- β = 100: simple **+18.8 %** from 1 to 15 V; Wilson **+0.33 %** from 2 to 15 V.
- β = 10 error at 5 V: simple **−11.8 %**, Wilson **−1.6 %**.

## Question 39: The two transistors of a discrete current mirror are placed 2 cm apart and the output transistor runs warmer. How much does a few kelvin of temperature difference change the output current, and how do you prevent it in layout?

* **Source & Skill Tag:** [1] §2.3.7 Current mirrors (matched transistors, monolithic duals; Figure 2.62: current ratio set by the difference of base-emitter voltages) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
A mirror relies on both transistors having the same V_BE for the same current, and V_BE moves by about 2 mV/°C. If Q2 is warmer than Q1 by ΔT, its V_BE at the shared base voltage is lower, so its current rises. In the simulation of a plain 1:1 mirror with Q2 warmer than Q1: **+7.2 % per kelvin near 0 K** and **×1.38 at 5 K, ×1.95 at 10 K** (the effect compounds exponentially). The same mirror with **1 kΩ emitter resistors** (1 V drop at 1 mA) changes by only **0.17 % per kelvin** and **+1.7 % at 10 K**, because the resistor drop is large compared with the V_BE shift. Self-heating is enough to cause this: if Q2 dissipates 10 V × 1 mA = 10 mW in a package with about 300 K/W, it warms about 3 K and the plain mirror gives about 22 % more current than programmed, while Q1 (0.65 mW) stays almost cold. Cure it in layout: use a **dual transistor in one package**, place the pair touching, keep power parts away, and add emitter resistors.

* **2. Step-by-Step Calculation:**
1. Temperature effect: `ΔI/I ≈ ΔT × 2 mV/K / V_T ≈ 8 %/K` (simulated 7.2 %/K, because the model's V_BE tempco is a little smaller).
2. Compound: `1.072^10 = 2.0` (simulated ×1.95 at 10 K).
3. With emitter resistors: the effective loop factor is `V_T/(V_T + I·R_E) = 25.7 mV/(25.7 mV + 1 V) = 0.025`, so `7.2 %/K × 0.025 = 0.18 %/K` (simulated 0.17 %/K).
4. Self-heating example (typical figure, not a data-sheet value): `ΔT = P·θ = 10 mW × 300 K/W = 3 K` → `1.072³ = +23 %`.
5. Matching device: a dual transistor in one package tracks within a fraction of a kelvin: `ΔV_BE` mismatch of 1 mV corresponds to 4 % of current.

* **3. Tricky Points Top Companies Ask:**
- **Package choice is the cheapest cure:** a dual NPN/PNP pair in one SOT-363 costs little and guarantees thermal coupling and matched I_S.
- **Place the mirror away from heat sources and airflow gradients:** a hot regulator 2 cm away causes a gradient bigger than the device self-heating.
- **The warm transistor should be the one with the lower power:** put the high-dissipation transistor (output) and the programming transistor in thermal contact (a common copper pour under both).
- **Positive thermal feedback:** an output transistor that warms the programming transistor reinforces the effect; keep the ΔT small and the emitter drops ≥ 0.3 V.
- **Test it:** freeze spray on one transistor and measure the output current; a change of several percent means thermal mismatch.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**One kelvin between mirror transistors = 7–8 % current error; emitter resistors or one package fix it.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 39](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_39.svg)
KiCad source: `schematics/kicad/q2_39.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: output-current ratio of a plain mirror and of a mirror with 1 kΩ emitter resistors when the output transistor is warmer by 0 to 10 K](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_39.png)

**Key points (from the simulation):**

- Plain mirror: **+7.2 %/K**; **×1.38 at 5 K, ×1.95 at 10 K**.
- With 1 kΩ emitter resistors: **+0.17 %/K**, **+1.7 % at 10 K**.

## Question 40: A new board's current mirror should output 1 mA but measures wrong. Which faults give which readings of V_B, programming current and output current?

* **Source & Skill Tag:** [1] §2.3.7 Current mirrors (programming with a resistor, V_B one diode drop below the rail; Figures 2.55 and 2.58) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Measure three things with a DMM: the base voltage V_B (should be one diode drop, about **0.65 V**), the programming current (voltage across R_P) and the output current. The **good board** reads **V_B 0.650 V, I_P 0.9965 mA, I_out 1.034 mA** (load at 5 V; the 3.8 % excess is the Early effect, Q2.36). Fault signatures from the simulation: **R_P ten times too large** (144 k): V_B 0.591 V, both currents **0.10 mA**; **Q2 base trace open** or **Q2 emitter open**: V_B and I_P normal, but **I_out = 0**; **Q1 collector-emitter short**: V_B = **0.001 V**, I_P rises to 1.04 mA (only R_P limits it) and I_out = 0; **a different Q2** (I_S twice as large): V_B and I_P normal, but **I_out = 2.05 mA**; **load node pulled to 0.1 V**: Q2 saturates and **I_out falls to 0.91 mA**. Programming current normal and output wrong means the problem is on the output side; V_B wrong means the programming side.

* **2. Step-by-Step Calculation:**
1. Good: `I_P = (15 − 0.65)/14.4 kΩ = 0.9965 mA`; `I_out = I_P·1.038` (Early at 5 V).
2. R_P × 10: `(15 − 0.59)/144 kΩ = 0.100 mA`, V_B is lower (0.59 V) because V_BE falls 59 mV per decade of current.
3. Q2 open (base or emitter): the programming side is unaffected → `I_P` normal, `I_out = 0`.
4. Q1 short: `I_P = 15 V/14.4 kΩ = 1.04 mA`, V_B = 0.
5. Different Q2 (I_S × 2): `I_out = I_P × 2` = 2 mA (simulated 2.05 mA).
6. Load too low: Q2 saturates at V_CE < 0.2 V, so the current falls 9 % at 0.1 V (simulated 0.91 mA).

* **3. Tricky Points Top Companies Ask:**
- **Use the right order:** V_B first (is Q1 a diode?), then I_P, then I_out and the load voltage.
- **A DMM in series changes the circuit:** measure currents as voltage drops across known resistors where you can.
- **I_out twice the expected value** is nearly always a wrong part (a different transistor type or a larger-area device), not a layout fault.
- **Output current falls only when the load node is near ground:** check the compliance before suspecting the mirror.
- **Thermal and Early errors are small:** a few percent excess is normal; a factor of two or zero is a fault.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**V_B ≈ 0.65 V and I_P right → the programming half is fine; then compare I_out to I_P: 0 = open, 2× = wrong part, low = compliance.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 40](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_40.svg)
KiCad source: `schematics/kicad/q2_40.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: programming and output currents of a current mirror for the good board and six common faults](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_40.png)

**Key points (from the simulation):**

- Good board: **V_B 0.650 V, I_P 0.9965 mA, I_out 1.034 mA**.
- Open Q2 base/emitter: **I_out = 0**; wrong Q2 (I_S × 2): **2.05 mA**; load at 0.1 V: **0.91 mA**.

## Topic reference — T2.8: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §2.3.7 | Current mirrors (A. limitations due to the Early effect; B. Wilson mirror) | 101–102 | Q2.36, Q2.37, Q2.38, Q2.39, Q2.40 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T2.9 Differential Amplifiers (Long-Tailed Pair), CMRR

## Question 41: A long-tailed pair runs from ±5 V with a 22 kΩ tail resistor, R_C = 25 kΩ and 1 kΩ in each emitter. What are its differential gain, common-mode gain and CMRR?

* **Source & Skill Tag:** [1] §2.3.8 Differential amplifiers (gain formulas and the worked example, Figures 2.63–2.64) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The pair amplifies the **difference** of the two base voltages and largely ignores what they do together. For a differential input the common emitter node stays still, so each side is a degenerated common-emitter stage sharing the signal: `G_diff = R_C/(2(R_E + r_e))`. For a common-mode input both emitters move together and the tail resistor looks twice as large to each side: `G_CM = −R_C/(2R_1 + R_E + r_e)`. With 100 µA per side (r_e ≈ 257 Ω) the theory gives 9.94 and −0.552. The simulation measures **G_diff = 9.85** and **G_CM = −0.550**, a **CMRR of 17.9 (25.1 dB)**, with the output resting at **2.55 V** (about half of +5 V). A CMRR of 18 is poor: a resistor tail is only a starting point.

* **2. Step-by-Step Calculation:**
1. Tail current: `I_tail = (5 V − 0.65 V)/22 kΩ ≈ 198 µA` → about 100 µA per side, `r_e = 25.7 mV/0.1 mA = 257 Ω`.
2. `G_diff = 25 kΩ/(2 × (1 kΩ + 257 Ω)) = 9.94` (simulated 9.85).
3. `G_CM = 25 kΩ/(2 × 22 kΩ + 1 kΩ + 257 Ω) = 0.552` (simulated 0.550).
4. `CMRR ≈ R_1/(R_E + r_e) = 22 k/1.257 k = 17.5` → about 25 dB.
5. Output quiescent: `5 V − 25 kΩ × 99 µA ≈ 2.5 V`.

* **3. Tricky Points Top Companies Ask:**
- **Collector resistor only where you take the output:** Q1's collector can go straight to the rail when the output is single-ended.
- **The factor of two:** the differential input splits between the two bases, which is why `G_diff` has a 2 in the denominator.
- **Emitter resistors trade gain for linearity and input impedance:** without the 1 kΩ resistors the gain rises to about 50 and the linear input range shrinks to tens of millivolts (Q2.44).
- **Input bias path is mandatory:** with AC coupling add resistors from each base to ground.
- **Reverse base-emitter limit:** more than about 6 V of differential input can break down and degrade the junctions.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Differential gain = R_C/2(R_E + r_e); common-mode gain = R_C/2R_tail: make the tail huge.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 41](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_41.svg)
KiCad source: `schematics/kicad/q2_41.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: output of a long-tailed pair for a differential input and for a common-mode input](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_41.png)

**Key points (from the simulation):**

- **G_diff = 9.85** (theory 9.94), **G_CM = 0.550** (theory 0.552).
- **CMRR = 17.9 (25.1 dB)**; output rests at **2.55 V**.

## Question 42: The same pair needs a far better common-mode rejection. What does replacing the 22 kΩ tail by a 200 µA current source buy, and what does it cost in common-mode input range?

* **Source & Skill Tag:** [1] §2.3.8 Differential amplifiers, A. Biasing with a current source (Figure 2.65) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The common-mode gain is set by the impedance of the tail: `G_CM ≈ R_C/2R_tail`. A transistor current source has an output resistance of hundreds of kilohms instead of 22 kΩ, so the common-mode gain almost disappears. In the simulation the differential gain stays the same (**10.01**) while the common-mode gain drops from 0.550 to **0.0012**: CMRR goes from 18 to **8416 (78.5 dB)**. The cost is **headroom**: the source needs voltage across it, so the common-mode input range is limited to about **−3.54 V to +2.84 V** on ±5 V supplies. Below that the current source saturates; above it the transistor with the collector resistor saturates.

* **2. Step-by-Step Calculation:**
1. Early resistance of the source: `r_o ≈ V_A/I = 100 V/0.2 mA = 500 kΩ` (its emitter resistor raises this further).
2. Expected `G_CM ≈ 25 kΩ/(2 × several MΩ)`: of the order of 0.001 (simulated 0.0012).
3. `CMRR = G_diff/G_CM = 10.01/0.0012 ≈ 8400` → `20·log₁₀(8416) = 78.5 dB`.
4. Bottom of the range: the tail source needs its collector above `V_B3 − 0.5 V ≈ −4.2 V`, plus a V_BE of the input pair: input ≈ −3.5 V.
5. Top: the collector of Q2 rests at 2.36 V (simulated), so the input must stay below about `2.36 V + 0.4 V`.

* **3. Tricky Points Top Companies Ask:**
- **The DC sweep of both inputs together is the cleanest test:** the output should be flat; its slope is the common-mode gain (−0.55 with the resistor, −0.001 with the source).
- **CMRR falls with frequency:** capacitance at the tail node bypasses the source impedance; check CMRR at the frequency of the noise, not only at DC.
- **Temperature:** the tail current varies with V_BE of the source, which also changes the transconductance of the pair.
- **Matched devices matter:** with real mismatch, CMRR is limited by symmetry long before the tail's impedance (Q2.43).
- **Rail-to-rail inputs** need a different topology (complementary pairs or FET followers); a single NPN pair never reaches the negative rail.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A current source in the tail buys CMRR at the price of a volt or so of common-mode range.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 42](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_42.svg)
KiCad source: `schematics/kicad/q2_42.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: DC output of a pair versus common-mode voltage with a resistor tail and with a current-source tail](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_42.png)

**Key points (from the simulation):**

- Common-mode gain **0.550 → 0.0012**; CMRR **18 → 8416 (78.5 dB)**.
- Common-mode range with the source: **−3.54 V to +2.84 V**.

## Question 43: A differential pair takes its output between the two collectors and the lines carry 1 V of common-mode noise. How much does a mismatch between the collector resistors cost in CMRR, and why does layout symmetry matter?

* **Source & Skill Tag:** [1] §2.3.8 Differential amplifiers (differential output, common-mode rejection) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
With a perfectly symmetrical pair a common-mode signal appears equally on both collectors and **cancels in the difference**. Any asymmetry (resistors, transistors, or the parasitics of unequal traces) turns part of the common-mode signal into a differential one that can no longer be separated from the wanted signal. In the simulation (differential gain about 20, 1 V common-mode at 1 kHz) the CMRR of the differential output with the **22 kΩ tail** is **91.1 / 77.1 / 71.1 / 65.1 / 57.1 dB** for **0.1 / 0.5 / 1 / 2 / 5 %** mismatch of the collector resistors: exactly 20 dB per decade of mismatch. With the **current-source tail** the same mismatches give **144.5 / 130.5 / 124.5 / 118.5 / 110.5 dB**. The two measures multiply: a high-impedance tail makes the common-mode current small, and symmetry converts less of it into a difference.

* **2. Step-by-Step Calculation:**
1. Common-mode current in each side with a resistor tail: `i = v_CM/(2R_tail) ≈ 1 V/45 kΩ = 22 µA`.
2. Differential error voltage: `i × ΔR = 22 µA × (25 kΩ × 1 %) = 5.5 mV` per volt → `G_CM→diff = 0.0055` (simulated 0.00550).
3. `CMRR = 20·log₁₀(19.7/0.0055) = 71 dB` (simulated 71.1 dB).
4. Halving the mismatch buys 6 dB; the current-source tail reduces `i` by a factor of about 450 (≈ 53 dB), as simulated.

* **3. Tricky Points Top Companies Ask:**
- **Use matched resistor networks** (0.1 % or better): two ordinary 1 % parts may differ by 2 %.
- **Route differential pairs symmetrically:** equal length, equal spacing, same layer, and no via on one leg only; the same for guard and reference planes.
- **Unequal filter capacitors** on the two lines cause CMRR to fall with frequency: match them, or add a capacitor between the lines as well.
- **The source impedance matters too:** an imbalance in the driving impedances converts common mode to differential before the amplifier sees it.
- **Test by injection:** tie both inputs together and drive a common sine; the differential output should be buried in noise.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**CMRR improves 20 dB for every 10× better matching; a stiff tail adds another 50 dB.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 43](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_43.svg)
KiCad source: `schematics/kicad/q2_43.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: CMRR of the differential output versus collector-resistor mismatch for a resistor tail and a current-source tail](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_43.png)

**Key points (from the simulation):**

- Resistor tail: **91.1 → 57.1 dB** from 0.1 % to 5 % mismatch.
- Current-source tail: **144.5 → 110.5 dB**; **1 %: 71.1 vs 124.5 dB**.

## Question 44: A battery pack needs an over-temperature trip at 60 °C built from a transistor pair and an NTC thermistor. How much input difference steers the pair, and how sharp is the trip in kelvin?

* **Source & Skill Tag:** [1] §2.3.8 Differential amplifiers, E. Differential amplifiers as comparators (and the thermistor temperature control of §2.6.2) | Power Electronics & BMS
* **1. Direct Answer:**
A long-tailed pair with a current-source tail is a current switch: the tail current divides between the two transistors according to the exponential law, so it takes only about **±56 mV** of difference to push 90 % of it to one side. In the simulation (211 µA tail) the side takes 90 % of the current at **−56.5 mV**, 99 % at **−118.1 mV**, so the **10–90 % window is 112.9 mV**. With an NTC (10 kΩ, B = 3950) and a 10 kΩ resistor from +5 V, the divider moves **28.4 mV/K** at 60 °C. Against a reference of **0.9956 V**, the output (Q2 collector) goes from **5.00 V to 0.44 V**, the 90–10 % transition spanning **57.87 to 61.16 °C (3.3 K)**. Add positive feedback (hysteresis) or more gain if the trip must be sharper or must not chatter.

* **2. Step-by-Step Calculation:**
1. Current split: `I₂/I_tail = 1/(1 + e^(v/V_T))` for `v = v₁ − v₂`; 90 % gives `|v| = V_T ln 9 = 25.7 mV × 2.2 = 56.5 mV`.
2. 99 %: `V_T ln 99 = 118 mV` (simulated 118.1 mV).
3. Trip reference: `R_NTC(60 °C) = 10 k·e^(3950·(1/333.15 − 1/298.15)) = 2.49 kΩ` → `V = 5 × 2.49/12.49 = 0.996 V`.
4. Divider slope 28.4 mV/K: a 113 mV pair window corresponds to about `113/28.4 = 4 K`; the output saturation shortens the visible transition to 3.3 K.

* **3. Tricky Points Top Companies Ask:**
- **The output isn't rail-to-rail:** the low level (0.44 V) is limited by saturation; follow it with a switch or a logic buffer.
- **Hysteresis is needed:** without it, noise near the threshold makes the output chatter; a resistor from the output to the reference adds a few kelvin of dead band.
- **Self-heating of the NTC:** 5 V across 12.5 kΩ is 0.4 mA, about 0.5 mW in the thermistor at 60 °C: keep it low.
- **Open or shorted thermistor:** a broken sensor reads as very cold: add an open-circuit detection for a safety trip.
- **Safety systems need independence:** an over-temperature cutoff in a BMS shouldn't rely on the same MCU that controls charging.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A pair steers 90 % of its current within about ±60 mV (2.2·V_T): plenty of gain for a thermistor, little for a precision threshold.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 44](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_44.svg)
KiCad source: `schematics/kicad/q2_44.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: tail-current steering versus differential input and the comparator output versus thermistor temperature](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_44.png)

**Key points (from the simulation):**

- 90 % steering at **±56.5 mV**, 10–90 % window **112.9 mV**.
- Trip at 60 °C: **5.00 V → 0.44 V** within **3.3 K** (28.4 mV/K).

## Question 45: A new differential amplifier board has an offset although both inputs are grounded. How much input offset does a mismatch of the two transistors cause, and how would you isolate it on the bench?

* **Source & Skill Tag:** [1] §2.3.8 Differential amplifiers, B. Use in single-ended dc amplifiers (matched V_BE, monolithic pairs) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Two transistors with equal V_BE don't carry equal currents if their saturation currents I_S differ, so the output is balanced at a **non-zero input**, the input offset voltage: `V_OS = V_T·ln(1 + ε)` for a fractional I_S mismatch ε. In the simulation Q2 with **2 %, 5 % and 10 %** larger I_S moves the balance point by **0.509, 1.254 and 2.449 mV**, exactly matching `V_T·ln(1 + ε)`. That is about **0.26 mV per percent**. On the bench: short both inputs together to ground, measure the collector difference, divide by the gain to get the input-referred offset, then swap the two transistors (or the two resistors): if the offset follows the part, you found it.

* **2. Step-by-Step Calculation:**
1. Offset: `V_OS = V_T ln(I_S2/I_S1)`: 2 % → `25.7 × 0.0198 = 0.509 mV` (simulated 0.509).
2. 5 % → 1.254 mV; 10 % → 2.449 mV (simulated, matches).
3. Output equivalent with a differential gain near 100 (no emitter resistors, `R_C·g_m = 25 kΩ × 4 mS`): `1 mV → 100 mV` of collector difference.
4. A resistor mismatch adds `ΔV_out = I_C·ΔR`: 1 % of 25 kΩ at 105 µA = 26 mV at the output, i.e. about 0.26 mV referred to the input.

* **3. Tricky Points Top Companies Ask:**
- **Offset drifts with temperature:** `V_OS/T` of about 3 µV/K per millivolt of offset; a monolithic pair tracks far better than two discrete parts.
- **Trim or cancel:** a small potentiometer in the emitters can null the offset but not the drift; auto-zero or chopper techniques remove both.
- **Zero input must be zero input:** the source resistance times base current also creates offset, so match the resistance seen by both bases.
- **Don't trust one board:** typical vs maximum offsets differ greatly; use the maximum for a worst-case budget.
- **Thermal gradients** between the two transistors act like a mismatch: 1 K is about 2 mV (Q2.39).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**1 % mismatch of I_S = 0.26 mV of input offset; swap parts to find the culprit.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 45](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q2_45.svg)
KiCad source: `schematics/kicad/q2_45.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: differential output versus differential input for 0, 2, 5 and 10 % mismatch of the second transistor](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q2_45.png)

**Key points (from the simulation):**

- I_S mismatch **2 / 5 / 10 %** → offset **0.509 / 1.254 / 2.449 mV**, equal to `V_T ln(1 + ε)`.

## Topic reference — T2.9: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §2.3.8 | Differential amplifiers (A. biasing with a current source; B. single-ended dc amplifiers; E. differential amplifiers as comparators) | 102–105 | Q2.41, Q2.42, Q2.43, Q2.44, Q2.45 |
| §2.3.8 | C. Current-mirror active load; D. differential amplifiers as phase splitters | 105 | background |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.
