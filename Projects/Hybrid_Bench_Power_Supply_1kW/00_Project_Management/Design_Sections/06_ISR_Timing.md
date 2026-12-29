# Section 6: Cycle-by-Cycle Execution & Multi-Rate ISR Timing

**Status:** not started

Values, names and thresholds come from [Section 0](00_System_Overview.md). Change them there first.

## 6.1 Flowchart 6: Cycle-by-Cycle Master Timing & Decimation Flow ($T_s = 15.38\ \mu\text{s}$ @ 65 kHz)

_To be written._

## 6.2 Sub-Cycle Protection Timing (Leading-Edge Blanking `LEB` 0–2 µs, Mid-Point ADC SOC at 7.69 µs, Asynchronous Trip-Zone Bypass)

_To be written._

## 6.3 Multi-Rate Loop Synchronization Table (65 kHz Inner ISR, 6.5 kHz 10:1 Outer ISR, 1 kHz 65:1 Supervisor, 130 kHz Buck-Boost)

_To be written._

## Library documents for this section

<!-- app-notes:start -->
| id | Document | Official title | Key ICs | Use it for | Opened when verified? |
|---|---|---|---|---|---|
| DCDC-TI-015 | [SPRABU2](https://www.ti.com/lit/pdf/sprabu2) | Peak Current Control Realization for Boost Circuit Based On C2000 MCU | TMS320F28027 | Peak current control on a C2000 device | Yes |
| PFC-TI-010 | [TIDA-010203](https://www.ti.com/tool/TIDA-010203) | 4-kW single-phase totem pole PFC reference design with C2000 and GaN | LMG342x, TMS320F28004x, OPA607 | PWM and ADC timing in a C2000 PFC | Yes |
| PFC-TI-012 | [TIDM-02008](https://www.ti.com/tool/TIDM-02008) | Bidirectional high density GaN CCM totem pole PFC using C2000&trade; MCU | LMG3410R070, TMS320F28004x | Digital control of a CCM PFC | Yes |
| DCAC-TI-004 | [SPRABT3](https://www.ti.com/lit/pdf/sprabt3) | Software Phase Locked Loop Design Using C2000 Microcontrollers for Single Phase Grid Connected Inverter | C2000 MCUs | Line-synchronised interrupt code | Yes |
| DCAC-ADI-002 | [AN-1265](https://www.analog.com/en/resources/app-notes/an-1265.html) | Isolated Motor Control Feedback Using the ADSP-CM402F/ADSP-CM403F/ADSP-CM407F/ADSP-CM408F Sinc Filters and the AD7403 | ADSP-CM402F, ADSP-CM403F, ADSP-CM407F, ADSP-CM408F, AD7403 | Isolated current feedback timing | No, listing only |
<!-- app-notes:end -->
