# Inverter and Motor-Control Hardware — Q&A

[← Back to README](../README.md)

Section references such as `[1] §3.5.2` point to the References at the end of the book. This chapter targets lead-level automotive traction-inverter and motor-control ECU roles (12 V to 800 V systems).

## T16.1 Inverter Leg: PWM, Modulation Limits, Dead Time, Commutation Loop and Losses

## Question 1: One leg of a traction inverter runs from a 400 V DC link with sine-triangle PWM (m = 0.8, 10 kHz) into a 2 Ω + 5 mH phase. What phase voltage and current do you get, how big is the PWM ripple, and what is the highest line-to-line voltage the inverter can make?

* **Source & Skill Tag:** [1] §9.9 Inverters and switching amplifiers; §3.5.6 Some power MOSFET circuit examples (half-bridge drivers) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A leg is a half-bridge: two switches in series across the DC link. The switch node is always at +V_DC/2 or −V_DC/2 relative to the link midpoint, and the motor's inductance averages the pulses. With sine-triangle PWM the **local average** of the switch node follows the reference, so the 50 Hz fundamental is `m × V_DC/2` = **159.7 V peak** (160 V ideal). The 2 Ω + 5 mH phase has |Z| = 2.54 Ω, so the current is **62.8 A peak, lagging 38.15°**. The PWM leaves a small ripple on top: **2.00 A pk-pk** where the voltage crosses zero and **0.72 A** at the voltage peak. The motor sees phase-to-phase voltages. Plain sine-triangle PWM tops out at m = 1, which gives **244.9 V rms** line-to-line from 400 V. Space-vector PWM, or adding a third harmonic to all three references, reaches **282.8 V rms**, **15.5 %** more from the same battery. That extra voltage is why every traction inverter uses it.

* **2. Step-by-Step Calculation:**
1. Fundamental: `V1 = m × V_DC/2 = 0.8 × 200 = 160 V pk`. Simulated **159.7 V**; the 0.3 V is lost in the switch and diode drops.
2. Load: `Z = 2 + j·2π·50·5 mH = 2 + j1.571 Ω`, so `|Z| = 2.543 Ω` and the angle is `atan(1.571/2) = 38.15°`.
3. Current: `160/2.543 = 62.9 A pk` (simulated **62.82 A**, lag **38.15°**).
4. Ripple: if the local average is v, the leg sits at +200 V for a fraction D = (1 + v/200)/2. That gives `ΔI = (V_DC²/4 − v²)/(V_DC·L·f_sw)`.
5. At v = 0: `40 000/(400 × 5 mH × 10 kHz) = 2.00 A` pk-pk. At v = 160 V: `14 400/20 000 = 0.72 A`. Simulated **2.00 A** and **0.72 A**.
6. Limits: sine-triangle at m = 1 gives a phase peak of 200 V. Line-to-line rms is then `√3 × 200/√2 = 244.9 V`. Space-vector PWM gives `V_DC/√2 = 282.8 V`, which is `2/√3 = 1.155` times higher.

* **3. Tricky Points Top Companies Ask:**
- **Ripple is largest at zero voltage, not at peak current:** D = 0.5 gives the most volt-seconds per period. Size the ripple and the core loss at low speed and high torque, not only at full speed.
- **Ripple ∝ 1/(L·f_sw):** low-inductance motors (hairpin windings, a few µH to a few hundred µH) force a higher f_sw or a filter, or they suffer extra copper and iron loss.
- **Overmodulation (m > 1):** the pulses start to saturate and low-order harmonics (5th, 7th) appear, causing torque ripple. Linear range: sine-triangle to m = 1, space-vector to m = 1.155.
- **Phase voltage ≠ leg voltage:** in a star motor, the neutral moves with the three-phase common mode (±V_DC/6 steps). That common-mode voltage drives bearing currents and EMC trouble (T16.12).
- **Bus voltage sag** at high current lowers the available voltage. The control must scale m by the **measured** V_DC every PWM period, or the current loop sees a gain change.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Phase peak = m × V_DC/2; line rms max = 0.61 × V_DC (sine) or 0.71 × V_DC (space vector).**" The ripple peaks where the duty is 50 %.

* **5. Circuit Diagram:** ![KiCad schematic for Question 1](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_1.svg)
KiCad source: `schematics/kicad/q16_1.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: switch node, its 50 Hz fundamental and the phase current over one cycle](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_1.png)

**Key points (from the simulation):**

- Fundamental of the ±200 V switch node: **159.7 V peak** (m × V_DC/2 = 160 V).
- Phase current **62.8 A peak**, lagging the voltage by **38.15°**, exactly the load angle.
- PWM ripple **2.00 A pk-pk** at the voltage zero crossing and **0.72 A** at the voltage peak, matching `(V_DC²/4 − v²)/(V_DC·L·f_sw)`.
- Largest line-to-line voltage from 400 V: **244.9 V rms** (sine-triangle) and **282.8 V rms** (space-vector), **+15.5 %**.

## Question 2: Why does an inverter leg need dead time, and what does 1 µs of dead time at 20 kHz do to the output voltage on a 400 V bus? Why does the error change sign with the current?

* **Source & Skill Tag:** [1] §3.5.2 Power MOSFET switching parameters; §3.5.4 Power switching cautions | Power Electronics & BMS
* **1. Direct Answer:**
The two switches of a leg must never conduct together. Gate drivers, isolators and the switches themselves all have delay spread, so the controller inserts a **dead time**: both gates are off for a moment at every edge. During that moment the motor current keeps flowing (it is an inductor) and finds its way through a **diode**. Which diode depends on the current sign. With the leg **sourcing** current, the lower diode conducts and the node stays at −V_DC/2 until the delayed high side turns on, so the leg loses `t_d × f_sw × V_DC` = **8 V** of average output. With the leg **sinking** current, the upper diode holds the node high instead, giving **+8 V**. Simulated: **−8.05 V** and **+8.05 V**. Near zero current the node swings slowly on its own capacitance, so the error is only partial: **−4.82 V** at 0.5 A. Result: a voltage error that flips at every current zero crossing. It shows up as current distortion ("zero-crossing clamping") and as 6th-harmonic torque ripple. Controllers compensate by adding ±t_d/T to the duty according to the current sign, softened near zero.

* **2. Step-by-Step Calculation:**
1. Per period there are two edges, each with t_d = 1 µs of dead time. For a given current sign, only one of them loses volt-seconds.
2. Lost volt-seconds per period: `t_d × V_DC = 1 µs × 400 V = 400 µV·s`.
3. Average error: `400 µV·s × f_sw = 400 µV·s × 20 kHz = 8.00 V`. Simulated **−8.052 V** (+20 A) and **+8.052 V** (−20 A). The extra 0.05 V comes from the diode and switch drops.
4. As a fraction of the available voltage: `8/200 = 4 %` of V_DC/2. At low speed, where the wanted voltage is maybe 20 V, the error is 40 % of the command.
5. At 0.5 A the 1 nF node capacitance needs `C·ΔV/I = 1 nF × 400 V/0.5 A = 800 ns` to swing, most of the dead time. The error drops to **−4.82 V**.

* **3. Tricky Points Top Companies Ask:**
- **How to size t_d:** worst-case turn-off delay + fall time of one switch − the fastest turn-on delay of the other, plus driver and isolator skew, over temperature and lot. Then add margin. Too little gives shoot-through; too much gives distortion and more diode conduction loss.
- **Diode conduction during t_d:** SiC body diodes drop 3–4 V. At 200 A and 2 × 0.5 µs per period at 20 kHz, that is about 14 W per switch. This is one reason for **synchronous** dead times as short as possible, around 100–300 ns, with SiC.
- **Low-speed sensorless and parameter estimation** are hurt most: the voltage error looks like extra resistance. Compensate, or measure the actual phase voltage.
- **Dead time is set in the gate driver or the MCU timer:** check which one is active. Doubled dead time (both set) is a classic bring-up bug.
- **Shoot-through is not only a dead-time problem:** dv/dt through the Miller capacitance can turn the off switch back on (T16.2). Dead time does not cure that.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Dead-time error = t_d × f_sw × V_DC, opposing the current.**" The diode always "votes" against the current, so the error fights the current.

* **5. Circuit Diagram:** ![KiCad schematic for Question 2](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_2.svg)
KiCad source: `schematics/kicad/q16_2.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: gate signals and switch node for +20 A and −20 A around both edges](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_2.png)

**Key points (from the simulation):**

- Gates: high side on 1–25 µs, low side on 26–50 µs; 1 µs dead time at each edge.
- **+20 A:** the lower diode holds −200 V until the high side turns on; average output **−8.05 V**.
- **−20 A:** the upper diode holds +200 V after the high side turns off; average output **+8.05 V**.
- **+0.5 A:** only **−4.82 V**, because the 1 nF node needs 800 ns to swing by itself.

## Question 3: An 800 V SiC inverter switches 200 A. Why does the layout of the commutation loop decide whether a 1200 V switch survives? Compare 5, 20 and 50 nH of loop inductance.

* **Source & Skill Tag:** [1] §3.5.4 Power switching cautions; §3.5.7 IGBTs and other power semiconductors | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
At turn-off, the current in the **commutation loop** (DC-link capacitor → high-side diode → low-side switch → back to the capacitor) must fall to zero in tens of nanoseconds. Every nanohenry in that loop produces `L × di/dt` on top of the bus voltage. The switch, not the inductance, takes it. In the simulation the current falls at an average of **4.2 A/ns**, with peaks of **8–11 A/ns**. The resulting peaks are **878 V** (5 nH), **1005 V** (20 nH) and **1220 V** (50 nH). That last one is above the 1200 V rating, so it avalanches or fails. The loop then rings with the switch capacitance at **113, 56 and 36 MHz**, which is radiated EMI. Fixes: a laminated busbar and film DC-link capacitor placed right at the module (low-inductance module, < 10 nH total), a small RC or ceramic snubber across the module terminals, and a **slower turn-off** (larger R_g,off) only as a last resort, because it costs switching loss.

* **2. Step-by-Step Calculation:**
1. Average 10–90 % current fall: 160 A in 38 ns, so **4.2 A/ns**. `L × di/dt` would predict 21, 85 and 214 V of overshoot.
2. The steepest part of the fall sets the peak: simulated **10.95, 9.32 and 7.79 A/ns**. `L × di/dt(peak)` = **55, 186 and 390 V**.
3. Measured peaks: **878.3, 1004.8 and 1220.5 V**, i.e. overshoots of 78, 205 and 420 V. The rest is the diode drop plus the L–C_oss resonance.
4. Ring frequency: `f = 1/(2π√(L·C_oss))`. With 20 nH and 400 pF: `1/(2π√(8 × 10⁻¹⁸)) = 56.3 MHz`; 5 nH gives 112.5 MHz and 50 nH gives 35.6 MHz.
5. Budget: for 1200 V parts on an 800 V bus (up to 850–900 V at full charge and regen), the margin to 1200 V is about 300 V. That allows `300 V/10 A/ns ≈ 30 nH` at most, so aim for under 15 nH.

* **3. Tricky Points Top Companies Ask:**
- **The loop is the area, not the trace length:** put the + and − busbar layers on top of each other (laminated, 0.1–0.5 mm insulation). The fields cancel; loop inductance falls roughly with the separation.
- **Use the maximum bus voltage:** the overshoot adds to the highest V_DC (full charge, regen, load dump on the HV bus), not to the nominal 800 V.
- **Faster SiC is a mixed blessing:** lower switching loss, but higher di/dt and dv/dt, so more overshoot and EMI. Many designs use separate R_g,on and R_g,off and trade them per operating point.
- **Measure the overshoot at the die, not at the connector:** probe ground leads add their own ringing (Q16.4). Use the module's Kelvin terminals and a low-inductance probe tip.
- **Short-circuit turn-off is worse:** the current can be 5–10× rated. Gate drivers use **soft turn-off** (slow R_g during desaturation shutdown) so L·di/dt doesn't kill the device (T16.2).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**1 nH × 10 A/ns = 10 V.**" Count your nanohenries against the margin between V_DC,max and the device rating.

* **5. Circuit Diagram:** ![KiCad schematic for Question 3](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_3.svg)
KiCad source: `schematics/kicad/q16_3.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: V_DS and switch current at turn-off for 5, 20 and 50 nH loop inductance](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_3.png)

**Key points (from the simulation):**

- Same switch, same current fall (average **4.2 A/ns**) in all three cases.
- Peak V_DS **878 V** (5 nH), **1005 V** (20 nH) and **1220 V** (50 nH); the last one exceeds the 1200 V rating.
- Ringing with C_oss = 400 pF at **112.5, 56.3 and 35.6 MHz**.
- The peak di/dt (**8–11 A/ns**), not the 10–90 % average, predicts most of the overshoot.

## Question 4: On the bench you measure turn-off energy as ∫V_DS·I_D dt. The current probe is 5 ns late relative to the voltage probe. How wrong is E_off, and how do you deskew?

* **Source & Skill Tag:** [1] §3.5.2 Power MOSFET switching parameters (switching waveforms) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The energy is the integral of a product of two fast-changing signals. At turn-off the voltage rises while the current is still high. A current trace that arrives **late** keeps the current high for longer under the rising voltage, so the measured energy comes out **too high**. In the model, the true E_off is **6.23 mJ**. With a 5 ns late current probe it reads **7.09 mJ (+13.9 %)**, and 2 ns gives +5.6 %. The same skew makes E_on read **13.6 % low**, so E_on + E_off looks nearly right (+1.3 %) while each one is wrong. That hides the error if you only check the total. Different probes really do differ by a few nanoseconds: a Rogowski coil, a coaxial shunt and an HV differential probe each have their own delay. Deskew both channels on a fixture where voltage and current are known to be in phase (a non-inductive resistor with a fast pulse) before every switching-loss measurement, and check that the result does not depend on ±1 ns of skew.

* **2. Step-by-Step Calculation:**
1. True energies from the simulation: `E_off = 6.227 mJ`, `E_on = 5.241 mJ` at 800 V / 200 A.
2. Current late by 5 ns: `E_off = 7.094 mJ` (+13.9 %), `E_on = 4.528 mJ` (−13.6 %).
3. Current early by 5 ns: `E_off = 5.363 mJ` (−13.9 %), `E_on = 5.978 mJ` (+14.0 %).
4. Sensitivity: about **2.8 % per ns** with this ~40 ns edge. Error ∝ skew/edge time, so a 10 ns SiC edge would make it roughly 4× worse.
5. Sum with 5 ns late: `7.094 + 4.528 = 11.62 mJ` versus the true 11.47 mJ, only +1.3 %. The errors largely cancel.

* **3. Tricky Points Top Companies Ask:**
- **Probe bandwidth:** you need the rise time of the probe ≪ edge time. A 20 MHz Rogowski with a 17 ns rise time can't resolve a 10 ns current fall. Use coaxial shunts (≥ 400 MHz) or a high-bandwidth Rogowski coil for SiC.
- **Where is I_D measured?** A current probe in the source also sees the C_oss charging current, and a probe on the load sees neither. Know which current you are multiplying.
- **HV probe ground lead:** a 10 cm ground clip adds about 100 nH and turns a clean edge into ringing. Use a probe-tip adapter or a differential probe with short leads.
- **Common-mode rejection:** the high-side V_GS or V_DS sits on a node slewing at 50–100 V/ns. Only isolated (optical) probes with very high CMRR show it faithfully.
- **Check the energy balance:** the measured `E_on + E_off`, multiplied by f_sw and added to the conduction loss, should match the calorimetric or heatsink ΔT loss within a few percent (Q16.5, T16.9).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Late current → E_off high, E_on low.**" Deskew first; a few percent per nanosecond is typical.

* **5. Circuit Diagram:** ![KiCad schematic for Question 4](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_4.svg)
KiCad source: `schematics/kicad/q16_4.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: V_DS, true and 5 ns late current, and instantaneous power at turn-off](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_4.png)

**Key points (from the simulation):**

- True turn-off energy **6.23 mJ**; turn-on **5.24 mJ** (800 V, 200 A, 20 nH loop).
- Current probe 5 ns late: E_off **7.09 mJ (+13.9 %)**, E_on **4.53 mJ (−13.6 %)**.
- 2 ns of skew already gives **±5.6 %**.
- The sum E_on + E_off is off by only 1.3 %, which hides the error.

## Question 5: Each SiC switch of an 800 V inverter carries a 200 A rms phase current (m = 0.9, PF = 0.9). With E_on + E_off from the cell model and R_DS(on) = 6.5 mΩ hot, how does the loss per switch depend on the switching frequency, and how do you choose f_sw?

* **Source & Skill Tag:** [1] §3.5.2 Power MOSFET switching parameters; §3.5.5 MOSFETs versus BJTs as high-current switches; §9.4.1 Power transistors and heatsinking | Power Electronics & BMS
* **1. Direct Answer:**
Loss per switch = **conduction** (`I_rms,switch² × R_DS(on),hot`, independent of f_sw) + **switching** (energy per edge × f_sw, averaged over the sine). The cell model gives **E_on + E_off = 11.47 mJ** at 800 V / 200 A. Over a sine of 283 A peak each switch averages **5.16 W per kHz** of switching loss. Its rms current is **129.9 A**, giving **109.7 W** of conduction loss. The two are equal at **21.2 kHz**. At 10 kHz the total is **161 W** per switch; at 20 kHz it is **213 W**. That is 32 % more loss and heat for a quieter motor and less current ripple. In practice f_sw is chosen from the junction-temperature limit (T16.9), the motor's current ripple and iron loss (Q16.1), the current-loop bandwidth and acoustic noise. Typical traction inverters run 8–20 kHz, with SiC at the top of that range. Many vary f_sw with speed and temperature.

* **2. Step-by-Step Calculation:**
1. Peak phase current: `I_pk = 200√2 = 282.8 A`.
2. Switch rms current for sine PWM: `I_sw = I_pk·√(1/8 + m·cosφ/(3π)) = 282.8 × √(0.125 + 0.81/9.425) = 282.8 × 0.4593 = 129.9 A`.
3. Conduction: `129.9² × 6.5 mΩ = 109.7 W`.
4. Switching: E grows roughly in proportion to current, and each switch switches only in its own half-cycle. So per period `E_avg = (E_on + E_off) × I_pk/(π × 200 A) = 11.47 mJ × 0.450 = 5.16 mJ`, i.e. **5.16 W/kHz**.
5. Crossover: `109.7/5.16 = 21.2 kHz`. Totals: `109.7 + 51.6 = 161.3 W` at 10 kHz and `109.7 + 103.2 = 212.9 W` at 20 kHz.
6. Six switches at 10 kHz is about 970 W in total. At a 150 kW output that is about 0.65 % of the power, before diode and dead-time losses.

* **3. Tricky Points Top Companies Ask:**
- **Use hot R_DS(on):** SiC R_DS(on) rises by 1.4–1.8× from 25 to 150 °C. Iterate loss → T_j → R_DS(on) until it settles.
- **Switching energy scales with V_DC and I** (and depends on R_g, temperature and layout). Datasheet values are for the maker's double-pulse board. Measure on your own commutation loop (T16.13).
- **Third-quadrant (reverse) conduction:** with synchronous switching the MOSFET channel carries the "diode" current except during dead time. Count the dead-time diode loss separately (Q16.2).
- **Low speed, high torque (stall, holding on a slope):** the phase current is nearly DC. One switch carries the peak current continuously and its T_j rises far above the sine-average estimate. Derate the current or lower f_sw at stall.
- **Efficiency maps matter more than one point:** WLTP-type drive cycles spend most of their time at partial load, where switching loss dominates. Variable f_sw or discontinuous PWM (DPWM, one leg clamped for 120°) cuts it by up to a third.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Conduction is flat, switching is a ramp; f_sw lives where the total meets your T_j budget.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 5](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_5.svg)
KiCad source: `schematics/kicad/q16_5.kicad_sch`

* **6. Circuit Waveform:** ![Simscape-derived loss per switch versus switching frequency](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_5.png)

**Key points (from the simulation):**

- Cell model at 800 V / 200 A: **E_on = 5.24 mJ**, **E_off = 6.23 mJ** (**11.47 mJ** together).
- Conduction **109.7 W** (I_sw,rms = 129.9 A, 6.5 mΩ), constant with f_sw.
- Switching **5.16 W/kHz**; the two are equal at **21.2 kHz**.
- Total per switch **161 W at 10 kHz** and **213 W at 20 kHz**.

## Topic reference — T16.1: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §3.5.2 | Power MOSFET switching parameters | 192 | Q16.2, Q16.4, Q16.5 |
| §3.5.4 | Power switching cautions | 196–201 | Q16.2, Q16.3 |
| §3.5.5 | MOSFETs versus BJTs as high-current switches | 201–202 | Q16.5 |
| §3.5.6 | Some power MOSFET circuit examples | 202–207 | Q16.1 |
| §3.5.7 | IGBTs and other power semiconductors | 207–208 | Q16.3 |
| §9.4.1 | Power transistors and heatsinking | 624–627 | Q16.5 |
| §9.9 | Inverters and switching amplifiers | 673–674 | Q16.1 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T16.2 Gate Drivers: Gate Charge, Bootstrap, Miller Clamp, Negative Bias, Desaturation and Isolation

## Question 6: A SiC half-bridge module needs Q_G = 1 µC to swing its gate from −4 V to +18 V. How much peak current must the driver deliver with 2.5 Ω and 10 Ω of external gate resistance (2 Ω inside the module), how fast does the gate charge, and what gate-drive power do you budget at 20 kHz?

* **Source & Skill Tag:** [1] §3.5.1 High impedance, thermal stability (gate charge); §3.5.2 Power MOSFET switching parameters | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
To the driver, a gate is a capacitor that has to take a fixed charge. Use the datasheet **Q_G** (it includes the Miller plateau), not C_iss: here that is the same as 1 µC / 22 V = **45 nF**. At the edge, the full 22 V swing sits across the total gate resistance, so the **peak current is ΔV / (R_ext + R_int)**: **4.83 A** with 2.5 Ω and **1.82 A** with 10 Ω (simulated; the hand values are 4.89 A and 1.83 A). The gate then charges with **τ = R_total × C_eq**, giving a 10–90 % rise of **449 ns** and **1198 ns** (2.2τ). The driver power does **not depend on R**: `P = Q_G × ΔV × f_sw` = 1 µC × 22 V × 20 kHz = **0.44 W** per switch, split in proportion between R_ext, R_int and the driver's output stage. With R_ext = 2.5 Ω, the module's internal resistor takes 2/4.5 of it, **0.196 W**.

* **2. Step-by-Step Calculation:**
1. Equivalent capacitance: `C_eq = Q_G/ΔV = 1 µC/22 V = 45.5 nF`.
2. Peak current: `I_pk = 22 V/(2.5 + 2) Ω = 4.89 A` and `22/(10 + 2) = 1.83 A`. Simulated **4.83 A** and **1.82 A**.
3. Time constant: `τ = 4.5 Ω × 45.5 nF = 205 ns` → 10–90 % in `2.2τ = 450 ns` (simulated **449 ns**). With 12 Ω: `τ = 545 ns` → **1198 ns**.
4. Charge delivered over the 3 µs on-time: **1.000 µC** (2.5 Ω) and **0.995 µC** (10 Ω: 3 µs is only 5.5τ).
5. Power: `P = Q_G × ΔV × f_sw = 1 µC × 22 V × 20 kHz = 0.44 W`. For six switches that is 2.6 W from the isolated gate supplies.
6. Split: `P_Rint = 0.44 × 2/4.5 = 0.196 W` and `P_Rext = 0.244 W`. Choose R_ext with a pulse rating, not just a power rating.

* **3. Tricky Points Top Companies Ask:**
- **Why not C_iss × ΔV?** C_iss is measured at a high V_DS. The real charge includes the large Miller charge at the plateau. Q_G from the datasheet's gate-charge curve is the number to use, at your actual V_DS and ΔV.
- **R_g sets dv/dt and di/dt, not just speed:** a larger R_ext slows the edges, lowers overshoot and EMC, but raises switching loss (T16.1). Many designs use **split R_on / R_off** with a diode or with two driver pins.
- **Driver peak current is not only I = ΔV/R:** the driver has its own output resistance (often 0.5–2 Ω), which forms part of the divider. A "10 A driver" into 4.5 Ω gives about 4–5 A, not 10 A.
- **Gate-drive loop inductance:** gate trace plus return form a series LC with C_iss. Above about 20 nH it rings, and the gate can overshoot +22 V or go above V_th on the off side. Keep the loop small and use a Kelvin source pin.
- **Gate supply sizing:** each isolated supply must provide P_gate plus the driver's quiescent current, at the highest f_sw and the lowest temperature (Q_G rises a little in the cold).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Gate = bucket of Q_G. Peak current = ΔV/R; power = Q_G × ΔV × f, whatever R is.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 6](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_6.svg)
KiCad source: `schematics/kicad/q16_6.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: die gate voltage and gate current with 2.5 Ω and 10 Ω external gate resistors](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_6.png)

**Key points (from the simulation):**

- Peak gate current **4.83 A** with 2.5 Ω and **1.82 A** with 10 Ω (22 V over 4.5 Ω and 12 Ω).
- Gate 10–90 % rise **449 ns** and **1198 ns**, which is 2.2 × R_total × C_eq.
- Charge delivered **1.00 µC** per turn-on; gate-drive power **0.44 W at 20 kHz**, independent of R.
- Turn-off is the mirror image: the same peak current flows out of the gate.

## Question 7: A 400 V half-bridge uses a bootstrap supply from 15 V (2 Ω + fast diode) to power the high-side driver. With C_boot = 1 µF and 10 µF, how much does V_BS drop at each turn-on and during a 2 ms period at 100 % duty, and how do you size C_boot?

* **Source & Skill Tag:** [1] §3.5.6 Some power MOSFET circuit examples (floating high-side drive); §3.5.3 Power switching from logic levels | Power Electronics & BMS
* **1. Direct Answer:**
The high-side driver floats on the switch node (VS), so it needs its own supply between VB and VS. A bootstrap makes it cheaply: when the **low-side** switch is on, VS is at ground and C_boot charges through the diode to `15 V − V_F − I×R` = **14.29 V**. When the high side is on, the diode blocks the 400 V and C_boot alone powers the driver. Each turn-on takes **Q_G/C_boot**: **1.00 V** with 1 µF and **0.10 V** with 10 µF. The real trap is **100 % duty**: the low side never turns on, so the capacitor is never refilled, and the driver's 3 mA quiescent current drains it at `I/C` = 3 V/ms with 1 µF. It hit the **12 V UVLO after 0.43 ms** and fell to **7.30 V** after 2 ms. The driver then switches the high side off, or worse, drives it weakly in its linear region. With 10 µF it stayed at **13.58 V**. Rule: `C_boot ≥ (Q_G + I_q × t_on,max)/ΔV_allowed`, and if t_on,max is unbounded (stall, 100 % duty), use an isolated supply or a charge pump instead of a bootstrap.

* **2. Step-by-Step Calculation:**
1. Charged level: `15 V − 0.7 V (diode) − drop in 2 Ω ≈ 14.3 V`. Simulated **14.29 V**.
2. Droop per turn-on: `ΔV = Q_G/C = 1 µC/1 µF = 1.0 V` (simulated **1.003 V**); with 10 µF, **0.101 V**.
3. Hold at 100 % duty: `dV/dt = I_q/C = 3 mA/1 µF = 3 V/ms`. Start at `14.29 − 1.0 = 13.29 V`; reach 12 V after `1.29/3 = 0.43 ms` (simulated **0.432 ms**); after 2 ms, `13.29 − 6 = 7.29 V` (simulated **7.30 V**).
4. With 10 µF: `0.3 V/ms`, so after 2 ms `14.19 − 0.6 = 13.59 V` (simulated **13.58 V**).
5. Sizing for a 2 ms hold with ≤ 1 V droop: `C ≥ (1 µC + 3 mA × 2 ms)/1 V = 7 µF` → use 10 µF (ceramic, check its DC-bias derating at 15 V).
6. Refill: the low side must stay on long enough to recharge. With 2 Ω and 10 µF, `τ = 20 µs`, so after a long hold the first few PWM periods only top it up partly. A larger C needs a longer minimum low-side on-time.

* **3. Tricky Points Top Companies Ask:**
- **First turn-on after power-up:** C_boot is empty. The controller must turn on the low side first (pre-charge pulse) before the first high-side command.
- **Diode choice:** it must block the full bus plus overshoot, and be **fast/ultrafast** with low Q_rr, or each recovery dumps charge and noise into VB. A series 1–10 Ω limits the inrush and the dv/dt current.
- **Negative VS spikes:** at turn-off, the loop inductance pulls VS below ground for a few ns. VB−VS can then overcharge, and the driver's VS pin can be damaged. Check the driver's −VS rating; a small resistor plus Schottky on VS helps.
- **Bootstrap vs isolated supply:** traction inverters at 400/800 V usually use an isolated DC-DC per high-side driver (or per switch) because of 100 % duty at stall, negative-bias needs and safety. Bootstraps are common at 12/48 V (pumps, fans, steering).
- **UVLO is a protection, not a design margin:** if the supply sags into UVLO, the switch is turned off mid-PWM. Design to stay well above it at the worst duty and the coldest temperature.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Bootstrap refills only when the low side is ON.**" Size for `(Q_G + I_q × t_max)/ΔV`; if t_max can be infinite, no bootstrap.

* **5. Circuit Diagram:** ![KiCad schematic for Question 7](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_7.svg)
KiCad source: `schematics/kicad/q16_7.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: bootstrap voltage during PWM, a 2 ms hold at 100 % duty, then PWM again](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_7.png)

**Key points (from the simulation):**

- Charged to **14.29 V** from 15 V (diode and resistor drop).
- **1.00 V** droop per turn-on with 1 µF, **0.10 V** with 10 µF (Q_G/C).
- At 100 % duty, 1 µF hits the **12 V UVLO after 0.43 ms** and falls to **7.30 V** after 2 ms.
- 10 µF holds **13.58 V** after 2 ms; the first low-side pulses after the hold refill both.

## Question 8: In an 800 V SiC leg, the opposite switch turns on and the switch node rises at 50 V/ns. The OFF switch has C_GD = 60 pF, C_GS = 10 nF, 1 Ω inside the module and a 10 Ω turn-off resistor. How high does its gate go with 0 V and with −4 V off bias, and how much does a Miller clamp help?

* **Source & Skill Tag:** [1] §3.5.4 Power switching cautions (Miller effect, gate protection); §3.5.7 IGBTs and other power semiconductors | Power Electronics & BMS
* **1. Direct Answer:**
The drain of the OFF switch jumps from 0 to 800 V in 16 ns. Its Miller capacitance pushes a current `C_GD × dv/dt` = 60 pF × 50 V/ns = **3 A** into the gate node. That current has to go back to the driver through R_g, or it charges C_GS. With **0 V off and 10 Ω**, the gate rises to **4.44 V**, far above SiC's threshold at 150 °C (about 1.8 V): the "OFF" switch turns on for a moment, and both switches conduct. That is **parasitic (Miller) turn-on**, a hidden shoot-through. Moving the off level to **−4 V** gives the same 4.44 V rise but it peaks at **0.44 V**, below threshold. A **Miller clamp** (a small switch inside the driver that shorts gate to source with about 0.3 Ω once the gate is off) cuts the rise to **2.75 V**, not to zero, because the module's internal 1 Ω and the edge speed still let the gate rise. On its own, a clamp at 0 V is still **above threshold**. Clamp plus −4 V peaks at **−1.25 V**. For fast SiC use both: negative off bias **and** a clamp.

* **2. Step-by-Step Calculation:**
1. Injected current: `i = C_GD × dv/dt = 60 pF × 50 V/ns = 3.0 A`.
2. Worst case (gate held by nothing): a capacitive divider, `ΔV_GS = 800 V × C_GD/(C_GS + C_GD) = 800 × 60 p/10.06 n = 4.77 V`.
3. With 10 + 1 Ω: `τ = 11 Ω × 10 nF = 110 ns` ≫ 16 ns edge, so the divider almost wins: simulated rise **4.44 V**.
4. With the clamp: `τ = 1.3 Ω × 10 nF = 13 ns`, close to the edge time, so the rise falls to **2.75 V**, limited by the 1 Ω inside the module.
5. Off-bias levels: 0 V + 4.44 = **4.44 V**; −4 + 4.44 = **0.44 V**; 0 + 2.75 = **2.75 V**; −4 + 2.75 = **−1.25 V** (all simulated).
6. Margin to a 1.8 V threshold: only the −4 V cases are safe; clamp + −4 V leaves **3 V** of margin.

* **3. Tricky Points Top Companies Ask:**
- **V_th falls with temperature:** SiC MOSFETs drop from about 2.5–3 V at 25 °C to below 2 V at 150 °C. Check margin hot, not on the bench at room temperature.
- **Negative-bias limits:** SiC gate oxides allow only about −5 to −10 V, and large negative bias causes **threshold drift** over life. Many vendors recommend −3 to −5 V. Read the max V_GS (and its transient rating) carefully.
- **The clamp must be fast and close:** a clamp pin with a long trace adds inductance and loses its effect. Route it straight to the gate pin, return to the **Kelvin source**.
- **Kelvin source helps both ways:** without it, the power current's di/dt in the shared source inductance also pushes the gate (common-source inductance feedback).
- **Symptoms on the bench:** higher switching loss than predicted, a current bump at the other switch's turn-on, or a temperature rise in the "off" switch. Measure V_GS at the module pins with an isolated probe (T16.13).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**C_GD × dv/dt pumps the gate. Fight it three ways: negative bias, Miller clamp, Kelvin source.**" The divider limit `V × C_GD/C_GS` is the worst case.

* **5. Circuit Diagram:** ![KiCad schematic for Question 8](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_8.svg)
KiCad source: `schematics/kicad/q16_8.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: die gate voltage of the OFF switch during a 50 V/ns drain edge, four drive cases](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_8.png)

**Key points (from the simulation):**

- C_GD × dv/dt = **3 A** into the gate; the gate rises **4.44 V** with 10 Ω and **2.75 V** with a 0.3 Ω clamp.
- 0 V off: peak **4.44 V** (10 Ω) and **2.75 V** (clamp), both above a 1.8 V hot threshold.
- −4 V off: peak **0.44 V** (10 Ω) and **−1.25 V** (clamp + negative bias), safe.
- The internal 1 Ω of the module limits what any external clamp can do.

## Question 9: Your desaturation (DESAT) protection uses a 500 µA charging current, a 9 V threshold, 1 kΩ and a high-voltage diode to the drain. On the first prototype it trips at every turn-on. With which blanking capacitor (47, 100 or 220 pF) do you avoid false trips and still catch a short circuit within the SiC module's 2–3 µs withstand time?

* **Source & Skill Tag:** [1] §12.7.3 Gate driver optocouplers (DESAT-protected drivers); §3.5.4 Power switching cautions | Lab Debugging & Bring-Up
* **1. Direct Answer:**
DESAT protection checks V_DS while the switch is **on**. With the switch on, the diode conducts and the DESAT pin sits at `V_DS + V_F + I × R` (a few volts). In a short circuit, the current is so large that V_DS stays high, the diode blocks, and the internal 500 µA charges the **blanking capacitor** up to the 9 V threshold. The blanking time `t = C × 9 V/500 µA` has to cover the **normal** turn-on, while V_DS is still falling: **0.85 µs** for 47 pF, **1.80 µs** for 100 pF, **3.96 µs** for 220 pF (simulated; theory 0.846 / 1.800 / 3.960 µs). In this prototype V_DS has a slow tail and is still tens of volts after 0.85 µs, so **47 pF gives a false trip** at every turn-on. **100 pF** rides through the normal turn-on (the pin settles at 3.7 V) and catches a short at **1.80 µs**. **220 pF** is too slow: 3.96 µs, plus the driver's filter and soft turn-off, is beyond what a SiC die survives. Answer: **100 pF**. Also fix the cause of the slow tail if you can.

* **2. Step-by-Step Calculation:**
1. Blanking: `t_blank = C × V_th/I_chg = C × 9 V/500 µA = C × 18 µs/nF`.
2. 47 pF → **0.846 µs**; 100 pF → **1.800 µs**; 220 pF → **3.960 µs** (simulated 0.848 / 1.801 / 3.961 µs).
3. Normal on-state DESAT level: `V_DS + V_F + I × R = 2.5 + 0.7 + 0.5 mA × 1 kΩ = 3.7 V` (simulated, dashed curves), 5.3 V below the threshold.
4. Short-circuit budget for SiC: about 2–3 µs total. Spend `1.8 µs` (detect) + about 0.2 µs (driver filter) + about 0.5–1 µs (soft turn-off) ≈ **2.5–3 µs**. Only 100 pF fits.
5. False-trip check: during the normal turn-on the tail lasts about 1.2 µs. 47 pF trips at 0.85 µs (inside the tail), 100 pF at 1.8 µs (after it).
6. Margin: the threshold can be shifted with a Zener in series (lower trip V_DS) or a resistor divider; the blanking then changes too.

* **3. Tricky Points Top Companies Ask:**
- **SiC vs IGBT:** IGBTs desaturate clearly and survive about 10 µs; SiC MOSFETs have no real "desaturation", V_DS just rises linearly with current, and they survive only 2–3 µs. Some designs use **shunt or Rogowski over-current** sensing instead of DESAT for SiC.
- **Soft turn-off:** after a fault, the driver turns the gate off slowly (e.g. via a higher-resistance path) to limit L × di/dt overshoot at many times the rated current. A hard turn-off at fault current can destroy the module by avalanche.
- **Noise on the DESAT pin:** the HV diode's capacitance couples the switch-node dv/dt into the pin. The 1 kΩ, a fast diode with low capacitance, and a Schottky clamp to the driver's VCC/GND keep it in range.
- **Bench test without destroying parts:** do it at low bus voltage first, then a controlled short at full voltage with a series inductor (hard short and fault-under-load cases), and measure the actual reaction time with a scope on the DESAT pin.
- **What to report to the controller:** the fault pin (FLT) is latched and goes back through the isolation barrier. The MCU must read it and move the inverter to a safe state (T16.11).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**t_blank = C × 9 V/0.5 mA ≈ 18 ns per pF.**" It must be longer than the slowest normal turn-on and shorter than the short-circuit withstand time minus the soft turn-off.

* **5. Circuit Diagram:** ![KiCad schematic for Question 9](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_9.svg)
KiCad source: `schematics/kicad/q16_9.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: V_DS and DESAT-pin voltage for a normal turn-on and a hard short circuit with three blanking capacitors](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_9.png)

**Key points (from the simulation):**

- Blanking times **0.85 / 1.80 / 3.96 µs** for 47 / 100 / 220 pF, exactly C × 9 V/500 µA.
- Normal turn-on: the pin settles at **3.7 V**, but 47 pF crosses 9 V at 0.85 µs while V_DS is still in its tail, a **false trip**.
- Short circuit: 100 pF detects at **1.80 µs**, inside the SiC budget; 220 pF needs **3.96 µs**, too late.
- The upper limit (the pin clamps to VCC) is reached only after the trip.

## Question 10: The isolated gate driver of an 800 V inverter has 12 pF from primary to secondary. What common-mode current flows through the barrier at 50 and 100 V/ns, what does it do to the logic ground, and how would a 2 pF barrier change it? How do you lay out around it?

* **Source & Skill Tag:** [1] §12.7.3 Gate driver optocouplers (common-mode transient immunity); §3.5.4 Power switching cautions | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
Every isolation barrier is also a small capacitor. When the switch node jumps by 800 V, a current `i = C_barrier × dv/dt` flows from the high-voltage side, through the barrier, into the low-voltage ground, and back through whatever path it finds: chassis, Y-capacitors, the MCU's ground. With **12 pF at 100 V/ns** that is **1.2 A** (simulated peak **1.29 A**, with ringing); at 50 V/ns **0.62 A**; and a **2 pF** barrier at 100 V/ns gives only **0.21 A**. With 10 nH + 0.5 Ω in the return, the logic ground bounces by **5.96 V** in the worst case, enough to corrupt SPI, PWM inputs or ADC readings, and **1.49 V** / **0.96 V** in the other cases. So choose drivers **and their isolated DC-DC supplies** with low barrier capacitance (the DC-DC transformer is often the larger part, 10–20 pF). Make sure the drivers are rated for the dv/dt: **CMTI ≥ 100–150 kV/µs**. Give the current a short, intended return path back to the high-voltage side instead of letting it cross the logic board.

* **2. Step-by-Step Calculation:**
1. Average dv/dt for an 800 V edge in 16 ns: `50 V/ns`; in 8 ns: `100 V/ns` (= 100 kV/µs).
2. Barrier current: `12 pF × 100 V/ns = 1.2 A`; `12 pF × 50 V/ns = 0.6 A`; `2 pF × 100 V/ns = 0.2 A`. Simulated peaks **1.29 / 0.62 / 0.21 A**; the extra comes from ringing.
3. Ringing frequency of the return path: `1/(2π√(10 nH × 12 pF)) = 459 MHz`, the fast oscillation in the plot.
4. Ground bounce, inductive part: `L × di/dt`. The current rises in about 1–2 ns, so `10 nH × 1.2 A/1.5 ns ≈ 8 V` order of magnitude; simulated peak **5.96 V**.
5. Resistive part only: `1.2 A × 0.5 Ω = 0.6 V`. The inductance dominates; a wide plane matters more than thick copper.
6. Per inverter: six drivers + six DC-DCs switch together on each edge, so the total common-mode current can be several amperes.

* **3. Tricky Points Top Companies Ask:**
- **CMTI** (common-mode transient immunity) is the dv/dt the driver tolerates without corrupting its output. Datasheets give a minimum; test at your real dv/dt with margin. A CMTI failure looks like a missing or extra gate pulse, a classic cause of random shoot-through.
- **Split the board into zones:** high-voltage side, isolated driver islands, low-voltage logic. Keep creepage (T16.7), and do not run logic traces under the driver's high-voltage side.
- **Y-capacitors and chassis:** a small, well-placed capacitance from each isolated ground to the chassis gives the current a local return. Too much Y-capacitance raises touch current and leakage limits.
- **Isolated DC-DC selection:** low interwinding capacitance (< 5 pF) transformers, or split-bobbin ones, are worth their cost. Look for "ultra-low coupling" parts specified for traction drives.
- **Debug:** a common-mode current probe on the LV harness or a Rogowski around the driver's DC-DC input shows the spikes. Correlate them with the switch-node edges (T16.12, T16.13).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**1 pF × 100 V/ns = 100 mA.**" Every picofarad across the barrier is 0.1 A at SiC edge rates.

* **5. Circuit Diagram:** ![KiCad schematic for Question 10](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_10.svg)
KiCad source: `schematics/kicad/q16_10.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: switch-node edges, barrier current and logic-ground bounce for three barrier/dv/dt cases](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_10.png)

**Key points (from the simulation):**

- Barrier current **1.29 A** (12 pF, 100 V/ns), **0.62 A** (12 pF, 50 V/ns), **0.21 A** (2 pF, 100 V/ns), close to C × dv/dt.
- Logic-ground bounce **5.96 V** peak in the worst case, through only 10 nH + 0.5 Ω.
- The return path rings at about **460 MHz** (10 nH with 12 pF), an EMC source in itself.
- Halving dv/dt halves the current; a 6× smaller barrier capacitance cuts it 6×.

## Topic reference — T16.2: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §3.5.1 | High impedance, thermal stability | 187–191 | Q16.6 |
| §3.5.2 | Power MOSFET switching parameters | 192 | Q16.6 |
| §3.5.3 | Power switching from logic levels | 192–196 | Q16.7 |
| §3.5.4 | Power switching cautions | 196–201 | Q16.8, Q16.9, Q16.10 |
| §3.5.6 | Some power MOSFET circuit examples | 202–207 | Q16.7 |
| §3.5.7 | IGBTs and other power semiconductors | 207–208 | Q16.8 |
| §12.7.3 | III: Gate driver optocouplers | 846–847 | Q16.9, Q16.10 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T16.3 DC-Link Capacitor: Ripple Current, Voltage Ripple, ESR Heating, Bus Inductance and Precharge

## Question 11: A 400 V three-phase inverter drives 200 A rms per phase at m = 0.9 and cos φ = 0.9. What RMS ripple current must the DC-link capacitor carry, how does it change with modulation index, and why is the battery not carrying it?

* **Source & Skill Tag:** [1] §9.5.3 dc components (filter-capacitor ripple current and ESR); §9.9 Inverters and switching amplifiers | Power Electronics & BMS
* **1. Direct Answer:**
Each leg connects a phase current to the DC bus only while its upper switch is on. So the inverter's input current is a train of PWM-rate pulses whose **average** is the DC power current, **170.9 A** here (68 kW/400 V). The battery cable has inductance, so it only supplies that average (plus **6.5 A rms** of residual ripple). The **capacitor supplies everything else**: the pulse current minus the average. Simulated: **115.7 A rms** of capacitor current for **198.6 A rms** per phase, a ratio of **0.583**. The standard formula for sine-triangle PWM, `I_C = I_ph × √(2M[√3/(4π) + (√3/π − 9M/16)cos²φ])`, gives **0.560**; the simulation is 4 % higher because the phase current also has PWM ripple. The ratio is flat and close to its maximum (about **0.6–0.65**) over most of the range: **0.597** at m = 0.45. Design rule: **size the DC-link capacitor for about 0.6 × the phase rms current**, at the worst operating point, at the switching-frequency sidebands. This is why traction inverters use film capacitors: electrolytics cannot carry 100+ A rms in a sensible volume.

* **2. Step-by-Step Calculation:**
1. Phase voltage: `V_ph = m × V_DC/2 / √2 = 0.9 × 200/√2 = 127.3 V rms`.
2. Power: `P = 3 × 127.3 V × 198.6 A × 0.9 = 68.3 kW` → `I_DC = 68.3 kW/400 V = 170.7 A` (simulated **170.9 A**).
3. Formula at m = 0.9, cos φ = 0.9: `√3/(4π) = 0.138`, `(√3/π − 9×0.9/16) × 0.81 = (0.551 − 0.506) × 0.81 = 0.036`, so `k = √(1.8 × 0.174) = 0.560`.
4. Capacitor current: `0.560 × 198.6 = 111 A` (formula) vs **115.7 A** (simulated, includes the phase-current PWM ripple).
5. At m = 0.45 (same load, half the current): formula **0.584**, simulated **0.597** → **59.5 A rms** for 99.6 A.
6. Battery-side ripple: only **6.5 A rms** gets through the 5 µH cable at 10 kHz; the capacitor is the low-impedance path.

* **3. Tricky Points Top Companies Ask:**
- **Worst case is not always full power:** the ratio peaks near m ≈ 0.6, and the absolute current is largest at high phase current. Check stall/low speed (high current, low m) and peak power.
- **Frequency content:** the ripple sits at f_sw and 2·f_sw sidebands (10–20 kHz here). Use the capacitor's ESR **at those frequencies** and at temperature, not the 100 Hz value.
- **Discontinuous PWM** and other modulation schemes change the ripple by ±10–20 %. Re-check if software changes the modulation.
- **Interleaving two inverters** (dual motor or dual three-phase windings) on one DC link with a phase shift can cut the capacitor current a lot. It is a system-level lever.
- **Who provides the ripple matters for the battery:** the residual ripple heats the battery and its cable, and it is an EMC source. Specify the allowed battery-side ripple in the requirements.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**DC-link capacitor rms ≈ 0.6 × phase rms.**" The battery delivers the average; the capacitor delivers the chopping.

* **5. Circuit Diagram:** ![KiCad schematic for Question 11](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_11.svg)
KiCad source: `schematics/kicad/q16_11.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: capacitor and battery current, and the capacitor-to-phase current ratio versus modulation index](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_11.png)

**Key points (from the simulation):**

- Capacitor ripple current **115.7 A rms** for **198.6 A rms** per phase at m = 0.9 (ratio **0.583**).
- The formula gives **0.560**; the extra 4 % is the phase-current PWM ripple the formula ignores.
- At m = 0.45 the ratio is **0.597**: the ratio is almost flat from m = 0.3 to 1.
- Battery current **170.9 A** average with only **6.5 A rms** ripple: the cable inductance pushes the ripple into the capacitor.

## Question 12: For the same inverter (m = 0.9, 201 A rms per phase, 10 kHz) with a 5 µH battery cable, what DC-link voltage ripple do 100, 300 and 1000 µF give, and why does the smallest capacitor behave much worse than a simple estimate predicts?

* **Source & Skill Tag:** [1] §1.6.3 Power-supply filtering (ripple = I/(f·C)); §1.4.1 Capacitors | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Within one PWM period the capacitor gives charge when the pulses exceed the average current and takes it back when they fall below. The worst charge swing is about `I_pk × T_sw/4`, so the ripple is bounded by **`ΔV ≈ I_pk/(4·C·f_sw)`**: 70 V, 23 V and 7 V for 100, 300 and 1000 µF. Simulated: **83.6 V**, **19.0 V** and **5.2 V** pk-pk. The 300 and 1000 µF results are below the bound, as expected. The 100 µF case is **worse** than the bound because the 5 µH cable and 100 µF form a resonant circuit at **7.1 kHz**, close to the 10 kHz switching frequency. The ripple current then **circulates between the battery and the capacitor**: the battery ripple rises to **57.5 A rms** (vs 3.1 A with 1000 µF) and the capacitor's own current rises to **153 A rms**. Rules: choose C for both ΔV **and** ripple current, keep the cable–capacitor resonance well below f_sw (and away from 2·f_sw and its sidebands), and add damping if it cannot be avoided.

* **2. Step-by-Step Calculation:**
1. Peak phase current: `201 × √2 = 284 A`. Bound: `ΔV ≈ I_pk/(4 C f_sw)`.
2. 1000 µF: `284/(4 × 1 mF × 10 kHz) = 7.1 V` → simulated **5.2 V** pk-pk (1.3 % of 400 V).
3. 300 µF: `23.7 V` → simulated **19.0 V**.
4. 100 µF: `71 V` → simulated **83.6 V**, above the bound because of resonance.
5. Resonance: `f_r = 1/(2π√(5 µH × C))` = **7.1 kHz** (100 µF), **4.1 kHz** (300 µF), **2.3 kHz** (1000 µF).
6. Battery ripple: **57.5 / 11.6 / 3.1 A rms**; capacitor ripple: **153 / 119 / 113 A rms** (the 113 A of Q16.11 is the minimum, reached when the capacitor is stiff).

* **3. Tricky Points Top Companies Ask:**
- **ΔV is rarely what sizes a film DC link:** the ripple current rating, the ESL and the overvoltage at load dump or regen usually do. Calculate all of them, then take the largest C.
- **Battery impedance is not just cable inductance:** the battery's own impedance, the EMC filter and other loads on the HV bus (DC-DC, compressor, heater) each add resonances. Do an impedance sweep of the whole HV bus.
- **Voltage ripple sets current-control quality:** the PWM duty assumes a constant V_DC. Measure V_DC every PWM period and compensate, or the phase currents carry the ripple's frequencies.
- **Film capacitors self-heal but lose capacitance** over life (a few % per 10 000 h at high stress). Size for the end-of-life C.
- **Overvoltage at regenerative braking or contactor opening** under load: the energy `½ L_cable I²` and the motor's back-EMF go into C. That transient often sets the voltage rating.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**ΔV ≤ I_pk/(4 C f_sw), as long as the cable resonance stays below f_sw/2.**" If f_r is near f_sw, the battery and the capacitor play ping-pong with the ripple.

* **5. Circuit Diagram:** ![KiCad schematic for Question 12](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_12.svg)
KiCad source: `schematics/kicad/q16_12.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: DC-link voltage and battery current with 100, 300 and 1000 µF](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_12.png)

**Key points (from the simulation):**

- DC-link ripple **83.6 V / 19.0 V / 5.2 V** pk-pk for **100 / 300 / 1000 µF**.
- The bound I_pk/(4 C f_sw) holds for 300 and 1000 µF; 100 µF exceeds it.
- 100 µF with 5 µH resonates at **7.1 kHz**, near f_sw: battery ripple **57.5 A rms**, capacitor current **153 A rms**.
- With 1000 µF the battery sees only **3.1 A rms** and the capacitor its minimum **113 A rms**.

## Question 13: A film DC-link capacitor carries 113 A rms continuously, with 250 A rms for 60 s during a boost. Its hot spot is linked to the 65 °C coolant through 0.8 K/W + 1.2 K/W (heat capacities 100 J/K and 800 J/K). Compare ESR = 1 mΩ and 2 mΩ against a 105 °C hot-spot limit.

* **Source & Skill Tag:** [1] §9.5.3 dc components (capacitor ripple-current rating, ESR heating); §1.4.1 Capacitors | Power Electronics & BMS
* **1. Direct Answer:**
The ripple current heats the capacitor through its ESR: `P = I_rms² × ESR`. At 113 A that is **12.8 W** with 1 mΩ and **25.5 W** with 2 mΩ. The steady hot spot is `T_coolant + P × R_th` = 65 + 12.8 × 2.0 = **90.5 °C** (1 mΩ, OK) and 65 + 25.5 × 2.0 = **116.1 °C** (2 mΩ, 11 K **above the limit**). The thermal time constant is long (the case takes tens of minutes), so the boost is mostly absorbed by the small inner heat capacity: with 1 mΩ the 60 s boost at 250 A (62.5 W) lifts the hot spot to **108.6 °C**, slightly over 105 °C for a short time. With 2 mΩ it reaches **152.1 °C**: the capacitor would be destroyed. The datasheet ripple-current rating is exactly this calculation, done at the manufacturer's coolant temperature: **re-do it at your coolant temperature, your frequency's ESR and your mission profile.**

* **2. Step-by-Step Calculation:**
1. Loss: `113² × 1 mΩ = 12.8 W`; `113² × 2 mΩ = 25.5 W`.
2. Steady state: `ΔT = P × (0.8 + 1.2) K/W` → `65 + 25.5 = 90.5 °C` and `65 + 51.1 = 116.1 °C` (simulated **90.7** and **116.4 °C** at 50 min).
3. Time constants: inner node `0.8 K/W × 100 J/K = 80 s`; whole capacitor `≈ 2.0 K/W × 900 J/K ≈ 30 min`. After 30 min the hot spot is still rising: **87.1 / 109.3 °C**.
4. Boost: `250² × 1 mΩ = 62.5 W` (5× the continuous loss). In 60 s the inner node rises almost to its new local steady state, `(62.5 − 12.8) W × 0.8 K/W ≈ 40 K` × (1 − e^(−60/80)) ≈ 21 K → **108.6 °C** simulated.
5. With 2 mΩ: 125 W during the boost → **152.1 °C**.
6. Allowed continuous current for 105 °C with 1 mΩ: `√((105 − 65)/(2.0 × 1 mΩ)) = 141 A rms`.

* **3. Tricky Points Top Companies Ask:**
- **ESR is frequency- and temperature-dependent:** film capacitor ESR includes the dielectric loss (tan δ), which grows with frequency. Use the ESR at f_sw, 2·f_sw and their sidebands, weighted by the ripple spectrum.
- **Lifetime falls steeply with hot-spot temperature and voltage:** manufacturers give life curves; a common approximation is that life halves for every 7–10 K hotter. A 10 K margin can be worth years.
- **Busbar heat adds to the capacitor:** the DC busbars carry hundreds of amperes and are often bolted to the capacitor terminals. Include their loss and the IGBT/SiC module's heat in the thermal model.
- **Mission profile, not a single point:** run the thermal model over the drive cycle (WLTP, towing uphill, repeated launches). The worst case is often a long climb followed by a boost.
- **Validate it:** a thermocouple inside a sample capacitor (the manufacturer can embed one) at the hot spot, with real ripple current, is the standard proof (T16.9, T16.13).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Hot spot = coolant + I² × ESR × R_th.**" Short boosts heat only the small inner mass; long climbs heat everything.

* **5. Circuit Diagram:** ![KiCad schematic for Question 13](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_13.svg)
KiCad source: `schematics/kicad/q16_13.kicad_sch`

* **6. Circuit Waveform:** ![Simscape thermal model: ripple-current profile and capacitor hot-spot temperature for ESR 1 mΩ and 2 mΩ](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_13.png)

**Key points (from the simulation):**

- Continuous loss **12.8 W** (1 mΩ) vs **25.5 W** (2 mΩ); steady hot spot **90.7 °C** vs **116.4 °C**.
- The 2 mΩ part already passes the **105 °C** limit after about 22 minutes of continuous driving.
- A 60 s boost at 250 A adds about 21 K with 1 mΩ (**108.6 °C**) and about 43 K with 2 mΩ (**152.1 °C**).
- The thermal time constant of tens of minutes means short tests on the bench underestimate the hot spot.

## Question 14: An 800 V / 200 A SiC leg has 30 nH of busbar inductance to the DC-link capacitor and 5 nH inside the module. What turn-off overshoot do you get, how much does a 0.47 µF film snubber capacitor on the module terminals help, and why does it need damping?

* **Source & Skill Tag:** [1] §9.6.13 Bridge converters (snubbers); §3.5.4 Power switching cautions (inductive overshoot) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
At turn-off, all the inductance between the switch and the nearest stiff capacitor sees the full di/dt: `ΔV = L × di/dt`. With **35 nH** (busbar + module) the drain peaks at **1115 V**, only 85 V below the 1200 V rating. A **snubber capacitor** on the module terminals gives the commutation current a local, short path, so the loop shrinks to the module's 5 nH plus the capacitor's ESL (about 3 nH). The peak falls to **911 V**. But the busbar inductance and the snubber capacitor now form an LC tank at **1.34 MHz**, which the turn-off excites: it rings with **44 V** of amplitude for microseconds, an EMC source and extra stress. Adding damping (a resistor or a lossy capacitor) of about `√(L_bus/C_sn)` = **0.25 Ω** cuts the ring to **0.8 V** and still holds the peak at **908 V**. The best fix of all is a **low-inductance laminated busbar** and a DC-link capacitor with low ESL mounted right at the module.

* **2. Step-by-Step Calculation:**
1. Edge rate (same switch as Q16.3): about 4.2 A/ns at 200 A.
2. No snubber: `35 nH × 4.2 A/ns ≈ 150 V` over the bus plus the edge's own swing → simulated **1115 V** (Q16.3: 20 nH gave 1005 V).
3. With the snubber: the loop is about `5 + 3 = 8 nH` → simulated **911 V** (Q16.3: 5 nH gave 878 V).
4. Tank: `f = 1/(2π√(30 nH × 0.47 µF)) = 1.34 MHz`, `Z0 = √(30 nH/0.47 µF) = 0.25 Ω`.
5. Ring amplitude 1–3 µs after turn-off: **10 V** (no snubber, at the 35 nH/Coss frequency), **44 V** (undamped snubber), **0.8 V** (snubber + 0.25 Ω).
6. Damping-resistor energy: about `½ L_bus I² = ½ × 30 nH × 200² = 0.6 mJ` per edge → about **12 W** at 20 kHz. Size the resistor (or the lossy capacitor) for that.

* **3. Tricky Points Top Companies Ask:**
- **The snubber does not remove the busbar inductance,** it decouples it. The busbar's energy still has to go somewhere: into the tank, then into the damping.
- **Laminated busbars:** plus and minus plates a fraction of a millimetre apart, with overlapping area, give a few nH. Every gap, standoff and terminal adds inductance; measure it with a double-pulse test (T16.13) from the overshoot.
- **Capacitor ESL matters as much as C:** multiple small low-ESL film or ceramic capacitors in parallel at the module can beat one large one.
- **Too much snubber C:** the tank's frequency falls into the range of the gate-drive and current-loop bandwidth or near f_sw. Keep it high (MHz) and well damped.
- **Overshoot also depends on gate resistance and temperature:** check the worst case at the highest current (a short circuit turn-off is the worst, T16.2 Q16.9) and at cold temperature, where SiC switches fastest.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Every nH × 4 A/ns = 4 V.**" A snubber capacitor shortens the loop; a resistor of √(L/C) stops the ringing.

* **5. Circuit Diagram:** ![KiCad schematic for Question 14](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_14.svg)
KiCad source: `schematics/kicad/q16_14.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: V_DS at turn-off without a snubber, with a film snubber, and with a damped snubber](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_14.png)

**Key points (from the simulation):**

- Peak V_DS **1115 V** with 35 nH, **911 V** with a 0.47 µF snubber, **908 V** with the damped snubber.
- The undamped snubber rings at **1.34 MHz** with **44 V** amplitude for microseconds.
- A **0.25 Ω** (= √(L/C)) damping resistor cuts the ring to **0.8 V**.
- The peak voltage is set by the loop that is left: module plus snubber ESL.

## Question 15: An 800 V battery charges a 500 µF DC link through a 50 Ω precharge resistor before the main contactor closes. What precharge current and time do you get, what happens if the main contactor closes after only 10 ms, and how do you discharge the link safely at key-off?

* **Source & Skill Tag:** [1] §1.4.2 RC circuits: V and I versus time; §9.7.1 The ac-to-dc input stage (inrush limiting); §9.5.3 dc components (bleeder resistors) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
An empty DC-link capacitor is a short circuit. Closing the main contactor directly onto it would draw thousands of amperes, limited only by the cable resistance and inductance, and could **weld the contactor**. So a **precharge** path closes first: 50 Ω in series charges the 500 µF with **τ = RC = 25 ms**, starting at **16 A** (800 V/50 Ω). After about 5τ = **125 ms** the link is at **794 V**, and closing the main contactor gives only a **95 A** blip. Closing too early, at 10 ms (only **264 V**), puts 536 V across 20 mΩ and 1 µH: an **8.7 kA** inrush. Software therefore closes the main contactor only when the measured V_DC is within a few percent of the battery voltage, not after a fixed time. At key-off, the contactors open and the link has to be discharged: an **active discharge** (30 Ω here) gets below **60 V in 38.9 ms**. A **passive bleeder** (82 kΩ) is the backup if the active path fails: 106 s to 60 V, at the cost of **7.8 W** of continuous loss while driving.

* **2. Step-by-Step Calculation:**
1. Precharge: `I0 = 800/50 = 16 A` (simulated **16.1 A**), `τ = 50 × 500 µF = 25 ms`.
2. At 5τ: `V = 800 × (1 − e⁻⁵) = 794.6 V` (simulated **794.1 V**). Residual 5.9 V across `Z0 = √(1 µH/500 µF) = 44.7 mΩ` → about 130 A undamped, **95 A** simulated with the 20 mΩ damping.
3. At 10 ms: `V = 800 × (1 − e^(−0.4)) = 263.7 V`. Step: 536 V → `536/0.0447 ≈ 12 kA` undamped, `ζ = 20 mΩ/(2 × 44.7 mΩ) = 0.22`, peak ≈ 0.7 × 12 kA → simulated **8.7 kA**.
4. Precharge resistor energy per key-on = energy stored: `½ × 500 µF × 800² = 160 J`, delivered in about 100 ms. Choose a pulse-rated resistor.
5. Active discharge to 60 V: `t = 30 Ω × 500 µF × ln(800/60) = 38.9 ms` (simulated **38.9 ms**). Peak power 21 kW for milliseconds: pulse rating again.
6. Passive bleeder: `τ = 82 kΩ × 500 µF = 41 s`, `t(60 V) = 41 × ln(13.3) = 106 s`; loss `800²/82 kΩ = 7.8 W`, all the time the vehicle is on.

* **3. Tricky Points Top Companies Ask:**
- **Precharge into a fault:** if the DC link is shorted (failed module, crushed cable), the precharge resistor sees 800²/50 = **12.8 kW** forever. The controller must time out (e.g. if V_DC has not reached 90–95 % in 3–5τ) and open the contactor. That timeout is a safety requirement.
- **Discharge time requirements:** OEM specifications, derived from electrical-safety standards (ISO 6469-3, UN ECE R100), typically ask for the DC link below 60 V within a few seconds after key-off or a crash, with a passive path as backup. Check the exact numbers in your requirements.
- **Measure both sides of the contactor:** comparing V_battery and V_DC-link detects welded contactors (V_DC stays up when it should fall) and failed precharge. This is a standard diagnostic (T16.11).
- **Other loads on the bus slow the precharge:** DC-DC converters and heaters that start early draw current through 50 Ω and stop V_DC short of 95 %. Hold them off until the main contactor is closed.
- **Bench safety:** never trust a "discharged" link without measuring it. Use a CAT-rated meter, wait the required time, and check again (T16.13).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Close the main contactor at ≥ 95 % of V_battery (≥ 3–5τ), never on a timer alone.**" The precharge resistor absorbs ½CV² every key-on.

* **5. Circuit Diagram:** ![KiCad schematic for Question 15](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_15.svg)
KiCad source: `schematics/kicad/q16_15.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: DC-link voltage and battery current for correct and premature main-contactor closing, followed by active discharge](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_15.png)

**Key points (from the simulation):**

- Precharge starts at **16.1 A** and charges with **τ = 25 ms**; at 125 ms the link is at **794 V**.
- Closing the main contactor at 5τ: **95 A** blip. At 10 ms (**264 V**): **8.7 kA** inrush, enough to weld contacts.
- Active discharge (30 Ω): **below 60 V in 38.9 ms**.
- Passive 82 kΩ bleeder: 106 s to 60 V, **7.8 W** of continuous loss.

## Topic reference — T16.3: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.4.1 | Capacitors | 18–21 | Q16.12, Q16.13 |
| §1.4.2 | RC circuits: V and I versus time | 21–25 | Q16.15 |
| §1.6.3 | Power-supply filtering | 32–33 | Q16.12 |
| §3.5.4 | Power switching cautions | 196–201 | Q16.14 |
| §9.5.3 | dc components | 633–634 | Q16.11, Q16.13, Q16.15 |
| §9.6.13 | Bridge converters | 659–660 | Q16.14 |
| §9.7.1 | The ac-to-dc input stage | 660–662 | Q16.15 |
| §9.9 | Inverters and switching amplifiers | 673–674 | Q16.11 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T16.4 Phase-Current and Bus-Voltage Sensing: Shunts, Isolated Amplifiers and PWM-Synchronous Sampling

## Question 16: A 0.5 mΩ shunt in the low-side source of an inverter leg carries 150 A pulses that switch at 2 A/ns. Why does a non-Kelvin connection read 50 % high and spike to 7 V, and how does an RC filter matched to the shunt's ESL fix the remaining 1 V spike?

* **Source & Skill Tag:** [1] §4.8.3 Load-current-sensing circuit; §5.14.2 Difference amplifier applications (4-wire, Kelvin-connected sense resistor) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
A shunt is not a pure resistor. It has **ESL** (about 0.5 nH for a low-inductance metal-strip part), and the copper between its pads and a careless sense point adds more resistance and inductance. **Kelvin (4-wire) connection:** the sense traces leave from the shunt's own sense pads and carry no load current, so they see only the shunt. A non-Kelvin tap reads the shunt **plus** 0.25 mΩ of copper: **112.5 mV instead of 75 mV (+50 %)**, and the 3.5 nH loop gives a **7.1 V spike** at 2 A/ns. With a Kelvin connection, only the shunt's own ESL is left: **L·di/dt = 1.07 V**, still 14× the signal. Because the shunt impedance is `R(1 + sL/R)`, an RC filter with **RC = L/R** (1 µs here) cancels it exactly. The simulated output matches `i × R` within **0.04 mV**. A "normal" anti-alias RC of 0.1 µs leaves a **550 mV** overshoot.

* **2. Step-by-Step Calculation:**
1. Signal: `150 A × 0.5 mΩ = 75 mV`. Power at 150 A dc: `150² × 0.5 mΩ = 11 W`, so for a phase shunt at 200 A rms you would choose about 0.1 mΩ (4 W) and a ±50 mV isolated amplifier.
2. Kelvin spike: `0.5 nH × 2 A/ns = 1.0 V` (+75 mV) → simulated **1.07 V**.
3. Non-Kelvin: `(0.5 + 3) nH × 2 A/ns = 7 V` → simulated **7.11 V**; dc `150 × (0.5 + 0.25) mΩ = 112.5 mV` (+50 %).
4. Matched filter: `τ = L/R = 0.5 nH / 0.5 mΩ = 1 µs` → `R = 100 Ω, C = 10 nF`. Output = `i·R` exactly (error **0.04 mV**).
5. Mismatched filter (`τ = 0.1 µs`): the 1 V spike is only partly integrated → **550 mV** overshoot, decaying in about 0.5 µs.
6. Non-Kelvin path through the 1 µs filter: its L/R is `3.5 nH / 0.75 mΩ = 4.7 µs`, which is not matched, so it shows a slow tail and still settles to the **+50 %** wrong value (113.9 mV at 6.5 µs).

* **3. Tricky Points Top Companies Ask:**
- **Kelvin is a layout decision, not a part choice:** a 4-terminal shunt laid out with the sense traces joining the power copper 2 mm away is a 2-terminal shunt again. Take the sense pads straight out, inside the shunt footprint.
- **Route the sense pair tight and away from the switch node:** loop area picks up magnetic field from the commutation loop (T16.3). Twist or overlay the two traces on adjacent layers, and filter differentially at the amplifier.
- **ESL compensation drifts:** shunt R has a low TCR, but the copper and the ESL do not track. Match L/R at the operating temperature, or use a shunt with ESL low enough that a plain anti-alias filter is good enough.
- **Common-mode filter components must match:** a differential RC filter with ±10 % capacitors turns common-mode dv/dt into a differential error. Use one differential capacitor that is larger than the two common-mode capacitors.
- **Thermal EMF:** at tens of millivolts full scale, the thermocouple voltage from a hot shunt and copper/alloy junctions (µV/K) and the amplifier offset matter. Calibrate the offset at zero current.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Kelvin removes the copper; RC = L/R removes the ESL.**" Every nH at 2 A/ns is 2 V, against a signal of tens of mV.

* **5. Circuit Diagram:** ![KiCad schematic for Question 16](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_16.svg)
KiCad source: `schematics/kicad/q16_16.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: shunt current, raw Kelvin and non-Kelvin sense voltage, and the filtered outputs](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_16.png)

**Key points (from the simulation):**

- Non-Kelvin: **7.1 V** spike and **+50 %** dc error (copper in the measurement path).
- Kelvin, raw: **1.07 V** spike from 0.5 nH of shunt ESL on a 75 mV signal.
- Kelvin + RC = L/R = 1 µs: output equals `i × R` within **0.04 mV**.
- Kelvin + RC = 0.1 µs: **550 mV** overshoot, so a filter that is not matched does not fix ESL.

## Question 17: An 800 V DC link is measured through 4 MΩ + 10 kΩ into an isolated amplifier with a 0–2 V input. What does 0.25 pF of stray capacitance across the top resistor do to a fast bus step, what does a 1 nF filter capacitor change, and how do you make the divider flat?

* **Source & Skill Tag:** [1] §1.4.2 RC circuits: V and I versus time; §O.1.5 Probes (the compensated 10× divider); §5.5 A precision-design error budget | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
At dc, the divider ratio is set by resistors: `10 k / 4.01 M = 1/401` → **1.995 V at 800 V**. At high frequency it is set by **capacitors**: the stray across the top resistor and the capacitance at the bottom node. With only 10 pF (amplifier input) at the bottom, the HF ratio is `0.25/10.25 = 1/41`, ten times the dc ratio. A 400 V step in 1 µs then overshoots to **2.9 V**, outside the 0–2 V input range, and settles in 1.4 µs. Adding **1 nF** at the bottom makes the stray negligible and filters noise, but it gives a **τ = 10 µs** lag (16 kHz bandwidth): the reading takes **38 µs** to come within 1 %. That is fine for control and too slow for fast overvoltage protection. Adding **2.5 pF** across the top so that **R_t·C_t = R_b·C_b** makes the divider **flat at all frequencies**, the same compensation as a 10× scope probe. It then tracks the step within 1 % in **0.97 µs**, which is the 1 µs ramp itself.

* **2. Step-by-Step Calculation:**
1. Ratio: `10 kΩ / (4 MΩ + 10 kΩ) = 1/401` → `800 V → 1.995 V`.
2. Dissipation: `800² / 4.01 MΩ = 0.16 W`. Each of four 1 MΩ resistors sees 200 V and 40 mW. Check the resistor's voltage rating (often 150–200 V for a 1206), not only its power.
3. Stray only: `C_t·dV/dt = 0.25 pF × 400 V/µs = 100 µA` into 10 kΩ → +1 V above the 1.995 V target → simulated **2.89 V** peak.
4. 1 nF filter: `τ = R_b·C_b = 10 µs` (`R_t ∥ R_b ≈ R_b`) → `f_-3dB = 16 kHz`; to 1 %: about 4.6τ → simulated **38.5 µs**.
5. Compensated: `C_t = R_b·C_b / R_t = 10 µs / 4 MΩ = 2.5 pF` → flat; simulated **0.97 µs** to 1 %.
6. Error budget: 0.1 % resistors with 25 ppm/K TCR tracking, plus the amplifier's gain error (about ±0.2 %), give roughly ±0.3 % ≈ ±2.4 V at 800 V. Calibrate at end of line if the BMS/inverter V_DC comparison needs better.

* **3. Tricky Points Top Companies Ask:**
- **High-voltage resistors and creepage:** split the top resistor into several in series to meet the voltage rating, creepage distance (pollution degree, CTI) and single-fault safety: one shorted resistor must not put 800 V on the amplifier input.
- **Divider current vs leakage:** a 4 MΩ string draws 200 µA. PCB surface leakage under condensation (100 MΩ paths) is a 2 % error. Conformal coating and guard rings around the high-impedance node help.
- **The bus divider is also an isolation-monitoring path:** its resistance from HV+ (or HV−) to chassis must be counted in the vehicle's insulation-resistance budget. Divide to the HV− rail inside the isolated domain, not to chassis.
- **Input impedance of the amplifier:** isolated voltage amplifiers have a 1 GΩ-class input. Isolated "current" amplifiers (±50 mV, about 20 kΩ input) would load the 10 kΩ node badly. Choose the right part.
- **Fast overvoltage protection:** use a separate, compensated, fast path (comparator) for load-dump/regen overvoltage, and the filtered path for control.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Resistors divide at dc, capacitors divide at HF: make R_t·C_t = R_b·C_b.**" It is the same trick as a 10× scope probe.

* **5. Circuit Diagram:** ![KiCad schematic for Question 17](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_17.svg)
KiCad source: `schematics/kicad/q16_17.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: bus step and amplifier-input voltage for three divider configurations](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_17.png)

**Key points (from the simulation):**

- Stray 0.25 pF + 10 pF input: **2.9 V** overshoot for a 400 V/µs step, beyond the 2 V input range.
- 1 nF filter: clean but slow; **τ = 10 µs**, within 1 % after **38 µs**.
- Compensated (2.5 pF across the top): flat; tracks the bus within 1 % in **0.97 µs**.
- 1/401 ratio, **0.16 W** total, 200 V per resistor.

## Question 18: For the 400 V, m = 0.9, 10 kHz SPWM inverter of Q16.11 (281 A peak phase current, 6 A pk-pk PWM ripple), where should the ADC sample the phase current, and what error do you get if it samples 12.5 µs late or free-runs at 13.7 kHz?

* **Source & Skill Tag:** [1] §13.5.1 Digitizing: aliasing, sampling rate, and sampling depth; §9.9 Inverters and switching amplifiers | Power Electronics & BMS
* **1. Direct Answer:**
The motor inductance turns the PWM voltage into a triangular ripple on top of the sine. With centre-aligned (triangle) PWM, every switch's on-time is **symmetric about the triangle peak and valley**, so at those two instants the ripple current **crosses its average**. Sampling there gives the fundamental directly, with no filter and no delay. Simulated: **0.05 A rms** error on a 281 A peak current (about 0.02 %). Sampling **12.5 µs late** (a wrong ADC trigger offset) gives **1.10 A rms**, up to **2.8 A**. A **free-running** 13.7 kHz ADC is as bad (**1.11 A rms**). Worse, the error **aliases** the 10 kHz ripple down to a few kHz beat frequency, which the current controller treats as real and tries to correct. This is why the PWM timer **triggers the ADC** at the triangle peak (and valley for double-update).

* **2. Step-by-Step Calculation:**
1. Fundamental: simulated **280.9 A peak** (198.6 A rms).
2. Ripple: simulated **6.1 A pk-pk** (with 0.88 mH per phase, 400 V, 10 kHz).
3. At the period centres: error **0.05 A rms**, max **0.17 A**.
4. 12.5 µs late (a quarter of the half period): the sample sits partway up the ripple slope → error **1.10 A rms**, max **2.80 A**, about the ±half ripple.
5. Free-running 13.7 kHz: the samples walk across the ripple → **1.11 A rms**, max **2.81 A**, and the error aliases to `|13.7 − 10| = 3.7 kHz` and its mix products.
6. Double sampling (peak and valley, 20 kHz) halves the delay of the current loop compared with single sampling (10 kHz).

* **3. Tricky Points Top Companies Ask:**
- **The trigger must include the analog delay:** the isolated amplifier and filter delay the signal by 1–3 µs. Move the ADC trigger later by that delay, or the "centre" sample is off-centre (it behaves like the 12.5 µs-late case, but smaller).
- **Dead time and SiC edge timing shift the effective centre:** at low current and high dv/dt, the actual switching instants move with the current direction. Measure the sample position on the bench with the ADC trigger output on a scope channel.
- **Oversampling plus averaging is the alternative:** a ΔΣ modulator with a sinc³ filter averaging over one PWM period gives the same ripple-free value without the timing sensitivity, at the cost of filter delay.
- **Three-shunt vs phase shunts vs Hall sensors:** low-side leg shunts only see the current while the low switch conducts (see Q16.19). Phase shunts with isolated amplifiers or Hall sensors see it all the time.
- **Software check:** `i_a + i_b + i_c = 0` with a floating neutral. A large sum flags a sensor fault, an offset or a timing error (T16.11 diagnostics).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Sample where the triangle turns.**" At the PWM peak and valley, the ripple passes through its average.

* **5. Circuit Diagram:** ![KiCad schematic for Question 18](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_18.svg)
KiCad source: `schematics/kicad/q16_18.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: phase current near its peak with synchronous and late samples, and the sample error over one 50 Hz cycle](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_18.png)

**Key points (from the simulation):**

- Samples at the PWM-period centres: **0.05 A rms** error on 281 A peak.
- Samples 12.5 µs late: **1.10 A rms**, up to **2.8 A**.
- Free-running 13.7 kHz: **1.11 A rms**, and the error is an alias of the 10 kHz ripple.
- No filter is needed when the timing is right.

## Question 19: On the bench, the phase-current reading from a low-side leg shunt (150 A × 1 mΩ, RC anti-alias filter, 1 MHz amplifier) becomes noisy and wrong at high speed. Simulate the amplifier output for 10, 2.4 and 0.8 µs low-side windows. What is the minimum window, and what does it mean for the modulation index?

* **Source & Skill Tag:** [1] §4.4.1 Departure from ideal op-amp performance (bandwidth, settling); §13.5.1 Digitizing: aliasing, sampling rate, and sampling depth; §5.14.2 Difference amplifier applications | Lab Debugging & Bring-Up
* **1. Direct Answer:**
A low-side leg shunt only carries the phase current **while the low-side switch is on**. The signal is a pulse whose width is `W = T_sw·(1 − m)/2` at the current peak (centre-aligned PWM). The ADC samples at the centre of that pulse, `W/2` after the turn-on edge. Before that, the RC filter and the amplifier must have settled and the edge ringing must have died out. In the simulation the chain settles to 1 % in **1.09 µs**, so the window must be **W ≥ 2.2 µs** → **m ≤ 0.956** at 10 kHz. At **10 µs** and **2.4 µs** the error is **0.0 %** and **+0.3 %**. At **0.8 µs** (m = 0.984) the sample lands on the rising edge: **−20 %**. This is the classic symptom: the current reading is fine at low speed and goes wrong when the drive approaches full voltage. Fixes: limit the modulation index or use a minimum pulse, **reconstruct the third phase** from the other two (`i_a = −i_b − i_c`) when one window is too short, use faster amplifiers, or move to phase shunts / isolated amplifiers.

* **2. Step-by-Step Calculation:**
1. Window at the current peak: `W = 100 µs × (1 − m)/2` → `m = 0.9 → 5 µs`, `m = 0.95 → 2.5 µs`, `m = 0.98 → 1 µs`.
2. Chain: `R1·C1 = 100 Ω × 330 pF = 33 ns`; amplifier 1 MHz, Q = 0.707 (2nd order). A Butterworth step settles to 1 % in about `1/f_c` → simulated **1.09 µs**.
3. Minimum window: `W_min = 2 × 1.09 = 2.18 µs` → `m_max = 1 − 2 × 2.18/100 = 0.956`.
4. Simulated errors at the window centre: **0.0 %** (10 µs), **+0.3 %** (2.4 µs, sample near the overshoot), **−20.0 %** (0.8 µs).
5. The 20 MHz, 60 mV edge ring is filtered by R1C1 and the amplifier. It is the **amplifier step response**, not the ring, that sets W_min here.
6. With m capped at 0.95 the drive loses `(1 − 0.95/0.984)` ≈ 3.5 % of the available voltage. Third-phase reconstruction or overmodulation handling recovers it.

* **3. Tricky Points Top Companies Ask:**
- **How to debug it on the bench:** put the ADC trigger (a spare timer output or a GPIO toggled in the ADC ISR) on one scope channel and the amplifier output on another, at high modulation. Seeing the sample land on the edge proves the cause in minutes.
- **Common-mode transients:** with a low-side shunt, the amplifier input sees little common-mode voltage. With a high-side or phase shunt, the amplifier must reject 50–100 V/ns (CMTI), and a failure shows up as spikes right after each edge. Isolated amplifiers specify CMTI; check it.
- **Amplifier overload recovery:** during the off-time the shunt voltage can go negative (diode conduction). If the amplifier saturates, it needs extra recovery time after the next turn-on. Check the data sheet's overload recovery, not only its bandwidth.
- **Which two phases to use:** at each PWM period choose the two phases with the **longest** low-side windows (the third is reconstructed). This is a standard sector-based selection in three-shunt drives.
- **Gain and offset calibration:** calibrate each channel at zero current (all low-sides on, no current) every start-up. Temperature drift of the offset changes torque at low speed.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Window ≥ 2 × settling time.**" At 10 kHz, each microsecond of settling costs 2 % of the modulation index.

* **5. Circuit Diagram:** ![KiCad schematic for Question 19](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_19.svg)
KiCad source: `schematics/kicad/q16_19.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: shunt pulse and amplifier output for three window widths, and the sample error versus window width](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_19.png)

**Key points (from the simulation):**

- RC + 1 MHz amplifier settles to 1 % in **1.09 µs** after the low-side turn-on edge.
- Minimum window **2.2 µs** → **m ≤ 0.956** at 10 kHz.
- Errors at the window centre: **0.0 % / +0.3 % / −20 %** for W = 10 / 2.4 / 0.8 µs.
- The edge ring is filtered; the amplifier step response sets the limit.

## Question 20: A phase-to-ground fault puts 800 V across 50 µH (16 A/µs). The trip threshold is 600 A. Compare the peak current when the gate is turned off by a hardware comparator (1 µs), by the ADC/software path when the sample happens right after the crossing (7 µs), and in its worst case (57 µs).

* **Source & Skill Tag:** [1] §9.13.3 Foldback current limiting (current-limit protection, background); §13.5.1 Digitizing: aliasing, sampling rate, and sampling depth | Power Electronics & BMS
* **1. Direct Answer:**
The current rises at `V/L = 16 A/µs`, so every microsecond of protection delay adds 16 A. The current crosses 600 A at **38.2 µs**. A **hardware comparator** on the current signal, wired directly to the gate driver's disable input, turns the switch off within about 1 µs: peak **615 A**. The **software path** has to wait for the isolated amplifier and filter (about 2 µs), the next ADC sample (up to one sample period: 50 µs at 20 kHz) and the ISR (about 5 µs). Best case **707 A**, worst case **1452 A**, 2.4× the threshold and likely beyond the module's peak rating. So: **overcurrent protection is hardware, software is for slower limits.** For a hard short with very low inductance (thousands of A/µs), even 1 µs is too slow: DESAT in the gate driver (T16.2, Q16.9) protects the switch, and the comparator protects the motor and the system.

* **2. Step-by-Step Calculation:**
1. Slope: `800 V / 50 µH = 16 A/µs` (`τ = L/R = 1 ms`, so the rise is nearly linear).
2. Crossing: `t = −τ × ln(1 − 600 × 0.05/800) = 38.2 µs`.
3. Comparator (1 µs): `600 + 16 × 1 ≈ 616 A` → simulated **615 A**.
4. ADC best (2 µs amplifier + 5 µs software = 7 µs): `600 + 16 × 7 = 712 A` → simulated **707 A**.
5. ADC worst (+50 µs waiting for the next sample = 57 µs): `600 + 16 × 57 = 1512 A` → simulated **1452 A** (the slight curvature of the exponential).
6. Energy in the fault inductance at 1452 A: `½ × 50 µH × 1452² = 53 J`, against `½ × 50 µH × 615² = 9.5 J` with the comparator.

* **3. Tricky Points Top Companies Ask:**
- **Protection layers:** DESAT/short-circuit in the gate driver (2–3 µs, device), a fast overcurrent comparator (1 µs, phase current), the software current limit (ms, thermal), and fuses/pyro-fuses (battery). Each covers a fault the next one is too slow for.
- **Where the fast signal comes from:** many isolated amplifiers and ΔΣ modulators have a separate fast comparator output, or a short-OSR sinc filter in the MCU (a few µs) used only for overcurrent. Using the slow, accurate filter for protection is a common design error.
- **Comparator noise immunity:** a 1 µs trip path also sees switching spikes. Use a short blanking/filter (a few hundred ns) and hysteresis, and validate with the worst-case switching transients.
- **Functional safety:** the trip path must reach a safe state (all switches off, or active short-circuit at high speed to prevent back-EMF overvoltage; T16.11). Its diagnostic coverage and test at start-up belong in the ISO 26262 analysis.
- **Test it:** apply a real fault through a known inductance at reduced voltage on the bench and measure the threshold-to-gate-off delay with a scope, rather than trusting the data-sheet delays added up on paper.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Microseconds belong to hardware, milliseconds to software.**" At 16 A/µs, every µs of delay costs 16 A.

* **5. Circuit Diagram:** ![KiCad schematic for Question 20](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_20.svg)
KiCad source: `schematics/kicad/q16_20.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: fault current for the comparator trip and the best- and worst-case ADC trips, and the delay budget of each path](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_20.png)

**Key points (from the simulation):**

- Fault current rises at **16 A/µs** and crosses 600 A at **38.2 µs**.
- Hardware comparator (1 µs): peak **615 A**.
- ADC path: **707 A** (sample just after the crossing) to **1452 A** (worst case, 57 µs).
- Waiting for the next 20 kHz sample dominates the software path's delay.

## Topic reference — T16.4: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.4.2 | RC circuits: V and I versus time | 21–25 | Q16.17 |
| §4.4.1 | Departure from ideal op-amp performance | 243–249 | Q16.19 |
| §4.8.3 | Load-current-sensing circuit | 277–278 | Q16.16 |
| §5.5 | A precision-design error budget | 298–299 | Q16.17 |
| §5.13 | Difference, differential, and instrumentation amplifiers: introduction | 347–348 | background |
| §5.14.2 | Difference amplifier: some applications | 349–352 | Q16.16, Q16.19 |
| §9.9 | Inverters and switching amplifiers | 673–674 | Q16.18 |
| §9.13.3 | Foldback current limiting | 693–695 | Q16.20 (background) |
| §13.5.1 | Digitizing: aliasing, sampling rate, and sampling depth | 900–902 | Q16.18, Q16.19, Q16.20 |
| §O.1.5 | Probes (compensated 10× divider) | 1160–1161 | Q16.17 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T16.5 Motor-Control Hardware: Current-Loop Bandwidth, Resolver, Encoder, Hall and Back-EMF Sensing

## Question 21: A traction inverter at 10 kHz PWM drives a motor with L_d = 0.2 mH and R_s = 20 mΩ. The PI current controller is tuned by pole-zero cancellation, and the sample-compute-PWM delay is 1.5 switching periods. Simulate a 100 A step for 300 Hz, 600 Hz and 1.2 kHz crossover frequencies. How high can the bandwidth go, and what sets the limit?

* **Source & Skill Tag:** [1] §4.9.1 Gain and phase shift versus frequency; §13.5.1 Digitizing: aliasing, sampling rate, and sampling depth | Power Electronics & BMS
* **1. Direct Answer:**
With pole-zero cancellation (`Kp = ω_c·L`, `Ki = ω_c·R`) the open loop is an integrator, `ω_c/s`, times the **delay** `e^(−s·T_d)`. The integrator gives 90° of phase margin and the delay takes away `ω_c·T_d`. Sampling, computing and loading the new duty cycle at 10 kHz costs about **1.5 periods = 150 µs**. Simulated results:
  * **300 Hz** (PM 74°): no overshoot, 10–90 % rise in 0.78 ms.
  * **600 Hz** (PM 58°): **+9 %** overshoot, rise in 0.24 ms.
  * **1.2 kHz** (PM 25°): **+63 %** overshoot and a long ring.

At `ω_c·T_d = 90°` (1.67 kHz) the loop is unstable. The practical limit is therefore **f_c ≈ f_sw/15–f_sw/20**, here about 600 Hz. The PWM delay sets this limit, not the motor or the gains. To go faster, cut the delay: double-update PWM (sample and update at both the peak and the valley of the triangle) halves T_d, and so does a higher switching frequency.

* **2. Step-by-Step Calculation:**
1. Delay: `T_d = 1.5 / 10 kHz = 150 µs` (half a period for the PWM's average-voltage delay + one period of computation).
2. Phase margin: `PM = 90° − 360°·f_c·T_d` → **73.8° / 57.6° / 25.2°** at 300 / 600 / 1200 Hz.
3. Gains at 600 Hz: `Kp = 2π·600·0.2 mH = 0.75 V/A`, `Ki = 2π·600·0.02 Ω = 75 V/(A·s)`.
4. Step demand: the first voltage step is `Kp·ΔI` = **38 / 75 / 151 V**, all inside the ≈ 230 V linear range at 400 V. With a larger step, the voltage would saturate and the integrator needs anti-windup.
5. Simulated: overshoot **0 / 8.8 / 63.1 %**, 10–90 % rise **783 / 237 / 106 µs**.
6. Instability: `90° = 360°·f_c·150 µs` → `f_c = 1.67 kHz`. Double update (T_d = 75 µs) would give PM = 58° at 1.2 kHz.

* **3. Tricky Points Top Companies Ask:**
- **Why the bandwidth matters:** the current loop is the inner loop. The speed loop and field weakening must be 5–10× slower, and the current loop must reject back-EMF changes and dc-link ripple (T16.3). Too slow, and the current error grows at high speed; too fast, and it rings.
- **L_d changes with current:** saturation can drop the inductance by 30–50 % at peak torque. With `Kp` tuned for the unsaturated L, the effective crossover rises, so check the phase margin at the **lowest** inductance.
- **Cross-coupling:** in the rotating frame the d and q axes are coupled by `ω·L·i`. At high speed this needs decoupling feed-forward, or the current response depends on speed.
- **Sensor delay also counts:** the isolated amplifier and its filter (T16.4) add 1–3 µs, and a ΔΣ sinc³ filter adds tens of µs. Add every delay to T_d before choosing f_c.
- **Measuring it on the bench:** inject a small sine (or a step) into the current reference, and record the reference and the measured current through the debug interface. The overshoot tells you the phase margin directly (≈ 60° ↔ 10 %).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Phase margin = 90° minus the delay's phase.**" Keep `f_c ≤ f_sw/15`; every extra µs of delay costs bandwidth.

* **5. Circuit Diagram:** ![KiCad schematic for Question 21](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_21.svg)
KiCad source: `schematics/kicad/q16_21.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: current step response and voltage command for three current-loop bandwidths](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_21.png)

**Key points (from the simulation):**

- 300 Hz (PM 74°): no overshoot, 0.78 ms rise.
- 600 Hz (PM 58°): **+9 %** overshoot, 0.24 ms rise, the practical choice at 10 kHz.
- 1.2 kHz (PM 25°): **+63 %** overshoot and slow ringing.
- The 150 µs PWM delay sets the limit; the instability limit is 1.67 kHz.

## Question 22: A resolver is excited at 10 kHz, and its SIN and COS windings each pass through a 1 kΩ / 10 nF filter into the ADC, which samples at the excitation peak and computes atan2. What angle error does a 1 % or 10 % mismatch between the two filter capacitors cause, and why does it matter for a traction drive?

* **Source & Skill Tag:** [1] §8.14.1 Lock-in detection; §1.7.9 RC lowpass filters | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A resolver is a rotary transformer. The rotor is excited with a 10 kHz sine, and the two stator windings return that carrier with amplitude `sin θ` and `cos θ`. Sampling both at the excitation peak is **synchronous (lock-in) demodulation**, and `θ = atan2(SIN, COS)` cancels the excitation amplitude and its temperature drift. That cancellation only works if both channels have the **same gain and phase**. Each RC filter attenuates the carrier and shifts its phase, so different capacitors give different sampled amplitudes, and the error has the form `(ε/2)·sin 2θ`. Simulated: **±0.16°** for a 1 % mismatch (C0G parts) and **±1.66°** for a 10 % mismatch (X7R, ±10 % tolerance). Matched filters give zero ripple and only a speed-dependent lag (−0.16° at 100 Hz electrical). An angle error is a field-orientation error, so it shows up as a 2nd-harmonic torque ripple and a loss of torque per amp. Use matched C0G parts and 0.1 % resistors, or a resolver-to-digital converter with a tracking loop and calibration.

* **2. Step-by-Step Calculation:**
1. Filter: `f_c = 1/(2π·1 kΩ·10 nF) = 15.9 kHz`. At 10 kHz, gain `1/√(1 + 0.63²) = 0.847`, phase −32.1°.
2. Sampled at the excitation peak: effective gain `0.847·cos 32.1° = 0.717`.
3. COS channel with 11 nF: `f_c = 14.5 kHz` → gain 0.823, phase −34.6° → `0.823·cos 34.6° = 0.678`.
4. Gain mismatch `ε = 1 − 0.678/0.717 = 5.5 %` → angle error ≈ `ε/2 = 0.0275 rad = 1.58°` peak (simulated **1.66°**).
5. 1 % capacitor mismatch → `ε ≈ 0.55 %` → **≈ 0.16°**, as simulated.
6. Speed lag: the RC delays the envelope by about 4 µs → `360°·100 Hz·4.3 µs = 0.16°` at 100 Hz electrical, rising to 1.6° at 1 kHz. Compensate it with a speed-dependent angle correction.

* **3. Tricky Points Top Companies Ask:**
- **Why resolvers in traction motors:** they have no electronics on the motor. They tolerate 150 °C, vibration and oil, and give absolute angle within one pole-pair cycle. Encoders and magnetic sensors are cheaper but less robust.
- **Excitation driver:** 10 kHz, 4–7 Vrms into an inductive rotor winding, usually a push-pull amplifier fed from a sine DAC or PWM. Short-circuit protection and a monitor of the excitation amplitude are required for diagnostics.
- **Diagnostics (ISO 26262):** check `SIN² + COS² ≈ constant` every sample. A drop means an open winding, a short or a loss of excitation, and the drive must reach a safe state (T16.11).
- **Common-mode noise:** the resolver cable runs next to the motor phases. Use differential inputs with matched filters, a twisted shielded pair, and common-mode filtering that is identical on both legs.
- **Mechanical angle vs electrical:** an n-pole-pair resolver gives n electrical cycles per revolution. The motor's pole pairs and the resolver's must match, or be ratioed, in firmware, and the angle offset must be calibrated at end of line.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**atan2 cancels what the channels share and shows what they don't.**" Match the SIN and COS paths; a 1 % mismatch is about 0.16°.

* **5. Circuit Diagram:** ![KiCad schematic for Question 22](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_22.svg)
KiCad source: `schematics/kicad/q16_22.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: filtered SIN/COS windings with peak samples over one revolution, and the angle error for three capacitor mismatches](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_22.png)

**Key points (from the simulation):**

- Matched filters: no angle ripple, only a −0.16° lag at 100 Hz electrical.
- 1 % capacitor mismatch: **±0.16°**; 10 % mismatch: **±1.66°**, at twice the rotor angle.
- The error follows `(ε/2)·sin 2θ`, with ε the sampled-gain mismatch (5.5 % for 10 nF vs 11 nF).
- Synchronous sampling at the excitation peak recovers the envelope without a demodulation filter.

## Question 23: A 5 V incremental encoder signal runs next to the motor cable. The switch node slews 800 V in 16 ns and couples 2 pF into each encoder wire. Compare a single-ended input with an RS-422 differential pair (2 pF and 2.1 pF coupling, 120 Ω termination). Which one miscounts?

* **Source & Skill Tag:** [1] §12.10.3 Differential-pair cable; §12.9 Digital signals and long wires; §H.1.2 Termination: pulses | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
Each 50 V/ns edge pushes `i = C·dv/dt = 2 pF × 50 V/ns = 100 mA` into every encoder wire for 16 ns. On a **single-ended** line all of that charge lands on the receiver node. The simulation shows a **3.0 V spike** in the low state, above the 1.65 V threshold, so the MCU sees a **false pulse (2 extra edges)**. On the next edge the high level dips to 2.0 V, only 0.35 V from the threshold. A quadrature counter adds a count for each false edge. With 20 000 switching edges per second, the position drifts and the speed estimate jumps. On a **differential** pair the same charge goes into both wires, and the receiver sees only the **mismatch**: **0.11 V on a ±2.7 V signal**, with the correct 9 edges. Use RS-422 receivers, a twisted pair with 120 Ω termination, a 360° shield, and the MCU's digital glitch filter on the QEP inputs.

* **2. Step-by-Step Calculation:**
1. Coupled current: `2 pF × 800 V / 16 ns = 100 mA` for 16 ns → `Q = 1.6 nC`.
2. Single-ended: `ΔV ≈ Q / C_line = 1.6 nC / 500 pF = 3.2 V` → simulated **2.96 V** (the 50 Ω driver takes part of it).
3. Differential: `ΔC = 0.1 pF` → `ΔQ = 80 pC`, split over the pair and termination → simulated **0.115 V**, far inside ±2.7 V.
4. Edge counts in 100 µs: ideal 9, single-ended **11**, differential **9**.
5. Speed resolution (a different limit): 2048 lines × 4 edges = 8192 counts/rev. Counting edges in a 1 ms window gives `1/(8192·1 ms) = 0.12 rev/s = 7.3 rpm` per count. At low speed, measure the time between edges instead (T method).

* **3. Tricky Points Top Companies Ask:**
- **Common-mode range:** the motor frame and the ECU ground can differ by volts during switching. RS-422 receivers accept −7 to +12 V of common mode; a 5 V logic input does not.
- **Shield termination:** 360° at both ends to chassis carries the HF common-mode current around the signal pair. A pigtail shield (a few cm of wire) adds nH and loses most of the benefit above 10 MHz.
- **Fail-safe receivers:** an open or shorted pair must read as a defined state and be detectable. Use fail-safe receivers or bias resistors, and check for an A/B transition without a valid quadrature sequence (encoder diagnostics).
- **Termination:** 120 Ω at the receiver matches the twisted pair and stops reflections on long cables (several metres at 1 MHz edge rates). The driver must be rated for the 100 Ω-class load.
- **Glitch filter:** the MCU's QEP digital filter (a few samples at tens of MHz) rejects pulses of tens of ns. It is the last line of defence, not a substitute for a differential front end.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Single-ended sees all of C·dv/dt; differential sees only its mismatch.**" 2 pF at 50 V/ns is 100 mA.

* **5. Circuit Diagram:** ![KiCad schematic for Question 23](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_23.svg)
KiCad source: `schematics/kicad/q16_23.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: switch-node edges, the single-ended receiver with a false pulse, and the differential receiver](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_23.png)

**Key points (from the simulation):**

- Switch-node edge 50 V/ns through 2 pF = 100 mA into each wire.
- Single-ended: **3.0 V** spike in the low state → a false pulse (**11 edges instead of 9**); a 2.0 V dip in the high state.
- Differential: only the 5 % coupling mismatch appears, **0.11 V on ±2.7 V**, with no false edges.
- The fix is the front end (RS-422, twisted pair, shield), not the firmware alone.

## Question 24: On a test bench, a BLDC drive using Hall sensors runs fine at low speed but draws more current and gets noisy at 6000 rpm. Each Hall output is open-drain with a 10 kΩ pull-up, then 10 kΩ and 4.7 nF into a Schmitt input. Simulate it. What is the commutation error at 400 Hz electrical, and how do you fix it?

* **Source & Skill Tag:** [1] §4.3.2 Nonlinear circuits (Schmitt trigger); §12.7.8 Interrupters (Hall-effect sensors as an alternative); §1.4.2 RC circuits: V and I versus time | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The RC filter that removes switching noise also **delays every Hall edge**, and the two edges are delayed differently:
  * **Rising edge:** the capacitor charges through pull-up plus series resistor (20 kΩ, τ = 94 µs) to V_T+ = 3 V: **86 µs**.
  * **Falling edge:** it discharges through the series resistor only (10 kΩ, τ = 47 µs) to V_T− = 2 V: **43 µs**.

At 400 Hz electrical (6000 rpm, 4 pole pairs) those delays are **12.3°** and **6.3°** of commutation lag. Commutating 12° late reduces torque per amp and raises current ripple. Because the two edges differ, the six sectors become uneven, which is the noise. The delay is fixed in µs, so the error grows linearly with speed, and the drive works at low speed. With **1 nF** the delays are 18 / 9 µs, or **2.6° / 1.3°**. Fixes: size the filter for the noise you actually measured, use a symmetric (push-pull or low-impedance) input, and advance the commutation in firmware by `ω·t_delay`.

* **2. Step-by-Step Calculation:**
1. Rising: `τ = (10 k + 10 k)·4.7 nF = 94 µs`, `t = τ·ln(5/(5 − 3)) = 0.916τ = 86 µs` → simulated **85.7 µs**.
2. Falling: `τ = 10 k·4.7 nF = 47 µs`, `t = τ·ln(5/2) = 43 µs` → simulated **43.4 µs**.
3. Electrical frequency: `6000 rpm / 60 × 4 = 400 Hz` → period 2.5 ms.
4. Angle: `360° × 400 Hz × 85.7 µs = 12.3°` (rising), `6.3°` (falling).
5. 1 nF: **18.0 / 8.8 µs → 2.6° / 1.3°**.
6. Noise filtering left: a 1 nF / 10 kΩ filter (τ = 10–20 µs) still rejects 100 ns switching spikes by a factor of about 100.

* **3. Tricky Points Top Companies Ask:**
- **Bench proof:** put a Hall signal (at the MCU pin) and the phase current on the scope at high speed. Measure the time from the raw Hall edge, or the back-EMF zero crossing, to the commutation step, and compare it with `t_delay`.
- **Invalid states are a free diagnostic:** three 120° Hall sensors never read 000 or 111. Seeing either means a broken wire, short or failed sensor, so the drive must fault rather than commutate blindly.
- **Hall alignment tolerance:** Hall placement errors of a few mechanical degrees become `× pole pairs` electrical degrees. Calibrate the offset per motor, or use Halls only for start-up and an encoder or resolver for the running angle.
- **Supply and wiring:** Halls are often 5 V or 12 V open-drain on long harness wires. The ECU side needs reverse-polarity and short-to-battery protection (T16.6), plus ESD clamps, which add capacitance to the RC.
- **Interpolation:** Halls give six updates per electrical cycle. For sine (FOC) control, the angle between edges is estimated from the speed, and filter delay shifts every estimate by `ω·t_delay`.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A delay in µs becomes an angle error that grows with speed:** `θ_err = 360°·f_el·t_delay`." Check the RC filter at maximum speed, not at the bench's idle speed.

* **5. Circuit Diagram:** ![KiCad schematic for Question 24](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_24.svg)
KiCad source: `schematics/kicad/q16_24.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: Hall open-drain output and the filtered MCU input for 4.7 nF and 1 nF, and the commutation lag versus electrical frequency](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_24.png)

**Key points (from the simulation):**

- 4.7 nF: rising edge **+86 µs**, falling edge **+43 µs**, which is asymmetric.
- At 400 Hz electrical: **12.3°** and **6.3°** commutation lag.
- 1 nF: 18 / 9 µs → **2.6° / 1.3°**.
- The lag grows linearly with speed, so the fault appears only at high speed.

## Question 25: A sensorless BLDC drive detects back-EMF zero crossings through a 390 kΩ / 10 kΩ divider with 10 nF across the bottom resistor, into a comparator referenced to V_DC/2. Simulate the detected crossing against the true one from 50 Hz to 800 Hz electrical. How large is the filter lag, and why is it critical at high speed?

* **Source & Skill Tag:** [1] §1.7.9 RC lowpass filters; §12.3 Comparators | Power Electronics & BMS
* **1. Direct Answer:**
The floating phase carries the back-EMF plus large PWM ripple, so the divider output needs a filter. With `τ = (390 k ∥ 10 k)·10 nF = 97.5 µs` (corner 1.63 kHz), the 20 kHz ripple drops to **0.21 V pk-pk**. The filter also delays the crossing by `atan(ω·τ)`. Simulated lag: **2.5° at 100 Hz** and **27.3° at 800 Hz**, the crossing detected **95 µs** late. In 6-step control the drive commutates **30° after** the zero crossing, so at 800 Hz the filter has used up 27° of that 30° budget. Without compensation the drive commutates late, draws more current and loses torque. At low speed the ripple causes the opposite problem: the slope is shallow, so the ±0.1 V ripple moves the detected crossing by ±1–2° (0.4° measured at 50 Hz versus 1.8° in theory). Fixes: subtract `atan(ωτ)` in firmware (a speed-indexed table), sample the phase voltage with the ADC in sync with the PWM so the analog filter can be small, or switch the filter with speed.

* **2. Step-by-Step Calculation:**
1. Divider: `10 k / 400 k = 1/40` → the 200 V midpoint maps to 5 V (the comparator reference).
2. `τ = (390 k ∥ 10 k)·10 nF = 9.75 kΩ × 10 nF = 97.5 µs` → `f_c = 1.63 kHz`.
3. Lag: `atan(2π·f·τ)` → 3.5° (100 Hz), 13.8° (400 Hz), 26.1° (800 Hz). Simulated **2.5 / 14.9 / 27.3°**.
4. At 800 Hz: `27.3° / 360° × 1.25 ms = 95 µs` delay, as simulated.
5. Ripple: a ±30 V square at 20 kHz ÷ 40 = ±0.75 V. Integrated by τ: `1.5 V × 50 µs / (4 × 97.5 µs) ≈ 0.19 V` pk-pk → simulated **0.21 V**.
6. Low-speed jitter: the slope at the crossing at 50 Hz is `150 V/40 × 2π × 50 = 1.18 V/ms` → ±0.1 V of ripple is ±90 µs, about ±1.6°.

* **3. Tricky Points Top Companies Ask:**
- **Back-EMF is proportional to speed:** below roughly 5–10 % of rated speed there is no usable signal. Sensorless drives start open-loop (or use high-frequency injection for PMSM) and switch to back-EMF sensing above a threshold speed.
- **Demagnetization interval:** after each commutation, the freewheel diode clamps the floating phase until its current reaches zero. Mask that window in firmware, or it gives a false zero crossing.
- **Virtual neutral vs V_DC/2:** comparing with a resistor-network virtual neutral rejects bus ripple but needs three more matched filters. Comparing with V_DC/2 is simpler but must have the same filter τ on the reference path.
- **Overspeed with gates off:** above the speed where the back-EMF peak exceeds V_DC, the body diodes rectify and charge the dc link. Monitor bus voltage and back-EMF, and use active short-circuit when needed (T16.11).
- **Flying restart:** measuring the back-EMF of a coasting motor (phase dividers with gates off) gives speed and angle to resynchronise without a current spike. The same divider circuit serves both functions.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Filter lag = atan(ωτ), and 6-step only has 30° to spare.**" Keep `ω_max·τ` small, or compensate it in firmware.

* **5. Circuit Diagram:** ![KiCad schematic for Question 25](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_25.svg)
KiCad source: `schematics/kicad/q16_25.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: divided phase voltage with PWM ripple, the filtered signal and the detected crossing at 800 Hz, and the lag versus frequency](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_25.png)

**Key points (from the simulation):**

- τ = 97.5 µs reduces the 20 kHz ripple to **0.21 V pk-pk** at the comparator.
- Lag **2.5° at 100 Hz**, **27.3° at 800 Hz** (crossing seen 95 µs late), close to `atan(ωτ)`.
- At high speed the lag uses up almost all of the 30° commutation delay of 6-step control.
- At low speed the residual ripple, not the lag, limits the accuracy (±1–2°).

## Topic reference — T16.5: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.4.2 | RC circuits: V and I versus time | 21–25 | Q16.24 |
| §1.7.9 | RC lowpass filters | 50–51 | Q16.22, Q16.25 |
| §4.3.2 | Nonlinear circuits (Schmitt trigger) | 236–239 | Q16.24 |
| §4.9.1 | Gain and phase shift versus frequency | 281–282 | Q16.21 |
| §8.14.1 | Lock-in detection | 575–578 | Q16.22 |
| §12.3 | Comparators | 809–816 | Q16.25 |
| §12.7.8 | Interrupters (Hall-effect sensors) | 851–852 | Q16.24 |
| §12.9 | Digital signals and long wires | 856–858 | Q16.23 |
| §12.10.3 | Differential-pair cable | 864–871 | Q16.23 |
| §13.5.1 | Digitizing: aliasing, sampling rate, and sampling depth | 900–902 | Q16.21 |
| §H.1.2 | Termination: pulses | 1117–1120 | Q16.23 (background) |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T16.6 The 12 V ECU Supply: Reverse Battery, Load Dump, Cold Crank, Buck/Boost, LDOs and Power Budget

## Question 26: The 12 V input of a 5 A gate-driver supply needs reverse-battery protection. Compare a series diode with a P-MOSFET (8 mΩ) and with no protection, both in normal operation and with the battery connected the wrong way round.

* **Source & Skill Tag:** [1] §9.3.12 Linear regulator idiosyncrasies (C. Reverse polarity protection) | Power Electronics & BMS
* **1. Direct Answer:**
Without protection, a reversed battery puts **−13.5 V across the ECU** and drives **5 A backwards** through every input capacitor, clamp diode and IC substrate. Electrolytic capacitors vent, and the ESD and body diodes of the ICs conduct until something fails.
  * **Series diode:** blocks the reverse case, but in normal operation it drops **0.8 V** and dissipates **3.75 W** at 5 A. That needs a big package and copper, and it costs 0.8 V of cold-crank headroom (Q16.28).
  * **P-MOSFET in the high side,** source towards the load and gate pulled to ground: in normal operation the body diode conducts first, the source rises and V_GS ≈ −12 V turns the channel fully on. The result is **13.46 V out and 0.20 W** (I²·R = 5² × 8 mΩ). Reversed, V_GS = 0, the FET stays off and its body diode is reverse-biased, so the ECU sees **0 V**.

A Zener from gate to source limits V_GS during load dump. Above roughly 10–20 A, an N-MOSFET with an ideal-diode controller and charge pump does the same with lower R_DS(on) and also blocks reverse current during an input dip.

* **2. Step-by-Step Calculation:**
1. Load: 13.5 V into 2.7 Ω → 5.0 A.
2. Diode: V_F ≈ 0.75 V + 5 A × 10 mΩ = 0.80 V → `P = 0.80 × 5 = 3.75 W` (simulated **12.70 V out, 3.75 W**).
3. P-MOSFET: `P = I²·R_DS(on) = 25 × 0.008 = 0.20 W`, drop 40 mV (simulated **13.46 V, 0.199 W**).
4. Heat: with θ_JA ≈ 60 K/W, 3.75 W is a 225 K rise, so the diode needs a power package on a copper area. The FET's 0.2 W is a 12 K rise in a small package.
5. Reversed: no protection → **−13.5 V, −5 A**; diode and FET → **0 V**.

* **3. Tricky Points Top Companies Ask:**
- **Which way round does the FET go?** The body diode must point from battery to load. With the FET mounted the other way round, the body diode conducts in reverse and the protection is useless. Check the drain and source connections on every new layout.
- **V_GS rating:** the gate sees the full battery voltage, including the 35 V suppressed load dump (Q16.27). Most FETs are rated ±20 V, so a 12–15 V Zener plus a gate resistor is mandatory.
- **Reverse current during a dip:** a P-FET or an ideal diode that stays on lets the hold-up capacitor discharge back into a crank dip. An ideal-diode controller turns the FET off as soon as the current reverses, so the bulk capacitor keeps its charge.
- **What else needs protection:** every pin connected to the harness (Hall supply, CAN, sensor supplies) must survive a reversed battery, not only the main supply.
- **Bench test:** apply −14 V for 60 s (a typical OEM requirement), then check that the ECU starts normally and that no part was overstressed. Use an infrared camera on the protection FET and on the input capacitors.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Diode: volts lost. FET: milliohms lost.**" At 5 A a 0.8 V diode loses 4 W; an 8 mΩ FET loses 0.2 W.

* **5. Circuit Diagram:** ![KiCad schematic for Question 26](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_26.svg)
KiCad source: `schematics/kicad/q16_26.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: ECU supply with no protection, a series diode and a P-MOSFET when the battery is reversed, and the forward losses](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_26.png)

**Key points (from the simulation):**

- No protection: **−13.5 V** at the ECU and **5 A** flowing backwards.
- Series diode and P-MOSFET both block the reversed battery: **0 V** at the ECU.
- Forward: diode **12.70 V, 3.75 W**; P-MOSFET **13.46 V, 0.20 W**.
- The FET saves both heat and cold-crank headroom.

## Question 27: An alternator dumps its load while charging. Model the unsuppressed pulse (14 V + 87 V, R_i = 1 Ω, t_d = 200 ms) into a 12 V ECU with and without a 33 V TVS, then the suppressed case where the vehicle clamps the bus at 35 V. What does the local TVS have to absorb?

* **Source & Skill Tag:** [1] §9.3.12 Linear regulator idiosyncrasies (E. Maximum input voltage; G. Transient response, "load dump"); §9.6.8 Comments on the non-isolated converters | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
Load dump happens when the battery disconnects while the alternator is charging. The alternator field cannot collapse quickly, so the bus rises to near 100 V for hundreds of milliseconds through the alternator's internal resistance (about 0.5–4 Ω).
  * **Unsuppressed pulse (Test A), no clamp:** the ECU sees **94 V**.
  * **Test A with a 33 V TVS:** the TVS holds the input at **35 V**, but it must carry **64 A** and absorb **111 J**. A 3 kW SMC-size TVS is rated for only a few joules on a 10/1000 µs pulse, so it would fail. A local TVS cannot absorb an unsuppressed load dump.
  * **Suppressed pulse (Test B):** modern vehicles clamp the dump centrally (alternator with built-in suppression) at about **35 V**. The ECU sees **32.7 V**, the local TVS never conducts, and **0 J** goes into it.

The correct design: make every part on the 12 V bus **rated for at least 40 V** (input capacitors, protection FET, 42–60 V buck controller) and use the TVS only for the short ISO 7637 pulses.

* **2. Step-by-Step Calculation:**
1. Source: `U_A + U_S = 14 + 87 = 101 V` open circuit. With R_i = 1 Ω and a 14 Ω ECU load, the peak is `101 × 14/15 = 94 V` (simulated **94.1 V**).
2. Decay: t_d = 200 ms to 10 % → `τ = 200 ms / ln 10 = 86.9 ms`.
3. Clamped at 33 V: `I_peak ≈ (101 − 33)/1 − 33/14 = 65.6 A` → simulated **63.5 A** (the source has a 10 ms rise).
4. Clamp current lasts until `87·e^(−t/τ) = 21.4 V` → `t = τ·ln(87/21.4) = 122 ms` (seen ending at about 150 ms).
5. Energy: `E = 33 V × ∫I dt ≈ 33 × [87·τ·(1 − 21.4/87) − 21.4 × 0.122] ≈ 33 × 3.1 = 102 J` → simulated **111 J**.
6. Test B: `35 × 14/15 = 32.7 V < 33 V` → the TVS stays off.

* **3. Tricky Points Top Companies Ask:**
- **Which test applies?** The OEM specification decides between the suppressed and unsuppressed pulse. Most current platforms specify the suppressed pulse (about 35 V for 400 ms), so the ECU must survive and usually keep working through it, which a 40 V-rated input can do without a clamp.
- **24 V and jump start:** trucks and jump starts need 2× the battery voltage (24–28 V for minutes). That alone excludes 16 V capacitors and 20 V-input regulators.
- **TVS stand-off voltage:** the TVS must not conduct at the highest steady voltage (jump start, 24–27 V). A 33 V clamp TVS has a stand-off of about 26–28 V, which is barely enough.
- **ISO 7637-2 pulses (−150 V / +112 V, µs–ms):** these are short, high-voltage, low-energy pulses. A TVS plus the input filter capacitors handles them. Do not confuse them with load dump.
- **Surge stopper alternative:** a series N-MOSFET regulating the output to about 30 V (a linear surge stopper) protects low-voltage parts, but it dissipates `(V_in − V_out)·I` for the whole 400 ms. Check its safe operating area.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Clamp the microseconds, withstand the milliseconds.**" A TVS handles ISO 7637 pulses; load dump needs a 40 V-rated input.

* **5. Circuit Diagram:** ![KiCad schematic for Question 27](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_27.svg)
KiCad source: `schematics/kicad/q16_27.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: ECU input during an unsuppressed and a suppressed load dump, with and without a 33 V TVS, and the TVS current](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_27.png)

**Key points (from the simulation):**

- Unsuppressed, no clamp: **94 V** at the ECU.
- With a local 33 V TVS: clamped at **35 V**, but **64 A peak and 111 J** into the TVS, far more than a TVS can absorb.
- Suppressed (vehicle clamp at 35 V): the ECU sees **32.7 V**; the local TVS stays off.
- Design rule: 40 V-rated input components, with the TVS for fast transients only.

## Question 28: During engine cranking the battery drops to 3 V for 15 ms, then sits at 5 V. The 5 V rail of an ECU is made by a 5 W buck (UVLO 6 V) behind a Schottky diode. Compare 100 µF input capacitance, a 2.2 mF hold-up capacitor, and a buck-boost converter that runs down to 2.2 V. Which one keeps the MCU out of reset?

* **Source & Skill Tag:** [1] §9.6.5 Step-down (buck) converter; §9.6.7 Inverting converter; §9.12.3 Energy storage in capacitors | Lab Debugging & Bring-Up
* **1. Direct Answer:**
A buck can only step down, so it needs `V_IN > V_OUT + headroom` and stops at its UVLO (about 6 V here).
  * **100 µF only:** the input collapses with the battery, and the buck **resets the MCU 3.2 ms** into the crank.
  * **2.2 mF hold-up:** stores enough energy to **ride through the 15 ms dip to 3 V**. It still resets **24 ms** after the dip starts, because the following 5 V plateau is below the UVLO and lasts far longer than any capacitor can bridge.
  * **Buck-boost:** regulates from 2.2 V to 40 V, so it **never resets**. The minimum input reached is **2.52 V**, which is only 0.3 V of margin, because the Schottky diode costs 0.4 V.

For an ECU that must keep working through a start-stop restart, the front end must be a **buck-boost** (or a pre-boost stage that is enabled only during cranking). The protection diode should be an ideal diode (Q16.26). A hold-up capacitor is the right fix only for short dips, such as a brief power interruption.

* **2. Step-by-Step Calculation:**
1. Load at 5 W: 0.4 A at 12.5 V, **2 A at 2.5 V**. Constant power means the current rises as the voltage falls.
2. Hold-up energy, 12.1 V → 6 V: `E = ½·C·(V₁² − V₂²) = ½ × 2.2 mF × (146 − 36) = 0.121 J` → `t = 0.121 J / 5 W = 24 ms` (simulated **24.3 ms**).
3. 100 µF: `E = 5.5 mJ` → about 1 ms once the diode blocks (simulated reset at **3.2 ms**, including the 5 ms battery ramp).
4. Riding through a 5 V plateau of 2 s would need `C = 2·P·t/(V₁² − V₂²) = 2 × 5 × 2/110 = 0.18 F`, which is not practical.
5. Buck-boost minimum: `3 V − 0.4 V − 2 A × 20 mΩ = 2.56 V` (simulated **2.52 V**), above the 2.2 V minimum.

* **3. Tricky Points Top Companies Ask:**
- **Bench symptom:** the ECU resets or loses CAN messages when the engine starts. Record V_BAT, V_IN of the converter, the 5 V rail and the MCU reset line on one scope, triggered on the reset. That shows immediately which threshold was crossed.
- **What may drop out:** OEMs define functional states per test. Often the MCU must stay alive while power stages may stop. Power the MCU and CAN from the buck-boost and let gate drivers or heaters drop out.
- **Input current at low voltage:** constant power gives 5× the current at 2.5 V. The fuse, the reverse-protection FET and the boost inductor must be sized for that current, not for 12 V.
- **Boost-mode stability:** a buck-boost in boost mode has a right-half-plane zero, which limits the control bandwidth and the load-step response at low input voltage.
- **Hold-up capacitor drawbacks:** inrush current at connection, a large footprint, ageing, and a long discharge time that can confuse power-down sequencing.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Capacitors bridge milliseconds; converters bridge seconds.**" `t = C·(V₁² − V₂²)/(2P)`, and P is constant while V falls.

* **5. Circuit Diagram:** ![KiCad schematic for Question 28](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_28.svg)
KiCad source: `schematics/kicad/q16_28.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: converter input during a cold-crank profile for a buck with 100 µF, a buck with 2.2 mF and a buck-boost, and which 5 V rails stay up](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_28.png)

**Key points (from the simulation):**

- 100 µF: the buck stops **3.2 ms** into the crank, so the MCU resets.
- 2.2 mF: survives the 3 V dip, but **UVLO 24 ms** after it starts, on the 5 V plateau.
- Buck-boost: never stops; minimum input **2.52 V** (the Schottky diode costs 0.4 V of margin).
- A capacitor bridges milliseconds; only a converter that can boost survives a long low plateau.

## Question 29: A 3.3 V, 300 mA rail for the MCU is made by an LDO directly from the 12 V battery. The ECU ambient is 105 °C and θ_JA = 40 K/W. Simulate the junction temperature at 13.5 V, 16 V charging and a 24 V jump start, then with a 5 V buck in front of the LDO. What does the power budget look like?

* **Source & Skill Tag:** [1] §9.4.1 Power transistors and heatsinking; §9.3.9 Dropout voltages compared; §9.13.2 Extending input-voltage range | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
An LDO turns the full difference `(V_IN − V_OUT)·I` into heat. From the battery that is 3.1 W at 13.5 V, 3.8 W at 16 V and 6.2 W at 24 V. With θ_JA = 40 K/W the junction reaches **217 °C after 60 s at 13.5 V**, 256 °C at 16 V and **345 °C during the jump start**, far beyond the 150 °C limit. A real LDO would cycle in thermal shutdown and reset the MCU repeatedly. With a **buck to 5 V first**, the LDO dissipates only 0.51 W and settles at **125 °C**, with 25 K of margin, regardless of battery voltage. Directly from 16 V, the LDO could supply only **89 mA**. The power budget also improves: at 13.5 V the LDO alone draws 0.3 A (4.05 W) from the battery, while buck + LDO draws about 0.12 A (1.67 W at 90 % buck efficiency). Every watt saved is less heat in a sealed ECU.

* **2. Step-by-Step Calculation:**
1. LDO loss: `P = (V_IN − 3.3)·0.3` → **3.06 / 3.81 / 6.21 W** at 13.5 / 16 / 24 V.
2. Steady state: `T_J = 105 + 40·P` → 227 / 257 / 353 °C. The simulated values at the end of each step (**217 / 256 / 345 °C**) approach these with the thermal time constant `R_th·C_th = 40 K/W × 0.6 J/K = 24 s`.
3. With a buck: `P = (5 − 3.3) × 0.3 = 0.51 W` → `T_J = 105 + 20.4 = 125 °C` (simulated **125 °C**).
4. Maximum LDO current from 16 V: `I = (150 − 105) / (40 × 12.7) = 89 mA`.
5. Battery current: LDO only `0.3 A`; buck + LDO `5 V × 0.3 A / (0.9 × 13.5 V) = 0.12 A`.

* **3. Tricky Points Top Companies Ask:**
- **θ_JA is a board property:** the datasheet value assumes a JEDEC test board. On a real ECU, copper area, thermal vias and neighbouring hot parts (gate driver, shunts) set the actual value. Measure with an IR camera, or use the LDO's own thermal-shutdown point as a thermometer.
- **Key-off (sleep) current:** a parked car allows an ECU only about 100 µA from the battery for weeks. The always-on supply (CAN wake-up, RTC) needs a low-I_Q regulator, and the buck must support a low-current or skip mode, or be switched off.
- **Why keep the LDO after the buck:** it removes the buck ripple for the ADC reference and analog parts, and gives a clean, fast-starting 3.3 V. The buck's 5 V also feeds 5 V sensors.
- **Power budget table:** list every rail with its typical and maximum current, the converter efficiency at that load, and the dissipation per component. Do it at the worst case: 16 V or 24 V input and 105–125 °C ambient.
- **Dropout:** at a 6 V cold crank (Q16.28) a 5 V → 3.3 V LDO still has 1.7 V of headroom. An LDO fed directly from 3.3 V with 300 mV dropout would not.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**An LDO burns the difference.**" `P = ΔV·I`, then `T_J = T_A + θ_JA·P`. Put a buck in front of any LDO that drops more than a couple of volts at more than about 100 mA.

* **5. Circuit Diagram:** ![KiCad schematic for Question 29](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_29.svg)
KiCad source: `schematics/kicad/q16_29.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: LDO input voltage profile and junction temperature for an LDO fed from the battery and an LDO fed from a 5 V buck](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_29.png)

**Key points (from the simulation):**

- LDO from the battery: **217 °C** at 13.5 V, **256 °C** at 16 V, **345 °C** at 24 V, all far above 150 °C.
- Buck to 5 V, then LDO: **125 °C** at every battery voltage.
- Thermal time constant 24 s: a short jump start still heats the junction by hundreds of kelvin.
- Directly from 16 V, the LDO could supply only 89 mA within 150 °C.

## Question 30: A 22 µH / 22 µF input filter (R_L = 30 mΩ) feeds a 20 W buck converter from 13.5 V. When the load steps from 5 W to 20 W, the input starts to oscillate. Why, and how do you damp it?

* **Source & Skill Tag:** [1] §1.7.14 Resonant circuits; §1.7.15 LC filters; §9.6.5 Step-down (buck) converter | Power Electronics & BMS
* **1. Direct Answer:**
A regulated converter draws **constant power**. If its input voltage rises, it draws less current, so its small-signal input resistance is **negative**: `r_in = −V²/P = −9.1 Ω at 20 W`. That negative resistance sits across the filter capacitor and cancels the filter's own losses. The LC filter (f₀ = 7.2 kHz, Z₀ = 1 Ω) has only 30 mΩ of series loss. That loss stabilises the filter only while `P/V² < R_L·C/L` (here P < 5.5 W). At 20 W the oscillation grows to **29 V pk-pk**, and the input passes through the buck's UVLO every cycle. A **damping branch, R_d = 1 Ω (≈ Z₀) in series with C_d = 100 µF (≈ 4 × C_f)**, removes the resonant peak. The same load step then gives a **0.68 V dip that settles in 0.17 ms**. The design rule (Middlebrook): the filter's output impedance must stay well below `V²/P` at all frequencies, including the resonance.

* **2. Step-by-Step Calculation:**
1. `f₀ = 1/(2π·√(22 µH × 22 µF)) = 7.2 kHz`, `Z₀ = √(L/C) = 1.0 Ω`.
2. Converter: `r_in = −V²/P = −13.5²/20 = −9.1 Ω` → conductance −0.110 S.
3. Filter damping from series R: equivalent parallel conductance `R_L·C/L = 0.03 × 22 µ/22 µ = 0.030 S` < 0.110 S → **unstable**.
4. Maximum stable power without a damper: `P < V²·R_L·C/L = 182 × 0.03 = 5.5 W` (the 5 W before the step is just stable).
5. Growth rate: `σ = (0.110 − 0.030)/(2 × 22 µF) = 1800 s⁻¹` → amplitude ×e every 0.55 ms. The plot reaches the limit cycle about 1.5 ms after the step.
6. Damper: `R_d = Z₀ = 1 Ω`, `C_d = 4·C_f ≈ 100 µF` → peak `|Z_out|` of about 1 Ω, well below 9.1 Ω → stable (simulated dip **0.68 V**, settling **0.17 ms**).

* **3. Tricky Points Top Companies Ask:**
- **Why ceramics make it worse:** a 22 µF ceramic capacitor has milliohms of ESR, so it adds no damping. An electrolytic bulk capacitor with 0.1–1 Ω ESR is often the damper in practice (ESR ≈ Z₀).
- **The worst case is low input voltage at full power:** `|r_in| = V²/P` falls with V². Check stability at the cold-crank minimum (Q16.28) with the maximum load.
- **The control loop matters too:** the −V²/P model holds only below the converter's loop bandwidth. Filter resonance above the loop crossover sees the converter's input capacitance instead.
- **The EMC filter is the reason the LC exists:** CISPR 25 conducted emissions need the π-filter. Damping must not undo its attenuation at the switching frequency, so the damper uses a series capacitor (R–C), not a bare resistor.
- **Bench signature:** a low-frequency (kHz) oscillation on the input that appears only above a certain load or below a certain input voltage, often with an audible tone from the inductor, and converter resets that look like UVLO trips.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A converter is a negative resistor of −V²/P.**" Keep `Z_out,filter ≪ V²/P`: damp with R ≈ Z₀ in series with C ≈ 4·C_f.

* **5. Circuit Diagram:** ![KiCad schematic for Question 30](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_30.svg)
KiCad source: `schematics/kicad/q16_30.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: buck input voltage after a 5 to 20 W load step with an undamped LC filter and with an R-C damper](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_30.png)

**Key points (from the simulation):**

- −V²/P = **−9.1 Ω** at 20 W outweighs the 30 mΩ filter loss, so the LC resonance (7.2 kHz) grows.
- The undamped filter oscillates to **29 V pk-pk** and passes through the buck UVLO every cycle.
- An R–C damper (1 Ω + 100 µF) gives a **0.68 V dip**, settled in **0.17 ms**.
- Without a damper the filter is stable only up to 5.5 W at 13.5 V.

## Topic reference — T16.6: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.7.14 | Resonant circuits | 52–54 | Q16.30 |
| §1.7.15 | LC filters | 54 | Q16.30 |
| §9.3.9 | Dropout voltages compared | 612 | Q16.29 |
| §9.3.12 | Linear regulator idiosyncrasies (reverse polarity, maximum input voltage, load dump) | 613–618 | Q16.26, Q16.27 |
| §9.4.1 | Power transistors and heatsinking | 624–627 | Q16.29 |
| §9.6.5 | Step-down (buck) converter | 642–647 | Q16.28, Q16.30 |
| §9.6.7 | Inverting converter | 648–649 | Q16.28 |
| §9.6.8 | Comments on the non-isolated converters | 649–651 | Q16.27 |
| §9.12.3 | Energy storage in capacitors | 688–690 | Q16.28 |
| §9.13.2 | Extending input-voltage range | 693 | Q16.29 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T16.7 High-voltage auxiliary supplies: flyback from 400/800 V, isolation, creepage, grounding topologies

## Question 31: An auxiliary flyback runs from the 800 V DC link and makes 24 V / 15 W for the gate drivers (L_m = 2 mH, n = 8:1, 100 kHz, DCM). What drain voltage must the switch withstand, where does it come from, and which device rating do you choose?

* **Source & Skill Tag:** [1] §9.6.10 Converters with transformers: the basic designs; §9.6.11 The flyback converter; §9.7.2 The dc-to-dc converter | Power Electronics & BMS
* **1. Direct Answer:**
When the switch turns off, the drain sees three stacked voltages: **the input (800 V)**, **the reflected output V_OR = n·(V_out + V_F) ≈ 210 V**, and a **leakage-inductance spike** on top, because the 60 µH leakage cannot pass its current to the secondary and rings with C_oss. The plateau is **1009 V**. Without a clamp the first peak reaches **1259 V**, already above a 1200 V SiC rating. An **RCD clamp** (D1 into 10 nF, bled by 61 kΩ) catches the leakage energy and holds the peak at **1095 V**, dissipating about 1.5 W. With 80 % derating even the plateau alone (1009 V) excludes a 1200 V part, so an 800 V aux flyback uses a **1700 V SiC MOSFET** (1095 V is 64 % of its rating), or a two-switch / stacked topology with 1200 V devices.

* **2. Step-by-Step Calculation:**
1. Peak current from the energy per cycle (DCM, 16.9 W out, about 19 W in with losses): `I_pk = √(2P/(L_m·f)) = √(2 × 19 W / (2 mH × 100 kHz)) ≈ 0.44 A` (simulated **0.44 A**).
2. On-time: `t_on = L_m·I_pk / V_in = 2 mH × 0.44 A / 800 V ≈ 1.1 µs` → D ≈ 0.1 (simulated 0.094).
3. Reflected voltage: `V_OR = n·(V_out + V_F) = 8 × (25.5 + 0.7) ≈ 210 V`. Plateau: `800 + 210 = 1010 V` (simulated **1009 V**).
4. Leakage energy per cycle: `½·L_lk·I_pk² = ½ × 60 µH × 0.44² = 5.8 µJ` → 0.58 W at 100 kHz, before the clamp's extra share.
5. Clamp loss: `P = ½·L_lk·I_pk²·f · V_C/(V_C − V_OR)`. With V_C ≈ 295 V: `0.58 W × 295/85 ≈ 2 W`, partly taken by winding loss; the 61 kΩ bleeder carries `295²/61 k = 1.4 W`.
6. Reset time: `t_reset = L_m·I_pk / V_OR = 2 mH × 0.44 / 210 ≈ 4.2 µs`. With t_on 1 µs this leaves about 5 µs idle per 10 µs cycle: deep DCM.

* **3. Tricky Points Top Companies Ask:**
- **Choosing n:** a higher n lowers the secondary voltage stress and the duty range, but raises V_OR and therefore the drain voltage. At 800 V, V_OR of 150–250 V is the usual compromise.
- **Why DCM for aux supplies:** no reverse-recovery loss in the output diode, a first-order control loop, and stable operation over a 5:1 input range. The cost is a higher peak current.
- **Leakage matters more at high voltage:** the reinforced isolation needed for 800 V (thick insulation, margin tape, spacing) increases leakage to 2–5 % of L_m. That is why the clamp is essential here.
- **Clamp voltage choice:** a clamp set too low (close to V_OR) dissipates the magnetizing energy too, and the loss climbs quickly as V_C → V_OR. Set V_C ≈ 1.5–2 × V_OR.
- **Start-up from 800 V:** the controller's start-up resistor or depletion-mode JFET also sees 800 V. A 1 MΩ start-up resistor wastes 0.64 W continuously, so high-voltage start-up circuits are switched off after start.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Input plus reflected plus spike.**" `V_DS = V_in + n·(V_out + V_F) + leakage spike`. At 800 V that is 1.0–1.3 kV: use 1700 V SiC and an RCD clamp.

* **5. Circuit Diagram:** ![KiCad schematic for Question 31](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_31.svg)
KiCad source: `schematics/kicad/q16_31.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: drain voltage of an 800 V auxiliary flyback with and without an RCD clamp, and primary and secondary currents](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_31.png)

**Key points (from the simulation):**

- Drain plateau **1009 V** = 800 V input + 209 V reflected output.
- Without a clamp the leakage spike reaches **1259 V**, above a 1200 V SiC rating.
- The RCD clamp (10 nF, 61 kΩ) holds the peak at **1095 V**: 64 % of a 1700 V SiC MOSFET.
- Primary peak **0.44 A** after about 1 µs; the secondary current ramps down over about 4 µs, then the core rings (DCM).

## Question 32: The same auxiliary flyback must keep the gate drivers alive from 150 V (pre-charge, low state of charge) up to 800 V. How do duty cycle and peak current change, and what limits the low end?

* **Source & Skill Tag:** [1] §9.6.11 The flyback converter; §9.6.12 Forward converters; §9.7.2 The dc-to-dc converter | Power Electronics & BMS
* **1. Direct Answer:**
In DCM every cycle stores `½·L_m·I_pk²` and delivers all of it, so for a fixed load **the peak current is set by the load, not by the input**: **0.44 A at 800 V, 0.40 A at 400 V, 0.43 A at 150 V** in the simulation. Only the on-time changes, inversely with V_in: **D = 0.09 / 0.22 / 0.58**. The reset time, `L_m·I_pk/V_OR ≈ 4 µs`, does not depend on V_in. So the cycle fills up as V_in falls: the idle gap shrinks from **4.9 µs to 3.7 µs to 0.1 µs**. At **150 V the converter is at the DCM/CCM boundary**. Lower input would push it into CCM (a right-half-plane zero in the loop, diode reverse recovery) or into the controller's maximum-duty limit. A flyback suits this 5:1 range well. A forward converter, whose output depends directly on D and which needs a core reset with D < 0.5, would not cover it.

* **2. Step-by-Step Calculation:**
1. Peak current: `I_pk = √(2P/(L_m·f)) ≈ 0.44 A`, independent of V_in.
2. On-time: `t_on = L_m·I_pk / V_in` → 800 V: 1.1 µs; 400 V: 2.2 µs; 150 V: 5.9 µs (simulated D = **0.094 / 0.223 / 0.582**).
3. Reset time: `t_reset = L_m·I_pk / V_OR = 2 mH × 0.44 / 210 V ≈ 4.2 µs` (simulated secondary conduction **4.1 µs** at every input).
4. DCM condition: `t_on + t_reset ≤ T = 10 µs` → `V_in,min = L_m·I_pk / (T − t_reset) = 2 mH × 0.44 / 5.8 µs ≈ 150 V`. Simulated idle gap at 150 V: **0.1 µs**.
5. Volt-second balance at the boundary: `V_in·D = V_OR·(1 − D)` → `D = 210/(150 + 210) = 0.58` ✓.
6. To extend the range below 150 V: lower the switching frequency (at 50 kHz: I_pk 0.62 A, t_reset 5.9 µs, V_in,min ≈ 90 V) or lower L_m. Lowering n makes it worse (smaller V_OR, longer reset).

* **3. Tricky Points Top Companies Ask:**
- **Why the gate drivers need power at low link voltage:** the active discharge, pre-charge diagnostics, and safe-state (active short circuit) must work at any link voltage. Many designs add a 12 V-fed backup flyback, diode-ORed with the HV aux.
- **Transformer saturation:** I_pk is the same at every input in DCM, so the core flux is too. Check B_pk = L_m·I_pk/(N_p·A_e) at the current-limit setting, not at nominal load.
- **Minimum on-time at 800 V:** t_on of 1 µs is fine. At light load it drops to about 200 ns, close to the controller's leading-edge blanking. The controller then has to skip cycles (burst mode), which makes audible noise and output ripple.
- **Quasi-resonant (valley) switching:** the core ringing after reset (visible in the plot) can be used to turn on at a valley, cutting the C_oss loss `½·C·V²·f`. With the drain at about 800 V and 100 pF that loss is up to 3.2 W at 100 kHz without valley switching, a fifth of the output power; the turn-on current spike also hurts EMI.
- **Regulation with a primary-side (auxiliary-winding) feedback** avoids an optocoupler across the reinforced barrier, but the leakage spike disturbs the sample. Sample after the ringing has died down.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**In DCM the load sets the peak, the input sets the on-time.**" The lowest input is where `t_on + t_reset` fills the whole period.

* **5. Circuit Diagram:** ![KiCad schematic for Question 32](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_32.svg)
KiCad source: `schematics/kicad/q16_32.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: primary and secondary currents of the auxiliary flyback at 800, 400 and 150 V input with the same load](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_32.png)

**Key points (from the simulation):**

- Peak primary current stays **0.40–0.44 A** from 800 V to 150 V; only the on-time changes.
- Duty cycle **0.09 / 0.22 / 0.58** at 800 / 400 / 150 V.
- Secondary conduction (reset) is about **4.1 µs** at every input voltage.
- Idle gap **4.9 / 3.7 / 0.1 µs**: at 150 V the flyback is at the DCM/CCM boundary.

## Question 33: The isolated gate-driver supply for a high-side SiC switch has 15 pF of primary-to-secondary capacitance. The phase node switches 800 V at 50 V/ns. What current flows into the low-voltage ground, what does it do to the MCU, and how do you fix it?

* **Source & Skill Tag:** [1] §8.16.1 Interfering signals; §8.16.2 Signal grounds; §9.6.10 Converters with transformers | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The secondary of the high-side supply sits on the phase node, so every switching edge pushes **i = C_io·dv/dt = 15 pF × 50 V/ns = 0.75 A** through the transformer's interwinding capacitance into the primary (low-voltage) side. With the stray inductance of the path the simulated peak is **1.39 A**. That current has to return to DC−, the source of the edge. If its only path is through the LV ground, the MCU ground and the chassis bond, about 5 cm of ground (50 nH) bounces by **31 V peak** for a few tens of ns: enough to corrupt ADC samples, reset the MCU or false-trigger a gate driver. Two fixes, in order of effect: **(1)** a **low-capacitance isolation transformer** (3 pF: 0.29 A, 11 V); **(2)** a **local return path**, a 2.2 nF Y-capacitor from the supply's primary ground to DC− right at the supply. The current still flows (1.05 A) but now goes around a short loop, and the MCU ground bounce drops to **3.1 V**.

* **2. Step-by-Step Calculation:**
1. Edge: 800 V in 16 ns → `dv/dt = 50 V/ns`.
2. Displacement current: `i = C·dv/dt = 15 pF × 50 V/ns = 0.75 A` (3 pF → 0.15 A).
3. The path (C_io in series with 150 nH of ground and bond wiring) rings at `f = 1/(2π√(150 nH × 15 pF)) ≈ 106 MHz`, so the peak overshoots to about 1.4 A (simulated **1.39 A**).
4. Ground bounce: `v = L·di/dt` across 50 nH. With the current rising by about 1 A in about 2.5 ns, `v ≈ 50 nH × 0.4 A/ns ≈ 20 V`; the ringing gives **31 V** peak in the simulation.
5. With the local 2.2 nF Y-cap: its impedance at 100 MHz is `1/(2π·100 MHz·2.2 nF) ≈ 0.7 Ω`, much lower than the 50 nH ground (31 Ω at 100 MHz), so almost all the current stays local → **3.1 V** bounce.
6. CMTI check: the driver and the isolated supply must be rated above the real dv/dt, with margin: 50 V/ns → choose ≥ 100 V/ns (100 kV/µs) parts.

* **3. Tricky Points Top Companies Ask:**
- **"It's isolated, so no current crosses the barrier."** Galvanic isolation blocks DC and low-frequency current only. At 50 V/ns, 15 pF is an impedance of only a few ohms.
- **Barrier capacitance is a data-sheet number:** isolated DC/DC modules for SiC gate drives specify C_io, typically 2–10 pF. General-purpose modules have 20–50 pF and are not suitable for the high side of an 800 V bridge.
- **Where the Y-cap goes matters:** it must return the current to the switching cell's DC−, close to the supply. A Y-cap to chassis at the far end of the board only moves the problem.
- **The low-side supplies see it too:** they swing with DC− relative to chassis (Q16.34), so their C_io carries the CM current of the whole DC link. Use the same rules.
- **Symptom on the bench:** MCU resets, ADC spikes or SPI errors that appear only above a certain DC-link voltage or with fast gate resistors. A common-mode current probe on the LV harness shows nanosecond pulses at every edge.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Picofarads times volts-per-nanosecond equals amperes.**" `15 pF × 50 V/ns = 0.75 A` on every edge. Keep C_io small and give that current a short way home.

* **5. Circuit Diagram:** ![KiCad schematic for Question 33](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_33.svg)
KiCad source: `schematics/kicad/q16_33.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: phase-node edges, common-mode current through the barrier capacitance and LV ground bounce for 15 pF, 3 pF and 15 pF with a local Y-capacitor](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_33.png)

**Key points (from the simulation):**

- 15 pF at 50 V/ns: **1.39 A** peak common-mode current per edge (0.75 A ideal plus ringing).
- That current through 50 nH of LV ground gives **31 V** peak ground bounce at the MCU.
- A 3 pF low-capacitance transformer: **0.29 A**, **11 V**.
- A 2.2 nF local Y-cap to DC−: the current still flows (1.05 A) but stays local, and the bounce falls to **3.1 V**.

## Question 34: An 800 V traction system is floating (IT system): HV+ and HV− are not connected to chassis. What voltage does the isolation barrier of the low-voltage side see, and what happens to it after an insulation fault? Which value do you use for creepage?

* **Source & Skill Tag:** [1] §8.16.2 Signal grounds; §8.16.3 Grounding between instruments; §9.7.1 The ac-to-dc input stage | Power Electronics & BMS
* **1. Direct Answer:**
In a healthy IT system the Y-capacitors and the insulation resistances (equal on both sides) centre the DC link on chassis: **HV+ = +400 V, HV− = −400 V**. A phase node switching between the rails then swings **±400 V** against chassis: **396 V rms** in the simulation. After a **single insulation fault from HV− to chassis**, nothing trips (that is the point of an IT system), but the whole link shifts: **HV+ = +800 V, HV− = 0 V**, and the phase node swings **0 … 800 V (562 V rms, 796 V peak)**. Every LV-to-HV barrier must be designed for this faulted case, because the vehicle may keep running with one fault until service. So the working voltage for creepage is **800 V DC** (HV+ to chassis), not 400 V. For pollution degree 2 and material group III, IEC 60664-1 gives about **8 mm basic and 16 mm reinforced** creepage at 800 V. Clearance is set separately by the impulse voltage (overvoltage category).

* **2. Step-by-Step Calculation:**
1. Healthy: equal Y-caps (2 × 100 nF) and R_iso (2 × 2 MΩ) → each rail sits at ±U/2 = **±400 V**.
2. Phase node vs chassis: square wave ±400 V → `V_rms = 400 V` (simulated **396 V**).
3. Fault HV− → chassis through 1 kΩ: HV− → 0 V, HV+ → 800 V within `τ ≈ 1 kΩ × 200 nF = 0.2 ms`.
4. Phase node: 0/800 V square, 50 % duty → `V_rms = 800/√2 = 566 V` (simulated **562 V**), peak 800 V (simulated **796 V**).
5. Working voltage for the barrier: the highest of the DC and rms values across it → **800 V DC** (HV+ to chassis after the fault).
6. Creepage (IEC 60664-1, PD2, material group III): 800 V → about **8.0 mm basic**; reinforced (LV side touchable) → **16 mm**. Material group I (CTI ≥ 600) reduces this to about 4 mm basic / 8 mm reinforced.

* **3. Tricky Points Top Companies Ask:**
- **Why IT and not grounded?** One fault does not create a short or a shock path. The insulation monitor (Q16.35) reports it, and the car can still drive home. A second fault on the other rail would be a short, so the first one must be found.
- **Reinforced vs basic:** a barrier between HV and anything a person can touch (12 V, CAN, the chassis-referenced MCU) needs reinforced (or double) insulation. Gate-driver isolators between HV domains need only basic.
- **Partial discharge:** the PWM edges at the barrier add a repetitive peak (here 800 V). The isolator's VIORM (repetitive peak) must cover it, and its lifetime depends on the working voltage. Check VIOWM ≥ 800 V DC for an 800 V system.
- **Creepage on the PCB:** add slots under isolators to reach 8–16 mm on the board surface. Conformal coating can reduce the pollution degree only if the standard allows it for the product.
- **Y-capacitance is limited:** the same Y-caps that centre the link hold energy that can shock someone after a fault. ISO 6469-3 limits it to 0.2 J (Q16.35).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Floating today, one rail on chassis tomorrow.**" Size every HV barrier for the full link voltage to chassis (800 V), not half of it.

* **5. Circuit Diagram:** ![KiCad schematic for Question 34](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_34.svg)
KiCad source: `schematics/kicad/q16_34.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: phase node and DC rails against chassis in a floating 800 V system before and after an HV− insulation fault](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_34.png)

**Key points (from the simulation):**

- Healthy IT system: rails at **+402 / −398 V**, phase node **±400 V (396 V rms)** against chassis.
- After an HV− fault: rails move to **+799 / −1 V** within about 0.5 ms.
- The phase node then swings **0 … 800 V (562 V rms, 796 V peak)**.
- Design the barrier for 800 V DC working voltage: about 8 mm basic / 16 mm reinforced creepage (PD2, material group III).

## Question 35: How does an insulation monitoring device (IMD) measure R_iso of a floating HV system, and why does too much Y-capacitance make it report a fault that is not there?

* **Source & Skill Tag:** [1] §1.4.2 RC circuits: V and I versus time; §8.16.3 Grounding between instruments | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The IMD injects a low-frequency square wave (here **±50 V at 0.5 Hz**) between chassis and the HV system through a measuring resistor R_m (100 kΩ). The battery is an AC short, so both rails act as one node, and the insulation resistance R_iso and the total Y-capacitance C_Y appear in parallel from that node to chassis. Once C_Y has charged, the voltage across R_m gives R_iso: `R_iso = R_m·(U/V_m − 1)`. The simulation reads **999 kΩ** for a healthy 1 MΩ system and **50 kΩ** for a fault. The catch is the time constant `τ = (R_m ∥ R_iso)·C_Y`. With 1 µF, τ = 91 ms and the reading has settled long before the end of each 1 s half-period. With **4 µF**, τ = 364 ms. The charging current has not died away when the IMD samples, so it reports **320 kΩ** for a healthy system. That is below the common 500 Ω/V alarm level (400 kΩ at 800 V): a false alarm. Either the IMD slows down (a longer half-period, ≥ 5τ), or the Y-capacitance is reduced. 4 µF also breaks the 0.2 J touch-energy limit.

* **2. Step-by-Step Calculation:**
1. Settled divider: `V_m = U·R_m/(R_m + R_iso)`. For 1 MΩ: `50 × 0.1/1.1 = 4.55 V` (simulated **4.55 V**) → `R_iso = 100 kΩ × (50/4.55 − 1) = 999 kΩ`.
2. Fault 50 kΩ: `V_m = 50 × 100/150 = 33.3 V` → **50 kΩ**.
3. Time constant: `τ = (R_m ∥ R_iso)·C_Y` → 1 MΩ, 1 µF: 91 ms; 50 kΩ, 1 µF: 33 ms; 1 MΩ, 4 µF: **364 ms**.
4. Each half period starts with a 100 V step (from −50 to +50 V). The sample is taken 0.8–1 s into it, at about 2.4τ for 4 µF. The charging current left is `e^(−2.4) ≈ 9 %` of the step, which adds about 7 V to V_m and makes R_iso look like **320 kΩ**.
5. Required half period: `≥ 5τ = 1.8 s` for 4 µF (an IMD cycle of about 4 s or more).
6. Alarm limits (UN ECE R100 / ISO 6469-3): 100 Ω/V for DC-only systems (80 kΩ at 800 V), 500 Ω/V where AC circuits are connected (400 kΩ). Touch energy: `½·C·U² ≤ 0.2 J` → `C ≤ 0.4 J / (800 V)² = 0.63 µF` per rail.

* **3. Tricky Points Top Companies Ask:**
- **Why a low-frequency square wave and not DC?** DC would be offset by the battery's own voltage asymmetry and by a fault's position along the stack. Alternating the polarity cancels these offsets.
- **Every connected unit adds Y-capacitance:** the inverter, the on-board charger, the DC/DC and the heater each bring 50–500 nF. During DC fast charging the station's capacitance adds too. The IMD must be set for the worst case, or the ECUs must reduce their Y-caps.
- **The IMD's own leakage is part of the budget:** its R_m and coupling network form a permanent path to chassis. Only one IMD may be active in the system (the charger station switches its own off).
- **Symptom on the bench:** the insulation warning appears only when a particular unit is connected, or only at the start of a drive, and disappears after a few seconds. The cause is C_Y, not a real fault. Measure R_iso with a megger at 500–1000 V DC to confirm.
- **Fault location:** the position of a fault along the battery can be estimated from the shift of the rail voltages against chassis (Q16.34).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Read after 5τ, not before.**" R_iso comes from the settled current, C_Y sets how long you must wait, and `½·C_Y·U² ≤ 0.2 J` caps how big C_Y may be.

* **5. Circuit Diagram:** ![KiCad schematic for Question 35](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_35.svg)
KiCad source: `schematics/kicad/q16_35.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: IMD measuring-resistor voltage for a healthy system, an insulation fault, and a healthy system with four times the Y-capacitance](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_35.png)

**Key points (from the simulation):**

- Healthy 1 MΩ with 1 µF: settles to 4.55 V → **999 kΩ**, τ = 91 ms.
- 50 kΩ fault: 33.3 V → **50 kΩ**, τ = 33 ms: below the 80 kΩ (100 Ω/V) limit, a real alarm.
- Healthy 1 MΩ with 4 µF: τ = 364 ms, still charging at the sample → reads **320 kΩ**, a false 500 Ω/V alarm.
- Keep the half-period ≥ 5τ and C_Y ≤ 0.63 µF per rail (0.2 J at 800 V).

## Topic reference — T16.7: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.4.2 | RC circuits: V and I versus time | 21–25 | Q16.35 |
| §8.16.1 | Interfering signals | 579–582 | Q16.33 |
| §8.16.2 | Signal grounds | 582–583 | Q16.33, Q16.34 |
| §8.16.3 | Grounding between instruments | 583–588 | Q16.34, Q16.35 |
| §9.6.10 | Converters with transformers: the basic designs | 653–655 | Q16.31, Q16.33 |
| §9.6.11 | The flyback converter | 655–656 | Q16.31, Q16.32 |
| §9.6.12 | Forward converters | 656–659 | Q16.32 |
| §9.7.1 | The ac-to-dc input stage | 660–662 | Q16.34 |
| §9.7.2 | The dc-to-dc converter | 662–665 | Q16.31, Q16.32 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T16.8 Power-factor correction for on-board chargers

## Question 36: Why can an on-board charger not use a plain diode bridge and bulk capacitor on the AC input? Quantify the power factor and harmonics at 1 kW.

* **Source & Skill Tag:** [1] §1.7.6 Power in reactive circuits; §9.5.3 dc components; §9.7.1 The ac-to-dc input stage (C. Power-factor correction) | Power Electronics & BMS
* **1. Direct Answer:**
A capacitor-input rectifier conducts only when the line voltage is above the capacitor voltage, a short window around each crest. All the charge for a half cycle flows in about 2 ms, so the line current is a narrow pulse: at 1 kW the simulation gives **31.5 A peak and 8.9 A rms**, while the useful current would be 4.5 A rms. The power factor is **0.51** and the current THD **159 %**. The 3rd, 5th and 7th harmonics (4.5, 3.9 and 3.2 A) are about twice the **IEC 61000-3-2 class A** limits, and every one from 3 to 19 fails. A 3.3–7.4 kW single-phase charger would draw a 16–32 A breaker's worth of rms current while delivering half the power. **PFC** shapes the input current into a sine in phase with the voltage. The charger then looks like a resistor `R_e = V²/P` (51 Ω at 1 kW): **6.4 A peak, 4.54 A rms, PF 1.00**.

* **2. Step-by-Step Calculation:**
1. PF definition: `PF = P / (V_rms·I_rms)`. With distortion but no phase shift, `PF = I₁/I_rms = 1/√(1 + THD²)`.
2. Bridge + capacitor: `PF = 1044 W / (230 V × 8.89 A) = 0.51`; check: `1/√(1 + 1.59²) = 0.53` ✓.
3. Ideal PFC: `I_rms = P/V = 1044/230 = 4.54 A`, `I_pk = √2 × 4.54 = 6.4 A`.
4. The rectifier's rms current is `8.89/4.54 = 2×` higher: twice the I²R loss in the cord, fuse, EMI filter and bridge (four times the loss for the same copper).
5. Class A limits (h3/h5/h7): 2.30 / 1.14 / 0.77 A. Simulated: 4.45 / 3.93 / 3.23 A → fails by 2–4×.
6. DC ripple without PFC: 268–326 V (58 V pk-pk) on 470 µF at 1 kW.

* **3. Tricky Points Top Companies Ask:**
- **Power factor is not only cos φ:** here the current is in phase with the voltage (cos φ ≈ 1), but the distortion alone makes PF 0.51. Displacement and distortion both count.
- **Which standard applies:** on-board chargers connected to the public grid must meet IEC 61000-3-2 (≤ 16 A per phase) or IEC 61000-3-12 (16–75 A), plus the automotive charging standards (IEC 61851). Most OEM specifications ask for PF ≥ 0.99 above 50 % load.
- **Why the line impedance matters:** a weak grid (higher source impedance) widens the conduction angle and lowers the peak. The worst case for harmonics is a stiff grid.
- **Neutral current in three-phase sites:** the 3rd harmonics of single-phase chargers on different phases add in the neutral instead of cancelling.
- **Passive PFC (a big 50 Hz inductor) is not an option at kW level:** it is heavy and gives only PF ≈ 0.9.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A capacitor-input rectifier sips at the crest.**" PF ≈ 0.5–0.65 and I_rms ≈ 2 × P/V. An active PFC makes the charger look like a resistor.

* **5. Circuit Diagram:** ![KiCad schematic for Question 36](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_36.svg)
KiCad source: `schematics/kicad/q16_36.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: line current of a diode bridge with 470 µF compared with an ideal PFC at 1 kW, and the harmonic currents against IEC 61000-3-2 class A limits](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_36.png)

**Key points (from the simulation):**

- Bridge + 470 µF at 1 kW: **31.5 A** current pulses, **8.89 A rms**, **PF 0.51**, **THD 159 %**.
- Ideal PFC: sinusoidal **6.4 A peak**, **4.54 A rms**, **PF 1.000**.
- Harmonics 3–19 all exceed the class A limits; the 3rd is 4.45 A against 2.30 A.
- Same power, half the rms current: the PFC halves the current rating of everything on the AC side.

## Question 37: Explain how a CCM boost PFC shapes the input current. For 3.3 kW, 230 V → 400 V, L = 500 µH and a ±1.5 A hysteresis current loop, what switching frequency do you get, and where is it highest?

* **Source & Skill Tag:** [1] §9.6.6 Step-up (boost) converter; §9.6.9 Voltage mode and current mode; §9.7.1 The ac-to-dc input stage (C. Power-factor correction) | Power Electronics & BMS
* **1. Direct Answer:**
The boost converter sits after the bridge, so its input voltage is `|v_in|`, a rectified sine from 0 to 325 V. Its output (400 V) must be above the line peak. An **inner current loop** forces the inductor current to follow a reference `i_ref = k·|v_in|`, a rectified sine in phase with the line. A **slow outer voltage loop** (10–20 Hz) adjusts k to hold 400 V. In the simulation the inductor current stays within the ±1.5 A band around the reference throughout the half cycle: input **PF 0.998, THD 1.0 %**. With hysteretic control the switching frequency varies over the line cycle: `f_sw = |v_in|·(V_o − |v_in|)/(L·Δi·V_o)`. It is highest, **66 kHz**, where `|v_in| = V_o/2 = 200 V`, falls to **48 kHz** at the 325 V crest, and drops to about 10 kHz near the zero crossings. Production controllers use fixed-frequency average-current mode (65–100 kHz) instead. The ripple is then largest at `|v_in| = V_o/2`: `Δi_max = V_o/(4·L·f_sw)`.

* **2. Step-by-Step Calculation:**
1. Peak input current: `I_pk = √2·P/V_rms = √2 × 3300/230 = 20.3 A` (reference set to 20.9 A with 3 % for losses).
2. Duty cycle: `D = 1 − |v_in|/V_o` → 1 at the zero crossing, `1 − 325/400 = 0.19` at the crest.
3. Hysteretic frequency: `t_on = L·Δi/|v_in|`, `t_off = L·Δi/(V_o − |v_in|)` with Δi = 3 A.
4. At |v_in| = 200 V: `f = 200 × 200 / (500 µH × 3 A × 400 V) = 66.7 kHz` (simulated **66 kHz**).
5. At the crest, 325 V: `f = 325 × 75 / (500 µ × 3 × 400) = 40.6 kHz` (simulated about 48 kHz).
6. For fixed 65 kHz with 20 % ripple at the crest: `Δi_max = 400/(4 × L × 65 kHz) ≤ 4 A` → `L ≥ 385 µH`.

* **3. Tricky Points Top Companies Ask:**
- **Why boost:** its input inductor is in series with the line, so the input current is continuous and easy to shape. The cost: V_o must exceed the line peak (≥ 380 V for 265 V AC), so the DC link is 380–420 V.
- **The voltage loop must be slow:** the DC link has a 100 Hz ripple (Q16.38). A fast voltage loop puts that ripple into the reference amplitude k, adding 3rd-harmonic current. Bandwidth 10–20 Hz, or a notch at 100 Hz.
- **Zero-crossing distortion:** near the zero crossing the available voltage is too small to raise the current fast enough, and the bridge diodes' capacitance adds a cusp. Feed-forward of the duty (`D_ff = 1 − |v_in|/V_o`) fixes most of it.
- **Bridgeless totem-pole PFC:** at 3.3–11 kW the diode bridge loses about `2 × 0.9 V × 14.6 A ≈ 26 W`. A totem-pole with a GaN or SiC high-frequency leg and a slow MOSFET line-frequency leg removes the bridge and allows bidirectional operation (vehicle-to-grid). It needs a CCM-capable switch with no reverse-recovery charge, which rules out silicon MOSFETs.
- **Interleaving:** two 1.65 kW phases at 180° cancel much of the ripple current, halving the input-filter size.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**The current follows the voltage, the output stays above the peak.**" Inner fast current loop (sine shape), outer slow voltage loop (amplitude). Ripple and hysteretic frequency peak at `|v_in| = V_o/2`.

* **5. Circuit Diagram:** ![KiCad schematic for Question 37](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_37.svg)
KiCad source: `schematics/kicad/q16_37.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: inductor current of a 3.3 kW boost PFC tracking a rectified-sine reference, a zoom at the crest, and the switching frequency over the line cycle](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_37.png)

**Key points (from the simulation):**

- The inductor current tracks `k·|v_in|` within the ±1.5 A band: input **PF 0.998, THD 1.0 %** at 3.4 kW.
- Switching frequency **66 kHz** maximum where |v_in| ≈ 200 V = V_o/2; about **48 kHz** at the crest.
- It falls to **about 10 kHz** near the zero crossings, where the current is small.
- Without a voltage loop the output drifts (378–404 V here): the outer loop sets the reference amplitude.

## Question 38: A 3.3 kW single-phase PFC feeds a 400 V DC link. How big is the 100 Hz ripple with 470 µF and with 1.5 mF, and what happens during a 10 ms line dropout?

* **Source & Skill Tag:** [1] §9.5.3 dc components; §9.7.2 The dc-to-dc converter | Power Electronics & BMS
* **1. Direct Answer:**
With unity power factor the input power is `p(t) = 2P·sin²(ωt) = P·(1 − cos 2ωt)`. It pulses between 0 and 6.6 kW at **100 Hz**, while the DC/DC stage behind the link takes a constant 3.3 kW. The DC-link capacitor stores and returns the difference, and its voltage ripples by `ΔV_pp = P/(ω·C·V)`: **56 V pk-pk with 470 µF**, **18 V with 1.5 mF**. The ripple current in the capacitor is `P/(√2·V) = 5.8 A rms` at 100 Hz, whatever its value. A **10 ms dropout** (one line cycle) leaves the link to supply 33 J alone. 470 µF at 400 V holds only 37.6 J, so the link collapses to **49 V**: the DC/DC trips its UVLO and charging stops. 1.5 mF dips to **331 V**, stays above a 300 V UVLO, and the PFC voltage loop then recharges it.

* **2. Step-by-Step Calculation:**
1. Ripple: the capacitor absorbs ±P/(2ω) joules around its mean, so `ΔV_pp = P/(ω·C·V) = 3300/(314 × 470 µF × 400) = 56 V` (simulated **56 V**). With 1.5 mF: `17.5 V`.
2. Capacitor ripple current: `I_C,rms = P/(√2·V) = 3300/(1.41 × 400) = 5.8 A` at 100 Hz, plus the switching-frequency ripple of the PFC and DC/DC.
3. Dropout energy: `E = P·t = 3.3 kW × 10 ms = 33 J`.
4. Final voltage: `V₂ = √(V₁² − 2E/C)`. 1.5 mF: `√(400² − 66/1.5 m) = √(160 000 − 44 000) = 341 V` (simulated **331 V**, starting from the ripple trough). 470 µF: `400² − 66/470 µ < 0` → collapse (simulated 49 V).
5. Hold-up capacitance for 10 ms down to 300 V: `C = 2·P·t/(V₁² − V₂²) = 66/(160 000 − 90 000) = 0.94 mF` → 1–1.5 mF with tolerance and ageing.
6. Lifetime: an electrolytic capacitor's ripple current rating at 100 Hz and 105 °C limits it; 5.8 A rms needs several parallel 450 V parts.

* **3. Tricky Points Top Companies Ask:**
- **The ripple belongs to single-phase charging:** in a three-phase charger the instantaneous power of a balanced system is constant, so the DC link needs no 100 Hz storage and can use small film capacitors.
- **Where the ripple goes if the capacitor is small:** into the battery as a 100 Hz current. Some OEMs specify a maximum battery ripple current; others use an "active power decoupling" stage to cut the capacitor size.
- **Hold-up is a spec choice:** for a charger, riding through a 10–20 ms grid dip avoids restarting the charging session (and a fault code in the charge station). A server PSU must hold up for 10–20 ms by standard.
- **Film vs electrolytic:** film capacitors take ripple current much better per µF but cost more per joule. 800 V platforms with two-stage chargers often use film for the 100 Hz buffer only when the DC/DC can tolerate a large ripple.
- **Voltage-loop design:** the 100 Hz ripple sets the loop bandwidth (10–20 Hz). The dropout recovery in the plot takes about 50 ms for that reason.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Single-phase power breathes at twice the line frequency.**" `ΔV_pp = P/(ω·C·V)`, `I_C = P/(√2·V)`, and hold-up `C = 2Pt/(V₁² − V₂²)`.

* **5. Circuit Diagram:** ![KiCad schematic for Question 38](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_38.svg)
KiCad source: `schematics/kicad/q16_38.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: PFC output current pulsating at 100 Hz and the DC-link voltage with 470 µF and 1.5 mF, including a 10 ms line dropout](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_38.png)

**Key points (from the simulation):**

- PFC output current pulses between 0 and 16.5 A at **100 Hz**; the load takes a constant 8.25 A.
- DC-link ripple **56 V pk-pk** with 470 µF, **18 V** with 1.5 mF.
- 10 ms dropout: 470 µF collapses to **49 V** (below the 300 V UVLO); 1.5 mF dips to **331 V** and rides through.
- After the dropout the slow voltage loop recharges the link over about 50 ms.

## Question 39: The charger is plugged in at the crest of the line voltage with an empty 1 mF bulk capacitor. What inrush current flows, and how do a precharge resistor and bypass relay fix it? When may the relay close?

* **Source & Skill Tag:** [1] §9.5.1 ac-line components; §9.7.1 The ac-to-dc input stage (B. Inrush current) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
An empty capacitor is a short circuit. Plugged in at the 325 V crest, only the line and wiring impedance (0.25 Ω + 20 µH here) limits the current: **847 A peak** and **185 A²s**, enough to trip the breaker, weld relay contacts and stress the bridge diodes' I²t rating. A **10 Ω precharge resistor** limits the first peak to **31.5 A** (`325 V/10 Ω`) and charges the capacitor over several cycles. The resistor must absorb `½·C·V² = 53 J` per plug-in, a pulse rating, not a continuous one. A **bypass relay** then shorts the resistor for normal operation. It must close only when the capacitor is close to the line peak. Closed too early (40 ms, at 256 V) it causes its own **176 A** inrush. Closed at 150 ms (312 V, after the capacitor reached 95 % of the peak at 130 ms), the remaining step is only **29 A**. The PFC must not start switching before the relay has closed.

* **2. Step-by-Step Calculation:**
1. Unlimited: series R 0.25 Ω and L 20 µH with C 1 mF → `Z₀ = √(L/C) = 0.14 Ω` < R, so the peak is set mainly by R: `I ≈ 325/(0.25 + ESR) ≈ 850–1000 A` (simulated **847 A**).
2. I²t: `≈ I_pk²·τ/2` with `τ ≈ R·C = 0.25 ms` → `850² × 0.25 m/2 ≈ 90 A²s`; the simulated 185 A²s includes the slower tail.
3. With 10 Ω: `I_pk = 325/10.25 = 31.7 A` (simulated **31.5 A**), `τ = R·C = 10 ms`. The bridge conducts only near each crest, so 95 % charge takes about 13τ: **130 ms**.
4. Resistor energy: `E = ½·C·V² = ½ × 1 mF × 325² = 53 J`, independent of R. A wirewound or PTC part rated for that pulse (and for repeated plug-ins) is needed.
5. Relay step: `ΔV/(R_line) = (325 − 312)/0.25 ≈ 50 A`, reduced by the line inductance → simulated **29 A**. At 40 ms: `325 − 256 = 69 V` → **176 A**.
6. Bypass relay rating: it carries the full input current (16–32 A rms), so the precharge resistor carries current only during start-up.

* **3. Tricky Points Top Companies Ask:**
- **NTC vs resistor + relay:** an NTC thermistor is cheap but hot in operation (losses at 16 A) and does not limit the inrush after a short dropout, because it is still hot. At kW level, a resistor (or PTC) + relay is standard.
- **Check the relay timing against the voltage, not a timer:** measure the bulk voltage and close at ≥ 90–95 % of the rectified line peak. A low line voltage or a larger capacitor stretches the charging time.
- **Plug-in at the crest is the worst case**, but the design must assume it: the moment of contact is random.
- **The vehicle side has a second precharge:** the HV battery's precharge into the inverter DC link (T16.6) follows the same rules with a DC source.
- **Bench symptom:** breakers that trip occasionally on plug-in, or a relay that sticks closed after some hundred cycles (welded contacts from closing with a large voltage difference).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**An empty capacitor is a short; the resistor pays ½CV² once.**" Close the bypass only when the capacitor is within 5 % of the line peak.

* **5. Circuit Diagram:** ![KiCad schematic for Question 39](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_39.svg)
KiCad source: `schematics/kicad/q16_39.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: inrush current into an empty 1 mF capacitor without limiting, and with a 10 ohm precharge resistor and a bypass relay closing at 40 ms and 150 ms](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_39.png)

**Key points (from the simulation):**

- No limiting, plug-in at the crest: **847 A** peak, **185 A²s**.
- 10 Ω precharge: **31.5 A** peak; the capacitor reaches 95 % of the line peak after **130 ms**.
- Bypass relay at 40 ms (capacitor at 256 V): **176 A** spike. At 150 ms (312 V): **29 A**.
- The resistor absorbs ½·C·V² = 53 J per plug-in, whatever its value.

## Question 40: At full load the charger's PF is 0.999, but at 50 W (trickle or standby) it drops to about 0.8. Why, and what can you do about it?

* **Source & Skill Tag:** [1] §1.7.4 Reactance of capacitors and inductors; §1.7.6 Power in reactive circuits; §9.5.1 ac-line components | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The EMI filter in front of the PFC contains **X-capacitors** across the line (here 2.2 µF in total). They draw a reactive current `I_X = V·ωC = 230 V × 314 × 2.2 µF = 0.16 A` that **leads the voltage by 90°**, independent of load. At 3.3 kW (14 A) that is negligible. At 50 W the real current is only 0.22 A, so the total current leads by **36°** and **PF = 0.81** (simulated). At 25 W it is **0.56**. Remedies: **(1)** a PFC controller that shifts its current reference by the X-cap current (subtract `C·dv/dt` from the reference, or apply phase compensation at light load); **(2)** less X-capacitance, with more filtering by common-mode chokes and Y-caps; **(3)** switching part of the X-capacitance out at light load. Also required: X-cap discharge resistors (or an active discharge IC), because the plug pins must fall below 60 V within 1 s after unplugging.

* **2. Step-by-Step Calculation:**
1. X-cap current: `I_X = V·2πf·C = 230 × 314 × 2.2 µF = 0.159 A`.
2. Load current at 50 W: `I_R = P/V = 50/230 = 0.217 A`.
3. Phase angle: `φ = atan(I_X/I_R) = atan(0.159/0.217) = 36°` → `PF = cos 36° = 0.81` (simulated **0.807**).
4. 100 W: `atan(0.159/0.435) = 20°` → PF 0.94 (simulated **0.939**). 400 W: PF **0.996**. 3.3 kW: **1.000**.
5. Reactive power: `Q = V·I_X = 230 × 0.159 = 37 var` at every load.
6. Discharge: `τ = R·C ≤ 1 s/ln(325/60)` → `R ≤ 0.59 s/2.2 µF = 270 kΩ`, which dissipates `230²/270 k = 0.2 W` continuously, a large share of a standby budget. Active X-cap discharge ICs avoid this loss.

* **3. Tricky Points Top Companies Ask:**
- **The PFC cannot see the X-cap current:** the current sensor is after the bridge, but the X-cap is in front of it. The PFC's own current is perfect, the line current is not.
- **Specifications are usually given from 20–50 % load upward:** check whether the OEM PF requirement applies at the minimum charging power (e.g. top-up or cell-balancing phases), which is where it fails.
- **Inductive loads lag, X-caps lead:** in a site with motors (lagging), the charger's leading current partly compensates. That does not help the charger's own compliance test.
- **CM choke vs X-cap trade-off:** differential-mode attenuation can also come from the leakage inductance of the CM choke, which allows smaller X-caps for the same conducted emission (Q16.30 discusses filter damping).
- **Safety rule:** X-capacitors must be safety-rated (X1/X2) because they sit directly across the mains; Y-capacitors line-to-earth are limited by the touch-current requirement.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**The X-cap current is fixed, the load current is not.**" `I_X = V·ωC` (0.16 A per 2.2 µF at 230 V/50 Hz). PF drops below 0.9 once the load current is less than about twice I_X.

* **5. Circuit Diagram:** ![KiCad schematic for Question 40](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_40.svg)
KiCad source: `schematics/kicad/q16_40.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: line current leading the voltage at 50 W due to 2.2 µF of X-capacitors, and power factor versus input power from 25 W to 3.3 kW](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_40.png)

**Key points (from the simulation):**

- X-capacitor current **0.16 A**, leading by 90° at every load.
- At 50 W the line current leads by **36°**: **PF 0.81**.
- PF **0.56 / 0.81 / 0.94 / 0.98 / 1.00** at 25 / 50 / 100 / 200 / 400 W.
- Above about 400 W the X-caps no longer matter (PF ≥ 0.996).

## Topic reference — T16.8: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.7.4 | Reactance of capacitors and inductors | 45–46 | Q16.40 |
| §1.7.6 | Power in reactive circuits | 47–48 | Q16.36, Q16.40 |
| §9.5.1 | ac-line components | 629–632 | Q16.39, Q16.40 |
| §9.5.3 | dc components | 633–634 | Q16.36, Q16.38 |
| §9.6.6 | Step-up (boost) converter | 647–648 | Q16.37 |
| §9.6.9 | Voltage mode and current mode | 651–653 | Q16.37 |
| §9.7.1 | The ac-to-dc input stage (A. dual voltage, B. inrush current, C. power-factor correction) | 660–662 | Q16.36, Q16.37, Q16.39 |
| §9.7.2 | The dc-to-dc converter | 662–665 | Q16.38 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T16.9 Thermal design: junction temperature, Rth chain, transient thermal impedance, thermal simulation

## Question 41: An inverter switch dissipates 150 W. Its R_th,jc is 0.15 K/W, the thermal interface (TIM) 0.10 K/W and the cold plate to coolant 0.12 K/W, with 65 °C coolant. What is the junction temperature, and what happens when the TIM dries out to 0.20 K/W?

* **Source & Skill Tag:** [1] §9.4.1 Power transistors and heatsinking (A. Thermal resistance, B. Comments on heatsinks) | Power Electronics & BMS
* **1. Direct Answer:**
Heat flows in series from the junction through the die, solder and substrate (R_th,jc), the thermal interface (R_th,ch) and the cold plate into the coolant (R_th,h). Like current through series resistors, the temperature drops add: `T_j = T_coolant + P·ΣR_th = 65 + 150 × 0.37 = 120.5 °C`. The simulation gives the same layer temperatures: **case 98.0 °C, cold plate 83.0 °C, junction 120.5 °C**. The drops are 22.5 K in the module, 15 K in the TIM and 18 K in the cold plate. A dried-out or pumped-out TIM doubles its drop to 30 K and raises the junction to **135.5 °C**, with no change visible at the coolant or the cold plate. In the electrical analogue, 1 W is 1 A, 1 K is 1 V, 1 K/W is 1 Ω and 1 J/K is 1 F. Each layer also has a heat capacity, so the temperatures settle at different speeds: the die in about 0.1 s and the cold plate in about 8 s. The junction reaches 63 % of its rise after 0.79 s.

* **2. Step-by-Step Calculation:**
1. Total thermal resistance: `ΣR_th = 0.15 + 0.10 + 0.12 = 0.37 K/W`.
2. Junction: `T_j = 65 + 150 × 0.37 = 120.5 °C` (simulated **120.5 °C**).
3. Layer by layer: `T_plate = 65 + 150 × 0.12 = 83.0 °C`; `T_case = 83.0 + 150 × 0.10 = 98.0 °C`; `T_j = 98.0 + 150 × 0.15 = 120.5 °C`.
4. TIM at 0.20 K/W: `T_j = 65 + 150 × 0.47 = 135.5 °C` (+15 K).
5. Allowed loss for T_j,max = 175 °C with 10 K margin: `P_max = (165 − 65)/0.37 = 270 W`; with the dried TIM: `100/0.47 = 213 W`.
6. A TIM's R_th per area: `R = t/(k·A)`. A 50 µm paste with k = 3 W/(m·K) under a 15 × 15 mm area: `50e-6/(3 × 2.25e-4) = 0.074 K/W`. Paste thickness and coverage matter as much as k.

* **3. Tricky Points Top Companies Ask:**
- **Datasheet R_th,jc assumes an ideal case:** it is measured with the case held at a fixed temperature by an ideal heat sink. Real cold plates spread heat unevenly, so the chip in the middle of a multi-chip module runs hotter than the R_th,jc suggests.
- **Thermal coupling between switches:** six switches on one cold plate heat each other. The cold-plate term should use the total module loss over a shared R_th (or a coupling matrix), not only the one switch's loss.
- **Losses rise with temperature:** R_DS(on) of a SiC MOSFET rises about 1.3–1.5× from 25 to 150 °C. Iterate: loss at estimated T_j → new T_j → new loss. With a weak cooling path this can run away.
- **TIM degradation in service:** paste pumps out under thermal cycling and dries out at high temperature. Direct-cooled pin-fin baseplates and sintered or soldered joints remove the TIM altogether, which is why automotive modules use them.
- **Coolant temperature is a design input:** 65 °C is typical of a combined motor/inverter loop. Some vehicles share it with the battery chiller, others run up to 85 °C. Check the worst case, not the nominal.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Heat is current, temperature is voltage.**" `T_j = T_coolant + P·ΣR_th`. Every 0.01 K/W at 150 W costs 1.5 K.

* **5. Circuit Diagram:** ![KiCad schematic for Question 41](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_41.svg)
KiCad source: `schematics/kicad/q16_41.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: junction, case and cold-plate temperatures after a 150 W loss step on a log time axis, and the steady temperature drop per layer for a good and a dried-out TIM](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_41.png)

**Key points (from the simulation):**

- Steady state: junction **120.5 °C**, case **98.0 °C**, cold plate **83.0 °C** at 150 W and 65 °C coolant.
- Drops: **22.5 K** module, **15 K** TIM, **18 K** cold plate.
- TIM at 0.20 K/W: junction **135.5 °C**; the cold plate stays at 83 °C, so a sensor there cannot see the fault.
- Time scales: the die settles in about 0.1 s, the cold plate takes about 8 s, and the junction reaches 63 % of its rise after 0.79 s.

## Question 42: What is transient thermal impedance Z_th(t)? Using a datasheet Foster model, find the junction temperature rise for a single 1.5 kW, 10 ms pulse and for 10 ms on / 10 ms off pulses.

* **Source & Skill Tag:** [1] §1.4.2 RC circuits: V and I versus time; §9.4.2 Safe operating area (B. Transient thermal resistance) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
`Z_th(t)` is the junction temperature rise per watt after a power step of duration t: `Z_th(t) = ΔT_j(t)/P`. For short pulses the heat has not yet reached the case, so the die sees only part of R_th,jc. Datasheets give Z_th,jc as a curve and as a **Foster model**: a sum of terms `Z_th(t) = Σ r_i·(1 − e^(−t/τ_i))`. Simulating that model with a 1 W step gives **0.025 K/W at 1 ms, 0.070 K/W at 10 ms and 0.127 K/W at 100 ms**, against R_th,jc = 0.15 K/W. A **single 1.5 kW, 10 ms pulse** therefore heats the junction by `1500 × 0.070 = 104 K` (to **129 °C** from a 25 °C case), not by `1500 × 0.15 = 225 K`. **Repeated 10 ms pulses at D = 0.5** settle between **92 and 183 °C**. The mean-power estimate `25 + 750 × 0.15 = 137.5 °C` misses the peak by 45 K. For pulsed loads, use superposition of `Z_th` (or simulate the network), not mean power times R_th.

* **2. Step-by-Step Calculation:**
1. Foster terms: r = 0.012 / 0.040 / 0.058 / 0.040 K/W, τ = 0.3 / 3 / 30 / 150 ms. `Σr = 0.15 K/W`.
2. At 10 ms: `0.012·1 + 0.040·(1 − e^−3.3) + 0.058·(1 − e^−0.33) + 0.040·(1 − e^−0.067) = 0.012 + 0.0386 + 0.0164 + 0.0026 = 0.070 K/W`.
3. Single pulse: `ΔT_j = 1500 × 0.0696 = 104 K` (simulated **104.4 K**).
4. Repetitive pulses, standard approximation for the steady peak: `ΔT_pk ≈ P·[D·R_th + (1 − D)·Z(T + t_p) − Z(T) + Z(t_p)]` with T = 20 ms, t_p = 10 ms: `1500 × [0.075 + 0.5 × 0.0959 − 0.0847 + 0.0696] = 1500 × 0.108 = 162 K` → about 187 °C (simulated **183 °C**).
5. Each Foster stage is an RC: `C_i = τ_i/r_i`, e.g. 0.15 s / 0.040 K/W = 3.75 J/K.
6. In a SPICE or Simscape model, the electrical analogue is a current source P driving the RC chain; the node voltage is T_j.

* **3. Tricky Points Top Companies Ask:**
- **Foster vs Cauer:** Foster terms are a curve fit; their inner nodes have no physical meaning, and two Foster networks (module + heat sink) cannot simply be chained, because the heat-sink heat flow would not see the module's capacitance. Convert to a **Cauer** ladder (each C to the reference) to join networks, or use one Foster fit of the whole system from a measurement.
- **Where the curve comes from:** measured by heating with a known power and recording the junction through a temperature-sensitive parameter (V_DS of the body diode at a small sense current, or V_th), as in JESD51-14 / transient dual-interface measurement.
- **Short-circuit and surge ratings are Z_th problems:** in a 2–3 µs short circuit almost all the energy stays in the die metallisation (`Z_th` is tiny but the power is 100 kW+), so the limit becomes energy per die area, not R_th.
- **SOA curves** for single pulses are drawn from `P_max(t) = (T_j,max − T_c)/Z_th(t)`.
- **Second breakdown/hot spots** in bipolars and old planar MOSFETs reduce the DC SOA below the thermal limit; modern trench MOSFETs in linear mode have a similar thermal-instability region at low V_GS.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Short pulses see Z_th(t_p), not R_th.**" Z_th reaches about half of R_th at τ_main/3 and close to R_th after 3–5 × the largest τ.

* **5. Circuit Diagram:** ![KiCad schematic for Question 42](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_42.svg)
KiCad source: `schematics/kicad/q16_42.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: Z_th,jc versus pulse length from a 4-term Foster model, the junction temperature for a single 1.5 kW 10 ms pulse, and for repetitive 10 ms pulses at 50 % duty](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_42.png)

**Key points (from the simulation):**

- `Z_th,jc` = **0.025 / 0.070 / 0.127 K/W** at 1 / 10 / 100 ms; R_th,jc = 0.15 K/W.
- Single 1.5 kW, 10 ms pulse: **+104 K** (129 °C), not +225 K.
- Repeated 10 ms on / 10 ms off: T_j cycles **92–183 °C**; the mean-power estimate (137.5 °C) misses the peak by 45 K.
- The junction follows each pulse because the 0.3 ms and 3 ms Foster terms are faster than the pulse.

## Question 43: Why must a traction inverter derate its current at very low output frequency and at motor stall? Show the junction temperature at 50 Hz and 1 Hz for the same rms current.

* **Source & Skill Tag:** [1] §9.4.1 Power transistors and heatsinking; §9.4.2 Safe operating area (B. Transient thermal resistance) | Power Electronics & BMS
* **1. Direct Answer:**
Each switch of a phase leg conducts for one half cycle of the output current. Its loss is roughly `p(t) = P_pk·sin²(ωt)` during that half and zero in the other, so the mean is `P_pk/4` (150 W here). At **50 Hz** the half cycle is 10 ms. The thermal mass of the die and module averages it: the simulated junction swings only **111–137 °C** around the 120.5 °C mean. At **1 Hz** each half cycle lasts 0.5 s, longer than the module's time constants, so the junction follows the power: **90–183 °C**, above a 175 °C limit, at the same rms current. At **0.5 Hz** the peak is 196 °C. At **stall** (motor held against a slope, output frequency 0) one switch can carry the peak current continuously. That would be `65 + 600 × 0.37 = 287 °C`, so the inverter must limit stall current to about **57 %** of the running peak (to keep the 50 Hz peak of 137 °C). Production inverters do this with a frequency-dependent current limit and a junction-temperature model (Q16.45).

* **2. Step-by-Step Calculation:**
1. Loss: `P_pk = 600 W` in the conducting half cycle; mean `600/4 = 150 W` → `T_j,mean = 65 + 150 × 0.37 = 120.5 °C`.
2. 50 Hz swing, rough estimate: the conducting half delivers on average `P_pk/2 = 300 W` for 10 ms → `ΔT_pp ≈ 300 W × Z_th(10 ms) = 300 × 0.07 = 21 K` (simulated **26 K**: the sin² peak is sharper).
3. Simulated T_j max/min: 50 Hz 137/111 °C; 10 Hz 150/105 °C; 5 Hz 159/101 °C; 2 Hz 172/95 °C; 1 Hz 183/90 °C; 0.5 Hz 196/85 °C.
4. Stall with the peak current DC in one switch: `T_j = 65 + 600 × 0.37 = 287 °C`.
5. Stall current limit for the 50 Hz peak: loss ∝ I², so `k = √((137 − 65)/(600 × 0.37)) = √0.324 = 0.57` → **57 %** of the peak current.
6. Mean temperature is the same at every frequency (120.5 °C); only the swing changes, so an average-power thermal model would miss it completely.

* **3. Tricky Points Top Companies Ask:**
- **Where the effect matters in a car:** starting on a steep slope, holding on a slope with the motor (anti-rollback), towing from standstill, and the first second of a launch. Motor-control software uses a current limit vs. output frequency derived exactly from this kind of simulation.
- **Diode vs MOSFET share:** in an IGBT inverter at low frequency and low modulation, the freewheeling diode may carry more of the current in motoring or braking, so the hottest die can be the diode, not the switch.
- **Low switching frequency at stall:** reducing f_sw (or using discontinuous PWM clamping the hot phase) at standstill trades ripple for lower switching loss.
- **Lifetime, not only peak:** the 1 Hz swing of 93 K also eats power-cycling life (Q16.44), even if the peak stays below the limit.
- **SiC helps less than expected:** smaller dies have a smaller thermal mass and faster Z_th, so they follow low-frequency power even more closely.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Slow current, hot die.**" Below a few hertz the junction sees the peak power, not the mean; at stall, derate to about √(running mean/peak) of the current.

* **5. Circuit Diagram:** ![KiCad schematic for Question 43](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_43.svg)
KiCad source: `schematics/kicad/q16_43.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: junction temperature of one inverter switch at 50 Hz and 1 Hz output frequency for the same rms current, and the maximum and minimum junction temperature versus output frequency](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_43.png)

**Key points (from the simulation):**

- Same rms current, same mean T_j (**120.5 °C**) at every output frequency.
- 50 Hz: **111–137 °C**; 1 Hz: **90–183 °C**; 0.5 Hz: **85–196 °C**.
- Above about 2 Hz the peak stays below 175 °C here; below that the current must be derated.
- Stall at full peak current would reach **287 °C**: limit to about **57 %** current.

## Question 44: What limits the lifetime of a power module under drive cycles? Compare a 66 K and a 31 K junction temperature swing with the LESIT model.

* **Source & Skill Tag:** [1] §9.4.1 Power transistors and heatsinking (B. Comments on heatsinks); §9.4.2 Safe operating area | Power Electronics & BMS
* **1. Direct Answer:**
Every acceleration heats the die and every coast lets it cool. The die, the solder, the substrate and the aluminium bond wires have different thermal expansion coefficients (silicon/SiC 3–4 ppm/K, Al 23 ppm/K, Cu 17 ppm/K), so each swing strains the joints. **Bond-wire lift-off** and **die-attach solder cracking** follow a Coffin–Manson law: cycles to failure drop with about the fifth power of the swing ΔT_j and also fall with mean temperature T_m. The empirical **LESIT** model is `N_f = 640·ΔT_j^−5·exp(E_a/(R·T_m))` with `E_a = 78 kJ/mol`. In the simulated 60 s drive cycle (10 s acceleration, 50 s at 60 W), a **250 W** boost gives **ΔT_j = 66 K at T_m = 120 °C → 1.2 × 10⁴ cycles**. Limiting the boost to **150 W** gives **31 K at 103 °C → 1.5 × 10⁶ cycles**, about **126×** more. A car needs on the order of 10⁵–10⁶ such accelerations over its life, so the first design fails. Fixes: a lower R_th (more mass and better cooling), a current limit during repeated boosts, sintered silver die attach and copper wire or clip bonding.

* **2. Step-by-Step Calculation:**
1. Simulated cycle: ΔT_j = 153.2 − 87.2 = **66.0 K**, T_m = 120.2 °C (250 W); **31.3 K**, T_m = 102.8 °C (150 W).
2. 250 W: `640 × 66^−5 × exp(78 000/(8.314 × 393.4)) = 640 × 7.99e−10 × 2.28e10 = 1.17e4` cycles.
3. 150 W: `640 × 31.3^−5 × exp(78 000/(8.314 × 376.0)) = 640 × 3.31e−8 × 6.86e10 = 1.45e6` cycles.
4. Ratio: swing alone `(66/31.3)^5 = 41×`; the lower mean temperature adds another `3×` → **126×**.
5. Rule of thumb: halving ΔT_j gives `2^5 = 32×` more cycles at the same T_m; a 10 K lower T_m gives about 2×.
6. Mission profile: for 300 000 hard accelerations, at 120 °C mean, the allowed swing is `(640 × 2.28e10/3e5)^(1/5) = 35 K`.

* **3. Tricky Points Top Companies Ask:**
- **Count the cycles correctly:** a real mission profile has many small and some large swings. Use **rainflow counting** on the simulated T_j(t) and add the damage with Miner's rule (`Σ n_i/N_i = 1` at end of life).
- **Two failure regions:** short cycles (seconds, ΔT_j) stress the bond wires and die attach; long cycles (minutes to hours, case temperature swing ΔT_c, cold starts) stress the substrate-to-baseplate solder and TIM. Both need their own count.
- **LESIT vs CIPS 2008:** CIPS adds the heating time t_on, wire diameter, current per wire and blocking voltage. Use the module maker's own curves when you have them.
- **Detecting wear:** rising V_CE(sat)/R_DS(on) (bond wires) and rising R_th (solder) at the same current. Some inverters track the on-state voltage drop in service as a health monitor.
- **SiC dies are smaller and stiffer:** higher Young's modulus means more stress per kelvin, so SiC modules need sintered die attach and better bonding to reach the same cycle life.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Half the swing, thirty times the life.**" `N_f ∝ ΔT_j^−5`; keep repeated swings below about 40 K for 10⁵–10⁶ cycles.

* **5. Circuit Diagram:** ![KiCad schematic for Question 44](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_44.svg)
KiCad source: `schematics/kicad/q16_44.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: junction temperature over a 60 s drive cycle with a 250 W and a 150 W acceleration phase, and LESIT cycles to failure versus temperature swing](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_44.png)

**Key points (from the simulation):**

- 250 W boost: ΔT_j **66 K**, T_j,max **153 °C**, T_m **120 °C** → **1.2 × 10⁴ cycles**.
- 150 W boost: ΔT_j **31 K**, T_j,max **118.5 °C**, T_m **103 °C** → **1.5 × 10⁶ cycles**.
- The difference is **126×**: about 41× from the swing and 3× from the lower mean temperature.
- The junction tracks the 10 s boost within about 2 s; the cold plate's 6 s time constant sets the slow rise during the boost.

## Question 45: The module has an NTC on the substrate. During a 2 s overload, why can the NTC not protect the die, and how does a model-based junction-temperature observer work?

* **Source & Skill Tag:** [1] §9.4.1 Power transistors and heatsinking (A. Thermal resistance); §9.4.2 Safe operating area (B. Transient thermal resistance) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The NTC is soldered onto the substrate a few millimetres away from the chips. It is coupled to the case and the heat sink through several K/W and has its own heat capacity, so it reads a **mixture of case and heat-sink temperature** and lags by about 1.5 s here. In a **2 s overload at 300 W** (from 100 W) the junction reaches **167 °C** while the NTC reads only **101 °C**. A fixed NTC limit would have to be set far too low for normal driving, or it would miss the overload. A junction-temperature **observer** adds the modelled rise from the NTC to the junction: `T_j,est = T_NTC + P ⊗ Z_th,j-NTC(t)`, where P comes from the loss model (current, voltage, f_sw, temperature) and `Z_th,j-NTC` is the step response measured or simulated for this module. Even with a model that is **10 % optimistic**, the observer stays within **6.6 K**. The naive estimate `T_NTC + P·R_th,j-NTC` (a static gain) is wrong by up to **46 K**. It jumps up too early when the overload starts and, worse, drops instantly when the overload ends while the die is still hot, so it would allow the next overload too soon.

* **2. Step-by-Step Calculation:**
1. NTC coupling: 1.5 K/W to the case node and 1.5 K/W to the heat-sink node, 2 J/K → `τ = C·(R_a ∥ R_b) = 2 × 0.75 = 1.5 s`.
2. Steady junction-to-NTC resistance (simulated step response): `Z_th,j-NTC(∞) = 0.198 K/W`.
3. Overload: ΔP = 200 W for 2 s. The NTC rises only about 9 K in that time (92 → 101 °C), while the junction rises about 55 K.
4. Observer as superposition of steps: `T_j,est(t) = T_NTC(t) + Σ ΔP_k·Z_th,j-NTC(t − t_k)`; in the ECU this is a few first-order filters (one per Foster term), updated every 1 ms.
5. Error with a 10 % low model: about `0.1 × 0.198 × 300 ≈ 6 K` at the peak (simulated **6.6 K**).
6. Naive static estimate right after the overload ends: it subtracts `200 × 0.198 = 40 K` instantly, while the junction cools over seconds → error up to **46 K** (simulated).

* **3. Tricky Points Top Companies Ask:**
- **The NTC is also a safety and isolation item:** it sits on the high-voltage substrate, so its signal needs reinforced isolation (or an isolated ADC) to reach the low-voltage controller. Many gate drivers include an isolated temperature channel for this.
- **Coolant temperature changes:** the observer uses the NTC (or a coolant sensor) as its reference, so it tracks a coolant step (65 → 75 °C here) correctly.
- **Model parameters drift:** TIM ageing (Q16.41) raises the real Z_th. Re-calibrate with a known current pulse at end of line, or compare the observer with a measured temperature-sensitive parameter.
- **Direct junction sensing:** some modules have an on-chip temperature diode or measure the gate's internal resistance or V_th shift; these see the die in milliseconds but cost pins and isolation.
- **Protection strategy:** use the observer for derating (slowly reducing current near the limit) and a fast hardware over-current/desaturation path for faults. The NTC remains a plausibility check and a backup for the cooling loop.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**The NTC tells you the coolant, the model tells you the die.**" `T_j = T_NTC + P ⊗ Z_th,j-NTC`, never a static `P·R_th` added to a slow sensor.

* **5. Circuit Diagram:** ![KiCad schematic for Question 45](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_45.svg)
KiCad source: `schematics/kicad/q16_45.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: junction and NTC temperatures during a 2 s 300 W overload with a coolant step, and the errors of a model-based observer and a naive static estimate](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_45.png)

**Key points (from the simulation):**

- 2 s overload at 300 W: junction **167 °C**, NTC only **101 °C**.
- Observer with a 10 % optimistic model: maximum error **6.6 K**.
- Naive static estimate: up to **46 K** wrong, under-reading just after the overload ends.
- The coolant step 65 → 75 °C at 20 s is tracked by all three readings: the NTC follows coolant changes well, only fast die heating escapes it.

## Topic reference — T16.9: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.4.2 | RC circuits: V and I versus time | 21–25 | Q16.42 |
| §9.4 | Heat and power design | 623–624 | background |
| §9.4.1 | Power transistors and heatsinking (A. Thermal resistance, B. Comments on heatsinks) | 624–627 | Q16.41, Q16.43, Q16.44, Q16.45 |
| §9.4.2 | Safe operating area (A. Second breakdown, B. Transient thermal resistance) | 627–628 | Q16.42, Q16.43, Q16.44, Q16.45 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T16.10 Worst-case analysis: extreme-value, RSS and Monte Carlo; tolerance and drift budgets

## Question 46: The DC-link voltage is measured with four 1 MΩ resistors in series and a 12 kΩ bottom resistor, all ±1 %. What is the gain error by extreme-value analysis, by RSS, and by Monte Carlo? Which number do you put in the design review?

* **Source & Skill Tag:** [1] §5.1 Precision op-amp design techniques (5.1.2 Error budget); §5.6 Component errors (5.6.1 Gain-setting resistors) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The divider gain is `G = R5/(R1 + R2 + R3 + R4 + R5) = 12 k/4.012 M = 1/334.3`. **Extreme-value analysis (EVA)** sets every resistor to its worst limit at the same time (bottom +1 %, all top −1 %, and the reverse) and gives **−1.97 … +2.01 %**. It is guaranteed, but it assumes all five parts are at their limits in the worst direction, which almost never happens. **RSS** (root-sum-square) adds the contributions as independent random errors: `√(1² + 4 × 0.25²) ≈ 1.11 %` (each top resistor counts only a quarter because it is a quarter of the 4 MΩ). **Monte Carlo** (1500 Simscape runs) gives the real distribution: with parts **uniformly** spread over ±1 % the spread is σ = **0.64 %** and 99.73 % of units fall within **±1.54 %**; with **Gaussian** parts (±1 % = 3σ) σ = **0.37 %** and 99.73 % fall within **±1.07 %**, which is what RSS predicts. In a review you quote EVA for safety-relevant limits (it cannot be beaten) and RSS or Monte Carlo for yield and accuracy, and you **state the assumed distribution**, because it changes the answer by a factor of 1.5.

* **2. Step-by-Step Calculation:**
1. Sensitivities: `S(R5) = ∂G/G ÷ ∂R5/R5 = 1 − G ≈ 1`; `S(Rk) = −Rk/ΣR = −1/4.012 ≈ −0.25` for each top resistor.
2. EVA: `G_max = 12k·1.01/(4M·0.99 + 12k·1.01)` → +2.01 %; `G_min` → −1.97 %. Linear estimate: `1 + 4 × 0.25 = 2 %`.
3. RSS (limits treated as 3σ): `√(1² + 4 × 0.25²) × 1 % = 1.11 %`.
4. Uniform ±1 % has `σ = 1 %/√3 = 0.577 %` per part → `σ_G = 0.577 × 1.118 = 0.645 %` (simulated 0.64 %).
5. Gaussian with 3σ = 1 % → `σ_G = 0.333 × 1.118 = 0.37 %` (simulated 0.365 %).
6. Yield to a ±1.5 % accuracy spec: 99.5 % (uniform parts), 100 % (Gaussian parts); EVA says ±2 % and would force 0.5 % parts.

* **3. Tricky Points Top Companies Ask:**
- **Why split the top resistor into four?** Voltage rating, creepage and single-fault safety at 800 V; a side effect is that their random errors partly average out (one 4 MΩ part would count with sensitivity 1).
- **Uniform vs Gaussian:** resistors are often trimmed and binned, so a 1 % part may be flat-distributed or even have a hole in the middle (the 0.1 % parts were sorted out). Use uniform when you do not know.
- **Correlation:** four resistors from the same reel drift together with temperature and age. RSS assumes independence; for correlated errors the top resistors add linearly (but a common drift of all five resistors cancels in the ratio).
- **How many Monte Carlo runs?** σ converges quickly (a few hundred), but the 3σ tails need thousands of runs or a fitted distribution; 1500 runs leaves the 99.73 % quantile uncertain by about 0.05 %.
- **Never mix the methods silently:** EVA for one parameter and RSS for another in the same budget is fine only if you say so.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**EVA is the guarantee, RSS is the expectation, Monte Carlo is the proof.**" For n equal contributors, EVA = n·e, RSS = √n·e.

* **5. Circuit Diagram:** ![KiCad schematic for Question 46](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_46.svg)
KiCad source: `schematics/kicad/q16_46.kicad_sch`

* **6. Circuit Waveform:** ![Simscape Monte Carlo: histograms of divider gain error for uniform and Gaussian 1 % resistors, with EVA and RSS limits](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_46.png)

**Key points (from the simulation):**

- EVA limits **−1.97 / +2.01 %**: no simulated unit comes close to them.
- RSS **±1.11 %** matches the Gaussian Monte Carlo 99.73 % band (**−1.07 … +1.06 %**).
- Uniform ±1 % parts: σ **0.64 %**, 99.73 % band **±1.54 %**, a flat-topped histogram. The distribution assumption matters as much as the method.

## Question 47: Phase current is measured with a 100 µΩ shunt and a gain-20 amplifier (offset 150 µV) into an ADC. The shunt is ±0.5 % with 50 ppm/K, the amplifier gain ±0.3 %, the ADC reference ±0.2 %. Build the error budget at 50 A and 500 A. Does it meet ±2 %?

* **Source & Skill Tag:** [1] §5.5 A precision-design error budget (5.5.1 Error budget); §5.7.3 Voltage offset | Power Electronics & BMS
* **1. Direct Answer:**
The contributors are of two kinds. **Gain errors** (shunt tolerance 0.5 %, shunt TCR 50 ppm/K × 100 K = 0.5 %, amplifier gain 0.3 %, ADC reference 0.2 %) are a **fixed percentage of the reading**: together 1.5 % EVA or 0.79 % RSS at any current. The **offset** is a **fixed current**: `150 µV / 100 µΩ = 1.5 A`, which is **3 % at 50 A** but only **0.3 % at 500 A**. So the budget must be made **per current point**. At 500 A: EVA **±1.8 %**, RSS **±0.85 %**, Monte Carlo (400 Simscape units) **−0.85 … +1.05 %**, so it passes ±2 % with any method. At 50 A: EVA **±4.5 %**, RSS **±3.1 %**, Monte Carlo **±2.9 %**: it fails, and the offset alone uses up the whole budget. The fix is not a better shunt but **offset calibration**: measure the zero-current reading with the PWM off (or at every current zero crossing) and subtract it. That removes the dominant term and brings 50 A down to about ±0.8 % RSS.

* **2. Step-by-Step Calculation:**
1. Gain terms (EVA): `0.5 + 0.5 + 0.3 + 0.2 = 1.5 %`; RSS: `√(0.25 + 0.25 + 0.09 + 0.04) = 0.79 %`.
2. Offset as current: `I_os = V_os/R_sh = 150 µV / 100 µΩ = 1.5 A`.
3. At 50 A: offset `1.5/50 = 3 %` → EVA `1.5 + 3 = 4.5 %`, RSS `√(0.63 + 9) = 3.1 %`.
4. At 500 A: offset `0.3 %` → EVA `1.8 %`, RSS `√(0.63 + 0.09) = 0.85 %`.
5. Monte Carlo 99.73 % band: ±2.9 % at 50 A, −0.85 … +1.05 % at 500 A (the uniformly distributed TCR term makes it slightly asymmetric).
6. Crossover where offset = gain error: `I = 1.5 A / 0.79 % ≈ 190 A` (RSS); below that, work on the offset.

* **3. Tricky Points Top Companies Ask:**
- **Specify accuracy as "±x % of reading ± y A"**, not one percentage: that is how the physics behaves and how datasheets of current sensors are written.
- **A bigger shunt reduces offset error but costs loss:** 200 µΩ halves the offset term but doubles `I²R` (72 W at 600 A rms instead of 36 W).
- **Offset drift remains after calibration:** an offset of 150 µV with a drift of 1 µV/K gives 0.1 mV → 1 A over 100 K; zero-drift (chopper) amplifiers fix that.
- **The ADC itself** adds offset, gain and INL (±2 LSB of 12 bits on a 3.3 V range is 1.6 mV → 0.8 A here); include it with the offset terms.
- **Phase-current imbalance:** gain mismatch between the three phases creates a torque ripple at the electrical frequency, and offset creates one at twice it. Field-oriented control cares more about matching than about absolute accuracy.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Gain errors are percent, offset is amps.**" Budget at the smallest current you must control, and calibrate the offset first.

* **5. Circuit Diagram:** ![KiCad schematic for Question 47](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_47.svg)
KiCad source: `schematics/kicad/q16_47.kicad_sch`

* **6. Circuit Waveform:** ![Simscape Monte Carlo: current error versus phase current for 400 shunt-amplifier units with EVA, RSS and Monte Carlo bands, and the error contributors at 50 A and 500 A](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_47.png)

**Key points (from the simulation):**

- The error band is a funnel: wide at low current (offset ∝ 1/I), flat at high current (gain errors).
- 50 A: EVA **±4.5 %**, RSS **±3.1 %**, Monte Carlo **±2.9 %**: misses the ±2 % target.
- 500 A: EVA **±1.8 %**, Monte Carlo **−0.85 … +1.05 %**: comfortably inside.
- The bar chart shows why: at 50 A the amplifier offset (3 %) is bigger than all gain terms together.

## Question 48: An over-current comparator trips at 3.2 V (3.3 V reference, 1 k/32 k divider) on a 4 mV/A sense signal filtered by 1 kΩ / 1 nF. The inverter must never trip below 700 A and must always trip before 950 A during a 40 A/µs short circuit. Does the design meet both limits with all tolerances?

* **Source & Skill Tag:** [1] §5.3 The lessons: error budget, unspecified parameters; §5.7.3 Voltage offset | Power Electronics & BMS
* **1. Direct Answer:**
A protection threshold has a **two-sided budget**: the **lowest** possible trip level must stay above the normal operating peak (700 A), and the **highest** possible trip current during a fault must stay below the device limit (950 A). The nominal static trip level is `3.2 V / 4 mV/A = 800 A`. During a 40 A/µs fault the RC filter delays the signal by about τ = 1 µs and the comparator adds 100–200 ns, so the current rises further: the nominal unit actually trips at **846 A**. With sense gain ±1.5 %, reference and divider ±1 %, R ±1 %, C ±10 %, comparator offset ±5 mV and delay 100–200 ns, **extreme-value analysis** gives a static minimum of **779 A** and a dynamic maximum of **875 A**: both limits are met even in the worst case. **Monte Carlo** (1000 Simscape runs) gives σ ≈ 5 A on both ends and **C_pk ≈ 6.7–6.9**: the design has plenty of margin, so it can tolerate a cheaper reference or a slower filter. The main lesson is that the **dynamic overshoot (+46 A) is a bigger error than all the tolerances together** and has to be in the budget.

* **2. Step-by-Step Calculation:**
1. Threshold: `3.3 × 32/33 = 3.2 V` → `I_trip = 3.2 / 0.004 = 800 A`.
2. Filter lag on a ramp: the RC output lags a ramp by τ, so the extra current is `di/dt × τ = 40 A/µs × 1 µs = 40 A`.
3. Comparator delay: `40 A/µs × 150 ns = 6 A` → dynamic trip 846 A (simulated 846 A).
4. EVA static minimum: threshold `3.3·0.99 × 32k·0.99/(1k·1.01 + 32k·0.99) − 5 mV`, divided by the highest sense gain `4 mV/A × 1.015` → **779 A**.
5. EVA dynamic maximum: highest static level 822 A + `40 A/µs × (1.01 kΩ × 1.1 nF + 200 ns) = 52 A` → **875 A**.
6. Monte Carlo: static 800 ± 4.8 A (min 786 A), dynamic 846 ± 5.2 A (max 864 A). `C_pk = (μ − LSL)/3σ = (800 − 700)/14.4 = 6.9` and `(950 − 846)/15.6 = 6.7`.

* **3. Tricky Points Top Companies Ask:**
- **di/dt is not fixed:** a short at the motor terminals through the cable inductance may be 40 A/µs, a shoot-through in the module 1000 A/µs. At high di/dt the filter lag dominates; that is why desaturation detection (Q16.9) protects against the fast cases and the shunt comparator against the slow ones.
- **The filter is needed** to ignore the reverse-recovery and Coss spikes at turn-on (blanking), so you cannot simply remove it; budget it.
- **Unspecified parameters:** comparator delay at 5 mV overdrive is often only "typical" in the datasheet; measure a sample or use the maximum from a characterisation curve, and say which.
- **Temperature and ageing** of the sense chain (shunt TCR, Hall sensor drift) belong in the same two-sided budget.
- **C_pk ≥ 1.33 (often 1.67 for safety functions)** is the usual target; C_pk 6.9 means the design is over-specified, which is also worth saying in a review.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Protection has two walls.**" Low wall: lowest static trip > normal peak. High wall: highest static trip + `di/dt × (τ + t_pd)` < device limit.

* **5. Circuit Diagram:** ![KiCad schematic for Question 48](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_48.svg)
KiCad source: `schematics/kicad/q16_48.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: raw and filtered sense signal crossing the 3.2 V threshold during a 40 A/µs ramp, and Monte Carlo histograms of the static trip level and the dynamic trip current](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_48.png)

**Key points (from the simulation):**

- The raw signal crosses 3.2 V at **800 A**; after the 1 µs filter and 150 ns comparator delay the trip happens at **846 A**.
- Static trip level: σ **4.8 A**, lowest of 1000 units **786 A**, EVA **779 A**: far above the 700 A floor.
- Dynamic trip current: σ **5.2 A**, highest **864 A**, EVA **875 A**: far below the 950 A ceiling.
- Both C_pk values are near **7**: here the tolerances are small compared with the margins, and the filter delay is the dominant error.

## Question 49: The 800 V measurement must stay within ±1 % over −40…125 °C and 15 years. End-of-line calibration at 25 °C is planned. Which errors does the calibration remove, which remain, and does the design fit the budget?

* **Source & Skill Tag:** [1] §5.5 A precision-design error budget (5.5.1 Error budget); §5.6 Component errors (5.6.1 Gain-setting resistors); Appendix C Resistor types | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Split the budget into a **tolerance budget** (errors that are fixed for one unit: initial resistor tolerance, reference initial accuracy) and a **drift budget** (errors that change after calibration: temperature coefficients and ageing). A one-point calibration at 25 °C measures each unit's gain and stores a correction, so the **whole tolerance budget disappears** (the 30 simulated units start within ±0.9 %, worst case ±2.5 %). What is left is what changes after the calibration: with 100 ppm/K thick-film top resistors, a 25 ppm/K thin-film bottom resistor and a 20 ppm/K reference, temperature alone moves the reading by up to **±0.39 %** over −40…125 °C. **Ageing** of the high-voltage resistors (they sit at 200 V each and drift **up** by 0.2…0.5 % over life) shifts every unit in the same direction: after 15 years the worst unit reads **−0.83 %** at 125 °C. It still fits ±1 %, but with only 0.17 % left. The usual fixes are matched-TCR resistor networks for the top and bottom parts (the ratio drifts, not the absolute values), lower-stress HV resistors, or an in-service recalibration against a second measurement (for example the battery management system's own pack voltage).

* **2. Step-by-Step Calculation:**
1. Tolerance budget (EVA): resistors ±2.0 % (Q16.46) + reference ±0.5 % → ±2.5 %, removed by calibration.
2. Temperature: ratio error `≈ (α_top − α_bot)·ΔT`; with α_top up to 100 ppm/K, α_bot ±25 ppm/K and ΔT = 100 K (25 → 125 °C): up to `125 ppm/K × 100 K = 1.25 %` EVA. The random spread of the four top TCRs (they average) plus the reference (±20 ppm/K × 100 K = ±0.2 %) gives the simulated **±0.39 %**.
3. Ageing: top resistors +0.2…0.5 % → gain error ≈ −0.2…−0.5 % because they sit in the denominator of G; reference ±0.1 %.
4. Worst simulated unit after 15 years: **−0.83 %** (temperature and ageing in the same direction).
5. Margin to the ±1 % spec: 0.17 %. An EVA of the drift terms alone (1.25 % + 0.5 % + 0.2 % + 0.1 %) would say "does not fit": Monte Carlo shows that it fits with a real but small margin.

* **3. Tricky Points Top Companies Ask:**
- **Calibrate at the temperature that matters most** or calibrate at two temperatures if the TCR mismatch is large; one point removes offset and gain at that temperature only.
- **Drift that correlates helps:** if all five resistors are on one substrate with the same TCR, the ratio barely moves. Specify "TCR tracking" (e.g. 5 ppm/K) rather than absolute TCR.
- **Ageing is directional:** HV thick-film resistors under high voltage stress drift up (voltage coefficient, pulse stress). Do not RSS a one-sided drift with symmetric errors; add it linearly.
- **The calibration itself has an error:** the reference meter and the noise during calibration (±0.05 % here) belong in the drift budget.
- **Store and protect the calibration constant** (CRC in NVM): a lost constant brings back the full ±2.5 % tolerance silently.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Calibration kills the tolerance, not the drift.**" Budget = what changes **after** the calibration, at the worst temperature and the end of life.

* **5. Circuit Diagram:** ![KiCad schematic for Question 49](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_49.svg)
KiCad source: `schematics/kicad/q16_49.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: error of 30 simulated divider units versus temperature before calibration, after 25 °C calibration, and after 15 years of ageing](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_49.png)

**Key points (from the simulation):**

- Before calibration the 30 units spread **±0.9 %** (initial tolerance dominates; extreme value ±2.5 %).
- After a one-point calibration at 25 °C all lines pass through zero at 25 °C and fan out to **±0.39 %** at the temperature extremes.
- After 15 years of ageing every unit has moved down; the worst reads **−0.83 %**, inside the ±1 % budget with 0.17 % margin.

## Question 50: A half-bridge uses 50 ns dead time. The gate drivers have 60 ± 20 ns delay, the gate loop 4.5 Ω (driver ±30 %, internal ±20 %), C_iss 4 nF ±10 %, and V_th / Miller plateau vary by ±0.9 V. Is 50 ns enough? Compare a worst-case stack-up with a Monte Carlo analysis.

* **Source & Skill Tag:** [1] §5.1 Precision op-amp design techniques (5.1.2 Error budget); §5.3 The lessons: error budget, unspecified parameters | Power Electronics & BMS
* **1. Direct Answer:**
The real dead time is the time between the high-side switch **stopping** (its v_GS falls to the Miller plateau, ≈ 4.5 V) and the low-side switch **starting** (its v_GS reaches V_th, ≈ 2.7 V). The margin is `t_dead + t_pd,LS + t_on,LS − t_pd,HS − t_off,HS`. For the nominal unit this is **39 ns**: the high side needs 17 ns to discharge to the plateau, the low side 6.5 ns to reach V_th. If you stack every limit in the worst direction (fast low-side driver, slow high-side driver, high R_g and C_iss on the high side, low ones on the low side, plateau and V_th at their limits) you get **−10 ns**: **shoot-through**, which would force about 60–70 ns of dead time and cost output voltage and efficiency at every edge. **Monte Carlo** (1000 Simscape runs) shows the real spread: mean **39 ns**, σ **9.9 ns**, smallest of 1000 units **10 ns**, **C_pk = 1.32**, which predicts about **36 ppm** of produced inverters with overlap. That is too many for an automotive part, so the dead time goes to about **60 ns** (C_pk 1.67, < 1 ppm), not the 70+ ns the stack-up demands. A better answer still is to **reduce the spread**: matched driver channels in one package (delay matching ±5 ns instead of ±20 ns) give C_pk > 2 at 50 ns.

* **2. Step-by-Step Calculation:**
1. Nominal τ = R_g·C_iss = 4.5 Ω × 4 nF = 18 ns.
2. High side from +18 V to −4 V: `v = −4 + 22·e^(−t/τ)` reaches 4.5 V at `t = 18 × ln(22/8.5) = 17.1 ns`.
3. Low side from −4 V to +18 V: reaches 2.7 V at `t = 18 × ln(22/15.3) = 6.5 ns`.
4. Margin = 50 + 60 + 6.5 − 60 − 17.1 = **39.4 ns** (simulated 39.4 ns).
5. Stack-up: delays 40 vs 80 ns (−40 ns), slow high-side discharge (+4 ns), fast low-side charge and low V_th (−3 ns) … → **−10 ns**.
6. Monte Carlo: σ = 9.9 ns, mostly the two driver delays (`√2 × 6.7 ns = 9.4 ns`). `C_pk = 39.2/(3 × 9.9) = 1.32`; for C_pk = 1.67 you need `μ = 5σ = 49.5 ns` → dead time ≈ 60 ns.

* **3. Tricky Points Top Companies Ask:**
- **Dead time costs voltage:** each dead time distorts the output by `t_dead × f_sw × V_DC` (60 ns × 20 kHz × 800 V = 0.96 V average per leg) and creates 5th/7th harmonics at low speed; that is why dead-time compensation exists in the control software.
- **During dead time the current flows in the body diode** (or the SiC body diode with ~3–4 V drop): longer dead time means more loss and reverse recovery.
- **Temperature correlates the parameters:** V_th falls ~5 mV/K and R_g,int rises with temperature. A Monte Carlo at one temperature is not enough; run it at the corners (−40 °C and 150 °C) too.
- **Measure, don't trust:** characterise driver delay over temperature on a sample and confirm the overlap current with a Rogowski coil at the hottest and coldest corners.
- **Where EVA is still required:** if overlap would be destructive and cannot be detected (no desaturation protection), a functional-safety assessment may demand EVA. Then reduce the spread instead of stretching the dead time.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Stack-ups make dead time long, Monte Carlo makes it right, matching makes it short.**" Target C_pk ≥ 1.67 for anything that can short the DC link.

* **5. Circuit Diagram:** ![KiCad schematic for Question 50](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_50.svg)
KiCad source: `schematics/kicad/q16_50.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: high-side turn-off and low-side turn-on gate voltages with 50 ns dead time, and the Monte Carlo histogram of the dead-time margin with the worst-case stack-up](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_50.png)

**Key points (from the simulation):**

- Nominal unit: the high side crosses its plateau at about 77 ns, the low side reaches V_th at about 117 ns → **39 ns** margin.
- 1000 units: mean **39.2 ns**, σ **9.9 ns**, smallest **10.3 ns**: no simulated overlap.
- C_pk **1.32** → about **36 ppm** expected overlap; the worst-case stack-up (**−10 ns**) is far outside the simulated population.
- About **60 ns** of dead time gives C_pk 1.67.

## Topic reference — T16.10: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §5.1 | Precision op-amp design techniques (5.1.1 Precision versus dynamic range, 5.1.2 Error budget) | 292–293 | Q16.46, Q16.50 |
| §5.3 | The lessons: error budget, unspecified parameters | 295–297 | Q16.48, Q16.50 |
| §5.5 | A precision-design error budget (5.5.1 Error budget) | 298–299 | Q16.47, Q16.49 |
| §5.6 | Component errors (5.6.1 Gain-setting resistors) | 299–301 | Q16.46, Q16.49 |
| §5.7.3 | Voltage offset | 304–305 | Q16.47, Q16.48 |
| Appendix C | Resistor types | 1104–1106 | Q16.49 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T16.11 Reliability and functional safety: DFMEA, ISO 26262 ASIL, safe states, diagnostics

## Question 51: A PMSM traction motor spins at 12 000 rpm (back-EMF 650 V peak per phase, 1126 V line-to-line) when the battery contactor opens. Which safe state do you choose for the inverter: switch all six transistors off (freewheel) or close the three low-side switches (active short circuit)? Show what happens to the DC link, the phase currents and the shaft torque.

* **Source & Skill Tag:** [1] §9.13.1 Overvoltage crowbars; §9.4.2 Safe operating area | Power Electronics & BMS
* **1. Direct Answer:**
"Switch everything off" is **not** automatically safe for a permanent-magnet motor. With all gates off, the six body diodes form a **three-phase rectifier**. Whenever the line-to-line back-EMF is above the DC-link voltage, the motor charges the DC link. In the simulation the link rises from 800 V to **1096 V** within 2 ms and keeps creeping up. A higher speed, or a smaller link capacitor, pushes it past the 1200 V device rating. That is uncontrolled generation (UCG): an over-voltage hazard with the contactor open. The **active short circuit (ASC)** closes Q2, Q4 and Q6. The motor windings are shorted, the motor drives its own short-circuit current `I_sc = ψ/L = 431 A`, and the DC link stays at **800 V** because no current reaches it. So above the speed where the line-to-line back-EMF exceeds the link voltage, the safe state is **ASC**; below it, **freewheel** is safe and has no braking torque. Most traction inverters therefore have a speed-dependent safe state, chosen and executed in hardware.

* **2. Step-by-Step Calculation:**
1. ω_e = 2π × 800 Hz = 5027 rad/s. Flux linkage ψ = E/ω_e = 650/5027 = 0.129 V·s.
2. Freewheel: the link charges to the line-to-line peak minus two diode drops: `√3 × 650 − 1.6 ≈ 1124 V` (simulated 1096 V after 8 ms, still rising).
3. ASC steady current: `I_sc = E/(ωL) = ψ/L = 0.129/300 µH = 431 A` peak. It does not depend on speed once ωL ≫ R.
4. Entry transient: the current starts at zero, so a DC offset of up to I_sc appears. The peak reaches up to **2 × I_sc ≈ 850 A** (simulated 849 A). The offset decays with L/R = 300 µH/10 mΩ = 30 ms.
5. Steady ASC braking power is only the copper loss: `3/2 × 431² × 0.01 = 2.8 kW`. At ω_m = 5027/4 = 1257 rad/s that is **2.2 N·m**. During the transient the torque swings **±300 N·m** because the DC offset interacts with the rotating magnet flux.

* **3. Tricky Points Top Companies Ask:**
- **ASC current must fit the switches:** 850 A transient peak for tens of ms. Check it against the SOA and the I²t of the switches ([1] §9.4.2) and against the demagnetisation limit of the magnets, especially when they are hot.
- **Shaft torque pulse:** the ±300 N·m oscillation reaches the gearbox and driveshaft. Some inverters enter ASC with a short freewheel or a phase-timed sequence to reduce the offset.
- **Low speed:** below the "back-EMF = V_DC" speed freewheel cannot charge the link, while ASC still brakes. The ASC braking torque peaks near ω_e = R/L (a few hundred rpm), where the driver would feel a sudden brake, so freewheel is preferred there. A typical safe-state function switches between the two with hysteresis around that speed.
- **ASC needs power:** the low-side gate drivers must keep running with the 12 V supply lost. The safe state usually has its own supply derived from the DC link.
- **DFMEA view:** failure mode "contactor opens at high speed", effect "DC link > rating → switch destruction / fire", cause "crash, battery fault, BMS opening". The action is ASC by hardware, and the DFMEA records severity, occurrence and detection before and after this action.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A spinning magnet is a generator: off charges the link, short holds it.**" At high speed: ASC. At low speed: freewheel.

* **5. Circuit Diagram:** ![KiCad schematic for Question 51](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_51.svg)
KiCad source: `schematics/kicad/q16_51.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: DC-link voltage in freewheel and ASC, ASC phase currents, and braking torque at 12 000 rpm with the contactor open](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_51.png)

**Key points (from the simulation):**

- Freewheel: the body diodes charge the link from 800 V to **1096 V**, with phase current pulses up to 137 A.
- ASC: the link stays at **800 V**; the phase currents peak at **849 A** (2 × I_sc) and settle to ±431 A around an offset that decays slowly.
- Braking torque: almost zero in freewheel once the link is charged. In ASC it oscillates **±300 N·m** during the transient, with a mean of only about 32 N·m.

## Question 52: The contactor opens at 13 000 rpm (back-EMF 1300 V line-to-line) with a 500 µF DC link. The detection threshold is 950 V and the switches are rated 1200 V. What is the fault-tolerant time interval (FTTI)? Can a software over-voltage check that reacts in 1.5 ms meet it, or do you need a hardware path?

* **Source & Skill Tag:** [1] §9.13.1 Overvoltage crowbars (B. IC overvoltage sensing); §10.8.1 dc problems | Power Electronics & BMS
* **1. Direct Answer:**
In ISO 26262 the **FTTI** is the time from the occurrence of a fault to the occurrence of the hazard if nothing reacts. Here the fault is detectable at 950 V and the hazard is reached at 1200 V. Without any reaction the simulated link crosses 950 V at 0.51 ms and 1200 V at 1.32 ms, so the time available after detection is **0.81 ms**. A safety mechanism must detect *and* reach the safe state within that time: `FDTI + FRTI < FTTI`, where FDTI is the fault detection time interval and FRTI the fault reaction time interval. The **software path** (ADC sampled in a 1 ms task, filtered, then commanding ASC) needs about 1.5 ms. The link reaches **1244 V**, which fails the goal. A **hardware path** (divider → comparator → gate drivers forced into ASC, no MCU in the loop) reacts in about 5 µs and holds the link at **952 V**. This is why over-voltage and over-current protection in an inverter is always a hardware comparator, like the IC overvoltage sensing that fires a crowbar in [1] §9.13.1. The software check stays as a second, slower layer with diagnostics.

* **2. Step-by-Step Calculation:**
1. Charging rate: the diode bridge pushes current pulses of about 150–200 A into C. `dV/dt = i/C ≈ 150 A/500 µF = 0.3 V/µs`, which matches the simulated 950 → 1200 V in 0.8 ms (average 0.31 V/µs).
2. FTTI (from detection) = 1.322 − 0.514 = **0.81 ms**.
3. Hardware path: comparator 1 µs, gate driver 1 µs, switching 1 µs → about 5 µs including margin: `5 µs ≪ 0.81 ms` ✔.
4. Software path: sampling ≤ 1 ms, plausibility filter 0.3 ms, reaction 0.2 ms → 1.5 ms > 0.81 ms ✘ (link reaches 1244 V).
5. Doubling C halves dV/dt and doubles the FTTI to 1.6 ms. Even then a 1.5 ms software path has almost no margin, so the fix belongs in hardware, not in capacitance.

* **3. Tricky Points Top Companies Ask:**
- **FTTI is a property of the system, not of the circuit:** it comes from the hazard analysis (HARA) and the physics (here C, the speed and the back-EMF). The safety concept then allocates FDTI and FRTI to the hardware and software.
- **The comparator path must be independent:** its own reference, its own divider and a direct gate-driver input. If it shares the ADC divider with the software path, a single resistor failure disables both (a common-cause failure).
- **Latent faults:** a hardware comparator that never fires can be broken for years. A start-up test (inject a test voltage, check that the comparator trips) is the diagnostic for the safety mechanism itself, the "latent fault metric" in ISO 26262 Part 5.
- **Threshold vs noise:** 950 V is set above the normal maximum (plus regenerative overshoot) and below the rating, with a few µs of filtering. Too much filtering eats into the FTTI.
- **ASIL:** the safety goal "avoid DC-link over-voltage" is typically ASIL C–D in a traction drive. Decomposition (e.g. ASIL B(D) hardware + ASIL B(D) software) only works if the two paths are really independent.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Detect + react < FTTI. Microseconds belong to hardware, milliseconds to software.**" If the FTTI is under a few ms, the safety mechanism is a comparator.

* **5. Circuit Diagram:** ![KiCad schematic for Question 52](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_52.svg)
KiCad source: `schematics/kicad/q16_52.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: DC-link voltage with no reaction, a 1.5 ms software reaction and a 5 µs hardware ASC reaction; phase-a current](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_52.png)

**Key points (from the simulation):**

- No reaction: the link crosses 950 V at **0.51 ms** and 1200 V at **1.32 ms** → FTTI **0.81 ms**, final value 1270 V.
- Software path (1.5 ms): too late, peak **1244 V** above the 1200 V rating.
- Hardware comparator → ASC (5 µs): the link is held at **952 V**; the phase currents become the ASC short-circuit current.

## Question 53: An inverter measures all three phase currents (each sensor ±1 % gain, ±1.5 A offset). How can you detect a faulty sensor without a second set of sensors? Set the threshold and find the smallest gain fault you can detect and how quickly.

* **Source & Skill Tag:** [1] §1.2 Voltage, current, and resistance (Kirchhoff's current law) | Power Electronics & BMS
* **1. Direct Answer:**
The motor star point is floating, so **Kirchhoff's current law** ([1] §1.2) forces `i_a + i_b + i_c = 0` exactly. The sum of the three *measured* currents is therefore only measurement error: offsets, gain mismatch and noise. A broken or drifting sensor makes the sum grow. This is a **plausibility diagnostic** made from the redundancy you already have. Set the threshold from the tolerance budget: the healthy residual is at most about 7.8 A peak (RSS of three sensors with 4.5 A worst error each), and a 3× margin gives a threshold of 23 A peak (**15 A** as a rectified, 1 ms-filtered mean). In the simulation a phase-b gain drop to 0.85 leaves a 45 A-peak sine in the sum. It is flagged **2.4 ms** after the fault and latched, which is well inside a typical current-loop FTTI of about 10 ms. A **3 %** gain fault stays below the threshold and is never flagged. The smallest detectable gain fault is about **8 %**, so smaller errors must be covered by another mechanism (e.g. comparing measured torque or DC-link power).

* **2. Step-by-Step Calculation:**
1. Per-sensor worst error at 300 A: `1 % × 300 + 1.5 = 4.5 A`.
2. Three independent sensors, RSS: `4.5 × √3 = 7.8 A`. With 3× margin: 23.4 A peak.
3. As a rectified mean (sine): `23.4 × 2/π = 14.9 A`.
4. 15 % fault: residual = 0.15 × 300 = 45 A peak → rectified mean 28.6 A > 14.9 A ✔, detected in 2.4 ms (1 ms filter plus part of a half cycle).
5. 3 % fault: 9 A peak → 5.7 A mean ✘. Minimum detectable gain error: `14.9/(0.637 × 300) ≈ 7.8 %`.

* **3. Tricky Points Top Companies Ask:**
- **Common-cause faults are invisible:** if all three sensors share one ADC reference and it drifts by 10 %, all gains move together and the sum stays zero. Diagnostic coverage must list what the check *cannot* see, and a reference-voltage monitor covers that gap.
- **Two-sensor systems** (i_c computed as −i_a − i_b) have no redundancy left: the sum is zero by definition. Adding the third sensor is often the cheapest safety mechanism.
- **Threshold vs coverage trade-off:** a lower threshold catches smaller faults but trips on healthy units at extreme tolerance or on noise. This is exactly the tolerance budget of T16.10.
- **Latch, then react:** a gain fault makes the rectified residual dip at every zero crossing, so the flag must be latched (or debounced) before it requests the safe state. Otherwise it chatters.
- **Diagnostic coverage in ISO 26262 Part 5:** a plausibility check across redundant signals is typically rated "medium" (90 %) coverage. The single-point fault metric (SPFM) and latent fault metric (LFM) targets for ASIL C/D are ≥ 97 %/≥ 80 % and ≥ 99 %/≥ 90 %.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Three currents into a floating star must add to zero; anything else is the sensor talking.**" The threshold comes from the tolerance budget, not from a guess.

* **5. Circuit Diagram:** ![KiCad schematic for Question 53](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_53.svg)
KiCad source: `schematics/kicad/q16_53.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: measured phase currents with a phase-b gain fault at 30 ms, the Kirchhoff residual and its filtered value, and the latched diagnostic flag](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_53.png)

**Key points (from the simulation):**

- Healthy (0–30 ms): the residual is only about 1–3 A (offsets and noise), far below the 15 A threshold.
- 15 % gain fault at 30 ms: a 45 A-peak residual appears and is flagged after **2.4 ms**.
- 3 % gain fault: the filtered residual peaks at 14.2 A and **never** crosses the threshold, so it stays latent.

## Question 54: An 800 V inverter has a 500 µF DC link. After HV-off the link must fall below 60 V within 5 s (active discharge) and within 120 s if the active path fails (passive discharge). Size the active resistor and the bleeder, and check the power in each.

* **Source & Skill Tag:** [1] §3.6.2 Some depletion-mode circuits (B. HV capacitor discharge); §9.5.4 Unregulated split supply – on the bench! | Power Electronics & BMS
* **1. Direct Answer:**
The stored energy is `½CV² = 160 J`, enough to be lethal, so the link must be discharged on every HV-off. The **active discharge** (47 Ω switched by Q1 when DISCHARGE_EN is set) reaches 60 V in **61 ms**. It is fast, but it depends on the MCU, the gate driver and the 12 V supply: one failure disables it. That is why a **passive bleeder** must meet the 120 s requirement **on its own**. [1] §3.6.2 describes this "bleeder" idea for HV capacitors, and [1] §9.5.4 notes that bleeders also stop a supply staying charged after switch-off. A 220 kΩ bleeder gives τ = 110 s and needs **285 s**, which fails. The largest value that passes is 92 kΩ; **82 kΩ** gives **106 s**. The price is 7.8 W dissipated *continuously* while the car drives, from several series resistors (for voltage rating and creepage). The active resistor sees a peak of **13.6 kW** and absorbs **160 J** in about 0.1 s, so it must be a pulse-rated (wire-wound or thick-film energy-rated) part, not a 2 W SMD resistor.

* **2. Step-by-Step Calculation:**
1. Discharge to 60 V: `t = RC × ln(800/60) = 2.59 RC`.
2. Active: `47 Ω × 500 µF = 23.5 ms` → `t = 61 ms` ✔ (5 s target).
3. Passive 220 kΩ: `τ = 110 s` → `t = 285 s` ✘. Required `R ≤ 120/(500 µF × 2.59) = 92.6 kΩ`; 82 kΩ → `t = 106 s` ✔.
4. Bleeder power at 800 V: `800²/82 k = 7.8 W` (220 kΩ: 2.9 W).
5. Active resistor: peak `800²/47 = 13.6 kW`; energy 160 J in ≈ 5τ = 118 ms. A 2 W resistor with ~1 J pulse capability would fail open, and the discharge would then silently depend on the bleeder.

* **3. Tricky Points Top Companies Ask:**
- **Bleeder size is a trade-off:** smaller R discharges faster but wastes power and heats the board all the time. 7.8 W at 800 V is a real thermal and efficiency cost, so some designs switch the bleeder in with a normally-on (depletion-mode) MOSFET, exactly the circuit idea in [1] §3.6.2.
- **Motor back-EMF:** if the motor is still spinning, discharge is impossible in freewheel (Q51) until the speed falls. The discharge requirement assumes standstill, or the active discharge runs current through the motor windings.
- **Diagnose the active path:** measure the discharge time at every HV-off. If it is too slow, store a fault, because the next failure (bleeder open) would leave the link live.
- **DFMEA entry:** failure mode "bleeder open" has high severity but no effect in normal use (a latent fault). Detection: the link voltage still above threshold after the expected passive decay time, checked during service or at the next start.
- **Rated voltage:** 800 V across one 0805 resistor exceeds its 150–200 V rating; use 4–6 resistors in series, also for creepage.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Active is fast, passive is the guarantee.**" t(60 V) ≈ 2.6 RC from 800 V; size the bleeder for the passive time limit and accept its watts.

* **5. Circuit Diagram:** ![KiCad schematic for Question 54](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_54.svg)
KiCad source: `schematics/kicad/q16_54.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: DC-link voltage after HV-off with active discharge and with 220 kΩ and 82 kΩ bleeders (log time), and the power and energy in the 47 Ω resistor](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_54.png)

**Key points (from the simulation):**

- Active 47 Ω: 60 V after **0.061 s**, well inside 5 s.
- Active path failed, 220 kΩ: **285 s**, fails 120 s; 82 kΩ: **106 s**, passes.
- 47 Ω resistor: **13.6 kW** peak, **160 J** total, almost all within 0.1 s.

## Question 55: Design an analog window watchdog that disables the gate drivers when the MCU stops kicking it or kicks it too often. Use a 100 µA current source into 1 µF with thresholds of 0.5 V and 2.0 V. What window does it give, and how fast does it catch a lockup and a runaway loop?

* **Source & Skill Tag:** [1] §10.8.1 dc problems (A. Lockup, supervisors and watchdog); §15.4.2 Microcontroller code | Power Electronics & BMS
* **1. Direct Answer:**
The capacitor ramps at `I/C = 0.1 V/ms` and every kick (a short pulse on Q1) discharges it. Comparator U1 trips when v_C passes **2.0 V**: no kick for **20 ms** means the MCU has stopped (a lockup, [1] §10.8.1). Comparator U2 checks the voltage at the moment of each kick. A kick while v_C is still below **0.5 V** (less than **5 ms** after the last one) means the software is running too fast, e.g. stuck in a loop that kicks the watchdog. A simple timeout watchdog cannot see that, but a **window** watchdog can. The allowed kick period is therefore **5–20 ms**, and the normal 10 ms kick sits in the middle. In the simulation the kicks stop after 40 ms and the **timeout** fault appears at **60 ms**; in the runaway case the first early kick at **42 ms** is flagged at once. Both outputs are latched and pull the gate-driver ENABLE low in **hardware**, so the safe state does not depend on the MCU that just failed. [1] §15.4.2 shows the same idea in firmware: the main loop kicks the watchdog, and a stuck program causes a reset.

* **2. Step-by-Step Calculation:**
1. Ramp: `dV/dt = 100 µA/1 µF = 0.1 V/ms`.
2. Timeout: `2.0 V/0.1 V/ms = 20 ms`. Early limit: `0.5 V/0.1 V/ms = 5 ms`.
3. Normal kick period 10 ms → the peak v_C is 1.0 V, in the middle of the window.
4. Lockup after the last kick at 40 ms → fault at 40 + 20 = **60 ms**.
5. Tolerances: I ±10 %, C ±10 %, thresholds ±2 % → the window spans about 4.1–6.1 ms (early) and 16.4–24.4 ms (late). The kick period must stay inside 6.1–16.4 ms on every unit, and 10 ms still fits.

* **3. Tricky Points Top Companies Ask:**
- **Where to kick:** the kick goes at the end of the main control loop after all checks pass, never from a timer interrupt (the interrupt keeps running when the main loop hangs).
- **Question-and-answer watchdogs:** for ASIL C/D the watchdog sends a question and the MCU must return the right answer within the window. This proves that the program flow is correct, not just that something toggles a pin.
- **Independence:** the watchdog needs its own clock (here the RC ramp) and its own supply monitoring. A watchdog clocked from the MCU oscillator cannot detect a stopped oscillator.
- **Response time vs FTTI:** a 20 ms timeout is fine for slow faults. Fast faults (over-current, over-voltage in Q52) need their own hardware comparators, and the watchdog is not fast enough for them.
- **Startup:** after reset the MCU needs time to boot; the watchdog must either start disabled for a fixed time or hold ENABLE low until the first valid kick sequence. Brown-out supervisors ([1] §10.8.1) keep reset active while the supply is out of tolerance.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Too late = dead, too early = mad; both mean gates off.**" Put the nominal kick in the middle of the window with margin for tolerance.

* **5. Circuit Diagram:** ![KiCad schematic for Question 55](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_55.svg)
KiCad source: `schematics/kicad/q16_55.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: watchdog capacitor voltage for a lockup and a runaway MCU against the 0.5 V and 2.0 V window, and the gate-driver enable](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_55.png)

**Key points (from the simulation):**

- Normal operation: v_C peaks at 1.0 V every 10 ms, inside the 0.5–2.0 V window.
- Lockup (no kicks after 40 ms): v_C crosses 2.0 V and the **timeout** fault appears at **60 ms**.
- Runaway (kicks every 2 ms from 42 ms): the first kick arrives at v_C = 0.2 V and the **early-kick** fault appears at **42 ms**.
- In both cases the gate-driver enable goes to the safe state without the MCU.

## Topic reference — T16.11: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.2 | Voltage, current, and resistance (Kirchhoff's current law) | 2–3 | Q16.53 |
| §3.6.2 | Some depletion-mode circuits (B. HV capacitor discharge) | 209–211 | Q16.54 |
| §9.4.2 | Safe operating area | 627–628 | Q16.51 |
| §9.5.4 | Unregulated split supply – on the bench! (bleeders) | 634–635 | Q16.54 |
| §9.13.1 | Overvoltage crowbars (A. Zener sensing, B. IC overvoltage sensing, C. Clamps) | 690–693 | Q16.51, Q16.52 |
| §10.8.1 | dc problems (A. Lockup, B. Startup clear; supervisors and watchdog, Table 10.6) | 755–756 | Q16.52, Q16.55 |
| §15.4.2 | Microcontroller code (watchdog and brownout reset) | 1064–1065 | Q16.55 |
| §9.13.3 | Foldback current limiting | 693–695 | background |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T16.12 Inverter EMC: dv/dt common-mode current, Y-capacitors, commutation-loop layout, CISPR 25

## Question 56: An 800 V SiC leg switches at 20 kHz, and its switch node has 100 pF of capacitance to the grounded heatsink. Estimate the common-mode current and the conducted spectrum measured on the CISPR 25 artificial networks for 5 V/ns and 50 V/ns edges. Where does the spectrum start to fall?

* **Source & Skill Tag:** [1] §8.16.1 Interfering signals (C. Capacitive coupling); §1.7.4 Reactance of capacitors and inductors | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
Every edge drives a current `i = C_par·dv/dt` from the switch node into the heatsink. That is **0.5 A** at 5 V/ns and **5 A** at 50 V/ns; the simulation shows 0.64 A and 6.4 A peaks, including some ringing with the 100 nH housing strap. This current has to get back to the DC link. Without Y-capacitors it returns through the housing, the vehicle chassis and the two **5 µH / 50 Ω artificial networks** of the CISPR 25 set-up, and the voltage on their 50 Ω ports *is* the conducted emission. The spectrum of a trapezoid is flat (for the current) up to the corner frequency **1/(π·t_r)** and then falls at 20 dB/decade. The capacitive coupling into 25 Ω (two networks in parallel) turns this into an LISN voltage plateau of about **100 dBµV**. With 5 V/ns the plateau ends at **2 MHz**, and at 30 MHz the level is 77 dBµV. With 50 V/ns it stays near 100 dBµV up to **20 MHz**, and at 30 MHz it is still 100 dBµV, **23 dB more** for the same 100 pF. CISPR 25 Class 5 limits are of the order of 40–70 dBµV, so 30–60 dB must come from filtering and layout (Q16.57–Q16.60), not from slower edges alone.

* **2. Step-by-Step Calculation:**
1. Peak CM current: 50 V/ns × 100 pF = **5 A**; 5 V/ns × 100 pF = 0.5 A.
2. Harmonics of a 50 % square wave: `V_n = 2V/(nπ)` for odd n. The current is `I_n = 2πf·C·V_n = 4·C·V/T` = 4 × 100 pF × 800 V × 20 kHz = **6.4 mA** per harmonic, flat with frequency.
3. Into 25 Ω: 0.16 V amplitude = 113 mV rms → **101 dBµV** (simulated 101 dBµV at 10 MHz).
4. Corner frequency: `1/(π t_r)` = 1/(π × 160 ns) = **2 MHz**, or 1/(π × 16 ns) = **20 MHz**. Above it, −20 dB/decade: at 30 MHz the 160 ns edge is `20·log(30/2) = 23.5 dB` below its plateau, the 16 ns edge only `20·log(30/20) = 3.5 dB` → difference ≈ 20 dB (simulated 23 dB).
5. Nulls of the sinc envelope at multiples of 1/t_r (6.25, 12.5 … MHz for 160 ns) are real, but they move with temperature and load. Design to the envelope, never to a null.

* **3. Tricky Points Top Companies Ask:**
- **Common mode vs differential mode:** CM current flows out on both HV lines together and back through chassis; DM current flows out on HV+ and back on HV−. A CM choke and Y-caps fight CM; X-caps and the DC link fight DM. Measure both (or the HV+ and HV− network voltages and compute their sum and difference).
- **C_par is not only the heatsink:** the module baseplate (insulated substrate, 50–200 pF), the motor windings to the frame (several nF) and the cable capacitance all add up. The motor side is often the largest.
- **Slowing the edge costs switching loss:** going from 50 to 5 V/ns multiplies the switching energy several times. The usual compromise is 10–30 V/ns plus filtering.
- **Low-frequency end:** below ~1 MHz the 5 µH of the network no longer looks like an open circuit, so part of the current bypasses the 50 Ω port (86 dBµV at 0.3 MHz in the simulation).
- **The measurement is a peak detector with 9 kHz bandwidth:** at 20 kHz switching each harmonic is resolved separately. At 100 kHz switching the same receiver sees each harmonic as a separate line too, but the plateau rises 14 dB (`4CV/T` ∝ f_sw).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**i = C·dv/dt, flat to 1/(π t_r), then −20 dB/decade.**" Every 10× in dv/dt pushes the corner up 10× and adds 20 dB above it.

* **5. Circuit Diagram:** ![KiCad schematic for Question 56](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_56.svg)
KiCad source: `schematics/kicad/q16_56.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: common-mode current pulse into the heatsink for 5 and 50 V/ns edges, and the conducted spectrum on the CISPR 25 network](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_56.png)

**Key points (from the simulation):**

- CM current pulse: **0.64 A** for 160 ns at 5 V/ns, **6.4 A** for 16 ns at 50 V/ns: the same charge, `Q = C·ΔV = 80 nC`.
- Both spectra sit near **96–101 dBµV** up to their corner frequency (2 MHz and 20 MHz).
- At 30 MHz: 77 dBµV (5 V/ns) vs 100 dBµV (50 V/ns); at 100 MHz: 56 vs 77 dBµV.

## Question 57: Why do traction inverters put Y-capacitors from HV+ and HV− to the housing? Compare 0, 2 × 4.7 nF and 2 × 47 nF on the spectrum, and explain what limits their value.

* **Source & Skill Tag:** [1] §9.8.3 Switchers: looking more closely (A. Input filtering); §8.16.2 Signal grounds (A. Common grounding blunders) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The CM current from Q16.56 must return to the DC link somehow. A **Y-capacitor** from each HV rail to the housing gives it a short, local path, so it does not have to travel through the vehicle chassis and the artificial networks. It works when the Y-cap impedance is **much lower** than the outside path (housing strap plus 25 Ω of the two networks). In the simulation, 2 × 47 nF lowers the LISN voltage at 10 MHz from 101 to **37 dBµV (−65 dB)**, and 2 × 4.7 nF lowers it to 76 dBµV (−25 dB). Two effects limit this. (1) Each Y-cap has **ESL** (5 nH here): 47 nF resonates at 10.4 MHz, and above that it is an inductor, so at 30 MHz the 4.7 nF part (resonance 33 MHz) is actually better. (2) Together with the 5 µH network inductance, the Y-caps form a **resonant circuit**. 47 nF peaks at 0.33 MHz, making the spectrum *worse* there (99 vs 86 dBµV), so Y-caps alone are not a filter and need a CM choke (Q16.58). The value is capped by **safety**: the energy a person could receive from HV to chassis (`½·C_Y·V²`, typically ≤ 0.2 J) and the insulation-monitoring time constant (Q16.35).

* **2. Step-by-Step Calculation:**
1. Y-cap impedance at 10 MHz: 47 nF → 0.34 Ω capacitive, 5 nH → 0.31 Ω inductive. Near resonance (10.4 MHz) only the ESR remains → deep null (simulated −65 dB).
2. Outside path: 100 nH strap = 6.3 Ω at 10 MHz, plus 25 Ω → about 32 Ω. The ratio 32/0.3 ≈ 40 dB, plus the resonance effect.
3. LF resonance with the networks: `f = 1/(2π√(2.5 µH × 94 nF)) = 0.33 MHz` (47 nF); for 4.7 nF → 1.04 MHz (simulated peak 101 dBµV at 1 MHz).
4. Touch energy at 800 V for 2 × 47 nF: `½ × 94 nF × 800² = 30 mJ` → well below 0.2 J. The limit is reached at about 0.6 µF total.
5. ESL resonance: `f = 1/(2π√(5 nH × 47 nF)) = 10.4 MHz`; 4.7 nF → 33 MHz.

* **3. Tricky Points Top Companies Ask:**
- **The Y-cap ESL is mostly layout:** 1 nH per mm of lead or trace. Mount the Y-caps directly between the HV busbar and the housing with the shortest possible strap; a 2 cm lead turns a 47 nF part into a 20 nH inductor above 5 MHz.
- **Two values in parallel:** a large (47–100 nF) film part for 0.15–10 MHz plus a small (1–4.7 nF) ceramic part for 10–100 MHz. Watch the parallel anti-resonance between them.
- **Y-caps load the IMD:** total Y-capacitance slows the insulation-monitoring measurement (Q16.35) and adds touch current when an HV rail faults to chassis.
- **Ratings:** Y2/Y1-class safety capacitors are required (they fail open, not short). Derating for 800 V systems with 1000 V+ transients is essential.
- **Where is "the housing"?** Y-caps only help if the housing is a low-impedance return to the switch's parasitic capacitance: the heatsink, the module baseplate and the cable shields must all bond to the same metal.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Give the noise a short way home.**" A Y-cap works only below its ESL resonance and only if its strap is short; the safety energy limit sets the ceiling.

* **5. Circuit Diagram:** ![KiCad schematic for Question 57](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_57.svg)
KiCad source: `schematics/kicad/q16_57.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: conducted spectrum with no Y-capacitors, 2 × 4.7 nF and 2 × 47 nF, and the improvement in dB](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_57.png)

**Key points (from the simulation):**

- 10 MHz: **101 → 76 → 37 dBµV** for 0 / 4.7 / 47 nF.
- 30 MHz: 4.7 nF (48 dBµV) beats 47 nF (60 dBµV) because 47 nF is already inductive.
- Below 1 MHz the Y-caps resonate with the 2 × 5 µH of the networks: 47 nF is **13 dB worse** at 0.33 MHz than no Y-caps at all.

## Question 58: A 100 µH common-mode choke is added between the artificial networks and the 2 × 47 nF Y-capacitors. How much attenuation does it give, and what does 20 pF of winding capacitance do to it?

* **Source & Skill Tag:** [1] §9.8.3 Switchers: looking more closely (A. Input filtering, common-mode choke) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The choke and the Y-caps form an **L-C low-pass for common mode**: the choke's high impedance pushes the CM current into the Y-caps instead of into the networks. Both HV lines pass through the same core in the same direction, so the DC and load current cancel (no saturation) while the CM current sees the full inductance. In the simulation the choke gives **30–36 dB** at 0.3–3 MHz and also removes the 0.33 MHz Y-cap resonance of Q16.57 (99 → 63 dBµV). A real choke, however, has **winding capacitance**: 20 pF across 100 µH self-resonates at **3.6 MHz**. Above that the choke behaves like a 20 pF capacitor and its impedance *falls* with frequency. At 30 MHz the attenuation drops from 29 dB (ideal) to **11 dB**, and at 100 MHz the "filtered" spectrum is **6 dB worse** than with no choke at all. So the choke handles 150 kHz–10 MHz, and above that you rely on Y-caps with low ESL, a small HF ferrite and layout.

* **2. Step-by-Step Calculation:**
1. Choke impedance at 1 MHz: `2π × 1 MHz × 100 µH = 628 Ω`; Y-cap 2 × 47 nF = 1.7 Ω. Divider ≈ 1.7/628 → about 50 dB ideal (simulated 30 dB, limited by the 2 kΩ core loss and the ESL).
2. Self-resonance: `f = 1/(2π√(100 µH × 20 pF)) = 3.56 MHz`.
3. Above f_SR: `Z = 1/(2π·f·20 pF)` = 265 Ω at 30 MHz and 80 Ω at 100 MHz, falling by 20 dB/decade.
4. L-C corner of the choke with the Y-caps: `1/(2π√(100 µH × 94 nF)) = 52 kHz`, below the 150 kHz band, so the L-C resonance itself is not measured. Its Q is set by the core loss.
5. Core loss is a feature: nanocrystalline or ferrite cores become resistive (hundreds of Ω to kΩ) at MHz frequencies, which damps the filter resonances.

* **3. Tricky Points Top Companies Ask:**
- **Leakage inductance is a DM filter for free:** a CM choke has 0.5–2 % leakage, which together with X-caps or the DC link gives some DM filtering ([1] §9.8.3 uses the leakage inductance of the CM choke this way).
- **Saturation by CM current, not by load current:** the core saturates if the CM volt-seconds are too large: `B = ∫V_CM dt/(N·A)`. In an inverter the CM voltage is a 3-level staircase at f_sw with up to ±V_DC/2, so check flux at the lowest switching frequency.
- **Winding capacitance:** use single-layer windings, sectioned windings or a split choke (two smaller chokes in series with a Y-cap stage in between) to push f_SR up.
- **Where to put the choke:** between the Y-caps and the outside world, as here, so the Y-caps return the current *before* it reaches the choke. A choke with nothing behind it to return the current to has nothing to work against.
- **Temperature:** nanocrystalline cores keep permeability to 120 °C+; MnZn ferrites lose it near their Curie point, and the choke "disappears" in a hot inverter.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Above self-resonance, a choke is just a capacitor.**" f_SR = 1/(2π√(L·C_w)); everything above it needs another filter stage.

* **5. Circuit Diagram:** ![KiCad schematic for Question 58](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_58.svg)
KiCad source: `schematics/kicad/q16_58.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: conducted spectrum with Y-capacitors only, with an ideal 100 µH CM choke and with 20 pF winding capacitance, and the choke attenuation](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_58.png)

**Key points (from the simulation):**

- Ideal choke: **30–36 dB** at 0.3–3 MHz and 23–29 dB up to 100 MHz.
- With 20 pF winding capacitance: identical up to the 3.6 MHz self-resonance, then the attenuation falls: **11 dB** at 30 MHz, **−6 dB** at 100 MHz.
- The 0.33 MHz peak of the Y-caps alone (99 dBµV) drops to **63 dBµV** with the choke.

## Question 59: The commutation loop of the leg has 5 nH or 20 nH, with C_oss = 400 pF. What does this do to the switch-node waveform and to the conducted spectrum? Does an RC snubber help, and what does it cost?

* **Source & Skill Tag:** [1] §8.16.1 Interfering signals (D. Magnetic coupling, E. Circuit boards and cables); §1.7.4 Reactance of capacitors and inductors | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
After every edge the loop inductance rings with the output capacitance at `f = 1/(2π√(L·C_oss))`: **56 MHz** for 20 nH and **113 MHz** for 5 nH. In the time domain this is the overshoot (163 V for 20 nH, 98 V for 5 nH; see Q16.14 for the voltage-rating side). In the spectrum it is a **resonance bump** on top of the trapezoid envelope. With 20 nH it lands at 56 MHz, in the middle of the 30–108 MHz band where CISPR 25 limits are lowest (FM, DAB and mobile-service bands), adding about **15 dB** there. A 5 nH layout moves the ring to 113 MHz, above the conducted band, and lowers the overshoot. An **RC snubber** (7 Ω ≈ √(L/C_oss), 1.2 nF ≈ 3·C_oss) does not reduce the first peak (170 V), but it damps the ringing: −14 dB at 56 MHz. The cost is power: the snubber capacitor is charged and discharged every cycle, `C·V²·f = 1.2 nF × 800² × 20 kHz = 15 W` per leg. Lowering the loop inductance is the real fix; the snubber is the patch.

* **2. Step-by-Step Calculation:**
1. Ring frequency: `1/(2π√(20 nH × 400 pF)) = 56 MHz`; 5 nH → 113 MHz.
2. Characteristic impedance: `Z₀ = √(L/C) = √(20 nH/400 pF) = 7.1 Ω` → snubber R = 7 Ω; C_snub ≈ 3 × C_oss = 1.2 nF.
3. Q of the ring without the snubber: `Z₀/R_loop = 7.1/0.5 ≈ 14`. That is why the bump stands about 15 dB above the envelope.
4. Snubber loss: `C·V²·f_sw = 1.2 nF × 640 000 V² × 20 kHz = 15.4 W` per leg (6 legs/switches: tens of W).
5. Overshoot grows with the loop inductance: 163 V for 20 nH vs 98 V for 5 nH. The 18 ns ring period of the 20 nH loop is close to the 16 ns edge, so the edge excites it strongly.

* **3. Tricky Points Top Companies Ask:**
- **The ring couples by H-field too:** a 56 MHz current in a large commutation loop radiates and couples into nearby signal loops ([1] §8.16.1 D). Laminated busbars and overlapping DC+/DC− planes cut both the loop inductance and the radiation.
- **The ring frequency moves with current and temperature:** C_oss is strongly voltage-dependent (SiC: 2–4× change). Test at several DC-link voltages, because the peak can walk into a sensitive band.
- **Gate-resistor tuning:** a higher turn-off R_g lowers di/dt and the ring amplitude without a snubber, but adds switching loss; it is the first knob in an EMC debug session.
- **Snubber placement:** the RC must sit directly at the module terminals. If its own loop is 10 nH, it is part of the problem.
- **Ferrite beads on the gate are not a fix for power-loop ringing;** they can even make the gate loop unstable.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Every nanohenry rings somewhere.**" f = 1/(2π√(L·C_oss)): keep the loop small enough that the ring sits above 108 MHz, or damp it with R ≈ √(L/C).

* **5. Circuit Diagram:** ![KiCad schematic for Question 59](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_59.svg)
KiCad source: `schematics/kicad/q16_59.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: switch-node turn-on ringing with 5 nH, 20 nH and 20 nH plus RC snubber, and the conducted spectrum with the ring frequencies marked](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_59.png)

**Key points (from the simulation):**

- 20 nH: overshoot **163 V**, ringing at 56 MHz, spectral bump of about +15 dB (62 dBµV at 56 MHz).
- 5 nH: overshoot **98 V**, ringing at 113 MHz, above the conducted band (but at 100 MHz the edge of the bump shows: 71 dBµV).
- 20 nH + RC snubber: first peak unchanged (170 V), ringing damped → **49 dBµV** at 56 MHz (−14 dB), at a cost of ≈ 15 W per leg.

## Question 60: The motor is fed through a 5 m shielded cable (1 nF phase-to-shield). Compare a 360° shield bond at the inverter (1 nH) with a 6 cm pigtail (60 nH). Where does the common-mode current go, and what happens to the spectrum?

* **Source & Skill Tag:** [1] §12.10.1 Coaxial cable; §8.16.1 Interfering signals (F. Radiofrequency coupling); §8.16.3 Grounding between instruments | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The phase-to-shield capacitance is the largest C_par in the system: 1 nF × 50 V/ns = **50 A** per edge (simulated 56 A). The shield exists to carry this current back to the inverter housing, where the Y-caps close the loop. With a **360° bond** (cable gland) the bond is about 1 nH: 99 % of the current returns through it, only **0.7 A (1 %)** goes via the motor frame and the vehicle chassis, and the shield-to-housing voltage is 14 V. A **6 cm pigtail** is about 60 nH. The same current develops up to **412 V** of ringing across it, and **15 A (21 %)** is pushed through the motor frame into the chassis. The chassis then works as part of the antenna, and the conducted level at 10 MHz rises from 56 to **96 dBµV (+40 dB)**, at 30 MHz from 83 to 102 dBµV. The shield is only as good as its termination: [1] §12.10.1 treats the coax shield as the return conductor, and a pigtail is an inductor in that return.

* **2. Step-by-Step Calculation:**
1. Shield current: `i = 1 nF × 50 V/ns = 50 A` peak (simulated 56–57 A).
2. Pigtail voltage: `L·di/dt ≈ 60 nH × 50 A/10 ns = 300 V` (simulated 412 V peak with ringing).
3. 360° bond: `1 nH × 50 A/10 ns = 5 V` (simulated 14 V).
4. Current split: the motor-frame strap (150 nH) vs the bond: 150/(150 + 1) ≈ 99 % via the bond with 360°, but 150/(150 + 60) ≈ 71 % with the pigtail (simulated 79 %/21 % by peak current).
5. Pigtail resonance with the cable capacitance: `1/(2π√(60 nH × 1 nF)) = 20 MHz` → the strongest increase is in the 10–30 MHz band (+40 dB at 10 MHz).

* **3. Tricky Points Top Companies Ask:**
- **Bond both ends:** at the inverter (360° to the housing, near the Y-caps) and at the motor (360° to the frame). Bonding at one end only ("to avoid ground loops") is the audio rule ([1] §8.16.3) and does not apply at MHz.
- **Transfer impedance:** a cable's shielding quality is specified as Z_T (mΩ/m). Braid coverage, a foil layer and connector quality set it, and the connector usually dominates.
- **Motor bearing currents:** the same CM voltage drives current through the motor bearings (EDM pitting). Shaft grounding rings or insulated bearings fix that; the shield bond determines how much current goes there.
- **Cable capacitance grows with length:** 200 pF/m; long cables can need a dv/dt filter or sine filter at the inverter output.
- **Inspection:** a pigtail added during assembly "to make it fit" can ruin an EMC result. Specify the gland in the drawing and check it in the DV/PV test sample.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A pigtail is an inductor in the return path: 1 nH per mm.**" Terminate shields 360° at both ends, right next to the Y-caps.

* **5. Circuit Diagram:** ![KiCad schematic for Question 60](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_60.svg)
KiCad source: `schematics/kicad/q16_60.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: shield current split between the inverter housing and the motor frame for a 360° bond and a pigtail, and the conducted spectrum](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_60.png)

**Key points (from the simulation):**

- 360° bond: **56 A** back to the housing, **0.7 A** through the motor frame and chassis, 14 V across the bond.
- 6 cm pigtail: 57 A total, **15 A** through the chassis path, up to **412 V** of ringing across the pigtail.
- Spectrum: +40 dB at 10 MHz (56 → 96 dBµV) and +19 dB at 30 MHz (83 → 102 dBµV) with the pigtail.

## Topic reference — T16.12: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.7.4 | Reactance of capacitors and inductors | 45–46 | Q16.56, Q16.59 |
| §8.16.1 | Interfering signals (C. Capacitive coupling, D. Magnetic coupling, E. Circuit boards and cables, F. Radiofrequency coupling) | 579–582 | Q16.56, Q16.59, Q16.60 |
| §8.16.2 | Signal grounds (A. Common grounding blunders) | 582–583 | Q16.57 |
| §8.16.3 | Grounding between instruments | 583–587 | Q16.60 |
| §9.8.3 | Switchers: looking more closely (A. Input filtering, common-mode choke) | 668–669 | Q16.57, Q16.58 |
| §12.10.1 | Coaxial cable | 858–860 | Q16.60 |
| §12.10.3 | Differential-pair cable | 864–871 | background |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T16.13 Prototype ECU bring-up: double-pulse test, HV probing, current probes, validation

## Question 61: You must characterise a 1200 V SiC module at 800 V and 400 A before the first inverter runs. How does a double-pulse test work, how do you choose the load inductor and the first-pulse length, and how big must the capacitor bank be?

* **Source & Skill Tag:** [1] §3.5.4 Power switching cautions (C. MOSFET drain capacitances, E. Body diode); §9.8 A real-world switcher example | Lab Debugging & Bring-Up
* **1. Direct Answer:**
A **double-pulse test (DPT)** measures one switching transition at a chosen voltage and current without heating the device. The set-up is one half-bridge leg: a pre-charged capacitor bank (disconnected from the supply during the shot), the high-side switch held OFF so that its body diode (or an external diode) freewheels, a **load inductor across the high-side switch**, and the low-side switch as the device under test (DUT). **Pulse 1** turns the DUT on for `t₁ = L·I/V`, and the inductor current ramps linearly up to the test current: 50 µH × 400 A / 800 V = **25 µs**. At the end of pulse 1 you measure the **turn-off**. The current then freewheels in the diode for a few µs, almost unchanged (395 → 396 A in the simulation). **Pulse 2** turns the DUT on into that current, so you measure the **turn-on** with the diode's reverse recovery at the same current. The whole test takes about 35 µs, so the junction stays at the temperature of the hot plate, and you can repeat it at 25 °C and 150 °C. Size the bank so that the energy taken by the inductor barely moves its voltage: `ΔV ≈ ½·L·I²/(C·V)` = 10 V for pulse 1 with 500 µF (12.4 V after both pulses).

* **2. Step-by-Step Calculation:**
1. First pulse: `t₁ = L·I/V = 50 µH × 400 A / 800 V = 25 µs`.
2. Current change while freewheeling for 5 µs: `ΔI = V_F·t/L = 3 V × 5 µs / 50 µH = 0.3 A`. That is why the turn-on happens at the same current as the turn-off.
3. Pulse 2 of 3 µs adds `800 V × 3 µs / 50 µH = 48 A` → 444 A at the second turn-off (simulated 440 A).
4. Energy into the inductor: `½ × 50 µH × 400² = 4 J`. The bank holds `½ × 500 µF × 800² = 160 J`, so it drops `4/(500 µF × 800) = 10 V` (1.25 %).
5. Choosing L: large enough that the current ripple during the edge is negligible and t₁ is well above the edge times, but small enough that t₁ is short (low self-heating). An air-core coil of 20–100 µH with low parallel capacitance (< 50 pF) is typical.

* **3. Tricky Points Top Companies Ask:**
- **The load inductor's own capacitance:** its winding capacitance appears across the high-side switch and adds a current spike at turn-on (`C·dv/dt`). Use a single-layer air-core inductor and measure it with an LCR meter.
- **Measure the DUT where it will live:** a DPT on the real busbar and DC-link gives the real overshoot and losses. The module datasheet values come from the maker's own (often lower-inductance) board.
- **Both positions:** test the high-side switch too (DUT on top, inductor across the low side). The gate-driver reference moves with the switch node, so dv/dt immunity and isolation are tested at the same time.
- **Temperature and current sweep:** a characterisation sweep is 3–4 currents × 2–3 temperatures × 2–3 gate resistors. Automate the pulse generator and scope capture, and keep a discharge resistor and an interlock on the bank.
- **Safety:** an 800 V / 500 µF bank stores 160 J. Use interlocked enclosures, a bleeder, voltage indication and a grounding hook, never only the software that disables the gate.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Pulse 1 sets the current, the edges are the data.**" `t₁ = L·I/V`; measure turn-off at the end of pulse 1 and turn-on at the start of pulse 2.

* **5. Circuit Diagram:** ![KiCad schematic for Question 61](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_61.svg)
KiCad source: `schematics/kicad/q16_61.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: gate pulses, load-inductor and switch current, and drain voltage over a complete double-pulse test](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_61.png)

**Key points (from the simulation):**

- The load current ramps at 16 A/µs to **395 A** in 25 µs and stays at **396 A** while it freewheels for 5 µs.
- The switch current is zero while the DUT is off; the turn-on of pulse 2 picks up the full inductor current at once.
- The bank drops from 800 V to **787.6 V** over both pulses: about 1.5 % for a 500 µF bank.

## Question 62: On the double-pulse test, how do you read the commutation-loop inductance from the waveforms, and how do 10 nH and 30 nH change the turn-off overshoot, E_on and E_off?

* **Source & Skill Tag:** [1] §3.5.2 Power MOSFET switching parameters; §3.5.4 Power switching cautions (C. MOSFET drain capacitances) | Power Electronics & BMS
* **1. Direct Answer:**
While the current rises at turn-on, the diode is still conducting, so the full DC-link voltage minus the drop across the loop inductance appears across the DUT. **V_DS sags by `L_loop·di/dt`**, so `L_loop = ΔV_DS / (di/dt)` read at the same instant. In the simulation the dip is 173 V at 17.7 A/ns (**9.8 nH**, true 10 nH) and 340 V at 11.9 A/ns (**28.7 nH**, true 30 nH). This is the standard way to measure the real loop inductance of a busbar and module on the bench. At turn-off the same inductance produces the **overshoot** `ΔV = L·di/dt`: 168 V (10 nH) vs **431 V** (30 nH), so the peak reaches 1231 V and exceeds a 1200 V rating. The energies move in opposite directions. The 30 nH loop **lowers E_on** (10.3 → 8.3 mJ), because the voltage sag means less voltage across the DUT while the current rises. It **raises E_off** (12.1 → 14.5 mJ), because the overshoot adds voltage while the current falls. A low-inductance layout costs a little E_on, but it is the only way to switch fast without exceeding the voltage rating.

* **2. Step-by-Step Calculation:**
1. 10 nH: `L = 173 V / 17.7 A/ns = 9.8 nH`.
2. 30 nH: `L = 340 V / 11.9 A/ns = 28.7 nH`. The large dip also slows the di/dt, so the loop inductance sets its own di/dt limit.
3. Turn-off overshoot: `10 nH × 17.8 A/ns = 178 V` (simulated 168 V); `30 nH × 14.6 A/ns = 438 V` (simulated 431 V).
4. Allowed loop inductance for 1200 V devices with a 1000 V working limit at 800 V: `L < 200 V / 17.8 A/ns ≈ 11 nH`.
5. Energy: `E = ∫ v_DS·i_D dt` over each edge, with deskewed probes (Q16.4). E_total for 10 nH = 22.4 mJ; for 30 nH = 22.8 mJ: nearly the same total, but the 30 nH layout is not safe.

* **3. Tricky Points Top Companies Ask:**
- **Where you probe sets what you measure:** the dip seen at the module power terminals includes the busbar inductance but not the module's internal inductance. Measure at the Kelvin source and drain sense pins to include it, or use the datasheet value for the internal part.
- **Ring frequency cross-check:** `f = 1/(2π√(L·C_oss))` after turn-off gives a second estimate of L if C_oss at that voltage is known.
- **di/dt from the probe:** the dip method needs a current probe with enough bandwidth (Q16.65). A 20 MHz Rogowski coil underestimates di/dt and therefore overestimates L.
- **Gate resistor sweep:** E_on/E_off vs R_g is the main DPT deliverable, used for the loss model (Q16.5) and to pick R_g for the overshoot limit.
- **Reverse recovery:** a SiC Schottky or SiC body diode has a small recovery charge, but with an Si diode the recovery current adds to the turn-on current and dominates E_on. The DPT measures it at the real di/dt.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**The dip tells you L; the overshoot makes you pay for it.**" `L = ΔV/(di/dt)` at turn-on; `ΔV = L·di/dt` at turn-off.

* **5. Circuit Diagram:** ![KiCad schematic for Question 62](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_62.svg)
KiCad source: `schematics/kicad/q16_62.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: turn-off drain voltage, turn-on current and turn-on drain-voltage sag for 10 nH and 30 nH commutation loops](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_62.png)

**Key points (from the simulation):**

- Turn-off peak: **968 V** (10 nH) vs **1231 V** (30 nH); E_off 12.1 vs 14.5 mJ.
- Turn-on: di/dt 17.7 vs 11.9 A/ns; E_on 10.3 vs 8.3 mJ.
- The V_DS sag during the current rise gives **L = 9.8 nH and 28.7 nH**, within about 5 % of the model values.

## Question 63: You probe the switch node of a SiC leg (800 V in 5 ns) with a 100:1 HV passive probe and its 15 cm ground clip, and you see 200 V of ringing at 145 MHz. Is it real? What changes with a 3 cm lead or a tip-and-barrel spring?

* **Source & Skill Tag:** [1] Appendix O.1.5 Probes; O.1.6 Grounds; §1.7.4 Reactance of capacitors and inductors | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Most of it is **not real**. The ground clip is an inductor (about 1 nH/mm, so 150 nH for 15 cm) in series with the probe's input capacitance (8 pF). Together they form a series resonant circuit at `f = 1/(2π√(L·C)) = 145 MHz`, which a 5 ns edge excites strongly. The simulated scope shows a peak of **1016 V (+216 V)** and a dip to 620 V on a switch node that has **no ringing at all**. A 3 cm ground lead (30 nH) moves the resonance to 325 MHz and the error drops to **66 V**. A tip-and-barrel spring (3 nH, 1 GHz) is above the edge's spectrum and the reading becomes clean. Always measure fast edges with the shortest ground connection: a spring tip, a PCB probe socket (MMCX/test pin) next to the device, or a differential probe with short leads. If you must check, move the ground lead. Real ringing stays the same, but probe ringing changes with the lead.

* **2. Step-by-Step Calculation:**
1. 150 nH, 8 pF: `f = 1/(2π√(150 nH × 8 pF)) = 145 MHz`; `Z₀ = √(L/C) = 137 Ω`. With 15 Ω of tip and cable loss, `Q ≈ 9`: a ring of about 9 cycles (simulated).
2. 30 nH: 325 MHz, Z₀ = 61 Ω, Q ≈ 4 → +66 V.
3. 3 nH: 1 GHz, Z₀ = 19 Ω, Q ≈ 1.3 → critically damped, no visible error.
4. Edge spectrum: the 5 ns edge has its corner at `1/(π t_r) = 64 MHz`. Above that the excitation falls 20 dB/decade, which is why moving the resonance to 1 GHz removes it.
5. Probe bandwidth needed: `BW ≈ 0.35/t_r = 70 MHz` for 5 ns; use ≥ 3–5× this (≥ 300 MHz) for a faithful edge.

* **3. Tricky Points Top Companies Ask:**
- **Ground clip as a loop antenna:** the clip loop also picks up the magnetic field of the commutation loop (`V = dΦ/dt`). Touch the probe tip to its own ground near the DUT: whatever still shows is pickup, not signal.
- **Passive probes at the high side:** a passive probe's ground is the scope's earth. Clipping it to a floating switch node shorts that node to earth through the scope. Never float the scope (remove protective earth) to do this: use a differential or isolated probe (Q16.64).
- **Derating:** HV passive probes are rated in voltage vs frequency. A 1 kV probe may only take 300 V at 10 MHz because of tip heating, so check the derating curve for a 20 kHz × 800 V square wave with fast edges.
- **Scope bandwidth limit:** the 20 MHz bandwidth filter hides the false ringing but also slows the real edge. Use it to see the plateau, never to measure dv/dt or overshoot.
- **Compensation:** an uncompensated passive probe shows an overshoot or rounding on every edge. Compensate on the scope's calibrator before every session.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**1 nH per millimetre of ground lead.**" Ring frequency = 1/(2π√(L_ground·C_probe)): shorten the ground until the ring is well above the edge's 1/(π t_r).

* **5. Circuit Diagram:** ![KiCad schematic for Question 63](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_63.svg)
KiCad source: `schematics/kicad/q16_63.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: switch-node edge as measured with a 15 cm ground clip, a 3 cm lead and a spring tip, and the probe error](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_63.png)

**Key points (from the simulation):**

- True edge: 800 V in 5 ns, no ringing.
- 15 cm clip: **+216 V** peak, dip to 620 V, ringing at 145 MHz for about 60 ns.
- 3 cm lead: +66 V at 325 MHz. Spring tip: no visible error.

## Question 64: You need the high-side v_GS of a SiC leg while its source swings 0–800 V at 50 V/ns. A standard HV differential probe shows the gate dropping to almost 0 V after turn-on. Is the gate driver weak, or is the probe lying?

* **Source & Skill Tag:** [1] Appendix O.1.6 Grounds; O.2.2 Some cautions (D. The scope is lying to you) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The **probe is lying**. Both tips of the differential probe ride on the 800 V switch node, so the probe must reject 800 V of **common-mode** voltage while it measures 22 V of differential signal. Its rejection (CMRR) depends on how well its two attenuator arms match. At DC they match well (resistors), but at high frequency the match depends on tiny capacitances. In the simulation each arm is a compensated ÷50 divider (4.9 MΩ ∥ 1 pF over 100 kΩ ∥ 49 pF). A **2 % mismatch** of one 1 pF capacitor (CMRR ≈ 34 dB) makes the 50 V/ns edge show up as a false step of **about −17 V**, worst case **−32 V**. That error decays only with the 4.9 µs RC time constant, so the gate appears to sit near 1 V instead of 18 V. With 0.5 % mismatch (46 dB) the error is about 5 V (worst 11 V). The cure is an **optically isolated probe** (CMRR > 100 dB at 100 MHz, isolated tip), placed at the gate–Kelvin-source pins with short leads. A cheaper alternative is to measure the gate driver's isolated-side signal relative to its own local reference.

* **2. Step-by-Step Calculation:**
1. Common-mode feed-through at HF: `V_err = V_CM × δ × C_a/(C_a + C_b) × 50` = 800 V × 0.02 × 0.02 × 50 = **16 V** (simulated ~17 V after the edge).
2. CMRR: `20·log(800/16) = 34 dB`. With δ = 0.5 %: 4 V → 46 dB.
3. A gate signal of 22 V swing needs an error below ~0.5 V → CMRR > `20·log(800/0.5) = 64 dB` **at the edge frequency** (`1/(π × 16 ns) = 20 MHz`).
4. Typical HV differential probes: 60–80 dB at 60 Hz but only 30–40 dB at 20–50 MHz. Optically isolated probes: 120+ dB at 100 MHz.
5. Decay of the error: τ = 4.9 MΩ × 1 pF = 4.9 µs, so it persists for several µs, the length of a typical gate pulse.

* **3. Tricky Points Top Companies Ask:**
- **Test the CMRR on the bench:** connect both probe tips together to the switch node. The trace you see is pure common-mode error. Do this before trusting any high-side measurement.
- **Cable routing:** the probe's leads and the scope cable carry CM current. Ferrite cores on the probe cable and keeping it away from the switch node reduce the error.
- **Kelvin source:** measure v_GS between gate and the **Kelvin source** pin, not the power source. Otherwise the probe adds `L_s·di/dt` of the power source lead to the reading.
- **Scope channel-to-channel skew:** measuring v_G and v_S separately with two single-ended probes and subtracting them is hopeless at 800 V. The subtraction amplifies any gain error 800/22 ≈ 36 times.
- **Desat and Miller clamp debug (Q16.8, Q16.9):** false gate dips on the low side also come from probe CMRR. Confirm with an isolated probe before redesigning the driver.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Short both tips to the switch node first.**" Whatever you see then is the probe, not the gate: you need > 60 dB CMRR at the edge frequency.

* **5. Circuit Diagram:** ![KiCad schematic for Question 64](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_64.svg)
KiCad source: `schematics/kicad/q16_64.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: true high-side gate voltage and the readings of differential probes with 2 % and 0.5 % arm mismatch and of a matched (isolated) probe, with the common-mode source voltage](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_64.png)

**Key points (from the simulation):**

- The true v_GS goes −4 → 9 V (Miller plateau during the 800 V edge) → 18 V.
- 2 % mismatch: the reading falls by **about 17 V** at the rising edge and stays wrong for µs; worst case −32 V.
- 0.5 % mismatch: about 5 V error. Matched arms (isolated probe): follows the true v_GS within 2.6 V.

## Question 65: For the double-pulse test you can use a Rogowski coil (20 MHz, integrator corner 1 kHz) or a DC clamp-on current probe (50 MHz). What does each do to the 25 µs current ramp and to the turn-on edge?

* **Source & Skill Tag:** [1] Appendix O.2.2 Some cautions (D. The scope is lying to you); §9.8.3 Switchers: looking more closely | Lab Debugging & Bring-Up
* **1. Direct Answer:**
A **Rogowski coil** is an air-core coil around the conductor. Its output is `M·di/dt`, which an integrator turns back into current. It is thin, flexible, cannot saturate and is isolated, which is why it fits around a module terminal. But it **cannot see DC**: its integrator has a low-frequency corner `f_L`, so a long current pulse **droops**. In the simulation it reads **7.4 % low** at the end of the 25 µs ramp (theory π·f_L·t = 7.9 % for a ramp, 2π·f_L·t for a flat top). After turn-off it shows a **−29 A offset**, so the next turn-on starts from the wrong baseline. Its 20 MHz bandwidth also slows the turn-on edge: the 444 A peak reads **375 A** and the edge arrives **10 ns late**. A **DC clamp-on probe** (Hall sensor plus current transformer) holds the plateau exactly and reads 430 A with a 3 ns delay, but it is bulky, has a current limit and needs a loop of wire to clamp onto (extra inductance). In practice: use a coaxial shunt or a wide-band Rogowski for the edges, deskew it against the voltage probe (Q16.4), and keep pulses short compared with 1/(2π·f_L).

* **2. Step-by-Step Calculation:**
1. Integrator time constant: `τ = 1/(2π × 1 kHz) = 159 µs`.
2. Ramp droop: high-pass response to `i = k·t` is `k·τ(1 − e^{−t/τ}) ≈ k·t·(1 − t/(2τ))` → `t/(2τ) = 25/318 = 7.9 %` (simulated 7.4 %).
3. Flat-top droop: `t/τ = 2π·f_L·t`. A good wide-band Rogowski with f_L = 2 Hz droops 0.03 % over 25 µs.
4. Bandwidth delay: a single pole at 20 MHz delays by `τ = 1/(2π × 20 MHz) = 8 ns` (simulated 10 ns at 200 A); at 50 MHz, 3 ns.
5. Energy error from 10 ns delay: about 2.8 %/ns × 10 ns (Q16.4) → about 30 % on E_on if not deskewed.

* **3. Tricky Points Top Companies Ask:**
- **Rogowski position and CM pickup:** an unshielded coil near the switch node picks up dv/dt capacitively. Keep the coil gap away from the switch node and twist its lead.
- **Coaxial shunts:** for E_on/E_off at 400 A, a coaxial shunt (several hundred MHz) is the reference. But it sits in the source path, adds a few nH and floats at the source potential (isolated scope channel or low side only).
- **Clamp probe saturation:** DC clamp probes have a peak current and a current × time limit. A 400 A, 25 µs pulse may saturate a 150 A probe even if the rms is low.
- **Deskew procedure:** use a deskew fixture or a fast resistive load. Align voltage and current edges to < 1 ns before every measurement set.
- **Validation checklist for the first ECU:** DPT at temperature, short-circuit test, insulation and partial-discharge test, gate-driver dv/dt immunity, protection response (Q16.20), then a slow ramp-up in motoring and regeneration on the dynamometer.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Rogowski: great at di/dt, blind at DC.**" Droop = 2π·f_L·t for a flat pulse; delay ≈ 1/(2π·BW): check both before trusting E_on.

* **5. Circuit Diagram:** ![KiCad schematic for Question 65](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q16_65.svg)
KiCad source: `schematics/kicad/q16_65.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: double-pulse switch current measured with a Rogowski coil and a DC clamp-on probe, full test and the turn-on edge](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q16_65.png)

**Key points (from the simulation):**

- End of the 25 µs ramp: true 394.5 A, Rogowski **365 A (−7.4 %)**, clamp probe 394.5 A.
- While the DUT is off, the Rogowski coil reads **−29 A** instead of 0.
- Turn-on peak: true 444 A, Rogowski **375 A**, clamp 430 A; the Rogowski edge is 10 ns late.

## Topic reference — T16.13: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §1.7.4 | Reactance of capacitors and inductors | 45–46 | Q16.63 |
| §3.5.2 | Power MOSFET switching parameters | 192 | Q16.62 |
| §3.5.4 | Power switching cautions (C. MOSFET drain capacitances, E. Body diode) | 196–200 | Q16.61, Q16.62 |
| §9.8 | A real-world switcher example | 666–671 | Q16.61 |
| §9.8.3 | Switchers: looking more closely | 668–671 | Q16.65 |
| App. O.1.5 | Probes | 1160–1161 | Q16.63 |
| App. O.1.6 | Grounds | 1161 | Q16.63, Q16.64 |
| App. O.2.2 | Some cautions (D. The scope is lying to you) | 1164–1165 | Q16.64, Q16.65 |
| §3.5.7 | IGBTs and other power semiconductors | 207–209 | background |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.
