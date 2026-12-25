# Where labs 104-180 differ from the source images

Working notes from the build, one row per image (#111 has no image). Short rows are kept short on purpose; open the lab for the full values.

| Lab | Image | Title | What differs |
|:---:|:---:|---|---|
| 104 | #107 | 104. Synchronous Rectifier (SR) Self-Driven Gate Circuit | '+2 V' label; the gate feed burns more than 6 W in each Zener; the gate network is unworkable; the 40 V MOSFET rating is too low. |
| 105 | #108 | 105. Synchronous Rectifier Smart Controller + V_DS Sense | The stated 3.25 A is not reached (2.2 A). |
| 106 | #109 | 106. LLC Resonant Tank (L_r, L_m, C_r) & Split-Capacitor Network | Magnetising current 4.2 A; resonant capacitor swings ±85 V. |
| 107 | #110 | 107. Dynamic Load Transient Booster (DLTB) | 0.975 V, not +0.075 V. |
| 108 | #112 | 108. PFC Multiplier Input Voltage & Current Shaping Network | V_ff is only approximate. |
| 109 | #113 | 109. Bridgeless Totem-Pole PFC Polarity Detection Circuit | 2.65 V, with ±8.8 V hysteresis. |
| 110 | #114 | 110. Totem-Pole PFC Zero-Crossing Spike Suppression (Soft-Start Ramp) | The role swap happens late. |
| 111 | #115 | 111. Interleaved PFC Phase-Shifting & Current-Balance Network | Ripple current is 4.55 A. |
| 112 | #116 | 112. AC Line Zero-Crossing Detector (Optocoupler / Comparator) | Inverted pulse; 10 nF. |
| 113 | #117 | 113. AC Missing-Cycle / Dropout Detection Circuit | At 1.5 kW the stored energy drains in 13 ms. |
| 114 | #118 | 114. Inrush Bypass Diode (Bulk Capacitor Charging Path) | PFC start takes 30 ms. |
| 115 | #119 | 115. Active Harmonic Filter (AHF) Injection Network | LCL resonance is 3.93 kHz. |
| 116 | #120 | 116. Passive Valley-Fill PFC Diode-Capacitor Network | D_up is wrong in the image; power factor is 0.83. |
| 117 | #121 | 117. Three-Phase Rectifier Phase-Loss Detection Circuit | The ripple limit trips first. |
| 118 | #122 | 118. Three-Phase Sequence / Phase-Reversal Monitor | Measure across R1. |
| 119 | #123 | 119. Active Front-End (AFE) Regenerative Stage | No difference noted. |
| 120 | #124 | 120. Dynamic Braking Resistor Chopper | The first trip is at about 20 ms. |
| 121 | #125 | 121. Active DC-Link Capacitor Balancing Circuit | 50 mA, not 180 mA; the transistors shown are unsuitable. |
| 122 | #126 | 122. ZVS (Zero-Voltage Switching) Commutation Inductor Network | 33 µH; L_com. |
| 123 | #127 | 123. ZCS (Zero-Current Switching) Resonant Tank Network | 60 kHz. |
| 124 | #128 | 124. Phase-Shifted Full-Bridge (PSFB) Shim Inductor + Clamping Diodes | 20 ns edge; snubber. |
| 125 | #129 | 125. LLC Capacitive Voltage-Divider Overcurrent Sense | No 14.5 A clamp. |
| 126 | #130 | 126. LLC Burst-Mode / Skip-Cycle Light-Load Controller | 4700 µF. |
| 127 | #131 | 127. CLLC Bidirectional Resonant Tank Network | C_r is in series. |
| 128 | #132 | 128. Dual Active Bridge (DAB) Phase-Shift Control Network | 15 µH and 22 µF. |
| 129 | #133 | 129. Flying-Capacitor Pre-Charge & Voltage-Balancing Circuit | R_pre is 470 Ω. |
| 130 | #134 | 130. Neutral-Point Clamped (NPC) Multi-Level Diode Clamp | Modulation index is 0.653. |
| 131 | #135 | 131. Active Neutral-Point Clamped (ANPC) Switch Network | The image contradicts itself about Q5/Q6. |
| 132 | #136 | 132. Cascaded H-Bridge DC-Link Balancing Circuit | Trim signs are reversed; 130 V ripple. |
| 133 | #137 | 133. Switched-Capacitor Charge-Pump Voltage Doubler/Inverter | Extra diodes. |
| 134 | #138 | 134. Coupled-Inductor Ripple-Steering Cancellation Network | A winding is misplaced; L2 is 14.11 µH. |
| 135 | #139 | 135. Interleaved Multi-Phase Coupled-Inductor Balancing | L_ss is 95 nH. |
| 136 | #140 | 136. Active Clamp Flyback (ACF) High-Side Level Shifter | A 650 V GaN part has no voltage margin. |
| 137 | #141 | 137. RC Dead-Time Delay Network (Diode-Resistor Asymmetric Delay) | A non-inverting driver is needed; 97 ns. |
| 138 | #142 | 138. Logic-Gate Shoot-Through Interlock (Cross-Conduction Prevention) | D_dt goes to ground; 69 ns. |
| 139 | #143 | 139. Isolated Gate-Driver Miller-Clamp Flyback Supply | Die is 0.5 V higher. |
| 140 | #144 | 140. Bipolar Isolated Gate Supply (+15V / -5V Split Zener Rail) | -5.7 V. |
| 141 | #145 | 141. GaN HEMT Gate-Drive Overvoltage Clamp & dv/dt Limiter | 31 V/ns. |
| 142 | #146 | 142. SiC MOSFET Short-Circuit Soft-Turn-Off (STO) Network | About 470 Ω is needed; 1005 V. |
| 143 | #147 | 143. Active Gate-Voltage Shaping (Multi-Step Gate Drive) | Correct order is fast, then soft, then clamp; 10 V/ns. |
| 144 | #148 | 144. Gate-Drive Fault-Feedback Optocoupler / Isolator Loop | 122 ns. |
| 145 | #149 | 145. Floating High-Side Bootstrap Refresh Pulse Generator | 96 mV droop; 0.2 A; a 100 V diode. |
| 146 | #150 | 146. Gate-Driver Under-Voltage Lockout (UVLO) Hold-Off Circuit | An inverter is needed. |
| 147 | #151 | 147. Parallel MOSFET Gate-Ballast Resistors (Oscillation Suppression) | 27 MHz. |
| 148 | #152 | 148. Parallel MOSFET Source-Degeneration Balancing Resistors | A 68/22 split is impossible. |
| 149 | #153 | 149. Current-Mirror / Magnetic-Coupled Parallel Current Balancer | The connection is parallel, not series; the other drain sees twice the bus voltage. |
| 150 | #154 | 150. Hall-Effect Isolated Current-Sensor Conditioning Filter | The filter passes 20 kHz. |
| 151 | #155 | 151. Rogowski Coil Integrator & Di/Dt Sensing Network | Inputs are swapped; R_dc goes in parallel; 159 Hz. |
| 152 | #156 | 152. Fluxgate Zero-Flux Precision Current-Sensor Feedback | It works by transformer action. |
| 153 | #157 | 153. Differential Voltage-Sense Amplifier (Remote Sense Compensation) | About 40 mV. |
| 154 | #158 | 154. Remote-Sense Open-Circuit Protection Clamping Diodes | 11.67 V. |
| 155 | #159 | 155. Isolated Delta-Sigma Modulator Voltage/Current Sense | The sequence takes 320 µs. |
| 156 | #160 | 156. Anti-Aliasing RC Filter for Digital Controller ADC Inputs | 2 kHz is used. |
| 157 | #161 | 157. ADC Input Overvoltage Schottky Clamping Network | The diodes go to the supply rail and ground; the rail can be pumped up. |
| 158 | #162 | 158. Precision Bandgap Voltage Reference + Noise-Bypass Capacitor | 177 ms. |
| 159 | #163 | 159. PMBus / I2C Isolated Communication Level-Shifter | 123 ns. |
| 160 | #164 | 160. Digital PWM (DPWM) High-Resolution Dithering Filter | 2.7 mV ripple. |
| 161 | #165 | 161. Auto-Tuning / Loop-Injection Perturbation Transformer | 16.7 mV peak to peak. |
| 162 | #166 | 162. Non-Linear Transient Response (NLTR) Comparator Boost | 0.36 µs; 200 mV. |
| 163 | #167 | 163. Adaptive Voltage Positioning (AVP) Load-Line Network | 4000 µF is needed. |
| 164 | #168 | 164. Dynamic Phase-Shedding Light-Load Efficiency Controller | 2000 µF. |
| 165 | #169 | 165. Multi-Phase Diode-Emulation (DCM) Zero-Current Comparator | It is a boundary case; -1.4 A. |
| 166 | #170 | 166. Telemetry Power-Metering Multiplier (V × I Analog Monitor) | 45.25 V and 905 W; 106 Hz; 330 nF. |
| 167 | #171 | 167. PWM Fan-Speed Controller + Tachometer Failure Detector | 66.6 ms. |
| 168 | #172 | 168. Linear Temperature-Controlled Fan Drive Circuit | The NTC goes on top; a P-channel MOSFET. |
| 169 | #173 | 169. Thermal Foldback Current-Derating Network | 1.0 kΩ; 7.2 A. |
| 170 | #174 | 170. PTC Polymeric Resettable Fuse (PolySwitch) | A 15 A spike through 0.2 Ω is impossible (about 80 A flows); at 15 A the trip takes about 1 s, not 85 ms; tripped current is about 63 mA (1.5 W), not 0.37 A (8.9 W); reset takes several seconds. |
| 171 | #175 | 171. Thermal Cutoff (TCO) One-Shot Fusible Link | With the assumed thermal values the trip comes about 26 s after the fan fails (image: 19 s). Opto and status sense redrawn. |
| 172 | #176 | 172. PCB Copper-Trace Fusible Link + Current Shunt | Melting takes about 4.9 ms (image: 6.8 ms) with latent heat included; I²t is about 7.5 A²s (image: 13.8). |
| 173 | #177 | 173. Arc-Fault Detection (AFCI) High-Frequency Noise Sense | Arc detection uses noise plus the current shoulder; trip in about 43 ms; shoulder 0.98 ms (image: 1.5 ms). |
| 174 | #178 | 174. Ground-Fault / Residual-Current (RCD/GFCI) Sense Transformer | IEC 61008 allows 300 ms at 30 mA (40 ms at five times that), so '30 mA within 30 ms' is wrong; burden voltage 4.5 mV. |
| 175 | #179 | 175. Insulation Monitoring Device (IMD) High-Voltage Leakage Sense | Healthy time constant is about 0.5 s, not 95 ms; the fault step is 0.58 V peak to peak, not ±1.23 V; a bus shift gives volts of offset; a 2.5 s half period is needed. |
| 176 | #180 | 176. Active Chassis-Ground Leakage Current Canceller | 22 nF Y-capacitors give only 1.6 mA (116 nF is needed for 8.4 mA); a 10 nF injection capacitor would need about 2.7 kV RMS (4.7 µF used); a loop gain of 29 is impossible with proportional gain, so an integrator is used. |
| 177 | #181 | 177. Creepage-Slot Optocoupler / Isolation Barrier Monitor | Clean-board guard voltage is 0.4 mV, not +0.05 V; the 10 MΩ bias from the bus contradicts it and is left out; a Zener protects the guard. |
| 178 | #182 | 178. Moisture / Condensation Detection Interlock | ±1.65 V excitation cannot give 3.25 V DC (±3.5 V used); a 470 kΩ discharge resistor loads the 100 kΩ source (4.7 MΩ used). |
| 179 | #183 | 179. Seamless AC-to-Battery UPS Transfer Switch (MOSFET/Relay) | The relay keeps mains connected until it releases, so a 1.6 ms transfer is impossible with K1 (about 5.6 ms); not waiting causes backfeed. |
| 180 | #184 | 180. Supercapacitor Backup Charger & Cell-Balancing Network | The capacitor values are inconsistent (50 F against 44/55/48/52 F, 12.3 F in series); ride-through is 2.75 s at 144 W, not 3.8-3.98 s; without balancing the weakest cell reaches 2.9 V. |

## Assumed values

Where an image gives no figure, these were chosen: parasitics, device models, capacitances, controller gains, opto-coupler transfer ratios, thresholds and thermal models.

## What was checked, and what was not

- Checked automatically: the drawn netlist matches the simulated one, headline formulas against solved values, random slider settings, five screen sizes, and telemetry in the Workbench.
- Not checked: against real hardware or an independent circuit simulator. Treat the numbers as a model with the assumptions above, not as verified design values.
