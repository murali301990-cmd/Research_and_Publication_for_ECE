# Switch-Mode Power Supplies (SMPS)

25 documents. [Back to the index](README.md)

## Noise, EMI and layout

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`AN118`](https://www.analog.com/media/en/technical-documentation/application-notes/AN118fb.pdf) | High Voltage, Low Noise, DC/DC Converters | High-voltage low-noise DC/DC | Not confirmed | Up to 1 kV output | Application Note | Linear Technology (LTC) | Number and title confirmed from analog.com listings; full document not opened |
| [`AN136`](https://www.analog.com/en/resources/app-notes/an-136.html) | PCB Layout Considerations for Non-Isolated Switching Power Supplies | PCB layout of non-isolated converters | None (general) | General | Application Note | Linear Technology (LTC) | Number and title confirmed from analog.com listings; full document not opened |
| [`AN139`](https://www.analog.com/en/resources/app-notes/an-139.html) | Power Supply Layout and EMI | Supply layout and EMI | None (general) | General | Application Note | Linear Technology (LTC) | Number and title confirmed from analog.com listings; full document not opened |
| [`AN144`](https://www.analog.com/media/en/technical-documentation/application-notes/an144f.pdf) | Reduce EMI and Improve Efficiency with Silent Switcher Designs | Silent Switcher buck | LT8614 | Not confirmed | Application Note | Linear Technology (LTC) | Number and title confirmed from analog.com listings; full document not opened |
| [`AN70`](https://www.analog.com/media/en/technical-documentation/application-notes/an70.pdf) | A Monolithic Switching Regulator with 100µV Output Noise | Low-noise switching regulator | LT1533 | 100 µV output noise | Application Note | Linear Technology (LTC) | Number and title confirmed from analog.com listings; full document not opened |

## Fundamentals

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`AN140`](https://www.analog.com/media/en/technical-documentation/app-notes/an140.pdf) | Basic Concepts of Linear Regulator and Switching Mode Power Supplies | Linear regulator and buck basics | None (general) | General | Application Note | Linear Technology (LTC) | Number and title confirmed from analog.com listings; full document not opened |
| [`AN25`](https://www.analog.com/media/en/technical-documentation/application-notes/an25fa.pdf) | Switching Regulators for Poets | LT1070-based switching regulators | LT1070 | Not confirmed | Application Note | Linear Technology (LTC) | Number and title confirmed from analog.com listings; full document not opened |
| [`AN30`](https://www.analog.com/media/en/technical-documentation/application-notes/an30fa.pdf) | Switching Regulator Circuit Collection | Circuit collection, 12 topologies | LT1070 | Not confirmed | Application Note | Linear Technology (LTC) | Also covers off-line, battery and flyback circuits. Number and title confirmed from analog.com listings; full document not opened |
| [`AN35`](https://www.analog.com/media/en/technical-documentation/application-notes/an35f.pdf) | Step-Down Switching Regulators | Step-down (buck) regulators | LT1070 | Not confirmed | Application Note | Linear Technology (LTC) | Number and title confirmed from analog.com listings; full document not opened |
| [`SLUP206`](https://www.ti.com/lit/slup206) | Under the Hood of Low-Voltage DC/DC Converters | Low-voltage synchronous buck | Not confirmed | Low-voltage DC/DC | Seminar Paper | TI | TI login needed to open; number and title confirmed on TI's seminar library page |
| [`SNVA559`](https://www.ti.com/lit/pdf/snva559) | Switching regulator fundamentals | Buck, boost and flyback basics | None (general) | General | Application Note | TI |  |

## Control and compensation

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`AN149`](https://www.analog.com/en/resources/app-notes/an-149.html) | Modeling and Loop Compensation Design of Switching Mode Power Supplies | Small-signal model and loop design | None (general) | General | Application Note | Linear Technology (LTC) | Number and title confirmed from analog.com listings; full document not opened |
| [`SLUA110`](https://www.ti.com/lit/pdf/slua110) | Practical Considerations in Current Mode Power Supplies | Current-mode off-line supply | UC3611, UC1825, UC1707 | Example: 85-132 VAC in, 5 V / 45 A out | Application Note | Unitrode | Legacy no. U-111 |
| [`SLUA143`](https://www.ti.com/lit/pdf/slua143) | UC3842/3/4/5 Provides Low-Cost Current-Mode Control | Current-mode PWM controller circuits | UC3842, UC3843, UC3844, UC3845 | Not confirmed | Application Note | Unitrode | Legacy no. U-100A |
| [`SLUP340`](https://www.ti.com/lit/pdf/slup340) | Switch-mode power converter compensation made easy | Loop compensation of buck, boost and flyback | None (general) | General | Seminar Paper | TI |  |

## Digital telemetry

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`AN155`](https://www.analog.com/media/en/technical-documentation/application-notes/an155f.pdf) | Fault Log Decoding with Linduino PSM | Power-system-manager fault logs | LTC2974, LTC2980 | Not applicable | Application Note | Linear Technology (LTC) | Number and title confirmed from analog.com listings; full document not opened |

## Soft-switched and resonant

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`SLUA107`](https://www.ti.com/lit/pdf/slua107) | Phase-Shifted Full-Bridge, Zero-Voltage Transition Design Considerations | Phase-shifted full bridge, ZVT | UCC28950 | Not confirmed | Application Note | TI | Dated 1999; origin not stated in the PDF |
| [`SLUA560`](https://www.ti.com/lit/pdf/slua560) | UCC28950/UCC28951 600-W, Phase-Shifted, Full-Bridge Application Note | Phase-shifted full bridge | UCC28950, UCC28951 | 600 W | Application Note | TI |  |
| [`SLUA923`](https://www.ti.com/lit/pdf/slua923) | Improving ZVS and Efficiency in LLC Converters | LLC converter | UCC256301, UCC24624 | Example: 120 W | Application Note | TI |  |
| [`SLUP263`](https://www.ti.com/lit/slup263) | Designing an LLC Resonant Half-Bridge Power Converter | LLC half bridge | Not confirmed | Not confirmed | Seminar Paper | TI | SEM1900 Topic 3. TI login needed to open; number and title confirmed on TI's seminar library page |
| [`SLUP414`](https://www.ti.com/lit/pdf/slup414) | Phase-Shifted Full-Bridge Converter Fundamentals | Phase-shifted full bridge | None (general) | Server power class | Seminar Paper | TI |  |

## Isolated hard-switched

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`SLUA303`](https://www.ti.com/lit/pdf/slua303) | Designing for High Efficiency with the Active Clamp UCC2891 PWM Controller | Active-clamp forward | UCC2891 | 50-500 W class, 36-72 V in | Application Note | TI |  |
| [`SLUA535`](https://www.ti.com/lit/pdf/slua535) | Understanding and Designing an Active Clamp Current Mode Controlled Converter Using the UCC2897A | Active-clamp forward | UCC2897A | 50-500 W class | Application Note | TI |  |
| [`SLUA982`](https://www.ti.com/lit/pdf/slua982) | Debugging UCC28780 ACF Converter Start-up Issues | Active-clamp flyback | UCC28780 | Not confirmed | Application Note | TI | Also AC-DC. Start-up debugging guide, not a design procedure |
| [`SLUP254`](https://www.ti.com/lit/pdf/slup254) | Under the Hood of Flyback SMPS Designs | Flyback converter | None (general) | General | Seminar Paper | TI | SEM1900 Topic 1, presentation version |
