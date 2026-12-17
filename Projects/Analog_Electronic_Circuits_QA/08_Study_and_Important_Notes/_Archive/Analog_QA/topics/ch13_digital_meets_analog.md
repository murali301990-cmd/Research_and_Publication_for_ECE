# Digital Meets Analog — Q&A

## T13.1 Converter Basics: Parameters, Codes and Errors

## Question 1: An MCU has a 12-bit ADC with a 3.3 V reference. What is 1 LSB, what error does quantization add, and what signal-to-noise ratio can you expect at best?

* **Source & Skill Tag:** [1] §13.1.1 The basic performance parameters; §13.1.3 Converter errors | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
An N-bit converter splits its reference range into 2^N steps, so **1 LSB = V_ref/2^N = 3.3 V/4096 = 805.7 µV**. An ideal ADC rounds every sample to the nearest step, so the quantization error is spread evenly between **−½ and +½ LSB**, with an rms value of **LSB/√12 ≈ 233 µV**. That sets the best signal-to-noise ratio for a full-scale sine at **6.02N + 1.76 = 74.0 dB**. In the simulation a 10-LSB ramp produces a clean staircase, and a full-scale sine gives a quantization error that stays exactly within ±0.50 LSB with an rms of **0.301 LSB**. The total error against the true input is a bit larger (0.35 LSB rms, 72.3 dB): the sample-and-hold doesn't capture the sine at exactly the instant you assume. Remember that resolution isn't accuracy. Offset, gain error, reference drift and noise usually cost more than the LSB.

* **2. Step-by-Step Calculation:**
1. LSB: `3.3 V / 2^12 = 3.3 / 4096 = 805.7 µV`.
2. Quantization error is uniform over ±½ LSB: `rms = LSB/√12 = 805.7 µV / 3.464 = 232.6 µV` (0.289 LSB). Simulated: 242 µV (0.301 LSB) from 200 samples.
3. Full-scale sine: amplitude 1.65 V, rms `1.65/√2 = 1.167 V`.
4. `SQNR = 20 log(1.167 V / 232.6 µV) = 74.0 dB = 6.02 × 12 + 1.76 dB`.
5. Each extra bit buys 6 dB; an "effective number of bits" spec is `ENOB = (SINAD − 1.76)/6.02`. With the simulated 72.3 dB: ENOB ≈ 11.7 bits.
6. Check: the ramp from 1.000 V to 1.0081 V produced codes 1241 to 1251, exactly 10 codes, as expected for 10 LSB.

* **3. Tricky Points Top Companies Ask:**
- **Resolution ≠ accuracy:** a 12-bit ADC with a 1 % reference is only accurate to about 7 bits in absolute terms. Look at offset, gain error, INL and reference tolerance, not just N.
- **Where does code 4095 sit?** Some converters define full scale as V_ref and some as V_ref − 1 LSB. Some put the first transition at ½ LSB (rounding) and others at 1 LSB (truncation). Read the transfer-function figure in the datasheet before you write `V = code × V_ref/4096`.
- **Quantization noise is only "white" for busy signals:** for a DC or very slow input the error is a fixed offset, not noise. Averaging only helps if there's real noise (or added dither) of at least about 1 LSB.
- **Sampling-time error shows up as noise:** a timing error δt on a slewing input gives an error of `slope × δt`. That's why the total error in the plot (0.35 LSB rms) is larger than pure quantization (0.30 LSB). Clock jitter limits fast ADCs the same way.
- **Datasheet "SNR" includes the ADC's own thermal noise**, so a real 12-bit MCU ADC often gives 65–70 dB (ENOB 10.5–11), not 74 dB.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**LSB = V_ref/2^N; error ±½ LSB, rms LSB/√12; SNR = 6 dB per bit + 1.76 dB.**" Then subtract what the reference and the board take away.

* **5. Circuit Diagram:** ![KiCad schematic for Question 1](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_1.svg)
KiCad source: `schematics/kicad/q13_1.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: a 10-LSB ramp and its ADC code staircase; quantization error of a full-scale sine](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_1.png)

**Key points (from the simulation):**

- Ramp of 10 LSB (8.06 mV): the codes step from 1241 to 1251, each step **805.7 µV**.
- Full-scale 1.17 kHz sine at 100 kS/s: quantization error between **−0.50 and +0.50 LSB**, rms **242 µV = 0.301 LSB** (ideal 0.289 LSB).
- Error against the true input (including sample timing): 0.35 LSB rms, **SQNR 72.3 dB** against the ideal 74.0 dB.

## Question 2: An 8-bit binary-weighted DAC (1 k, 2 k … 128 k into an op-amp virtual ground) is built with a 1 % resistor in the MSB position. A control loop using it starts hunting at mid-scale. Why?

* **Source & Skill Tag:** [1] §13.4 Converter linearity – a closer look (INL vs DNL, Figs. 13.21–13.22); §13.1.3 Converter errors | Lab Debugging & Bring-Up
* **1. Direct Answer:**
In a binary-weighted DAC the MSB alone has to equal the sum of all the lower bits plus 1 LSB. With 8 bits the MSB is worth 128 LSB, so a **1 % error in the MSB resistor is 1.28 LSB**. The MSB resistor is 1 % high, so the MSB current is 1 % low. At the 127 → 128 transition, where every lower bit turns off and the MSB turns on, the output **falls by 2.7 mV instead of rising by 10 mV**. That is a **DNL of −1.27 LSB**: the DAC is **non-monotonic**. Its INL is only ±0.63 LSB, so a "set a voltage" user would barely notice. But a control loop near mid-scale sees the wrong sign of gain between two codes, so it dithers between them or hunts. Fix: use a DAC whose architecture guarantees monotonicity (resistor string, segmented R-2R or current-steering, or delta-sigma), or one specified with DNL < 1 LSB.

* **2. Step-by-Step Calculation:**
1. Ideal: `V_OUT = 2.56 V × 500 Ω × Σ D_k/R_k`. LSB (128 k) = `2.56 × 500/128 k = 10 mV`, MSB (1 k) = 1.28 V.
2. MSB with 1.01 k: `2.56 × 500/1010 = 1.2673 V` instead of 1.2800 V.
3. Code 127 = all lower bits = 1.2700 V. Code 128 = MSB only = 1.2673 V. Step = **−2.67 mV** (simulated −2.67 mV).
4. Endpoint LSB = (V(255) − V(0))/255 = **9.950 mV**. DNL at 127→128 = `−2.67/9.95 − 1 = −1.27 LSB`.
5. INL (from the endpoint line) is +0.63 LSB just below mid-scale and −0.63 LSB just above it (simulated ±0.634 LSB).
6. Rule: monotonicity needs every major-carry weight within ±1 LSB, i.e. MSB matching better than `1/2^(N−1)`: 0.8 % for 8 bits, 0.003 % for 16 bits.

* **3. Tricky Points Top Companies Ask:**
- **INL vs DNL matter in different jobs:** to set an absolute voltage, INL and gain error dominate. Inside a control loop the loop removes INL, but a large DNL creates dead zones or gain reversals that are very hard to debug.
- **Major-carry transitions** (0111…1 → 1000…0) are where binary-weighted and plain R-2R DACs fail, and where glitches are largest. Test them explicitly, not just a few codes.
- **Missing codes is the ADC version:** an ADC with DNL < −1 LSB has codes that never appear. Run a slow ramp (or a histogram of a sine) and count hits per code.
- **Endpoint vs best-fit INL:** datasheets may quote INL from a best-fit line, which looks about 2× better than the endpoint figure. Know which one you're comparing.
- **Switch resistance adds to the resistor:** in a real binary-weighted DAC the switch on-resistance (tens of Ω) must be scaled with each bit. This is one reason R-2R and current steering replaced the binary-weighted DAC.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Monotonic means DNL > −1 LSB. The MSB must match to 1 part in 2^(N−1).**" For loops, check DNL; for absolute accuracy, check INL.

* **5. Circuit Diagram:** ![KiCad schematic for Question 2](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_2.svg)
KiCad source: `schematics/kicad/q13_2.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 8-bit binary-weighted DAC output around mid-scale, with DNL and INL against code](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_2.png)

**Key points (from the simulation):**

- Code 127 → **1.2700 V**, code 128 → **1.2673 V**: the output drops 2.7 mV where it should rise 10 mV.
- **DNL = −1.27 LSB** at the major carry, so the DAC is non-monotonic. Everywhere else DNL ≈ 0.
- **INL = ±0.63 LSB** (endpoint line), small enough that a voltage-setting user wouldn't notice.

## Question 3: A Li-ion product measures its battery through a 100 k/100 k divider into a 12-bit ADC that uses VDD (from a 3.3 V LDO) as its reference. Near the end of discharge the product suddenly browns out without the low-battery warning. Why?

* **Source & Skill Tag:** [1] §13.1.1 The basic performance parameters (reference: internal or external); §13.1.4 Stand-alone versus integrated | Power Electronics & BMS
* **1. Direct Answer:**
An ADC measures the **ratio** V_in/V_ref, not volts. While the LDO is in regulation (V_bat > about 3.5 V) the reference is a steady 3.3 V and the reading is correct. Below that the **LDO drops out**: VDD ≈ V_bat − 0.2 V, so the reference falls along with the battery. The ratio (V_bat/2)/(V_bat − 0.2) then *rises* slightly. The firmware, still assuming 3.3 V, reads **3.51 V at 3.5 V and 3.54 V at 3.0 V**: the battery seems to stop discharging. With a fixed **2.5 V reference** (or by measuring an internal bandgap channel to find VDD) the reading follows the battery to **3.03 V**. Fix: never measure a supply against a reference derived from that supply. Use an independent reference, or measure the internal bandgap and calculate VDD.

* **2. Step-by-Step Calculation:**
1. Divider: `V_ADC = V_bat/2`, from 2.1 V (4.2 V) down to 1.5 V (3.0 V).
2. In regulation: `code = 4096 × (V_bat/2)/3.3`, reading = `2 × code × 3.3/4096 = V_bat`. Simulated: 4.005 V at 4.0 V.
3. In dropout (V_bat < 3.5 V): `code = 4096 × (V_bat/2)/(V_bat − 0.2)`. At 3.0 V: `4096 × 1.5/2.8 = 2194`.
4. Firmware reading = `2 × 2194 × 3.3/4096 = 3.54 V` (simulated **3.541 V**), although the battery is at 3.0 V.
5. With a 2.5 V reference: `code = 4096 × 1.5/2.5 = 2457`, reading = `2 × 2457 × 2.5/4096 = 3.0 V` (simulated 3.026 V, the small error is truncation).
6. Bandgap method: read the internal 1.2 V channel, `VDD = 1.2 V × 4096/code_bg`, then correct the battery reading by `VDD/3.3`.

* **3. Tricky Points Top Companies Ask:**
- **Ratiometric is good for sensors, bad for supplies:** a potentiometer or bridge powered from VDD *should* use VDD as reference, because reference errors cancel. A battery or a rail must not.
- **The divider loads the battery:** 100 k + 100 k draws 21 µA all the time, which is significant for a coin cell. Switch the divider with a MOSFET or use 1 M + 1 M with a capacitor at the ADC pin.
- **High source impedance and the S/H capacitor:** a 50 k source (the divider's Thevenin resistance) can't recharge the sample capacitor in a short acquisition time. The 100 nF at the pin acts as a charge reservoir (see T13.6).
- **Measure under load:** a Li-ion cell's voltage sags by I × R_internal during radio transmissions or motor starts. Decide whether to read the loaded or the resting voltage.
- **Brown-out detector as a last guard:** set the MCU's BOD above the minimum voltage for flash writes, so a failing battery can't corrupt memory.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**An ADC measures V_in/V_ref. Never measure a supply against itself.**" Use a separate reference or the internal bandgap.

* **5. Circuit Diagram:** ![KiCad schematic for Question 3](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_3.svg)
KiCad source: `schematics/kicad/q13_3.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: firmware battery reading against true battery voltage, with VDD as reference and with a 2.5 V reference](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_3.png)

**Key points (from the simulation):**

- Above 3.5 V both references read correctly (**4.005 V** at 4.0 V).
- Below 3.5 V the LDO drops out and the VDD-referenced reading stays near 3.5 V: **3.526 V at 3.2 V, 3.541 V at 3.0 V**.
- With a fixed 2.5 V reference the reading follows the battery: **3.026 V at 3.0 V**.

## Question 4: A 1.000 V sensor read by a 12-bit ADC (3.3 V reference) shows about 2 LSB of offset and up to 10 LSB of jitter, but only while the processor is busy. What's happening on the board?

* **Source & Skill Tag:** [1] §13.1.3 Converter errors (offset error); §13.1.4 Stand-alone versus integrated (on-chip converter performance) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The sensor's ground goes back to the ADC through a trace (here 20 mΩ and 5 nH) that **also carries the digital return current**: 150 mA bursts with 3 ns edges. The ADC measures its input against *its own* ground, so it sees the sensor voltage *plus* the voltage across that shared trace. The IR part is 150 mA × 50 % × 20 mΩ ≈ 1.5 mV, a **steady 2.3 LSB offset**. The L·di/dt part is a **±0.43 V spike** on every edge. The 100 Ω/1 nF filter shrinks the spikes but doesn't remove them, so the samples jump by **10 LSB peak-to-peak** depending on where they land relative to the digital edges. The same sensor with its ground returned on **its own trace** to the ADC ground reads perfectly (0 LSB error). The error disappears as soon as the digital burst stops. Fix: separate return paths (star or Kelvin connection at the ADC ground), a solid ground plane with digital currents kept away from the analog section, or differential sensing.

* **2. Step-by-Step Calculation:**
1. LSB = 3.3 V/4096 = 805.7 µV.
2. DC part: mean digital current = 150 mA × 50 % duty = 75 mA. `ΔV = 75 mA × 20 mΩ = 1.5 mV` (simulated mean 1.50 mV) = **1.9 LSB**. With the filter's averaging of the spikes, the simulated mean error is 2.3 LSB.
3. Inductive part: `V = L di/dt = 5 nH × 150 mA/3 ns = 0.25 V`. Ringing with the node capacitance pushes the simulated peak to **426 mV**.
4. The 100 Ω + 1 nF filter (τ = 100 ns) partly averages the 3 ns spikes, but the 137 ns digital period isn't much longer than τ. The residue at the sampling instant changes from sample to sample: **10 LSB p-p**.
5. Separate ground trace: no digital current flows in it, so ΔV = 0 → **0 LSB** error (simulated).

* **3. Tricky Points Top Companies Ask:**
- **"Split the ground plane" is usually the wrong fix:** a slot forces return currents around it and makes things worse. Keep one solid plane and *place* the parts so that digital return currents don't flow under the analog inputs.
- **The error correlates with activity:** if the reading changes when you toggle an LED, run SPI or turn on the radio, think about a shared impedance (ground or reference), not the sensor.
- **Sample when it's quiet:** many MCUs can trigger the ADC from a timer while the CPU sleeps ("ADC noise-reduction mode"). This removes much of the on-chip digital noise.
- **Differential or pseudo-differential inputs** (IN− tied to the sensor ground at the sensor) reject the ground drop, up to the ADC's common-mode range.
- **Reference and AGND pins** need the same care: the reference decoupling capacitor must return directly to the ADC's ground pin.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Every milliohm shared with digital current is an offset; every nanohenry is noise.**" Give the sensor ground its own way home.

* **5. Circuit Diagram:** ![KiCad schematic for Question 4](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_4.svg)
KiCad source: `schematics/kicad/q13_4.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: voltage across the shared ground trace during the digital burst, and ADC error per sample with shared and separate returns](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_4.png)

**Key points (from the simulation):**

- Shared ground trace: **±426 mV** L·di/dt spikes on every edge, 1.50 mV average IR drop.
- ADC error while the processor is busy: mean **2.3 LSB**, **10 LSB peak-to-peak**. When the burst stops: 0 LSB.
- Same sensor, ground on its own trace: **0 LSB** error throughout.

## Question 5: A bipolar 12-bit ADC (±2.5 V range, 2s-complement output) measures a ±2 V sine. The plotted data look fine on the positive half-cycle, but every negative sample jumps to between +3 V and +4.9 V. What's the bug?

* **Source & Skill Tag:** [1] §13.1.2 Codes (offset binary and 2s complement) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The converter outputs a **12-bit 2s-complement** number: 0 V is 0x000, +1 LSB is 0x001, and −1 LSB is **0xFFF**. Firmware that stores it in an unsigned 16-bit variable, without **sign-extending bit 11**, turns every negative code into a large positive one. In the simulation the first negative sample, −0.151 V (code −123), arrives as 0xF85 = 3973 and is displayed as **+4.85 V**. The most negative sample (−2 V) shows as +3.0 V. The positive half-cycle is correct, which is why the bug hides. Fix: `value = raw − 4096 × (raw ≥ 2048)` (or shift left 4 into an int16 and shift right 4 arithmetically). If the ADC uses **offset binary** instead, 0 V is 0x800 and you subtract 2048. Check the datasheet's code table, because both are common.

* **2. Step-by-Step Calculation:**
1. LSB = 5 V/4096 = 1.221 mV (±2.5 V range).
2. Sample −0.1505 V: `code = round(−0.1505/1.221 mV) = −123`.
3. 12-bit 2s complement: `4096 − 123 = 3973 = 0xF85`.
4. Read as unsigned: `3973 × 1.221 mV = 4.85 V` (wrong).
5. Sign-extended: `3973 − 4096 = −123 → −0.150 V` (right).
6. Most negative sample: code −1634 → raw 0x99E = 2462 → shown as **3.005 V**. Sign-extended it gives −1.995 V.
7. Offset binary for comparison: `raw = code + 2048`, so 0 V → 0x800 and −2 V → 0x19E.

* **3. Tricky Points Top Companies Ask:**
- **Sign-extend before you scale or average:** averaging raw codes across the 0x000/0xFFF boundary gives nonsense (mid-scale values) that looks like noise.
- **Offset binary ↔ 2s complement differ only in the MSB:** invert bit N−1. This is a one-instruction fix, and a classic interview question.
- **Left-justified results:** many ADCs put the 12 bits in bits 15..4 of a 16-bit register. Reading it as int16 then gives correct signs automatically, but the value is scaled by 16.
- **Clipping codes:** at full scale the ADC saturates at 0x7FF/0x800. Firmware should flag these codes rather than trust them.
- **Debug with known inputs:** apply 0 V, ±1 LSB and ± full scale and print the raw hex. That finds format bugs in minutes.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**2s complement: −1 is all ones. Offset binary: zero is 1000…0.**" Flip the MSB to convert, and sign-extend before you do any arithmetic.

* **5. Circuit Diagram:** ![KiCad schematic for Question 5](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_5.svg)
KiCad source: `schematics/kicad/q13_5.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: ±2 V sine and the correctly sign-extended codes; the same codes read as unsigned](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_5.png)

**Key points (from the simulation):**

- Correctly sign-extended codes follow the ±2 V input (minimum **−1.995 V**).
- Read as unsigned, the first negative sample (−0.15 V, raw 0xF85) shows as **+4.85 V**.
- The negative half-cycle appears as a "U" between **3.0 V and 4.85 V**, while the positive half-cycle is correct.

## Topic reference — T13.1: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §13.1.1 | The basic performance parameters | 879–880 | Q13.1, Q13.3 |
| §13.1.2 | Codes | 880 | Q13.5 |
| §13.1.3 | Converter errors | 880 | Q13.1, Q13.2, Q13.4 |
| §13.1.4 | Stand-alone versus integrated | 880–881 | Q13.3, Q13.4 |
| §13.4 | Converter linearity – a closer look | 899–900 | Q13.2 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T13.2 DAC Architectures: Resistor String, R-2R, Current Steering and PWM

## Question 6: Explain how an R-2R ladder DAC works. Why does it need only two resistor values, and what is its output resistance?

* **Source & Skill Tag:** [1] §13.2.2 R–2R ladder DACs; §13.2.1 Resistor-string DACs | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
In a voltage-mode R-2R ladder each bit drives a 2R leg (to V_ref or ground) into a node of a chain of series R resistors, and the far end is terminated in 2R. Looking left from any node you always see **2R**, and the leg below is also 2R. So each node halves the contribution of the bits to its left, and the output is a binary-weighted sum, `V_OUT = V_ref × code/2^N`. With R = 10 k and V_ref = 3.2 V the simulated 4-bit ladder gives exactly **0.2000 V per code, 3.000 V at code 15**. Only two values (R and 2R = two R in series) are needed, so the resistors match well on a chip. The Thevenin resistance seen at the output is **R for every code**: loading it with 10 k halves the output exactly (**1.500 V** at code 15). Compare a **resistor string** (2^N equal resistors and a tap switch): it is monotonic by construction, but it needs 2^N resistors and its output resistance changes with code.

* **2. Step-by-Step Calculation:**
1. Termination node: 2R (termination) ∥ 2R (leg) = R. Add the series R → 2R seen from the next node. The pattern repeats to the output.
2. A bit at node k reaches the output attenuated by ½ per node: weight `V_ref/2^(N−k)`.
3. Code 15, 4 bits: `3.2 V × 15/16 = 3.000 V` (simulated 3.0000 V). Code 1: `0.200 V` (simulated 0.2000 V).
4. Output resistance: all sources shorted (ideal drivers) → the ladder collapses to `2R ∥ 2R = R = 10 kΩ`.
5. With R_L = 10 k: `V = 3.000 × 10k/(10k + 10k) = 1.500 V` (simulated). Back-calculated R_out = **10,000 Ω**.

* **3. Tricky Points Top Companies Ask:**
- **The switch resistance is in series with 2R:** the MSB switch must have far less resistance than the 2R matching tolerance (or be scaled). That is why on-chip ladders use R of 10 k or more.
- **Voltage mode vs current mode:** in current mode the reference drives the ladder's MSB end and SPDT switches steer the leg currents into a virtual ground. The reference sees a constant load (useful as a multiplying DAC, Q13.10), and the switches sit at ground potential.
- **Buffer the output:** R_out = 10 k with even a 100 k load gives a 9 % gain error. Use an op-amp follower (Q13.9).
- **R-2R is not inherently monotonic:** the MSB still has to match the rest to 1 LSB. High-resolution parts segment the top bits into a thermometer-coded string or equal current sources.
- **Resistor-string DACs** (e.g. most 12/16-bit "nanoDACs") are monotonic and low-glitch, but INL is set by resistor statistics, so it is often several LSB.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Every node looks back at 2R: each step halves, and the output resistance is always R.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 6](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_6.svg)
KiCad source: `schematics/kicad/q13_6.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 4-bit R-2R ladder output stepping through codes 0 to 15, unloaded and with a 10 kΩ load](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_6.png)

**Key points (from the simulation):**

- Unloaded: **0.200 V per code**, 1.600 V at code 8, **3.000 V** at code 15.
- Loaded with 10 kΩ (= R): every step is exactly half: **1.500 V** at code 15.
- Back-calculated output resistance: **10,000 Ω**, the same for every code.

## Question 7: You use a 10-bit PWM output (31.25 kHz, 3.3 V) plus an RC filter as a DAC to trim a regulator's output voltage. How do you choose the filter so the ripple stays below 1 LSB and the DAC still settles quickly?

* **Source & Skill Tag:** [1] §13.2.8 PWM as digital-to-analog converter | Power Electronics & BMS
* **1. Direct Answer:**
The average of a PWM wave is `duty × 3.3 V`, so a low-pass filter turns duty into voltage. The filter has to remove the 31.25 kHz component to below 1 LSB = **3.2 mV** while settling fast, and a single RC can't do both. With **10 k + 100 nF** (τ = 1 ms) the simulated ripple is **19.7 mV p-p** (6 LSB) and settling takes **7.7 ms**. With **10 k + 1 µF** the ripple drops to **2.1 mV** but the output is **still 51 mV low after 35 ms**. A **two-pole filter**, 2 × (10 k + 33 nF), gives **0.73 mV p-p** ripple *and* settles in **6.5 ms**, because the second pole adds −40 dB/decade at the PWM frequency for the same settling time. Since the trimmed regulator copies any ripple onto its output, use two or more poles (or an active filter), or a higher PWM frequency (fewer bits), or a real DAC.

* **2. Step-by-Step Calculation:**
1. Resolution: 32 MHz timer / 1024 counts = 31.25 kHz; LSB = 3.3 V/1024 = **3.22 mV**.
2. One-pole ripple (τ ≫ T): `ΔV ≈ V × D(1 − D) × T/τ = 3.3 × 0.75 × 0.25 × 32 µs/1 ms = 19.8 mV` (simulated 19.7 mV).
3. Settling to ½ LSB from a 1.65 V step: `t = τ ln(1.65 V/1.6 mV) ≈ 7τ = 7 ms` (simulated 7.7 ms).
4. For 1 LSB ripple with one pole you need τ ≈ 6 ms → about 45 ms settling, and 10 k + 1 µF (τ = 10 ms) needs ~70 ms.
5. Two poles at 1/(2π × 10 k × 33 nF) = 482 Hz each (interacting, so a little lower): attenuation at 31.25 kHz ≈ (31.25k/482)² ≈ 4200 → ripple below 1 mV (simulated 0.73 mV), settling 6.5 ms.

* **3. Tricky Points Top Companies Ask:**
- **Ripple is worst at 50 % duty** (D(1 − D) is maximum); check the trim codes you will actually use.
- **Supply noise goes straight through:** the PWM high level is the MCU's VDD, so VDD ripple and tolerance are DAC errors. Buffer the PWM with a logic gate powered from a clean reference for accuracy.
- **Output impedance and load:** the filter output is 10–20 kΩ; a regulator feedback node injecting current into it shifts the result. Compute the injection through a resistor into FB (see Q13.15).
- **Rise/fall asymmetry of the pin** (different R_on high and low) adds a duty-dependent offset of a few mV.
- **Frequency vs bits trade-off:** halving the counter length doubles the PWM frequency (4× less ripple with two poles) but costs one bit. Dithering the LSB (sigma-delta PWM) gives the bits back.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**One pole trades ripple for speed one-for-one; a second pole buys both.**" Ripple ≈ V·D(1−D)·T/τ for one pole.

* **5. Circuit Diagram:** ![KiCad schematic for Question 7](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_7.svg)
KiCad source: `schematics/kicad/q13_7.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: filtered PWM DAC output for a 25 % → 75 % duty step with three filters, and ripple zoom](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_7.png)

**Key points (from the simulation):**

- 10 k + 100 nF: **19.7 mV p-p** ripple (6 LSB), settles in **7.7 ms**.
- 10 k + 1 µF: **2.1 mV p-p**, but **51 mV short** of the final value after 35 ms.
- Two poles 2 × (10 k + 33 nF): **0.73 mV p-p** and settles in **6.5 ms**.

## Question 8: An FPGA drives a parallel 8-bit DAC. On a scope, the output spikes almost to zero every time the code crosses mid-scale (127 → 128). The data bus layout has one data line much longer than the others. Explain.

* **Source & Skill Tag:** [1] §13.2.3 Current-steering DACs (glitches); §13.2.11 Choosing a DAC (glitch energy) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
At the major carry 0111 1111 → 1000 0000 **every** bit changes. If the MSB arrives **8 ns later** than D6…D0 (a longer trace or a different buffer), the DAC briefly sees **0000 0000**, and its output dives towards 0 V before the MSB catches up. In the simulation the output falls from 1.27 V to **0.30 V** (the 5 pF output node limits the depth) and the **glitch impulse is 10.3 V·ns**. With all bits arriving together the transition is clean (0.06 V·ns, 1 LSB = 10 mV of movement). The fix is mostly digital timing: use a DAC with an **input register/latch** (double buffered, all bits update on one LDAC/clock edge), **length-match** the data lines, or for demanding work deglitch the output with a track-and-hold.

* **2. Step-by-Step Calculation:**
1. Code 127 = 1.270 V, code 128 = 1.280 V (V_ref = 2.56 V, 10 mV/LSB).
2. During the 8 ns skew the input code is 0 → target 0 V.
3. Output node time constant: R_out × C = 1 kΩ × 5 pF = 5 ns, so in 8 ns it falls `1.27 × (1 − e^(−8/5)) ≈ 1.0 V` → minimum ≈ 0.27 V (simulated 0.30 V).
4. Glitch area ≈ 1.27 V × (8 ns + 5 ns recovery) ≈ 10–13 V·ns (simulated **10.3 V·ns**).
5. 1 ns of skew per 15 cm of FR-4 trace: a 8 ns skew is an extreme example, but 1 ns already gives ~1 V·ns.

* **3. Tricky Points Top Companies Ask:**
- **Glitch impulse is a datasheet spec** (nV·s or pV·s) and is worst at the major carry. For waveform generation it shows up as spurs at the code-transition rate.
- **Even perfectly timed bits glitch** because switches turn on and off at different speeds and inject charge. Segmented (thermometer-coded) MSBs reduce it.
- **Clock feedthrough and data-bus coupling** also appear on the output: keep the digital bus away from the analog output and its reference.
- **Serial DACs avoid bus skew**, but still glitch at the update edge; use the LDAC pin to update several channels simultaneously.
- **A low-pass filter after the DAC** spreads the glitch but doesn't remove its area; only a track-and-hold (sample after settling) removes it.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**At the major carry all bits flip: skew = a visit to the wrong code.**" Latch the bits, match the traces.

* **5. Circuit Diagram:** ![KiCad schematic for Question 8](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_8.svg)
KiCad source: `schematics/kicad/q13_8.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: R-2R DAC output on 127 → 128 with the MSB 8 ns late, and with all bits aligned](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_8.png)

**Key points (from the simulation):**

- MSB 8 ns late: the output dives from 1.270 V to **0.30 V** and recovers in about 25 ns.
- Glitch impulse **10.3 V·ns**, against **0.06 V·ns** with aligned bits.
- Final value 1.280 V either way: the glitch is invisible on a DMM.

## Question 9: A 12-bit DAC drives a 10 nF cable load through an op-amp follower (1 MHz GBW). A step on the output rings badly and takes a long time to settle. Why, and what is the standard fix?

* **Source & Skill Tag:** [1] §13.2.5 Generating a voltage output | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The op-amp's own output resistance (here 50 Ω) and the 10 nF load form a pole at **318 kHz** *inside* the feedback loop. Together with the op-amp's dominant pole (the follower's loop crosses 0 dB at 1 MHz) that leaves very little phase margin, so the step response overshoots by **40 %** and rings for **6.6 µs** before it settles to 0.05 % (≈ 2 LSB). Adding a **47 Ω isolation resistor** in series with the output, *outside* the loop, adds a zero that cancels the phase lag: overshoot drops to **1.5 %** and settling to **3.2 µs**. Other options are an op-amp specified for capacitive loads, or feedback taken from the load side with an extra capacitor around the op-amp (dual-loop).

* **2. Step-by-Step Calculation:**
1. Load pole: `f_p = 1/(2π R_out C_L) = 1/(2π × 50 Ω × 10 nF) = 318 kHz`.
2. Follower loop gain crosses 0 dB at GBW = 1 MHz; the extra pole adds `atan(1 MHz/318 kHz) = 72°` of lag → phase margin ≈ 90° − 72° = **18°**.
3. PM ≈ 18° gives roughly 40–50 % overshoot (simulated **40 %**: 1.5 V step of 0.5 V peaks at 1.698 V).
4. With R_iso = 47 Ω the load forms a zero at `1/(2π × 47 × 10 nF) = 339 kHz` that cancels most of the lag → overshoot 1.5 %.
5. Cost: a DC error only if the load draws current (I_load × 47 Ω); for a high-impedance cable load it is zero.

* **3. Tricky Points Top Companies Ask:**
- **Probing shows the problem:** a 1 m coax cable is about 100 pF, a long cable to a test system 10 nF. Ringing that appears only "with the customer's cable" is this.
- **Many DACs have internal buffers** that tolerate only ~1 nF; read the "capacitive load drive" spec.
- **Settling time for a DAC** is specified to ±½ LSB: 40 % overshoot needs many time constants to decay to 0.012 %.
- **Feedback from after R_iso** (load side) restores DC accuracy, but then add 100 pF–1 nF from the op-amp output to its inverting input to keep the high-frequency loop around the op-amp alone.
- **A snubber** (R + C to ground at the output) is another fix when you can't add series resistance.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Capacitor on an op-amp output = pole in the loop; a series resistor outside the loop puts it back.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 9](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_9.svg)
KiCad source: `schematics/kicad/q13_9.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: DAC buffer step into 10 nF, directly and through a 47 Ω isolation resistor](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_9.png)

**Key points (from the simulation):**

- 10 nF directly on the output: peak **1.698 V** for a 1.0 → 1.5 V step (**40 % overshoot**), settles in **6.6 µs**.
- With 47 Ω outside the loop: **1.5 %** overshoot, settles in **3.2 µs**.
- Final value identical (no load current), so the isolation resistor costs no accuracy here.

## Question 10: How can a DAC be used as a digitally controlled attenuator for an audio signal? What does a "multiplying DAC" do at code 0 at high frequency?

* **Source & Skill Tag:** [1] §13.2.4 Multiplying DACs; §13.2.2 R–2R ladder DACs (current mode) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A **multiplying DAC** (MDAC) is a current-mode R-2R ladder whose "reference" input accepts any voltage, including an AC signal of either polarity. SPDT switches steer each leg's current either to the op-amp's virtual ground or to ground, so the ladder's load on the input never changes, and `V_OUT = −V_in × code/2^N`. The simulated 4-bit MDAC with R_f = 10 k gives gains of **0.937, 0.500 and 0.125** for codes 15, 8 and 2, as ideal. It is a linear, digitally programmed gain: programmable attenuators, filters with digitally set cutoff, and ratiometric DACs. At **code 0** the output is not zero at high frequency: the switches' and layout's **stray capacitance** (here 3 pF) from the input to the summing node feeds the signal through. At 100 kHz the simulated feedthrough is **0.026 V for a 1 V input (−32 dB)**. Datasheets specify this as "multiplying feedthrough error". The code changes also cause brief switching glitches (visible at 4 and 6 ms).

* **2. Step-by-Step Calculation:**
1. Ladder input current: `V_in/R = 1 V/10 k = 100 µA`, split in halves: MSB leg 50 µA, then 25, 12.5, 6.25 µA.
2. Code 8 (MSB only): `I = 50 µA → V_OUT = −50 µA × 10 k = −0.5 V` per volt in (simulated gain 0.5003).
3. Code 2: `12.5 µA × 10 k = 0.125` (simulated 0.1250). Code 15: `93.75 µA → 0.9375` (simulated 0.9374).
4. Feedthrough estimate at code 0: `|V_out/V_in| = 2π f C R_f = 2π × 100 kHz × 3 pF × 10 k = 0.019 (−34.5 dB)`. Simulated 0.026 (−31.6 dB), the same order; it rises 6 dB per octave.
5. Attenuation range of N bits: `20 log(2^N)` = 24 dB for 4 bits, 72 dB for 12 bits, but only down to the feedthrough floor.

* **3. Tricky Points Top Companies Ask:**
- **The feedback resistor is usually on-chip** (R_FB), matched to the ladder, so the gain tracks temperature; an external R_f adds a gain error from the ±20 % absolute tolerance of on-chip resistors.
- **Op-amp compensation:** the ladder's output capacitance (tens of pF) on the summing node needs a small capacitor across R_f to keep the op-amp stable.
- **Linear steps aren't dB steps:** a 12-bit MDAC gives fine steps near full scale but coarse ones at low gain; audio volume controls use log-taper digital pots or PGAs.
- **Zipper noise:** changing the code when the signal isn't zero produces a step (the glitches at 4 and 6 ms); update at a zero crossing.
- **Input signal range:** the switches are at virtual ground, so the input can swing ±10 V or more on a 5 V part.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**MDAC: the reference is the signal, the code is the gain.**" At code 0, stray C still leaks the highs.

* **5. Circuit Diagram:** ![KiCad schematic for Question 10](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_10.svg)
KiCad source: `schematics/kicad/q13_10.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: multiplying DAC output for a 1 V sine as the code steps 15, 8, 2, 0 (100 kHz signal in the code-0 segment)](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_10.png)

**Key points (from the simulation):**

- Gain **0.937, 0.500, 0.125** for codes 15, 8, 2 (ideal 15/16, 8/16, 2/16).
- Code 0 with a 100 kHz input: **0.026 V** leaks through the 3 pF stray capacitance (−32 dB).
- Brief glitches when the code changes: update the code at signal zero crossings.

## Topic reference — T13.2: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §13.2.1 | Resistor-string DACs | 881–882 | Q13.6 |
| §13.2.2 | R–2R ladder DACs | 882–883 | Q13.6, Q13.10 |
| §13.2.3 | Current-steering DACs | 883–884 | Q13.8 |
| §13.2.4 | Multiplying DACs | 884–885 | Q13.10 |
| §13.2.5 | Generating a voltage output | 885–886 | Q13.9 |
| §13.2.6 | Six DACs | 886–888 | background |
| §13.2.7 | Delta–sigma DACs | 888 | background |
| §13.2.8 | PWM as digital-to-analog converter | 888–890 | Q13.7 |
| §13.2.9 | Frequency-to-voltage converters | 890 | background |
| §13.2.11 | Choosing a DAC | 891 | Q13.8 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T13.3 DAC Application Examples

## Question 11: You need a ±5 V programmable output but your 12-bit DAC only gives 0–5 V. How do you make it bipolar with one op-amp, and what limits the accuracy of the zero point?

* **Source & Skill Tag:** [1] §13.3.1 General-purpose laboratory source (selectable polarity and span) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Feed the DAC into the non-inverting input of an op-amp and its reference into the inverting input through R1, with R2 as feedback. Then `V_OUT = V_DAC(1 + R2/R1) − V_ref·R2/R1`. With R1 = R2 that is **V_OUT = 2V_DAC − V_ref**: code 0 → **−5.0000 V**, code 2048 → **0.0000 V**, code 4095 → **+4.9976 V** (simulated). The output LSB doubles to 2.44 mV. The bipolar zero now depends on the *ratio* R2/R1 and on using the **same reference** for the DAC and the offset: a 0.1 % mismatch in R2 moves the 0 V point by **2.5 mV = 1 LSB**. A reference drift cancels at mid-scale only if the same reference does both jobs. Buy a matched resistor pair (or use a DAC with on-chip bipolar resistors) and calibrate offset and gain in firmware if you need better.

* **2. Step-by-Step Calculation:**
1. Non-inverting gain for V_DAC: `1 + R2/R1 = 2`. Inverting gain for V_ref: `−R2/R1 = −1`.
2. Code 2048: `V_DAC = 2.5 V → 2 × 2.5 − 5 = 0 V` (simulated 0.0000 V).
3. Code 4095: `V_DAC = 4.9988 V → 4.9976 V` (simulated). Output LSB = `10 V/4096 = 2.44 mV`.
4. R2 = 10.01 k: `V_OUT = 2.001 V_DAC − 1.001 × 5 V`. At code 2048: `5.0025 − 5.005 = −2.5 mV` (simulated −2.50 mV = −1.02 LSB).
5. At code 4095 the two errors cancel (simulated change 0.0 mV); at code 0 it is −5 mV. The mismatch is a gain error about full scale.

* **3. Tricky Points Top Companies Ask:**
- **Same reference, both paths:** if the offset comes from a different reference, every millivolt of difference appears at the output; with one reference the zero is ratiometric.
- **Resistor ratio, not value, matters:** 0.1 % discrete resistors can be 0.2 % apart; a thin-film pair matched to 0.01 % with tracking TCR is the real fix.
- **The op-amp's offset is doubled** (noise gain 2), and its input bias current through R1 ∥ R2 adds error. Choose a precision op-amp for 12+ bits.
- **Output swing:** ±5 V needs ±12 V (or rail-to-rail ±6 V) supplies; check the op-amp's output near the rails under load.
- **Power-up:** the DAC usually starts at code 0, which is now **−5 V**, not 0 V. Some DACs offer a "power-on reset to mid-scale" option for exactly this.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Bipolar = 2·V_DAC − V_ref: one reference, one matched pair, zero at mid-scale.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 11](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_11.svg)
KiCad source: `schematics/kicad/q13_11.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: bipolar output against DAC code, and the effect of a 0.1 % resistor mismatch](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_11.png)

**Key points (from the simulation):**

- Code 0 → **−5.0000 V**, code 2048 → **0.0000 V**, code 4095 → **+4.9976 V**.
- R2 0.1 % high: mid-scale shifts **−2.5 mV (1.0 LSB)**, code 0 shifts −5 mV, full scale stays put.
- The error is a straight line across codes: a gain error pivoting at full scale.

## Question 12: A DAC sets the current in a 0.4 H, 10 Ω trim coil through an op-amp and a 1 Ω sense resistor. The output oscillates, and even when fixed the current can't follow a fast step. Explain both.

* **Source & Skill Tag:** [1] §13.3.4 Precision coil driver (Fig. 13.20 Bode plots with load inductance) | Power Electronics & BMS
* **1. Direct Answer:**
A coil is an inductive load: the current lags the voltage with a time constant `L/(R_coil + R_s) = 0.4/11 = 36 ms`. If the op-amp drives the coil and takes its feedback straight from the sense resistor, the loop contains the op-amp's pole *and* the coil's pole, and the stray capacitance of the coil adds more lag. The result in the simulation is a **sustained oscillation of 22 V p-p** at the op-amp output and **±7 mA** on a 100 mA current. A **PI compensator** (R4 = 360 k + C1 = 100 nF around the op-amp, with its zero placed on the coil pole at 36 ms) plus a small output snubber makes the loop first-order: the current rises with **no overshoot** (peak 100.2 mA). The step itself is limited by physics: `di/dt = (V_rail − I·R)/L ≈ (15 − 1.1)/0.4 = 35 A/s`, so 100 mA takes about **3–4 ms** however good the loop is (simulated 90 % in 3.97 ms; 2.5 ms for the oscillating version, which slams the rail).

* **2. Step-by-Step Calculation:**
1. DC: `I = V_DAC/R_s = 0.1 V/1 Ω = 100 mA`; coil drop `100 mA × 11 Ω = 1.1 V`.
2. Coil pole: `τ = L/(R_coil + R_s) = 0.4/11 = 36 ms` (4.4 Hz).
3. PI zero: `R4 × C1 = 360 k × 100 nF = 36 ms` cancels the coil pole.
4. Remaining loop: `L(s) = R_s/((R_coil + R_s) · s · R3 · C1)`: crossover `ω = 1/(11 × 1.5 k × 100 nF) = 606 rad/s` (≈ 100 Hz), a clean first-order loop.
5. Rail limit: maximum `di/dt = (15 − 1.1) V/0.4 H = 35 A/s` → 100 mA in ≥ 2.9 ms (simulated t90: 2.50 ms direct, 3.97 ms with PI).

* **3. Tricky Points Top Companies Ask:**
- **Load inductance changes the loop:** a driver stable with a resistive test load may oscillate with the real coil (or vice versa). Test with the actual coil and cable.
- **Flyback on turn-off:** interrupting the coil current produces `L di/dt` spikes. A current-mode driver needs a defined path (clamp diodes or a TVS to the rails) and enough voltage headroom to ramp down.
- **Power dissipation:** the op-amp drops `V_rail − I(R_coil + R_s)` = 13.9 V at 100 mA = 1.4 W. Use a power op-amp or a booster, and size the heatsink for the worst-case code.
- **Sense resistor stability sets the ppm:** a 1 Ω sense resistor at 10 mW warms up and drifts. Use a low-TCR (≤ 5 ppm/°C) four-terminal part.
- **Integrator wind-up:** during rail-limited slewing the integrator charges; a PI with clamping (or a smaller zero) prevents overshoot on large steps.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Put the PI zero on the coil's L/R pole, and remember di/dt can't beat V/L.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 12](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_12.svg)
KiCad source: `schematics/kicad/q13_12.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: coil current and op-amp output for a 0 → 100 mA step, direct feedback vs PI-compensated loop](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_12.png)

**Key points (from the simulation):**

- Direct feedback from the sense resistor: op-amp output oscillates **22 V p-p**, coil current **±7 mA** around 99.5 mA.
- PI loop (zero at 36 ms) + snubber: **no overshoot** (peak 100.2 mA), 90 % in **3.97 ms**.
- Both start with the output at the **+15 V rail**: the rise is limited by L·di/dt, not by the loop.

## Question 13: An 8-channel DAC shares one 2.5 V reference trace among all channels. Whenever channel A changes code, channel B (held at mid-scale) jumps by a few LSB. What's the coupling path and how do you lay it out properly?

* **Source & Skill Tag:** [1] §13.3.2 Eight-channel source (Fig. 13.14); §13.3.4 Precision coil driver (reference IR errors and sense lines) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
Each channel's ladder draws a **code-dependent current** from the reference. All of that current flows through the shared trace from the reference IC (here 1 Ω plus 15 nH). When channel A changes code its reference current jumps by **2 mA**. The REF pin then dips by **L·di/dt** for a few tens of ns and settles **I·R = 2 mV lower**. Channel B's output is a fraction of the REF pin voltage, so it dips **3.5 LSB** (12-bit, 2.5 V) and stays **1.7 LSB low** for good. **100 nF + 10 µF at the REF pin** holds it during the step (only −0.46 LSB after 3 µs), but the DC shift still arrives after about R × C. The proper fix: keep the trace resistance out of the measurement. Put the reference right next to the DAC, use a wide trace, Kelvin-connect (force/sense) the reference or buffer it for each DAC, and decouple at the pin.

* **2. Step-by-Step Calculation:**
1. 12-bit, 2.5 V: LSB = 610 µV.
2. DC drop: `2 mA × 1 Ω = 2 mV` at the REF pin → channel B (mid-scale, ×½) moves `1 mV = 1.7 LSB` (simulated 1.06 mV, 1.7 LSB).
3. Inductive dip: `15 nH × 2 mA/20 ns = 1.5 mV`, plus ringing with the 20 pF pin capacitance → channel B dips 2.15 mV = **3.5 LSB** (simulated).
4. With 10 µF at the pin the shift arrives with `τ ≈ 1 Ω × 10 µF = 10 µs`: −0.28 mV after 3 µs, the full −1.06 mV after ~50 µs.
5. To keep the DC error below ½ LSB: `R_trace < 0.3 mV / 2 mA ≈ 0.15 Ω` (Kelvin sensing is easier).

* **3. Tricky Points Top Companies Ask:**
- **Reference input current depends on code** for R-2R (voltage mode) and string DACs; datasheets give "reference input resistance" ranges. That makes the error code-dependent, i.e., crosstalk between channels.
- **Decoupling the reference** must follow the datasheet: some references oscillate with large capacitors unless an ESR or series resistor is used.
- **Ground matters equally:** the reference current returns through the DAC ground pin; a shared ground segment gives the same error.
- **Force/sense:** precision references and DACs offer separate sense pins (as in the coil driver), so the op-amp regulates the voltage at the load, not at the source.
- **Measure crosstalk** by stepping one channel full scale and watching another at mid-scale on a scope with AC coupling and averaging.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A shared reference trace is a shared impedance: one channel's current is everyone's error.**" Kelvin it, buffer it, decouple it at the pin.

* **5. Circuit Diagram:** ![KiCad schematic for Question 13](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_13.svg)
KiCad source: `schematics/kicad/q13_13.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: channel B error when channel A draws 2 mA more reference current, with and without decoupling at the REF pin](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_13.png)

**Key points (from the simulation):**

- No decoupling: channel B dips **3.5 LSB** (−2.15 mV) and settles **1.7 LSB** low.
- 100 nF + 10 µF at the pin: **−0.46 LSB** after 3 µs, but drifting towards the same DC shift.
- The error disappears only when the trace resistance is taken out of the loop (Kelvin sense or local buffer).

## Question 14: A 1 V DAC output and a 1 GΩ resistor make a 1 nA source to characterise a device at the end of a 10 m cable (1 nF). The current takes about half a second to settle and ends up 1 % low. Why, and what is a guard?

* **Source & Skill Tag:** [1] §13.3.3 Nanoamp wide-compliance bipolarity current source; §13.3.4 Precision coil driver (guard/bootstrap trick) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
At nanoamps, the cable is part of the circuit. The 1 nF of cable capacitance has to be charged through the 1 GΩ resistor, so the node settles with `τ = (1 GΩ ∥ 100 MΩ) × 1 nF ≈ 90 ms`. The simulated current needs **397 ms** to get within 1 %. And the cable's **10 GΩ insulation leakage** diverts part of the current to ground, leaving it **1.1 % low** (0.899 nA instead of 0.909 nA). A **guard** fixes both: an op-amp follower drives the cable shield at the same voltage as the centre conductor. With **no voltage across the cable capacitance and insulation, no current flows through them**. The guarded source delivers **0.909 nA within 0.1 ms**. This is the same idea as bootstrapping a filter capacitor so that it has no voltage across it.

* **2. Step-by-Step Calculation:**
1. Ideal current: `1 V/(1 GΩ + 100 MΩ) = 0.909 nA`.
2. Thevenin resistance at the node: `1 G ∥ 100 M ∥ 10 G ≈ 90 MΩ` → `τ = 90 MΩ × 1 nF = 90 ms`.
3. 1 % settling: `τ × ln(100) = 4.6τ ≈ 415 ms` (simulated 397 ms).
4. Leakage: 10 GΩ in parallel with the 100 MΩ DUT takes `100 M/10 G ≈ 1 %` of the current (simulated 1.1 % low).
5. Guarded: the shield follows the node, so `V_cable = 0`: no charging current, no leakage → 0.909 nA almost immediately (limited by the follower).

* **3. Tricky Points Top Companies Ask:**
- **Guard vs shield:** the shield (grounded) stops interference; the guard (driven at signal potential) stops leakage and capacitive loading. Triax cables have both.
- **The guard amplifier must have femtoamp bias current** (electrometer-grade CMOS or JFET op-amp); its offset voltage appears across the insulation and sets a residual leakage.
- **PCB guards:** surround a high-impedance node with a copper ring at the same potential, and remove solder mask/clean the board; flux residue is a 10–100 GΩ resistor.
- **Settling time grows with R:** at picoamps, waiting minutes is normal; guarding is the only practical speed-up.
- **Triboelectric noise:** moving a cable generates charge; use low-noise (graphite-coated) cable and tie it down.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**No voltage across it, no current through it: drive the shield with the signal.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 14](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_14.svg)
KiCad source: `schematics/kicad/q13_14.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: current into the 100 MΩ device after a 1 V DAC step, grounded shield vs driven guard](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_14.png)

**Key points (from the simulation):**

- Shield at ground: 1 % settling after **397 ms**, final current **0.899 nA** (1.1 % low).
- Shield driven by a guard follower: **0.909 nA** (the ideal value) within **0.1 ms**.
- Both effects (cable C and insulation leakage) vanish because the guard removes the voltage across them.

## Question 15: A DAC trims a regulator's output by injecting current into its feedback node through 200 kΩ. The 1.8 V rail works, but during MCU boot it comes up at 2.9 V and stresses the FPGA. Explain.

* **Source & Skill Tag:** [1] §13.3.1 General-purpose laboratory source (programmable outputs); §13.2.5 Generating a voltage output | Power Electronics & BMS
* **1. Direct Answer:**
The regulator holds its FB node at 0.8 V. A DAC connected to FB through R3 adds or removes current from the divider, so `V_OUT = 0.8 V(1 + R1/R2) + (0.8 V − V_DAC)·R1/R3 = 2.50 V + (0.8 V − V_DAC)/2`. Raising the DAC *lowers* the output: the simulated range is **2.90 V (DAC 0 V) to 1.67 V (DAC 2.5 V)**, and DAC = 2.204 V gives **1.799 V**. The catch is **power-up**: until the MCU has booted and written the code, the DAC sits at **0 V** (or its default), which is the *highest* output, **2.90 V** on a 1.8 V rail. Fixes: choose R1/R2 so the *untrimmed* output is safe and limit the trim range with R3; use a DAC that powers up at mid-scale or high-impedance; or connect R3 only after the code is valid (switch it, or enable the regulator later).

* **2. Step-by-Step Calculation:**
1. Untrimmed (R3 open): `0.8 × (1 + 100/47) = 2.502 V`.
2. Current from FB into R3: `(0.8 − V_DAC)/200 k`; R1 must carry it too: `ΔV_OUT = 100 k × (0.8 − V_DAC)/200 k`.
3. DAC = 0 V: `2.50 + 0.4 = 2.90 V` (simulated 2.901 V). DAC = 2.5 V: `2.50 − 0.85 = 1.65 V` (simulated 1.667 V).
4. Target 1.8 V: `V_DAC = 0.8 − (1.8 − 2.502) × 2 = 2.204 V` (simulated 1.799 V).
5. Trim sensitivity: `dV_OUT/dV_DAC = −R1/R3 = −0.5`: a 12-bit DAC (0.6 mV LSB) gives 0.3 mV steps.

* **3. Tricky Points Top Companies Ask:**
- **Default state is a design decision:** list the voltage on every rail while the MCU is in reset, booting and crashed. Margining and trim circuits must fail safe.
- **Loop stability:** R3 and the DAC's output capacitance hang on the FB node; keep the trim network high-impedance and don't add capacitance there without checking the loop.
- **DAC noise is amplified:** noise on V_DAC appears at the output × R1/R3. Filter the DAC output (RC) before R3.
- **Accuracy:** the output now depends on the DAC reference, R3 and the regulator's reference. Calibrate in production if the trim is meant to be absolute.
- **Same trick for margining:** a GPIO through a resistor into FB moves the rail ±5 % for production margin tests.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Current into FB moves V_OUT by R1/R3 — and the DAC's power-up value sets the rail before your code runs.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 15](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_15.svg)
KiCad source: `schematics/kicad/q13_15.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: regulator output during boot, after the code is written, and swept against the DAC voltage](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_15.png)

**Key points (from the simulation):**

- During boot (DAC = 0 V): **2.90 V** on the rail that should be 1.8 V.
- After the code is written (DAC = 2.204 V): **1.799 V**.
- Sweep: V_OUT falls linearly from **2.90 V to 1.67 V** as the DAC rises 0 → 2.5 V (slope −0.5).

## Topic reference — T13.3: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §13.3.1 | General-purpose laboratory source | 891–893 | Q13.11, Q13.15 |
| §13.3.2 | Eight-channel source | 893–894 | Q13.13 |
| §13.3.3 | Nanoamp wide-compliance bipolarity current source | 894–897 | Q13.14 |
| §13.3.4 | Precision coil driver | 897–899 | Q13.12, Q13.13, Q13.14 |
| §13.2.5 | Generating a voltage output | 885–886 | Q13.15 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T13.4 Sampling, Aliasing, Nyquist and Sampling Depth

## Question 16: An ADC samples at 10 kS/s. What happens to a 4 kHz tone and to a 9 kHz tone, and why can't software fix the second one?

* **Source & Skill Tag:** [1] §13.5.1 Digitizing: aliasing, sampling rate, and sampling depth | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The Nyquist theorem says a band-limited signal is fully described by its samples only if it contains nothing at or above **f_s/2** (here 5 kHz). The 4 kHz tone is below that and its samples reproduce it (the simulated sample sequence has a dominant frequency of **4000 Hz**). The 9 kHz tone is above f_s/2: its samples, taken every 100 µs, are **exactly the samples of a 1 kHz sine** (simulated apparent frequency **1000 Hz = 10 kHz − 9 kHz**). Once sampled, nothing distinguishes the alias from a real 1 kHz signal, so no digital filter or averaging can remove it. The only fix is an **analog anti-alias filter before the sampler** (or a higher sample rate) so that nothing above f_s/2 reaches the switch.

* **2. Step-by-Step Calculation:**
1. Nyquist frequency: `f_s/2 = 10 kS/s / 2 = 5 kHz`.
2. Aliases: a tone at f appears at `|f − k·f_s|` for the integer k that puts it in 0…f_s/2.
3. 9 kHz: `|9 − 10| = 1 kHz` (simulated 1000 Hz). 4 kHz: k = 0 → 4 kHz (simulated 4000 Hz).
4. Sample identity: `sin(2π·9k·n/10k) = sin(2π·n − 2π·1k·n/10k) = −sin(2π·1k·n/10k)`: the same numbers, phase inverted.
5. 11 kHz, 19 kHz, 21 kHz… would all land on 1 kHz too.

* **3. Tricky Points Top Companies Ask:**
- **Aliasing happens at the sampler, not in the ADC core:** the anti-alias filter has to sit before the sample-and-hold switch; filtering the digital data afterwards is too late.
- **Noise aliases too:** wideband noise above f_s/2 folds into the band and raises the noise floor even without discrete tones.
- **"2× the highest frequency" is the theoretical minimum:** real filters need a transition band, so practical systems sample at 2.5–10× the signal bandwidth (or oversample heavily, T13.8).
- **Phase of an alias is unpredictable** if the frequencies drift; it can look like a slowly varying "signal".
- **Undersampling is aliasing on purpose** (T13.5): a band-pass filter keeps only one band, so the fold is known.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Above f_s/2 you don't lose the signal, you get a liar: |f − k·f_s|.**" Filter before the switch.

* **5. Circuit Diagram:** ![KiCad schematic for Question 16](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_16.svg)
KiCad source: `schematics/kicad/q13_16.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 4 kHz and 9 kHz sines sampled at 10 kS/s by a sample-and-hold](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_16.png)

**Key points (from the simulation):**

- 4 kHz input, 10 kS/s: the samples follow a **4000 Hz** waveform (coarse but correct).
- 9 kHz input: the samples form a clean **1000 Hz** sine.
- The sample-and-hold sees both inputs perfectly; the error is entirely in the interpretation of the samples.

## Question 17: Probing a 1 MHz clock with the scope set to 1 ms/div, you see a clean 1 kHz square wave. At 1 µs/div it's a 1 MHz clock. Which is real, and why does this happen?

* **Source & Skill Tag:** [1] §13.5.1 Digitizing: aliasing, sampling rate, and sampling depth (sample rate set by record length) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
A digital scope stores a fixed number of points per screen. At 1 ms/div (10 ms across) with a 10 kpts record, it can only sample at **10,000/10 ms = 1 MS/s**. A clock at 1.001 MHz moves forward by 1/1000 of a cycle between samples, so the samples trace out one full clock period every 1000 samples: a **1000 Hz square wave** with the clock's duty cycle (simulated **1000 Hz, 51 % duty**). The 1 MHz trace at 1 µs/div is the real one. Quick tests for an alias: change the timebase (a real signal keeps its frequency, an alias jumps), use **peak-detect** mode, turn on a longer memory, or check the sample-rate readout.

* **2. Step-by-Step Calculation:**
1. Sample rate: `10,000 points / (10 div × 1 ms) = 1 MS/s`.
2. Alias of 1.001 MHz: `|1.001 MHz − 1 × 1 MHz| = 1 kHz` (simulated 1000 Hz).
3. The square wave is preserved: each sample lands at a phase that steps by `0.001 × 360° = 0.36°`, so the "slow" wave is the clock waveform stretched 1000×.
4. At 1 µs/div: `10,000 / 10 µs = 1 GS/s` (capped by the scope's maximum) → the clock is shown correctly.

* **3. Tricky Points Top Companies Ask:**
- **Sample rate falls with slower timebases** unless the memory is deep. Look at the "Sa/s" readout, not just the bandwidth sticker.
- **Peak-detect** keeps the min/max of each sample interval and turns this alias into a solid band, which tells you a fast signal is there.
- **Spectrum analysers and FFT on scopes** show the alias as a real line; check with a second sample rate.
- **The same trap hits embedded logging:** a 1 kHz control loop logging a 999 Hz disturbance sees a 1 Hz "drift".
- **Slow-moving "signals" on fast clocks** (switching ripple, PWM) seen with a slow timebase are almost always aliases.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**If the frequency changes when you change the timebase, it's an alias.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 17](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_17.svg)
KiCad source: `schematics/kicad/q13_17.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 1.001 MHz clock at the probe, and the 1 kHz waveform the scope draws from its 1 MS/s samples](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_17.png)

**Key points (from the simulation):**

- Real signal: a **1.001 MHz** 3.3 V clock (33 Ω, 15 pF load).
- Samples at 1 MS/s: a perfect-looking **1000 Hz** square wave, **51 % duty**.
- Nothing in the displayed waveform reveals the alias; only changing the sample rate does.

## Question 18: A 1 V sensor signal is read at 4 kS/s. The data show a 300 Hz, 20 mV p-p "oscillation" that isn't on the sensor. The board has a 400 kHz buck converter nearby. Explain and fix.

* **Source & Skill Tag:** [1] §13.5.1 Digitizing: aliasing, sampling rate, and sampling depth (anti-alias filtering) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The buck converter puts **10 mV of ripple at 400.3 kHz** onto the sensor line (through shared ground, supply or coupling). The ADC's sample-and-hold has a bandwidth of many MHz, so it captures the ripple's instantaneous value at each sample. 400.3 kHz folds down to **|400.3 − 100 × 4| kHz = 300 Hz**, and the simulated samples show exactly that: a 300 Hz sine of **20 mV p-p (25 codes)**. Because it's now in-band, digital averaging can't remove it. An **RC anti-alias filter** at the ADC input (10 kΩ + 100 nF, f_c = 159 Hz) attenuates 400 kHz by about 68 dB before sampling: the alias falls to **0.04 mV p-p (less than 1 LSB)**. Also fix the source: keep the switching node and its loop away from the sensor, and give the analog section a clean supply and ground.

* **2. Step-by-Step Calculation:**
1. Alias: `400.3 kHz − 100 × 4 kHz = 0.3 kHz = 300 Hz`.
2. Unfiltered: the samples see the full ±10 mV ripple → 20 mV p-p = `20 mV / 0.806 mV ≈ 25 codes` (simulated 19.99 mV, 25 codes).
3. RC filter: `f_c = 1/(2π × 10 k × 100 nF) = 159 Hz`; at 400 kHz `|H| ≈ 159/400k = 4 × 10⁻⁴` (−68 dB).
4. Remaining ripple: `20 mV × 4 × 10⁻⁴ = 8 µV p-p`; simulated 39 µV (includes the tiny residual of the filter's own settling): **0 codes** of change.
5. The filter must still pass the signal band: f_c = 159 Hz suits a slow sensor; for a faster signal use a higher-order filter (Q13.20).

* **3. Tricky Points Top Companies Ask:**
- **Coincidences give DC errors:** if the switching frequency is an exact multiple of f_s, the alias sits at 0 Hz and looks like an offset that changes with load.
- **The S/H bandwidth is much higher than f_s/2:** an ADC "for 4 kS/s" still captures MHz interference.
- **RC filter and SAR kickback interact:** the capacitor also serves as the charge reservoir for the sample capacitor (T13.6); keep it ≥ 20× the sample capacitance.
- **Synchronising the converter clock** to the ADC (or vice versa) moves the alias to a known place; spread-spectrum clocks smear it into noise instead.
- **Look in the frequency domain:** an FFT of the samples shows a sharp line at 300 Hz; vary the ADC rate and the line moves → it's an alias.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Every MHz of noise on an ADC input finds a home in your band. Filter before you sample.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 18](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_18.svg)
KiCad source: `schematics/kicad/q13_18.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: samples of a 1 V sensor with 400.3 kHz ripple, with and without the RC anti-alias filter](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_18.png)

**Key points (from the simulation):**

- Without the filter: a **300 Hz** sine of **20 mV p-p (25 codes)** in the sampled data.
- With 10 kΩ + 100 nF: **0.04 mV p-p**, below 1 LSB.
- The alias frequency matches |400.3 kHz − 100 × 4 kHz| exactly.

## Question 19: A motor controller samples the shunt current (20 kHz PWM, about 1 A p-p ripple) with a free-running ADC, and the current loop is noisy. How should the ADC be triggered?

* **Source & Skill Tag:** [1] §13.5.1 Digitizing: aliasing, sampling rate, and sampling depth | Power Electronics & BMS
* **1. Direct Answer:**
The motor current is a **triangle** at the PWM frequency around its average: here **0.99 A p-p** around **4.42 A**. A free-running ADC lands at random points of the triangle, so each sample is off by up to half the ripple (simulated samples spread from **3.94 to 4.85 A**, error up to **0.48 A**). That spread aliases into the control loop as noise or a slow beat. In a PWM bridge the triangle crosses its average at the **middle of the on-time** (and of the off-time). Triggering the ADC from the PWM timer at that instant gives the average directly: the simulated centred samples read **4.424–4.434 A**, within 13 mA of the true 4.421 A. All modern motor-control MCUs link the timer and the ADC for exactly this reason.

* **2. Step-by-Step Calculation:**
1. Ripple: `ΔI = (V_bus − V_out) × D × T/L ≈ (24 − 9.4) × 0.4 × 50 µs / 300 µH ≈ 0.97 A` (simulated 0.994 A p-p).
2. Average: `I = (D × 24 V − back-EMF − drops)/R_m ≈ 4.4 A` (simulated 4.421 A).
3. Free-running sample error: up to `±ΔI/2 = ±0.5 A` (simulated max 0.483 A).
4. Centre-aligned sampling: the current ramp is linear, so at the midpoint of the on-time it equals the average → error only from the slight curvature: simulated 3–13 mA.
5. Timing: trigger at `t = D·T/2 = 10 µs` after the switch turns on (for edge-aligned PWM), or at the counter peak/valley for centre-aligned PWM.

* **3. Tricky Points Top Companies Ask:**
- **Avoid the switching edges:** ringing after each transition corrupts samples taken too close to an edge; at very small or large duty cycles there may not be enough settled time, so sample in the other half-period.
- **Shunt placement matters:** a low-side shunt only carries current while the low-side switch conducts; a phase-current shunt or in-line sensor sees the full triangle.
- **ADC sample time + amplifier settling** must fit inside the quiet window; fast current-sense amplifiers (≥ 1 MHz) help.
- **An RC filter on the shunt** reduces ripple but adds phase lag to the current loop; synchronous sampling achieves the same without lag.
- **Oversampling and averaging over one PWM period** is an alternative when the waveform is not a simple triangle.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Sample a triangle in the middle of its ramp and you read its average.**" Let the PWM timer trigger the ADC.

* **5. Circuit Diagram:** ![KiCad schematic for Question 19](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_19.svg)
KiCad source: `schematics/kicad/q13_19.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: PWM motor current with free-running samples and samples triggered at mid on-time](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_19.png)

**Key points (from the simulation):**

- Shunt current: **0.99 A p-p** triangle around **4.421 A**.
- Free-running samples scatter between **3.94 and 4.85 A** (error up to 0.48 A).
- Triggered at mid on-time: **4.424–4.434 A**, essentially the average.

## Question 20: You digitise a 1 kHz signal band with a 12-bit ADC at 10 kS/s. Is a single RC anti-alias filter enough? What does a two-pole filter or oversampling buy you?

* **Source & Skill Tag:** [1] §13.5.1 Digitizing: aliasing, sampling rate, and sampling depth (anti-alias filter vs sampling rate) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
To keep aliases below 1 LSB of a 12-bit converter you want about **74 dB** of attenuation at the frequencies that fold back into the band, the lowest being **f_s − f_max = 9 kHz**. With f_c = 1 kHz, a one-pole RC gives only **−19 dB** at 9 kHz (simulated) and a two-pole Butterworth Sallen-Key **−38 dB**. Neither is close; a 10 kS/s system would need roughly an 8th-order filter. The practical answer is **oversampling**: sample at 100 kS/s and the nearest folding frequency moves to 99 kHz, where the same two-pole filter gives **−82 dB** (simulated). Then a digital filter removes everything above 1 kHz and decimates to the rate you need. Both filters measure exactly −3.0 dB at 1 kHz.

* **2. Step-by-Step Calculation:**
1. Required attenuation for 12 bits: `6.02 × 12 + 1.76 ≈ 74 dB`.
2. One pole at `f/f_c = 9`: `20 log(1/√(1 + 81)) = −19.1 dB` (simulated −19.13 dB).
3. Two-pole Butterworth: `−10 log(1 + (f/f_c)⁴) = −10 log(6562) = −38.2 dB` (simulated −38.17 dB).
4. At 99 kHz (f_s = 100 kS/s): two-pole `−10 log(1 + 99⁴) = −79.8 dB`; simulated −82.4 dB (the real circuit falls slightly faster). One pole: −39.9 dB.
5. Butterworth order needed for 74 dB at 9 kHz with f_c = 1 kHz: `n ≥ 74/(20 log 9) = 3.9`, so 4 poles if f_c can sit right at the band edge; keeping the passband flat to 1 kHz (f_c above 1 kHz) pushes it to 6–8 poles.

* **3. Tricky Points Top Companies Ask:**
- **The signal itself may not need protecting at full scale:** if the interfering energy above f_s/2 is small (e.g. −40 dB), less filter attenuation is enough. Specify the filter from the expected spectrum, not just from N.
- **Butterworth vs Bessel:** Bessel filters have flat group delay (good for pulses) but roll off slowly; Butterworth is flat in amplitude.
- **Oversampling also lowers quantization noise** (3 dB per doubling of f_s, more with delta-sigma, T13.8).
- **Op-amp bandwidth limits high-frequency rejection:** a Sallen-Key's attenuation stops improving above the op-amp's GBW, because the output impedance rises.
- **Component tolerances shift f_c:** 5 % capacitors move a Butterworth corner and add passband ripple; use C0G capacitors.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Each pole is 20 dB per decade; distance to f_s buys more than filter order — so oversample.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 20](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_20.svg)
KiCad source: `schematics/kicad/q13_20.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: frequency response of a one-pole RC and a two-pole Sallen-Key filter, f_c = 1 kHz, against the 74 dB needed for 12 bits](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_20.png)

**Key points (from the simulation):**

- Both filters: **−3.0 dB** at 1 kHz.
- At 9 kHz (f_s = 10 kS/s): RC **−19 dB**, Sallen-Key **−38 dB**, far short of −74 dB.
- At 99 kHz (f_s = 100 kS/s): Sallen-Key **−82 dB**, enough for 12 bits.

## Topic reference — T13.4: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §13.5 | Analog-to-digital converters | 900 | background |
| §13.5.1 | Digitizing: aliasing, sampling rate, and sampling depth | 900–902 | Q13.16, Q13.17, Q13.18, Q13.19, Q13.20 |
| §13.5.2 | ADC technologies | 902–903 | background |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T13.5 Flash ADCs and Undersampling

## Question 21: How does a flash ADC work? Explain thermometer code and why flash converters stop at about 8 bits.

* **Source & Skill Tag:** [1] §13.6 ADCs I: Parallel ("flash") encoder; §13.6.1 Modified flash encoders | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A flash ADC compares the input with **every** threshold at once. A resistor ladder makes 2^N − 1 reference taps, each feeding one comparator. All comparators below the input go high and all above stay low, giving a **thermometer code**; an encoder (count the ones, or find the top 1) converts it to binary. The simulated 3-bit flash (V_ref = 3.2 V, 8 × 1 kΩ, 7 comparators) switches at exactly **0.4, 0.8 … 2.8 V**, and 2.2 V gives 0011111 → **code 5**. Conversion takes one comparator delay, so flash ADCs reach GS/s. But the comparator count doubles with every bit: 255 for 8 bits, 1023 for 10. Power, area and input capacitance grow the same way, and comparator offsets must stay well below the shrinking LSB. That is why high-resolution fast converters use folding, pipelined or subranging ("modified flash") designs.

* **2. Step-by-Step Calculation:**
1. Comparators: `2^N − 1 = 7` for 3 bits; 255 for 8 bits; 65,535 for 16 bits.
2. LSB: `3.2 V/8 = 0.4 V` → taps at k × 0.4 V (simulated transitions 0.4, 0.8, 1.2, 1.6, 2.0, 2.4, 2.8 V).
3. Input 2.2 V: comparators C1–C5 (thresholds ≤ 2.0 V) high, C6–C7 low → `0011111` → five ones → `101`.
4. Input capacitance: 255 comparators × ~0.1 pF ≈ 25 pF for an 8-bit flash (Q13.22).
5. Offset requirement for 8 bits on 1 V full scale: LSB = 3.9 mV, so each comparator needs offset ≪ 2 mV.

* **3. Tricky Points Top Companies Ask:**
- **No sample-and-hold needed** in principle, but comparator timing skew sets an "aperture": a fast input gives inconsistent comparator decisions (sparkle codes).
- **Bubble errors** in the thermometer code (Q13.25) need a bubble-tolerant encoder.
- **Ladder accuracy and kickback:** the ladder taps are loaded by 2^N comparator inputs; tap voltages bounce at each clock and must recover.
- **Half-LSB offset in the ladder:** real designs shift the ladder by ½ LSB so codes are centred on their nominal voltages (rounding instead of truncating).
- **Metastability:** a comparator deciding a near-threshold input may resolve late; fast flash ADCs pipeline and use Gray-coded encoders to limit the damage.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Flash = one comparator per threshold: fastest, but 2^N − 1 of them.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 21](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_21.svg)
KiCad source: `schematics/kicad/q13_21.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: outputs of the seven comparators of a 3-bit flash ADC and the encoded code against input voltage](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_21.png)

**Key points (from the simulation):**

- Comparator k switches at exactly **k × 0.4 V** (0.4 … 2.8 V).
- The outputs form a thermometer code; counting the ones gives codes **0 to 7**, all present.
- Example: 2.2 V → 0011111 → **101**.

## Question 22: A 100 MS/s flash ADC (15 pF input, about 0.6 pC of kickback per clock) is driven through 500 Ω and shows a 2-LSB offset that depends on clock rate. Why?

* **Source & Skill Tag:** [1] §13.6.2 Driving flash, folding, and RF ADCs | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
At every clock edge the comparator front ends draw a burst of charge from the input (**kickback**), here 0.6 pC, which drops the 15 pF input node. The source must restore that charge before the next latch, 10 ns later. Through **50 Ω** (τ = 0.75 ns) the node dips 19 mV but recovers completely: the error at the sampling instant is **0.00 mV**. Through **500 Ω** (τ = 7.5 ns) it never recovers within a clock period, so the node settles into a sawtooth that dips 50 mV and is still **16.8 mV low (2.2 LSB of an 8-bit, 2 V ADC)** when the comparators latch. Because the average kick current is charge × f_clk, the error scales with clock rate. Drive flash and high-speed ADCs from a **low-impedance, fast source**: a dedicated ADC driver amplifier or a terminated 50 Ω line, with only a small series resistor.

* **2. Step-by-Step Calculation:**
1. Step per kick: `ΔV = Q/C = 0.6 pC/15 pF = 40 mV` (lower in practice, because the source supplies some current during the 1 ns kick: simulated dips 19 mV at 50 Ω, 50 mV at 500 Ω).
2. Recovery time constants: `50 Ω × 15 pF = 0.75 ns`, `500 Ω × 15 pF = 7.5 ns`.
3. In 9 ns: 50 Ω recovers `e^(−9/0.75) ≈ 6 × 10⁻⁶` → 0 error; 500 Ω only `e^(−9/7.5) = 0.30` of the dip remains.
4. Steady state with 500 Ω: average current `0.6 pC × 100 MHz = 60 µA` → DC drop ≈ `60 µA × 500 Ω = 30 mV` average; at the latch instant the simulated error is 16.8 mV = 2.15 LSB.
5. LSB: `2 V/256 = 7.8 mV`.

* **3. Tricky Points Top Companies Ask:**
- **"High input impedance" datasheet figures are DC numbers:** the dynamic input current at the clock frequency is what matters.
- **A small series R (10–50 Ω) plus a small shunt C** at the pin isolates the driver from the kicks, but too much C limits bandwidth.
- **Op-amps can't absorb fast kicks:** their output impedance rises with frequency; use drivers specified for ADCs.
- **Differential inputs** cancel much of the common-mode kickback; most fast ADCs are driven differentially by a transformer or a fully differential amplifier.
- **Measure it:** probe the ADC input with a low-capacitance active probe and look for clock-rate spikes.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**τ = R·C_in must be a small fraction of a clock period, or the kick never goes away.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 22](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_22.svg)
KiCad source: `schematics/kicad/q13_22.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: flash ADC input voltage with 0.6 pC kickback every 10 ns, driven from 50 Ω and from 500 Ω](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_22.png)

**Key points (from the simulation):**

- 50 Ω: 19 mV dips that fully recover; error at the latch instant **0.00 mV**.
- 500 Ω: 50 mV dips, never recovered; **−16.8 mV (2.2 LSB)** at the latch instant.
- The error builds up over the first few clocks and then stays: it looks like an offset.

## Question 23: A buck converter's cycle-by-cycle current limit (fast comparator on a 0.1 Ω shunt, 2.5 A limit) trips every cycle right after turn-on, even at light load. Why, and how do you fix it?

* **Source & Skill Tag:** [1] §13.6 ADCs I: Parallel ("flash") encoder (the comparator as a 1-bit flash converter) | Power Electronics & BMS
* **1. Direct Answer:**
A comparator is a 1-bit flash ADC: it decides instantly, so it also responds to anything brief. At switch turn-on, the freewheeling diode's reverse recovery and the switch-node capacitance produce a **current spike** (here 6 A for about 60 ns), which is **0.6 V** on the shunt, well above the 0.25 V limit. The unfiltered comparator **trips at 0.52 µs** on every cycle, long before the real current reaches 2.5 A. An **RC filter** (220 Ω + 1 nF, τ = 220 ns) shrinks the spike to **0.20 V** and the comparator trips at **2.26 µs**, i.e. 0.23 µs after the real current reaches the limit (2.03 µs): the price is a slightly late trip. The standard alternative is **leading-edge blanking**: the PWM controller ignores the comparator for the first 100–300 ns of each cycle, which adds no delay later in the cycle.

* **2. Step-by-Step Calculation:**
1. Spike on the shunt: `6 A × 0.1 Ω = 0.6 V` > 0.25 V → false trip (simulated at 0.52 µs, including 20 ns comparator delay).
2. RC response to a ~80 ns pulse: `0.6 × (1 − e^(−80/220)) ≈ 0.18 V` (simulated peak 0.195 V) < 0.25 V.
3. Real current ramp: 1 A → 3 A over 1.88 µs = 1.06 A/µs → reaches 2.5 A at `0.62 + 1.5/1.06 = 2.03 µs`.
4. Filter lag on a ramp: about `τ × slope = 220 ns` → trip at 2.26 µs (simulated).
5. In terms of current: 0.23 µs × 1.06 A/µs ≈ 0.24 A of overshoot past the limit.

* **3. Tricky Points Top Companies Ask:**
- **Blanking vs filtering:** blanking adds no lag but leaves a minimum on-time during which a real short circuit isn't detected; filtering slows every trip.
- **Shunt inductance** (ESL) adds an L·di/dt spike of its own; Kelvin sensing and low-ESL shunts reduce it.
- **Route the sense lines as a tight pair** back to the controller, away from the switch node, or the comparator sees switching noise.
- **Comparator hysteresis** prevents chattering near the threshold, but must be small compared with the threshold voltage.
- **Peak-current-mode control** uses the same signal; the same spike causes jitter and needs the same blanking.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A comparator believes everything: blank or filter the leading-edge spike.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 23](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_23.svg)
KiCad source: `schematics/kicad/q13_23.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: shunt voltage with the leading-edge spike, raw and RC-filtered, and the comparator trip outputs](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_23.png)

**Key points (from the simulation):**

- Unfiltered: the 0.6 V spike trips the comparator at **0.52 µs** (false trip).
- 220 Ω + 1 nF: spike reduced to **0.195 V**; trip at **2.26 µs**.
- True 2.5 A crossing at 2.03 µs: the filter costs 0.23 µs of delay.

## Question 24: Can you digitise a 10.7 MHz IF signal with a 4 MS/s ADC? What does the ADC's input bandwidth have to be?

* **Source & Skill Tag:** [1] §13.6.3 Undersampling flash-converter example | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Yes, if the signal occupies a narrow band and nothing else reaches the sampler: this is **undersampling** (bandpass sampling). The 10.7 MHz carrier folds to **|10.7 − 3 × 4| = 1.3 MHz**, inside the first Nyquist zone, so the ADC acts as a mixer and the information riding on the carrier comes through intact. The condition people forget is that the **track-and-hold must pass 10.7 MHz**, not just 2 MHz. In the simulation a fast sampler (25 Ω switch into 10 pF, 318 MHz bandwidth) delivers the alias at **0.95** of full amplitude, while a slow one (2 kΩ, 7.9 MHz bandwidth) gives only **0.57**, with a phase shift. A band-pass filter around 10.7 MHz must also remove signals in the other Nyquist zones, and the sampling clock's jitter must be low enough for a 10.7 MHz input.

* **2. Step-by-Step Calculation:**
1. Nyquist zones of width f_s/2 = 2 MHz: 10.7 MHz is in zone 6 (10–12 MHz); it folds to `12 − 10.7 = 1.3 MHz` (spectrum inverted).
2. Fast S/H: `f_3dB = 1/(2π × 50 Ω × 10 pF) = 318 MHz` → negligible loss at 10.7 MHz (simulated amplitude 0.952; the remainder is the finite tracking time).
3. Slow S/H: `f_3dB = 1/(2π × 2025 Ω × 10 pF) = 7.9 MHz` → `1/√(1 + (10.7/7.9)²) = 0.59` (simulated 0.572).
4. Jitter limit for SNR: `SNR = −20 log(2π f t_j)`. For 60 dB at 10.7 MHz: `t_j < 15 ps rms`.
5. Band-pass filter: must suppress e.g. 9.3 MHz and 6.7 MHz, which also fold onto 1.3 MHz.

* **3. Tricky Points Top Companies Ask:**
- **Datasheet "full-power bandwidth"** is the spec that matters for undersampling, not the sample rate.
- **Images from every zone fold together:** without a band-pass filter, noise from all zones adds up in the output.
- **Clock jitter dominates at high input frequency:** a clean, low-jitter sample clock becomes as important as the ADC.
- **Choose f_s so the band doesn't straddle a zone edge** (k·f_s/2), or it folds onto itself.
- **Spectral inversion** in even zones: the alias's frequency runs backwards; software must account for it.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Undersampling needs a narrow band-pass in front and a sampler as fast as the carrier.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 24](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_24.svg)
KiCad source: `schematics/kicad/q13_24.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 10.7 MHz IF sampled at 4 MS/s by a fast and a slow sample-and-hold, showing the 1.3 MHz alias](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_24.png)

**Key points (from the simulation):**

- Samples at 4 MS/s trace a **1.3 MHz** alias of the 10.7 MHz input.
- S/H bandwidth 318 MHz: alias amplitude **0.95**.
- S/H bandwidth 7.9 MHz: alias amplitude only **0.57**, and phase-shifted.

## Question 25: A 3-bit flash ADC prototype sometimes skips a code and has one very narrow code. Some comparators have offsets of ±150–300 mV. What exactly goes wrong, and why does the encoder design matter?

* **Source & Skill Tag:** [1] §13.6 ADCs I: Parallel ("flash") encoder; §13.4 Converter linearity – a closer look | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Each comparator's offset moves its threshold. In the simulation C3 (+300 mV) trips at **1.50 V** instead of 1.2 V and C4 (−300 mV) at **1.30 V** instead of 1.6 V: **C4 switches before C3**. Between 1.3 and 1.5 V the thermometer code has a hole, **0001011** (a "bubble"). A **priority encoder** (highest 1 wins) jumps straight from 2 to **4**, so **code 3 never appears** (a missing code). An encoder that **counts the ones** is bubble-tolerant: it still gives 2, 3, 4, though code 3 is only 0.2 V wide. C6 (+150 mV) and C7 (−150 mV) squeeze code 6 to **0.10 V** (DNL −0.75 LSB). Fixes: comparators with offset well below ½ LSB (auto-zeroing, larger devices or trimming), and bubble-correcting encoders (ones-counting or majority logic on neighbouring outputs).

* **2. Step-by-Step Calculation:**
1. LSB = 0.4 V. Nominal thresholds: C3 at 1.2 V, C4 at 1.6 V.
2. With offsets: C3 → `1.2 + 0.3 = 1.5 V`, C4 → `1.6 − 0.3 = 1.3 V` (simulated 1.5 and 1.3 V).
3. For 1.3 V < V_in < 1.5 V: C1, C2, C4 high, C3 low → `0001011`.
4. Priority encoder: highest 1 = C4 → code 4; codes go 2 → 4: code 3 missing (simulated priority codes 0, 1, 2, 4, 5, 6, 7).
5. Ones-counter: three ones → code 3 for 1.3–1.5 V: width 0.2 V (simulated 0.201 V, DNL −0.5 LSB).
6. Code 6: from C6 (2.4 + 0.15 = 2.55 V) to C7 (2.8 − 0.15 = 2.65 V): width **0.10 V** = DNL −0.75 LSB.

* **3. Tricky Points Top Companies Ask:**
- **Missing codes vs non-monotonicity:** in a flash ADC with a priority encoder, bubbles can even produce wildly wrong codes ("sparkles") for high-order bubbles.
- **Sparkle codes from timing:** comparators deciding at slightly different moments on a fast input create bubbles even without offsets.
- **Test with a histogram:** a slow ramp or a sine into the ADC and a histogram of output codes shows narrow, wide and missing codes directly (code density test).
- **Offset requirements scale with resolution:** at 8 bits and 1 V full scale an LSB is 4 mV; comparator offsets must be sub-millivolt, hence auto-zeroed designs.
- **Gray-coded or ROM-based encoders** limit the damage from bubbles and metastability.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Comparator offset ≥ ½ LSB makes bubbles; a priority encoder turns bubbles into missing codes.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 25](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_25.svg)
KiCad source: `schematics/kicad/q13_25.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: transfer curve of a 3-bit flash ADC with comparator offsets, decoded by counting ones and by a priority encoder](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_25.png)

**Key points (from the simulation):**

- Trip points with offsets: **0.4, 0.8, 1.5, 1.3, 2.0, 2.55, 2.65 V** (C4 before C3).
- Priority encoder: code **3 missing**; ones-counter: code 3 present but only **0.20 V** wide.
- Code 6 only **0.10 V** wide (DNL −0.75 LSB).

## Topic reference — T13.5: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §13.6 | ADCs I: Parallel ("flash") encoder | 903 | Q13.21, Q13.23, Q13.25 |
| §13.6.1 | Modified flash encoders | 903–904 | Q13.21 |
| §13.6.2 | Driving flash, folding, and RF ADCs | 904–907 | Q13.22 |
| §13.6.3 | Undersampling flash-converter example | 907–908 | Q13.24 |
| §13.4 | Converter linearity – a closer look | 899–900 | Q13.25 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T13.6 SAR ADCs and Driving Them

## Question 26: Walk through how an 8-bit successive-approximation ADC (V_ref = 2.56 V) converts 1.234 V. How many clock cycles does it take?

* **Source & Skill Tag:** [1] §13.7 ADCs II: Successive approximation; §13.7.1 A simple SAR example | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A SAR ADC does a **binary search** with one comparator and a DAC. After the sample-and-hold captures the input, the SAR logic sets the MSB (DAC = half scale) and asks the comparator "is the input above the DAC?". If yes the bit stays, if no it's cleared; then the next bit is tried, and so on. N bits take **N comparisons** plus the acquisition time. In the simulation (10 mV per LSB) the DAC tries **1.28 V (b7 = 0), 0.64 V (1), 0.96 V (1), 1.12 V (1), 1.20 V (1), 1.24 V (0), 1.22 V (1), 1.23 V (1)** and ends at **123 = 01111011 = 1.230 V**, the largest code not above 1.234 V. Conversion takes 8 bit periods here (1 µs each), plus one for tracking. SAR converters are the workhorse from 8 to 18 bits and up to a few MS/s, with no pipeline latency: each result belongs to one sampling instant.

* **2. Step-by-Step Calculation:**
1. LSB: `2.56 V/256 = 10 mV`; target code `floor(1.234/0.01) = 123`.
2. b7: trial 128 → 1.28 V > 1.234 → 0. b6: trial 64 → 0.64 V < 1.234 → 1.
3. b5: 96 → 0.96 V → 1. b4: 112 → 1.12 V → 1. b3: 120 → 1.20 V → 1.
4. b2: 124 → 1.24 V > 1.234 → 0. b1: 122 → 1.22 V → 1. b0: 123 → 1.23 V → 1.
5. Result `0111 1011 = 64 + 32 + 16 + 8 + 2 + 1 = 123` (simulated 123).
6. Time: `N + acquisition = 8 + 1 = 9` bit periods; at 1 µs/bit that's about 100 kS/s with the 10-slot cycle used here.

* **3. Tricky Points Top Companies Ask:**
- **The DAC's accuracy is the ADC's accuracy:** INL/DNL of a SAR come from its internal (usually capacitive) DAC. A DNL error in the DAC becomes a missing code in the ADC.
- **A wrong early decision can't be undone:** if the input moves or the comparator is noisy during the MSB decision, the error persists (Q13.30). Some SARs add redundant bits to correct this.
- **The comparator must resolve ½ LSB within one bit period:** metastability limits speed at high resolution.
- **Charge-redistribution SARs** use the sampling capacitor array as the DAC: the input is sampled onto the same capacitors, so the input kickback and reference current are those of a switched-capacitor network (Q13.27, Q13.28).
- **Latency vs throughput:** a SAR's result is ready at the end of its own conversion, which makes it ideal for control loops and multiplexed channels; pipelined and delta-sigma converters have latency.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**SAR = twenty questions with a comparator: one bit per clock, MSB first.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 26](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_26.svg)
KiCad source: `schematics/kicad/q13_26.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: held input and DAC trial voltages during an 8-bit SAR conversion of 1.234 V, with each bit decision](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_26.png)

**Key points (from the simulation):**

- The sample-and-hold holds **1.2340 V** during the search.
- DAC trials 1.28, 0.64, 0.96, 1.12, 1.20, 1.24, 1.22, 1.23 V; decisions **0 1 1 1 1 0 1 1**.
- Result **123 = 01111011 = 1.230 V** after 8 bit periods.

## Question 27: A 12-bit SAR ADC with a 30 pF sampling capacitor and a 1 µs acquisition time reads a 2.0 V signal 125 LSB low when driven from a 10 kΩ source. Why, and what is the right way to drive it?

* **Source & Skill Tag:** [1] §13.7.2 Variations on successive approximation; §13.7.3 An A/D conversion example | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
At the start of every acquisition the SAR connects its (discharged) **30 pF sampling capacitor** to the input. Through 10 kΩ it charges with τ = 0.3 µs, so after 1 µs it is still **125 LSB low** (simulated). Putting **2.2 nF at the pin** as a charge reservoir helps the first instant, because the 30 pF now takes its charge from C1 (a 27 mV dip). But 10 kΩ can't refill C1 between conversions: 30 pF × 2 V every 10 µs is a 6 µA average current, so the pin itself sags by about 60 mV and the reading is still **80 LSB low**. The right driver is a **fast op-amp with a small series resistor (50 Ω) into the reservoir capacitor**: the 24 mV dip at each acquisition recovers within 1 µs and the error is **0.00 LSB**. The datasheet rules of thumb: C_reservoir ≥ 20 × C_sample, R small enough that R·C settles to ½ LSB within the acquisition time, and an amplifier that is stable with that capacitive load.

* **2. Step-by-Step Calculation:**
1. LSB: `3.3 V/4096 = 806 µV`; ½ LSB of 2.0 V needs settling to `ln(2.0 V/0.4 mV) ≈ 8.5 τ`.
2. 10 kΩ, no capacitor: `τ ≈ (10 k + 100 Ω) × 30 pF = 0.3 µs`; 1 µs = 3.3 τ → error `2 V × e^(−3.3) ≈ 74 mV` (≈ 92 LSB); with the 5 pF pin and the reset, simulated **125 LSB**.
3. With 2.2 nF: dip `2 V × 30 pF/2.23 nF = 27 mV`; average current `30 pF × 2 V × 100 kHz = 6 µA` → `6 µA × 10 kΩ = 60 mV` average sag (simulated pin minimum −67.6 mV, reading **80 LSB** low).
4. Op-amp + 50 Ω: `τ = 50 Ω × 2.23 nF = 0.11 µs`; 1 µs = 9 τ → error `24 mV × e^(−9) ≈ 3 µV` → **0.00 LSB** (simulated).

* **3. Tricky Points Top Companies Ask:**
- **The error depends on the previous sample** (or on whether the SAR resets its capacitor): it looks like crosstalk or a code-dependent gain error.
- **A bigger capacitor alone is not a fix** if the source is high-impedance: it just converts the transient error into a DC sag that depends on sample rate.
- **The op-amp sees a capacitive load:** the 50 Ω isolates it (Q13.9); choose an amplifier whose datasheet recommends this RC.
- **C0G/NP0 for the reservoir:** X7R capacitance changes with voltage and causes distortion.
- **Lower sample rates help high-impedance sources:** stretching the acquisition time (or converting less often) lets the source recharge the pin capacitor.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Reservoir C ≥ 20 × C_sample, small R, fast driver: settle to ½ LSB in the acquisition time.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 27](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_27.svg)
KiCad source: `schematics/kicad/q13_27.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: SAR sampling-capacitor voltage during acquisition for three drive circuits, and the pin voltage across six conversions](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_27.png)

**Key points (from the simulation):**

- 10 kΩ, no capacitor: sample capacitor still **125 LSB** low at the end of the 1 µs acquisition.
- 10 kΩ + 2.2 nF: pin sags conversion after conversion (minimum −67.6 mV); reading **80 LSB** low.
- Op-amp + 50 Ω + 2.2 nF: 24 mV dip, fully recovered: **0.00 LSB** error.

## Question 28: A 1 MS/s, 12-bit SAR uses its supply pin as the reference (2.5 V from a reference IC through about 5 Ω). Readings drift by about 1 LSB depending on how fast you convert. Why does the decoupling at that pin matter so much?

* **Source & Skill Tag:** [1] §13.7.3 An A/D conversion example (reference and decoupling); §13.7 ADCs II: Successive approximation | Power Electronics & BMS
* **1. Direct Answer:**
In a charge-redistribution SAR every bit trial switches part of the capacitor DAC to the reference, which pulls a **charge packet** from the reference pin (here about 11 pC per trial, 12 trials per conversion, about 130 µA at 1 MS/s). The reference source can't respond within a bit period, so the **local capacitor** supplies the charge. With only **100 nF** the pin dips by about a millivolt during every conversion and stays low throughout a burst: the last bit decisions see a reference **0.96 LSB low on the first conversion and 1.11 LSB low by the 20th**. A gain error that depends on throughput and on the codes. With **10 µF** right at the pin the dip per conversion is negligible (**−0.02 LSB** on the first conversion); the slow I·R drop of the 5 Ω source still builds up to **−0.36 LSB** over 20 µs, which a buffered, low-impedance reference (or force/sense) removes. Follow the datasheet's reference capacitor (often 10–47 µF, low ESR, close to the pin).

* **2. Step-by-Step Calculation:**
1. Charge per conversion: `12 × 11 pC ≈ 130 pC`; at 1 MS/s: average `130 µA`.
2. 100 nF: dip per conversion `130 pC/100 nF = 1.3 mV ≈ 2 LSB` at its worst; it recovers with `τ = 5 Ω × 100 nF = 0.5 µs`, so at the late bit decisions the error is about 1 LSB (simulated −0.96 to −1.11 LSB).
3. 10 µF: dip `130 pC/10 µF = 13 µV = 0.02 LSB` (simulated −0.02 LSB).
4. DC drop: `130 µA × 5 Ω = 0.65 mV ≈ 1.1 LSB`, reached with `τ = 5 Ω × 10 µF = 50 µs`; after 20 µs about a third of it: −0.36 LSB (simulated).
5. LSB: `2.5 V/4096 = 610 µV`.

* **3. Tricky Points Top Companies Ask:**
- **The reference current is code-dependent**, so the error is a non-linearity, not just a gain error, and it shows up as distortion with AC inputs.
- **ESR and ESL of the reference capacitor matter:** the pulses are nanoseconds long; place the capacitor with the shortest loop to the ADC's ground pin, plus a small ceramic in parallel.
- **Some references oscillate with large capacitive loads:** use a reference buffer specified for it, or an isolation resistor if the reference datasheet asks for one.
- **Burst vs continuous operation:** a system that converts in bursts sees a reference that droops at the start of each burst; discard the first samples or keep the converter running.
- **Supply-as-reference parts** (like the one drawn) make supply noise and droop direct gain errors; give them a clean, local LDO.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**The SAR reference pin is a charge-pulse load: big, low-ESR capacitor right at the pin.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 28](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_28.svg)
KiCad source: `schematics/kicad/q13_28.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: SAR reference-pin voltage during a burst of conversions with 100 nF and with 10 µF decoupling](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_28.png)

**Key points (from the simulation):**

- 100 nF: reference **−0.96 LSB** at the first conversion's last bit, **−1.11 LSB** by the 20th.
- 10 µF: **−0.02 LSB** at first; the I·R drop slowly builds to **−0.36 LSB** after 20 conversions.
- The pin recovers within a few µs after the burst with 100 nF, but needs about 50 µs with 10 µF.

## Question 29: An MCU scans two sensors (3.0 V and 0.5 V, each through a 50 kΩ source) with its internal ADC at the shortest sample time. Channel 2 reads 1.0 V and channel 1 reads 2.3 V; read alone, each is correct. What's wrong?

* **Source & Skill Tag:** [1] §13.7.2 Variations on successive approximation (input multiplexer and sampling) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The MCU's ADC has **one sampling capacitor (here 15 pF) behind a multiplexer** (here 2 kΩ). It keeps the voltage of the previously converted channel. When the mux switches to the other channel, the capacitor must recharge through the sensor's **50 kΩ** within the sample time, and τ = 52 kΩ × 15 pF = 0.78 µs. With **1 µs** of sampling it gets only part of the way: channel 2 (0.5 V) reads **1.00–1.04 V (+620 to +670 LSB)** and channel 1 (3.0 V) reads **2.30–2.44 V**. Each channel drags the other: classic multiplexer "memory" crosstalk. Fixes: **lengthen the sample time** to at least 10 τ (with **10 µs** both read within **0.7 LSB**), add a **100 nF capacitor at each pin** as a charge reservoir (within 0.9 LSB at 1 µs, but only for slowly varying signals), buffer the sources, or convert each channel twice and discard the first result.

* **2. Step-by-Step Calculation:**
1. `τ = (50 kΩ + 2 kΩ) × 15 pF = 0.78 µs`; ½ LSB at 12 bits needs about `ln(2.5 V/0.4 mV) ≈ 8.7 τ ≈ 7 µs`.
2. 1 µs = 1.3 τ: the capacitor covers `1 − e^(−1.3) = 72 %` of the 2.5 V step: from 3.0 V it falls only to about 1.2 V; the simulated readings settle to a balance of 1.00–1.04 V and 2.30–2.44 V after a few scans.
3. Errors: `(1.041 − 0.5)/0.806 mV ≈ +672 LSB`, `(2.304 − 3.0)/0.806 mV ≈ −864 LSB` (simulated).
4. 10 µs = 12.8 τ: residual `2.5 V × e^(−12.8) ≈ 7 µV` → simulated within 0.7 LSB.
5. With 100 nF at the pin: charge sharing `2.5 V × 15 pF/100 nF = 0.4 mV ≈ 0.5 LSB` per switch (simulated ≤ 0.9 LSB), restored later through 50 kΩ (τ = 5 ms).

* **3. Tricky Points Top Companies Ask:**
- **"Max source impedance" in the MCU datasheet** is given for a specific sample time; check the table, not just the headline figure.
- **The error depends on scan order:** swapping channels or adding a grounded dummy channel changes it, a quick way to diagnose.
- **The reservoir capacitor makes the input slow:** 100 nF with 50 kΩ is a 5 ms filter; fine for temperature, wrong for audio.
- **Internal channels (temperature sensor, bandgap) need long sample times too:** their effective source impedance is high.
- **Pin leakage and the S/H capacitor both load very high source impedances (MΩ dividers):** buffer with an op-amp.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**The sample capacitor remembers the last channel: sample for ≥ 10·R_source·C_sample, or add a reservoir C.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 29](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_29.svg)
KiCad source: `schematics/kicad/q13_29.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: MCU ADC sampling capacitor while scanning a 3.0 V and a 0.5 V channel through 50 kΩ, for three sample-time/pin-capacitor options](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_29.png)

**Key points (from the simulation):**

- 1 µs sample time: ch1 reads **2.30 / 2.44 V**, ch2 **1.00 / 1.04 V** (hundreds of LSB of crosstalk).
- 10 µs sample time: **2.999 V and 0.501 V** (within 0.7 LSB).
- 1 µs + 100 nF at each pin: **3.000 V and 0.500 V** (within 0.9 LSB).

## Question 30: Someone saves a part by driving a SAR comparator straight from a 1 kHz signal, without a sample-and-hold. What happens to the codes?

* **Source & Skill Tag:** [1] §13.7.1 A simple SAR example; §13.7 ADCs II: Successive approximation | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The binary search assumes the input is **constant** for the whole conversion. Without a hold, the comparator compares each DAC trial with a *different* input value. If the signal moves by more than about ½ LSB during the 8 µs search, an early decision (made on an older value) is wrong and the later bits can't fix it. In the simulation (8-bit, 10 mV LSB, 1 kHz sine of 1.2 V amplitude) the codes **with a sample-and-hold are within ±1 LSB** of the input at the sampling instant, while **without it the errors reach 6 LSB** (3.7 LSB rms), largest where the sine is steepest. The maximum input slope × conversion time = 6 LSB, exactly the error seen. The fix is a sample-and-hold (built into nearly every SAR ADC today), or a bandwidth limit so that `dV/dt × t_conv < ½ LSB`.

* **2. Step-by-Step Calculation:**
1. Maximum slope: `2π f A = 2π × 1 kHz × 1.2 V = 7.5 V/ms`.
2. Change during the 8 µs search: `7.5 V/ms × 8 µs = 60 mV = 6 LSB` (simulated maximum 6.03 LSB).
3. Without hold: code error up to **6 LSB** (simulated), rms 3.67 LSB.
4. With hold (10 pF, 20 Ω switch): error **−1 to +1 LSB** (rounding of the reference instant).
5. Maximum frequency without a hold for ½ LSB error: `f < (½ LSB)/(2π A t_conv) = 5 mV/(2π × 1.2 V × 8 µs) ≈ 83 Hz`.

* **3. Tricky Points Top Companies Ask:**
- **Aperture time and jitter** are the S/H's equivalents: a fast input demands a short, stable sampling instant.
- **Sign of the error follows the slope:** rising inputs read high, falling inputs low — a phase-dependent error that looks like distortion.
- **Integrating ADCs don't need a hold** (they average), but SAR and flash ADCs do.
- **Redundant SAR architectures** (extra bits, non-binary weights) can correct early wrong decisions caused by noise or settling.
- **An anti-alias filter doesn't replace the hold:** even in-band signals change during the conversion.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**SAR without a hold: error = slope × conversion time.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 30](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_30.svg)
KiCad source: `schematics/kicad/q13_30.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 8-bit SAR codes for a 1 kHz sine with and without a sample-and-hold, and the code errors](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_30.png)

**Key points (from the simulation):**

- With sample-and-hold: code errors **−1 to +1 LSB**.
- Without: errors up to **6 LSB** (3.7 LSB rms), largest at the steepest part of the sine.
- Expected from slope × time: 7.5 V/ms × 8 µs = 60 mV = 6 LSB.

## Topic reference — T13.6: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §13.7 | ADCs II: Successive approximation | 908–909 | Q13.26, Q13.28, Q13.30 |
| §13.7.1 | A simple SAR example | 909 | Q13.26, Q13.30 |
| §13.7.2 | Variations on successive approximation | 909–910 | Q13.27, Q13.29 |
| §13.7.3 | An A/D conversion example | 910–912 | Q13.27, Q13.28 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T13.7 Integrating ADCs: V-to-F, Single- and Dual-Slope

## Question 31: Explain the dual-slope ADC. Why doesn't its accuracy depend on the integrator's R and C, or on the clock frequency?

* **Source & Skill Tag:** [1] §13.8.4 Dual-slope integration (Fig. 13.43); §13.8.3 Integrating converters | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A dual-slope converter integrates the input for a **fixed time** (run-up, here 20 ms = a fixed number of clock counts), then switches the integrator to a **reference of opposite polarity** and counts the clock until the output returns to zero (run-down). The run-up reaches `V_in·T_up/RC`, and the run-down removes it at `V_ref/RC`, so `t_down = T_up × V_in/V_ref`: **R and C cancel**, and because both times are counted with the same clock, the clock frequency cancels too. In the simulation, the integrator with 100 nF peaks at −2.47 V and the one with C 20 % low (80 nF) peaks at −3.09 V, yet both return to zero after **12.3415 ms**, giving **V_in = 2 V × 12.3415/20 = 1.2341 V** (12,341 counts at 1 MHz) for a 1.234 V input. Only the reference, the comparator, and the capacitor's dielectric quality (Q13.34) set the accuracy, which is why DMMs use integrating converters.

* **2. Step-by-Step Calculation:**
1. Run-up slope: `V_in/RC = 1.234 V/10 ms = 123.4 V/s` → after 20 ms: `−2.468 V` (simulated −2.468 V). With 80 nF: `−3.085 V` (simulated).
2. Run-down slope: `V_ref/RC = 2 V/10 ms = 200 V/s` → time to zero: `2.468/200 = 12.34 ms`; with 80 nF: `3.085/250 = 12.34 ms`.
3. General: `t_down = T_up × V_in/V_ref = 20 ms × 1.234/2 = 12.34 ms` (simulated 12.3415 ms in both).
4. Counts at 1 MHz: 20,000 for run-up, 12,341 for run-down → 4½-digit resolution in one 32 ms conversion.
5. If the clock drifts by 1 %, both counts change by 1 % and the ratio doesn't.

* **3. Tricky Points Top Companies Ask:**
- **Integrator must not saturate:** choose RC so the full-scale run-up stays inside the op-amp's swing (here ±5 V rails, −2.5 V peak at 1.25 V input).
- **Comparator delay and offset** cause a fixed error, removed in practice by an auto-zero phase.
- **Speed is the price:** tens of ms per conversion, fine for meters and temperature, useless for signals.
- **Bipolar inputs** need a reference of either polarity (or the run-down polarity chosen from the integrator output sign).
- **Leakage of the switches and op-amp bias current** integrate too; precision designs use low-leakage switches (§13.8.5).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Up with V_in for a fixed time, down with V_ref until zero: the ratio of times is V_in/V_ref, R, C and clock cancel.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 31](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_31.svg)
KiCad source: `schematics/kicad/q13_31.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: dual-slope integrator output for 1.234 V with C = 100 nF and 80 nF](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_31.png)

**Key points (from the simulation):**

- Run-up peaks: **−2.468 V** (100 nF) and **−3.085 V** (80 nF).
- Both return to zero after **12.3415 ms** of run-down.
- Result **1.2341 V** (12,341 counts) for a 1.234 V input, independent of C.

## Question 32: A bench meter reading a 1.000 V signal with 0.2 V of 50 Hz hum on it still shows 1.0000 V. How does an integrating ADC reject hum, and what happens if the integration time is wrong?

* **Source & Skill Tag:** [1] §13.8.4 Dual-slope integration (power-line rejection) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
An integrating ADC measures the **average** of its input over the integration time. A sine averages to exactly zero over a **whole number of its periods**, so if the run-up lasts one line cycle (**20 ms at 50 Hz**, 16.67 ms at 60 Hz, or 100 ms for both), the hum disappears completely: the simulated 20 ms average is **1.0000 V**. With a **15 ms** integration the hum doesn't cancel: the simulated reading is **1.0051 V**, and depending on the hum's phase at the start the error can be anywhere within **±58 mV**, so the readings wander. The integrator's transfer function has nulls at every multiple of 1/T, which is why meters specify "normal-mode rejection" of 60 dB or more at 50/60 Hz. Mains-synchronised timing (or a PLL locked to the line, Q13.50) keeps the nulls on the actual line frequency.

* **2. Step-by-Step Calculation:**
1. Average over T: `V̄ = (1/T) ∫ v(t) dt`; for the hum term `(A/T) ∫ sin(ωt + φ) dt`.
2. T = 20 ms = one period: the integral is 0 → **1.0000 V** (simulated 1.00000 V).
3. T = 15 ms: `A/(ωT) × [cos φ − cos(ωT + φ)]`, with `A = 0.2 V`, `ωT = 3π/2`: maximum `0.2 × √2/(2π × 50 × 0.015) ≈ 0.06 V` (simulated range ±58 mV; with the phase used, +5.1 mV).
4. Response at f: `|H(f)| = |sin(πfT)/(πfT)|` → nulls at f = 1/T, 2/T, …
5. Line frequency drift of 1 % (50.5 Hz) with T = 20 ms leaves `|sinc|` ≈ 1 % → −40 dB, hence mains-locked clocks in good meters.

* **3. Tricky Points Top Companies Ask:**
- **Choose T as a multiple of both 20 ms and 16.67 ms (100 ms)** for a product sold worldwide, or measure the line frequency.
- **Common-mode vs normal-mode:** hum between the inputs is rejected by integration; hum common to both inputs must be rejected by the input stage (CMRR) first, or it converts to normal mode.
- **Large hum still matters:** the integrator must not clip on the hum peaks.
- **Delta-sigma converters** offer the same trick with sinc filters whose notches are placed at 50/60 Hz (T13.8).
- **SAR + averaging** gives the same rejection only if the averaging window is a whole number of line cycles.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Integrate for whole line cycles and hum averages to zero.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 32](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_32.svg)
KiCad source: `schematics/kicad/q13_32.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 1 V input with 0.2 V of 50 Hz hum, and the integrator's running average against integration time](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_32.png)

**Key points (from the simulation):**

- Input: 1.000 V + 0.2 V of 50 Hz hum (0.8–1.2 V).
- Integrated for 20 ms: **1.0000 V**; for 15 ms: **1.0051 V**.
- Over all hum phases, a 15 ms window can be off by up to **±58 mV**.

## Question 33: How does a voltage-to-frequency converter work, and why is a VFC with an integrator reset less linear at high frequency than a charge-balance VFC?

* **Source & Skill Tag:** [1] §13.8.1 Voltage-to-frequency conversion | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The input drives a current `V_in/R` into an integrator; when the ramp reaches a threshold (here −2.5 V) a comparator (with hysteresis) fires and a switch resets the capacitor, and the cycle repeats. The ramp time is `R·C·2.5 V/V_in`, so the **frequency is proportional to V_in**: ideally **4000 Hz/V** for 10 kΩ and 10 nF. The simulated converter gives **2003, 3996 and 7950 Hz** for 0.5, 1 and 2 V (+0.14 %, −0.11 %, −0.62 %). The error grows with frequency because the **reset takes a fixed time** (~1 µs here) during which input charge is not counted, which compresses the top of the range. A **charge-balance VFC** instead removes a precise charge packet while the integrator keeps integrating, so no input is lost and linearity reaches 0.01 %. VFCs are attractive for isolation (send a pulse train across an optocoupler) and for integrating converters (count pulses over a gate time).

* **2. Step-by-Step Calculation:**
1. Ramp slope: `V_in/(R C) = 1 V/(10 kΩ × 10 nF) = 10 V/ms`.
2. Time to −2.5 V: `2.5/10 = 0.25 ms` → `f = 4000 Hz` at 1 V (simulated 3996 Hz).
3. With a reset time t_r: `f = 1/(R C V_th/V_in + t_r)`; at 2 V: `1/(125 µs + ~1 µs) ≈ 7937 Hz` → about −0.8 % (simulated −0.62 %, the hysteresis off-point at −0.05 V shortens the ramp slightly and partly offsets it).
4. At 0.5 V the reset is a small fraction of a 500 µs period → +0.14 %.
5. Charge balance: each output pulse removes `Q = I_ref × t_pulse`; `f = V_in/(R × Q)` with no dead time.

* **3. Tricky Points Top Companies Ask:**
- **Resolution comes from the gate time:** counting for 100 ms at 4 kHz/V gives 400 counts per volt; long gates give many digits but slow updates.
- **Integrating by nature:** a VFC plus counter averages over the gate time and rejects noise and hum like a dual-slope converter.
- **Capacitor quality and comparator delay** set the accuracy; temperature drift of R and C changes the scale factor (unlike dual-slope).
- **Isolation:** the VFC output is digital pulses, easy to send through an optocoupler or a fibre without analog error.
- **Low-frequency end:** at very small inputs the period becomes long and leakage currents dominate.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**VFC: f = V_in/(R C V_th) — every microsecond of reset is input you didn't count.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 33](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_33.svg)
KiCad source: `schematics/kicad/q13_33.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: VFC integrator sawtooth as the input steps 0.5 → 1 → 2 V, and output frequency against input](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_33.png)

**Key points (from the simulation):**

- Sawtooth between 0 and −2.5 V; the frequency doubles with each input step.
- Output **2003 / 3996 / 7950 Hz** for 0.5 / 1 / 2 V (ideal 2000 / 4000 / 8000 Hz).
- Error **−0.62 %** at 2 V from the fixed reset time.

## Question 34: A dual-slope meter reads 1.000 V correctly after a 1 V reading, but 0.994 V right after a −1.6 V reading. The integrating capacitor is a cheap ceramic. Explain.

* **Source & Skill Tag:** [1] §13.8.4 Dual-slope integration (capacitor requirements); §13.8.5 Analog switches in conversion applications | Lab Debugging & Bring-Up
* **1. Direct Answer:**
This is **dielectric absorption** (DA): a real dielectric doesn't release all its charge at once. Part of it is stored in slow internal "branches" (modelled here as 2 MΩ–1 nF and 20 MΩ–0.5 nF across the 100 nF capacitor, about 1.5 % absorption with 2–10 ms time constants). After a large reading of the opposite polarity, the reset discharges the main capacitance but the branches still hold charge, which leaks back during the next conversion. The run-down then ends early: the simulated lossy capacitor crosses zero **60 µs early** and reads **0.9940 V** (−6.0 mV) instead of 1.0000 V. With a **polypropylene**-class capacitor (about 0.03 % DA) the error is **−0.11 mV**. Integrating ADCs, sample-and-holds and peak detectors need low-DA dielectrics: polypropylene, polystyrene, PTFE or C0G ceramic. The error depends on the previous reading, so it's often reported as "hysteresis" or "settling".

* **2. Step-by-Step Calculation:**
1. DA model: branch capacitance `1 nF + 0.5 nF = 1.5 % of 100 nF`, τ = `2 MΩ × 1 nF = 2 ms` and `20 MΩ × 0.5 nF = 10 ms`.
2. Previous conversion: −1.6 V for 20 ms charges C1 to +3.2 V, and the branches partly to that voltage.
3. The 10 ms reset shorts C1 but the branches drain only through their own resistors: they keep part of their charge.
4. During the next run-up/run-down that charge returns, shifting the integrator by a few mV: zero crossing 60 µs early → `2 V × 60 µs/20 ms = 6 mV` (simulated −5.97 mV).
5. Polypropylene (DA ≈ 0.03 %, branches 50× smaller): about 50× less → simulated −0.11 mV.

* **3. Tricky Points Top Companies Ask:**
- **DA is a datasheet number** (percent recovery voltage after a 1-minute charge and 5-second short): X7R/polyester 0.5–2.5 %, polypropylene 0.01–0.05 %, PTFE and C0G < 0.01 %.
- **The error depends on the history**, not the present input: check by alternating large positive and small negative inputs.
- **Auto-zero cycles** that short the capacitor longer reduce it but cost conversion time.
- **Sample-and-hold droop and "memory"** in S/H circuits come from the same effect (and from leakage).
- **Board leakage and the switches' charge injection** add similar small errors; low-leakage switches and guard rings help (§13.8.5).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A capacitor remembers its past: use polypropylene or C0G where charge must come back exactly.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 34](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_34.svg)
KiCad source: `schematics/kicad/q13_34.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: dual-slope integrator after an opposite-polarity reading, with a lossy dielectric, polypropylene and an ideal capacitor, plus a zoom on the zero crossing](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_34.png)

**Key points (from the simulation):**

- Ideal capacitor: **1.0000 V**.
- Lossy dielectric (≈1.5 % DA): **0.9940 V**, zero crossing **60 µs early**.
- Polypropylene (≈0.03 % DA): **0.9999 V** (−0.11 mV).

## Question 35: A battery pack's MCU has no ADC channel free. How can it measure an NTC thermistor with just two GPIOs, a capacitor and a comparator (or a Schmitt input), and why is the result independent of VDD?

* **Source & Skill Tag:** [1] §13.8.2 Single-slope integration; §13.8.1 Voltage-to-frequency conversion (time-based conversion) | Power Electronics & BMS
* **1. Direct Answer:**
This is a **single-slope / RC-timing** converter. Discharge the capacitor, then charge it from one GPIO through a **precision reference resistor** and time how long the voltage takes to reach the comparator threshold; repeat through the **NTC** from the other GPIO. With a threshold that is a fixed fraction of VDD (a comparator referenced to a divider of VDD, or a Schmitt input), `t = R·C·ln(1/(1 − k))`, so both times are proportional to R with the same constant, and `R_NTC = R_ref × t_NTC/t_ref`. VDD, C and the threshold all cancel. In the simulation (100 nF, 50 % threshold) the reference and the 25 °C NTC (10 kΩ) both take **693.2 µs**, the 45 °C NTC (4.4 kΩ) takes **305.0 µs**, at VDD = 3.3 V **and** 3.0 V, giving **R_NTC = 4400 Ω**. If the threshold were a fixed 1.65 V instead, the 45 °C time at VDD = 3.0 V would grow to 351 µs: an absolute-time method would be 15 % off, but the ratio method still works as long as both times are measured under the same conditions.

* **2. Step-by-Step Calculation:**
1. Charge curve: `v(t) = VDD(1 − e^(−t/RC))`; threshold `k·VDD` → `t = RC ln(1/(1 − k))`.
2. k = 0.5: `t = 0.693 RC`. Reference 10 k × 100 nF: `0.693 ms` (simulated 693.2 µs).
3. NTC 4.4 k: `0.693 × 4.4 k × 100 nF = 305 µs` (simulated 305.0 µs).
4. Ratio: `R = 10 k × 305.0/693.2 = 4400 Ω` (simulated 4400.5 Ω), at either VDD.
5. Resolution: with a 16 MHz timer, 1 count = 62.5 ns on ~300–700 µs → better than 0.02 %, i.e. about 0.005 °C of NTC change (the NTC's own tolerance dominates).

* **3. Tricky Points Top Companies Ask:**
- **Use a C0G or film capacitor:** X7R capacitance changes with voltage and temperature; it cancels in the ratio only if both measurements happen close together.
- **Pin output resistance (25–50 Ω) adds to R:** small compared with 10 kΩ but not negligible for 0.1 % work; keep R ≫ R_pin.
- **Comparator input leakage and Schmitt threshold drift** must be the same for both measurements — it cancels.
- **Discharge completely between measurements** (hold the cap pin low long enough, ≥ 5 R_pin·C).
- **Battery-pack wiring:** an NTC on long wires picks up noise; average several conversions and keep the measurement short compared with any switching activity.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Time two RC charges to the same fraction of VDD: R_x = R_ref × t_x/t_ref.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 35](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_35.svg)
KiCad source: `schematics/kicad/q13_35.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: capacitor charging through the 10 kΩ reference and through the NTC at 25 °C and 45 °C, at VDD 3.3 V and 3.0 V](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_35.png)

**Key points (from the simulation):**

- Time to 50 % of VDD: reference **693.2 µs**, NTC 25 °C **693.2 µs**, NTC 45 °C **305.0 µs**.
- Identical times at VDD = 3.3 V and 3.0 V: **R_NTC = 4400 Ω** either way.
- A fixed 1.65 V threshold at 3.0 V would stretch the 45 °C time to 351 µs.

## Topic reference — T13.7: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §13.8.1 | Voltage-to-frequency conversion | 912–914 | Q13.33, Q13.35 |
| §13.8.2 | Single-slope integration | 914 | Q13.35 |
| §13.8.3 | Integrating converters | 914 | Q13.31 |
| §13.8.4 | Dual-slope integration | 914–916 | Q13.31, Q13.32, Q13.34 |
| §13.8.5 | Analog switches in conversion applications | 916–918 | Q13.34 |
| §13.8.6 | Designs by the masters: Agilent's high-precision integrating ADC | 918–922 | background |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T13.8 Delta-Sigma ADCs and DACs: Oversampling, Noise Shaping and Idle Tones

## Question 36: How does a first-order delta-sigma modulator turn a DC voltage into a bit stream? What is the density of ones for 0.3 V with a ±1 V reference?

* **Source & Skill Tag:** [1] §13.9.1 A simple delta–sigma for our suntan monitor; §13.9.4 The ΔΣ process | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The modulator is a feedback loop: an **integrator** sums the input and a **1-bit DAC** output (±V_ref), a **clocked comparator** looks at the integrator's sign once per clock and sets the DAC to oppose it. Because the integrator can't run away, the *average* DAC output must equal −V_in, so the fraction of clocks in which the DAC sits at −V_ref (bit = 1) is **(1 + V_in/V_ref)/2**. For 0.3 V and ±1 V that's **0.65**. In the simulation (1 MHz clock, R = 10 kΩ, C = 1 nF) the integrator saw-tooths within about ±0.1 V and bits 21–40 read **11011011011010110110: 13 ones in 20 → 0.30 V**; over the full run the density is 0.6500 (V_in ≈ 0.300 V). Resolution comes from averaging many bits: a digital decimation filter (in the simplest case a counter) turns the bit stream into a multi-bit number at a lower rate.

* **2. Step-by-Step Calculation:**
1. Balance: mean current into the integrator = 0 → `V_in/R + mean(V_DAC)/R = 0` → `mean(V_DAC) = −0.3 V`.
2. `p(−V_ref) − (1 − p)V_ref = −0.3` → `p = (1 + 0.3)/2 = 0.65`.
3. Integrator steps: with the DAC at −1 V the net current is `(0.3 − 1) V/10 kΩ = −70 µA`; per 1 µs clock `ΔV = 70 µA × 1 µs/1 nF = 70 mV`; with +1 V it's `+130 mV` (the simulated saw-tooth: steps of 0.07 and 0.13 V).
4. 20 bits: `13/20 = 0.65 → V_in = (2 × 0.65 − 1) × 1 V = 0.30 V`; resolution of a 20-bit average is `2 V/20 = 0.1 V`; N bits of averaging give roughly log2(N) bits for a first-order loop (better with noise shaping, Q13.37).

* **3. Tricky Points Top Companies Ask:**
- **The 1-bit DAC is inherently linear:** two levels define a straight line, which is why ΔΣ converters reach 20–24 bits without trimmed resistors.
- **The analog parts only need to be good, not precise:** the integrator's R and C don't set the gain (V_ref does), just the swing.
- **Latency:** each output word is a filtered average of many bits: results lag the input (see Q13.39), which matters in control loops.
- **Input range:** the modulator is stable only for |V_in| < V_ref (minus a margin for higher-order loops).
- **ΔΣ DACs** use the same idea in reverse: a digital modulator makes a 1-bit (or few-bit) stream and an analog low-pass filter averages it.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**The loop keeps the integrator at zero, so the bits' average equals the input: density = (1 + V_in/V_ref)/2.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 36](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_36.svg)
KiCad source: `schematics/kicad/q13_36.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: integrator voltage and bit stream of a first-order delta-sigma modulator with 0.3 V input](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_36.png)

**Key points (from the simulation):**

- Integrator: a saw-tooth within about ±0.1 V, steps of 70 mV down and 130 mV up per clock.
- Bits 21–40: **13 ones in 20 = 0.65 → 0.30 V**.
- Density over the whole run: **0.6500**, i.e. V_in ≈ **0.300 V**.

## Question 37: Why does a delta-sigma converter with a 1-bit quantizer reach far more than 1 bit of resolution? Explain oversampling and noise shaping with a spectrum.

* **Source & Skill Tag:** [1] §13.9.5 An aside: "noise shaping"; §13.9.6 The bottom line; §13.9.7 A simulation | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Two effects work together. **Oversampling** spreads the quantization noise over 0…f_s/2 (here 128 kHz) while the signal needs only a small band (here 0–4 kHz, an oversampling ratio of 32), so the in-band part is small. **Noise shaping**: in the loop the integrator acts as a low-pass for the signal but as a **high-pass for the quantization error**, so most of the noise is pushed to high frequencies (+20 dB/decade for a first-order loop), where the digital decimation filter removes it. In the simulation a 1 kHz, 0.5 V sine sampled at 256 kHz gives an in-band SNR of only **9 dB with a plain 1-bit quantizer** (its error is all harmonics and lies partly in-band), but **30 dB with the first-order ΔΣ loop**, whose noise visibly rises with frequency. Second- and higher-order loops shape harder (+40, +60 dB/decade) and reach 16–24 bits at modest oversampling ratios.

* **2. Step-by-Step Calculation:**
1. Oversampling ratio: `OSR = f_s/(2 f_B) = 256 kHz/8 kHz = 32`.
2. Plain oversampling (no shaping) improves SNR by `10 log(OSR) = 15 dB` (½ bit per octave).
3. First-order shaping: in-band noise falls by `30 log(OSR) − 5.2 dB ≈ 40 dB` (1.5 bits per octave); second order: `50 log(OSR) − 12.9 dB`.
4. Simulated: 9 dB (plain 1-bit) → 30 dB (first-order ΔΣ) in 0–4 kHz with a half-scale signal: a 21 dB gain. The textbook figure is higher because a first-order loop with a coherent 1-bit quantizer produces tonal patterns that leak into the band.
5. Doubling f_s to 512 kHz would add about 9 dB for this loop.

* **3. Tricky Points Top Companies Ask:**
- **The spectrum above the band is huge:** the raw bit stream carries noise at −20 dBFS near f_s/2; the decimation filter must reject it by > 100 dB for 16 bits.
- **Order vs stability:** loops above second order can become unstable with large inputs; commercial modulators limit the input to about 0.8 × V_ref.
- **Clock jitter in ΔΣ DACs** turns shaped high-frequency noise into in-band noise; continuous-time ΔΣ ADCs are similarly jitter-sensitive.
- **Anti-alias filter is easy:** the input is sampled at f_s, so a single RC at a few times the signal band is often enough (alias bands start near f_s).
- **Multi-bit quantizers** reduce the shaped noise but need a linear multi-bit DAC (dynamic element matching).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Oversample to spread the noise, shape it out of the band, filter it away.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 37](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_37.svg)
KiCad source: `schematics/kicad/q13_37.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: spectra of the bit stream for a 1 kHz sine, first-order delta-sigma vs plain 1-bit quantizer](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_37.png)

**Key points (from the simulation):**

- Plain 1-bit quantizer: strong odd harmonics, in-band SNR **9 dB**.
- First-order ΔΣ: in-band SNR **30 dB**; noise floor rising towards f_s/2.
- The signal band (0–4 kHz) is only 1/32 of the spectrum: everything above it is removed by decimation.

## Question 38: A first-order delta-sigma audio ADC with a small DC offset at its input produces a faint whistle in the recording. What is an idle tone and how is it suppressed?

* **Source & Skill Tag:** [1] §13.9.10 Idle tones; §13.9.9 Pros and cons of ΔΣ oversampling | Lab Debugging & Bring-Up
* **1. Direct Answer:**
A first-order loop with a constant input settles into a **periodic bit pattern** whose repetition rate depends on the input. With 10 mV of a ±1 V range the pattern is almost 1010… with an extra 1 slipped in regularly, and that slip rate is a tone: in the simulation (f_s = 256 kHz) the spectrum shows an **idle tone at 2.56 kHz at −40 dBFS** (f_s × V_in/V_ref), with harmonics at multiples of 1.28 kHz — right in the audio band, and it moves with the offset, so it "whistles". Adding a small **dither** (here ±0.3 V uniform noise at the quantizer input, inside the loop so it is noise-shaped) breaks the periodicity: the lines turn into a smooth noise floor about 20 dB lower than the tone near 2.5 kHz. Higher-order loops (and multi-bit quantizers) make idle tones much weaker; commercial audio converters use both plus dither.

* **2. Step-by-Step Calculation:**
1. Density for 10 mV: `p = (1 + 0.01)/2 = 0.505` (simulated 0.5049 / 0.5050).
2. The pattern 1010… has density 0.5; to reach 0.505 the loop has to slip in extra ones, and the pattern repeats at about `f_s × V_in/V_ref = 256 kHz × 0.01 = 2.56 kHz` (simulated 2562 Hz).
3. Tone level: −40 dBFS — audible in a quiet passage of 16-bit audio (noise floor about −98 dBFS).
4. Dither of ±0.3 V at the comparator (the integrator steps about 0.39 V per clock here) randomises the decisions; its own noise is shaped like quantization noise.

* **3. Tricky Points Top Companies Ask:**
- **Idle tones are input-dependent:** they move with DC offset and temperature, so they appear as wandering whistles that are hard to reproduce on the bench.
- **Test with tiny DC and very-low-level inputs**, not just full-scale sines: an FFT of a −90 dBFS input shows tones a THD test misses.
- **Dither costs a little SNR** but makes the error random and signal-independent, which ears (and control loops) prefer.
- **Tones can alias down:** tones near f_s/2 can fold into the band if the decimation filter's stopband is weak.
- **DACs have the same issue:** ΔΣ DAC modulators also use dither and higher-order loops.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Constant input + simple loop = periodic pattern = tone. Add dither, raise the order.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 38](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_38.svg)
KiCad source: `schematics/kicad/q13_38.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: bit-stream spectra of a first-order delta-sigma modulator with 10 mV DC input, without and with dither](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_38.png)

**Key points (from the simulation):**

- No dither: idle tone at **2.56 kHz, −40 dBFS**, plus harmonics at multiples of 1.28 kHz.
- With ±0.3 V dither: no lines, a smooth noise-shaped floor (about −60 dBFS per bin near 2.5 kHz).
- Average density unchanged (0.505): dither doesn't change the DC result.

## Question 39: A battery management system measures pack current with a delta-sigma ADC (sinc3 filter, 1 kHz output rate). After a load step from 0.5 A to 2.5 A, the first readings are wrong. Why, and what do you do about it?

* **Source & Skill Tag:** [1] §13.9.11 Some delta–sigma application examples; §13.10.1 Delta–sigma and the competition (latency) | Power Electronics & BMS
* **1. Direct Answer:**
The modulator's bits are turned into numbers by a **decimation filter**; the common **sinc3** filter is three cascaded N-sample averages (here N = 256 at 256 kHz → 1 kHz output). Its impulse response is 3N samples long, so an output word depends on the last **3 output periods** of input. After the step at 5.3 ms the simulated sinc3 readings (0.1 V = 0.5 A, 0.5 V = 2.5 A on the shunt amplifier) are **0.121 V and 0.353 V** (partial), and only the **third** output after the step is settled (**0.493 V**). A sinc1 filter settles within one output (0.367 V partial, then 0.500 V) but has much less rejection of noise and aliases. For coulomb counting this doesn't matter (the integral of the readings is still right), but for overcurrent decisions or multiplexed channels you must **discard the first 2–3 outputs** after a step or channel change, use the converter's "single-cycle settling" mode, or use a faster (SAR) path for protection.

* **2. Step-by-Step Calculation:**
1. Output rate: `256 kHz/256 = 1 kHz` → 1 ms per output.
2. sinc3 length: `3 × 256 = 768` bits = 3 ms of memory → full settling 3 outputs after the step.
3. Step at 5.3 ms: output at 6 ms sees 0.7 ms of new input weighted by the start of the sinc3 window → 0.121 V; at 7 ms → 0.353 V; at 8 ms → 0.493 V (simulated).
4. sinc1 (one average): output at 6 ms = `0.1 + 0.4 × 0.7 = 0.38 V` (simulated 0.367 V), settled at 7 ms.
5. Notch frequencies of sinc^k with a 1 ms window: 1 kHz and its multiples; a 20 ms window would put notches on 50 Hz.

* **3. Tricky Points Top Companies Ask:**
- **Multiplexed ΔΣ ADCs** waste 2–3 conversions per channel switch; datasheets quote an "effective" channel rate much lower than the output data rate.
- **Coulomb counting tolerates latency** but not offset: the shunt amplifier's offset integrates into a large charge error over days; calibrate offset with zero current.
- **Separate fast protection:** use a comparator or SAR for short-circuit detection (Q13.23) and the ΔΣ for accurate energy/charge.
- **Choose the decimation filter for the line frequency:** a 20 ms or 100 ms output period puts notches on 50/60 Hz ripple from chargers.
- **Group delay** of linear-phase decimation filters is half their length: 1.5 ms here; time-stamp readings accordingly.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**sinc^k settles in k output periods: throw away the first k − 1 after any step.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 39](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_39.svg)
KiCad source: `schematics/kicad/q13_39.kicad_sch`

* **6. Circuit Waveform:** ![Simscape + digital filter: decimated outputs of a delta-sigma ADC after a current step, sinc3 and sinc1](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_39.png)

**Key points (from the simulation):**

- Before the step: **0.099 V** (0.5 A) from both filters.
- sinc3 after the step at 5.3 ms: **0.121 V, 0.353 V, then 0.493 V** — settled on the third output.
- sinc1: 0.367 V, then **0.500 V** — faster, but noisier and with weaker rejection.

## Question 40: A sensor is filtered with 10 kΩ + 10 nF in front of an unbuffered delta-sigma ADC and reads about 5 % low, although every component is fine. What's going on?

* **Source & Skill Tag:** [1] §13.9.11 Some delta–sigma application examples (input structure); §13.9.9 Pros and cons of ΔΣ oversampling | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
Most ΔΣ ADCs sample their input with a **switched capacitor**: every modulator clock a small capacitor (here 5 pF) is charged from the input and then dumped. On average that draws `I = C × f × V`, which looks like an **input resistance R_in = 1/(C·f) = 200 kΩ** to ground at 1 MHz. Your 10 kΩ filter resistor and that 200 kΩ form a divider, so the reading is **2 V × 200/210 ≈ 4.8 % low** (simulated pin voltage 1.905 V, −4.7 %). Worse, R_in changes with clock rate and gain setting. With **100 Ω + 10 nF** the error is 1.999 (−0.05 %), and 1 kΩ + 1 nF gives −0.50 % with bigger per-clock spikes. Fixes: keep the filter resistor small (tens of Ω) with a large C0G capacitor as charge reservoir, enable the ADC's input buffer or PGA (high input impedance), or drive the input from an op-amp.

* **2. Step-by-Step Calculation:**
1. `R_in = 1/(C_s f_s) = 1/(5 pF × 1 MHz) = 200 kΩ`.
2. Divider: `V_pin = 2 V × 200 k/(200 k + 10 k) = 1.905 V` → −4.8 % (simulated 1.905 V).
3. 100 Ω: `2 V × 200 k/200.1 k = 1.999 V` → −0.05 % (simulated 1.999 V).
4. 1 kΩ: `−0.5 %` (simulated −0.50 %); with only 1 nF the per-clock charge kick `2 V × 5 pF/1 nF = 10 mV` is also visible.
5. Settling: `τ = 10 k × 10 nF = 100 µs` (after power-up or a mux change) — another reason for small R.

* **3. Tricky Points Top Companies Ask:**
- **The error is a gain error**, so a two-point calibration hides it — until the modulator clock, gain or temperature changes.
- **Differential inputs:** both legs draw current; mismatched filter resistors convert it into an offset.
- **Reference inputs** are switched capacitors too: filter them with the same care.
- **Buffered mode costs headroom:** the input buffer usually can't reach the rails; check the input range with the buffer on.
- **Anti-alias requirements are mild** for ΔΣ (oversampled), so the RC can be fast: 100 Ω + 10 nF (160 kHz) is typical.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A switched-capacitor input is a resistor of 1/(C·f): keep the filter R tiny, or turn on the buffer.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 40](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_40.svg)
KiCad source: `schematics/kicad/q13_40.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: ADC pin voltage with a 5 pF, 1 MHz switched-capacitor input behind three RC filters](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_40.png)

**Key points (from the simulation):**

- 10 kΩ + 10 nF: the pin settles **1.905 V** (−4.7 %).
- 100 Ω + 10 nF: **1.999 V** (−0.05 %).
- 1 kΩ + 1 nF: −0.50 %, with 10 mV spikes every clock.

## Topic reference — T13.8: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §13.9.1 | A simple delta–sigma for our suntan monitor | 922–923 | Q13.36 |
| §13.9.2 | Demystifying the delta–sigma converter | 923–924 | background |
| §13.9.4 | The ΔΣ process | 924–927 | Q13.36 |
| §13.9.5 | An aside: "noise shaping" | 927–928 | Q13.37 |
| §13.9.6 | The bottom line | 928 | Q13.37 |
| §13.9.7 | A simulation | 928–930 | Q13.37 |
| §13.9.8 | What about DACs? | 930–931 | background |
| §13.9.9 | Pros and cons of ΔΣ oversampling | 931–932 | Q13.38, Q13.40 |
| §13.9.10 | Idle tones | 932 | Q13.38 |
| §13.9.11 | Some delta–sigma application examples | 932–938 | Q13.39, Q13.40 |
| §13.10.1 | Delta–sigma and the competition | 938–940 | Q13.39 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T13.9 ADC Choices and Trade-offs; Data-Acquisition Systems

## Question 41: A 1 V signal carries 10 mV rms of wideband noise (100 kHz bandwidth). Why does a SAR ADC reading once per millisecond scatter by about 9 mV, while an integrating ADC with the same update rate scatters by less than 0.5 mV?

* **Source & Skill Tag:** [1] §13.10.2 Sampling versus averaging ADCs: noise | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A **sampling** ADC (SAR, flash, pipeline) takes a snapshot during a short aperture, here 2 µs, so each reading contains the **full instantaneous noise**: the simulated readings scatter by **8.5 mV rms**, essentially the input noise (9.0 mV rms). An **averaging** ADC (integrating, delta-sigma with its decimation filter) integrates the input over the whole 1 ms between readings, which acts as a low-pass filter with a noise bandwidth of `1/(2T) = 500 Hz`. Only noise inside that bandwidth survives: the simulated integrator readings scatter by **0.37 mV rms** (theory ≈ 0.5 mV), about **23× less**. The same 1 kS/s update rate, very different noise. If you must use a sampling ADC on a slow signal, either filter the input to the bandwidth you need, or oversample and average digitally.

* **2. Step-by-Step Calculation:**
1. Noise bandwidth of the input RC (100 Ω, 15.9 nF): `B_n = (π/2) × 100 kHz = 157 kHz`; simulated noise 8.99 mV rms.
2. Sampling ADC: each reading sees `σ = 9 mV` (simulated 8.54 mV over 18 readings).
3. Integrating over T: noise bandwidth `1/(2T) = 500 Hz` → `σ_avg = σ × √(500/157,000) = 9 mV/17.7 = 0.51 mV` (simulated 0.37 mV — a small-sample estimate).
4. Oversampling alternative: average M SAR samples per ms → `σ/√M` only if the samples are uncorrelated (sample spacing > 1/B_n).
5. SNR gain: `20 log(8.54/0.373) = 27 dB` (about 4.5 bits).

* **3. Tricky Points Top Companies Ask:**
- **"ENOB" depends on bandwidth:** a SAR's datasheet noise is for its full Nyquist band; compare converters in the bandwidth you actually use.
- **Averaging rejects interference too:** an integration time of 20 ms nulls 50 Hz (Q13.32); a SAR running at 1 kS/s aliases it.
- **Averaging isn't free:** it removes fast information and adds latency (Q13.39).
- **Front-end filtering for a SAR** must also respect its settling requirements (Q13.27): a large RC that limits noise may not settle in the acquisition time.
- **Correlated noise (1/f, drift)** doesn't average away; chopping or auto-zero is needed.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A sampling ADC sees all the noise bandwidth; an averaging ADC sees only 1/(2T).**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 41](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_41.svg)
KiCad source: `schematics/kicad/q13_41.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: noisy 1 V input, and readings from a sampling ADC and from a 1 ms integrating ADC](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_41.png)

**Key points (from the simulation):**

- Input: 1.000 V + **9.0 mV rms** noise (100 kHz bandwidth).
- Sampling ADC (2 µs aperture): readings scatter **8.5 mV rms**.
- Integrating ADC (1 ms): **0.37 mV rms**, about 23× better at the same update rate.

## Question 42: A battery-powered strain-gauge logger excites a 350 Ω bridge (9.4 mA at 3.3 V) only during each measurement. Why does the input filter capacitor decide the battery life?

* **Source & Skill Tag:** [1] §13.10.3 Micropower A/D converters | Power Electronics & BMS
* **1. Direct Answer:**
Duty-cycling the excitation saves energy only if the measurement can be made **soon after switch-on**. The bridge output reaches the ADC through its differential RC filter, which must settle to the required accuracy every time the excitation turns on. With **1 kΩ + 1 µF** the 4.7 mV signal needs **10.2 ms** to settle to 1 LSB of a 16-bit converter (simulated), so each reading costs about **350 µJ**. With **1 kΩ + 22 nF** it settles in **0.27 ms** and a reading costs about **40 µJ** (both including a 1 ms conversion): 9× less energy for the same accuracy. The bridge current dominates the budget, not the ADC. Choose the filter for the noise bandwidth you need, use a ratiometric reference taken from the same switched excitation, and pick an ADC that converts quickly after wake-up.

* **2. Step-by-Step Calculation:**
1. Bridge current: `3.3 V/(700 ∥ 698 Ω) = 9.43 mA` (simulated 9.43 mA).
2. Signal: one arm 348 Ω → `3.3 × (350/700 − 348/698) ≈ 4.7 mV` (simulated 4.709 mV).
3. 1 LSB of 16 bits at 3.3 V = 50 µV → settle to 1 % of 4.7 mV: `ln(100) ≈ 4.6 τ`.
4. Differential τ with 1 µF: `2 kΩ × 1 µF ≈ 2 ms` (+ bridge resistance) → about 10 ms (simulated 10.2 ms). With 22 nF: `2 kΩ × 27 nF ≈ 54 µs` → 0.27 ms (simulated).
5. Energy per reading: `3.3 V × 9.43 mA × (10.2 + 1) ms = 348 µJ` vs `3.3 × 9.43 mA × 1.27 ms = 40 µJ`. At one reading per second: 0.35 mW vs 0.04 mW average.

* **3. Tricky Points Top Companies Ask:**
- **The common-mode settles too:** the bridge nodes jump from 0 to 1.65 V at switch-on; the ADC's input range and the common-mode RC must settle as well.
- **Thermal EMFs and self-heating** change when excitation is pulsed; very short pulses can actually improve drift.
- **Ratiometric measurement:** use the switched excitation as the ADC reference so supply droop at switch-on doesn't matter.
- **ADC wake-up time** (reference start-up, internal calibration) can exceed the bridge settling time; check it in the datasheet.
- **Sleep current dominates at low rates:** at one reading per minute, a 1 µA sleep current (3.3 µW) is comparable to the measurement energy.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Energy per reading = excitation power × settling time: make the filter only as slow as the noise requires.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 42](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_42.svg)
KiCad source: `schematics/kicad/q13_42.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: bridge output at the ADC after the excitation switches on, with a 1 µF and a 22 nF differential filter capacitor](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_42.png)

**Key points (from the simulation):**

- Bridge signal **4.709 mV**, excitation **9.43 mA**.
- 1 kΩ + 1 µF: settles in **10.2 ms** → about **350 µJ** per reading.
- 1 kΩ + 22 nF: settles in **0.27 ms** → about **40 µJ** per reading.

## Question 43: A 1.000 V sensor 20 m away is read by a single-ended DAQ input, which shows 0.7–1.7 V varying at 50 Hz. Explain, and what changes with a differential input?

* **Source & Skill Tag:** [1] §13.12.1 Multiplexed 16-channel data-acquisition system (input configuration); §13.10.1 Delta–sigma and the competition | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The sensor's ground and the DAQ's ground are not the same node: return currents in the building wiring and earth leave a **ground difference**, here 0.2 V DC + 0.5 V peak at 50 Hz. A **single-ended** input measures the sensor wire against the DAQ's own ground, so it sees sensor + ground difference: **0.70–1.70 V** in the simulation. A **differential** input measures the voltage *between the two sensor wires*, so the ground difference becomes a common-mode voltage that the amplifier rejects. With 80 dB CMRR the simulated reading is **1.0001 V ± 0.05 mV**. For remote sensors use differential inputs (or an instrumentation amplifier), keep the common-mode voltage inside the input range, and add a bias return resistor if the sensor is floating.

* **2. Step-by-Step Calculation:**
1. Single-ended: `V = V_sensor + V_ground = 1.0 + 0.2 ± 0.5 V = 0.7 … 1.7 V` (simulated 0.700–1.700 V, mean 1.200 V).
2. Differential, G = 1: `V = (V_+ − V_−) + V_cm/CMRR`; `V_cm ≈ 1.2 V ± 0.5 V` (average of the two wires).
3. CMRR 80 dB = 10⁴ → common-mode error `≈ (0.7 … 1.7) V × 10⁻⁴ = 0.07 … 0.17 mV` → simulated 1.00001–1.00011 V (0.10 mV p-p).
4. Cable resistance (5 Ω per wire) carries no current into a high-impedance differential input, so it adds no error.

* **3. Tricky Points Top Companies Ask:**
- **CMRR falls with frequency and with source-impedance imbalance:** a 1 kΩ mismatch in the leads with 100 pF input capacitance converts common-mode to differential at higher frequencies.
- **Floating sensors need a bias path:** a thermocouple or transformer output floats; add 10 kΩ–1 MΩ from one input to ground, or the inputs drift out of range.
- **Pseudo-differential inputs** (IN− tied to a remote reference) reject DC offsets but not fast common-mode noise as well as true differential.
- **Isolation** is the answer when the ground difference is hundreds of volts or safety is involved.
- **Don't connect both grounds with the cable shield and hope:** a shield grounded at both ends forms a loop that can carry the very current causing the difference.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Single-ended measures to my ground; differential measures between the wires — remote sensors need differential.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 43](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_43.svg)
KiCad source: `schematics/kicad/q13_43.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: DAQ reading of a remote 1.000 V sensor with a 50 Hz ground difference, single-ended and differential](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_43.png)

**Key points (from the simulation):**

- Single-ended: **0.70–1.70 V** for a 1.000 V sensor.
- Differential (CMRR 80 dB): **1.0001 V ± 0.05 mV**.
- The 5 Ω cable resistance has no effect on either (no current flows into the high-impedance inputs).

## Question 44: A DAQ channel with nothing connected shows a clean 100 Hz sine, the same as the channel next to it. Is something coupling on the board?

* **Source & Skill Tag:** [1] §13.12.1 Multiplexed 16-channel data-acquisition system (multiplexer and sample-and-hold) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Probably not: it's the multiplexer. An open input is just the pin capacitance (here 10 pF) floating. When the mux connects it to the ADC's sample capacitor (15 pF), which still holds the previous channel's voltage, the two share charge, so the "reading" of the open channel is mostly the previous channel's value. In the simulation the open channel 2 reads **0.50–2.70 V** following channel 1's 0.45–2.85 V sine with a **correlation of 0.99**, delayed and slightly reduced (swing ratio 0.91). Ground unused channels, put a high-value resistor (e.g. 100 kΩ) to ground on inputs that may be disconnected (so a broken sensor reads a defined value), or, for genuine diagnostics, scan a known-grounded channel between real ones.

* **2. Step-by-Step Calculation:**
1. Charge sharing: `V_read = (C_pin V_pin + C_s V_prev)/(C_pin + C_s) = 0.4 V_pin + 0.6 V_prev`.
2. The pin itself keeps the shared voltage after the conversion, so after a few cycles `V_pin ≈ V_prev` (delayed): the open channel tracks channel 1.
3. Leakage (1 GΩ) discharges the 10 pF pin with `τ = 10 ms`, comparable to the 100 Hz period, which is why the copy is slightly attenuated (swing ratio 0.91).
4. With 100 kΩ to ground: `τ = 100 kΩ × 10 pF = 1 µs` → the pin returns to 0 V between conversions and reads ≈ 0 V.

* **3. Tricky Points Top Companies Ask:**
- **"Crosstalk" that depends on scan order** is a sample-capacitor memory effect, not board coupling. Change the order and watch it move.
- **Open-sensor detection:** a pull-up or pull-down makes a broken wire read full-scale or zero, which firmware can flag.
- **High-impedance sources show a milder version** (Q13.29); the fix (longer acquisition, reservoir capacitor) is the same.
- **Never leave unused CMOS inputs floating** in general: they also draw shoot-through current and pick up noise.
- **Thermocouple DAQs** often inject a small burn-out current to detect open thermocouples deliberately.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**An open DAQ input reads its neighbour: tie unused channels down.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 44](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_44.svg)
KiCad source: `schematics/kicad/q13_44.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: channel 1 signal and the readings of an unconnected channel 2 in a multiplexed ADC](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_44.png)

**Key points (from the simulation):**

- Channel 1: 100 Hz sine, 0.45–2.85 V.
- Open channel 2 "reads" **0.50–2.70 V**, correlation **0.99** with channel 1.
- The copy is delayed by half a scan and attenuated slightly (swing ratio 0.91).

## Question 45: A power meter samples voltage and current through a multiplexed ADC, converting current 50 µs after voltage. For a resistive load it's accurate, but for a motor (PF 0.5) it reads 2.7 % high. Why?

* **Source & Skill Tag:** [1] §13.11.1 ADE7753 multifunction ac power metering IC (simultaneous sampling); §13.12.2 Parallel multichannel data acquisition | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Real power is the average of the **instantaneous product** v(t)·i(t), so the voltage and current samples must belong to the **same instant**. A 50 µs gap is a phase shift of **0.9°** at 50 Hz. For a resistive load (cos φ = 1) a small phase error hardly changes cos φ, but for a PF 0.5 load (φ = 60°) the slope of cos φ is steep: the error is about tan φ × Δφ = **2.7 %**. The simulation (230 V into 20 Ω + 110 mH, PF 0.501, true P = **663.6 W**) gives **663.6 W** with simultaneous samples and **681.6 W (+2.7 %)** with the 50 µs skew. Metering chips therefore use one ADC per channel with simultaneous sampling (like the energy-metering ICs) or correct the skew digitally with a phase-calibration register.

* **2. Step-by-Step Calculation:**
1. Phase of 50 µs at 50 Hz: `Δφ = 360° × 50 Hz × 50 µs = 0.9° = 0.0157 rad`.
2. Load: `X_L = 2π × 50 × 0.11 = 34.6 Ω`, `φ = atan(34.6/20) = 60°`, PF = 0.5.
3. Power with skew: `P' = V I cos(φ − Δφ)` (current sampled later = current appears to lead less) → `cos 59.1°/cos 60° = 1.027` → **+2.7 %** (simulated 681.6/663.6 W).
4. Resistive load: `cos 0.9° = 0.99988` → −0.01 %, invisible.
5. Calibration: delay the voltage samples by 50 µs (interpolate) and the error goes away.

* **3. Tricky Points Top Companies Ask:**
- **Current transformers and filters add phase too:** a CT can contribute 0.1–1° of phase error; meters calibrate total phase at low PF.
- **Reactive power is even more sensitive** at high PF (its error goes as cot φ).
- **Harmonics:** phase error grows with frequency, so the error on distorted currents is larger than the 50 Hz calculation suggests.
- **Simultaneous-sampling ADCs** (one S/H per channel) or ΔΣ modulators per channel are the norm in metering.
- **Integer cycles:** compute power over a whole number of mains cycles (or lock the sample clock to the mains, Q13.50) to avoid leakage errors.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Power error ≈ tan φ × phase skew: low power factor magnifies timing errors.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 45](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q13_45.svg)
KiCad source: `schematics/kicad/q13_45.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: mains voltage and current of a PF 0.5 load with simultaneous and 50 µs-skewed current samples](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q13_45.png)

**Key points (from the simulation):**

- True power **663.6 W**, PF **0.501**, S = 1324.9 VA.
- Simultaneous samples: **663.6 W** (0.00 % error).
- Current sampled 50 µs late: **681.6 W (+2.7 %)**.

## Topic reference — T13.9: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §13.10.1 | Delta–sigma and the competition | 938–940 | Q13.43 |
| §13.10.2 | Sampling versus averaging ADCs: noise | 940–941 | Q13.41 |
| §13.10.3 | Micropower A/D converters | 941–942 | Q13.42 |
| §13.11.1 | ADE7753 multifunction ac power metering IC | 943–944 | Q13.45 |
| §13.11.2–13.11.4 | Touchscreen digitizer, ADC with sequencer, bridge-measurement ADC | 944–946 | background |
| §13.12.1 | Multiplexed 16-channel data-acquisition system | 946–950 | Q13.43, Q13.44 |
| §13.12.2 | Parallel multichannel successive-approximation data acquisition | 950–952 | Q13.45 |
| §13.12.3 | Parallel multichannel delta–sigma data acquisition | 952–955 | background |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

