# Foundations — Q&A

[← Back to README](../README.md)

Section references such as `[1] §1.2.3` point to the References at the end of the book.

## T1.1 Voltage, Current, Resistors and Power Dissipation

Voltage is applied *across* things; current flows *through* them. A resistor turns one into the other (`V = I·R`), and every resistor turns `P = V·I = I²R = V²/R` into heat.

## Question 1: Can a 1/4 W resistor of 1 kΩ or more ever burn out in a 15 V circuit?

* **Source & Skill Tag:** [1] §1.2.2C Power in resistors (Exercise 1.5) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
No. The worst case is the full 15 V straight across the resistor, and even then it dissipates only `V²/R = 225 mW`, which is under 250 mW. Any other connection puts less than 15 V across it. On a real board, though, "under the rating" is not the same as "safe": at 225 mW a 1/4 W part runs at 90 % of its rating and gets hot.

* **2. Step-by-Step Calculation:**
1. Largest possible voltage across R: the whole supply, `V = 15 V`.
2. Smallest R allowed: `1 kΩ`.
3. `P_max = V² / R = 15² / 1000 = 225 / 1000 = 0.225 W`.
4. Load ratio: `0.225 / 0.25 = 90 %` of rating.
5. Usual design derating is 50 %, so the part should be rated `≥ 0.45 W`. Pick a 1/2 W resistor, or raise R to `≥ 1.8 kΩ` (`225 / 1800 = 125 mW`).
6. Same check with SMD sizes: 0603 is typically 0.1 W, so 15 V across 1 kΩ (225 mW) would cook it. You would need 2512 (≈ 1 W) or a larger R.

* **3. Tricky Points Top Companies Ask:**
- **Ratings assume an ambient temperature.** Datasheets usually rate power at 70 °C and derate linearly to zero at about 155 °C. In a hot enclosure, a 1/4 W part may be good for only 0.1 W.
- **Voltage rating is separate from power rating.** A 10 MΩ 0603 at 400 V dissipates just 16 mW but exceeds a typical 50–75 V working-voltage limit and can arc.
- **Self-heating changes the value.** A 100 ppm/°C part at +80 °C rise shifts 0.8 %, which matters in a divider or gain-setting resistor.
- **Pulses.** Average power can be fine while a short surge (inrush, ESD, hot-plug) exceeds the pulse rating. Check the pulse-load curve.
- **SMD parts heat-sink through their pads.** Thin traces or small pads raise the temperature; copper pours help.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Square the volts, divide by R, then double it.**" 15 V across 1 k is 225 mW, so buy a 1/2 W part. And remember: 5 V across 100 Ω is already a full 1/4 W.

* **5. Circuit Diagram:** ![KiCad schematic for Question 1](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_1.svg)
KiCad source: `schematics/kicad/q1_1.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 15 V across 1 kΩ, resistor body temperature for a 1/4 W and a 1/2 W part](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_1.png)

**Key points (from the simulation):**

- Power steps to **225 mW** at t = 5 s; the body temperature then rises exponentially, not instantly.
- 1/4 W part (R_th ≈ 355 K/W): reaches **63 % of its rise (75 °C) at τ_th ≈ 18 s** and settles at **105 °C, +80 °C** above ambient.
- 1/2 W part (R_th ≈ 180 K/W): settles at **65 °C**, about half the rise for the same 225 mW.
- The 1/4 W part ends up well above the 70 °C point where datasheet derating starts.
- Steady state takes about 5 τ_th, roughly 90 s. Thermal checks need minutes, not milliseconds.

**Thermal model behind the waveform (math and thermal equations):**

1. Electrical power (V_in steps 0 → 15 V at t = 5 s across R = 1 kΩ): `P = V²/R = 15²/1000 = 0.225 W (225 mW)`.
2. First-order thermal RC equation (each part, T_amb = 25 °C = 298.15 K): `C_th·dT/dt + (T − T_amb)/R_th = P(t)`, with `C_th = mass × sp_heat` (sp_heat = 500 J/(kg·K)), `R_th = thickness/(th_cond × area)` (thickness = 1 mm, area = 1 cm²) and `τ_th = R_th·C_th`. For t ≥ 5 s: `T(t) = T_amb + P·R_th·(1 − e^(−(t − 5)/τ_th))`.
3. 1/4 W resistor: mass = 1e-4 kg → `C_th1 = 0.05 J/K`; `R_th1 = 355 K/W` → th_cond1 = 1e-3/(355 × 1e-4) = 0.028169 W/(m·K); `τ1 = 355 × 0.05 = 17.75 s`; `ΔT1∞ = 0.225 × 355 = 79.875 °C`. `T1(5 s + τ1 = 22.75 s) = 25 + 79.875 × (1 − e⁻¹) = 75.49 °C`; `T1(120 s) = 25 + 79.875 × (1 − e^(−115/17.75)) = 104.75 °C`.
4. 1/2 W resistor: mass = 2.4e-4 kg → `C_th2 = 0.12 J/K`; `R_th2 = 180 K/W` → th_cond2 = 1e-3/(180 × 1e-4) = 0.055556 W/(m·K); `τ2 = 180 × 0.12 = 21.6 s`; `ΔT2∞ = 0.225 × 180 = 40.5 °C`. `T2(120 s) = 25 + 40.5 × (1 − e^(−115/21.6)) = 65.30 °C`.
5. Temperature difference at 120 s: `T1 − T2 = 104.75 − 65.30 = 39.45 °C`.

## Question 2: You sense a 2 A load current with a 50 mΩ shunt. What voltage and power result, and how do you lay it out?

* **Source & Skill Tag:** [1] §1.2.2A–C Ohm's law and power in resistors | Power Electronics & BMS
* **1. Direct Answer:**
Ohm's law turns the current into a small voltage: `2 A × 50 mΩ = 100 mV`, which a current-sense amplifier or ADC reads. The shunt dissipates `I²R = 200 mW`, so it needs a power rating with margin, typically a 1206 at 0.5 W or a 2512 at 1 W. The layout matters as much as the value: the sense amplifier must connect right at the resistor's pads (a Kelvin, or 4-wire, connection). Otherwise solder and copper resistance in the current path add to the reading.

* **2. Step-by-Step Calculation:**
1. Sense voltage: `V = I·R = 2 A × 0.05 Ω = 0.1 V`.
2. Dissipation: `P = I²R = 2² × 0.05 = 0.2 W`.
3. With 50 % derating, choose a part rated `≥ 0.4 W`, so a 1206 at 0.5 W.
4. Error from copper: 1 oz copper is about `0.5 mΩ` per square. A 2-square trace in the measurement path adds `1 mΩ`, which is a `1 mΩ / 50 mΩ = 2 %` error. A Kelvin connection removes it.
5. Trade-off: halving R to 25 mΩ halves the power (0.1 W) but also halves the signal (50 mV), so amplifier offset matters twice as much. For example, `100 µV / 50 mV = 0.2 %`.

* **3. Tricky Points Top Companies Ask:**
- **Kelvin sensing.** Route the two sense traces from the inner edges of the pads as a tight pair. Never tap the high-current copper.
- **TCR.** A shunt that self-heats by 40 °C at 100 ppm/°C drifts 0.4 %. Use low-TCR metal-element shunts (under 50 ppm/°C).
- **ESL.** A few nH of shunt inductance gives `L·di/dt` spikes on PWM edges, which can falsely trip overcurrent protection. Add an RC filter or blanking time.
- **High side vs. low side.** A low-side shunt lifts the load's ground by up to 100 mV. A high-side shunt needs an amplifier rated for the full common-mode voltage (for example, a battery pack).
- **BMS context.** Coulomb counting integrates this signal, so offset drift adds up as SoC error over hours.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Double the current, quadruple the heat.**" Power goes as I², so going from 2 A to 4 A in the same 50 mΩ takes you from 0.2 W to 0.8 W.

* **5. Circuit Diagram:** ![KiCad schematic for Question 2](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_2.svg)
KiCad source: `schematics/kicad/q1_2.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 2 A PWM load through a 50 mΩ shunt with 2 nH ESL, raw and RC-filtered sense voltage](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_2.png)

**Key points (from the simulation):**

- Flat top **100 mV = 2 A × 50 mΩ**: the value the amplifier should read.
- Every rising edge adds **+200 mV** (L·di/dt = 2 nH × 100 A/µs), so the peak is **300 mV, 3× the real signal**.
- Every falling edge gives a **−200 mV** spike, below ground, which can upset a single-supply amplifier input.
- A **100 Ω / 1 nF RC (τ = 100 ns)** removes both spikes and settles in about 0.5 µs (5τ).
- Overcurrent comparators should blank or filter these edges, or they trip falsely.

## Question 3: You need about 3.3 kΩ but only have 10 kΩ and 5 kΩ parts. How do you combine them, and how does power split?

* **Source & Skill Tag:** [1] §1.2.2B Resistors in series and parallel (Shortcuts #1 and #2) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Use Shortcut #2 from [1]: think of the 5 kΩ as two 10 kΩ in parallel, so 5 kΩ ∥ 10 kΩ is the same as three 10 kΩ in parallel, which is `10 k / 3 = 3.33 kΩ`. In parallel, all the resistors see the same voltage, and the smaller resistor carries more current and dissipates more power. In series it's the opposite: same current, and the larger resistor dissipates more.

* **2. Step-by-Step Calculation:**
1. Product over sum: `(5k × 10k) / (5k + 10k) = 50M / 15k = 3.33 kΩ`. ✔
2. Apply 3.3 V across the pair: `I(5k) = 3.3 / 5k = 0.66 mA`, `I(10k) = 3.3 / 10k = 0.33 mA`, total `0.99 mA`.
3. Power: `P(5k) = 3.3² / 5k = 2.18 mW`, `P(10k) = 1.09 mW`. The 5 kΩ takes twice the power.
4. Trimming (Shortcut #1): to lower a 1.00 kΩ resistor by 1 %, put `100 × 1 k = 100 kΩ` in parallel: `1k ∥ 100k = 990.1 Ω`.
5. Conductance check: `G = 1/5k + 1/10k = 0.2 mS + 0.1 mS = 0.3 mS`, so `R = 1/0.3 mS = 3.33 kΩ`.

* **3. Tricky Points Top Companies Ask:**
- **Tolerance doesn't improve in the worst case.** Two 5 % resistors in parallel are still ±5 % worst case. Only the statistical spread of random errors shrinks, roughly by √n.
- **Parallel parts don't share power equally unless they are equal values.** That matters when you parallel resistors to raise a power rating.
- **Why not just a 3.3 k E12 part?** You usually should. But in a BOM review, reusing a value already on the board can save a reel and a feeder slot.
- **Interviewers often ask:** "What's 1 Ω in parallel with 1 MΩ?" About 1 Ω (0.999999 Ω). The smaller one dominates.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Big wins in series, small wins in parallel.**" n equal resistors in parallel give `R/n`, so four 100 Ω in parallel are 25 Ω. And a resistor 100× larger in parallel trims the value down by 1 %.

* **5. Circuit Diagram:** ![KiCad schematic for Question 3](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_3.svg)
KiCad source: `schematics/kicad/q1_3.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 3.3 V applied to 5 kΩ in parallel with 10 kΩ, branch currents and power](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_3.png)

**Key points (from the simulation):**

- Both resistors see the **same 3.3 V**: parallel means same voltage.
- **I(5k) = 0.66 mA**, **I(10k) = 0.33 mA**, total **0.99 mA = 3.3 V / 3.33 kΩ**.
- **P(5k) = 2.18 mW**, **P(10k) = 1.09 mW**: in parallel, the smaller resistor dissipates more.
- Resistors respond instantly; the currents simply follow the applied voltage.

## Question 4: A 3.3 V regulator outputs 3.30 V, but the chip at the far end of the board reads 3.10 V at 1 A. Where did 200 mV go?

* **Source & Skill Tag:** [1] §1.2.1 Voltage and current (KVL, footnote 4) | PCB Design, SI & EMI/EMC
* **1. Direct Answer:**
It's lost in the copper, by Kirchhoff's voltage law. The schematic treats a wire as being at one voltage everywhere, but [1] warns this is only an approximation at low impedances. Around the loop, `V_reg = V_trace,out + V_load + V_trace,return`. The supply trace and the ground return both have resistance, and at 1 A each drops about 100 mV. "Ground" at the load is not the same 0 V as ground at the regulator.

* **2. Step-by-Step Calculation:**
1. 1 oz copper (35 µm) has a sheet resistance of about `0.5 mΩ/square`.
2. Trace: 0.5 mm wide × 100 mm long = `100 / 0.5 = 200 squares`.
3. `R_trace = 200 × 0.5 mΩ = 100 mΩ`.
4. Supply-side drop: `1 A × 0.1 Ω = 100 mV`.
5. Return path, same geometry: another `100 mV`.
6. `V_load = 3.30 − 0.10 − 0.10 = 3.10 V`. ✔
7. Copper loss: `I²R = 1² × 0.2 = 0.2 W` heating the traces.
8. Fix: widen to 5 mm (20 squares, 10 mΩ each way), which gives 20 mV total, or use a ground plane, or sense the voltage remotely at the load.

* **3. Tricky Points Top Companies Ask:**
- **The return path counts.** Many candidates forget the ground side. A solid ground plane makes its resistance tiny, but splits and slots force a long detour.
- **Copper's temperature coefficient is about +0.39 %/°C**, so a trace 50 °C above ambient has about 20 % more resistance and drops more.
- **Dynamic drop.** A fast load step adds `L·di/dt` on top of IR drop. Decoupling capacitors at the load cover the transient; copper width covers the DC.
- **Measure correctly.** Reference the probe to the load's ground pin, not the regulator's, or you'll miss the ground-side drop.
- **Remote sense (Kelvin) pins** on regulators correct DC drop. Route sense lines away from noisy, high-current copper.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**1 oz copper = half a milliohm per square: count length ÷ width.**" A 10 mil (0.25 mm) trace 1 inch long is 100 squares, or about 50 mΩ.

* **5. Circuit Diagram:** ![KiCad schematic for Question 4](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_4.svg)
KiCad source: `schematics/kicad/q1_4.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 3.30 V regulator, 0.1 Ω + 50 nH trace each way, 10 µF decap, load stepping 0.1 A → 1 A → 0.1 A](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_4.png)

**Key points (from the simulation):**

- At 0.1 A the chip sees **3.28 V** (20 mV lost in 0.2 Ω of copper).
- At 1 A it sees **3.10 V**: a **0.2 V** drop, half in the supply trace and half in the return.
- The chip's ground pin sits **100 mV above** the regulator's ground; that's the return-path half.
- The 10 µF decoupling cap smooths the step: no undershoot below the IR-drop level. Decaps fix transients, not DC drop.
- Probe referenced to the regulator ground reads only part of the problem; reference to the chip's ground pin.

## Question 5: During bring-up you put a DMM in series to measure the board's current, and now the MCU keeps resetting. Why?

* **Source & Skill Tag:** [1] §1.2.1 Voltage and current (voltage across, current through) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
An ammeter is not a wire. Inside the DMM is a shunt resistor, and the meter reads the voltage across it (the "burden voltage"). On the mA range that resistance can be a few ohms. When the board draws its start-up surge, `I·R_shunt` drops the rail below the MCU's brown-out threshold, so it resets, retries, and draws the surge again. Remember the rule in [1]: current is measured *through* a connection (meter in series) and voltage *across* two points (meter in parallel).

* **2. Step-by-Step Calculation:**
1. A typical handheld DMM's mA-range burden is about `1.8 mV/mA`, i.e. about `1.8 Ω` (check your meter's spec).
2. Steady run current 100 mA: drop `= 0.1 × 1.8 = 0.18 V`, so the board sees `3.12 V`, which is OK.
3. Boot surge 400 mA (capacitor charging plus radio calibration): drop `= 0.4 × 1.8 = 0.72 V`, so the board sees `2.58 V`.
4. MCU brown-out threshold is about `2.7 V`, so it resets.
5. On the 10 A range (about `0.01 Ω`), the drop is `0.4 × 0.01 = 4 mV`, which is harmless.
6. Better: a 0.1 Ω series shunt and a scope give `40 mV` at the 400 mA peak, and you see the waveform rather than a slow DMM average.

* **3. Tricky Points Top Companies Ask:**
- **Leads left in the A jack.** If you then "measure voltage" across the rail, you short it through the fuse. That's the classic blown DMM fuse, and sometimes a blown regulator.
- **A DMM averages.** It reports a smoothed number and misses µs-scale peaks and sleep/wake current profiles. Use a scope across a shunt, a current probe, or a power analyzer.
- **Bulk capacitance downstream of the meter** makes the surge worse when power is applied.
- **Low-power measurement.** Sleep currents in the µA range need a µA range, whose burden is even higher. Bypass the meter with a switch during wake-up, or use a dedicated source-measure tool.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Volts across, amps through, and every ammeter is a resistor.**" At about 2 Ω per mA-range meter, 0.5 A costs a whole volt.

* **5. Circuit Diagram:** ![KiCad schematic for Question 5](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_5.svg)
KiCad source: `schematics/kicad/q1_5.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: MCU board powered through a DMM, mA range (1.8 Ω) vs 10 A range (0.01 Ω), with brown-out logic](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_5.png)

**Key points (from the simulation):**

- mA range: the **400 mA boot surge** pulls the rail toward 3.3 − 0.4 × 1.8 = **2.58 V**.
- It crosses the **2.7 V brown-out threshold** about 0.1 ms into each boot (47 µF × 1.8 Ω, τ ≈ 85 µs), so the MCU resets.
- Reset current is small, so the rail recovers, the MCU retries, and the loop repeats: **24 resets in 30 ms**.
- 10 A range: the drop is only 4 mV. The MCU **boots once** and runs at **3.30 V**.
- Same board, same firmware: the only change is the meter's internal resistance.

## Topic reference — T1.1: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.2.1 | Voltage and current | 1–3 | Q1.4, Q1.5 |
| §1.2.2 | Relationship between voltage and current: resistors | 3–7 | Q1.1, Q1.2, Q1.3 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T1.2 Voltage Dividers and Loading

`Vout = Vin · R2 / (R1 + R2)` is true only when nothing is connected to the output. Anything you attach (a load, an ADC, a meter) appears in parallel with R2 and pulls Vout down. Seen from its output, a divider behaves like a source with resistance `R1 ∥ R2`.

## Question 6: You divide 12 V down to about 3.3 V with 27 kΩ and 10 kΩ. What happens when you connect a 10 kΩ load?

* **Source & Skill Tag:** [1] §1.2.3 Voltage dividers (Eq. 1.6) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Unloaded, the output is 3.24 V. Connect a 10 kΩ load and it falls to about 1.9 V, because the load sits in parallel with the 10 kΩ bottom resistor and halves it. [1] notes that the divider equation assumes "no load on the output". Seen from its output, the divider is a 3.24 V source with `27k ∥ 10k = 7.3 kΩ` in series, and a 10 kΩ load is not much larger than 7.3 kΩ.

* **2. Step-by-Step Calculation:**
1. Unloaded: `Vout = 12 × 10k / (27k + 10k) = 12 × 0.270 = 3.24 V`.
2. Output resistance: `R_th = R1 ∥ R2 = (27k × 10k) / 37k = 7.30 kΩ`.
3. With a 10 kΩ load: bottom leg becomes `10k ∥ 10k = 5 kΩ`, so `Vout = 12 × 5k / (27k + 5k) = 1.875 V`. That's 42 % low.
4. With a 100 kΩ load: `10k ∥ 100k = 9.09 kΩ`, so `Vout = 12 × 9.09 / 36.09 = 3.02 V`. That's 6.8 % low.
5. Quick check of the error: `R_th / (R_th + R_L) = 7.3 / 107.3 = 6.8 %`. ✔
6. Fixes: scale the divider down 10× (2.7 kΩ / 1 kΩ, so `R_th = 730 Ω`, at the cost of 3.2 mA standing current), or buffer the output with an op-amp follower.

* **3. Tricky Points Top Companies Ask:**
- **Loading error ≈ R_th / R_L.** For 1 % accuracy, the load must be about 100× the divider's output resistance, not 10×.
- **The trade-off is current.** Lower-value resistors reduce loading but waste more supply current, and more power in a battery design.
- **The ratio of tolerances matters, not each value alone.** Two 1 % resistors give a worst-case ratio error of about 2 %, scaled by `(1 − k)`, where k is the division ratio.
- **The load may not be a resistor.** A MOSFET gate or op-amp input is very high impedance at DC, but its capacitance with R_th forms an RC low-pass: `7.3 kΩ × 100 pF ≈ 0.73 µs`.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**The load must be 10× the divider's R1 ∥ R2 for 10 % error, 100× for 1 %.**" Error ≈ R_th / R_L.

* **5. Circuit Diagram:** ![KiCad schematic for Question 6](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_6.svg)
KiCad source: `schematics/kicad/q1_6.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 12 V divider (27 kΩ / 10 kΩ) with a 10 kΩ or a 100 kΩ load connected at 2 ms](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_6.png)

**Key points (from the simulation):**

- Unloaded output **3.24 V**; the divider's output resistance is **R1 ∥ R2 = 7.3 kΩ**.
- **100 kΩ load** (13.7 × R_th): **3.02 V, −6.8 %**.
- **10 kΩ load** (1.4 × R_th): **1.88 V, −42 %**.
- The drop is immediate (RC with 100 pF node capacitance is 0.73 µs) and fully reverses when the load is removed.
- Error ≈ R_th / (R_th + R_L): 7.3 / 107.3 = 6.8 %, matching the simulation.

## Question 7: Why not power a 3.3 V, 100 mA circuit from 5 V with just a voltage divider?

* **Source & Skill Tag:** [1] §1.2.3 Voltage dividers (generating a voltage from a larger fixed one) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A divider is fine for creating a *reference* or a *bias* voltage that drives almost no current. It's a poor *power supply*, because its output resistance is `R1 ∥ R2`. To keep that small enough that a changing load current barely moves the voltage, R1 and R2 must be a few ohms. Then the divider itself burns watts all the time, about 10× the power the load uses. A regulator (LDO or buck) has an output resistance of milliohms and draws only a little quiescent current.

* **2. Step-by-Step Calculation:**
1. Requirement: load varies 0–100 mA; allow 5 % (0.165 V) droop.
2. Needed output resistance: `R_th ≤ 0.165 V / 0.1 A = 1.65 Ω`.
3. Ratio `k = 3.3 / 5 = 0.66`, and `R_th = R1 · k`, so `R1 = 1.65 / 0.66 = 2.5 Ω`.
4. `R2 = k·R1 / (1 − k) = 0.66 × 2.5 / 0.34 = 4.85 Ω`.
5. Standing current: `5 V / (2.5 + 4.85) Ω = 0.68 A`, which is `3.4 W` wasted continuously.
6. The load uses only `3.3 V × 0.1 A = 0.33 W`. The divider wastes about 10× the useful power.
7. An LDO wastes `(5 − 3.3) × 0.1 = 0.17 W` at full load and almost nothing at idle. A buck wastes even less.

* **3. Tricky Points Top Companies Ask:**
- **The output doesn't track the input.** A divider's output is a fixed fraction of the input, so ±10 % on the 5 V rail is ±10 % on the "3.3 V". A regulator rejects input variation.
- **The 2.5 Ω and 4.85 Ω resistors dissipate 1.2 W and 2.2 W** and need power-resistor packages, plus heat sinking on the board.
- **Valid uses:** setting the op-amp mid-supply bias (`Vcc/2`) with 100 kΩ / 100 kΩ, plus a capacitor and a buffer if it must source current. Also the feedback divider of a regulator and an ADC battery monitor.
- **A Zener with a series resistor is the next step up**, and it still wastes current. That's why regulators are the next step in [1].

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Dividers set voltages; regulators supply current.**" If the load draws more than about 1/10 of the divider's own current, you need a buffer or a regulator.

* **5. Circuit Diagram:** ![KiCad schematic for Question 7](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_7.svg)
KiCad source: `schematics/kicad/q1_7.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 2.5 Ω / 4.85 Ω divider used as a 3.3 V supply, load stepping 0 → 100 mA → 0](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_7.png)

**Key points (from the simulation):**

- No load: **3.30 V**. At 100 mA: **3.134 V, −5 %**, set by R_th = 1.65 Ω.
- Top-resistor current is **0.68 A even with no load**, i.e. **3.4 W** wasted all the time.
- At full load it rises to **0.75 A** while the load itself uses only **0.33 W**.
- A regulator would hold 3.3 V with milliohms of output resistance and milliamps of quiescent current.

## Question 8: How do you monitor a 4S Li-ion pack (up to 16.8 V) with a 3.3 V MCU's ADC without draining the battery?

* **Source & Skill Tag:** [1] §1.2.3 Voltage dividers (divider driving the input of the next stage) | Power Electronics & BMS
* **1. Direct Answer:**
Use a high-value divider to scale 16.8 V to about 3.0 V, for example 1 MΩ over 220 kΩ, which draws only about 14 µA. A 180 kΩ source resistance is too high to drive a SAR ADC's sampling capacitor directly, so put a 100 nF capacitor at the ADC pin. It acts as a charge reservoir. If even 14 µA is too much for shelf life, switch the divider off with a MOSFET between readings.

* **2. Step-by-Step Calculation:**
1. Ratio: `Vadc = 16.8 × 220k / (1M + 220k) = 16.8 × 0.180 = 3.03 V`, under the 3.3 V reference with margin.
2. Drain: `I = 16.8 V / 1.22 MΩ = 13.8 µA`.
3. Over a year: `13.8 µA × 8760 h = 121 mAh` of a 3000 mAh pack, about 4 % a year from the divider alone.
4. Source resistance: `R_th = 1M ∥ 220k = 180 kΩ`.
5. Filter time constant with 100 nF: `τ = 180k × 100n = 18 ms`. Allow about 5τ ≈ 90 ms to settle after switching the divider on.
6. Charge sharing with a 10 pF sampling capacitor: `ΔV ≈ 3.03 V × 10p / 100n = 0.3 mV`, under half an LSB of a 12-bit 3.3 V ADC (0.8 mV).
7. Resolution at the pack: 1 LSB at the ADC = `0.8 mV / 0.180 = 4.5 mV` at the battery. Fine for state of charge.

* **3. Tricky Points Top Companies Ask:**
- **ADC pin leakage × 180 kΩ.** With 50 nA typical leakage that's 9 mV of error. A 1 µA worst-case spec would give 180 mV. Check the datasheet.
- **Over-voltage on the ADC pin.** If the MCU is unpowered while the pack is connected, current flows through 1 MΩ into the pin's protection diode. That's only 17 µA, which is safe, but low-value dividers can back-power the MCU.
- **High-side switch.** To disconnect the divider, switch the top (PMOS with an NPN or NMOS level shifter). Switching only the bottom leaves the ADC pin pulled up to the full pack voltage.
- **Tolerance.** A 1 % divider is a ±1.6 % voltage error, about ±0.27 V on 16.8 V. That's too coarse near Li-ion knee voltages, so calibrate once in production.
- **High-value resistors need a clean, coated PCB.** Flux residue and humidity create leakage paths comparable to 1 MΩ.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**1 µA all year ≈ 9 mAh.**" So a 14 µA divider costs about 120 mAh a year. And "**big resistors need a big cap at the ADC pin.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 8](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_8.svg)
KiCad source: `schematics/kicad/q1_8.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 4S pack monitor, divider enabled at 10 ms, ADC samples at 110 ms and 150 ms](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_8.png)

**Key points (from the simulation):**

- Divider draws **13.8 µA** only after Q_en turns on at 10 ms.
- ADC pin rises with **τ = 180 kΩ × 100 nF = 18 ms**: **1.91 V (63 %)** at 28 ms.
- Sampling 100 ms after enable (5.6 τ) reads **3.018 V = 99.6 %** of the final 3.030 V. Wait about 7 τ (126 ms) for 0.1 % accuracy, or calibrate.
- Zoom: the 10 pF sampling capacitor steals charge, a **0.30 mV droop**, below half an LSB of a 12-bit 3.3 V ADC. The 100 nF reservoir makes this possible.
- Without the 100 nF, the 180 kΩ source could not recharge the 10 pF in a short acquisition window.

## Question 9: A buck converter's 3.3 V output is set by its feedback divider. How do you pick the resistors and lay them out?

* **Source & Skill Tag:** [1] §1.2.3 Voltage dividers (Eq. 1.6 applied to feedback) | PCB Design, SI & EMI/EMC
* **1. Direct Answer:**
The regulator adjusts its output until the divider's mid-point equals its internal reference (often 0.8 V). So `Vout = Vref × (1 + R1/R2)`. Pick R2 at around 10 kΩ, so the divider current swamps the FB pin's bias current, then solve for R1 and round to an E96 value. On the PCB the FB node is high impedance and very sensitive. Put the divider right next to the FB pin, take the top of R1 from the output at the load (or output cap), and keep the FB trace away from the switch node.

* **2. Step-by-Step Calculation:**
1. `Vref = 0.8 V`, target `Vout = 3.3 V`: `R1/R2 = 3.3/0.8 − 1 = 3.125`.
2. Choose `R2 = 10.0 kΩ`, so `R1 = 31.25 kΩ`. Nearest E96 value: `31.6 kΩ`.
3. Actual: `Vout = 0.8 × (1 + 31.6/10) = 0.8 × 4.16 = 3.328 V` (+0.85 %).
4. Divider current: `3.328 / 41.6 kΩ = 80 µA`. That's light loss, and well above a typical FB bias current of under 100 nA (error under 0.1 %).
5. Tolerance: with 1 % resistors, R1/R2 can be off by 2 %. That moves Vout by `2 % × 3.16/4.16 ≈ 1.5 %`, plus the reference's ±1 %, so about ±2.5 % worst case.
6. Use 0.1 % resistors to cut the divider's contribution to about 0.15 %.

* **3. Tricky Points Top Companies Ask:**
- **Switch-node coupling.** The SW node swings 0 → Vin in nanoseconds. A few tenths of a pF from SW to the FB trace injects noise and causes jitter or instability. Route FB on the opposite side of the converter, over solid ground.
- **Where you sense sets what you regulate.** Connect R1 at the point you care about (output cap or load), so trace IR drop is inside the loop.
- **Too high values.** With 1 MΩ dividers, FB bias current and leakage cause DC error, and noise pickup rises. Too low wastes efficiency at light load.
- **Feed-forward capacitor across R1** (tens of pF) adds a zero to improve transient response. Its value comes from the datasheet's loop-compensation section.
- **FB pin open = full output.** If R2 is unsoldered, many converters drive the output to maximum. Do a pre-power continuity check during bring-up.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Vout = Vref × (1 + top/bottom).**" For 0.8 V parts: 3.3 V means top ≈ 3.1 × bottom; 5 V means top = 5.25 × bottom. Keep the divider "short, quiet, and next to FB".

* **5. Circuit Diagram:** ![KiCad schematic for Question 9](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_9.svg)
KiCad source: `schematics/kicad/q1_9.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 12 V → 3.3 V synchronous buck at 500 kHz, switch node, FB pin with and without 0.2 pF coupling, output](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_9.png)

**Key points (from the simulation):**

- SW node swings **0 ↔ 12 V** every 2 µs, with near-instant edges: the aggressor.
- Good layout: V_FB is a flat **0.800 V** that tracks the reference.
- FB trace next to SW: **±0.23 V spikes on every edge**, from 0.2 pF of coupling into a 10 pF FB node (12 V × 0.2/10.2). They decay with R1 ∥ R2 × C_FB ≈ 78 ns.
- The spikes are 29 % of the reference. The error amplifier sees them, which causes jitter or false duty-cycle corrections.
- Output: **3.326 V average** (ideal 3.328 V), **12 mV ripple** at 500 kHz.

## Question 10: A 10 V supply feeds two 10 MΩ resistors in series. Your DMM reads 3.33 V at the mid-point, not 5 V. What's wrong?

* **Source & Skill Tag:** [1] §1.2.3 Voltage dividers (loading by the next stage) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Nothing is wrong with the circuit. The meter loaded it. A typical DMM has 10 MΩ input resistance, which appears in parallel with the bottom 10 MΩ, making it 5 MΩ. The divider then reads `10 × 5/15 = 3.33 V`. A 1× scope probe (1 MΩ) is far worse, about 0.83 V. Any instrument is just another resistor in the divider equation (Eq. 1.6 of [1]). Its input resistance must be about 100× the node's source resistance (here `R_th = 5 MΩ`) for a 1 % reading.

* **2. Step-by-Step Calculation:**
1. True mid-point (no meter): `10 × 10M / 20M = 5.00 V`.
2. Node source resistance: `R_th = 10M ∥ 10M = 5 MΩ`.
3. DMM (10 MΩ): bottom = `10M ∥ 10M = 5 MΩ`, so `V = 10 × 5 / (10 + 5) = 3.33 V`. That's 33 % low. ✔
4. 1× scope probe (1 MΩ): bottom = `10M ∥ 1M = 0.909 MΩ`, so `V = 10 × 0.909 / 10.909 = 0.83 V`.
5. 10× scope probe (10 MΩ): same as the DMM, 3.33 V.
6. Correcting the reading: `V_true = V_meas × (1 + R_th/R_meter) = 3.33 × (1 + 5/10) = 5.0 V`. ✔
7. Better: use a DMM's high-impedance mode (over 10 GΩ, on some bench meters for the 10 V range) or an electrometer-input buffer.

* **3. Tricky Points Top Companies Ask:**
- **The error depends on the node, not the meter alone.** The same meter on a 1 kΩ node is accurate to 0.01 %.
- **Scope probe capacitance (about 10–15 pF) loads high-impedance nodes at AC.** At 5 MΩ, even 10 pF gives `τ = 50 µs` and a 3 kHz roll-off, so fast signals look slow.
- **Bring-up trap:** a "dead" pull-up or bias network may only *look* wrong because the probe loads it. Cross-check by measuring the current through a known resistor or with a higher-impedance instrument.
- **Leakage.** At 10 MΩ, flux residue, fingerprints, and humidity on the PCB can be comparable resistances. Clean, coated boards matter.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Your meter is a resistor too.**" DMM = 10 MΩ, scope 1× = 1 MΩ. Keep the meter 100× above the node's R1 ∥ R2 for a 1 % reading.

* **5. Circuit Diagram:** ![KiCad schematic for Question 10](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_10.svg)
KiCad source: `schematics/kicad/q1_10.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 10 V across 10 MΩ + 10 MΩ, mid-point probed by a DMM, a 10× probe and a 1× probe](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_10.png)

**Key points (from the simulation):**

- True mid-point **5.00 V** with nothing attached.
- DMM (10 MΩ ∥ 100 pF): reads **3.33 V, −33 %**, approaching with **τ = 3.3 MΩ × 100 pF = 333 µs**.
- 10× probe (10 MΩ ∥ 12 pF): the same **3.33 V**, but settles about 8× faster (smaller capacitance).
- 1× probe (1 MΩ ∥ 110 pF): **0.83 V, −83 %**.
- At the moment of contact, the node's 2 pF dumps its charge into the instrument's capacitance: the reading starts near 0 V and climbs.
- Remove the probe and the node snaps back to 5.00 V. The circuit was fine all along.

## Topic reference — T1.2: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.2.3 | Voltage dividers | 7–8 | Q1.6–Q1.10 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T1.3 Voltage and Current Sources, Thévenin Equivalents and Small-Signal Resistance

Any two-terminal network of sources and resistors behaves, from outside, like one voltage source `V_th` in series with one resistor `R_th`: `V_th` is the open-circuit voltage and `R_th = V_oc / I_sc`. For nonlinear parts such as zeners, the slope `ΔV/ΔI` (the small-signal, or dynamic, resistance) plays the role of resistance.

## Question 11: What is the Thévenin equivalent of a 30 V, 10 kΩ / 10 kΩ divider, and what happens when you load it?

* **Source & Skill Tag:** [1] §1.2.5 Thévenin equivalent circuit (Exercise 1.10, Figures 1.12–1.14) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
From its output, the divider is indistinguishable from a **15 V source behind 5 kΩ**. `V_th` is the open-circuit voltage (15 V). `R_th` is what you see looking back in with the source shorted: 10 k ∥ 10 k = 5 kΩ. Once you have that model, any load problem is just a two-resistor divider. A 10 kΩ load gives 10 V, not 15 V. A load equal to R_th gives half the voltage and the maximum power. A load 10× R_th keeps about 91 % of the open-circuit voltage. The model matches only at the terminals: inside, the real divider still burns power with no load at all.

* **2. Step-by-Step Calculation:**
1. `V_th = 30 × 10k / (10k + 10k) = 15 V`.
2. `I_sc = 30 V / 10k = 3 mA` (output shorted, R2 bypassed). `R_th = V_oc / I_sc = 15 / 3 mA = 5 kΩ` (= R1 ∥ R2). ✔
3. 10 kΩ load, Thévenin way: `V = 15 × 10k / (5k + 10k) = 10 V`.
4. Same with the original circuit: `R2 ∥ R_L = 5 kΩ`, `V = 30 × 5k / (10k + 5k) = 10 V`. ✔ Identical.
5. Power: R1 sees `(30 − 10)² / 10k = 40 mW`, R2 sees `10² / 10k = 10 mW`, the load sees `10 mW`.
6. Maximum load power at `R_L = R_th = 5 kΩ`: `V = 7.5 V`, `P = 7.5² / 5k = 11.25 mW`.
7. Unloaded, the real divider still draws `30 V / 20 kΩ = 1.5 mA = 45 mW`; the Thévenin model "draws" nothing.

* **3. Tricky Points Top Companies Ask:**
- **The equivalence is external only.** Interviewers like asking for "the power dissipated in the Thévenin resistor". It is not the power in R1 and R2, which have their own idle dissipation.
- **Maximum power ≠ maximum efficiency.** At `R_L = R_th`, half the power is lost in the source (50 % efficiency). Signal chains want `R_L ≫ R_th`; only RF and transmission lines match `R_L = R_th` (see Question 14).
- **Finding R_th of a real board:** zero the independent sources (voltage sources → short, current sources → open). Dependent sources (transistors, op-amps) can't be zeroed: use a test source or `V_oc / I_sc`.
- **Norton form** is the same thing: `I_N = V_th / R_th = 3 mA` in parallel with 5 kΩ. Choose whichever makes the next step easier.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Open it for V_th, look back in for R_th.**" For any divider: `V_th = V × R2/(R1+R2)`, `R_th = R1 ∥ R2`. A load of 10 × R_th keeps 91 % of the voltage; a load of 1 × R_th keeps 50 %.

* **5. Circuit Diagram:** ![KiCad schematic for Question 11](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_11.svg)
KiCad source: `schematics/kicad/q1_11.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 30 V divider and its Thévenin model with the load resistance swept from 100 Ω to 1 MΩ](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_11.png)

**Key points (from the simulation):**

- The real divider and the 15 V + 5 kΩ model give the **same output to within 4 × 10⁻¹⁵ V** across the whole sweep: the curves sit exactly on top of each other.
- **R_L = R_th = 5 kΩ:** output **7.5 V** (half), and load power peaks at **11.25 mW**.
- **R_L = 10 kΩ:** **10.0 V** and **10 mW**, the answer to Exercise 1.10.
- **R_L = 50 kΩ (10 × R_th):** **13.64 V, 91 %** of open circuit. Above about 100 kΩ the output is essentially 15 V.
- Power is small at both ends (short: no voltage; open: no current) and peaks at the matched load.

## Question 12: A Li-ion cell reads 4.00 V at rest and 3.80 V at 2 A. What is its internal resistance, and what happens with a 10 A pulse?

* **Source & Skill Tag:** [1] §1.2.4 Voltage sources and current sources (real source = ideal source + series resistance) | Power Electronics & BMS
* **1. Direct Answer:**
A real cell is an ideal voltage (its open-circuit voltage, OCV) behind an internal resistance: `R_int = ΔV / ΔI = (4.00 − 3.80) / 2 A = 100 mΩ`. At 10 A the terminal sags by about 1 V to **~3.0 V**, right at a typical under-voltage lockout, even though the cell is nearly full. Real cells aren't a single resistor: there is an instant ohmic part R0 and a slower part (electrochemical polarization, modelled as R1 ∥ C1). So the measured DC internal resistance (DCIR) depends on how long the pulse lasts. BMS firmware uses this model to estimate state of charge under load and to predict sag before it trips UVLO.

* **2. Step-by-Step Calculation:**
1. DCIR at steady 2 A: `(4.00 − 3.80) / 2 = 0.100 Ω`.
2. Model used: `R0 = 60 mΩ` (instant) + `R1 = 40 mΩ ∥ C1 = 25 F` (τ = R1·C1 = 1 s).
3. 2 A step: instant drop `2 × 0.06 = 0.12 V` (to 3.88 V), then a further `2 × 0.04 = 0.08 V` over about 5 s (to 3.80 V).
4. 10 A pulse from 2 A (ΔI = 8 A): instant `8 × 0.06 = 0.48 V` (to 3.32 V); after 2 s, nearly all of R1 adds: `≈ 3.04 V`.
5. Heat at 10 A: `I²R = 10² × 0.1 = 10 W` inside the cell.
6. Short-circuit current: `4.0 V / 0.1 Ω = 40 A`. For comparison, a 9 V alkaline battery (≈ 3 Ω) can only deliver about 3 A.

* **3. Tricky Points Top Companies Ask:**
- **DCIR depends on the pulse length.** 10 ms gives about 60 mΩ (R0 only); 2 s gives about 95 mΩ. Datasheets quote a specific pulse time: always compare like with like.
- **SOC from voltage under load is wrong** unless you correct for sag: `OCV ≈ V_term + I · R_int`, and R_int rises when cold (often 2–3× at 0 °C) and as the cell ages.
- **UVLO false trips:** a 3.0 V cut-off on a 10 A pulse may shut the system off with plenty of charge left. Firmware adds a time filter or a current-compensated threshold.
- **Pack level:** 4 cells in series × 100 mΩ, plus about 20 mΩ of contacts, shunt, MOSFETs and fuse ≈ 0.42 Ω. Every series element counts.
- **ESR vs DCIR:** a 1 kHz AC measurement (ACIR) reads lower than DCIR because the polarization part can't respond that fast.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Every source has a hidden resistor.**" `R_int = ΔV / ΔI`, so 100 mΩ costs 0.1 V per amp: 1 V at 10 A, 10 W of heat.

* **5. Circuit Diagram:** ![KiCad schematic for Question 12](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_12.svg)
KiCad source: `schematics/kicad/q1_12.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: Li-ion cell model with a 2 A load and a 10 A, 2 s pulse](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_12.png)

**Key points (from the simulation):**

- At rest: **OCV 4.00 V**.
- 2 A applied: **instant drop to 3.88 V** (R0), then a slow settle to **3.80 V** over about 5 s (R1 ∥ C1).
- 10 A pulse: **instant 3.32 V → DCIR(10 ms) = 60 mΩ**; by the end of the 2 s pulse **3.04 V → DCIR(2 s) = 95 mΩ**, just above the 3.0 V UVLO line.
- After the pulse and after the load is removed, recovery is slow (τ = 1 s): reading the voltage too early under-estimates the charge.

## Question 13: A 5.1 V zener fed from 15–20 V through 300 Ω has R_dyn = 7 Ω. How much does the output move?

* **Source & Skill Tag:** [1] §1.2.6 Small-signal resistance (zener regulator, Figures 1.15–1.17) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
For *changes*, replace the zener by its dynamic (small-signal) resistance, 7 Ω, and the regulator becomes a voltage divider: 300 Ω on top, 7 Ω below. A 5 V swing at the input therefore moves the output by only `5 V × 7/307 ≈ 0.11 V`. Equivalently, the zener current swings from 33 mA to 50 mA, and `17 mA × 7 Ω ≈ 0.12 V`. That's decent regulation from two parts. But it burns power all the time, it gets worse at low zener current, and low-voltage zeners (below about 4.7 V) have soft knees with much higher R_dyn.

* **2. Step-by-Step Calculation:**
1. Zener current at 20 V in: `(20 − 5.1) / 300 = 49.7 mA ≈ 50 mA`.
2. At 15 V in: `(15 − 5.1) / 300 = 33 mA`.
3. `ΔI_Z = 17 mA`, so `ΔV_out = 17 mA × 7 Ω = 0.12 V`.
4. Divider view: `ΔV_out = 5 V × 7 / (300 + 7) = 0.114 V`, i.e. the input change is attenuated about 44×.
5. Zener dissipation, worst case: `5.1 V × 50 mA = 0.26 W`, fine for a 1 W 1N4733.
6. Resistor dissipation, worst case: `(20 − 5.1)² / 300 = 0.74 W`, so use a 2 W part.

* **3. Tricky Points Top Companies Ask:**
- **The load steals zener current.** A 30 mA load at 15 V in leaves only 3 mA for the zener: it leaves its knee and stops regulating. Design for minimum input voltage **and** maximum load current.
- **R_dyn ∝ 1/I.** At 5 mA the same zener might be 30–50 Ω. A current source instead of the resistor makes it far stiffer.
- **Voltage references beat zeners.** A TL431 or LM4040 gives R_dyn below 1 Ω at 1 mA and much better temperature stability. Use one below about 5 V.
- **Temperature coefficient:** zeners near 5.6–6.2 V have the smallest tempco; low-voltage zeners drift negative and high-voltage zeners drift positive.
- **Small-signal ≠ DC:** R_dyn predicts *changes* around an operating point. It does not give V_Z itself, which needs the datasheet's V_Z at its test current.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**For wiggles, a zener is just a small resistor.**" Swap it for R_dyn and use the divider equation: `ΔV_out = ΔV_in × R_dyn / (R + R_dyn)`.

* **5. Circuit Diagram:** ![KiCad schematic for Question 13](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_13.svg)
KiCad source: `schematics/kicad/q1_13.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: zener regulator with the input swinging between 15 V and 20 V](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_13.png)

**Key points (from the simulation):**

- Input swings **15 ↔ 20 V (5 V p-p)**.
- Output swings only **5.033 ↔ 5.147 V: ΔV_out = 114 mV**, 1/44 of the input change, exactly the 7 Ω / 307 Ω divider.
- Zener current swings **33 ↔ 50 mA**; `16 mA × 7 Ω = 114 mV` confirms the small-signal model.
- The zener here is a piecewise-linear knee plus 7 Ω, the same small-signal picture used in the hand calculation.

## Question 14: How do you size a Thévenin (split) termination for a 50 Ω line on a 3.3 V bus, and why terminate at all?

* **Source & Skill Tag:** [1] §1.2.5B Power transfer (footnote 15: matched loads on transmission lines) | PCB Design, SI & EMI/EMC
* **1. Direct Answer:**
A fast edge on a long trace sees the trace's characteristic impedance Z0 (here 50 Ω), not a short. If the far end is open, the wave reflects (`Γ = +1`), doubles, and then rings between the ends. To absorb it, the receiver end must look like Z0. A pull-up to 3.3 V and a pull-down to GND look, by Thévenin, like **R_top ∥ R_bot to V_th**. With 100 Ω / 100 Ω that's **50 Ω to 1.65 V**: matched to the line, and it also parks an idle line mid-rail. The cost is DC current all the time.

* **2. Step-by-Step Calculation:**
1. Thévenin of the pair: `R_th = 100 ∥ 100 = 50 Ω = Z0` ✔, `V_th = 3.3 × 100/200 = 1.65 V`.
2. Idle current through the pair: `3.3 V / 200 Ω = 16.5 mA` → `54 mW` per line.
3. Driver high (10 Ω output): `V = 1.65 + (3.3 − 1.65) × 50/(50 + 10) = 3.03 V`.
4. Driver low: `V = 1.65 × 10/60 = 0.275 V`.
5. Driver current when high: `(3.3 − 3.03)/10 Ω = 27.5 mA`, so check the driver's I_OH rating.
6. Unterminated, the first edge launches `3.3 × 50/(50 + 10) = 2.75 V`, which doubles at the open end to **5.5 V** on a 3.3 V input.

* **3. Tricky Points Top Companies Ask:**
- **When is a trace "long"?** When the edge time is shorter than about 2–3 round trips. FR-4 delay is roughly 6–7 ps/mm, so with a 0.3 ns edge, a few cm already matters.
- **Alternatives:** series termination (`R_s = Z0 − R_driver = 40 Ω` at the driver) uses no DC power but only works point-to-point. AC termination (R + C) blocks DC. Thévenin termination suits multi-drop buses and sets the idle level.
- **Z0 comes from the stack-up** (trace width, dielectric height, Er). Use the PCB tool's impedance calculator, and keep the reference plane unbroken under the trace.
- **The termination's supply becomes part of the signal.** Decouple the pull-up rail right at the resistors, or rail noise couples straight into the line.
- **Place it at the far end, after the last receiver,** with a short stub. A termination halfway along the line doesn't absorb the reflection.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Split termination = Thévenin in disguise.**" Make `R_top ∥ R_bot = Z0` and `V_th = V_cc · R_bot/(R_top + R_bot)`. Equal resistors of 2·Z0 give Z0 to mid-rail.

* **5. Circuit Diagram:** ![KiCad schematic for Question 14](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_14.svg)
KiCad source: `schematics/kicad/q1_14.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 3.3 V edge into a 50 Ω, 2 ns line, open end vs Thévenin termination](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_14.png)

**Key points (from the simulation):**

- Open far end: the 2.75 V incident wave doubles to a **5.5 V plateau** (Γ = +1), far above the 3.3 V rail.
- The wave reflects again at the 10 Ω driver (Γ = −0.67), so the receiver **rings down to about 1.4 V**, then back up, settling over many round trips (4 ns each).
- Thévenin-terminated: one **clean step from 0.275 V to 3.02 V** at t ≈ 3 ns (one line delay after the 1 ns edge). No reflection, as the hand calculation predicts.
- The small ripples on both traces come from modelling the line as 40 lumped LC sections; a real line is smoother.

## Question 15: How do you measure the Thévenin equivalent of an unknown source on the bench without shorting it?

* **Source & Skill Tag:** [1] §1.2.5 Thévenin equivalent circuit (Eq. 1.7) and multimeter loading (Exercise 1.7) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
`R_th = V_oc / I_sc` needs a short circuit, which can damage the source, trip its current limit, or push it out of its linear range. Instead, take two voltage readings:
- **Open circuit:** `V_oc = V_th`.
- **With a known load R_L:** gives `V_L`. Solving the divider gives `R_th = R_L × (V_oc/V_L − 1)`.

The **half-voltage method** is a quick check: adjust a pot until the voltage halves; the pot then equals R_th. Choose R_L so V_L drops 10–50 %, enough to measure accurately without stressing the source.

* **2. Step-by-Step Calculation:**
1. Open circuit (DMM only, 10 MΩ): `V_oc = 2.000 V`.
2. 10 kΩ load: `V_L = 1.818 V`.
3. `R_th = 10k × (2.000 / 1.818 − 1) = 10k × 0.1001 = 1.00 kΩ`.
4. Check with 1 kΩ: `V = 2.000 × 1k / (1k + 1k) = 1.000 V = V_oc/2` ✔.
5. DMM loading on the open-circuit reading: `1 kΩ / 10 MΩ = 0.01 %`, negligible here.
6. Inside the box (4 V, 2 k / 2 k): `V_th = 2 V`, `R_th = 2k ∥ 2k = 1 kΩ`. ✔

* **3. Tricky Points Top Companies Ask:**
- **Pick R_L near R_th.** If `R_L ≫ R_th`, V_L barely changes, and a 0.1 % meter error becomes a large R_th error. Aim for a 10–50 % drop.
- **Nonlinear sources** (regulators, batteries, sensor outputs) only have a *local* Thévenin model. Measure two loads near the real operating point (ΔV/ΔI), not open and short.
- **Same meter, same range** for both readings, so gain error cancels in the ratio.
- **High-impedance sources (MΩ):** the DMM itself is the load. Account for its 10 MΩ, or use it as the known R_L (Exercise 1.9 trick).
- **Never "measure current" by putting an ammeter straight across a voltage source.** That is a short circuit, and the classic way to blow the meter's fuse.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Two readings, one ratio.**" `R_th = R_L (V_oc/V_L − 1)`. If the voltage halves, `R_L = R_th`.

* **5. Circuit Diagram:** ![KiCad schematic for Question 15](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_15.svg)
KiCad source: `schematics/kicad/q1_15.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: unknown source measured open, with 10 kΩ and with 1 kΩ](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_15.png)

**Key points (from the simulation):**

- Open circuit: **2.000 V = V_th** (the 10 MΩ DMM causes only 0.01 % error).
- 10 kΩ load: **1.818 V → R_th = 10k × (2.000/1.818 − 1) = 1.00 kΩ**.
- 1 kΩ load: **1.000 V = V_oc / 2**, confirming `R_L = R_th`.
- Removing the load returns the voltage to 2.000 V. The measurement never stressed the source.

## Topic reference — T1.3: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.2.4 | Voltage sources and current sources | 8–9 | Q1.12 |
| §1.2.5 | Thévenin equivalent circuit | 9–12 | Q1.11, Q1.14, Q1.15 |
| §1.2.6 | Small-signal resistance | 12–13 | Q1.13 |
| §1.2.7 | An example: "It's too hot!" | 13 | background |
| App. D | Thévenin's theorem (proof) | 1107 | background |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T1.4 Signals: Sinusoids, Amplitudes, Decibels, Logic Levels and Signal Sources

A sinewave `V = A·sin(2πft)` is described by its amplitude A (peak), its peak-to-peak value 2A, or its rms value `A/√2 = 0.707·A`, the value used for power. Ratios are given in decibels: `dB = 10·log(P2/P1) = 20·log(V2/V1)`. Absolute levels need a stated reference: dBV (re 1 V rms) or dBm (re 1 mW into a stated load, usually 50 Ω). Edges are described by their 10–90 % rise time. Logic signals only need to land in the right band, LOW or HIGH.

## Question 16: Indian mains is 230 V rms, 50 Hz. What are the peak and peak-to-peak values, and why does the waveform shape matter for power?

* **Source & Skill Tag:** [1] §1.3.1–1.3.2 Sinusoidal signals, rms amplitude (footnote 18: average-responding meters) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
"230 V" is the rms value: the DC voltage that would heat a resistor equally. The waveform actually swings to **±325 V peak (650 V p-p)**, and that peak is what insulation, capacitors and MOSFETs must survive. After a simple rectifier, the DC bus charges to the peak, not to 230 V. For the same peak, the shape changes the rms value and therefore the power: a square wave delivers twice the power of a sine, and a triangle two-thirds. Cheap meters measure the average and scale it as if the signal were a sine, so they misread anything else. Use a "true rms" meter.

* **2. Step-by-Step Calculation:**
1. Peak: `230 × √2 = 325 V`; peak-to-peak: `650 V`. (US: `120 × √2 = 170 V`, `339 V p-p`.)
2. With +10 % mains tolerance: `253 V rms → 358 V peak`, so the bulk capacitor needs a 400 V rating.
3. Angular frequency: `ω = 2πf = 2π × 50 = 314 rad/s`; period 20 ms.
4. Same 10 V peak into 100 Ω: sine `V_rms = 7.07 V → 0.50 W`; square `V_rms = 10 V → 1.00 W`; triangle `V_rms = 10/√3 = 5.77 V → 0.333 W`.
5. An average-responding meter shows `1.11 × average|V|`: square → `1.11 × 10 = 11.1 V` (**11 % high**); triangle → `1.11 × 5 = 5.55 V` (**4 % low**).

* **3. Tricky Points Top Companies Ask:**
- **Component ratings use the peak.** X/Y safety capacitors, MOVs, bridge rectifiers and MOSFET V_DS are rated against the peak (plus surges), not against 230 V.
- **Crest factor** = peak / rms: sine 1.414, square 1, triangle 1.73. Rectifier input currents can exceed 3. Meters and current-sense ADCs must handle the peak without clipping.
- **rms adds as squares:** a 100 Hz hum of 10 mV rms and noise of 10 mV rms give `√(10² + 10²) = 14 mV rms`, not 20 mV.
- **Probing mains:** never ground-clip a scope to a live circuit. Use a differential probe or an isolation transformer for the device under test, never for the scope.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Peak = rms × 1.414, p-p = rms × 2.83.**" 230 V → 325 V peak → 650 V p-p. "**Square = 2× sine power, triangle = 2/3 of it**" at the same peak.

* **5. Circuit Diagram:** ![KiCad schematic for Question 16](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_16.svg)
KiCad source: `schematics/kicad/q1_16.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: sine, square and triangle of 10 V peak into 100 Ω, voltage and power](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_16.png)

**Key points (from the simulation):**

- All three reach ±10 V, but their rms values (dashed lines) are **10.00 V (square), 7.07 V (sine) and 5.77 V (triangle)**.
- Average power into 100 Ω: **1.00 W, 0.50 W and 0.333 W**, i.e. `V_rms²/R` in each case.
- Instantaneous sine power swings between 0 and 1 W at **twice the line frequency** (100 Hz). That's why bulk capacitors see 100 Hz ripple.
- An average-responding meter would read the square at **11.1 V** and the triangle at **5.55 V**; only true-rms gets 10.0 V and 5.77 V.

## Question 17: An LDO datasheet shows PSRR = 60 dB at 100 Hz and 20 dB at 1 MHz. What ripple reaches the 3.3 V output?

* **Source & Skill Tag:** [1] §1.3.2A Decibels (voltage ratio = 20 log) | Power Electronics & BMS
* **1. Direct Answer:**
Power-supply rejection ratio (PSRR) is a voltage ratio in dB: 60 dB = 1000×, 20 dB = 10×. So 200 mV p-p of 100 Hz hum becomes **0.2 mV**, but 50 mV p-p of 1 MHz switching ripple from an upstream buck only drops to **5 mV**. An LDO is excellent at low frequency and poor at switching frequencies, because its error amplifier runs out of gain there. If a sensitive rail (ADC reference, PLL, RF) needs clean power from a buck, add an LC or ferrite-bead + C filter ahead of the LDO, or choose an LDO specified for high PSRR at that frequency.

* **2. Step-by-Step Calculation:**
1. 60 dB → `10^(60/20) = 1000`; 20 dB → `10^(20/20) = 10`.
2. Hum at the output: `200 mV / 1000 = 0.2 mV p-p`.
3. Switching ripple at the output: `50 mV / 10 = 5 mV p-p`.
4. Total: about `5.2 mV p-p`, dominated by the 1 MHz part.
5. For a 12-bit ADC with a 3.3 V reference: `1 LSB = 0.8 mV`, so 5 mV of ripple on the reference is about ±3 LSB.
6. Adding an LC filter with 40 dB at 1 MHz (100×) brings the 1 MHz ripple to `5 mV / 100 = 50 µV`.

* **3. Tricky Points Top Companies Ask:**
- **dB for voltages uses 20 log, for power 10 log.** "PSRR 60 dB" means 1000× in voltage, not 10⁶.
- **PSRR falls with frequency, and also with low headroom.** Near dropout (e.g. 3.4 V in for a 3.3 V output) PSRR can collapse by 20–40 dB. Check the curve at the actual V_in − V_out.
- **The output capacitor and its ESR matter at high frequency.** Above the loop bandwidth, the output cap's impedance does the filtering.
- **Layout can undo PSRR.** If the input and output caps share a ground return, or the input trace runs next to the output, the ripple couples around the regulator.
- **Specify ripple as p-p or rms consistently.** For a sine, p-p = 2.83 × rms.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Every 20 dB is ×10 in voltage.**" 20 dB = 10×, 40 dB = 100×, 60 dB = 1000×; 6 dB ≈ 2×, 3 dB ≈ √2 in voltage (2× in power).

* **5. Circuit Diagram:** ![KiCad schematic for Question 17](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_17.svg)
KiCad source: `schematics/kicad/q1_17.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: LDO input with 100 Hz hum and 1 MHz ripple, and its output](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_17.png)

**Key points (from the simulation):**

- Input: **200 mV p-p** of 100 Hz hum plus a **50 mV p-p** 1 MHz band riding on it.
- Output: the 100 Hz hum shrinks to **0.2 mV** (60 dB) and is hidden inside a **≈ 5 mV p-p** band of 1 MHz ripple (20 dB).
- Zoom at 10 ms: input ripple 50 mV p-p, output ripple **5.0 mV p-p**, i.e. 20 dB.
- The LDO is modelled behaviourally: its frequency-dependent PSRR curve drives the output source.

## Question 18: You set a signal generator to 0 dBm at 1 MHz, but the scope shows 1.26 V p-p instead of 0.63 V p-p. Why?

* **Source & Skill Tag:** [1] §1.3.2A Decibels (0 dBm into 50 Ω) and §1.3.5 Signal sources | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The generator is a Thévenin source: an internal voltage (EMF) behind **50 Ω**. Its display assumes a **50 Ω load**, so it sets the EMF to twice the displayed amplitude: half is dropped in its own 50 Ω, half appears across the load. A scope input is 1 MΩ, effectively an open circuit, so you see the full EMF: **2×, or +6 dB**. Fix it by adding a 50 Ω feed-through terminator at the scope (or setting the scope input to 50 Ω), or by switching the generator's load setting to "High-Z". The same doubling happens with any 50 Ω instrument driving a high-impedance circuit.

* **2. Step-by-Step Calculation:**
1. 0 dBm = 1 mW. Into 50 Ω: `V_rms = √(P × R) = √(1 mW × 50) = 0.224 V rms`.
2. Peak: `0.224 × √2 = 0.316 V`; p-p: `0.632 V`.
3. Generator EMF: `2 × 0.316 = 0.632 V peak` (`1.265 V p-p`) behind 50 Ω.
4. Into 1 MΩ: `V = 0.632 × 1M/(1M + 50) ≈ 0.632 V peak = 1.265 V p-p` → `20 log(2) = +6.0 dB`.
5. The scope's 15 pF at 1 MHz is `1/(2π·1M·15p) = 10.6 kΩ`, negligible against 50 Ω.
6. Quick dBm ladder (50 Ω): 0 dBm = 0.632 V p-p; +10 dBm = 2 V p-p; +13 dBm ≈ 2.8 V p-p; −20 dBm = 63 mV p-p.

* **3. Tricky Points Top Companies Ask:**
- **"High-Z" vs "50 Ω" load setting** only changes what the generator *displays*; the actual output is the same. Interviewers check that you know the hardware doesn't change.
- **Cable reflections:** a 50 Ω cable driving an unterminated high-Z input is fine at 1 MHz, but at tens of MHz or with fast edges the unterminated end rings (see Question 14).
- **dBm assumes a stated impedance.** In audio, 0 dBm is often referenced to 600 Ω (0.775 V rms). Always say "dBm into 50 Ω".
- **Spectrum analysers are 50 Ω.** Connecting one to a high-impedance node loads the node and shows about 6 dB less than you expect, or far worse.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**0 dBm into 50 Ω = 0.632 V p-p.**" Every +10 dBm multiplies the voltage by about 3.16. An unterminated 50 Ω source reads 2× (+6 dB).

* **5. Circuit Diagram:** ![KiCad schematic for Question 18](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_18.svg)
KiCad source: `schematics/kicad/q1_18.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: generator set to 0 dBm, with and without a 50 Ω terminator at the scope](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_18.png)

**Key points (from the simulation):**

- With the 50 Ω terminator: **0.316 V peak = 0.632 V p-p = 0.224 V rms = 0 dBm**, exactly what the generator displays.
- Terminator removed (scope 1 MΩ only): **0.632 V peak = 1.265 V p-p**, twice the setting (+6 dB).
- The step is instant: the only change is the load in the Thévenin divider (50 Ω vs 1 MΩ).

## Question 19: A 10 MHz clock has 1 ns edges. What bandwidth do your probe and trace need, and what does a 100 MHz scope show?

* **Source & Skill Tag:** [1] §1.3.3D Square wave (rise time, 10–90 %, Figure 1.24) | PCB Design, SI & EMI/EMC
* **1. Direct Answer:**
Bandwidth is set by the **edge speed, not the clock frequency**. A single-pole system has `t_r = 0.35 / BW`, and rise times combine roughly as a root-sum-square: `t_measured ≈ √(t_signal² + t_system²)`. A 1 ns edge needs about 350 MHz just to come out as 1.4 ns, and 1 GHz to read close to 1 ns. A 100 MHz scope adds 3.5 ns of its own and shows **≈ 3.7 ns**: it hides the edge that causes ringing, crosstalk and EMI. For PCB work, think of a 1 ns edge as having content up to about `0.5/t_r = 500 MHz`. That's what the traces, return paths and decoupling must handle, even though the clock is "only" 10 MHz.

* **2. Step-by-Step Calculation:**
1. System rise time: 1 GHz → `0.35/1 GHz = 0.35 ns`; 350 MHz → `1.0 ns`; 100 MHz → `3.5 ns`.
2. Combined: `√(1² + 0.35²) = 1.06 ns`; `√(1² + 1²) = 1.41 ns`; `√(1² + 3.5²) = 3.64 ns`.
3. Equivalent single RC with 50 Ω: `C = 1/(2π × 50 × BW)` = 3.2 pF (1 GHz), 9.1 pF (350 MHz), 31.8 pF (100 MHz).
4. Rule for a measurement error under about 5 %: scope + probe rise time ≤ 1/3 of the signal's, so BW ≥ `3 × 0.35/1 ns ≈ 1 GHz`.
5. "Knee" frequency for SI: `0.5 / 1 ns = 500 MHz`.

* **3. Tricky Points Top Companies Ask:**
- **The probe counts too.** A 500 MHz scope with a 200 MHz passive probe and a 15 cm ground lead is a ~100 MHz system. Use the ground spring or a short tip adapter.
- **Ringing hidden by a slow scope:** a 100 MHz scope smooths away overshoot. A clean-looking edge on a slow scope proves nothing.
- **Fast edges are the EMI problem.** Slowing edges (series resistors, slew-rate control in MCU GPIO settings) reduces radiated emissions without changing the clock frequency.
- **Trace becomes a transmission line** when its delay exceeds about 1/6 of the rise time: 1 ns / 6 ≈ 170 ps ≈ 2.5 cm in FR-4.
- **10–90 % vs 20–80 %:** DDR and SerDes specs often quote 20–80 %; for a single-pole response that's about 0.62× the 10–90 % value. Compare like with like.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**BW × t_r = 0.35.**" 350 MHz ↔ 1 ns, 100 MHz ↔ 3.5 ns. Your measurement system should be **3–5× faster** than the edge you measure.

* **5. Circuit Diagram:** ![KiCad schematic for Question 19](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_19.svg)
KiCad source: `schematics/kicad/q1_19.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 10 MHz clock with 1 ns edges through 1 GHz, 350 MHz and 100 MHz bandwidth](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_19.png)

**Key points (from the simulation):**

- Source edge: **1.00 ns** (10–90 %).
- Through 1 GHz: **1.04 ns**, close to the truth.
- Through 350 MHz: **1.42 ns**, ≈ √2 × 1 ns, as the root-sum-square rule predicts.
- Through 100 MHz: **3.66 ns**: the bandwidth limit dominates, and the edge looks almost 4× slower than it really is.
- The 10 MHz square still looks "square" on the 100 ns time scale; only the zoomed edge shows the difference.

## Question 20: A 3.3 V LVCMOS output drives a 74HC gate powered from 5 V. Will it work? What are the noise margins?

* **Source & Skill Tag:** [1] §1.3.4 Logic levels (74LVC: 3.3 V supply, outputs within 0.4 V of the rails) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Not reliably. A 3.3 V LVCMOS output swings 0 to 3.3 V. A 74HC input at 5 V needs **V_IH = 0.7 × 5 V = 3.5 V** to guarantee a HIGH, so 3.3 V sits in its **undefined band**. It might work on the bench and fail with temperature or part variation, and the input may also draw extra current while it sits mid-rail. Between two 3.3 V LVCMOS parts the levels are fine: V_IL = 0.8 V, V_IH = 2.0 V, giving about **1.3 V high-side and 0.8 V low-side noise margins**. Fixes: use a 74HCT/AHCT part (TTL thresholds, V_IH = 2.0 V), a level shifter, or an open-drain output with a pull-up to 5 V.

* **2. Step-by-Step Calculation:**
1. LVCMOS 3.3 V receiver: `V_IL = 0.8 V`, `V_IH = 2.0 V`.
2. LVCMOS driver at light load: `V_OH ≈ 3.2–3.3 V`, `V_OL ≈ 0.1 V`. At rated current (24 mA): `V_OH ≥ 2.4 V`, `V_OL ≤ 0.4 V`.
3. Noise margins (light load): `NM_H = V_OH − V_IH = 3.3 − 2.0 = 1.3 V`; `NM_L = V_IL − V_OL = 0.8 − 0.1 = 0.7 V`.
4. Worst case at 24 mA: `NM_H = 2.4 − 2.0 = 0.4 V`; `NM_L = 0.8 − 0.4 = 0.4 V`.
5. 74HC at 5 V: `V_IH = 3.5 V > 3.3 V` → **negative** high-side margin (−0.2 V).
6. 74HCT at 5 V: `V_IH = 2.0 V` → `NM_H = 1.3 V` ✔.

* **3. Tricky Points Top Companies Ask:**
- **Overshoot and undershoot.** Trace inductance and input capacitance ring. Undershoot below −0.5 V exceeds the absolute-maximum rating and forward-biases the input's protection diode. Add a series resistor at the driver.
- **5 V-tolerant inputs:** the reverse direction (a 5 V output into a 3.3 V input) needs a 5 V-tolerant input (74LVC is) or a divider/shifter. Otherwise the clamp diode back-powers the 3.3 V rail.
- **Floating CMOS inputs** drift into the undefined band, draw shoot-through current and oscillate. Always tie unused inputs high or low.
- **Slow edges in the undefined band** cause multiple transitions with noise. Use a Schmitt-trigger input (74LVC1G17) for slow or noisy signals.
- **Ground bounce** shifts the receiver's 0 V reference, which eats directly into the noise margin.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**CMOS thresholds scale with the supply (30 % / 70 %); TTL-style thresholds are fixed (0.8 V / 2.0 V).**" A 3.3 V output can drive 'HCT' (fixed 2.0 V) but not 'HC' at 5 V (70 % = 3.5 V).

* **5. Circuit Diagram:** ![KiCad schematic for Question 20](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_20.svg)
KiCad source: `schematics/kicad/q1_20.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 3.3 V LVCMOS edge through 33 Ω and 20 nH into 15 pF, with logic thresholds](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_20.png)

**Key points (from the simulation):**

- Steady HIGH is **3.3 V**: comfortably inside the LVCMOS HIGH band (≥ 2.0 V) but **below the 74HC's 3.5 V** threshold.
- Rising edges ring up to **3.88 V**, so the 74HC input briefly crosses 3.5 V and then falls back below it: exactly the kind of marginal behaviour that fails intermittently.
- Falling edges undershoot to **−0.58 V**, just past the −0.5 V absolute-maximum line. A larger series resistor or shorter trace would damp it.
- The orange band (0.8–2.0 V) is where a receiver's output is undefined. The edges cross it in about 1 ns, which is fine for a fast edge, but a slow or noisy edge lingering there would cause glitches.

## Topic reference — T1.4: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.3.1 | Sinusoidal signals | 14 | Q1.16 |
| §1.3.2 | Signal amplitudes and decibels | 14–15 | Q1.16, Q1.17, Q1.18 |
| §1.3.3 | Other signals (ramp, square wave, pulses) | 15–17 | Q1.19 |
| §1.3.4 | Logic levels | 17 | Q1.20 |
| §1.3.5 | Signal sources | 17–18 | Q1.18 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T1.5 Capacitors and the RC Time Constant

A capacitor stores charge `Q = CV`, so its current follows the *rate of change* of voltage: `I = C·dV/dt` (1 mA into 1 µF ramps at 1000 V/s). Through a resistor it charges and discharges exponentially with time constant `τ = RC`: 63 % of the way after 1 τ, 99 % after 5 τ, rise time (10–90 %) = 2.2 τ, and `t = RC·ln(V_f/(V_f − V))` to reach any voltage. It stores energy `½CV²`.

## Question 21: A 10 V step drives R1 = R2 = 10 kΩ with 0.1 µF across R2. What does the capacitor voltage do?

* **Source & Skill Tag:** [1] §1.4.2A–C Time constant, decay to equilibrium, simplification by Thévenin equivalents (Exercise 1.17) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Don't write differential equations: replace everything the capacitor sees with its Thévenin equivalent. The divider looks like **5 V behind 10k ∥ 10k = 5 kΩ**, so the capacitor charges exponentially toward **5 V (not 10 V)** with `τ = 5 kΩ × 0.1 µF = 0.5 ms`. It is at 63 % (3.16 V) after 0.5 ms and within 1 % after 2.5 ms. When the input returns to 0 V, it discharges through the same 5 kΩ with the same τ. At the instant of the step, the capacitor is still at 0 V, so it acts like a short: all 1 mA through R1 flows into C, and none through R2.

* **2. Step-by-Step Calculation:**
1. Thévenin: `V_th = 10 × 10k/(10k + 10k) = 5 V`; `R_th = 10k ∥ 10k = 5 kΩ`.
2. `τ = R_th × C = 5 kΩ × 0.1 µF = 0.5 ms`.
3. `V(t) = 5 V × (1 − e^(−t/0.5 ms))`: at 0.5 ms → `3.16 V`; at 2.5 ms (5 τ) → `4.97 V`.
4. Time to reach 2.5 V (half): `t = τ·ln(5/(5 − 2.5)) = 0.693 τ = 0.35 ms`.
5. 10–90 % rise time: `2.2 τ = 1.1 ms`.
6. Initial capacitor current: `I = 10 V / 10 kΩ = 1 mA` (C at 0 V shorts R2). Discharge starts at `−5 V / 5 kΩ = −1 mA`.

* **3. Tricky Points Top Companies Ask:**
- **The final value is set by the DC divider, not the source.** "It charges to 10 V" is the classic wrong answer.
- **τ uses the resistance the capacitor sees,** with the sources zeroed: R1 ∥ R2, not R1 + R2 and not R1 alone.
- **At t = 0⁺ a capacitor is a short; at t = ∞ it's an open.** Those two snapshots give the initial current and the final voltage with no maths.
- **Real capacitors:** X7R ceramics lose capacitance with DC bias (a 0.1 µF 0603 at 5 V may be 0.07 µF) and have ±10–20 % tolerance. Use C0G or film parts if τ must be accurate.
- **Driving from logic:** the source must supply 1 mA at the edge. A weak GPIO with 50 Ω output adds a little to R_th and slows the edge.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**63 % at τ, 99 % at 5 τ; rise time = 2.2 τ; half-way at 0.7 τ.**" And "**1 kΩ × 1 µF = 1 ms**".

* **5. Circuit Diagram:** ![KiCad schematic for Question 21](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_21.svg)
KiCad source: `schematics/kicad/q1_21.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 10 V step into a 10k/10k divider with 0.1 µF](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_21.png)

**Key points (from the simulation):**

- The capacitor charges toward **5 V**, the Thévenin voltage, while the input sits at 10 V.
- **3.16 V at t = τ = 0.5 ms** (63 %) and **4.97 V at 5 τ** (99.3 %).
- Measured 10–90 % rise time: **1.10 ms = 2.2 τ**.
- Capacitor current jumps to **1.00 mA** at the step and decays with the same τ. At turn-off it reverses to **−1 mA** and the voltage falls to 37 % (1.84 V) after one τ.

## Question 22: You hot-plug a 12 V supply into a board with 220 µF of bulk capacitance. How large is the inrush, and how do you tame it?

* **Source & Skill Tag:** [1] §1.4.1 Capacitors (I = C dV/dt, energy ½CV²) and §1.4.2E (series resistor limits the charging current) | Power Electronics & BMS
* **1. Direct Answer:**
An empty capacitor looks like a short at the instant of connection, so the current is limited only by the path resistance: cable, connector, PCB and the capacitor's ESR. With 0.2 Ω that's **12 V / 0.2 Ω = 60 A** for tens of microseconds. That can weld or pit connector contacts, trip the upstream supply's current limit, or collapse other loads on the same rail. Since `I = C·dV/dt`, the fix is to make **dV/dt slow**. A load switch or hot-swap controller with soft-start ramps the output over a few ms: 0 → 12 V in 5 ms gives only `220 µF × 2.4 V/ms = 0.53 A`. Other options are an NTC inrush limiter or a series resistor that gets bypassed after start-up.

* **2. Step-by-Step Calculation:**
1. Hard plug: `I_peak = V / R_path = 12 / 0.2 = 60 A`; `τ = 0.2 Ω × 220 µF = 44 µs`.
2. Stored energy at the end: `½CV² = ½ × 220 µF × 12² = 15.8 mJ`.
3. Energy burned in the path resistance while charging is **also ½CV² = 15.8 mJ**, whatever the resistance: it's all dumped in about 200 µs, mostly in the connector contacts.
4. Soft-start over 5 ms: `dV/dt = 12 V / 5 ms = 2.4 V/ms`; `I = 220 µF × 2.4 V/ms = 0.53 A`, about 110× less.
5. Soft-start loss: the pass FET drops the difference voltage; with `I ≈ 0.53 A` average over 5 ms, it dissipates roughly the same ½CV² = 15.8 mJ, spread over 5 ms. That's within the safe operating area (SOA) of a small MOSFET.

* **3. Tricky Points Top Companies Ask:**
- **The energy loss doesn't depend on R** (Exercise 1.14's result): a hard plug wastes ½CV² in the contacts; soft-start moves that same energy into a FET that is rated for it.
- **Cable inductance** turns the hard plug into an LC circuit: the bus can ring up to nearly 2 × 12 V and destroy a 16 V-rated part. That's why hot-plug inputs often need a TVS diode.
- **MOSFET SOA** must cover the ramp (V_DS × I for milliseconds), not just R_DS(on). Check the SOA curve at the actual pulse length.
- **Downstream regulators with UVLO** may start drawing load current halfway up the ramp. Size the soft-start for C·dV/dt plus the load current.
- **BMS context:** connecting a battery pack to a motor controller's input capacitors is the same problem. Pre-charge resistors and relays exist for exactly this reason.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**I = C·dV/dt: fast dV/dt means huge I.**" 100 µF at 1 V/µs is 100 A; at 1 V/ms it's 0.1 A. Charging any capacitor from a fixed supply wastes **as much energy as it stores**.

* **5. Circuit Diagram:** ![KiCad schematic for Question 22](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_22.svg)
KiCad source: `schematics/kicad/q1_22.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 12 V hot-plug into 220 µF, hard switch vs 5 ms soft-start](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_22.png)

**Key points (from the simulation):**

- Hard plug: inrush peaks at **59 A** (12 V / 0.2 Ω) and decays with **τ = 44 µs**: over in about 0.2 ms.
- Soft-start: the capacitor voltage ramps 0 → 12 V in 5 ms and the current is a flat **0.53 A** (= C·dV/dt) during the ramp, then falls to zero.
- Same final charge and the same 15.8 mJ stored, with about **110× less peak current**.

## Question 23: You delay a 3.3 V logic edge with 15 kΩ and 1 nF into a 74LVC1G17 Schmitt buffer. What delay do you get, and why is the output pulse longer than the input?

* **Source & Skill Tag:** [1] §1.4.2D A circuit example: time-delay circuit (Figure 1.37, 0.7 RC to 50 %) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The RC node rises exponentially with `τ = 15 kΩ × 1 nF = 15 µs`. The buffer switches when the node crosses its threshold, so the delay is `t = τ·ln(V_cc/(V_cc − V_T))`. At a mid-supply threshold that's the textbook **0.7 τ ≈ 10 µs**. A Schmitt-trigger input has *two* thresholds, though: it switches high at V_T+ ≈ 1.8 V and low at V_T− ≈ 1.1 V. The rising delay is `τ·ln(3.3/1.5) = 11.8 µs`, but the falling delay is longer, `τ·ln(V_start/1.1)`, so **the output pulse comes out several µs wider** than the input. The Schmitt trigger (hysteresis) is still the right choice: a plain buffer on a slow RC edge can chatter as noise crosses the threshold several times.

* **2. Step-by-Step Calculation:**
1. `τ = 15 kΩ × 1 nF = 15 µs`.
2. Rising delay to V_T+ = 1.8 V: `15 µs × ln(3.3/(3.3 − 1.8)) = 15 × 0.788 = 11.8 µs`.
3. During a 50 µs input pulse (3.3 τ), the node only reaches `3.3 × (1 − e^(−3.33)) = 3.18 V`.
4. Falling delay to V_T− = 1.1 V: `15 µs × ln(3.18/1.1) = 15 × 1.062 = 15.9 µs`.
5. Output width: `50 − 11.8 + 15.9 = 54.1 µs` (input 50 µs).
6. With an ideal mid-rail threshold (1.65 V) both delays would be `0.693 τ = 10.4 µs` and the width would stay 50 µs.

* **3. Tricky Points Top Companies Ask:**
- **Threshold spread is the real tolerance.** V_T+ and V_T− vary from part to part and with V_cc and temperature (roughly ±0.2 V), so the delay varies ±15 % even with perfect R and C. Don't use RC delays where timing must be precise.
- **Pulses shorter than ~3 τ** never reach full amplitude, so the falling delay shrinks and very short pulses disappear entirely. This doubles as a crude glitch filter.
- **Slow edges into a plain CMOS input** cause shoot-through current and multiple transitions. A Schmitt input avoids both.
- **Use C0G/NP0 capacitors** for timing: X7R loses capacitance with voltage and temperature.
- **Power-on reset (POR) RCs** have the same issue: the reset threshold and rail ramp-rate decide the actual reset width.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Half-way takes 0.7 RC.**" For any threshold: `t = RC·ln(V_f/(V_f − V_T))`. With a Schmitt input, **rising and falling delays differ, so pulse widths change.**

* **5. Circuit Diagram:** ![KiCad schematic for Question 23](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_23.svg)
KiCad source: `schematics/kicad/q1_23.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: RC delay with Schmitt thresholds and the resulting output pulse](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_23.png)

**Key points (from the simulation):**

- The RC node crosses **V_T+ = 1.8 V after 11.8 µs** = τ·ln(3.3/1.5).
- The node peaks at only **3.18 V** (the 50 µs pulse is 3.3 τ), then crosses **V_T− = 1.1 V after 15.9 µs**.
- The output pulse is **54.1 µs wide**: 4 µs wider than the 50 µs input, purely because of the hysteresis.

## Question 24: A chip draws 0.2 A bursts lasting 20 ns from a 3.3 V rail fed through 10 nH of plane and via inductance. How much decoupling does it need?

* **Source & Skill Tag:** [1] §1.4.1 Capacitors (Q = CV, bypass application, footnote 22: "don't omit bypass capacitors") | PCB Design, SI & EMI/EMC
* **1. Direct Answer:**
For the first nanoseconds, the regulator can't help: its current has to come through inductance, and `V = L·di/dt` makes the rail collapse. A local decoupling capacitor supplies the burst's charge instead: `Q = I·Δt = 0.2 A × 20 ns = 4 nC`. The droop is then `ΔV = Q/C`, so 100 nF gives 40 mV and 10 nF gives 400 mV. In practice the capacitor's own **mounting inductance (ESL)** adds `L·di/dt` on top: 1 nH at 0.1 A/ns is another 100 mV. That's why decaps must sit right at the power pins, with short wide connections and vias straight to the plane, and why designs use several sizes in parallel.

* **2. Step-by-Step Calculation:**
1. Charge per burst: `Q = 0.2 A × 20 ns = 4 nC`.
2. Required C for 50 mV droop: `C ≥ Q/ΔV = 4 nC / 50 mV = 80 nF` → use 100 nF.
3. Droop from charge: 100 nF → `40 mV`; 10 nF → `400 mV`.
4. ESL kick: edge `di/dt = 0.2 A / 2 ns = 0.1 A/ns`; `1 nH × 0.1 A/ns = 100 mV`.
5. With no decap: `10 nH × 0.1 A/ns = 1 V` drop on the edge, then LC ringing.
6. The capacitor's self-resonance: `f = 1/(2π√(LC)) = 1/(2π√(1 nH × 100 nF)) ≈ 16 MHz`. Above that it behaves like an inductor, so small values (1–10 nF) are added for higher frequencies.

* **3. Tricky Points Top Companies Ask:**
- **ESL beats C at high frequency.** A 100 nF 0402 with 1 nH of mounting inductance is just an inductor above about 16 MHz. Placement and via design matter more than the capacitance value.
- **Mounting inductance:** two vias per pad, placed at the pad ends, can halve it. Long thin traces from the pad to the via can double it.
- **X7R DC-bias derating:** a 100 nF 0402 X7R rated 6.3 V may only have about 60 nF at 3.3 V.
- **Anti-resonance:** two different capacitor values in parallel can form a high-impedance peak between their resonances. Check the PDN impedance curve (target impedance `Z = ΔV/I = 50 mV / 0.2 A = 0.25 Ω`) in a simulator.
- **The return path is half the loop.** Decoupling only works if the capacitor's ground connects straight to the chip's ground pin through the plane.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**C = I·Δt/ΔV, then fight the nH.**" 1 A for 1 ns needs 20 nF for 50 mV; every 1 nH costs 1 mV per mA/ns of di/dt.

* **5. Circuit Diagram:** ![KiCad schematic for Question 24](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_24.svg)
KiCad source: `schematics/kicad/q1_24.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 0.2 A, 20 ns load burst with no decap, 10 nF and 100 nF](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_24.png)

**Key points (from the simulation):**

- **No decap:** the rail swings between **2.08 V and 4.67 V**: the 10 nH supply inductance rings with the chip's own 0.5 nF of on-die capacitance at about 70 MHz.
- **10 nF:** dips to **3.06 V**: the 4 nC burst is too much for 10 nF (Q/C = 0.4 V), and the 10 nH + 10 nF pair rings slowly afterwards.
- **100 nF:** dips to **3.14 V**, about 0.16 V. Only 40 mV of that is Q/C; the rest is the 1 nH mounting inductance and ringing, so placement matters as much as value.
- The chip model includes 0.5 nF of on-die capacitance, which every real IC has.

## Question 25: After unplugging a mains-powered board, its 47 µF bulk capacitor sits at 325 V. How long until it's safe to touch, and how do you size the bleeder?

* **Source & Skill Tag:** [1] §1.4.2A–B RC discharge (V = V0·e^(−t/RC), Eq. 1.22) and §1.4.1 energy ½CV² | Lab Debugging & Bring-Up
* **1. Direct Answer:**
A charged capacitor holds its voltage after the power is gone: 47 µF at 325 V stores **½CV² = 2.5 J**, enough to injure. A bleeder resistor across it discharges it exponentially. With 220 kΩ, `τ = 10.3 s` and the voltage drops below a commonly used 50 V touch-safe level after **`t = τ·ln(325/50) = 19.4 s`**. A smaller bleeder is faster but burns power all the time the unit is on: `V²/R`. On the bench, **always measure the bus with a meter before touching**, and discharge through a resistor, never with a screwdriver.

* **2. Step-by-Step Calculation:**
1. Energy: `½ × 47 µF × 325² = 2.48 J`.
2. `τ = 220 kΩ × 47 µF = 10.3 s`; after one τ: `325 × 0.368 = 120 V`.
3. Time to 50 V: `t = τ·ln(325/50) = 10.3 × 1.87 = 19.4 s`.
4. Bleeder dissipation while running: `325² / 220k = 0.48 W`.
5. With 100 kΩ: `τ = 4.7 s`, 50 V after `8.8 s`, but `325² / 100k = 1.06 W`, which is wasted standby power.
6. Resistor voltage rating: one 0805 is typically rated about 150 V, so use two 110 kΩ 1206 parts (200 V each) in series, each seeing 163 V.

* **3. Tricky Points Top Companies Ask:**
- **Working voltage, not just power.** A single small SMD resistor across 325 V can arc or drift even if its power is fine. Split it into series parts and respect creepage distances on the PCB.
- **Standby power regulations** (e.g. < 0.1–0.3 W no-load) push bleeders up to MΩ, which makes discharge slow. Some designs use an active discharge (an X-cap discharge IC or a switched bleeder).
- **"Safe" levels** depend on the standard (often 60 V DC or less, or a stored-energy limit). Quote the standard your product follows.
- **Dielectric absorption:** an electrolytic that has been shorted can recover a few volts after a while. Leave a resistor across caps in storage.
- **X-capacitors across the mains** must discharge too: safety standards typically require the plug pins to fall below a safe voltage within about 1 s.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**t = τ·ln(V_start / V_safe).**" From 325 V to 50 V is about **2 τ**; 5 τ gets to under 1 %. Bleeder power = V²/R all the time.

* **5. Circuit Diagram:** ![KiCad schematic for Question 25](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_25.svg)
KiCad source: `schematics/kicad/q1_25.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 47 µF at 325 V discharging through a 220 kΩ or 100 kΩ bleeder](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_25.png)

**Key points (from the simulation):**

- Starting at **325 V with 2.5 J stored**.
- 220 kΩ: **120 V at τ = 10.3 s** (37 %), and **below 50 V after 19.4 s**.
- 100 kΩ: below 50 V after **8.8 s**, at the cost of 1.06 W of permanent dissipation.
- After about 60 s (≈ 6 τ for 220 kΩ) the bus is essentially at 0 V.

## Topic reference — T1.5: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.4.1 | Capacitors | 18–21 | Q1.22, Q1.24, Q1.25 |
| §1.4.2 | RC circuits: V and I versus time | 21–25 | Q1.21, Q1.22, Q1.23, Q1.25 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T1.6 RC Differentiators and Integrators

Swap the R and C of an RC network and you get two opposite tools. **C in series, R to ground** makes a differentiator: `V_out ≈ RC·dV_in/dt`, valid while V_out stays much smaller than V_in, i.e. RC is short compared with the signal's edges (`RC ≪ 1/ω`). **R in series, C to ground** makes an integrator: `V_out ≈ (1/RC)∫V_in dt`, valid while V_out ≪ V_in, i.e. RC is long compared with the signal's period. In the frequency domain these are just the RC high-pass and low-pass filters, used well below or well above their −3 dB frequency.

## Question 26: A 5 V step with a 1 V/ns slew drives a 1 pF capacitor into 50 Ω. What comes out, and when is this a good differentiator?

* **Source & Skill Tag:** [1] §1.4.3 Differentiators (Figures 1.41–1.44) and §1.7.10 | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The capacitor passes a current proportional to the input's slope, `I = C·dV/dt`, and the resistor turns that current into a voltage: `V_out = RC·dV_in/dt`. With RC = 50 ps and a 1 V/ns ramp, the output is a **flat 50 mV plateau that lasts exactly as long as the ramp**, and halving the slew rate halves the plateau. The approximation holds because RC (50 ps) is much shorter than the edge (5 ns), so V_out stays tiny compared with V_in. Make RC comparable to the edge time and the output becomes a rounded exponential pulse instead of an accurate derivative. Classic uses: edge detectors (100 pF + 10 kΩ, τ = 1 µs, producing a spike on each transition) and measuring a signal's slew rate.

* **2. Step-by-Step Calculation:**
1. `RC = 50 Ω × 1 pF = 50 ps`.
2. Slews: 5 V in 5 ns → 1 V/ns; in 10 ns → 0.5 V/ns; in 20 ns → 0.25 V/ns.
3. Outputs: `50 ps × 1 V/ns = 50 mV`; `25 mV`; `12.5 mV`.
4. Validity check: `V_out / V_in = 50 mV / 5 V = 1 % ≪ 1` ✔. Equivalently, RC (50 ps) ≪ t_rise (5 ns).
5. Frequency view: −3 dB at `1/(2π × 50 ps) = 3.2 GHz`. The step's content (up to `0.35/5 ns = 70 MHz`) is far below it, so the circuit acts as an ideal differentiator.
6. Edge detector (100 pF + 10 kΩ, τ = 1 µs) on a 5 V logic edge: a spike of nearly 5 V, back to 37 % after 1 µs.

* **3. Tricky Points Top Companies Ask:**
- **Validity condition:** `RC ≪ t_rise` (time domain) or `ω ≪ 1/RC` (frequency domain). Both say "V_out ≪ V_in".
- **Loading the source:** at the edge, the capacitor looks like a short, so the source sees just R (50 Ω). A weak driver can't supply `V/R`.
- **Negative spikes on falling edges** go below ground. A following logic gate's input clamp diode conducts. This is fine for a buffer with internal clamps, but dangerous for an ADC input.
- **Parasitics at GHz:** at 1 V/ns, 1 nH of lead inductance and the probe's own capacitance distort the result (the reference's fastest measurement already showed it). Measure with a 50 Ω scope input.
- **An op-amp differentiator** amplifies high-frequency noise without limit, so real ones add a resistor in series with C to cap the gain.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Differentiator: V_out = RC × slope.**" 50 ps × 1 V/ns = 50 mV. It only works while V_out ≪ V_in, i.e. RC is much faster than the edge.

* **5. Circuit Diagram:** ![KiCad schematic for Question 26](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_26.svg)
KiCad source: `schematics/kicad/q1_26.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 5 V steps at three slew rates through a 1 pF / 50 Ω differentiator](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_26.png)

**Key points (from the simulation):**

- Three 5 V ramps at **1, 0.5 and 0.25 V/ns** (5, 10, 20 ns long).
- Output plateaus of **50.0 mV, 25.0 mV and 12.5 mV**, exactly RC × slope, each lasting as long as its ramp.
- The plateau corners round off within about 5 × RC = 0.25 ns, invisible at this scale, which confirms the circuit is fast enough to differentiate these edges.

## Question 27: A 10 kHz, 50 % PWM from a 3.3 V GPIO feeds 10 kΩ + 1 µF as a DAC. What's the output, its ripple, and its settling time?

* **Source & Skill Tag:** [1] §1.4.4 Integrators (V_out ≪ V_in condition, Figure 1.47) and §1.7.10 | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
An RC low-pass used with τ ≫ the PWM period acts as an integrator. It averages the waveform, so the output settles at **D × 3.3 V = 1.65 V**, with a small triangular ripple. Because the ripple is a tiny piece of each exponential, the slopes are nearly straight: `V_pp ≈ V·D(1−D)·T/τ ≈ 8 mV`. The cost of a big τ is speed: it takes **about 5τ = 50 ms** to settle after a duty-cycle change. With τ = 0.1 ms (10 nF) it settles almost at once, but each half-period is a full exponential, and the ripple is about 0.8 V p-p: useless as a DAC.

* **2. Step-by-Step Calculation:**
1. `τ = 10 kΩ × 1 µF = 10 ms`; PWM period `T = 100 µs`, so `τ/T = 100` ✔ (integrator regime).
2. DC output: `D × V = 0.5 × 3.3 = 1.65 V`.
3. Ripple: `3.3 × 0.5 × 0.5 × 100 µs / 10 ms = 8.25 mV p-p` (0.5 % of full scale).
4. Settling to 1 % (≈ 1 LSB of a 7-bit DAC): `t = τ·ln(100) = 4.6 τ = 46 ms`.
5. τ = 0.1 ms instead: τ/T = 1, not an integrator any more; ripple ≈ 0.8 V p-p.
6. Two-stage RC (e.g. 2 × 10 kΩ + 100 nF) gives `40 dB/decade`, i.e. much less ripple at the same settling time.

* **3. Tricky Points Top Companies Ask:**
- **Ripple vs speed is a hard trade-off with one RC.** Raise the PWM frequency (ripple ∝ T) or use a second-order filter rather than just a bigger τ.
- **Accuracy depends on the GPIO's rails:** V_OH and V_OL depend on load and supply, so the DAC's gain error equals the 3.3 V rail's error. Buffer the output and use a clean supply or reference for the driver.
- **Loading:** any load on V_DAC forms a divider with the 10 kΩ. Buffer it with an op-amp follower.
- **Resolution:** a 10-bit PWM at 10 kHz needs a 10 MHz timer clock. The filter must bring ripple below 1 LSB (3.2 mV) for the extra bits to mean anything.
- **Integrator error:** the output is only an accurate integral while V_out ≪ V_in. When V_out reaches about 10 % of V_in, the slope is already 10 % off.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**PWM DAC ripple ≈ V·D(1−D)·T/τ; settling ≈ 5τ.**" Worst ripple is at 50 % duty. Integrator rule: **τ ≫ T**.

* **5. Circuit Diagram:** ![KiCad schematic for Question 27](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_27.svg)
KiCad source: `schematics/kicad/q1_27.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 10 kHz PWM through 10 kΩ + 1 µF and 10 kΩ + 10 nF](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_27.png)

**Key points (from the simulation):**

- τ = 10 ms: the output rises like an RC charge (**1.04 V at 10 ms**, 63 % of 1.65 V) and settles at **1.65 V** after about 50 ms.
- Zoomed at the end: a clean **triangle of about 8 mV p-p** at 10 kHz, the integrator regime (τ ≫ T).
- τ = 0.1 ms: settles in well under 1 ms but rides a **~0.8 V p-p** band of exponential segments. It's no longer an integrator.

## Question 28: A regulator's soft-start pin sources 2 µA into a 10 nF capacitor. How long until the output reaches regulation, and why use a current source instead of a resistor?

* **Source & Skill Tag:** [1] §1.4.4A Ramp generators (constant current into C, Figures 1.48–1.49, Exercise 1.18) | Power Electronics & BMS
* **1. Direct Answer:**
A constant current into a capacitor gives a **perfectly straight ramp**: `dV/dt = I/C = 2 µA / 10 nF = 0.2 V/ms`. Many regulators let their reference follow this soft-start (SS) voltage until it passes V_REF (0.8 V here), so the output rises linearly and reaches regulation after `C·V/I = 4 ms`. A resistor from a fixed voltage, by contrast, gives a slowing exponential: same starting slope, but it reaches 0.8 V later and keeps curving. A linear ramp keeps the inrush current `C_out·dV_out/dt` constant over the whole start-up; an exponential front-loads it. The current source "runs out" only at its compliance voltage, where the ramp stops.

* **2. Step-by-Step Calculation:**
1. Slope: `I/C = 2 µA / 10 nF = 0.2 V/ms`.
2. Time to V_REF = 0.8 V: `t = C·V/I = 10 nF × 0.8 V / 2 µA = 4.0 ms`.
3. Equivalent RC with the same 2 µA starting current from 3 V: `R = 3 V / 2 µA = 1.5 MΩ`, `τ = 15 ms`.
4. RC time to 0.8 V: `τ·ln(3/(3 − 0.8)) = 15 × 0.310 = 4.65 ms`. Longer, and the slope has already fallen 27 %.
5. Output inrush with the linear ramp (3.3 V out, 100 µF): `C·dV/dt = 100 µF × 3.3 V / 4 ms = 83 mA`, constant.
6. Exercise 1.18 check: 1 mA into 1 µF reaches 10 V in `C·V/I = 10 ms`.

* **3. Tricky Points Top Companies Ask:**
- **The SS current has a tolerance** (often ±20–30 %) and the SS capacitor is usually X7R. Expect the start-up time to vary ±30–40 %. Don't rely on it for sequencing that needs precision.
- **Leakage at µA levels:** a 2 µA source into a dirty or humid board with 1 MΩ of leakage loses 0.8 V / 1 MΩ = 0.8 µA (40 %!). Keep the SS node short and clean.
- **Pre-biased start-up:** if the output is already partly charged, a good controller doesn't discharge it. Check the datasheet's "pre-bias" behaviour.
- **Sequencing:** tie several regulators' SS pins together (where allowed) or use power-good signals to bring rails up in order. FPGAs and SoCs often require a specific order.
- **Ramp ends at compliance:** the current source saturates near its supply (here 3 V), after which the SS pin just sits there. That's harmless, since regulation has already started.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Current into C makes a straight line: t = C·V/I.**" 1 µA into 1 nF is 1 V/ms. A resistor gives the same start but bends over (only 63 % at τ).

* **5. Circuit Diagram:** ![KiCad schematic for Question 28](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_28.svg)
KiCad source: `schematics/kicad/q1_28.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 2 µA ramp vs 1.5 MΩ RC into 10 nF](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_28.png)

**Key points (from the simulation):**

- Current-source ramp: a **straight line at 0.2 V/ms**, crossing V_REF = 0.8 V after **4.0 ms**.
- RC with the same starting current: crosses 0.8 V after **4.7 ms** and keeps bending toward 3 V (τ = 15 ms).
- The ramp stops at about **3 V**, where the current source runs out of compliance; the RC is still creeping upward at the end of the plot.

## Question 29: A 3.3 V clock with 1 ns edges runs next to a signal net, with 0.5 pF of coupling. How big is the crosstalk if the victim is high-impedance vs driven by 50 Ω?

* **Source & Skill Tag:** [1] §1.4.3A Unintentional capacitive coupling (Figure 1.45) | PCB Design, SI & EMI/EMC
* **1. Direct Answer:**
The coupling capacitance and the victim's own impedance form an accidental **differentiator**. If the victim is **strongly driven** (50 Ω), its RC is tiny (`50 Ω × 5.5 pF = 0.28 ns`, shorter than the 1 ns edge), so it behaves like a true differentiator: `V = R·C_c·dV/dt = 50 × 0.5 pF × 3.3 V/ns ≈ 82 mV`, lasting only as long as the edge. If the victim is **high-impedance** (a 10 kΩ pull-down, open-drain line or reset pin), its RC is long (55 ns), so the edge passes straight through the capacitive divider: `3.3 V × 0.5/(0.5 + 5) ≈ 0.3 V`, decaying over about 55 ns, with a negative spike on the falling edge. Fixes: lower the victim's impedance, increase the spacing (C_c falls quickly with distance), add a ground guard trace or plane between them, or slow the aggressor's edges.

* **2. Step-by-Step Calculation:**
1. Aggressor slew: `3.3 V / 1 ns = 3.3 V/ns`.
2. 50 Ω victim: `τ = 50 Ω × (0.5 + 5) pF = 0.28 ns < 1 ns` → differentiator: `50 × 0.5 pF × 3.3 V/ns = 82.5 mV`.
3. 10 kΩ victim: `τ = 10 kΩ × 5.5 pF = 55 ns ≫ 1 ns` → capacitive divider: `3.3 × 0.5/5.5 = 0.30 V`.
4. Decay of the 10 kΩ case: 37 % after 55 ns, below 1 % after about 250 ns.
5. Noise margin check: 0.3 V on a LOW signal is within LVCMOS V_IL (0.8 V), but a 1.8 V-logic or analog victim could be in trouble.

* **3. Tricky Points Top Companies Ask:**
- **Victim impedance matters as much as coupling.** The same 0.5 pF gives 82 mV or 300 mV depending on the victim's drive. Reset lines and open-drain buses (I²C) are the usual victims.
- **Edge rate, not frequency:** a 1 MHz clock with 1 ns edges couples exactly as much per edge as a 100 MHz one.
- **Below-ground spikes** on the falling edge can forward-bias input clamp diodes and inject current into the victim's chip.
- **Coupling vs spacing:** coupling falls roughly as `1/(1 + (s/h)²)`, where s is the trace spacing and h the height above the reference plane. The "3W rule" (spacing ≥ 3× the trace width) is the usual starting point.
- **Lab symptom:** spikes on a quiet line, synchronised to another signal's edges, are a strong hint of capacitive coupling.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Strongly driven victim: V = R·C_c·dV/dt. High-impedance victim: V = V_agg·C_c/(C_c + C_victim).**" Same 0.5 pF: 82 mV vs 300 mV.

* **5. Circuit Diagram:** ![KiCad schematic for Question 29](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_29.svg)
KiCad source: `schematics/kicad/q1_29.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: crosstalk into a 10 kΩ victim and a 50 Ω-driven victim](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_29.png)

**Key points (from the simulation):**

- High-impedance victim: **297 mV spike** on the rising edge, decaying with **τ = 55 ns**, and a matching **−280 mV** spike below ground on the falling edge.
- 50 Ω-driven victim: only **80 mV**, lasting just the 1 ns edge: the true-differentiator case (R·C_c·dV/dt).
- Same aggressor, same 0.5 pF: the victim's impedance changes the crosstalk by almost 4×.

## Question 30: On the scope, a known-good 5 V square wave shows up as short spikes on each edge, with nothing in between. What is wrong?

* **Source & Skill Tag:** [1] §1.4.3A Unintentional capacitive coupling (Figure 1.45, second case: broken connection at the scope probe) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
You're looking at a **differentiated square wave**, the signature of a **broken connection**, usually at the probe tip, the probe-to-scope connector or a cracked solder joint. The tiny capacitance across the break (about 1–2 pF) and the scope's 1 MΩ input form an RC differentiator. Each edge couples through as a spike of `5 V × C_break/(C_break + C_scope)` and then decays with `τ = 1 MΩ × (C_break + C_scope)` ≈ 17 µs. Knowing the shape tells you it's a continuity problem, not a circuit problem: check the probe tip and ground, re-seat the connector, and look for a cracked via or joint.

* **2. Step-by-Step Calculation:**
1. Coupling capacitance ≈ 2 pF; scope input 1 MΩ ∥ 15 pF.
2. Spike height: `5 V × 2/(2 + 15) = 0.59 V` (not 5 V!).
3. Decay: `τ = 1 MΩ × 17 pF = 17 µs`; gone (below 1 %) after about 80 µs, out of a 500 µs half-period.
4. With a 10× probe (10 MΩ ∥ ~12 pF): `5 × 2/14 = 0.71 V`, `τ = 140 µs`, a longer, more "drooping" version.
5. Compare: scope AC coupling (about 10 Hz high-pass) on a slow square wave also tilts the flat tops, the same differentiator effect at a much longer time constant.

* **3. Tricky Points Top Companies Ask:**
- **Shape tells the story:** spikes with exponential decay mean series capacitance (an open circuit); rounded edges mean shunt capacitance or bandwidth limits; ringing means inductance.
- **Missing ground clip:** if the probe's ground is disconnected, the scope may still show a distorted version of the signal through stray capacitance and the mains earth. Always check the ground first.
- **AC coupling by mistake:** a channel left on AC coupling turns slow square waves into tilted ones. Check the channel settings before suspecting the board.
- **Intermittent joints:** a cracked BGA ball or connector pin can show this behaviour only when the board is warm or flexed. Try freeze spray or gentle pressure while watching.
- **Floating CMOS inputs** behind a broken trace see the same spikes. They can toggle at every edge of a nearby signal, producing "phantom" logic activity.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Spikes instead of a square = a capacitor where a wire should be.**" Height = V·C_break/C_total; decay τ = R_scope·C_total.

* **5. Circuit Diagram:** ![KiCad schematic for Question 30](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_30.svg)
KiCad source: `schematics/kicad/q1_30.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 5 V square wave seen through a good probe and through a broken tip](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_30.png)

**Key points (from the simulation):**

- Good connection: a clean **0 to 5 V** square wave at 1 kHz.
- Broken tip: **+0.59 V spikes** on rising edges and **−0.59 V** on falling edges, exactly `5 V × 2 pF/17 pF`.
- Each spike decays with **τ = 17 µs**: back to zero long before the next edge, so the scope shows a "differentiated" square wave.

## Topic reference — T1.6: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.4.3 | Differentiators | 25–26 | Q1.26, Q1.29, Q1.30 |
| §1.4.4 | Integrators | 26–28 | Q1.27, Q1.28 |
| §1.4.5 | Not quite perfect… | 28 | background |
| §1.7.10 | RC differentiators and integrators in the frequency domain | 51 | Q1.26, Q1.27 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T1.7 Inductors and Transformers

An inductor is the dual of a capacitor: `V = L·dI/dt`. A constant voltage makes the current ramp (1 V across 1 H → 1 A/s), and the energy `½LI²` is stored in its magnetic field. In steady state the **average voltage across an inductor must be zero** (volt-second balance), which is the basis of buck and boost converters. A transformer is two closely coupled coils: voltages scale with the turns ratio n, currents with 1/n, impedances with n². It can't pass DC, because its magnetizing inductance would just ramp up.

## Question 31: How do you measure an inductor's value and saturation current on the bench with a pulse?

* **Source & Skill Tag:** [1] §1.5.1 Inductors (V = L dI/dt, energy ½LI², core materials) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Apply a known voltage pulse across the inductor and watch its current with a current probe or a small shunt. Since `V = L·dI/dt`, the current ramps in a **straight line** with slope `V/L`, so `L = V/(dI/dt)`. As long as the core is unsaturated the line stays straight. When the core **saturates**, L collapses (often by 10× or more), and the current suddenly **curves sharply upward**: the knee in the ramp is the saturation current I_sat. This "pulse test" is how power-supply engineers check that an inductor won't saturate at the converter's peak current. A saturated inductor in a buck converter lets the current run away and can destroy the switch.

* **2. Step-by-Step Calculation:**
1. Pulse: 5 V for 5 µs = 25 V·µs.
2. Measured slope 0.5 A/µs → `L = V/(dI/dt) = 5 V / 0.5 A/µs = 10 µH`.
3. Ideal inductor after 5 µs: `I = V·t/L = 5 × 5 µs / 10 µH = 2.5 A`; energy `½LI² = ½ × 10 µH × 2.5² = 31 µJ`.
4. Saturating inductor: reaches I_sat = 2 A after `L·I/V = 4 µs`; then L_sat = 1 µH, slope `5 V/1 µH = 5 A/µs`.
5. In the remaining 1 µs it climbs another 5 A → **≈ 6.6 A** instead of 2.5 A.
6. Reset: −5 V for the same time brings the current back to zero (volt-seconds in = volt-seconds out).

* **3. Tricky Points Top Companies Ask:**
- **Use the right "I_sat".** Datasheets quote I_sat (inductance drops 10–30 %) and I_rms (heating, 40 °C rise) separately. Your converter's peak current must stay below I_sat, and its rms current below I_rms.
- **Ferrite vs powdered iron:** ferrite saturates sharply (as here); powdered-iron and composite cores roll off gradually ("soft saturation"), which is more forgiving.
- **Saturation current falls with temperature** for ferrite, often 20–30 % lower at 100 °C. Check at worst-case temperature.
- **An LCR meter measures L at small signal** (a few mA). It tells you nothing about saturation; only a pulse or DC-bias test does.
- **Winding resistance** adds a slight downward curve (R·I drop) to an otherwise straight ramp. Don't mistake it for core behaviour.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**L = V·Δt/ΔI. Straight line good, bent-up line saturated.**" 1 V across 1 µH ramps at 1 A/µs.

* **5. Circuit Diagram:** ![KiCad schematic for Question 31](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_31.svg)
KiCad source: `schematics/kicad/q1_31.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 5 V pulse across an ideal 10 µH and a 10 µH inductor saturating at 2 A](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_31.png)

**Key points (from the simulation):**

- Ideal 10 µH: a straight ramp of **0.50 A/µs**, reaching **2.47 A** after 5 µs (≈ 30 µJ stored).
- Saturating 10 µH: identical up to **2 A**, then the slope jumps 10× and the current shoots to **≈ 6.6 A** by the end of the pulse.
- The −5 V reset phase ramps both currents back down at the same slopes: volt-second balance in action.

## Question 32: A synchronous buck switches 12 V at 50 % duty and 200 kHz into 22 µH, 47 µF and a 3 Ω load. Why is the output 6 V, and how big is the ripple current?

* **Source & Skill Tag:** [1] §1.5.1A A look ahead: some magic with inductors (synchronous buck, volt-second balance, Figure 1.52A) | Power Electronics & BMS
* **1. Direct Answer:**
In steady state the inductor's current returns to the same value every cycle, so the **average voltage across it must be zero** (volt-second balance). With the high-side switch on, the inductor sees `V_in − V_out`; with the low-side switch on, it sees `−V_out`. Balancing those over the cycle gives `D·(V_in − V_out) = (1 − D)·V_out`, so `V_out = D·V_in = 6 V`. Unlike a 50 % voltage divider, this wastes almost no power: the inductor just shuttles energy. The current ramps up and down by `ΔI = (V_in − V_out)·D·T/L ≈ 0.68 A p-p` around the 2 A load current, and the output capacitor smooths the voltage to a few tens of millivolts of ripple.

* **2. Step-by-Step Calculation:**
1. Period: `T = 1/200 kHz = 5 µs`; on-time `D·T = 2.5 µs`.
2. `V_out = D × V_in = 0.5 × 12 = 6 V` (ideal); about 5.93 V with switch and DCR losses.
3. Inductor voltage: `+6 V` for 2.5 µs, `−6 V` for 2.5 µs → average 0 ✔.
4. Ripple current: `ΔI = 6 V × 2.5 µs / 22 µH = 0.68 A p-p`; peak `2 + 0.34 = 2.34 A`.
5. Output ripple from C: `ΔI/(8·f·C) = 0.68/(8 × 200k × 47 µF) = 9 mV`; plus ESR `0.68 A × 10 mΩ = 6.8 mV` → about 16 mV.
6. Efficiency estimate: conduction loss `I²·(R_sw + DCR) = 4 × 0.03 = 0.12 W` on 12 W → about 99 % (switching losses not modelled).

* **3. Tricky Points Top Companies Ask:**
- **Ripple ratio:** designers usually choose L for ΔI ≈ 20–40 % of the load current. Here 0.68/2 = 34 %.
- **Peak current = I_load + ΔI/2** must stay below the inductor's I_sat (see Question 31) and the switch's current limit.
- **Light load:** a non-synchronous (diode) buck enters discontinuous mode when `I_load < ΔI/2`; a synchronous buck instead lets the inductor current go negative.
- **Dead time:** real controllers add 10–50 ns between HS-off and LS-on to avoid shoot-through. The body diode conducts during the dead time.
- **Layout:** the hot loop (input capacitor → HS → LS) carries the fast-switching current. Keep it tiny to limit ringing and EMI.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Inductor average voltage = 0.**" Buck: `V_out = D·V_in`; ripple `ΔI = V_L·t_on/L`. 1 V across 1 µH for 1 µs = 1 A.

* **5. Circuit Diagram:** ![KiCad schematic for Question 32](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_32.svg)
KiCad source: `schematics/kicad/q1_32.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: synchronous buck at 50 %, inductor voltage, current and output](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_32.png)

**Key points (from the simulation):**

- Inductor voltage alternates **+6.1 V / −5.9 V** for 2.5 µs each. The average is ≈ 0 (volt-second balance).
- Inductor current: a triangle of **0.69 A p-p** around an average of **2.00 A** = the load current.
- Output: **5.93 V** (≈ D × 12 V minus losses), with **17 mV** ripple.

## Question 33: A 230 V : 12 V, 50 Hz transformer feeds a 12 Ω load. What primary current flows, loaded and unloaded, and what does the load "look like" from the primary?

* **Source & Skill Tag:** [1] §1.5.2 Transformers (turns ratio, impedance × n², magnetizing inductance) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The turns ratio is `n = 230/12 = 19.2`. Voltage divides by n (12 V rms out), current multiplies by n (1 A out needs only 1/19.2 = 52 mA in), and impedance multiplies by n²: the 12 Ω load looks like **12 × 19.2² = 4.4 kΩ** from the mains. Power is conserved: 12 W out, 12 W in. A real transformer also has **magnetizing inductance** (about 10 H here), which draws current even with **no load**: `230 V / (2π·50·10 H) = 73 mA rms`, lagging the voltage by 90°. That's why an idle transformer still gets warm and why you can't make a "DC transformer": with DC across it, the magnetizing current would just ramp until the core saturates.

* **2. Step-by-Step Calculation:**
1. `n = 230/12 = 19.17`; peak primary `325 V`, peak secondary `17.0 V`.
2. Load current: `12 V / 12 Ω = 1 A rms`; reflected to the primary: `1/19.17 = 52 mA rms`.
3. Reflected load impedance: `12 × 19.17² = 4.41 kΩ` (check: `230 V / 52 mA = 4.4 kΩ` ✔).
4. Magnetizing current: `X_L = 2π × 50 × 10 = 3.14 kΩ`; `I_m = 230/3140 = 73 mA rms`, 90° behind the voltage.
5. Total loaded primary current (they're 90° apart): `√(52² + 73²) = 90 mA rms`.
6. Power factor at full load: `52/90 = 0.58`. Most of the idle current is reactive, not real power.

* **3. Tricky Points Top Companies Ask:**
- **Inrush:** switching on at a voltage zero crossing pushes the core to double its normal flux. Real transformers then draw a large first-cycle inrush current (often 10–30× rated), which can blow fuses. Use slow-blow fuses or NTCs.
- **Leakage inductance** (imperfect coupling) causes load-dependent voltage drop and voltage spikes in switch-mode converters, which then need snubbers or clamps.
- **Regulation:** winding resistance makes the unloaded secondary 10–20 % higher than the rated voltage for small transformers. A "12 V" winding may read 14 V with no load.
- **Isolation** is the safety function: creepage and clearance (e.g. reinforced insulation) between primary and secondary are what certification is about.
- **Frequency matters:** a 50 Hz transformer needs a big iron core; the same power at 100 kHz (switch-mode) fits in a ferrite core 100× smaller.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**V ÷ n, I × n, Z × n².**" A 12 Ω load behind a 19:1 transformer looks like 4.4 kΩ. No load still draws magnetizing current.

* **5. Circuit Diagram:** ![KiCad schematic for Question 33](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_33.svg)
KiCad source: `schematics/kicad/q1_33.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 230 V : 12 V transformer, primary and secondary voltage, primary current loaded and unloaded](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_33.png)

**Key points (from the simulation):**

- Primary **325 V peak (230 V rms)**; secondary **17.0 V peak = 12.0 V rms**, exactly 230/19.2.
- No load: **73 mA rms** of magnetizing current, 90° behind the voltage. This is reactive current, not real power.
- With the 12 Ω load: **90 mA rms**, the 52 mA load current combined with the magnetizing current at 90°.
- The model starts the magnetizing inductor at its steady-state current. Starting from zero would show the DC offset behind transformer inrush.

## Question 34: You put a ferrite bead and a 10 µF ceramic capacitor on an analog supply to filter noise, but a load step makes the rail ring. Why, and how do you fix it?

* **Source & Skill Tag:** [1] §1.5.1 Inductors (RF chokes, ferrite-bead chokes, Figure 1.51) | PCB Design, SI & EMI/EMC
* **1. Direct Answer:**
At high frequency (tens of MHz and up) a ferrite bead is **lossy**: a resistor that dissipates noise. At low frequency, though, it's mostly just an **inductor** (around 1 µH here). Together with a low-ESR 10 µF ceramic, it forms an **LC tank** with `f₀ = 1/(2π√(LC)) ≈ 50 kHz`, and almost nothing damps it. A load step excites that resonance, so the rail rings, and near 50 kHz the "filter" even **amplifies** noise. The fix is to damp it: add a resistance of about `√(L/C) ≈ 0.32 Ω` in series with a larger capacitor (a low-ESR electrolytic or a ceramic with a series resistor) across the rail. Alternatively, choose a bead whose DC inductance is low, or replace it with a small series resistor.

* **2. Step-by-Step Calculation:**
1. Resonance: `f₀ = 1/(2π√(1 µH × 10 µF)) = 50 kHz`; period 20 µs.
2. Characteristic impedance: `Z₀ = √(L/C) = √(1 µH/10 µF) = 0.32 Ω`.
3. Q with only bead DCR (0.05 Ω) and ceramic ESR (5 mΩ): `Q ≈ 0.32/0.055 ≈ 6`. That's lightly damped, ringing for about 6 cycles.
4. Expected dip for a 0.4 A step: `ΔI × Z₀ = 0.4 × 0.32 ≈ 0.13 V`. The simulation shows 0.13 V (3.30 → 3.17 V).
5. Damping leg: `R_d ≈ Z₀ = 0.33 Ω` with `C_d ≥ 4 × C = 47 µF` → Q ≈ 1 and the ringing disappears.
6. DC drop through the bead: `0.5 A × 0.05 Ω = 25 mV`. Also check the bead's current rating: its inductance (and filtering) collapses near rated current.

* **3. Tricky Points Top Companies Ask:**
- **Beads are only resistive at high frequency.** Read the bead's impedance-vs-frequency curve: the "600 Ω @ 100 MHz" rating says nothing about its behaviour at 50 kHz.
- **DC bias kills bead impedance:** at rated current, a bead's impedance can drop 50–90 %. Size it for the actual DC load.
- **Peaking:** around f₀ an undamped LC filter has gain > 1. A switching regulator's ripple near that frequency gets worse, not better.
- **Simulate the PDN** with the bead's real model (manufacturers provide SPICE/S-parameter models), not a fixed resistance.
- **Where beads shine:** isolating a PLL, ADC or RF supply from digital noise at 10–1000 MHz, with proper damping. Never put one in the path of a fast, large load-current step.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Bead + ceramic = LC tank. Damp it with R ≈ √(L/C).**" 1 µH and 10 µF ring at 50 kHz with Z₀ ≈ 0.3 Ω.

* **5. Circuit Diagram:** ![KiCad schematic for Question 34](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_34.svg)
KiCad source: `schematics/kicad/q1_34.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: ferrite bead + 10 µF, load step 0.1 to 0.5 A, undamped vs damped](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_34.png)

**Key points (from the simulation):**

- Bead + 10 µF only: the 0.4 A step makes the rail **ring at 50 kHz**, dipping to **3.17 V** and overshooting to **3.40 V** on load release, with several cycles of ringing each time.
- With a 0.33 Ω + 47 µF damping leg: dip only to **3.22 V**, and the rail settles in a single smooth swing with **no ringing**.
- The steady-state drop (about 20 mV) is just the bead's DC resistance × load current.

## Question 35: How does a synchronous boost converter make 10 V from a 5 V source at 50 % duty, and what current does it draw from the source?

* **Source & Skill Tag:** [1] §1.5.1A A look ahead: some magic with inductors (synchronous boost, Figure 1.52B) | Power Electronics & BMS
* **1. Direct Answer:**
It's the buck turned around. With the low-side switch on, the inductor sits across the input and **stores energy**: `V_L = +V_in`. With the high-side switch on, the inductor is in series between the input and the output: `V_L = V_in − V_out`, which is negative, so it **delivers** energy to the output. Volt-second balance, `D·V_in = (1 − D)·(V_out − V_in)`, gives `V_out = V_in/(1 − D)` = **10 V at 50 %**, something no resistive circuit can do. Power is conserved, so the input current is `I_out × V_out/V_in = 2 × I_out`. Battery-powered products use this to run 5 V or 12 V loads from a single Li-ion cell, which is why the battery-side current and the inductor's I_sat matter.

* **2. Step-by-Step Calculation:**
1. `V_out = V_in/(1 − D) = 5/(1 − 0.5) = 10 V` (ideal).
2. Load: `10 V / 20 Ω = 0.5 A` → output power 5 W.
3. Input current (= average inductor current): `5 W / 5 V = 1 A = I_out/(1 − D)`.
4. Ripple: `ΔI = V_in × D × T / L = 5 × 2.5 µs / 22 µH = 0.57 A p-p`; peak `1 + 0.28 = 1.28 A`.
5. Output ripple: the output capacitor alone supplies 0.5 A during the LS-on time: `ΔV = I_out·D·T/C = 0.5 × 2.5 µs / 47 µF = 27 mV`, plus the ESR step.
6. A real boost loses a few % to DCR and switch resistance, so V_out sits slightly below 10 V.

* **3. Tricky Points Top Companies Ask:**
- **The input current is larger than the output current.** At high boost ratios (e.g. 3.7 V → 12 V, D ≈ 0.7), the battery current is more than 3× the load current. Size the battery, fuse and connector for it.
- **Output current is pulsed:** the output capacitor carries the full load current while LS is on, so the output ripple is much larger than a buck's for the same C.
- **A non-synchronous boost can't disconnect the load:** with the converter off, the diode still connects the input to the output. That's a battery-drain and inrush problem; use a synchronous boost with true load disconnect.
- **Right-half-plane zero:** a boost's control loop is harder to stabilize than a buck's, because increasing D first *reduces* output current. That limits the loop bandwidth.
- **Never run a boost with no load in open loop:** the output just keeps rising.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Buck: V_out = D·V_in. Boost: V_out = V_in/(1−D).**" Boost input current = output current × V_out/V_in.

* **5. Circuit Diagram:** ![KiCad schematic for Question 35](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_35.svg)
KiCad source: `schematics/kicad/q1_35.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: synchronous boost, switch node, inductor current and output voltage](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_35.png)

**Key points (from the simulation):**

- Switch node alternates between **0 V** (LS on, inductor charging from 5 V) and **≈ 10 V** (HS on, inductor discharging into the output).
- Inductor (= input) current: **0.99 A average**, about 2× the 0.5 A load current, with **0.57 A p-p** ripple.
- Output: **9.94 V**, i.e. 5 V/(1 − 0.5) minus small losses, with **34 mV** ripple.

## Topic reference — T1.7: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.5.1 | Inductors | 28–30 | Q1.31, Q1.32, Q1.34, Q1.35 |
| §1.5.2 | Transformers | 30–31 | Q1.33 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T1.8 Diodes, Rectifiers, Power-Supply Filtering and Ripple

## Question 36: A 12 V rms, 50 Hz secondary drives a 100 Ω load through a rectifier with no capacitor. Compare a single diode (half-wave) with a bridge: peak voltage, pulse rate and diode drops.

* **Source & Skill Tag:** [1] §1.6.2 Rectification (half-wave and full-wave bridge, Figures 1.56–1.59) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A diode conducts in one direction only, so it turns AC into pulsating DC. A **half-wave** rectifier (one diode) passes only the positive half-cycles: the load gets **50 Hz pulses** and sees **one diode drop**. A **bridge** (four diodes) steers both half-cycles into the load in the same direction: the load gets **100 Hz pulses**, but the current always flows through **two diodes in series**, so you lose **2 × V_f**. The peak of 12 V rms is `12 × √2 = 17.0 V`, so the half-wave peak is about 16.3 V and the bridge peak about 15.6 V. The bridge wins because it uses the transformer on both half-cycles and doubles the ripple frequency, which halves the filter capacitor you'll need later.

* **2. Step-by-Step Calculation:**
1. Secondary peak: `V_pk = 12 V × √2 = 16.97 V`.
2. Half-wave peak: `16.97 − 0.7 = 16.3 V`; load peak current `16.3/100 = 163 mA`.
3. Bridge peak: `16.97 − 2 × 0.7 = 15.6 V`; load peak current `156 mA`.
4. Average (DC) value of the unfiltered output: half-wave `≈ V_pk/π = 5.2 V`; full-wave `≈ 2·V_pk/π = 9.9 V`. So the bridge delivers about twice the DC from the same winding.
5. Ripple frequency: half-wave = 50 Hz; bridge = 2 × 50 = **100 Hz**.
6. Diode peak inverse voltage: half-wave diode sees `V_pk ≈ 17 V`; each bridge diode also sees about `V_pk`. Pick ≥ 2× margin (a 50 V or 100 V part).

* **3. Tricky Points Top Companies Ask:**
- **Half-wave rectifiers put DC through the transformer.** The secondary current flows in one direction only, which biases the core toward saturation and overheats small transformers. That's one reason you rarely see half-wave in mains supplies.
- **The bridge's flat spots:** near each zero crossing, `|v| < 2 V_f` and no diode conducts. The output sits at 0 V for a short gap; at low voltages (e.g. a 3 V rms winding) this gap becomes a big fraction of the cycle.
- **Low-voltage supplies hate 2 × V_f.** For a 5 V rail, two silicon drops (1.4 V) cost a lot of efficiency; use Schottky diodes (0.3–0.5 V) or a center-tapped full-wave rectifier (only one diode in series).
- **Where is ground?** In a bridge neither secondary terminal is at ground. Don't connect the scope ground clip to a secondary terminal while probing the DC output: you'll short a diode.
- **PIV rating:** with a capacitor added (next question), a half-wave diode sees up to `2 × V_pk` in reverse. Size the diode for that.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Half-wave: one drop, line frequency. Bridge: two drops, double frequency.**" Peak = `V_rms × 1.414 − drops`.

* **5. Circuit Diagram:** ![KiCad schematic for Question 36](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_36.svg)
KiCad source: `schematics/kicad/q1_36.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: secondary voltage, half-wave output and bridge output](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_36.png)

**Key points (from the simulation):**

- Secondary: **12 V rms = 17.0 V peak**, 50 Hz.
- Half-wave output: **16.3 V peak** (one 0.7 V drop), one pulse every 20 ms; negative half-cycles are blocked (0 V).
- Bridge output: **15.5 V peak** (two drops), one pulse every **10 ms (100 Hz)**, with short flat gaps at 0 V where `|v| < 2 V_f`.

## Question 37: Design a bridge rectifier with a filter capacitor that gives 10 V DC with less than 0.1 V p-p ripple into a 10 mA load, from 50 Hz mains. What winding voltage and capacitor do you need?

* **Source & Skill Tag:** [1] §1.6.3 Power-supply filtering (A. Calculation of ripple voltage; Exercise 1.20) | Power Electronics & BMS
* **1. Direct Answer:**
Put a capacitor across the bridge output. It charges to the peak on each half-cycle and supplies the load between peaks, so the output becomes DC with a small sawtooth ripple. Between peaks the load drains the capacitor almost linearly, so the ripple is `ΔV = I_load / (f_ripple × C)`, where f_ripple = 2 × 50 = 100 Hz for a bridge. For 10 mA and 0.1 V, `C = 10 mA / (100 Hz × 0.1 V) = 1000 µF`. The DC output is about the peak minus two diode drops, so you need a peak of about `10 + 1.4 = 11.4 V` (plus half the ripple): a winding of about **8.2 V rms**. The simulation gives **10.08 V DC with 92 mV p-p ripple**.

* **2. Step-by-Step Calculation:**
1. Ripple frequency for a bridge: `f_r = 2 × 50 Hz = 100 Hz`.
2. Capacitor: `C = I/(f_r·ΔV) = 0.01/(100 × 0.1) = 1000 µF`. (The formula is conservative, because the capacitor recharges a bit before the full half-cycle is over.)
3. Required peak: `V_pk = V_DC + 2·V_f + ΔV/2 ≈ 10 + 1.4 + 0.05 = 11.45 V`.
4. Winding: `V_rms = 11.45/√2 ≈ 8.1 V`, so pick 8.2 V rms (11.6 V peak).
5. Check: `11.6 − 1.4 = 10.2 V` peak on C; minus half the ripple → **≈ 10.1 V** average.
6. Capacitor voltage rating: ≥ 1.5× peak, plus mains high-line (+10 %) → a **16 V or 25 V** part.
7. Design for low line: at −10 % mains the peak drops to 10.4 V and the output falls below 10 V. A real design adds margin or a regulator.

* **3. Tricky Points Top Companies Ask:**
- **Half-wave needs twice the capacitor:** `C = I/(f·ΔV)` with f = 50 Hz, i.e. 2000 µF for the same ripple.
- **Inrush current:** at switch-on the empty capacitor is a short circuit. The simulation shows a **3 A** first-cycle peak even for a 10 mA design; with big capacitors this can trip breakers or weld relay contacts. Winding resistance, an NTC thermistor or soft-start limits it.
- **Unregulated output tracks the mains:** a ±10 % mains swing moves the DC by ±1 V. "10 V" from a raw capacitor filter is only nominal; that's why a regulator usually follows (§1.6.5).
- **Ripple with a resistive vs constant-current load:** the formula assumes constant load current. A resistor's current drops slightly as the capacitor discharges, so the ripple is a little smaller.
- **Bleeder resistor:** with a light load, the capacitor holds its charge for a long time after power-off. Add a bleeder for safety on high-voltage supplies.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**ΔV = I / (f·C), and f is 100 Hz for a bridge on 50 Hz mains.**" Shortcut: **1000 µF per 10 mA gives 0.1 V** of ripple (bridge, 50 Hz).

* **5. Circuit Diagram:** ![KiCad schematic for Question 37](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_37.svg)
KiCad source: `schematics/kicad/q1_37.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: start-up and steady-state ripple of the filtered bridge supply](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_37.png)

**Key points (from the simulation):**

- The capacitor charges in the first quarter-cycle, drawing a **2.96 A** inrush peak through the bridge.
- Steady state: **10.08 V DC**, i.e. 11.6 V peak minus two diode drops.
- Ripple: **92 mV p-p at 100 Hz**, just under the 100 mV predicted by `I/(2fC)`.
- Between peaks the voltage falls in a straight line at `10 mA / 1000 µF = 10 V/s`.

## Question 38: A 12 V rms bridge with 2200 µF feeds about 1 A DC. Why does the fuse keep blowing and the transformer run hot, when everything was sized for 1 A?

* **Source & Skill Tag:** [1] §1.6.3–1.6.4 Power-supply filtering and rectifier configurations (charging current; Exercise 1.21) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
With a big capacitor, the diodes only conduct for a short time near each voltage peak: just long enough to replace the charge the load used since the last peak. The **average** current is still the 1 A load, but it's packed into short, tall pulses. Heating (I²R in the winding, the fuse wire and the capacitor's ESR) depends on the **rms** current, and short pulses have a much higher rms than DC. In the simulation the load takes **0.89 A DC**, but the secondary carries **1.72 A rms** with **4.2 A peaks**: about **1.9 × the DC**. A fuse, transformer and capacitor rated "1 A" are all overloaded.

* **2. Step-by-Step Calculation:**
1. Output: `V_DC ≈ 13.3 V`, load `13.3/15 Ω = 0.89 A`.
2. Ripple: `ΔV ≈ I/(f_r·C) = 0.89/(100 × 2200 µF) = 4.0 V` by formula (the simulation gives 2.8 V, because the capacitor recharges early).
3. Conduction angle: the diodes conduct only while the secondary is above the capacitor voltage, about **3 ms out of each 10 ms** half-cycle.
4. Average of `|i_sec|` = load current = 0.89 A. Each pulse therefore carries `0.89 A × 10 ms = 8.9 mC`, in about 3 ms → about 3 A average during the pulse, 4.2 A peak.
5. rms: for a pulse of duty d, `I_rms ≈ I_avg/√d`. With d ≈ 0.3, `0.89/√0.3 ≈ 1.6 A` (simulated **1.72 A**).
6. Ratings: fuse ≥ 1.25 × 1.72 ≈ **2 A slow-blow** (T2A); transformer `12 V × 1.72 A ≈ 21 VA`, not 12 VA; capacitor ripple-current rating ≥ 1.4 A rms (the AC part of the secondary current).

* **3. Tricky Points Top Companies Ask:**
- **Bigger capacitor = worse rms current.** A larger C reduces ripple but shortens the conduction angle, so the pulses get taller and the rms rises. Don't oversize the filter capacitor.
- **Fuse type:** use slow-blow (T) fuses for capacitor-input supplies; the inrush and repetitive peaks would age a fast fuse.
- **Rule for transformer VA:** for a capacitor-input bridge, the transformer's rated **rms** current should be about **1.8 × the DC load current** (some datasheets say 1.6–2.0).
- **Bench check:** a true-rms meter on the secondary shows the real current; an average-responding meter or the DC load current both understate it.
- **Capacitor ripple-current rating:** the capacitor sees `√(I_rms² − I_DC²) = √(1.72² − 0.89²) ≈ 1.5 A rms`. Too much ripple current heats the electrolyte and shortens its life.
- **Why I²R:** a fuse melts on heating. Heating is proportional to `i²`, so a short 4 A pulse heats 16 times as much as 1 A for the same time.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Capacitor-input rectifier: rms current ≈ 2 × DC.**" Rate the fuse, transformer and capacitor ripple current for the rms, not the DC.

* **5. Circuit Diagram:** ![KiCad schematic for Question 38](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_38.svg)
KiCad source: `schematics/kicad/q1_38.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: output ripple and secondary charging-current pulses](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_38.png)

**Key points (from the simulation):**

- Output: **13.3 V DC**, 0.89 A load, **2.8 V p-p** ripple at 100 Hz.
- Secondary current flows only near the voltage peaks: about **3 ms** pulses reaching **4.2 A**, alternating in sign each half-cycle.
- **rms 1.72 A = 1.9 × the 0.89 A DC load.** Crest factor (peak/rms) = 2.45.

## Question 39: How does a voltage doubler give about 32 V DC from a 12 V rms winding, and what are its limits?

* **Source & Skill Tag:** [1] §1.6.4 Rectifier configurations for power supplies (voltage doubler, Figure 1.66) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The symmetrical (full-wave) doubler is two half-wave rectifiers stacked in series. On the positive half-cycle one diode charges the **upper capacitor (C1)** to about `+V_pk`; on the negative half-cycle the other diode charges the **lower capacitor (C2)** to about `V_pk`. The output is taken across both capacitors in series, so it's about `2 × (V_pk − V_f)`. From 12 V rms (17 V peak) that's about 32.5 V with no load; the simulation gives **31.2 V** with a 1 kΩ load. The price: each capacitor only recharges once per cycle, so the output ripple and output impedance are larger than a bridge's, and the winding has to supply twice the output current.

* **2. Step-by-Step Calculation:**
1. Secondary peak: `12 × √2 = 17.0 V`.
2. Each capacitor charges to `17.0 − 0.7 = 16.3 V` (no load).
3. Output (no load): `2 × 16.3 = 32.6 V`.
4. Load current at 31.2 V into 1 kΩ: `31.2 mA`.
5. Ripple: each capacitor discharges for a whole 20 ms cycle and they recharge alternately, so the output ripple is at 100 Hz. Rough estimate: `ΔV ≈ I/(f·C_eff)` with C1 and C2 in series. `31 mA/(50 × 470 µF) ≈ 1.3 V` per capacitor; the simulation gives **1.14 V p-p**.
6. Each capacitor and diode only needs a `V_pk` rating (~17 V), even though the output is ~32 V; use 25 V capacitors.

* **3. Tricky Points Top Companies Ask:**
- **Power is conserved:** doubling the voltage means the winding supplies about **2× the load current** (plus pulse rms effects from Q38). A doubler doesn't create power.
- **Output impedance is high:** output voltage drops quickly with load. Doublers suit "high voltage, small current" loads (CRT and photomultiplier bias, gate drivers, LCD bias), not 1 A rails.
- **Half-wave doubler (Cockcroft–Walton) vs symmetrical:** the cascade multiplier can go ×3, ×4, … with one ground-referenced input, but ripple and droop grow fast with the number of stages.
- **The 115/230 V "doubler switch":** many older PC power supplies used a link that turned a bridge into a doubler, so 115 V and 230 V inputs gave the same DC bus. Setting it wrong on 230 V destroys the supply.
- **Charge pumps** in ICs use the same principle with switches and small capacitors at high frequency.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Two capacitors, each charged to the peak, stacked in series = 2 × V_peak.**" Twice the voltage at half the current, with more droop.

* **5. Circuit Diagram:** ![KiCad schematic for Question 39](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_39.svg)
KiCad source: `schematics/kicad/q1_39.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: doubler output and lower capacitor voltage, with ripple zoom](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_39.png)

**Key points (from the simulation):**

- C2 (lower) charges on one half-cycle to **15.6 V**; C1 charges on the other half-cycle and the output steps up to about twice that.
- Output: **31.2 V** with a 1 kΩ load, close to `2 × (17.0 − 0.7) = 32.6 V`.
- Ripple: **1.14 V p-p at 100 Hz**, because C1 and C2 recharge on alternate half-cycles.

## Question 40: Why does a simple capacitor-input rectifier draw "dirty" current from the mains? What are its harmonics and power factor, and why do regulators care?

* **Source & Skill Tag:** [1] §1.6.3–1.6.4 Power-supply filtering (capacitor charging current drawn from the line) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The line current is the same short, tall pulses as in Q38, flowing only near the voltage peaks. A pulsed waveform is rich in **odd harmonics**: in the simulation the 3rd harmonic (150 Hz) is **81 %** of the 50 Hz fundamental, and the current THD is about **99 %**. Only the 50 Hz part of the current, in phase with the voltage, delivers power. The harmonics add rms current without adding power, so the **power factor is only 0.69**. Mains standards (e.g. IEC 61000-3-2) limit these harmonics for products above about 75 W, which is why larger supplies use **PFC (power-factor correction)**.

* **2. Step-by-Step Calculation:**
1. Power factor definition: `PF = P / (V_rms × I_rms)` (real power over apparent power).
2. For a sine voltage, only the fundamental current makes power: `PF = (I_1,rms / I_rms) × cos φ_1`.
3. Distortion factor: `I_1/I_rms = 1/√(1 + THD²) = 1/√(1 + 0.99²) ≈ 0.71`.
4. Displacement: the pulses sit near the voltage peaks, so `cos φ_1 ≈ 0.97`.
5. PF `≈ 0.71 × 0.97 ≈ 0.69`, which matches the simulation.
6. Practical effect: a 100 W load with PF 0.69 draws `100/(230 × 0.69) ≈ 0.63 A rms` instead of 0.43 A. Wiring, breakers and the utility must carry the extra current.

* **3. Tricky Points Top Companies Ask:**
- **Third harmonics add in the neutral.** In a three-phase building full of rectifier loads (PCs, LED drivers), the 150 Hz currents from all three phases are in phase and **add** in the neutral, which can carry more current than the phases and overheat.
- **Flat-topped mains:** all the rectifiers on the grid draw current at the same instant (the peak), so the peaks of the mains voltage get clipped. Your "230 V" can have a lower peak than 325 V and the DC rail will be lower than calculated.
- **Conducted EMI:** the sharp edges of each charging pulse, and diode recovery, produce harmonics up into the kHz–MHz range. These show up in conducted-emission tests (150 kHz–30 MHz). An X-capacitor plus common-mode choke at the input, and soft-recovery diodes, help.
- **Active vs passive PFC:** a boost-converter PFC stage shapes the input current into a sine (PF > 0.95). A passive inductor in series lengthens the conduction angle and gives a modest improvement.
- **PF ≠ cos φ:** students quote `cos φ` for PF. For rectifier loads the displacement is small; the poor PF is almost entirely **distortion**.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Capacitor-input rectifier: PF ≈ 0.6–0.7, 3rd harmonic ≈ 80 % of the fundamental.**" Over about 75 W → think PFC.

* **5. Circuit Diagram:** ![KiCad schematic for Question 40](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_40.svg)
KiCad source: `schematics/kicad/q1_40.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: line current, its fundamental, and the harmonic spectrum](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_40.png)

**Key points (from the simulation):**

- Line current is a **4.2 A** pulse near each voltage peak and zero elsewhere; its 50 Hz component is only **1.73 A** peak.
- Harmonics (odd only): 3rd = **1.40 A (81 %)**, 5th = **0.87 A**, 7th ≈ 0.37 A, then small.
- **Power factor 0.69, current THD 99 %**, almost all from distortion, not phase shift.

## Topic reference — T1.8: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.6.1 | Diodes | 31 | background |
| §1.6.2 | Rectification | 31–32 | Q1.36 |
| §1.6.3 | Power-supply filtering | 32–33 | Q1.37, Q1.38, Q1.40 |
| §1.6.4 | Rectifier configurations for power supplies | 33–34 | Q1.38, Q1.39, Q1.40 |
| §1.6.5 | Regulators | 34–35 | background |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T1.9 Diode Applications: Clamps, Limiters and Flyback Diodes on Inductive Loads

## Question 41: A 1 kΩ resistor and a diode clamp a ±10 V signal to "5.6 V". Why does the output reach 7.4 V when the 5 V reference comes from a 2k/1k divider on +15 V, and how do you fix it?

* **Source & Skill Tag:** [1] §1.6.6C Diode clamps (Figures 1.72–1.76, Exercise 1.22) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A clamp is a series resistor plus a diode to a reference voltage. When the signal tries to rise above `V_ref + 0.6 V`, the diode conducts and the excess voltage is dropped across the series resistor. That only works if the reference is **stiff**, meaning it has low Thévenin resistance. A 2k/1k divider on +15 V gives 5 V, but behind **667 Ω**. When the diode conducts, the clamp current flows into that 667 Ω and pulls the reference up, so the output becomes a divider between 1 kΩ and 667 Ω rather than a clamp. In the simulation the reference node rises to **6.8 V** and the output reaches **7.4 V**, not 5.6 V. Fixes: a **bypass capacitor** across the lower resistor (good for AC signals; the simulation holds **5.8 V**), or a real low-impedance reference (a regulator, op-amp buffer or the supply rail itself).

* **2. Step-by-Step Calculation:**
1. Divider Thévenin equivalent: `V_th = 15 × 1k/3k = 5 V`, `R_th = 2k ∥ 1k = 667 Ω`.
2. With a stiff 5 V reference the output is `5 + 0.6 = 5.6 V` at any input above 5.6 V.
3. With the divider, at the 10 V input peak: `I = (10 − 0.6 − 5)/(1000 + 667) = 2.64 mA`.
4. Reference node: `5 + 2.64 mA × 667 Ω = 6.76 V`; output: `6.76 + 0.6 = 7.36 V` (simulated 7.36 V).
5. With 15 µF across the 1k: the capacitor's impedance at the 1 kHz triangle is `1/(2π × 1 kHz × 15 µF) ≈ 11 Ω`, so the reference barely moves (it settles at about 5.2 V on average), and the output clamps at **5.8 V**.
6. Symmetrical clamp (±5.6 V): add a second diode from a −5 V reference to the output, pointing the other way.

* **3. Tricky Points Top Companies Ask:**
- **The series resistor is a trade-off:** a larger R limits clamp current (protecting the diode and the reference), but it adds Thévenin resistance to the signal, so it slows edges with any downstream capacitance and adds noise.
- **Bypassing doesn't help at DC:** a capacitor stiffens the reference only for signals faster than `1/(2π·R_th·C)`. A slow overvoltage still pushes the divider up.
- **A clamp to a supply rail can lift the rail,** if the rail's regulator can't sink current (see Q42).
- **Diode leakage and capacitance matter for precision signals:** a 1N4148 leaks nA and adds about 2–4 pF. On a high-impedance sensor input, a low-leakage clamp diode (or a JFET as a diode) is used.
- **DC restoration:** a capacitor-coupled signal followed by a diode to ground clamps the signal's negative peak to −0.6 V (Figure 1.77). This is the same circuit idea, used deliberately.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A clamp is only as stiff as its reference.**" Keep `R_ref ≪ R_series`, or bypass it with a capacitor for AC.

* **5. Circuit Diagram:** ![KiCad schematic for Question 41](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_41.svg)
KiCad source: `schematics/kicad/q1_41.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: clamp output for a stiff reference, a divider reference and a bypassed divider](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_41.png)

**Key points (from the simulation):**

- Stiff 5 V reference: output clamps cleanly at **5.6 V**.
- 2k/1k divider: the clamp current lifts the divider node to **6.8 V**, so the output reaches **7.4 V**.
- Divider plus 15 µF bypass: the node stays near **5.2 V** and the output clamps at **5.8 V**.
- Below the clamp level (and on the whole negative half) all three outputs follow the input exactly.

## Question 42: A ±10 V signal reaches a 3.3 V microcontroller pin through 1 kΩ. The pin's internal ESD diodes "clamp" it, so why did the 3.3 V rail rise to 7.6 V and damage the chip?

* **Source & Skill Tag:** [1] §1.6.6C–D Diode clamps and limiters (input protection of CMOS logic) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
Every CMOS input has ESD diodes: one from the pin up to V_DD and one from ground up to the pin. When the pin goes above `V_DD + 0.6 V`, the upper diode conducts and the excess current is **injected into the V_DD rail**. A linear regulator (LDO) can **source** current but usually can't **sink** it. If the rest of the board draws less than the injected current (for example, a microcontroller in sleep using 100 µA), the injected charge has nowhere to go and the rail rises. In the simulation, ±10 V through 1 kΩ pumps the "3.3 V" rail to **7.6 V**, far above the chip's 4.0 V absolute maximum. Fix: limit the current with a larger series resistor (e.g. 10 kΩ), and give it a path with a **TVS or zener on the rail** (or external Schottky clamps to a rail that can absorb it). With 10 kΩ and a 3.6 V TVS, the rail stays at or below **3.6 V**.

* **2. Step-by-Step Calculation:**
1. Clamp level: pin = `V_DD + 0.6 V`; with V_DD = 3.3 V that's 3.9 V.
2. Initial injected current at the input peak: `(10 − 3.9)/1 kΩ = 6.1 mA` (the simulation shows 5.5 mA peaks while the rail starts rising).
3. Sleep load: `3.3 V / 33 kΩ = 100 µA`, far less than the injected current. The 1 µF decoupling capacitor charges up and V_DD rises.
4. Equilibrium: V_DD rises until the average injected current equals the load current, `V_DD/33 kΩ`. That happens at about **7.6 V**; the pin then reaches 8.3 V with 1.8 mA current peaks.
5. Fix: 10 kΩ limits the peak to `(10 − 3.9)/10 kΩ = 0.6 mA`. A 3.6 V TVS on the rail absorbs that, so V_DD ≤ **3.6 V**.
6. Datasheet check: most microcontrollers specify a maximum injected current per pin (typically ±1 to ±5 mA) and a total for the chip. Size R for the worst-case overvoltage.

* **3. Tricky Points Top Companies Ask:**
- **Back-powering an unpowered board:** with V_DD off, a signal on an input powers the whole chip through its ESD diode. The chip may half-start, latch up or corrupt memory. A common bring-up mystery: "the LED glows faintly with power off."
- **ESD diodes are for nanosecond ESD pulses,** not continuous fault current. Relying on them for a 12 V or 24 V field input is a design error; add external protection.
- **Latch-up:** current injected into the substrate can trigger a parasitic thyristor in CMOS that shorts V_DD to ground until power is removed. Datasheets list a latch-up current rating.
- **ADC accuracy:** injected current on one pin can shift the reading on neighbouring ADC channels, even well below the damage level.
- **Limiter alternative:** two back-to-back diodes to ground limit a signal to ±0.6 V, a common input protection for a high-gain amplifier (Figure 1.78).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Clamp current must go somewhere.**" Limit it with series R (≤ 1 mA) and give it a sink (TVS or zener on the rail, or a load bigger than the injection).

* **5. Circuit Diagram:** ![KiCad schematic for Question 42](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_42.svg)
KiCad source: `schematics/kicad/q1_42.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: V_DD rail pumped up by clamp-diode current injection, and the pin waveform](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_42.png)

**Key points (from the simulation):**

- 1 kΩ series, no rail clamp: V_DD climbs from 3.3 V to **7.6 V** within about 15 ms and stays there.
- 10 kΩ series plus 3.6 V TVS on the rail: V_DD stays at or below **3.60 V**.
- Pin waveform in the 1 kΩ case: clamped at `V_DD + 0.6 = 8.3 V` on top and at **−0.6 V** by the ground diode. The current into the V_DD clamp is **1.8 mA** peaks.

## Question 43: How do two diodes give a real-time clock uninterrupted power from either the +5 V supply or a 3 V coin cell, and why use Schottky diodes?

* **Source & Skill Tag:** [1] §1.6.6B Diode gates (battery backup, Figure 1.71) | Power Electronics & BMS
* **1. Direct Answer:**
Connect each source through its own diode to the clock's supply pin (a **diode-OR**). The higher source forward-biases its diode and supplies the load; the lower source's diode is reverse-biased, so it supplies nothing. While +5 V is on, the clock gets `5 − V_f` and the coin cell carries no current. When +5 V falls below the cell voltage, the cell's diode takes over automatically with no gap. The cell's diode also stops the 5 V rail from **charging** the lithium coin cell, which is dangerous and not allowed by safety standards. Schottky diodes lose about 0.3 V instead of 0.6 V, which matters at 3 V: the simulation gives **2.7 V** from the cell with Schottky diodes versus **2.4 V** with silicon diodes.

* **2. Step-by-Step Calculation:**
1. Main on, silicon: `V_RTC = 5 − 0.6 = 4.4 V`. Schottky: `5 − 0.3 = 4.7 V`.
2. Cell diode: `V_anode − V_cathode = 3.0 − 4.4 = −1.4 V`, reverse-biased; cell current ≈ 0 (only diode leakage).
3. Main off, silicon: `V_RTC = 3.0 − 0.6 = 2.4 V`. Schottky: `3.0 − 0.3 = 2.7 V`. Both are above the clock's 1.8 V minimum.
4. Change-over happens when +5 V falls to `V_cell` (the two diode drops are equal). The decoupling capacitor bridges the moment, so there is no glitch.
5. Battery life: a CR2032 holds about 220 mAh. At a real clock's 0.25 µA that's about 100 years; at the simulated 90 µA load it's only about 100 days. Measure the backup current before choosing a cell.

* **3. Tricky Points Top Companies Ask:**
- **Schottky leakage:** a Schottky's reverse leakage (µA at hot temperatures) flows *into* the coin cell while +5 V is on. That is a small charging current, and safety standards limit it. Choose a low-leakage part, or add a series resistor (around 1 kΩ) in the cell's path.
- **Ideal-diode ICs** use a MOSFET with ~10 mV drop instead of a diode. They are used for power-path selection (USB vs battery) at higher currents, where diode drop and heat matter.
- **The same idea appears in "diode-OR" redundant supplies** (two PSUs feeding one bus) and in diode logic gates.
- **A floating clock-chip input during change-over:** the I²C pins of the clock must not be driven high while the processor side is unpowered, or they back-power the bus (see Q42). Clock chips handle this with an internal switch-over.
- **Voltage-drop budget:** at 3 V, a 0.6 V silicon drop is 20 % of the supply. This is a common reason to choose a Schottky part.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Diode-OR: the highest voltage wins, the others sleep.**" Use Schottky diodes for low-voltage paths, and remember they leak more.

* **5. Circuit Diagram:** ![KiCad schematic for Question 43](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_43.svg)
KiCad source: `schematics/kicad/q1_43.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: +5 V main failing and the coin cell taking over the RTC supply](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_43.png)

**Key points (from the simulation):**

- Main supply on: V_RTC = **4.4 V** (silicon) / **4.7 V** (Schottky), and the cell current is **0 µA**.
- +5 V decays from 20 ms; V_RTC follows it down, one diode drop below, until the cell takes over.
- Cell takes over at about 37–38 ms: V_RTC = **2.4 V** (silicon) / **2.7 V** (Schottky), both above the 1.8 V minimum.
- The cell current steps from 0 to about **80–90 µA** with no interruption of the clock's supply.

## Question 44: A MOSFET switches a 12 V relay coil. Without a diode across the coil the MOSFET fails after a few weeks; with a diode the relay releases slowly. Explain both, and give a better fix.

* **Source & Skill Tag:** [1] §1.6.7 Inductive loads and diode protection (Figures 1.83–1.85) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
An inductor's current can't change instantly (`V = L·di/dt`). When the MOSFET turns off, the coil keeps its 100 mA flowing and forces the drain voltage up until *something* conducts. With nothing across the coil, that something is the MOSFET itself: it **avalanches** (60 V here) and absorbs the coil's stored energy, `½LI² = 0.5 mJ`, on every switch-off, which eventually kills it. A **flyback diode** across the coil gives the current a path: the drain only rises to `12 + 0.7 = 12.7 V`. But now only the coil's own resistance and one diode drop oppose the current, so it decays slowly (**1.6 ms** to 10 mA here) and the relay contacts open late and weakly. The better fix is a **diode plus a zener** (or a resistor): the drain is clamped at a safe, higher voltage (**37 V** with a 24 V zener) and the current ramps to zero about **5× faster** (**0.29 ms**).

* **2. Step-by-Step Calculation:**
1. Coil: L = 0.1 H, R = 120 Ω → `I = 12/120 = 100 mA`, `τ = L/R = 0.83 ms`, stored energy `½ × 0.1 × 0.1² = 0.5 mJ`.
2. Diode only: voltage across the coil during turn-off is `−(0.7 + I·R)`. Time to fall to 10 mA: `τ·ln[(0.1 + 0.7/120)/(0.01 + 0.7/120)] = 0.83 × 1.9 = 1.58 ms`.
3. Diode + 24 V zener: clamp across the coil = 24.7 V. Time: `τ·ln[(0.1 + 24.7/120)/(0.01 + 24.7/120)] = 0.29 ms`. Drain peak `12 + 24.7 = 36.7 V`, so a 60 V MOSFET has margin.
4. No diode, 60 V avalanche: clamp across the coil = 48 V → 0.17 ms, but the MOSFET dissipates about 0.5 mJ per turn-off. At 10 switch-offs per second that's 5 mW on average, but each event is a high-energy avalanche pulse.
5. Diode rating: it must carry the coil current (100 mA) briefly. A 1N4148 or 1N4004 is fine.

* **3. Tricky Points Top Companies Ask:**
- **Slow release is a real failure:** relay contacts that open slowly arc longer and wear faster, and a solenoid valve closes late. That's why automotive and industrial drivers use zener or TVS clamps, not plain diodes.
- **Place the diode at the coil, not at the board connector,** when the coil is at the end of a cable. Otherwise the cable's inductance still produces a spike at the switch.
- **Ringing after the clamp releases:** when the current reaches zero, the coil's inductance resonates with the switch and wiring capacitance. A small RC snubber damps it.
- **AC coils and transformers** can't use a diode (it would conduct every half-cycle). Use an RC snubber (e.g. 100 Ω + 0.05 µF) or a bidirectional TVS or MOV.
- **"Avalanche-rated" MOSFETs** can survive repetitive avalanche up to a specified energy (E_AS, E_AR). Check that before relying on it; most designs shouldn't.
- **Bench symptom:** a scope on the drain without a flyback diode shows a flat-topped spike at the MOSFET's breakdown voltage. That plateau is the giveaway.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Every inductor you switch off needs a planned path for its current.**" Diode = safe but slow; diode + zener = safe and fast (higher clamp voltage, faster release).

* **5. Circuit Diagram:** ![KiCad schematic for Question 44](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_44.svg)
KiCad source: `schematics/kicad/q1_44.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: relay-coil turn-off with a flyback diode, a diode plus zener, and no diode](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_44.png)

**Key points (from the simulation):**

- Flyback diode: drain clamped at **12.7 V**; coil current decays exponentially, **1.58 ms** to 10 mA.
- Diode + 24 V zener: drain clamped at **36.7 V**; current ramps down almost linearly in **0.29 ms**.
- No diode: drain flies up until the MOSFET avalanches at **60 V**; the current is gone in **0.17 ms**, but the MOSFET absorbs the coil's **0.5 mJ** every time.
- After the clamp releases, the drain settles back to 12 V with a small ring.

## Question 45: You can charge a capacitor from 12 V through a resistor, or through an inductor and a diode. Compare the final voltage and the energy efficiency.

* **Source & Skill Tag:** [1] §1.6.8 Interlude: inductors as friends (resonant charging, Figure 1.86) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Charging a capacitor through a resistor from a fixed voltage **always wastes exactly half** the energy taken from the source, whatever the resistor value. The source delivers `Q·V = C·V²`; the capacitor stores only `½C·V²`. Through an **inductor**, the current rises and falls as a half-sine. The inductor stores energy while the capacitor voltage is below V_in, then releases it, carrying the capacitor on to about **2 × V_in**. A series diode stops the current at zero, so the capacitor keeps that voltage. Ideally no energy is lost. In the simulation: resistor → **12 V, 50 % lost**; inductor + diode → **23.1 V, 96 % of the source energy stored** in about **99 µs** (half the LC period). This is used for flash and strobe supplies, and it's the principle behind lossless charge pumps and switching converters.

* **2. Step-by-Step Calculation:**
1. LC values: L = 100 µH, C = 10 µF. `Z_0 = √(L/C) = 3.16 Ω`; `t_f = π√(LC) = π × 31.6 µs = 99 µs`.
2. Peak current: `I_pk = V_in/Z_0 = 12/3.16 = 3.8 A` (simulated 3.65 A, reduced by the diode drop and winding resistance). The resistor was chosen as 3.16 Ω to give the same 3.8 A starting current.
3. Final voltage (ideal): `2 × V_in = 24 V`; with a 0.3 V Schottky and 0.05 Ω: **23.1 V**.
4. Resistive: source energy `C·V² = 10 µF × 144 = 1.44 mJ`; stored `½C·V² = 0.72 mJ` → **50 %**.
5. Resonant: source energy `V_in·Q = 12 × 10 µF × 23.06 = 2.77 mJ`; stored `½ × 10 µF × 23.06² = 2.66 mJ` → **96 %**.

* **3. Tricky Points Top Companies Ask:**
- **The 50 % loss doesn't depend on R:** a smaller resistor charges faster with a larger current, but the energy lost is the same `½C·V²`. Students often think a "small enough" R removes the loss.
- **Remove the diode and it oscillates** between 0 and 2·V_in forever (in an ideal circuit). The diode is what "catches" the peak.
- **Precharge in battery packs and EV inverters:** big DC-link capacitors are precharged through a resistor before the main contactor closes. That wastes half the energy, but it's simple and safe. Resonant or converter-based precharge is used when efficiency or speed matter.
- **Diode recovery:** at the end of the half-cycle the diode must turn off cleanly. A slow diode briefly conducts in reverse and lets some charge back out (see reverse recovery).
- **Repeated charging pumps higher:** if the capacitor starts at V_0 instead of 0, it ends at `2·V_in − V_0`. Some flyback and charge-pump circuits exploit this.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Resistor charging: half the energy is lost, always. LC + diode: twice the voltage, almost no loss.**" Charging time = half an LC period, `π√(LC)`.

* **5. Circuit Diagram:** ![KiCad schematic for Question 45](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_45.svg)
KiCad source: `schematics/kicad/q1_45.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: resistive vs resonant (LC + diode) charging of 10 µF from 12 V](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_45.png)

**Key points (from the simulation):**

- Through 3.16 Ω: exponential charge to **12 V** with τ = 32 µs; **50 %** of the source energy is lost in the resistor.
- Through 100 µH + diode: half-sine current of **3.65 A** peak lasting **99 µs**; the capacitor ends at **23.1 V ≈ 2 × V_in**.
- **96 %** of the source energy ends up in the capacitor; the small loss is the diode drop and winding resistance.

## Topic reference — T1.9: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.6.6 | Circuit applications of diodes | 35–38 | Q1.41, Q1.42, Q1.43 |
| §1.6.7 | Inductive loads and diode protection | 38–39 | Q1.44 |
| §1.6.8 | Interlude: inductors as friends | 39–40 | Q1.45 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T1.10 Impedance and Reactance, Complex Numbers, Generalized Ohm's Law

## Question 46: Put 10 V peak at 1 kHz across a 10 mH inductor, and separately across a 10 µF capacitor. What current flows in each, and how is it timed relative to the voltage?

* **Source & Skill Tag:** [1] §1.7.1–1.7.2, §1.7.4 Reactance of capacitors and inductors | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Capacitors and inductors behave like frequency-dependent resistors, called **reactance** (X, in ohms), with the current shifted by a quarter cycle (90°). For a capacitor `X_C = 1/(2πfC)`: at 1 kHz, 10 µF gives **15.9 Ω**, so the current is `10/15.9 = 0.628 A` peak, and it **leads** the voltage by 90° (it peaks when the voltage is crossing zero on its way up). For an inductor `X_L = 2πfL`: 10 mH gives **62.8 Ω**, so `I = 10/62.8 = 0.159 A` peak, and it **lags** the voltage by 90°. Reactance changes with frequency in opposite directions: double the frequency and the capacitor passes twice the current, while the inductor passes half.

* **2. Step-by-Step Calculation:**
1. `ω = 2π × 1000 = 6283 rad/s`.
2. Capacitor: `X_C = 1/(ωC) = 1/(6283 × 10 µF) = 15.9 Ω` → `I_C = 10/15.9 = 0.628 A` peak (0.444 A rms).
3. Inductor: `X_L = ωL = 6283 × 10 mH = 62.8 Ω` → `I_L = 10/62.8 = 0.159 A` peak.
4. Timing: a 90° shift at 1 kHz is a quarter of the 1 ms period = **0.25 ms**. The voltage peaks at 0.25 ms; I_C peaks at 0 ms (earlier) and I_L at 0.5 ms (later).
5. Complex form: `Z_C = −jX_C = −j15.9 Ω` and `Z_L = +jX_L = +j62.8 Ω`. The sign of j carries the lead/lag.
6. Crossover: X_L = X_C when `f = 1/(2π√(LC)) = 503 Hz` (resonance, the topic of T1.13).

* **3. Tricky Points Top Companies Ask:**
- **"ELI the ICE man":** in an inductor (L), E (voltage) comes before I; in a capacitor (C), I comes before E.
- **No power is dissipated** in an ideal L or C: energy flows in for a quarter cycle and back out for the next. The current still heats the wires and the source (see T1.11 on power factor).
- **Reactance at DC:** a capacitor is an open circuit (X_C → ∞); an inductor is a short (X_L → 0, just its winding resistance). Interviewers often ask for "both ends" checks.
- **Real parts are not ideal:** an inductor has winding resistance and self-capacitance; a capacitor has ESR and ESL (see Q47). Above their self-resonant frequency they swap roles.
- **Steady state vs switch-on:** the formulas describe the steady sinusoidal state. At switch-on, an inductor can carry a DC offset current (this is why a transformer can draw a big inrush current).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**X_C = 1/(2πfC) falls with frequency, X_L = 2πfL rises with it.**" C: current leads; L: current lags (ELI the ICE man).

* **5. Circuit Diagram:** ![KiCad schematic for Question 46](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_46.svg)
KiCad source: `schematics/kicad/q1_46.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: voltage and the currents in 10 mH and 10 µF at 1 kHz](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_46.png)

**Key points (from the simulation):**

- Voltage: 10 V peak, peaking at 0.25 ms.
- Capacitor current **0.628 A** peak (X_C = 15.9 Ω), peaking at 0 ms: **90° before** the voltage.
- Inductor current **0.159 A** peak (X_L = 62.8 Ω), peaking at 0.5 ms: **90° after** the voltage.

## Question 47: Why does a 100 nF decoupling capacitor stop working as a capacitor above about 16 MHz, and what sets that frequency?

* **Source & Skill Tag:** [1] §1.7.4–1.7.5 Reactance of capacitors and inductors; impedances in series | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
A real capacitor plus its pads and vias is a **series RLC**: the capacitance, an equivalent series resistance (ESR, here 20 mΩ) and an equivalent series inductance (ESL, about 1 nH for an 0402 part with its vias). Impedances in series add: `Z = ESR + jωL − j/(ωC)`. At low frequency the capacitor's reactance dominates and |Z| falls as frequency rises. At the **self-resonant frequency** `f = 1/(2π√(L·C)) = 15.9 MHz` the two reactances cancel and only the ESR is left (**20 mΩ**). Above that, the ESL dominates and |Z| rises with frequency: the part now **behaves as an inductor**. At 300 MHz the "100 nF capacitor" is about **1.9 Ω**, no better than a short trace. That's why high-speed boards use small capacitors with short, low-inductance connections, several values, and the plane capacitance.

* **2. Step-by-Step Calculation:**
1. At 100 kHz: `X_C = 1/(2π × 100 kHz × 100 nF) = 15.9 Ω`; `X_L = 2π × 100 kHz × 1 nH = 0.6 mΩ`, negligible → |Z| ≈ 15.9 Ω (simulated 15.92 Ω).
2. Self-resonance: `f_SR = 1/(2π√(1 nH × 100 nF)) = 1/(2π × 10 ns) = 15.9 MHz`; |Z| = ESR = **20 mΩ** (simulated 20.0 mΩ, phase 0°).
3. At 100 MHz: `X_L = 0.63 Ω`, `X_C = 0.016 Ω` → |Z| ≈ 0.61 Ω, phase +88°.
4. At 300 MHz: `X_L = 1.88 Ω` → the decoupling capacitor is useless for a 300 MHz noise current.
5. The value doesn't fix it: a 10 nF part with the same 1 nH has `f_SR = 50 MHz`, but its impedance above 50 MHz is **the same** `2πf·1 nH`. Only lower ESL (shorter path, more vias, smaller package, reverse-geometry parts) helps there.

* **3. Tricky Points Top Companies Ask:**
- **Mounting inductance often exceeds the part's own ESL:** a 2 mm trace from pad to via adds about 1–2 nH. Put the via inside or right next to the pad, and use two vias per pad.
- **Parallel capacitors of different values** create an anti-resonance peak between their self-resonances, where the smaller capacitor's capacitance resonates with the larger one's ESL. A careless 10 µF + 100 nF + 1 nF ladder can make a peak worse than one value alone.
- **Ceramic capacitors lose capacitance with DC bias:** an X5R 0402 rated 10 µF at 6.3 V may deliver only 3–4 µF at 3.3 V, which shifts f_SR up.
- **Target-impedance design:** PDN design picks enough capacitors so that |Z| stays below `ΔV_allowed / ΔI` across the whole frequency band of the load's current.
- **Above roughly 100 MHz, the plane pair and the package/die capacitance do the decoupling,** not discrete capacitors.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Every capacitor is an inductor above its self-resonance.**" `f_SR = 1/(2π√(ESL·C))`; 100 nF with 1 nH ≈ 16 MHz. To go higher, lower the inductance, not the capacitance.

* **5. Circuit Diagram:** ![KiCad schematic for Question 47](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_47.svg)
KiCad source: `schematics/kicad/q1_47.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: impedance magnitude and phase of a real 100 nF capacitor vs frequency](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_47.png)

**Key points (from the simulation):**

- The red dots are Simscape measurements at nine frequencies; they sit on the calculated curve.
- 100 kHz: **15.9 Ω**, phase −90° (pure capacitor).
- 15.9 MHz: **20 mΩ** = ESR, phase 0°. This is the self-resonance.
- 300 MHz: **1.88 Ω**, phase +89°: the part behaves as a 1 nH inductor.

## Question 48: 10 V peak at 1 kHz drives a 1 kΩ resistor in series with a 159 nF capacitor. A meter reads 7.07 V across the resistor and 7.07 V across the capacitor. How can 7.07 + 7.07 equal 10?

* **Source & Skill Tag:** [1] §1.7.3–1.7.5 Voltages and currents as complex numbers; Ohm's law generalized | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Kirchhoff's voltage law still holds at every instant: `v_R(t) + v_C(t) = v_in(t)`. But the two voltages **don't peak at the same time**, so their *amplitudes* don't simply add. Use complex numbers (phasors), which carry both size and timing. At 1 kHz the capacitor's reactance is `X_C = 1/(2π × 1 kHz × 159 nF) = 1 kΩ`, so `Z = R − jX_C = 1000 − j1000 Ω = 1.41 kΩ ∠−45°`. The current is `10 V / 1.41 kΩ = 7.07 mA` peak. Then `V_R = 7.07 V ∠+45°` and `V_C = 7.07 V ∠−45°`: two equal arrows **90° apart**. Their sum is `√(7.07² + 7.07²) = 10 V`, at 0°. The simulation gives exactly 7.07 V each, at +45° and −45°.

* **2. Step-by-Step Calculation:**
1. `X_C = 1/(2π × 1000 × 159.15 nF) = 1000 Ω`.
2. `Z = R − jX_C = 1000 − j1000 Ω`; `|Z| = 1414 Ω`, angle `−45°`.
3. `I = V/Z = 10∠0° / 1414∠−45° = 7.07 mA ∠+45°`. The current leads the source, because the circuit is capacitive.
4. `V_R = I·R = 7.07 V ∠+45°`.
5. `V_C = I·(−jX_C) = 7.07 mA ∠45° × 1000 ∠−90° = 7.07 V ∠−45°`.
6. Check: `V_R + V_C = 7.07(cos45 + j sin45) + 7.07(cos45 − j sin45) = 10 + j0 V`. ✓

* **3. Tricky Points Top Companies Ask:**
- **Meters read magnitudes, not phasors.** Adding the readings of a DMM across series parts in an AC circuit gives nonsense (14.1 V here); you need the phase too.
- **Rules carry over:** with complex impedances, series and parallel formulas, voltage dividers and Thévenin all work exactly as for resistors.
- **Magnitude shortcut:** `|A·B| = |A|·|B|` and `|A/B| = |A|/|B|`, so you often get amplitudes without full complex algebra: `|I| = |V|/|Z|`.
- **Sign convention:** with `V(t) = Re(V·e^{jωt})`, `Z_C = −j/(ωC)` and `Z_L = +jωL`. Some texts (and physics) use `e^{−iωt}` and flip the sign of j. Stick to one convention.
- **This is the 1st-order RC filter at its −3 dB point:** with R = X_C, the capacitor voltage is `1/√2 = 0.707` of the input, 45° late. T1.12 builds filters on this.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**In AC, add voltages as arrows, not as numbers.**" R and C voltages are 90° apart: `V_in = √(V_R² + V_C²)`.

* **5. Circuit Diagram:** ![KiCad schematic for Question 48](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_48.svg)
KiCad source: `schematics/kicad/q1_48.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: input, resistor and capacitor voltages, with the phasor diagram](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_48.png)

**Key points (from the simulation):**

- V_in 10.0 V peak; V_R **7.07 V** peak, **45° ahead**; V_C **7.07 V** peak, **45° behind**.
- At every instant `v_R + v_C = v_in`, but the peaks occur at different times.
- Phasor diagram: V_R (+45°) followed by V_C (−45°) closes the triangle on V_in = 10 V ∠0°. The current is 7.07 mA, in phase with V_R.

## Question 49: You have an unmarked inductor and only a function generator, a 100 Ω resistor and a two-channel scope. How do you measure its inductance and resistance at 1 kHz?

* **Source & Skill Tag:** [1] §1.7.5 Ohm's law generalized (complex impedance from amplitude and phase) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Put the unknown part (DUT) in series with a known **sense resistor** (100 Ω) to ground and drive the pair with a sine. CH1 measures the voltage across both; CH2 measures the voltage across the resistor, which is the current times 100 Ω and is ground-referenced. The ratio of amplitudes gives |Z_total|, and the **time shift** between the two waveforms gives the phase. Then `Z_total = V_CH1 / I`, and subtract the 100 Ω: what's left is the DUT. In the simulation: CH1 = 1.515 V peak, CH2 = 1.049 V peak (I = 10.49 mA), CH2 peaks **72 µs later** (25.8°). That gives `Z_total = 144 Ω ∠25.8° = 130 + j62.8 Ω`, so `Z_DUT = 30 + j62.8 Ω`: **R = 30 Ω, L = 62.8/(2π × 1 kHz) = 10.0 mH**.

* **2. Step-by-Step Calculation:**
1. Current: `I = V_CH2/R_s = 1.049/100 = 10.49 mA` peak.
2. `|Z_total| = V_CH1/I = 1.515/0.01049 = 144.4 Ω`.
3. Phase: `φ = 360° × Δt × f = 360 × 71.7 µs × 1 kHz = 25.8°`. The current lags, so the load is inductive.
4. `Z_total = 144.4(cos 25.8° + j sin 25.8°) = 130.0 + j62.8 Ω`.
5. `Z_DUT = Z_total − 100 = 30.0 + j62.8 Ω` → `|Z_DUT| = 69.6 Ω ∠64.5°`.
6. `L = X/(2πf) = 62.8/6283 = 10.0 mH`; `R = 30 Ω` (the winding resistance, plus core loss at this frequency).

* **3. Tricky Points Top Companies Ask:**
- **Ground placement:** with the sense resistor at the bottom, both probes share the scope ground. If the resistor were at the top, you'd need a differential measurement (CH1 − CH2) and its common-mode error.
- **Choose R_s close to |Z_DUT|:** if R_s ≫ |Z_DUT|, the phase shift is tiny and hard to read; if R_s ≪ |Z_DUT|, CH2 is tiny and noisy.
- **Measure phase with the scope's cursors at zero crossings,** or better, use the scope's phase measurement or an XY Lissajous plot. Peaks are flat and hard to time precisely.
- **The result depends on frequency:** inductors show core loss and saturation, and capacitors show ESR and dielectric loss. Measure at the frequency and current the part will see. An LCR meter does exactly this calculation internally.
- **The generator's 50 Ω output doesn't matter,** because CH1 is measured after it. The method ratios the two channels and doesn't rely on the generator's set amplitude.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Amplitude ratio gives |Z|, time shift gives the angle: φ = 360°·f·Δt.**" Then real part = R, imaginary part = ωL (or −1/ωC).

* **5. Circuit Diagram:** ![KiCad schematic for Question 49](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_49.svg)
KiCad source: `schematics/kicad/q1_49.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: scope CH1 (DUT + sense resistor) and CH2 (sense resistor) at 1 kHz](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_49.png)

**Key points (from the simulation):**

- CH1 **1.51 V** peak; CH2 **1.049 V** peak → current **10.49 mA** peak.
- CH2 peaks **72 µs** after CH1 = **25.8°** of lag.
- `Z_total = 144 ∠25.8° Ω = 130 + j62.8 Ω`; minus 100 Ω gives **R = 30 Ω, L = 10.00 mH**, matching the part in the model.

## Question 50: A cheap mains-powered gadget uses a 470 nF "X2" capacitor instead of a transformer to make 12 V. How does that work, how much current can it supply, and what are the dangers?

* **Source & Skill Tag:** [1] §1.7.1, §1.7.4 Reactance (a capacitor across the powerline draws current but dissipates no power) | Power Electronics & BMS
* **1. Direct Answer:**
It's a **capacitive dropper**. The capacitor's reactance at 50 Hz, `X_C = 1/(2π × 50 × 470 nF) = 6.8 kΩ`, limits the mains current to about `230 V / 6.8 kΩ ≈ 34 mA rms`, like a resistor would. But because the capacitor's current and voltage are 90° apart, it **dissipates almost no power**. A resistor dropping the same current would burn about **7.3 W**. A bridge rectifies the current, and a 12 V zener plus a reservoir capacitor turn it into a 12 V rail. The simulation gives **34 mA rms** from the mains, **12.0 V** out, a **17.6 mA** load, and **0.000 W** in the X2 capacitor. The dangers: the output is **not isolated** (the whole circuit is at mains potential), the available current is small and fixed, and the capacitor must be a safety-rated X2 type with a series resistor and a bleeder.

* **2. Step-by-Step Calculation:**
1. `X_C = 1/(2π × 50 × 470 nF) = 6773 Ω`.
2. Mains current: `I ≈ 230/6773 = 34 mA rms` (the 12 V output and 100 Ω barely change it; simulated 33.7 mA).
3. DC available after the bridge: about `0.9 × I_rms ≈ 30 mA`. The load takes `12/680 = 17.6 mA`; the zener takes the remaining ~13 mA (0.16 W).
4. Power: series 100 Ω `= 0.034² × 100 = 0.11 W`; load 0.21 W; total from the mains **0.51 W**; X2 capacitor **0 W**.
5. Resistive dropper for comparison: `(230 − 12) V × 34 mA ≈ 7.3 W` of heat.
6. Capacitor voltage: it must withstand the full mains peak (≈ 312 V simulated, 325 V nominal) plus surges, hence a 275 Vac or 310 Vac X2 rating.

* **3. Tricky Points Top Companies Ask:**
- **The zener must take the full current when the load is off:** the capacitor sets the current, not the load. Size the zener for `≈ 30 mA × 12 V = 0.36 W` (use 1 W).
- **Switch-on surge:** if the plug is inserted at the mains peak, the empty capacitor is a short. The series resistor (fusible, 1/2–1 W) limits the inrush; without it, the bridge and zener can fail.
- **Bleeder resistor (1 MΩ):** without it, C1 can hold a charge of about 325 V and shock someone through the plug pins after unplugging.
- **Mains frequency and voltage set the current:** on 60 Hz the current is 20 % higher; on 120 V it's about half. The design isn't universal-input.
- **Not isolated:** any user-touchable part (buttons, USB, debug header) must be insulated. For debugging, use an isolation transformer; never ground a scope probe to "GND" on such a board.
- **X2 capacitors lose capacitance over years** (self-healing film), so the available current slowly drops; design with margin.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**On 230 V, 50 Hz: about 70 mA rms per µF of dropper capacitance, and almost no heat in it.**" But it's non-isolated, so treat every node as live mains.

* **5. Circuit Diagram:** ![KiCad schematic for Question 50](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_50.svg)
KiCad source: `schematics/kicad/q1_50.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: capacitive dropper mains current, mains voltage and 12 V output](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_50.png)

**Key points (from the simulation):**

- Mains current: **34 mA rms**, set by X_C = 6.8 kΩ. It peaks near the mains zero-crossings, i.e. about 90° ahead of the voltage.
- Short flat steps in the current at each zero-crossing are where the bridge changes over and the 12 V output is reflected back.
- Output: **12.0 V** (zener clamped) with a **17.6 mA** load.
- Power: **0.51 W** from the mains, **0.000 W** in the X2 capacitor, versus about **7.3 W** for a resistor dropping the same current.

## Topic reference — T1.10: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.7.1 | Frequency analysis of reactive circuits | 41–44 | Q1.46, Q1.50 |
| §1.7.2 | Reactance of inductors | 44 | Q1.46 |
| §1.7.3 | Voltages and currents as complex numbers | 44–45 | Q1.48 |
| §1.7.4 | Reactance of capacitors and inductors | 45–46 | Q1.46, Q1.47, Q1.48, Q1.50 |
| §1.7.5 | Ohm's law generalized | 46–47 | Q1.47, Q1.48, Q1.49 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T1.11 Power in Reactive Circuits and Power Factor

## Question 51: A 10 µF capacitor across 230 V, 50 Hz draws 0.72 A. Why does it dissipate no power, and what is the "166 VA" you get by multiplying volts and amps?

* **Source & Skill Tag:** [1] §1.7.6 Power in reactive circuits (Figure 1.94, Exercise 1.27) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Instantaneous power is always `p(t) = v(t)·i(t)`. In a capacitor the current is 90° ahead of the voltage, so for one quarter cycle v and i have the same sign (the capacitor charges and **takes** energy), and for the next quarter they have opposite signs (it discharges and **gives the energy back**). Power sloshes in and out at 100 Hz, and its **average is zero**. The product `V_rms × I_rms = 230 × 0.72 = 166 VA` is the **apparent power**. For a pure capacitor it is entirely **reactive power** (166 var): energy that circulates between the mains and the capacitor without being used. The simulation gives **0.72 A rms, 0.005 W average** (essentially zero; the tiny value is the 0.01 Ω series resistance), and ±166 W peaks of instantaneous power.

* **2. Step-by-Step Calculation:**
1. `X_C = 1/(2π × 50 × 10 µF) = 318 Ω` → `I = 230/318 = 0.723 A rms`.
2. With `v = V_p sin ωt` and `i = I_p cos ωt`: `p(t) = V_p·I_p·sin ωt·cos ωt = ½V_p·I_p·sin 2ωt`, a sine at **100 Hz** with zero mean.
3. Peak of p(t): `½ × 325 × 1.022 = 166 W` (equal to `V_rms·I_rms`).
4. Real (average) power: `P = V_rms·I_rms·cos φ = 166 × cos 90° = 0 W`.
5. Reactive power: `Q = V_rms·I_rms·sin φ = 166 var`.
6. Energy swing: the capacitor stores `½CV_p² = ½ × 10 µF × 325² = 0.53 J` at each voltage peak and returns it a quarter cycle later.

* **3. Tricky Points Top Companies Ask:**
- **Zero power doesn't mean zero current:** the 0.72 A still flows through the wiring, fuse, switch and source, and heats *their* resistance (`I²R`). Size them for the current, not for the power.
- **VA vs W vs var:** watts = real power (P), var = reactive power (Q), VA = apparent power (S), with `S² = P² + Q²`. Transformer and UPS ratings are in VA because heating depends on current, whatever the phase.
- **Real capacitors dissipate a little:** `P = I²·ESR`, or `P = V·I·tan δ` (dissipation factor). For mains film capacitors that's milliwatts; for electrolytics carrying ripple current it can be significant (see T1.8 Q38).
- **Using complex rms phasors:** `P = Re(V·I*)`. With V = 230 and `I = j0.723`, `V·I* = −j166` → P = 0, Q = 166 var (capacitive, sign negative by convention).
- **The book's example:** 1 µF across 115 V, 60 Hz draws 43 mA and dissipates nothing. The same idea at a different scale.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Watts = V·I·cos φ.** A pure L or C has φ = 90°, so cos φ = 0: current flows, no power is used."

* **5. Circuit Diagram:** ![KiCad schematic for Question 51](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_51.svg)
KiCad source: `schematics/kicad/q1_51.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: voltage, current and instantaneous power of a 10 µF capacitor on 230 V, 50 Hz](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_51.png)

**Key points (from the simulation):**

- Current: **0.72 A rms**, leading the voltage by **90°**.
- Instantaneous power swings between **+166 W** (charging, red) and **−166 W** (discharging, green) at **100 Hz**.
- Average power: **0.005 W** (≈ 0). `V_rms × I_rms` = **166 VA**, all reactive.

## Question 52: A 1 kΩ resistor in series with 1 µF sits across 230 V, 50 Hz. Find the current, the real power, the apparent power and the power factor. Where is the power dissipated?

* **Source & Skill Tag:** [1] §1.7.6 Power in reactive circuits (series RC, Figure 1.95; Exercise 1.28) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The impedance is `Z = R − jX_C = 1000 − j3183 Ω`, magnitude **3336 Ω**, so the current is `230/3336 = 68.9 mA rms`, leading the voltage by **72.6°**. Only the resistor can turn energy into heat: `P = I²R = 0.0689² × 1000 = 4.75 W`. The apparent power is `S = V·I = 15.9 VA`, so the **power factor** is `P/S = 0.30 = cos 72.6°`. The capacitor's average power is zero (simulated 0.000 W): it only stores and returns energy. Note that `V²/R = 52.9 W` would be badly wrong, because the resistor doesn't see the full 230 V.

* **2. Step-by-Step Calculation:**
1. `X_C = 1/(2π × 50 × 1 µF) = 3183 Ω`.
2. `|Z| = √(1000² + 3183²) = 3336 Ω`; angle `= −atan(3183/1000) = −72.6°`.
3. `I = 230/3336 = 68.9 mA rms`, leading V by 72.6°.
4. `P = I²R = 4.75 W` (simulated 4.752 W, all in R). Equivalent form: `P = V²R/(R² + X_C²)`.
5. `S = V·I = 230 × 0.0689 = 15.9 VA`; `Q = I²X_C = 15.1 var`; check `√(4.75² + 15.1²) = 15.9` ✓.
6. `PF = P/S = R/|Z| = 1000/3336 = 0.30`.
7. Limits check: large C (X_C → 0) gives `P → V²/R = 52.9 W`, PF → 1; small C gives `P → I²R` with `I ≈ V·ωC`.

* **3. Tricky Points Top Companies Ask:**
- **Power factor = cos φ only for sine waves.** With distorted currents (rectifiers, Q40 in T1.8) the distortion lowers PF further, even when the fundamental is in phase.
- **Resistor rating:** the resistor dissipates 4.75 W continuously, so use a 10 W part with margin. Its instantaneous power peaks at 9.5 W (`2 × P`).
- **Instantaneous power can go negative** for the circuit as a whole (here down to −11 W): during part of each cycle the capacitor returns more energy than the resistor uses.
- **Series RC as a "lossless dropper"?** Only the R part loses power. A series capacitor sets the current without heat, which is exactly the capacitive-dropper trick (T1.10 Q50).
- **Exercise 1.28 at 115 V, 60 Hz** (1 µF + 1 kΩ): X_C = 2653 Ω, I = 40.6 mA, P = 1.65 W. Same method.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**P = I²R, never V²/R across a mixed circuit. PF = R/|Z|.**" Only resistors make heat.

* **5. Circuit Diagram:** ![KiCad schematic for Question 52](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_52.svg)
KiCad source: `schematics/kicad/q1_52.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: voltage, current and power split between R and C for 1 kΩ + 1 µF on 230 V](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_52.png)

**Key points (from the simulation):**

- Current **68.9 mA rms**, leading the voltage by **73°**.
- Resistor power is always positive (0 to 9.5 W, mean **4.75 W**); capacitor power swings ± with mean **0.000 W**.
- `S = 15.9 VA`, `PF = 0.30 = cos 73°`.

## Question 53: An induction-motor-like load (20 Ω + 50 mH) on 230 V, 50 Hz has a poor power factor. What capacitor corrects it, and what changes in the line current and the power?

* **Source & Skill Tag:** [1] §1.7.6 Power in reactive circuits (power factor in distribution; Exercise 1.29, parallel case) | Power Electronics & BMS
* **1. Direct Answer:**
The load's impedance is `20 + j15.7 Ω` (|Z| = 25.4 Ω), so it draws **9.04 A**, lagging the voltage by 38°: **PF 0.79**, real power 1636 W, apparent power 2080 VA. The inductive (lagging) part of the current can be supplied locally by a **capacitor in parallel**, whose current leads by 90°. Choosing the capacitor so that its reactive current cancels the load's exactly, `C = X_L/(ω·|Z|²) = 77 µF`, gives **PF 1.00**. The line current drops to **7.11 A**, while the motor still gets exactly the same voltage and uses the same **1636 W**. The simulation confirms all of these numbers.

* **2. Step-by-Step Calculation:**
1. `X_L = 2π × 50 × 0.05 = 15.71 Ω`; `|Z| = √(20² + 15.71²) = 25.43 Ω`; `φ = atan(15.71/20) = 38.1°`.
2. `I = 230/25.43 = 9.04 A`; `P = I²R = 1636 W`; `S = 230 × 9.04 = 2080 VA`; `PF = cos 38.1° = 0.79`.
3. Reactive power to cancel: `Q = I²X_L = 9.04² × 15.71 = 1284 var`.
4. Capacitor: `Q_C = V²·ωC` → `C = 1284/(230² × 314.2) = 77.3 µF` (same as `X_L/(ω|Z|²)`).
5. After correction: `I_line = P/V = 1636/230 = 7.11 A`, in phase with V.
6. Saving: line current is 21 % lower, so the I²R loss in the supply cable drops by `1 − 0.786² = 38 %`.

* **3. Tricky Points Top Companies Ask:**
- **The load current doesn't change:** the motor still draws 9.04 A. The capacitor and motor exchange the reactive current locally, and only the *line* current drops.
- **Series vs parallel correction:** a series capacitor with `X_C = X_L` (C = 1/(ω²L) = 203 µF here, Exercise 1.29) also gives PF 1. But it changes the voltage across the load and creates a series resonance, so mains PF correction is always parallel.
- **Don't over-correct:** with too much C the PF goes leading, and the current rises again. At light load a fixed capacitor over-corrects, which is why industrial plants use switched capacitor banks.
- **Resonance with harmonics:** PF capacitors plus the supply inductance form a resonant circuit. If it lands near the 5th or 7th harmonic it amplifies harmonic currents; detuning reactors are used to prevent that.
- **Who cares:** utilities charge industrial users for kVA or penalise low PF (§1.7.6); residential users pay for kWh only.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Cancel the vars, keep the watts.**" `C = Q/(V²·ω)`; on 230 V, 50 Hz that's about **6 µF per 100 var**.

* **5. Circuit Diagram:** ![KiCad schematic for Question 53](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_53.svg)
KiCad source: `schematics/kicad/q1_53.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: line current of an RL load before and after a 77 µF power-factor capacitor](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_53.png)

**Key points (from the simulation):**

- Load alone: **9.04 A rms**, lagging 38°, **PF 0.79**.
- With 77 µF in parallel: **7.11 A rms**, exactly in phase with the voltage, **PF 1.00**.
- Real power unchanged at **1636 W**; apparent power falls from **2080 VA** to **1636 VA**.

## Question 54: On the bench, a DMM reads 230 V and 0.41 A on a small fan motor. A colleague says "95 W". How do you measure the real power, and what is it?

* **Source & Skill Tag:** [1] §1.7.6 Power in reactive circuits (P = average of v·i, Eq. 1.33) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
`V_rms × I_rms = 95 VA` is the **apparent** power. It equals real watts only if the current is in phase with the voltage. A motor is inductive, so the current lags. To get **real power**, average the instantaneous product: `P = (1/T)∫v·i dt`. On a scope, measure v with a **differential probe** and i with a **current probe**, make a math channel `v × i`, and take its mean, or use a power analyser or wattmeter, which does the same thing. Shortcut for sine waves: measure the delay between the voltage and current peaks, convert it to an angle, and use `P = V·I·cos φ`. In the simulation the current peaks **3.20 ms** after the voltage (57.5°), so **PF = 0.54** and **P = 51 W**, not 95 W.

* **2. Step-by-Step Calculation:**
1. Motor model: R = 300 Ω, L = 1.5 H → `X_L = 471 Ω`, `|Z| = 559 Ω`, `φ = 57.5°`.
2. `I = 230/559 = 0.412 A`; `S = 230 × 0.412 = 94.7 VA`.
3. Time delay → angle: `φ = 360° × Δt × f = 360 × 3.20 ms × 50 = 57.6°`.
4. `PF = cos 57.5° = 0.537` → `P = 94.7 × 0.537 = 50.9 W` (equals `I²R = 0.412² × 300 = 50.9 W`).
5. Scope math: the mean of v·i = **50.9 W**. The product goes negative for part of each cycle, when the inductance returns energy to the mains.

* **3. Tricky Points Top Companies Ask:**
- **Never ground a scope probe to a mains conductor.** The probe ground is tied to earth through the scope, so clipping it to the line shorts the mains. Use a differential probe, an isolation transformer for the *device under test* (never the scope), or a power analyser.
- **Use true-rms meters:** for non-sinusoidal currents an average-responding meter is wrong even for VA.
- **cos φ only works for sine waves:** for a switch-mode PSU or LED driver with pulsed current (T1.8 Q40), only the averaged `v·i` (or a power analyser) gives the right watts.
- **Low-cost plug-in power meters** do compute `mean(v·i)` and show W, VA and PF separately. Read the right number.
- **Average over whole cycles:** averaging over a non-integer number of cycles gives a ripple error. Scopes have a "cycle mean" measurement for this.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**DMM × DMM = VA, not W.** Watts = mean of v·i = V·I·cos φ, with φ = 360°·f·Δt."

* **5. Circuit Diagram:** ![KiCad schematic for Question 54](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_54.svg)
KiCad source: `schematics/kicad/q1_54.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: fan motor voltage, current and the scope math channel v times i](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_54.png)

**Key points (from the simulation):**

- The current peaks **3.20 ms** after the voltage = **58°** → PF = cos 58° = **0.54**.
- Scope math `v × i` swings from −45 W to +145 W; its mean is **50.9 W** (real power).
- `V_rms × I_rms` = **95 VA**: the apparent power the colleague mistook for watts.

## Question 55: The EMI filter of a mains power supply has an X capacitor across the line, plus a bleeder resistor. Why does a bigger X capacitor make it hard to meet standby-power limits, even though the capacitor itself uses no power?

* **Source & Skill Tag:** [1] §1.7.6 Power in reactive circuits (reactive current vs real power) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The X capacitor (across live and neutral) shorts differential-mode noise. At 50 Hz it draws a purely **reactive** current (34 mA for 470 nF, 159 mA for 2.2 µF) that costs **no real power** (PF ≈ 0.007). But when the plug is pulled, the capacitor can be left charged to the mains peak (325 V) and shock someone through the plug pins. Safety standards therefore require it to fall below about 60 V within 1 s, which needs a **bleeder resistor** with `τ = RC ≈ 0.5 s`. That resistor sits across the mains permanently and burns `V²/R`: **53 mW** with 470 nF and 1 MΩ, but **242 mW** with 2.2 µF and 220 kΩ. Against standby limits of a few hundred mW (or under 75 mW for "zero-standby" designs), that's a big share. Fix: an **X-capacitor discharge IC**, which connects the bleeder only when it detects the mains has gone.

* **2. Step-by-Step Calculation:**
1. Reactive current: `I = V·ωC = 230 × 314 × 470 nF = 34 mA` (2.2 µF: 159 mA). Reactive power 7.8 var / 36.6 var.
2. Discharge requirement: `325·e^(−t/τ) < 60 V` at t = 1 s → `τ < 1/ln(325/60) = 0.59 s`.
3. 470 nF: R ≤ 1.26 MΩ → choose 1 MΩ (τ = 0.47 s, simulated 60 V after **0.79 s**).
4. 2.2 µF: R ≤ 270 kΩ → 270 kΩ just fails (1.00 s), so choose **220 kΩ** (τ = 0.48 s, 60 V after **0.82 s**).
5. Bleeder loss: `230²/1 MΩ = 53 mW`; `230²/220 kΩ = 240 mW` (simulated 53.0 mW and 242 mW).
6. Bleeder rating: it sees 325 V peak continuously, so use two resistors in series (each rated ≥ 200 V), or a high-voltage MELF part.

* **3. Tricky Points Top Companies Ask:**
- **Bigger X capacitor = smaller bleeder = more standby loss:** `P_bleed = V²·C/τ`, proportional to C at fixed τ. This is the main trade-off in EMI-filter design.
- **X vs Y capacitors:** X (line-to-line) failure only blows the fuse; Y (line-to-earth) capacitors must never fail short, are limited in value by touch-current rules, and don't need bleeders the same way.
- **Reactive current still counts for EMI and inrush:** switching on at the mains peak drives a surge into the X capacitor. Fuses and NTCs must survive it.
- **Measure standby power properly:** a cheap plug-in meter might show "0.24 W" while the current reads 160 mA. The current is mostly reactive and the watts are real; both readings can be correct.
- **X-capacitor degradation:** self-healing film X2 capacitors lose capacitance over the years (more EMI). Bleeder resistors in series also guard against one resistor failing open.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**X-cap current is free, the bleeder is not: P = V²/R with R ≈ 0.5 s / C.**" Every 1 µF of X capacitance costs about 0.1 W of standby with a plain bleeder.

* **5. Circuit Diagram:** ![KiCad schematic for Question 55](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_55.svg)
KiCad source: `schematics/kicad/q1_55.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: X-capacitor reactive current and the discharge through the bleeder after unplugging](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_55.png)

**Key points (from the simulation):**

- 470 nF + 1 MΩ: **34 mA rms**, **53 mW** real power. 2.2 µF + 220 kΩ: **159 mA rms**, **242 mW**.
- Both currents lead the mains voltage by almost 90° (PF ≈ 0.007).
- Unplugged at the mains peak: both capacitors fall below 60 V in **0.79 s** and **0.82 s**, inside the 1 s limit.

## Topic reference — T1.11: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.7.4 | Reactance of capacitors and inductors (Z of L and C) | 45–46 | background |
| §1.7.6 | Power in reactive circuits (power factor) | 47–48 | Q1.51–Q1.55 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T1.12 RC High-Pass and Low-Pass Filters, Poles, dB per Octave and Phasors

## Question 56: Sketch the frequency response of a 1 kΩ + 159 nF RC low-pass filter. Where is the −3 dB point, where is it −6 dB, what is the slope above it, and what does the phase do?

* **Source & Skill Tag:** [1] §1.7.9 RC lowpass filters (Figure 1.104), §1.7.12 Phasor diagrams (Exercise 1.33), §1.7.13 Poles and dB per octave | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The capacitor and resistor form a frequency-dependent divider: `V_out/V_in = 1/(1 + jf/f₀)` with `f₀ = 1/(2πRC) = 1 kHz`. Well below f₀ the output equals the input (0 dB, 0°). At f₀ the two impedances are equal in magnitude, so `|H| = 1/√2` = **−3 dB** with **−45°** phase. The output is down to half (**−6 dB**) at `√3·f₀ = 1.73 kHz`, with −60° phase. Well above f₀, |H| ≈ f₀/f: **−20 dB per decade** (−6 dB per octave), and the phase approaches −90°. One RC section is a single **pole**. The Simscape points hit every one of these values: −3.01 dB/−45.0° at 1 kHz, −6.02 dB/−60.0° at 1.73 kHz, −20.0 dB at 10 kHz, −40.0 dB at 100 kHz.

* **2. Step-by-Step Calculation:**
1. `f₀ = 1/(2π × 1 kΩ × 159.15 nF) = 1000 Hz`.
2. Magnitude: `|H| = 1/√(1 + (f/f₀)²)`; phase `φ = −atan(f/f₀)`.
3. f = f₀: `|H| = 0.707` → `20 log 0.707 = −3.01 dB`, φ = −45°.
4. −6 dB (|H| = ½): `1 + (f/f₀)² = 4` → `f = √3·f₀ = 1.73 kHz`, φ = `−atan √3 = −60°` (Exercise 1.33).
5. f = 10 f₀: `|H| = 1/√101 = 0.0995` → −20.04 dB, φ = −84.3°. f = 100 f₀: −40.0 dB.
6. Slope: doubling f halves |H| → −6.02 dB/octave = −20 dB/decade.
7. Asymptotes: 0 dB below f₀ and a −20 dB/decade line through (f₀, 0 dB). The real curve is 3 dB below the corner of the asymptotes.

* **3. Tricky Points Top Companies Ask:**
- **The phase moves over two decades:** it is within 6° of its final value only a decade away from f₀ (−5.7° at f₀/10, −84° at 10 f₀). A filter at 10 kHz still shifts a 1 kHz signal by 6°, which matters in control loops and multi-channel phase matching.
- **"−3 dB" means power halves, voltage falls to 70.7 %:** not 50 %. 50 % voltage is −6 dB.
- **Amplitude and phase can't be chosen independently** in a minimum-phase circuit: a −20 dB/decade slope always comes with about −90° of phase. This is the basis of Bode's gain–phase relationship used in feedback stability.
- **Cascading n identical sections doesn't give a sharp knee:** n buffered poles give −20n dB/decade far away, but a soft, sagging corner. Sharp filters need LC or active designs (T1.13 and Chapter 6).
- **Source and load impedances shift f₀:** the source resistance adds to R, and the load resistance and capacitance appear in parallel with C (see Q58).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**One pole: −3 dB and −45° at f₀ = 1/(2πRC), then −20 dB/decade = −6 dB/octave.**" Half voltage (−6 dB) is at 1.73 f₀.

* **5. Circuit Diagram:** ![KiCad schematic for Question 56](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_56.svg)
KiCad source: `schematics/kicad/q1_56.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: Bode magnitude and phase of a 1 kHz RC lowpass filter](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_56.png)

**Key points (from the simulation):**

- The red dots are Simscape steady-state measurements at nine frequencies; they sit exactly on the exact curve.
- 1 kHz: **−3.01 dB, −45.0°**. 1.73 kHz: **−6.02 dB, −60.0°**.
- 10 kHz: **−20.0 dB** (−84°); 100 kHz: **−40.0 dB**: a −20 dB/decade slope.

## Question 57: A 1 Gb/s serial link uses a 100 nF AC-coupling capacitor into a 50 Ω receiver. Why does a long run of identical bits shift the received signal, and how do link designers prevent it?

* **Source & Skill Tag:** [1] §1.7.1C Blocking capacitor and §1.7.8 RC highpass filters (AC coupling) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The series capacitor and the 50 Ω source plus 50 Ω termination form an RC **high-pass filter** with `τ = 100 Ω × 100 nF = 10 µs` (f₃dB ≈ 16 kHz). A balanced pattern (1010…) has no DC content, so it passes untouched. But a long run of ones is effectively a slow DC step, and the high-pass lets it **droop** exponentially towards 0 V while the capacitor charges. In the simulation, 2000 ones (2 µs) droop from 0.40 V to **0.33 V**. When the 1010 pattern resumes, it is shifted: it now swings from **−0.47 to +0.33 V** around a moved baseline. That is **baseline wander**, and it eats into the receiver's noise margin. Fixes: **DC-balanced line codes** (8b/10b, 64b/66b or 128b/130b scrambling) that limit run length, and a capacitor big enough that `τ ≫ the longest run` (1 µF droops only to 0.392 V).

* **2. Step-by-Step Calculation:**
1. `τ = (R_TX + R_RX) × C = 100 Ω × 100 nF = 10 µs`; `f₃dB = 1/(2πτ) = 15.9 kHz`.
2. Run of 2000 bits at 1 ns/bit = 2 µs → droop factor `e^(−2/10) = 0.819` → `0.40 × 0.819 = 0.327 V` (simulated 0.329 V).
3. With 1 µF: `τ = 100 µs` → `0.40 × e^(−0.02) = 0.392 V`.
4. After the run, the capacitor holds about 0.07 V, so the pattern is offset by that amount: −0.47 / +0.33 V.
5. 8b/10b limits runs to 5 bits = 5 ns → droop `5 ns/10 µs = 0.05 %`, negligible.
6. Rule for choosing C: `τ ≫ longest run × UI`, e.g. PCIe uses 75–265 nF, relying on its coding to keep runs short.

* **3. Tricky Points Top Companies Ask:**
- **The AC-coupling capacitor is also a discontinuity:** its pads are wider than the 50 Ω trace, so designers cut out the reference plane under 0402/0201 pads to keep the impedance close to 50 Ω and avoid reflections.
- **ESL matters at multi-gigabit rates:** use small packages (0201/0402); a large capacitor in an 0805 case has more inductance than capacitance helps at 5 GHz.
- **Why AC-couple at all?** Transmitter and receiver can then use different common-mode voltages, and a short to a supply doesn't pass DC into the other chip.
- **The same effect appears on a scope set to AC coupling** (f ≈ 10 Hz) when you look at a slow square wave: the flat tops tilt.
- **DC-balanced codes cost bandwidth:** 8b/10b uses 25 % overhead; 64b/66b and 128b/130b reduce it, using scrambling to make long runs statistically rare.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**AC coupling is a high-pass: droop = run length/τ.**" Keep the line DC-balanced and τ ≫ the longest run.

* **5. Circuit Diagram:** ![KiCad schematic for Question 57](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_57.svg)
KiCad source: `schematics/kicad/q1_57.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: baseline wander through a 100 nF vs 1 µF AC-coupling capacitor](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_57.png)

**Key points (from the simulation):**

- Balanced 1010 pattern (first 1 µs): received at exactly ±0.40 V with either capacitor.
- After 2 µs of ones: **0.33 V** with 100 nF (τ = 10 µs), **0.392 V** with 1 µF (τ = 100 µs).
- Pattern after the run (100 nF): **−0.47 … +0.33 V**, so the eye is shifted off 0 V; with 1 µF the shift is about 8 mV.

## Question 58: Design a two-stage RC band-pass filter: a 100 Hz high-pass followed by a 10 kHz low-pass, driven from a 100 Ω source. How do you choose the impedances, and what load can it drive?

* **Source & Skill Tag:** [1] §1.7.1D Driving and loading RC filters (Exercise 1.24), §1.7.8–1.7.9, §1.7.13 caution on multistage filters | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Each stage must not load the one before it. A simple, reliable rule: the impedance of each stage should be at least **10×** that of the stage driving it, and at its worst case (at the edges of its band) an RC filter looks like **R**. So use a **1 kΩ** high-pass resistor (10 × the 100 Ω source) with `C₁ = 1/(2π × 100 Hz × 1 kΩ) = 1.59 µF`. Then use a **10 kΩ** low-pass resistor with `C₂ = 1/(2π × 10 kHz × 10 kΩ) = 1.59 nF`. The output impedance is then about **10 kΩ** at worst, so load it with **≥ 100 kΩ**. Simulated: −0.9 dB mid-band, −3.5 dB at 100 Hz, −3.9 dB at 10 kHz. Get the scaling wrong and you lose signal: a 100 Ω first stage halves the signal (**−6.1 dB**), and a 10 kΩ load costs **−6.9 dB**.

* **2. Step-by-Step Calculation:**
1. Stage 1 (high-pass): R₁ = 1 kΩ ≫ 100 Ω; `C₁ = 1/(2π·100·1000) = 1.59 µF`.
2. Stage 2 (low-pass): R₂ = 10 kΩ ≫ R₁; `C₂ = 1/(2π·10 kHz·10 kΩ) = 1.59 nF`.
3. Mid-band loss: the source sees `R₁ ∥ R₂ = 909 Ω` → `909/(100 + 909) = 0.90` = −0.9 dB (simulated −0.91 dB).
4. Corners: each sits slightly beyond −3 dB because of that loss and the 100× separation (simulated −3.45 dB at 100 Hz, −3.88 dB at 10 kHz).
5. Worst-case output impedance ≈ R₂ = 10 kΩ → minimum load 100 kΩ (10×).
6. Mistake 1: R₁ = 100 Ω (= source) → mid-band `≈ 100/(100 + 100)` → −6.1 dB.
7. Mistake 2: a 10 kΩ load on the 10 kΩ output → another divider of about ½ → −6.9 dB.

* **3. Tricky Points Top Companies Ask:**
- **"Impedance ladder" ×10 per stage** keeps interaction to about 10 %. With identical cascaded sections (same R and C), the second loads the first: two identical 1 kHz sections give −9.5 dB at 1 kHz instead of −6 dB.
- **The impedances can't grow forever:** at 100 kΩ–1 MΩ, noise, leakage and stray capacitance (a 10 pF probe!) start to dominate. If you need many stages, buffer them with op-amps.
- **Measuring changes the filter:** a 10× probe (10 MΩ ∥ 10–15 pF) is fine at 10 kHz, but a 1× probe (1 MΩ ∥ ~100 pF) adds about 6 % to C₂ = 1.59 nF and pulls the upper corner down.
- **Choose standard values:** 1.5 µF / 1.6 µF and 1.5 nF / 1.6 nF (E12/E24) shift the corners by a few percent, well within the tolerance of ceramic capacitors.
- **Interviewers ask for the output impedance:** in mid-band it's about `R₂ + (R₁ ∥ source) ≈ 10.1 kΩ`, and near the upper corner C₂ lowers it. "Worst case ≈ R₂" is the safe design answer.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Each stage ×10 the impedance of the one before; load the last one with ×10 its R.**" An RC filter's worst-case impedance is just its R.

* **5. Circuit Diagram:** ![KiCad schematic for Question 58](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_58.svg)
KiCad source: `schematics/kicad/q1_58.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: band-pass response for the scaled design, a too-low first stage, and a loaded output](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_58.png)

**Key points (from the simulation):**

- Scaled design (1 kΩ then 10 kΩ): **−0.9 dB** mid-band, about −3.5 dB at 100 Hz and 10 kHz.
- First stage at 100 Ω (same as the source): **−6.1 dB** mid-band, and the upper corner moves down.
- Scaled design driving a 10 kΩ load: **−6.9 dB** mid-band.

## Question 59: You probe a 1 kHz square wave with a 10× probe and the tops are rounded (or have spikes). What is wrong, and how does a probe's compensation capacitor fix it?

* **Source & Skill Tag:** [1] §1.7.7 Voltage dividers generalized (a divider made of impedances) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
A 10× probe is a **voltage divider made of impedances**: 9 MΩ in parallel with an adjustable capacitor C_p in the tip, feeding the scope's 1 MΩ in parallel with its input and cable capacitance (about 120 pF here). At DC the resistors divide by 10. At high frequency the capacitors divide, by `C_p/(C_p + 120 pF)`. The probe is **compensated** when both ratios are equal, i.e. `9 MΩ·C_p = 1 MΩ·120 pF` → **C_p = 13.3 pF**. Then the ratio is 1/10 at every frequency and the square wave is flat (1.00 V). With too little C_p (10 pF) the edge first jumps to **0.78 V** and creeps up (under-compensated, rounded corners). With too much (17 pF) it **overshoots to 1.24 V** and decays (over-compensated, spikes). Fix: connect the probe to the scope's 1 kHz calibration output and trim C_p until the tops are flat.

* **2. Step-by-Step Calculation:**
1. DC ratio: `1 MΩ/(9 MΩ + 1 MΩ) = 1/10`.
2. HF ratio: `C_p/(C_p + C_in)`; for 1/10 → `C_p = C_in/9 = 120/9 = 13.3 pF`.
3. 10 pF: initial step `10/(10 + 120) = 0.077` → ×10 = **0.77 V** (simulated 0.776 V).
4. 17 pF: `17/137 = 0.124` → **1.24 V** (simulated 1.233 V).
5. The step then settles to the resistive ratio with `τ = (9 MΩ ∥ 1 MΩ)·(C_p + C_in) = 0.9 MΩ × 130 pF ≈ 117 µs`, visible on a 1 kHz square wave.
6. Probe loading: at 10 MHz the compensated probe presents about `C_p·C_in/(C_p + C_in) ≈ 12 pF` (≈ 1.3 kΩ reactance) to the circuit, not 10 MΩ.

* **3. Tricky Points Top Companies Ask:**
- **Compensate on every channel, every time** you move a probe to a different scope or channel: input capacitances differ.
- **A mis-compensated probe lies about amplitude at every frequency between ~1 kHz and the probe bandwidth:** rise-time, overshoot and ripple measurements are all affected.
- **1× probes are not dividers:** they load the circuit with 1 MΩ ∥ ~100 pF and have only ~10 MHz bandwidth. Use 10× for anything fast.
- **The same compensation idea is used in precision dividers** (e.g. high-voltage measurement, ADC input dividers): add capacitors so that `R₁C₁ = R₂C₂`, otherwise the divider ratio changes with frequency.
- **Ground lead inductance is a separate problem:** a 15 cm ground clip with the probe's capacitance rings at ~100–300 MHz. Use the short ground spring for fast edges.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Flat when R₁C₁ = R₂C₂.**" Rounded tops = add C_p; spikes = reduce C_p.

* **5. Circuit Diagram:** ![KiCad schematic for Question 59](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_59.svg)
KiCad source: `schematics/kicad/q1_59.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 1 kHz square wave through an under-, correctly and over-compensated 10x probe](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_59.png)

**Key points (from the simulation):**

- C_p = 13.3 pF: a perfectly flat **1.00 V** square wave (the divider is 1/10 at every frequency).
- C_p = 10 pF: the edge jumps to **0.78 V**, then creeps up to 1.00 V with τ ≈ 0.12 ms.
- C_p = 17 pF: overshoots to **1.24 V**, then decays to 1.00 V.

## Question 60: A noisy 5 V buck rail (30 mV p-p ripple at 500 kHz) must feed a 10 mA analog circuit. How much does a 10 Ω + 22 µF RC filter help, and what limits it?

* **Source & Skill Tag:** [1] §1.7.9 RC lowpass filters and §1.7.13 dB per octave | Power Electronics & BMS
* **1. Direct Answer:**
The RC low-pass has its corner at `f₃dB = 1/(2π × 10 Ω × 22 µF) = 723 Hz`. The ripple is at 500 kHz, about **690× above** the corner, so an ideal filter would attenuate it by about `20 log(723/500k) ≈ −57 dB`, taking 30 mV down to about 40 µV. Two things limit it. The capacitor's **ESR** sets a floor of `ESR/R`: with a ceramic (5 mΩ) that's −66 dB, not a problem (simulated **36 µV p-p, −58 dB**). With an electrolytic (0.5 Ω) it's only −26 dB (simulated **1.43 mV**). The resistor also costs **DC voltage**: `10 mA × 10 Ω = 0.1 V`, so the rail is 4.90 V. Pick R from the drop you can afford, then C from the attenuation you need.

* **2. Step-by-Step Calculation:**
1. `f₃dB = 1/(2π·10·22 µF) = 723 Hz`.
2. Attenuation at 500 kHz (one pole): `|H| ≈ f₃dB/f = 1.45 × 10⁻³` → −56.8 dB.
3. With ESR: `|H| ≈ |ESR + 1/(jωC)| / R`. At 500 kHz, `X_C = 14.5 mΩ`. Ceramic: `√(5² + 14.5²) mΩ / 10 Ω = 1.5 × 10⁻³` (−56 dB). Electrolytic: `0.5/10 = 0.05` (−26 dB).
4. Output ripple: ceramic ≈ 30 mV × 0.0012–0.0015 ≈ **36 µV p-p** (simulated); electrolytic ≈ **1.4 mV p-p**.
5. DC: `V_out = 5 − 0.01 × 10 = 4.90 V`; resistor power `0.01² × 10 = 1 mW`.
6. Start-up: τ = 220 µs; the capacitor charges smoothly with no inrush problem.

* **3. Tricky Points Top Companies Ask:**
- **Load current variations become supply variations:** a 10 Ω resistor with a load step of 5 mA moves the rail by 50 mV at low frequency. RC filters suit steady, small loads (op-amps, references, ADC analog supplies). For larger or varying loads use a ferrite bead + capacitor (with damping, T1.7 Q34) or an LDO.
- **ESL limits it at higher frequencies:** above about 10 MHz even a ceramic behaves inductively (T1.10 Q47); switching-edge spikes need a small local capacitor and good layout.
- **Ground matters as much as the filter:** if the ripple current returns through a shared ground, it reappears on the analog ground. Return the buck's switching currents to its own input capacitor, not through the analog area.
- **Two-pole option:** two RC sections (with impedance scaling) give −40 dB/decade; an LC filter gives −40 dB/decade with almost no DC drop but needs damping.
- **Specify ripple in dB at the switching frequency:** the analog circuit's PSRR also falls with frequency, so the filter has to cover where PSRR is weak.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**RC supply filter: attenuation ≈ f₃dB/f_ripple, floored at ESR/R; DC cost = I·R.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 60](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_60.svg)
KiCad source: `schematics/kicad/q1_60.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 500 kHz buck ripple before and after a 10 Ω + 22 µF RC filter with ceramic and electrolytic capacitors](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_60.png)

**Key points (from the simulation):**

- Buck output ripple: **30 mV p-p** triangle at 500 kHz.
- After the filter with a ceramic (ESR 5 mΩ): **36 µV p-p = −58 dB**, a rounded wave.
- After the filter with an electrolytic (ESR 0.5 Ω): **1.43 mV p-p = −26 dB**, the ESR floor.
- DC output **4.900 V**: the 0.1 V drop across 10 Ω at 10 mA.

## Topic reference — T1.12: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.7.1C–D | Blocking capacitor; driving and loading RC filters | 43–44 | Q1.57, Q1.58 |
| §1.7.7 | Voltage dividers generalized | 48 | Q1.59 |
| §1.7.8 | RC highpass filters | 48–50 | Q1.57, Q1.58 |
| §1.7.9 | RC lowpass filters | 50–51 | Q1.56, Q1.58, Q1.60 |
| §1.7.10 | RC differentiators and integrators in the frequency domain | 51 | background |
| §1.7.11 | Inductors versus capacitors | 51 | background |
| §1.7.12 | Phasor diagrams | 51–52 | Q1.56 |
| §1.7.13 | "Poles" and decibels per octave | 52 | Q1.56, Q1.58, Q1.60 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T1.13 Resonant Circuits, LC Filters, Decoupling and Other Capacitor Uses

## Question 61: A resistor feeds a parallel LC "tank" (10 µH ∥ 2.53 nF). What is its resonant frequency, what does Q mean, and how does the tank behave in frequency and in time?

* **Source & Skill Tag:** [1] §1.7.14 Resonant circuits (parallel LC, Figures 1.106–1.107, 1.110) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
At `f₀ = 1/(2π√(LC)) = 1 MHz` the inductor's and capacitor's currents are equal and opposite, so the ideal parallel LC has **infinite impedance**. With a series resistor R, the circuit is a divider that passes **f₀** and attenuates everything else: a band-pass. Its sharpness is the **quality factor** `Q = R/X₀`, where `X₀ = 2πf₀L = 62.8 Ω`. With R = 314 Ω, Q = 5 and the −3 dB bandwidth is `f₀/Q = 200 kHz`; with R = 1.26 kΩ, Q = 20 and the bandwidth is **50 kHz**. In the time domain, a step makes the tank **ring** at f₀; the ringing decays to 1/e in `Q/π` cycles (6.4 cycles for Q = 20). The simulation confirms the peak of 1.000 at 1 MHz, about 0.70 at ±25 kHz for Q = 20, and the decay envelope.

* **2. Step-by-Step Calculation:**
1. `f₀ = 1/(2π√(10 µH × 2.533 nF)) = 1.000 MHz`; `X₀ = 2π × 1 MHz × 10 µH = 62.8 Ω`.
2. Q = 20 → R = 20 × 62.8 = 1257 Ω; Q = 5 → R = 314 Ω.
3. Bandwidth (−3 dB): `BW = f₀/Q` = 50 kHz and 200 kHz.
4. Check: at 0.975 and 1.025 MHz the Q = 20 response is 0.70 and 0.71 (simulated) ≈ 1/√2 ✓.
5. Ringing: the first swing after a 1 V step is about `1/Q` (0.05 V for Q = 20); the envelope decays as `e^(−πf₀t/Q)`, i.e. to 37 % after `Q/π = 6.4` cycles (simulated 0.044 → 0.019 V).
6. Energy view: Q = 2π × (energy stored)/(energy lost per cycle).

* **3. Tricky Points Top Companies Ask:**
- **Q for parallel vs series circuits:** parallel tank fed by R: `Q = R/X₀` (bigger R → sharper). Series RLC: `Q = X₀/R` (smaller R → sharper). Mixing these up is a classic mistake.
- **Real tanks have finite Q from the components:** inductor winding resistance and core loss, capacitor ESR. A 10 µH inductor with 0.1 Ω ESR has `Q_L = 628`, but small SMD inductors at RF are often only 30–60.
- **Ringing in "non-resonant" circuits:** every trace inductance plus every capacitor is an LC tank. Ringing on a clock line, on a switch node or across a scope ground lead is this same physics, and adding a resistor (lower Q) is the cure.
- **Q-spoiling resistors** are added on purpose, e.g. snubbers across transformer windings or damping resistors on LC supply filters (T1.7 Q34).
- **The tank is a low impedance away from f₀:** at 50 Hz it shorts the mains hum picked up by an antenna, which is why the crystal radio only "hears" the selected station (§1.8).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**f₀ = 1/(2π√(LC)); bandwidth = f₀/Q; ringing dies in about Q/π cycles.**" Parallel tank: Q = R/X₀.

* **5. Circuit Diagram:** ![KiCad schematic for Question 61](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_61.svg)
KiCad source: `schematics/kicad/q1_61.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: band-pass response of a 1 MHz LC tank for Q = 5 and Q = 20, and its ringing after a step](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_61.png)

**Key points (from the simulation):**

- At 1 MHz the tank is an open circuit: V_out = V_in (**1.000**) for both resistor values.
- Q = 5: −3 dB about ±100 kHz (BW 200 kHz). Q = 20: −3 dB at **±25 kHz** (BW 50 kHz).
- Step response: ringing at 1 MHz; for Q = 20 the envelope falls to 1/e in **6.4 cycles** (Q/π).

## Question 62: A sensor line driven from 50 Ω picks up a 1 MHz spur from a nearby switching converter. How does a series LC "trap" remove it, and what limits how deep the notch is?

* **Source & Skill Tag:** [1] §1.7.14 Resonant circuits (series LC trap, Figures 1.108–1.110, Exercise 1.35) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
A series L and C across the line has an impedance of `jωL + 1/(jωC)`. At `f₀ = 1/(2π√(LC))` the two cancel, so the trap is a **short to ground** for that one frequency, and only the inductor's and capacitor's losses (ESR) remain. With 100 µH and 253 pF tuned to 1 MHz, the line's 50 Ω source and the trap form a divider whose depth is `ESR/(50 + ESR)`: **−34 dB with 1 Ω of ESR**, **−54 dB with 0.1 Ω** (simulated). Away from f₀ the trap's reactance is large and the signal passes. The notch width is set by `R_s/(2πL) ≈ 80 kHz`, so the trap must be tuned accurately and kept stable. It only helps if the spur sits at a fixed frequency.

* **2. Step-by-Step Calculation:**
1. `C = 1/((2π × 1 MHz)² × 100 µH) = 253 pF`.
2. At f₀: `Z_trap = ESR` → `V_out/V_in = ESR/(R_s + ESR) = 1/51 = −34.2 dB` (ESR 1 Ω; simulated −34.1 dB); 0.1/50.1 → −54 dB (simulated −53.7 dB).
3. Away from f₀: `|X| = |ωL − 1/ωC|`; at 0.95 MHz, X = 597 − 662 = −65 Ω, comparable to 50 Ω → only −2.1 dB (simulated).
4. −3 dB points where `|X| ≈ R_s`: `Δf ≈ R_s/(2πL) = 50/(2π × 100 µH) = 80 kHz` total width.
5. Q of the trap in-circuit: `X₀/(R_s + ESR) = 628/51 ≈ 12`.

* **3. Tricky Points Top Companies Ask:**
- **Component tolerance moves the notch:** ±5 % in C shifts f₀ by ±2.5 % = ±25 kHz, a third of the notch width. Use C0G capacitors and tight-tolerance inductors, or a trimmer.
- **Switching converters drift and spread:** frequency-dithered or load-dependent converters move their spur; a low-pass or common-mode filter is often the more robust fix.
- **Fix the source first:** layout (loop area), shielding and the converter's input filter remove the spur at its origin. A trap on the victim line is the last resort.
- **The same physics causes problems:** a decoupling capacitor's ESL makes it a series trap at its self-resonance (T1.10 Q47), and paralleling different capacitors creates anti-resonance peaks between their traps.
- **Higher L/C ratio gives a narrower notch** for the same source R (`X₀` larger), but needs a bigger, lossier inductor.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Series LC = short at f₀ (only ESR left); notch depth = ESR/(R_s + ESR), width ≈ R_s/(2πL).**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 62](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_62.svg)
KiCad source: `schematics/kicad/q1_62.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: notch response of a 1 MHz series LC trap with 1 Ω and 0.1 Ω inductor ESR](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_62.png)

**Key points (from the simulation):**

- Notch at exactly **1 MHz**: **−34.1 dB** with 1 Ω ESR, **−53.7 dB** with 0.1 Ω ESR.
- Narrow: only **−2.1 dB** at 0.95 MHz and −12 dB at ±1 %. The signal band is untouched.
- Outside about 0.8–1.2 MHz the trap has no effect (< 0.2 dB).

## Question 63: Why would you use an LC filter instead of an RC filter as the anti-alias filter in front of an ADC with a 1 MHz cutoff?

* **Source & Skill Tag:** [1] §1.7.15 LC filters (Figures 1.111–1.112: LC vs RC with the same 1 MHz cutoff) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A single RC rolls off only **−20 dB/decade**, starting gently well below its cutoff. With a 1 MHz cutoff it is already −1 dB at 500 kHz and still only −10 dB at 3 MHz, so it both eats into the passband and lets aliases through. A 3rd-order **LC Butterworth** (3.18 nF – 15.9 µH – 3.18 nF between 50 Ω terminations) is **flat** to about 0.7 MHz (−0.06 dB at 500 kHz), −3 dB at 1 MHz, then falls at **−60 dB/decade**: −29 dB at 3 MHz and **−60 dB at 10 MHz** against −20 dB for the RC (all simulated). Cascading RC sections can't match this: they load each other and give a soft, sagging corner. The price: the LC filter **overshoots 8 %** on a step and rings, and it needs inductors and proper terminations.

* **2. Step-by-Step Calculation:**
1. RC: `f_c = 1/(2π × 1 kΩ × 160 pF) = 0.99 MHz`; `|H| = 1/√(1 + (f/f_c)²)`.
2. Butterworth, 3rd order, R = 50 Ω, f_c = 1 MHz: normalized values 1, 2, 1 → `C = 1/(2πf_cR) = 3.18 nF`, `L = 2R/(2πf_c) = 15.9 µH`.
3. Butterworth magnitude: `|H| = 1/√(1 + (f/f_c)⁶)` (relative to the −6 dB passband loss of the 50 Ω divider).
4. At 3 MHz: RC `1/√10 = −10.0 dB`; LC `1/√730 = −28.6 dB` (both simulated).
5. At 10 MHz: RC −20.0 dB; LC −60.0 dB.
6. Step response: RC rise time `2.2RC = 352 ns`, no overshoot; LC Butterworth about 8 % overshoot (simulated 8.1 %).

* **3. Tricky Points Top Companies Ask:**
- **LC filters must be terminated as designed:** the 50 Ω source and load are part of the filter. Driving it from 0 Ω or into a high-impedance ADC input causes passband peaking of several dB.
- **Choose the response type by the application:** Butterworth (flattest passband), Chebyshev (steeper, with ripple), Bessel (best step response, gentlest roll-off). Pulse and time-domain systems prefer Bessel.
- **Inductor self-resonance limits stopband depth:** a real 15.9 µH inductor resonates at perhaps 20–50 MHz, above which it looks like a capacitor and the attenuation stops improving.
- **The ADC's sampling sets the requirement:** frequencies near `f_s − f_signal` alias into the band. Attenuation needed = dynamic range (e.g. a 12-bit ADC wants about 72 dB at the first alias).
- **Active filters** (op-amp, Chapter 6) give similar sharpness without inductors at audio and low-MHz frequencies.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Each reactive element adds −20 dB/decade: RC = 1 pole, 3rd-order LC = 3 poles = −60 dB/decade.**" Sharp in frequency means ringing in time.

* **5. Circuit Diagram:** ![KiCad schematic for Question 63](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_63.svg)
KiCad source: `schematics/kicad/q1_63.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: RC vs 3rd-order LC Butterworth lowpass at 1 MHz, magnitude and step response](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_63.png)

**Key points (from the simulation):**

- Passband: at 0.5 MHz the RC is already **−1.0 dB**, the LC only **−0.06 dB**. Both are −3 dB at 1 MHz.
- Stopband: at 3 MHz **LC −29 dB vs RC −10 dB**; at 10 MHz **−60 dB vs −20 dB**.
- Step: the LC filter overshoots **8 %** and rings; the RC rises smoothly.

## Question 64: A 24 V bus feeds a 12 W DC-DC converter (under-voltage lockout 18 V) through an OR-ing diode. How big must the storage capacitor be to ride through a 10 ms supply dropout?

* **Source & Skill Tag:** [1] §1.7.16B Other capacitor applications: power-supply filtering, storage capacitors | Power Electronics & BMS
* **1. Direct Answer:**
During the dropout the diode blocks and only the capacitor's stored energy, `½CV²`, keeps the converter running. A DC-DC converter is a **constant-power** load: as the bus voltage falls, it draws *more* current, so the voltage falls faster towards the end. Usable energy is between the starting voltage (24 − 0.7 = 23.3 V) and the lockout (18 V): `t = C(V₁² − V₂²)/(2P)`. With 470 µF that's **4.2 ms**; with 1000 µF, **8.9 ms** (simulated), still short of 10 ms. You need about **1100 µF** (use 1200–1500 µF to allow for −20 % capacitor tolerance and ageing). Estimating with a resistive-load formula would overestimate the hold-up time by about 30 % (5.5 ms instead of 4.2 ms for 470 µF).

* **2. Step-by-Step Calculation:**
1. Start: `V₁ = 24 − 0.7 = 23.3 V`; stop: `V₂ = 18 V`; `P = 12 W`.
2. Usable energy: `½C(V₁² − V₂²) = ½C(542.9 − 324) = 109.4·C` joules.
3. Hold-up: `t = 109.4·C/12`: 470 µF → 4.29 ms (simulated 4.16 ms); 1000 µF → 9.12 ms (simulated 8.94 ms). The small difference is the 50 mΩ ESR drop as the current rises.
4. Required C for 10 ms: `C = 2Pt/(V₁² − V₂²) = 2 × 12 × 0.01/218.9 = 1.10 mF`.
5. Margin: electrolytics are typically −20 % tolerance and lose capacitance with age and cold → choose 1500 µF.
6. Current at the end: `I = P/V = 12/18 = 0.67 A` (vs 0.52 A at the start). Check the capacitor's ripple and surge rating and the OR-ing diode's reverse leakage.

* **3. Tricky Points Top Companies Ask:**
- **Constant power vs constant current vs resistor:** for the same capacitor, a resistive load gives the longest hold-up (its current falls with voltage), constant power the shortest. Always use the constant-power formula for switching converters.
- **Store energy at a higher voltage:** energy goes as V², so hold-up capacitors are often placed on a high-voltage bus (e.g. 48 V or the PFC's 400 V) rather than on the 3.3 V output.
- **Inrush:** a big storage capacitor draws a large charging current at power-on; add soft-start, an NTC or an active inrush limiter, and size the OR-ing diode or MOSFET for it.
- **The OR-ing diode also prevents the capacitor from back-feeding** the failed supply or other loads; an ideal-diode MOSFET controller cuts the 0.7 V loss.
- **Bypassing (§1.7.16A) is a different job:** small ceramics near the IC supply high-frequency current; big electrolytics store energy. Both are needed.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Hold-up time t = C(V₁² − V₂²)/(2P).**" Constant-power loads drain faster at the end; add 30–50 % margin.

* **5. Circuit Diagram:** ![KiCad schematic for Question 64](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_64.svg)
KiCad source: `schematics/kicad/q1_64.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: bus voltage decay with 470 µF and 1000 µF storage capacitors and a 12 W constant-power load](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_64.png)

**Key points (from the simulation):**

- Bus starts at **23.3 V** (24 V minus the OR-ing diode).
- Time to reach the 18 V lockout: **4.2 ms** with 470 µF, **8.9 ms** with 1000 µF, both short of the 10 ms target.
- The curves bend downwards: constant power means the current rises as the voltage falls.

## Question 65: You're debugging a 1 MHz tuned circuit. With a 10× probe the peak is at 0.994 MHz; with a 1× probe on a 1 m cable it moves to 0.949 MHz and the amplitude at 1 MHz almost disappears. Why?

* **Source & Skill Tag:** [1] §1.7.17 Thévenin's theorem generalized; §1.7.14 Resonant circuits; §1.8 cable capacitance detuning an LC circuit | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Generalized Thévenin: the probe and cable are just another **complex impedance** in parallel with the circuit. A 10× probe adds about 10 MΩ ∥ 12 pF; a 1× probe plus 1 m of coax adds about 1 MΩ ∥ 110 pF. In a resonant circuit the added capacitance adds directly to the tank's C, so `f₀ = 1/(2π√(L(C + C_probe)))` falls: 1.000 → **0.994 MHz** (10×) → **0.949 MHz** (1×). Because this tank has a high Q (≈ 126, bandwidth 8 kHz), even the 6 kHz shift of the 10× probe halves the reading at 1 MHz (0.96 → 0.54). The 1× probe moves the peak 51 kHz away, so at 1 MHz you read **0.07 instead of 0.96**, a completely false picture. Fixes: use a 10× or active FET probe (< 1 pF), probe at a low-impedance point, or use a small coupling capacitor or a "sniffer" loop.

* **2. Step-by-Step Calculation:**
1. Tank: `f₀ = 1/(2π√(25.33 µH × 1 nF)) = 1.000 MHz`; `X₀ = 159 Ω`; `Q = 20 kΩ/159 Ω ≈ 126`; `BW = f₀/Q ≈ 8 kHz`.
2. 10× probe: `f₀' = f₀/√(1 + 12/1000) = 0.994 MHz` (6 kHz lower, almost one bandwidth).
3. 1× probe + cable: `f₀' = f₀/√(1 + 110/1000) = 0.949 MHz` (51 kHz lower, about 6 bandwidths).
4. Reading at the true 1 MHz (simulated): no probe 0.96, 10× probe 0.54, 1× probe 0.07.
5. Resistive loading: 1 MΩ in parallel with the 20 kΩ source lowers Q only slightly (2 %); the capacitance is what matters here.

* **3. Tricky Points Top Companies Ask:**
- **"Heisenberg probing":** any measurement of a high-impedance or resonant node changes it. Oscillators that stop or shift frequency when probed, and crystal circuits that won't start with the probe on, are classic bring-up stories.
- **Coax cable is about 100 pF/m (30 pF/ft):** never use a bare BNC cable or a 1× probe on high-impedance or RF nodes.
- **Active FET probes** (≈ 1 pF, 1 MΩ) and low-capacitance passive Z0 probes (500 Ω, < 1 pF, for 50 Ω systems) exist for this reason.
- **Measure crystal oscillator frequency indirectly:** look at a buffered clock output, or use a near-field probe, instead of touching the crystal pins.
- **Thévenin generalized:** any linear two-terminal network = complex source in series with complex impedance; find it from the open-circuit voltage and short-circuit current (or a known load), now with phases.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Your probe is part of the circuit: Δf/f ≈ −½·C_probe/C.**" High Q makes small shifts matter.

* **5. Circuit Diagram:** ![KiCad schematic for Question 65](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_65.svg)
KiCad source: `schematics/kicad/q1_65.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: tank response with no probe, a 10x probe and a 1x probe plus cable](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_65.png)

**Key points (from the simulation):**

- No probe: peak at **1.000 MHz** (0.96 of V_in).
- 10× probe (12 pF): peak at **0.994 MHz**; at 1 MHz the reading drops to 0.54.
- 1× probe + cable (110 pF): peak at **0.949 MHz**; at 1 MHz it reads **0.07 instead of 0.96**.

## Topic reference — T1.13: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.7.14 | Resonant circuits (parallel tank, series trap, Q) | 52–54 | Q1.61, Q1.62, Q1.65 |
| §1.7.15 | LC filters | 54 | Q1.63 |
| §1.7.16 | Other capacitor applications (bypassing, storage, timing) | 54–55 | Q1.64 |
| §1.7.17 | Thévenin's theorem generalized | 55 | Q1.65 |
| §1.8 | Putting it all together: an AM radio (cable detuning) | 55–56 | Q1.65 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T1.14 Passive Components: Switches, Relays, Connectors, Indicators and Potentiometers

## Question 66: A pushbutton with a 10 kΩ pull-up into an MCU counts several presses for one push. Why, and how does an RC filter plus a Schmitt trigger fix it?

* **Source & Skill Tag:** [1] §1.9.1 Electromechanical devices: switches (pushbuttons, contact bounce) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Mechanical contacts don't close cleanly: the moving contact **bounces**, making and breaking several times over roughly 0.1–5 ms. With a plain pull-up, each bounce is a full logic edge. In the simulation one press and release gives **12 edges**, and an interrupt-driven input counts them all. The hardware fix: an **RC filter** (10 kΩ + 100 nF) turns the bounce into a slow, mostly monotonic slope, and a **Schmitt-trigger** input with hysteresis (V_T+ ≈ 2.0 V, V_T− ≈ 1.0 V) turns that slope into **one clean edge** for the press and one for the release. The cost is delay: the output fell 2 ms after the first contact and rose 2.1 ms after release. The common software alternative is to sample the pin every few ms and accept a change only after it has been stable for about 10–20 ms.

* **2. Step-by-Step Calculation:**
1. Press: C discharges through R2 only (the switch shorts the pull-up node): `τ = 10 kΩ × 100 nF = 1 ms`.
2. Release: C charges through R1 + R2: `τ = 20 kΩ × 100 nF = 2 ms`.
3. Short bounce gaps (50–350 µs, open) recharge C only slightly: `ΔV ≈ 3.3 V × (t/τ)`, e.g. 0.35 ms/2 ms → about 0.6 V, not enough to climb back over V_T+ once the voltage is low.
4. The Schmitt output falls when V_C < V_T− = 1.0 V: about 1 ms after the bounce settles (simulated output edge at 6.98 ms for a press starting at 5.00 ms).
5. Release: crosses V_T+ = 2.0 V after about `2 ms × ln(3.3/(3.3 − 2.0)) ≈ 1.9 ms` (simulated 32.13 ms for a release starting at 30.0 ms).
6. Rule: choose τ several times longer than the longest bounce, and still shorter than the fastest press you need to detect.

* **3. Tricky Points Top Companies Ask:**
- **Without a Schmitt trigger the RC alone isn't enough:** a slow edge through a normal CMOS input sits near threshold, so noise makes the input toggle many times, and the input stage draws shoot-through current.
- **Don't put the capacitor directly across the switch with no resistor:** the contacts dump the capacitor's charge in a big current spike, which erodes contacts and radiates EMI. R2 limits it.
- **Bounce gets worse with age, dirt and low "wetting" current:** some contacts need a minimum current (a few mA) to stay clean; very weak pull-ups (100 kΩ +) can make them unreliable.
- **ESD and long cables:** a front-panel button on a cable needs a series resistor and a TVS or clamp at the MCU pin (T1.9 Q42).
- **Encoders bounce too:** rotary encoders need debouncing or a state-machine decoder that ignores invalid transitions.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Every mechanical contact bounces: RC (τ ≈ 1–10 ms) + Schmitt, or sample-and-wait 10–20 ms in software.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 66](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_66.svg)
KiCad source: `schematics/kicad/q1_66.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: pushbutton contact bounce at the raw node, and the RC-filtered node with the Schmitt-trigger output](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_66.png)

**Key points (from the simulation):**

- Raw pull-up node: four closures within 1.2 ms on the press, and more on the release: **12 logic edges**.
- RC-filtered node: a slow ramp with small steps; the Schmitt output gives exactly **2 edges**.
- Delay: output falls at **6.98 ms** (press started at 5.00 ms) and rises at **32.13 ms** (release started at 30.0 ms).

## Question 67: You drive an indicator LED from a 3.3 V GPIO through 82 Ω. The red one is bright; the blue one is dim and varies from board to board. Why?

* **Source & Skill Tag:** [1] §1.9.4 Indicators (LEDs: forward drop 1.5–2 V red, ~3–3.6 V blue) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
An LED behaves like a diode with a large forward drop: about **1.8 V** for red and **2.9–3.2 V** for blue (it varies with part, colour bin and temperature). The current is set by whatever voltage is left across the resistor: `I = (V_GPIO − V_f)/(R + R_out)`. For red there's 1.5 V left, giving **13.4 mA**, and that changes only about ±20 % over a 3.0–3.6 V supply. For blue only 0.4 V is left, giving **3.4 mA**, and a few hundred millivolts of supply or V_f spread changes it by about **7×** (0.85 to 6 mA). A high-V_f blue part gets just 1.7 mA, or nothing at all at 3.0 V. Fix: run blue and white LEDs from a higher rail (5 V) with a proper resistor, or use a transistor or constant-current driver.

* **2. Step-by-Step Calculation:**
1. Red: `(3.3 − 1.8)/(82 + 20 + 10) ≈ 13.4 mA` (the 10 Ω is the LED's own dynamic resistance; simulated 13.39 mA).
2. Red at 3.0 V and 3.6 V: 10.7 and 16.1 mA, a ±20 % change.
3. Blue (V_f 2.9 V): `(3.3 − 2.9)/(82 + 20 + 15) = 3.4 mA`; at 3.0 V: 0.85 mA; at 3.6 V: 6.0 mA.
4. Blue with V_f 3.1 V: 1.7 mA at 3.3 V, zero at 3.0 V.
5. Better blue design from 5 V, aiming for 5 mA: `R = (5 − 3.0)/5 mA = 400 Ω` → now ±0.2 V of V_f changes the current by only ±10 %.
6. GPIO limit: most MCU pins are specified for about 4–20 mA; check the total current per port too.

* **3. Tricky Points Top Companies Ask:**
- **Headroom is everything:** current accuracy depends on how much voltage is across the resistor. Keep `V_supply − V_f` at least about 1 V.
- **Modern LEDs are very bright at 1–2 mA:** indicator LEDs rarely need 20 mA. Lower current saves power and avoids hot GPIO pins.
- **Brightness matching across colours** needs different currents (luminous efficiency differs a lot); match them by eye or from datasheet mcd per mA.
- **PWM dimming:** drive at a fixed current and vary the duty cycle; brightness then stays linear and colour stays stable.
- **Reverse voltage:** LEDs tolerate only about 5 V reverse. Driving one directly from AC or a bipolar signal needs a protection diode.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**LED current = (V_supply − V_f)/R: keep at least 1 V across R.**" Red ≈ 1.8 V, green ≈ 2.1–3 V, blue/white ≈ 3 V.

* **5. Circuit Diagram:** ![KiCad schematic for Question 67](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_67.svg)
KiCad source: `schematics/kicad/q1_67.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: LED current vs GPIO supply voltage for red and blue LEDs through 82 Ω](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_67.png)

**Key points (from the simulation):**

- Red: **13.4 mA** at 3.3 V, 10.7–16.1 mA over 3.0–3.6 V.
- Blue (V_f 2.9 V): only **3.4 mA**, and 0.85–6.0 mA over the same supply range (×7).
- Blue at the high end of its V_f spread (3.1 V): **1.7 mA**, dark at 3.0 V.

## Question 68: Eight data lines switch at the same time through a board-to-board connector that has only one ground pin. A ninth line that should stay low shows a 1.7 V glitch. Explain, and fix it.

* **Source & Skill Tag:** [1] §1.9.3 Connectors (multipin connectors, signal and ground pins) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
Every signal current must return to its source, and here all eight return currents share **one ground pin** with about **10 nH** of inductance. When the lines switch in 1 ns, the load-charging currents change fast, and the ground pin develops `V = L·di/dt`. The driver's local ground jumps by about **2 V**, so every line driven from that ground, including the quiet "low" line, shifts with it at the receiver. The simulation shows a **−1.66 V** glitch on the quiet line (and ringing on the switching lines up to about 4.9 V). With **4 ground pins** (2.5 nH) the glitch drops to **0.79 V**. Fixes: more ground pins, interleaved signal–ground–signal pin assignments, short pins, slower edges or series resistors, and differential signalling for fast buses.

* **2. Step-by-Step Calculation:**
1. Charging current per line: `C·dV/dt = 10 pF × 3.3 V/1 ns = 33 mA`; eight lines: about **264 mA** in about 1 ns.
2. `V = L·di/dt ≈ 10 nH × 0.264 A/1 ns ≈ 2.6 V` (simulated driver-ground bounce 2.0 V, softened by the 33 Ω series resistors).
3. Quiet line: the driver holds it at its *local* ground, so the receiver sees that ground's movement: **−1.66 V**, then ringing.
4. 4 ground pins in parallel: `L ≈ 10/4 = 2.5 nH` → about 4× less: ground 0.99 V, quiet line 0.79 V (simulated).
5. LC ringing: 10 nH with the 80 pF of eight loads → `f ≈ 1/(2π√(10 nH × 80 pF)) ≈ 180 MHz`, matching the 6 ns ringing period in the plot (the 33 Ω resistors damp it).

* **3. Tricky Points Top Companies Ask:**
- **Ground pins are signal pins:** the return path is half of every signal. Common rule: at least 1 ground per 2–4 signals, with each fast signal next to a ground pin.
- **Simultaneous switching noise (SSN)** also happens inside IC packages (shared bond wires). Datasheets limit how many outputs may switch at once.
- **Supply pins matter too:** rising edges draw current through VDD pins; their inductance causes "VDD sag", the mirror image of ground bounce.
- **Slowing edges helps directly:** di/dt halves when the rise time doubles. Series termination resistors or lower drive strength reduce bounce if timing allows.
- **Connectors for high-speed buses** (PCIe, USB 3, Ethernet) use differential pairs with dedicated grounds between pairs, and connector datasheets give the pin inductance and crosstalk.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Ground bounce = L·di/dt: 1 nH × 1 A/ns = 1 V.**" More ground pins, slower edges, fewer simultaneous switchers.

* **5. Circuit Diagram:** ![KiCad schematic for Question 68](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_68.svg)
KiCad source: `schematics/kicad/q1_68.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: switching lines and the quiet line through a connector with 1 vs 4 ground pins](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_68.png)

**Key points (from the simulation):**

- Switching lines: with 1 ground pin they ring up to about **4.9 V**; with 4 pins they settle quickly.
- Quiet line (should be 0 V): **−1.66 V** glitch with 1 ground pin, then ringing for more than 10 ns.
- With 4 ground pins the glitch is **0.79 V** and dies out in about 4 ns.

## Question 69: A 10 kΩ linear potentiometer across 10 V feeds a 10 kΩ input. At half rotation you expect 5 V, but read 4 V. Why, and how do you fix it?

* **Source & Skill Tag:** [1] §1.9.5 Variable components (potentiometers; don't use a pot as a precise resistor) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A potentiometer is a voltage divider whose two halves are `x·R` and `(1 − x)·R`. The load is in **parallel with the lower half**, which lowers the output, most of all in the middle and upper part of the travel. At x = 50 %: lower half 5 kΩ ∥ 10 kΩ = 3.33 kΩ against 5 kΩ on top → **4.00 V** instead of 5 V. The worst error is **1.22 V at about 69 %** of rotation (simulated), so the control is no longer linear. With a 100 kΩ load the worst error is only 0.14 V. Fixes: load the wiper with at least 10× the pot value, buffer it with an op-amp follower, or read it with a high-impedance ADC input. Also, never use a trimmer pot in place of a precise or stable fixed resistor.

* **2. Step-by-Step Calculation:**
1. Unloaded: `V = 10 V × x`.
2. Loaded: `V = 10 × (xR ∥ R_L)/((1 − x)R + xR ∥ R_L)`.
3. x = 0.5, R_L = 10 kΩ: `3.33/(5 + 3.33) × 10 = 4.00 V` (simulated 4.00 V); R_L = 100 kΩ → 4.88 V.
4. With R_L = R: `V/V_in = x/(1 + x(1 − x))`; maximum error near x ≈ 0.67–0.7 → 1.22 V (12 % of full scale).
5. Rule: error ≈ `x²(1 − x)·R/R_L × V_in`; R_L = 10R → about 1.5 % maximum.
6. The pot's own end resistance and ±20 % tolerance also matter if you need absolute values, not just ratios.

* **3. Tricky Points Top Companies Ask:**
- **Ratio vs absolute value:** as a divider, a pot is ratiometric and tolerant of its ±20 % resistance spread. As a variable resistor (rheostat) the value is poor, drifts with temperature (hundreds of ppm/°C) and wiper contact.
- **Wiper current and DC:** wipers are not meant to carry much current. Large DC through a carbon pot causes noise ("crackle") and wear.
- **Audio pots use a logarithmic taper;** loading also bends them, which is why audio volume controls are often 10 kΩ log driving a high-impedance input.
- **Digital potentiometers** (resistor string + switches) have similar loading issues, plus wiper resistance of 50–200 Ω and limited voltage range.
- **Trimmers drift with vibration and time:** design circuits that need no adjustment where you can, and use a trimmer with a small range (a fixed resistor plus a small trimmer) when you must.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Load the wiper with ≥ 10× the pot, or buffer it.**" At R_L = R_pot, mid-scale reads 40 %, not 50 %.

* **5. Circuit Diagram:** ![KiCad schematic for Question 69](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_69.svg)
KiCad source: `schematics/kicad/q1_69.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: wiper voltage vs rotation for a 10 kΩ pot unloaded and with 100 kΩ and 10 kΩ loads](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_69.png)

**Key points (from the simulation):**

- Unloaded: a straight line, 5.00 V at mid-scale.
- 100 kΩ load: 4.88 V at mid-scale; worst error **0.14 V** (at 67 % rotation).
- 10 kΩ load: **4.00 V** at mid-scale; worst error **1.22 V** at 69 % rotation.

## Question 70: A relay switches a small mains power supply (bridge + 22 µF) on and off, and its contacts weld after a few thousand cycles. Why would a zero-crossing solid-state relay last longer?

* **Source & Skill Tag:** [1] §1.9.2 Electromechanical devices: relays (solid-state relays, zero-crossing switching of AC) | Power Electronics & BMS
* **1. Direct Answer:**
A capacitor-input supply is a near short circuit when its capacitor is empty. A relay closes at a **random point in the mains cycle**; if that's near the 325 V peak, the only things limiting the current are the line resistance (about 1 Ω), the diodes and the capacitor's ESR. The simulation shows a **201 A spike** lasting microseconds. That current flows through contacts that are still bouncing, which melts and **welds** them. A **zero-crossing SSR** only turns on when the mains voltage is near 0 V, so the capacitor charges smoothly with the sine wave: peak only **2.25 A**, about 90× less. Other remedies: an NTC thermistor or soft-start resistor in series, an inrush-rated relay, or a relay with a tungsten pre-make contact.

* **2. Step-by-Step Calculation:**
1. Closing at the peak: `I_peak ≈ 325 V/(R_line + 2R_diode + ESR) ≈ 325/(1 + 0.1 + 0.5) ≈ 200 A` (simulated 201 A).
2. Duration: `τ ≈ 1.6 Ω × 22 µF ≈ 35 µs`; charge delivered `Q = C·V = 22 µF × 325 V = 7.2 mC`.
3. Zero-cross: the current follows `C·dV/dt` of the sine: `22 µF × 2π × 50 × 325 V = 2.25 A` peak (simulated 2.25 A).
4. Steady state afterwards: about 1 A peaks once per half-cycle (the capacitor only tops up at the peaks).
5. Relay rating check: a "10 A resistive" contact may be rated for only 1–2 A of capacitive load. Look for inrush ratings such as TV-5 or 80 A/20 ms.

* **3. Tricky Points Top Companies Ask:**
- **SSRs have their own limits:** about 1 V drop (heat sink above a few amps), leakage current of a few mA when "off" (can keep LEDs glowing faintly), and they can fail short.
- **Zero-cross SSRs are wrong for transformers and motors:** turning a transformer on at the voltage zero gives the *maximum* flux offset and inrush (T1.7). Transformers prefer turn-on near the voltage peak; random-phase SSRs exist for that.
- **Turn-off:** triac-based SSRs turn off at the next current zero, which suits inductive loads but means they can't interrupt DC.
- **Relay contacts need minimum load too:** gold-plated "dry circuit" contacts for small signals, silver alloy for power. Using a power relay for a µA signal can fail from contact film.
- **The welded contact is a safety failure:** for heaters and motors, safety standards require a second contact or monitoring so a welded relay can't leave the load on.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Capacitor loads: switch at the voltage zero. Transformers: switch near the peak.**" Always check the relay's inrush rating, not just its steady current.

* **5. Circuit Diagram:** ![KiCad schematic for Question 70](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_70.svg)
KiCad source: `schematics/kicad/q1_70.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: line current when a capacitor-input load is switched on at the mains peak vs at the zero crossing](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_70.png)

**Key points (from the simulation):**

- Relay closing at the 325 V peak (t = 5 ms): a **201 A** spike lasting tens of microseconds.
- Zero-cross SSR closing at 0 V (t = 10 ms): the first charging current peaks at only **2.25 A**.
- After start-up both settle to the same **≈ 1 A** charging pulses near each mains peak.

## Topic reference — T1.14: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.9.1 | Electromechanical devices: switches | 56–59 | Q1.66 |
| §1.9.2 | Electromechanical devices: relays (incl. solid-state relays) | 59 | Q1.70 |
| §1.9.3 | Connectors | 59–61 | Q1.68 |
| §1.9.4 | Indicators (meters, lamps, LEDs, displays) | 61–63 | Q1.67 |
| §1.9.5 | Variable components (pots, trimmers, varactors) | 63–64 | Q1.69 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T1.15 SMT Parts, Markings, Resistor Types and E-Series Values

## Question 71: A regulator with a 0.8 V reference must make 3.3 V. Pick standard resistor values for the feedback divider, and say how much the output varies with 1 % and 5 % resistors.

* **Source & Skill Tag:** [1] App. C Resistor types (EIA E-series standard values, tolerances) | Power Electronics & BMS
* **1. Direct Answer:**
`V_out = V_ref(1 + R1/R2)` needs `R1/R2 = 3.3/0.8 − 1 = 3.125`. Resistors only come in **EIA standard series**: E24 (24 values per decade, for 5 % parts), E96 (1 %) and so on. Here **75 kΩ / 24 kΩ = 3.125 exactly**, and both are E24 values, so the nominal output is 3.300 V. Tolerances stack, though. Including a ±1 % reference, a Simscape Monte Carlo of 150 boards gives σ = **29 mV** (spread 3.23–3.36 V) with 1 % resistors and σ = **108 mV** (3.07–3.56 V) with 5 % resistors. The worst-case limits are **3.22–3.38 V** and **3.03–3.60 V**. A 3.3 V rail usually allows ±5 %, so 5 % resistors in a feedback divider are a design error, while 1 % (or 0.5 %) parts are fine.

* **2. Step-by-Step Calculation:**
1. Ratio: `R1/R2 = V_out/V_ref − 1 = 3.125`.
2. E24 search: 75/24 = 3.125 ✓ (alternatives: 100/32 is not E24; with E96, 102 k/32.4 k = 3.148 → 3.318 V).
3. Keep the divider current ≫ the FB pin bias current: `3.3 V/99 kΩ = 33 µA` versus typically < 0.1 µA ✓. Not so high that it wastes power at light load.
4. Worst case, 5 %: high = `0.808 × (1 + 75×1.05/(24×0.95)) = 3.60 V`; low = `0.792 × (1 + 75×0.95/(24×1.05)) = 3.03 V`.
5. Worst case, 1 %: 3.22–3.38 V (±2.5 %).
6. Statistical (RSS) spread is narrower than worst case: σ ≈ 0.9 % with 1 % parts (simulated 29 mV).

* **3. Tricky Points Top Companies Ask:**
- **The reference tolerance often dominates** with 1 % resistors: a ±1 % V_ref gives ±1 % on V_out directly; the two resistors add about ±1.5 % worst case.
- **Uniform vs Gaussian tolerance:** real resistors are often trimmed and binned, so a "5 %" lot may have no parts within ±1 % (they were sold as 1 %). Don't count on the distribution being centred.
- **E-series values per decade:** E6 (20 %), E12 (10 %), E24 (5 %), E48 (2 %), E96 (1 %), E192 (0.5 % and better). Adjacent E24 values are about 10 % apart.
- **Feedback dividers need a feed-forward capacitor sometimes:** with large resistors, the FB pin's capacitance forms a pole; datasheets suggest C_ff across R1.
- **Production trick:** use values already on the board's BOM; a "nearly right" E24 pair is better than adding a new part number.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**V_out = V_ref(1 + R1/R2). Worst case ≈ V_ref tolerance + 2 × resistor tolerance × (1 − V_ref/V_out).**" Use 1 % parts for any divider that sets a voltage.

* **5. Circuit Diagram:** ![KiCad schematic for Question 71](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_71.svg)
KiCad source: `schematics/kicad/q1_71.kicad_sch`

* **6. Circuit Waveform:** ![Simscape Monte Carlo: 3.3 V output distribution with 1 % and 5 % feedback resistors](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_71.png)

**Key points (from the simulation):**

- Each of 150 simulated "boards" uses random resistor values within tolerance and a ±1 % reference; a regulator loop settles the output.
- 1 % resistors: **σ = 29 mV**, all boards within 3.23–3.36 V (worst-case limits 3.22–3.38 V).
- 5 % resistors: **σ = 108 mV**, boards from 3.07 to 3.56 V (worst-case limits 3.03–3.60 V).

## Question 72: A 330 Ω resistor sits across a 12 V rail. Which SMD package size can survive it?

* **Source & Skill Tag:** [1] App. C Resistor types (surface-mount sizes and power ratings) and §1.10 small SMT components | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
It dissipates `P = V²/R = 144/330 = 0.44 W`. SMD resistor ratings scale with size: about **0.063 W** (0402), **0.1 W** (0603), **0.125 W** (0805), **0.25 W** (1206), **0.5 W** (2010) and **1 W** (2512), rated at 70 °C ambient and derated to zero at about 155 °C. That implies a thermal resistance of roughly `(155 − 70)/P_rated`: 850 K/W for 0603, 340 K/W for 1206, 85 K/W for 2512. The simulation of 0.44 W from 25 °C ambient gives about **396 °C** for 0603 (it will burn and discolour the board), **173 °C** for 1206 (above the 155 °C maximum) and **62 °C** for **2512**, the only safe choice. Alternatively, split the power across several resistors.

* **2. Step-by-Step Calculation:**
1. `P = 12²/330 = 0.436 W`.
2. Thermal resistance from the derating curve: `R_th ≈ (155 − 70) °C / P_rated`: 0603 → 850 K/W; 1206 → 340 K/W; 2512 → 85 K/W.
3. Temperature: `T = T_amb + P·R_th`: 0603: 25 + 371 = 396 °C; 1206: 25 + 148 = 173 °C; 2512: 25 + 37 = 62 °C (all as simulated).
4. Time to settle: a few seconds (thermal mass of a few mJ/K): the part fails before anyone notices.
5. Design rule: use ≤ 50–60 % of the rating at the real ambient → 0.44 W needs a ≥ 1 W part (2512), or 2 × 1206 in series (each 0.22 W, still about 90 % of rating), so better 4 × 1206.
6. Voltage limit too: a 0402 is typically rated for only 50 V, 0603 for 75 V, 1206 for 200 V, regardless of power.

* **3. Tricky Points Top Companies Ask:**
- **Ratings assume a standard PCB pad and copper area:** the copper is the heat sink. Small pads, thin copper or a board crowded with other hot parts raise the temperature far above the datasheet's figure.
- **Pulse power is different:** a part can survive short pulses well above its rating (datasheets give pulse-load curves), but thick-film SMDs are weaker than wirewound or "anti-surge" types for repetitive surges.
- **Hot resistors drift and damage neighbours:** at 150 °C the board itself discolours and delaminates over time; nearby electrolytic capacitors lose life rapidly (every 10 °C halves it).
- **Wide-terminal (e.g. 0612 or 1225) parts** conduct heat to the pads much better than the same area in the standard orientation, a useful trick for current sense resistors.
- **High-voltage dividers** (e.g. on 400 V buses) need several resistors in series to respect the per-part voltage rating and to allow for creepage.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**0603 = 0.1 W, 0805 = 1/8 W, 1206 = 1/4 W, 2512 = 1 W; design to half of it.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 72](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_72.svg)
KiCad source: `schematics/kicad/q1_72.kicad_sch`

* **6. Circuit Waveform:** ![Simscape thermal model: body temperature of 0603, 1206 and 2512 resistors dissipating 0.44 W](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_72.png)

**Key points (from the simulation):**

- 0.44 W applied at t = 2 s, 25 °C ambient; each package settles within about 10–20 s.
- 0603: **396 °C**; 1206: **173 °C** (above the 155 °C limit); 2512: **62 °C**.

## Question 73: A 10:1 precision divider (90 kΩ / 10 kΩ) sets the gain of a measurement. Over 0–85 °C its ratio drifts by 1 %, even though both resistors are 1 %, 100 ppm/°C parts. Why, and what should you use?

* **Source & Skill Tag:** [1] App. C Resistor types (thick film, thin film, metal film; temperature coefficient) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A divider's ratio depends only on how the two resistors change **relative to each other**. "±100 ppm/°C" means each part may drift anywhere within that band, possibly in **opposite directions**. In the worst case (+100 on one, −100 on the other) the ratio moves by about 200 ppm/°C: the simulation gives **+0.45 % at 0 °C and −1.07 % at 85 °C** relative to 25 °C. If both drift identically (perfect tracking) the ratio doesn't move at all. A **thin-film resistor network** (both resistors on one substrate) has a typical absolute TCR of 25 ppm/°C but **tracking within about 2 ppm/°C**, giving only −108 ppm (0.011 %) at 85 °C. That's why precision amplifiers and ADC front ends use matched networks for gain-setting resistors.

* **2. Step-by-Step Calculation:**
1. Ratio `k = R2/(R1 + R2) = 10k/100k = 0.1000`.
2. Sensitivity: `Δk/k ≈ (1 − k)(ΔR2/R2 − ΔR1/R1) = 0.9 × (α₂ − α₁)·ΔT`.
3. Worst-case thick film: `α₂ − α₁ = −200 ppm/°C`; ΔT = +60 °C → `0.9 × (−200) × 60 = −10,800 ppm ≈ −1.08 %` (simulated −1.07 %). ΔT = −25 °C → +0.45 %.
4. Tracking network: `α₂ − α₁ = −2 ppm/°C` → `0.9 × (−2) × 60 ≈ −108 ppm` (simulated −108 ppm).
5. Initial tolerance: two separate 1 % parts give up to ±1.8 % ratio error; a network with 0.05 % ratio tolerance gives ±0.05 %.

* **3. Tricky Points Top Companies Ask:**
- **Thick-film SMD resistors** (the cheap default) are typically 100–200 ppm/°C; **thin-film** 5–25 ppm/°C; **metal-foil** about 0.2–2 ppm/°C. Choose by what the circuit cares about: absolute value or ratio.
- **Self-heating ruins tracking:** if one resistor dissipates much more power than the other (as in a 9:1 divider with unequal powers, or a sense resistor), it runs hotter and drifts more. Networks share one substrate, which helps.
- **Thermocouple voltages** at resistor terminals (dissimilar metals) cause µV errors in precision DC circuits. Keep both ends at the same temperature.
- **Long-term drift and moisture** matter for metrology; thin film is far better than thick film there too.
- **Specify it properly:** "ratio tolerance" and "TCR tracking" are the specs for networks, not the absolute values.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**For dividers, ratio drift = (1 − k) × TCR mismatch × ΔT.**" Use a matched network when the ratio matters.

* **5. Circuit Diagram:** ![KiCad schematic for Question 73](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_73.svg)
KiCad source: `schematics/kicad/q1_73.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: divider ratio error vs temperature for mismatched, tracking, and thin-film network resistors](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_73.png)

**Key points (from the simulation):**

- Thick film, TCRs at opposite limits: **+4509 ppm** at 0 °C, **−10,748 ppm (−1.07 %)** at 85 °C.
- Thick film, both +100 ppm/°C: **0 ppm**. The absolute drift cancels in a ratio.
- Thin-film network (2 ppm/°C tracking): **−108 ppm** at 85 °C.

## Question 74: A buck converter's output ripple is three times what you calculated with its "10 µF" output capacitor. The capacitor is a 6.3 V X5R in an 0603 case on a 5 V rail. What happened?

* **Source & Skill Tag:** [1] §1.10 A parting shot: confusing markings and itty-bitty components (capacitor markings and small SMT parts) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
High-value ceramic capacitors (X5R, X7R) use ferroelectric dielectrics whose capacitance **falls with DC bias voltage**, and the smaller the case and the lower the voltage rating, the worse it gets. A 10 µF / 6.3 V / 0603 part typically keeps only about **one third** of its capacitance at 5 V. Output ripple from the inductor's ripple current is `ΔV ≈ ΔI/(8fC)`, so with 1 A p-p at 500 kHz the ripple rises from **25 mV** (10 µF) to **76 mV** (3.3 µF effective), exactly as simulated. MLCCs also have no markings, and the nominal value on the reel label says nothing about this. Fixes: use the maker's DC-bias curves, choose a higher voltage rating or a larger case (1206, 1210), parallel more capacitors, or use C0G for small values.

* **2. Step-by-Step Calculation:**
1. Ripple current into C: triangle, ΔI = 1 A p-p at f = 500 kHz.
2. `ΔV = ΔI/(8fC) = 1/(8 × 500k × 10 µF) = 25 mV p-p` (simulated 25.1 mV).
3. At 5 V bias: C_eff ≈ 33 % × 10 µF = 3.3 µF → `ΔV = 76 mV p-p` (simulated 75.8 mV).
4. Required C_eff for 25 mV: 10 µF → at 33 % retention you need about 30 µF nominal of this part, or a 10 µF/16 V 1206 retaining perhaps 70–80 % at 5 V.
5. The loop's stability also changes: the output pole and the compensation assumed 10 µF, so the phase margin can drop.

* **3. Tricky Points Top Companies Ask:**
- **Three separate effects stack:** DC bias (−50 to −80 %), temperature (X5R ±15 % over −55 to 85 °C) and ageing (X7R/X5R lose a few % per decade of hours). Tolerance (±10–20 %) comes on top.
- **C0G/NP0 doesn't do this:** stable with voltage and temperature, but only practical up to about 100 nF in small cases.
- **Markings:** MLCCs are unmarked; tantalum and electrolytics use codes like "106" (10 × 10⁶ pF = 10 µF) and "226" (22 µF). Resistors use "103" = 10 kΩ, "4701" = 4.70 kΩ (1 %), or EIA-96 codes like "01C" = 10.0 kΩ.
- **Capacitance from a measurement is at 1 V or less:** an LCR meter shows nearly full value; the circuit at 5 V sees much less.
- **Piezoelectric noise:** X5R/X7R capacitors "sing" (audible) under large ripple voltage, another reason to use bigger or C0G parts in audio paths.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A small, low-voltage MLCC at its rated voltage is only about ⅓ of its label.**" Check the DC-bias curve.

* **5. Circuit Diagram:** ![KiCad schematic for Question 74](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_74.svg)
KiCad source: `schematics/kicad/q1_74.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: buck output ripple with 10 µF as marked vs 3.3 µF effective at 5 V bias, with a typical DC-bias curve](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_74.png)

**Key points (from the simulation):**

- Top: a typical X5R DC-bias curve shape: about 33 % of nominal capacitance left at 5 V.
- Ripple with 10 µF: **25 mV p-p**; with the 3.3 µF actually present at 5 V: **76 mV p-p** (3×).

## Question 75: An I²C bus at 400 kHz fails on one board. The scope shows the rising edges of SDA are very slow. The pull-up is marked "473". What is wrong?

* **Source & Skill Tag:** [1] §1.10 Confusing markings; App. C resistor value codes ("472" = 47 × 10² Ω) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
I²C is open-drain: devices only pull the line low, and the **pull-up resistor** charges the bus capacitance back up, with `t_r(30–70 %) = 0.847·R·C`. The 3-digit code means two significant digits plus a multiplier: "**472**" = 47 × 10² = **4.7 kΩ**, but "**473**" = 47 × 10³ = **47 kΩ**. A wrong reel or a misread code fitted a 47 kΩ part. With a 200 pF bus, the simulated rise times are **170 ns** (1 kΩ), **798 ns** (4.7 kΩ) and **8.0 µs** (47 kΩ). Fast mode allows only 300 ns, so on this bus even 4.7 kΩ is too weak for 400 kHz; you need about 1.5 kΩ or less. The 47 kΩ edges don't reach a valid high in time and the bus fails. Fix: fit the right value, chosen from the bus capacitance and the rise-time limit.

* **2. Step-by-Step Calculation:**
1. `t_r = 0.847 × R × 200 pF`: 1 kΩ → 169 ns; 4.7 kΩ → 796 ns; 47 kΩ → 7.96 µs (simulated 170 ns, 798 ns, 7.97 µs).
2. Fast mode (400 kHz): t_r ≤ 300 ns → `R ≤ 300 ns/(0.847 × 200 pF) = 1.77 kΩ`.
3. Minimum R from the 3 mA sink spec: `R ≥ (3.3 − 0.4)/3 mA = 967 Ω` → choose 1.0–1.5 kΩ.
4. Low level with 1 kΩ: `V_OL = 3.3 × 50/(1000 + 50) = 0.16 V` (simulated 0.157 V) < 0.4 V ✓.
5. Standard mode (100 kHz) allows 1000 ns → 4.7 kΩ works there; that's why 4.7 kΩ is the "usual" value.

* **3. Tricky Points Top Companies Ask:**
- **Codes to know:** "102" = 1 kΩ, "103" = 10 kΩ, "4R7" = 4.7 Ω, "R010" = 10 mΩ, "0" or "000" = 0 Ω jumper; 1 % parts: "1002" = 10.0 kΩ; EIA-96: "01C" = 100 × 10² = 10.0 kΩ.
- **Multiple pull-ups add in parallel:** every module with its own 4.7 kΩ lowers the total. Five modules = 940 Ω, which may exceed the 3 mA sink limit.
- **Bus capacitance grows with cable and devices:** measure the rise time on the real board (scope, 10× probe) and size R from it: `C ≈ t_r/(0.847R)`.
- **Ambiguous or missing markings:** 0402 and smaller resistors are unmarked; verify a suspect part with a meter out of circuit, or compare the reel label with the BOM.
- **Active rise-time accelerators** or a lower-capacitance bus layout help on long buses; at 1 MHz (fast mode plus), the limit is 120 ns.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**3-digit code: 2 digits + number of zeros (472 = 4700 Ω).** I²C rise time = 0.85·R·C; fast mode needs ≤ 300 ns."

* **5. Circuit Diagram:** ![KiCad schematic for Question 75](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q1_75.svg)
KiCad source: `schematics/kicad/q1_75.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: I2C SDA rising edge with 1 kΩ, 4.7 kΩ and 47 kΩ pull-ups on a 200 pF bus](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q1_75.png)

**Key points (from the simulation):**

- 30–70 % rise time: **170 ns** (1 kΩ), **798 ns** (4.7 kΩ), **8.0 µs** (47 kΩ, the misplaced "473").
- Only the 1 kΩ pull-up meets fast mode's 300 ns; 4.7 kΩ meets standard mode's 1000 ns.
- Low level: 0.16 V with 1 kΩ (the 50 Ω driver), still well below the 0.4 V limit.

## Topic reference — T1.15: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.10 | A parting shot: confusing markings and itty-bitty components | 64–65 | Q1.72, Q1.74, Q1.75 |
| App. C | Resistor types: E-series values, markings, SMT sizes, film types | 1104–1106 | Q1.71, Q1.72, Q1.73, Q1.75 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.
