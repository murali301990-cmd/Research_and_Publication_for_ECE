# Power Factor Correction (PFC)

16 documents. [Back to the index](README.md)

## Boundary mode

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`DC2104A`](https://www.analog.com/en/resources/evaluation-hardware-and-software/evaluation-boards-kits/dc2104a.html) | LT8312: Boundary Mode PFC Controller | Boundary-mode boost PFC | LT8312 | 150 W, 90-265 VAC in, 400 V out | Demo Manual | Linear Technology (LTC) | Also AC-DC. Number and title confirmed from analog.com listings; full document not opened |
| [`SLUA644`](https://www.ti.com/lit/pdf/slua644) | PFC THD Reduction and Efficiency Improvement by ZVS or Valley Switching | ZVS and valley-switched PFC | UCD3xxx | 360 W | Application Note | TI |  |

## CCM boost

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`DN143`](https://www.analog.com/media/en/reference-design-documentation/design-notes/dn143.pdf) | Single IC, Power Factor Corrected, Off-Line Supply | PFC plus PWM in one IC | LT1508, LT1509 | Example: 300 W | Design Note | Linear Technology (LTC) | LT1508 is obsolete. Also AC-DC. Number and title confirmed from analog.com listings; full document not opened |
| [`SLUA144`](https://www.ti.com/lit/pdf/slua144) | UC3854 Controlled Power Factor Correction Circuit Design | Average-current-mode boost PFC | UC3854 | 250 W, 80-270 VAC | Application Note | Unitrode | Legacy no. U-134. The PDF does not print SLUA144; the UC3854 datasheet confirms it |
| [`SLUA896`](https://www.ti.com/lit/pdf/slua896) | Power Factor Correction design for On-Board Chargers in Electric Vehicles | Single-phase and two-phase on-board-charger PFC | UCC28070, UCC2818A | 85-270 VAC | Application Note | TI |  |

## Bridgeless totem-pole

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`PMP20873`](https://www.ti.com/tool/PMP20873) | 99% Efficient 1kW GaN-based CCM Totem-pole Power Factor Correction (PFC) Converter Reference Design | GaN CCM totem-pole PFC | LMG3410, UCD3138 | 1 kW | Reference Design | TI |  |
| [`PMP23338`](https://www.ti.com/tool/PMP23338) | 3.6kW single-phase totem-pole bridgeless PFC reference design with e-meter functionality | GaN totem-pole PFC with e-meter | LMG3522R030, TMCS1133, AMC1306M05 | 3.6 kW, 16 A RMS input | Reference Design | TI |  |
| [`TIDA-010062`](https://www.ti.com/tool/TIDA-010062) | 1-kW, 80+ titanium, GaN CCM totem pole bridgeless PFC and half-bridge LLC with LFU reference design | GaN totem-pole PFC plus half-bridge LLC | LMG341x, INA180 | 1 kW, 12 V out | Reference Design | TI | Also AC-DC |
| [`TIDA-010203`](https://www.ti.com/tool/TIDA-010203) | 4-kW single-phase totem pole PFC reference design with C2000 and GaN | GaN CCM totem-pole PFC | LMG342x, TMS320F28004x, OPA607 | 4 kW, 200-277 VAC | Reference Design | TI | Its guide replaces the inrush relay with a MOSFET |
| [`TIDA-01604`](https://www.ti.com/tool/TIDA-01604) | 98.6% Efficiency, 6.6-kW Totem-Pole PFC Reference Design for HEV/EV Onboard Charger | Interleaved SiC totem-pole PFC | TMS320F28004x | 6.6 kW, 240 V input | Reference Design | TI | Three interleaved legs, single-phase input |
| [`TIDM-02008`](https://www.ti.com/tool/TIDM-02008) | Bidirectional high density GaN CCM totem pole PFC using C2000&trade; MCU | Bidirectional interleaved GaN totem-pole PFC | LMG3410R070, TMS320F28004x | 3.3 kW inverter mode, up to 400 V DC | Reference Design | TI | Also DC-AC |

## Three-phase

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`SLLA497`](https://www.ti.com/lit/pdf/slla497) | Power Topology Considerations for Electric Vehicle Charging Stations | Topology comparison: Vienna, NPC, T-type, totem-pole | None (general) | EV charging, levels 1 to 3 | Application Note | TI |  |
| [`TIDM-1000`](https://www.ti.com/tool/TIDM-1000) | Vienna Rectifier-Based Three Phase Power Factor Correction Reference Design Using C2000 MCU | Vienna rectifier | TMS320F28004x | Up to 2.4 kW, 400 VAC line-to-line | Reference Design | TI |  |

## Interleaved boost

| Serial | Official title | Circuit | Key ICs | Power / voltage | Type | Origin | Notes |
|---|---|---|---|---|---|---|---|
| [`SLUA369`](https://www.ti.com/lit/pdf/slua369) | 350-W, Two-Phase Interleaved PFC Pre-Regulator Design Review | Two-phase interleaved boost PFC | UCC28528, UCC28220 | 350 W | Application Note | TI |  |
| [`SLUA712`](https://www.ti.com/lit/pdf/slua712) | Designing a UCD3138 Controlled Interleaved PFC | Digital interleaved boost PFC | UCD3138 | Not confirmed | Application Note | TI |  |
| [`TIDM-2PHILPFC`](https://www.ti.com/tool/TIDM-2PHILPFC) | Two-Phase Interleaved Power Factor Correction Converter Reference Design with Power Metering | Two-phase interleaved PFC with metering | TMS320F28035, UCC27524 | 700 W, 95-265 VAC in, 400 V out | Reference Design | TI |  |
