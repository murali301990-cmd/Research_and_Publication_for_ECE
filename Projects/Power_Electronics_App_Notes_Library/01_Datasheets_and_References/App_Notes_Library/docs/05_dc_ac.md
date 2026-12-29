# DC-AC Inverters

17 documents. [Back to the index](README.md)

## Motor drive

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`AN-064`](https://www.analog.com/en/resources/app-notes/an-064.html) | How to run a linear motor with ADI Trinamic's TMC4671 | Linear-motor field-oriented control | TMC4671 | Not confirmed | Application Note | Trinamic | Servo drive, not EV traction. Number and title confirmed from analog.com listings; full document not opened |
| [`AN-1316`](https://www.analog.com/en/resources/app-notes/2020/09/15/16/58/an-1316.html) | Generating Multiple Isolated Bias Rails for IGBT Motor Drives with Flyback, SEPIC, and Ćuk Combination | Isolated bias rails for IGBT drives | AD7403 | Not confirmed | Application Note | ADI | Also Gate Drive. Number and title confirmed from analog.com listings; full document not opened |

## Current sensing

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`AN-1265`](https://www.analog.com/en/resources/app-notes/an-1265.html) | Isolated Motor Control Feedback Using the ADSP-CM402F/ADSP-CM403F/ADSP-CM407F/ADSP-CM408F Sinc Filters and the AD7403 | Isolated phase-current feedback | ADSP-CM402F, ADSP-CM403F, ADSP-CM407F, ADSP-CM408F, AD7403 | Not confirmed | Application Note | ADI | Number and title confirmed from analog.com listings; full document not opened |
| [`AN-1377`](https://www.analog.com/en/resources/app-notes/an-1377.html) | Gain and Offset Temperature Drift Compensation for the AD7403/AD7405 | Drift compensation of isolated modulators | AD7403, AD7405 | Not confirmed | Application Note | ADI | Number and title confirmed from analog.com listings; full document not opened |

## Backlight (Royer) inverter

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`AN65`](https://www.analog.com/media/en/technical-documentation/application-notes/an65fa.pdf) | A Fourth Generation of LCD Backlight Technology | CCFL lamp inverter | Not confirmed | High-voltage AC lamp drive | Application Note | Linear Technology (LTC) | File revision an65fa; page 1 of 124 read |

## Single-phase, off-grid

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`SLAA602`](https://www.ti.com/lit/pdf/slaa602) | 800VA Pure Sine Wave Inverter's Reference Design | Battery sine-wave inverter | AMC1100, LM339 | 800 VA, 12 V battery, 120 / 220 VAC out | Application Note | TI |  |
| [`SPRABW0`](https://www.ti.com/lit/pdf/sprabw0) | Voltage Fed Full Bridge DC-DC and DC-AC Converter for High-Frequency Inverter Using C2000 | High-frequency DC-DC plus full-bridge inverter | TMS320F28069, UCC27211 | Not confirmed | Application Note | TI |  |

## Three-phase

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`SLUA963`](https://www.ti.com/lit/pdf/slua963) | HEV/EV Traction Inverter Design Guide Using Isolated IGBT and SiC Gate Drivers | EV traction inverter | UCC217xx, UCC5870 | Not confirmed | Application Note | TI | Also Gate Drive |
| [`TIDA-00366`](https://www.ti.com/tool/TIDA-00366) | Reference design for reinforced isolation 3-phase inverter with current, voltage and temp protection | Reinforced-isolated IGBT inverter | UCC21530, AMC1301, AMC1311, TMS320F28027 | 10 kW, 200-690 VAC drives | Reference Design | TI |  |
| [`TIDA-010025`](https://www.ti.com/tool/TIDA-010025) | Three-phase inverter reference design for 200-480 VAC drives with opto-emulated input gate drivers | Inverter with opto-emulated drivers | UCC23513, AMC1300B, AMC1311 | 200-480 VAC drives | Reference Design | TI |  |
| [`TIDA-010956`](https://www.ti.com/tool/TIDA-010956) | 48V, 85A small form-factor three-phase inverter reference design for integrated motor drives | Low-voltage motor inverter | DRV8162L, INA241A, AMC0106M05 | 48 V, 85 A RMS | Reference Design | TI |  |
| [`TIDA-01540`](https://www.ti.com/tool/TIDA-01540) | Three-Phase Inverter Reference Design Using Gate Driver With Built-in Dead Time Insertion | IGBT inverter with built-in dead time | UCC21520, AMC1301, AMC1311 | 10 kW, 200-690 VAC drives | Reference Design | TI |  |
| [`TIDA-01606`](https://www.ti.com/tool/TIDA-01606) | 11-kW, bidirectional three-phase three-level (T-type) inverter and PFC reference design | T-type inverter and PFC | UCC21710, UCC5350, TMS320F28379D | 11 kW, 800 V nominal DC | Reference Design | TI | Also PFC |

## Single-phase, grid-tie

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`SPRABT3`](https://www.ti.com/lit/pdf/sprabt3) | Software Phase Locked Loop Design Using C2000 Microcontrollers for Single Phase Grid Connected Inverter | Software phase-locked loop | C2000 MCUs | General | Application Note | TI |  |
| [`TIDA-010933`](https://www.ti.com/tool/TIDA-010933) | 1.6kW, bidirectional micro inverter based on GaN reference design | GaN micro inverter | LMG2100R044, LMG3522R050, TMS320F28P559SG | 1.6 kW | Reference Design | TI |  |
| [`TIDA-010938`](https://www.ti.com/tool/TIDA-010938) | 10kW, GaN-based single-phase string inverter with battery energy storage system reference design | GaN string inverter with battery port | LMG3522R030, TMCS1123, AMC1302 | 10 kW, 230 VAC, 50-500 V battery | Reference Design | TI | Also BMS and storage |
| [`TIDM-HV-1PH-DCAC`](https://www.ti.com/tool/TIDM-HV-1PH-DCAC) | Single-phase inverter reference design with voltage source and grid connected modes | UPS and grid-connected inverter | TMS320F2837xD, TMS320F28004x | 380 V DC in, 110 / 220 V RMS out | Reference Design | TI | Design guide TIDUAY6 |
