# AC-DC Converters

15 documents. [Back to the index](README.md)

## Line rectification

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`AN32`](https://www.analog.com/media/en/technical-documentation/application-notes/an32f.pdf) | High Efficiency Linear Regulators | SCR pre-regulator and linear regulator | LT1086 | Not confirmed | Application Note | Linear Technology (LTC) | Number and title confirmed from analog.com listings; full document not opened |
| [`DC1823B`](https://www.analog.com/en/resources/evaluation-hardware-and-software/evaluation-boards-kits/dc1823b.html) | DC1823B Evaluation Board | Single-phase ideal diode bridge | LT4320 | 12-24 VAC or 9-40 V DC in | Demo Manual | Linear Technology (LTC) | Low-voltage AC, not direct mains. Number and title confirmed from analog.com listings; full document not opened |
| [`DC2465A`](https://www.analog.com/en/resources/evaluation-hardware-and-software/evaluation-boards-kits/dc2465a.html) | DC2465A Evaluation Board | Three-phase ideal diode bridge | LT4320-1 | 9-48 VAC line-to-line, 25 A | Demo Manual | Linear Technology (LTC) | Low-voltage AC, not direct mains. Number and title confirmed from analog.com listings; full document not opened |

## Low-power flyback

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`PMP41015`](https://www.ti.com/tool/PMP41015) | 40-W AC-DC isolated power supply reference design for industrial PLC application | Valley-switched industrial flyback | UCC28740, LMR33620 | 40 W, 90-264 VAC in, 24 V and 5 V out | Reference Design | TI |  |
| [`SLUA604`](https://www.ti.com/lit/pdf/slua604) | A High-Efficiency Synchronous Rectifier Flyback for High-Density AC/DC Adapter | Synchronous-rectifier adapter flyback | UCC28610, UCC24610 | 17 W | Application Note | TI |  |
| [`SLUA653`](https://www.ti.com/lit/pdf/slua653) | 5W USB Flyback Design Review/Application Report | Primary-side-regulated USB flyback | UCC28700 | 5 W, 115 / 230 VAC | Application Note | TI |  |
| [`SLUAA66`](https://www.ti.com/lit/pdf/sluaa66) | Practical Feedback Loop Design Considerations for Flyback Converter Using UCC28740 | Flyback feedback loop with TL431 | UCC28740, TL431 | Not confirmed | Application Note | TI |  |
| [`TIDA-00519`](https://www.ti.com/tool/TIDA-00519) | 65W High-efficiency CoC-5 tier2/DOE Level VI AC Adapter | Quasi-resonant adapter flyback | LM5023, UCC24630 | 65 W, universal input | Reference Design | TI |  |
| [`TIDA-00702`](https://www.ti.com/tool/TIDA-00702) | 60W, 24V High Efficiency Industrial Power Supply with Precision Voltage, Current and Power Limit | Quasi-resonant industrial flyback | UCC28740, UCC24630 | 60 W, 85-265 VAC in, 24 V out | Reference Design | TI |  |
| [`TIDA-00709`](https://www.ti.com/tool/TIDA-00709) | 36W, Universal Input, >90% Efficiency, Dual Output Aux Supply Ref Design for PSU | Dual-output auxiliary flyback | UCC28740, UCC24636 | 36 W, universal input | Reference Design | TI |  |

## Fundamentals

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`SNVA006`](https://www.ti.com/lit/pdf/snva006) | AN-556 Introduction to Power Supplies | Line-powered supply basics | None (general) | 115 / 230 VAC | Application Note | National | Legacy no. AN-556 |

## PFC plus isolated stage

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`TIDA-010015`](https://www.ti.com/tool/TIDA-010015) | 94.5% Efficiency, 500W industrial AC-DC reference design | Interleaved PFC plus LLC | UCC28064A, UCC256301, UCC24612 | 500 W, 24 V out | Reference Design | TI |  |
| [`TIDA-010047`](https://www.ti.com/tool/TIDA-010047) | 22-W/in3, 93.1% peak efficiency, 100-W USB-PD 3.0 AC/DC adapter reference design with Si MOSFET | PFC plus silicon active-clamp flyback | UCC28056, UCC28780, UCC24612 | 100 W, 100-240 VAC | Reference Design | TI |  |
| [`TIDA-01495`](https://www.ti.com/tool/TIDA-01495) | 480W, <17 mm, Thin Profile, 94% Efficiency, Fast Transient Response AC/DC SMPS Reference Design | Interleaved PFC plus LLC | UCC28063A, UCC256301, UCC24612 | 480 W, 24 V out | Reference Design | TI |  |
| [`TIDA-01623`](https://www.ti.com/tool/TIDA-01623) | 30-W/in3, 93.4% efficiency, 100-W AC/DC adapter reference design | PFC plus GaN active-clamp flyback | UCC28056, UCC28780, UCC24612 | 100 W, 100-240 VAC | Reference Design | TI |  |
