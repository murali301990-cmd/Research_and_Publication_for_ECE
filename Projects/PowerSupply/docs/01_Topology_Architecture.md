# Project topics

The 13 topics are the 13 boxes of the system diagram given on 2026-12-30. Each topic is split into numbered sub-topics.

```mermaid
flowchart LR
  T1[1 AC Mains Input] --> T2[2 AC-DC Front-End] --> T3[3 PFC Stage] --> T4[4 High-Voltage DC Bus]
  T4 --> T5[5 Isolated SMPS] --> T6[6 DC-DC Conversion] --> T7[7 Battery Pack] --> T8[8 BMS Monitor and Balance]
  T4 --> T6
  T4 --> T9[9 DC-AC Inverter] --> T10[10 Grid / AC Load / Motor]
  T1 --> T11[11 AC-AC Line Control] --> T12[12 AC Load / Motor / Dimmer]
  T13[13 Gate Drive Stage] -. PWM + Protection .-> T3
  T13 -. PWM + Protection .-> T5
  T13 -. PWM + Protection .-> T6
  T13 -. PWM + Protection .-> T9
```

Solid arrows carry power. Dashed arrows carry PWM and protection signals.

| Topic | Name | Fed by | Feeds | Sub-topics |
|---|---|---|---|---|
| 1 | AC Mains Input | mains | 2, 11 | 6 |
| 2 | AC-DC Front-End | 1 | 3 | 6 |
| 3 | PFC Stage | 2 | 4 | 8 |
| 4 | High-Voltage DC Bus | 3 | 5, 6, 9 | 6 |
| 5 | Isolated SMPS | 4 | 6 | 8 |
| 6 | DC-DC Conversion | 4, 5 | 7 | 7 |
| 7 | Battery Pack | 6 | 8 | 6 |
| 8 | BMS Monitor and Balance | 7 | end | 7 |
| 9 | DC-AC Inverter | 4 | 10 | 6 |
| 10 | Grid / AC Load / Motor | 9 | end | 6 |
| 11 | AC-AC Line Control | 1 | 12 | 7 |
| 12 | AC Load / Motor / Dimmer | 11 | end | 6 |
| 13 | Gate Drive Stage | control | 3, 5, 6, 9 | 8 |

## All sub-topics

87 sub-topics. "Ready" links to a finished guide, here or in another project of this workspace; 41 sub-topics have one. An empty field means that no guide is linked yet.

| No. | Topic | Sub-topic | What you calculate and model | Ready |
|---|---|---|---|---|
| 1.1 | **AC Mains Input** | Mains voltage, frequency and source impedance | RMS, peak and period at 85, 230 and 265 V | [Topic 1](../05_Study_and_Important_Notes/PDF/T01_AC_Mains_Input_RevA.pdf), [PFC chapter 1](../../Hybrid_Bench_Power_Supply_1kW/08_Study_and_Important_Notes/PDF/HBPS_S1_Ch01_Mains_and_Bridge_HandsOn_RevA.pdf) |
| 1.2 |  | Fuse, surge protection and inrush current | Fuse rating, varistor energy, first charging peak | [Topic 1](../05_Study_and_Important_Notes/PDF/T01_AC_Mains_Input_RevA.pdf), [PFC Guide 7](../../PFC_Power_Supply_Design/08_Study_and_Important_Notes/PDF/PFC_G7_Front_End_HandsOn_RevA.pdf) |
| 1.3 |  | X and Y capacitors and safe discharge | Leakage current, time to a safe voltage | [Topic 1](../05_Study_and_Important_Notes/PDF/T01_AC_Mains_Input_RevA.pdf), [PFC Guide 7](../../PFC_Power_Supply_Design/08_Study_and_Important_Notes/PDF/PFC_G7_Front_End_HandsOn_RevA.pdf) |
| 1.4 |  | EMI filter, differential and common mode | Filter corner frequency and attenuation | [Topic 1](../05_Study_and_Important_Notes/PDF/T01_AC_Mains_Input_RevA.pdf), [PFC Guide 7](../../PFC_Power_Supply_Design/08_Study_and_Important_Notes/PDF/PFC_G7_Front_End_HandsOn_RevA.pdf) |
| 1.5 |  | Mains sensing and zero crossing | Divider, filter delay, RMS and frequency | [Topic 1](../05_Study_and_Important_Notes/PDF/T01_AC_Mains_Input_RevA.pdf) |
| 1.6 |  | Lockout, brownout and dropout | Trip levels 75 V and 275 V, with hysteresis | [Topic 1](../05_Study_and_Important_Notes/PDF/T01_AC_Mains_Input_RevA.pdf), [PFC Guide 7](../../PFC_Power_Supply_Design/08_Study_and_Important_Notes/PDF/PFC_G7_Front_End_HandsOn_RevA.pdf) |
| 2.1 | **AC-DC Front-End** | Half-wave and full-wave rectifiers | Average, RMS and ripple | [Topic 2](../05_Study_and_Important_Notes/PDF/T02_AC_DC_Front_End_RevA.pdf) |
| 2.2 |  | Bridge rectifier | Diode current, voltage stress and loss | [Topic 2](../05_Study_and_Important_Notes/PDF/T02_AC_DC_Front_End_RevA.pdf), [PFC chapter 1](../../Hybrid_Bench_Power_Supply_1kW/08_Study_and_Important_Notes/PDF/HBPS_S1_Ch01_Mains_and_Bridge_HandsOn_RevA.pdf) |
| 2.3 |  | Rectifier with a capacitor filter | Ripple, conduction angle, peak current | [Topic 2](../05_Study_and_Important_Notes/PDF/T02_AC_DC_Front_End_RevA.pdf) |
| 2.4 |  | Power factor and harmonics of a rectifier | Power factor, THD, harmonics 2 to 40 | [Topic 2](../05_Study_and_Important_Notes/PDF/T02_AC_DC_Front_End_RevA.pdf), [PFC Guide 1](../../PFC_Power_Supply_Design/08_Study_and_Important_Notes/PDF/PFC_G1_PowerFactor_Harmonics_HandsOn_RevA.pdf) |
| 2.5 |  | Controlled rectifier with thyristors | Output voltage against firing angle | [Topic 2](../05_Study_and_Important_Notes/PDF/T02_AC_DC_Front_End_RevA.pdf) |
| 2.6 |  | Active bridge with MOSFETs | Loss saved against a diode bridge | [Topic 2](../05_Study_and_Important_Notes/PDF/T02_AC_DC_Front_End_RevA.pdf) |
| 3.1 | **PFC Stage** | Boost PFC power stage in continuous conduction | Duty cycle, ripple current, conduction loss | [Topic 3](../05_Study_and_Important_Notes/PDF/T03_PFC_Stage_RevA.pdf), [Module 1.1](../../Hybrid_Bench_Power_Supply_1kW/08_Study_and_Important_Notes/PDF/HBPS_S1_1_PFC_Power_Stage_RevA.pdf), [PFC Guide 2](../../PFC_Power_Supply_Design/08_Study_and_Important_Notes/PDF/PFC_G2_Boost_CCM_HandsOn_RevA.pdf) |
| 3.2 |  | Choke, MOSFET and diode sizing | Turns, core bias, RMS and peak current | [Topic 3](../05_Study_and_Important_Notes/PDF/T03_PFC_Stage_RevA.pdf), [Module 1.1](../../Hybrid_Bench_Power_Supply_1kW/08_Study_and_Important_Notes/PDF/HBPS_S1_1_PFC_Power_Stage_RevA.pdf) |
| 3.3 |  | Critical and discontinuous conduction | Peak current, variable frequency | [Topic 3](../05_Study_and_Important_Notes/PDF/T03_PFC_Stage_RevA.pdf), [PFC Guide 3](../../PFC_Power_Supply_Design/08_Study_and_Important_Notes/PDF/PFC_G3_CrM_DCM_HandsOn_RevA.pdf) |
| 3.4 |  | Interleaved PFC | Ripple cancellation, current sharing | [Topic 3](../05_Study_and_Important_Notes/PDF/T03_PFC_Stage_RevA.pdf), [PFC Guide 4](../../PFC_Power_Supply_Design/08_Study_and_Important_Notes/PDF/PFC_G4_Interleaved_HandsOn_RevA.pdf) |
| 3.5 |  | Bridgeless and totem-pole PFC | Conduction loss against the bridge type | [Topic 3](../05_Study_and_Important_Notes/PDF/T03_PFC_Stage_RevA.pdf), [PFC Guide 5](../../PFC_Power_Supply_Design/08_Study_and_Important_Notes/PDF/PFC_G5_Bridgeless_HandsOn_RevA.pdf) |
| 3.6 |  | Current loop | Crossover, phase margin, digital delay | [Topic 3](../05_Study_and_Important_Notes/PDF/T03_PFC_Stage_RevA.pdf), [PFC Guide 8](../../PFC_Power_Supply_Design/08_Study_and_Important_Notes/PDF/PFC_G8_DigitalControl_HandsOn_RevA.pdf) |
| 3.7 |  | Voltage loop and mains feedforward | Bus ripple in the loop, load step | [Topic 3](../05_Study_and_Important_Notes/PDF/T03_PFC_Stage_RevA.pdf), [PFC Guide 8](../../PFC_Power_Supply_Design/08_Study_and_Important_Notes/PDF/PFC_G8_DigitalControl_HandsOn_RevA.pdf) |
| 3.8 |  | Start-up and protection | Soft start, trips at 26 A and 430 V | [Topic 3](../05_Study_and_Important_Notes/PDF/T03_PFC_Stage_RevA.pdf) |
| 4.1 | **High-Voltage DC Bus** | Bus capacitor: ripple and hold-up | Capacitance for 1041.7 W at 400 V | [Topic 4](../05_Study_and_Important_Notes/PDF/T04_High_Voltage_Bus_RevA.pdf), [Module 1.1](../../Hybrid_Bench_Power_Supply_1kW/08_Study_and_Important_Notes/PDF/HBPS_S1_1_PFC_Power_Stage_RevA.pdf) |
| 4.2 |  | Capacitor heating and lifetime | RMS current, ESR loss, hours of life | [Topic 4](../05_Study_and_Important_Notes/PDF/T04_High_Voltage_Bus_RevA.pdf) |
| 4.3 |  | Pre-charge and soft start | Resistor energy, relay timing | [Topic 4](../05_Study_and_Important_Notes/PDF/T04_High_Voltage_Bus_RevA.pdf) |
| 4.4 |  | Bus voltage sensing | Divider, filter, isolation, ADC scale | [Topic 4](../05_Study_and_Important_Notes/PDF/T04_High_Voltage_Bus_RevA.pdf) |
| 4.5 |  | Overvoltage trip and safe discharge | Trip speed, bleeder power and time | [Topic 4](../05_Study_and_Important_Notes/PDF/T04_High_Voltage_Bus_RevA.pdf) |
| 4.6 |  | Several converters on one bus | Constant-power load, impedance and damping | [Topic 4](../05_Study_and_Important_Notes/PDF/T04_High_Voltage_Bus_RevA.pdf) |
| 5.1 | **Isolated SMPS** | Flyback converter | Turns ratio, primary inductance, clamp | [Topic 5](../05_Study_and_Important_Notes/PDF/T05_Isolated_SMPS_RevA.pdf) |
| 5.2 |  | Forward and two-switch forward | Core reset, output choke | [Topic 5](../05_Study_and_Important_Notes/PDF/T05_Isolated_SMPS_RevA.pdf), [Circuit 006](../../Power_Supply_Supporting_Auxiliary_and_Sub_Circuits/08_Study_and_Important_Notes/PDF/Circuit_006_Two_Switch_Forward_HandsOn_RevA.pdf) |
| 5.3 |  | Half-bridge and full-bridge | Transformer flux, switch stress | [Topic 5](../05_Study_and_Important_Notes/PDF/T05_Isolated_SMPS_RevA.pdf) |
| 5.4 |  | Phase-shifted full-bridge | Zero-voltage switching range, lost duty | [Topic 5](../05_Study_and_Important_Notes/PDF/T05_Isolated_SMPS_RevA.pdf) |
| 5.5 |  | LLC resonant converter | Resonant tank, gain curve, 100 to 250 kHz | [Topic 5](../05_Study_and_Important_Notes/PDF/T05_Isolated_SMPS_RevA.pdf) |
| 5.6 |  | High-frequency transformer | Core, turns, wire, leakage, temperature | [Topic 5](../05_Study_and_Important_Notes/PDF/T05_Isolated_SMPS_RevA.pdf) |
| 5.7 |  | Synchronous rectifier | Timing and conduction loss | [Topic 5](../05_Study_and_Important_Notes/PDF/T05_Isolated_SMPS_RevA.pdf) |
| 5.8 |  | Isolated feedback | Optocoupler or digital isolator, loop gain | [Topic 5](../05_Study_and_Important_Notes/PDF/T05_Isolated_SMPS_RevA.pdf) |
| 6.1 | **DC-DC Conversion** | Buck converter | Choke, capacitor, ripple, loss | [Topic 6](../05_Study_and_Important_Notes/PDF/T06_DC_DC_Conversion_RevA.pdf) |
| 6.2 |  | Boost converter | Duty cycle, right-half-plane zero | [Topic 6](../05_Study_and_Important_Notes/PDF/T06_DC_DC_Conversion_RevA.pdf) |
| 6.3 |  | Buck-boost and four-switch buck-boost | Smooth change between the modes | [Topic 6](../05_Study_and_Important_Notes/PDF/T06_DC_DC_Conversion_RevA.pdf) |
| 6.4 |  | Synchronous and multiphase stages | Dead time, ripple cancellation | [Topic 6](../05_Study_and_Important_Notes/PDF/T06_DC_DC_Conversion_RevA.pdf) |
| 6.5 |  | Bidirectional converter for the battery | Power flow in both directions | [Topic 6](../05_Study_and_Important_Notes/PDF/T06_DC_DC_Conversion_RevA.pdf) |
| 6.6 |  | Voltage-mode and current-mode control | Compensator, slope compensation | [Topic 6](../05_Study_and_Important_Notes/PDF/T06_DC_DC_Conversion_RevA.pdf) |
| 6.7 |  | Constant-current, constant-voltage charging control | Two loops and a clean handover | [Topic 6](../05_Study_and_Important_Notes/PDF/T06_DC_DC_Conversion_RevA.pdf) |
| 7.1 | **Battery Pack** | Cell types and ratings | LiFePO4 voltage, capacity, C-rate |  |
| 7.2 |  | Series and parallel sizing | 16 cells in series, energy, run time |  |
| 7.3 |  | Electrical model of a cell | Series resistance and RC pairs |  |
| 7.4 |  | Open-circuit voltage and state of charge | Voltage curve and lookup table |  |
| 7.5 |  | Charge and discharge limits | Current and voltage against temperature |  |
| 7.6 |  | Heat and ageing | Loss, temperature rise, capacity fade |  |
| 8.1 | **BMS Monitor and Balance** | Cell voltage, current and temperature sensing | Accuracy, filter, sampling time |  |
| 8.2 |  | State of charge and state of health | Current counting, Kalman filter |  |
| 8.3 |  | Passive balancing | Bleed resistor, heat, balancing time |  |
| 8.4 |  | Active balancing | Charge moved between cells, efficiency |  |
| 8.5 |  | Pack protection | Voltage, current and temperature trips |  |
| 8.6 |  | Pack switch and pre-charge | MOSFET or contactor, inrush limit |  |
| 8.7 |  | Communication and fault log | CAN messages, stored faults |  |
| 9.1 | **DC-AC Inverter** | Half-bridge and full-bridge inverter | Output voltage, switch stress |  |
| 9.2 |  | Sine PWM, bipolar and unipolar | Modulation index, harmonic groups |  |
| 9.3 |  | Three-phase inverter and space-vector PWM | Bus use, switching times |  |
| 9.4 |  | LC and LCL output filter | Corner frequency, resonance damping |  |
| 9.5 |  | Dead time and its distortion | Voltage error and its correction |  |
| 9.6 |  | Voltage and current control | Loops for a sine reference |  |
| 10.1 | **Grid / AC Load / Motor** | Phase-locked loop for the grid | Phase and frequency tracking |  |
| 10.2 |  | Grid current control | Active and reactive power |  |
| 10.3 |  | Anti-islanding and grid limits | Trip time, voltage and frequency window |  |
| 10.4 |  | Stand-alone AC loads | Linear and rectifier loads, voltage THD |  |
| 10.5 |  | Induction motor, V/f control | Speed, slip, start current |  |
| 10.6 |  | Permanent-magnet motor, field-oriented control | Torque and speed loops |  |
| 11.1 | **AC-AC Line Control** | TRIAC and back-to-back thyristors | Ratings, latching and holding current |  |
| 11.2 |  | Phase-angle control | Output RMS voltage against firing angle |  |
| 11.3 |  | Burst control with whole cycles | Power in steps, flicker |  |
| 11.4 |  | Zero-crossing and firing circuit | Delay time, optotriac, gate pulse |  |
| 11.5 |  | Snubber and false triggering | dv/dt limit, RC values |  |
| 11.6 |  | PWM AC chopper | Duty cycle, input filter |  |
| 11.7 |  | Cycloconverter and matrix converter | Frequency conversion without a DC bus |  |
| 12.1 | **AC Load / Motor / Dimmer** | Heater load | Power against firing angle |  |
| 12.2 |  | Lamp dimmer, leading and trailing edge | Minimum load, flicker |  |
| 12.3 |  | Inductive load | Smallest useful firing angle, current tail |  |
| 12.4 |  | Fan and universal motor speed | Voltage control and torque |  |
| 12.5 |  | Motor soft starter | Start current and ramp time |  |
| 12.6 |  | Harmonics and power factor of the load | THD against firing angle |  |
| 13.1 | **Gate Drive Stage** | Gate charge and gate resistor | Peak current, switching time, driver loss |  |
| 13.2 |  | Low-side driver | Driver for the boost PFC switch |  |
| 13.3 |  | High-side driver with bootstrap | Bootstrap capacitor, refresh time |  |
| 13.4 |  | Isolated driver and its supply | Common-mode immunity, bias power |  |
| 13.5 |  | SiC and GaN gate drive | Gate voltage limits, negative bias |  |
| 13.6 |  | Dead time and shoot-through | Miller turn-on, half-bridge timing |  |
| 13.7 |  | Protection in the driver | Desaturation, soft turn-off, undervoltage lockout |  |
| 13.8 |  | PWM and protection links | The four dashed arrows of the diagram |  |

## Notes

Both sides of the Isolated SMPS are separate networks. Each needs its own Electrical Reference and Solver Configuration.

The values for topics 1 to 6 come from the 1 kW Hybrid Bench Power Supply. The PFC power stage is approved there. Its control and the isolated converter are not designed yet. Topics 7 to 12 have no targets of their own in `00_System_Specs.md` yet.
