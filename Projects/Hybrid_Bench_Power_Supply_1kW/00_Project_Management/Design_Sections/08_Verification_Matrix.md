# Section 8: App Notes Library Cross-Reference & Verification Matrix

**Status:** not started

Values, names and thresholds come from [Section 0](00_System_Overview.md). Change them there first.

## 8.1 Mapping of Official TI & Analog Devices Application Notes (`app_notes.csv`) to Sections 1–7

<!-- app-notes:start -->
| Section | id | Document | Official title | Key ICs | Use it for | Opened when verified? |
|---|---|---|---|---|---|---|
| 0 | PFC-TI-009 | [TIDA-010062](https://www.ti.com/tool/TIDA-010062) | 1-kW, 80+ titanium, GaN CCM totem pole bridgeless PFC and half-bridge LLC with LFU reference design | LMG341x, INA180 | Closest whole system: 1 kW PFC followed by a half-bridge LLC | Yes |
| 0 | ACDC-TI-009 | [TIDA-010015](https://www.ti.com/tool/TIDA-010015) | 94.5% Efficiency, 500W industrial AC-DC reference design | UCC28064A, UCC256301, UCC24612 | PFC plus LLC partition at 500 W | Yes |
| 0 | BMS-TI-012 | [TIDA-010208](https://www.ti.com/tool/TIDA-010208) | 10s-16s battery pack reference design with accurate cell measurement and high-side MOSFET control | BQ76952, BQ77216 | 16-cell pack block with high-side FET control | Yes |
| 0 | DCAC-TI-011 | [TIDA-01540](https://www.ti.com/tool/TIDA-01540) | Three-Phase Inverter Reference Design Using Gate Driver With Built-in Dead Time Insertion | UCC21520, AMC1301, AMC1311 | Isolated gate drive and isolated sensing across the mains barrier | Yes |
| 0 | SMPS-ADI-007 | [AN155](https://www.analog.com/media/en/technical-documentation/application-notes/an155f.pdf) | Fault Log Decoding with Linduino PSM | LTC2974, LTC2980 | How a fault log is stored and decoded | No, listing only |
| 1 | PFC-TI-001 | [SLUA144](https://www.ti.com/lit/pdf/slua144) | UC3854 Controlled Power Factor Correction Circuit Design | UC3854 | Average-current-mode CCM boost design steps | Yes |
| 1 | PFC-TI-008 | [SLUA896](https://www.ti.com/lit/pdf/slua896) | Power Factor Correction design for On-Board Chargers in Electric Vehicles | UCC28070, UCC2818A | PFC sizing for 85-270 V AC input | Yes |
| 1 | PFC-TI-010 | [TIDA-010203](https://www.ti.com/tool/TIDA-010203) | 4-kW single-phase totem pole PFC reference design with C2000 and GaN | LMG342x, TMS320F28004x, OPA607 | PFC controlled by a C2000 device | Yes |
| 1 | PFC-TI-014 | [TIDM-2PHILPFC](https://www.ti.com/tool/TIDM-2PHILPFC) | Two-Phase Interleaved Power Factor Correction Converter Reference Design with Power Metering | TMS320F28035, UCC27524 | PFC with built-in power metering (Add-On 1C) | Yes |
| 1 | PFC-TI-006 | [SLUA644](https://www.ti.com/lit/pdf/slua644) | PFC THD Reduction and Efficiency Improvement by ZVS or Valley Switching | UCD3xxx | Lowering THD | Yes |
| 1 | DCAC-TI-004 | [SPRABT3](https://www.ti.com/lit/pdf/sprabt3) | Software Phase Locked Loop Design Using C2000 Microcontrollers for Single Phase Grid Connected Inverter | C2000 MCUs | Line synchronisation in software | Yes |
| 1 | SMPS-ADI-003 | [AN139](https://www.analog.com/en/resources/app-notes/an-139.html) | Power Supply Layout and EMI | None (general) | Layout and EMI for the front end | No, listing only |
| 1 | GATE-TI-001 | [SLUA618](https://www.ti.com/lit/pdf/slua618) | Fundamentals of MOSFET and IGBT Gate Driver Circuits | None (general) | Gate drive basics | Yes |
| 2 | SMPS-TI-011 | [SLUP263](https://www.ti.com/lit/slup263) | Designing an LLC Resonant Half-Bridge Power Converter | Not confirmed | LLC half-bridge design method | No, needs a TI login |
| 2 | SMPS-TI-007 | [SLUA923](https://www.ti.com/lit/pdf/slua923) | Improving ZVS and Efficiency in LLC Converters | UCC256301, UCC24624 | ZVS margin and efficiency in LLC converters | Yes |
| 2 | PFC-TI-009 | [TIDA-010062](https://www.ti.com/tool/TIDA-010062) | 1-kW, 80+ titanium, GaN CCM totem pole bridgeless PFC and half-bridge LLC with LFU reference design | LMG341x, INA180 | 1 kW half-bridge LLC example | Yes |
| 2 | ACDC-TI-009 | [TIDA-010015](https://www.ti.com/tool/TIDA-010015) | 94.5% Efficiency, 500W industrial AC-DC reference design | UCC28064A, UCC256301, UCC24612 | LLC with synchronous rectifier controller | Yes |
| 2 | ACDC-TI-011 | [TIDA-01495](https://www.ti.com/tool/TIDA-01495) | 480W, <17 mm, Thin Profile, 94% Efficiency, Fast Transient Response AC/DC SMPS Reference Design | UCC28063A, UCC256301, UCC24612 | LLC with fast load response | Yes |
| 2 | GATE-TI-005 | [SLUA778](https://www.ti.com/lit/pdf/slua778) | UCC21520: A Universal Isolated Gate Driver with Fast Dynamic Response | UCC21520 | Isolated half-bridge gate driver | Yes |
| 2 | GATE-TI-007 | [SLUA909](https://www.ti.com/lit/pdf/slua909) | Common Mode Transient Immunity (CMTI) for UCC2122x Isolated Gate Drivers | UCC2122x | Common-mode transient immunity of the driver | Yes |
| 3 | BMS-TI-012 | [TIDA-010208](https://www.ti.com/tool/TIDA-010208) | 10s-16s battery pack reference design with accurate cell measurement and high-side MOSFET control | BQ76952, BQ77216 | 10s-16s pack reference design | Yes |
| 3 | BMS-TI-005 | [SLUA952](https://www.ti.com/lit/pdf/slua952) | Parallel Paths with the BQ76952 Battery Monitor Family | BQ76952 | Parallel charge and discharge paths with BQ76952 | Yes |
| 3 | BMS-TI-007 | [SLUA991](https://www.ti.com/lit/pdf/slua991) | Easy Configuration of BQ76942, BQ76952 Battery Monitors | BQ76942, BQ76952 | Setting up BQ76952 protections | Yes |
| 3 | BMS-TI-008 | [SLUAA09](https://www.ti.com/lit/pdf/sluaa09) | Multiple FETs with the BQ769x2 Battery Monitors | BQ76942, BQ76952 | Driving several pack FETs | Yes |
| 3 | BMS-TI-009 | [SLUAA81](https://www.ti.com/lit/pdf/sluaa81) | Cell Balancing With BQ769x2 Battery Monitors | BQ76942, BQ76952, BQ769142 | Passive cell balancing (Add-On 3C) | Yes |
| 3 | BMS-TI-010 | [SLVA729](https://www.ti.com/lit/pdf/slva729) | FET Configurations for the bq76200 High-Side N-Channel FET Driver | bq76200, BQ76940, bq78350 | High-side FET arrangements for 48 V packs | Yes |
| 3 | BMS-ADI-008 | [DC2350B](https://www.analog.com/en/resources/evaluation-hardware-and-software/evaluation-boards-kits/dc2350b.html) | LTC6813-1 Demo Board / 18-Channel Battery-Stack Monitor with Daisy-Chain Interface | LTC6813-1 | LTC6813-1 cell monitor board | No, listing only |
| 3 | BMS-ADI-001 | [CN-0235](https://www.analog.com/en/resources/reference-designs/circuits-from-the-lab/cn0235.html) | Fully Isolated Lithium Ion Battery Monitoring and Protection System | AD7280A, AD8280, ADuM1400, ADuM1401, ADuM5404 | Second protection path independent of the monitor | Yes |
| 3 | DCDC-TI-008 | [SLVA372](https://www.ti.com/lit/pdf/slva372) | Basic Calculation of a Boost Converter's Power Stage | None (general) | Boost sizing for the pack charger | Yes |
| 4 | DCDC-TI-009 | [SLVA477](https://www.ti.com/lit/pdf/slva477) | Basic Calculation of a Buck Converter's Power Stage | None (general) | Buck region sizing | Yes |
| 4 | DCDC-TI-008 | [SLVA372](https://www.ti.com/lit/pdf/slva372) | Basic Calculation of a Boost Converter's Power Stage | None (general) | Boost region sizing | Yes |
| 4 | SMPS-ADI-006 | [AN149](https://www.analog.com/en/resources/app-notes/an-149.html) | Modeling and Loop Compensation Design of Switching Mode Power Supplies | None (general) | Loop compensation | No, listing only |
| 4 | ACDC-ADI-001 | [AN32](https://www.analog.com/media/en/technical-documentation/application-notes/an32f.pdf) | High Efficiency Linear Regulators | LT1086 | Switching pre-regulator ahead of a linear regulator | No, listing only |
| 4 | SMPS-ADI-001 | [AN118](https://www.analog.com/media/en/technical-documentation/application-notes/AN118fb.pdf) | High Voltage, Low Noise, DC/DC Converters | Not confirmed | Low-noise high-voltage outputs | No, listing only |
| 4 | SMPS-ADI-011 | [AN70](https://www.analog.com/media/en/technical-documentation/application-notes/an70.pdf) | A Monolithic Switching Regulator with 100µV Output Noise | LT1533 | Very low switching noise | No, listing only |
| 4 | SMPS-ADI-002 | [AN136](https://www.analog.com/en/resources/app-notes/an-136.html) | PCB Layout Considerations for Non-Isolated Switching Power Supplies | None (general) | Layout of non-isolated converters | No, listing only |
| 4 | GATE-TI-006 | [SLUA887](https://www.ti.com/lit/pdf/slua887) | Bootstrap Circuitry Selection for Half-Bridge Configurations | UCC27710 | Bootstrap sizing for half bridges | Yes |
| 5 | DCDC-TI-012 | [SNVA761](https://www.ti.com/lit/pdf/snva761) | How to Design Flyback Converter With LM3481 Boost Controller | LM3481 | Flyback design with a boost controller | Yes |
| 5 | DCDC-TI-014 | [SNVA866](https://www.ti.com/lit/pdf/snva866) | How to Design an Isolated Flyback Using the LM5155 | LM5155 | Isolated flyback design | Yes |
| 5 | SMPS-TI-010 | [SLUP254](https://www.ti.com/lit/pdf/slup254) | Under the Hood of Flyback SMPS Designs | None (general) | Flyback behaviour and stresses | Yes |
| 5 | DCDC-ADI-003 | [AN-1106](https://www.analog.com/media/en/technical-documentation/application-notes/AN-1106.pdf) | An Improved Topology for Creating Split Rails from a Single Input Voltage | ADP161x | Split positive and negative rails | No, listing only |
| 5 | DCDC-ADI-007 | [APP 2400](https://www.analog.com/en/resources/technical-articles/a-compact-3672v-dc-input-33v10a-output-power-supplyrn.html) | A Compact 36-72V DC Input, 3.3V/10A Output Power Supply | MAX5052A | 36-72 V input to 3.3 V | No, listing only |
| 5 | ACDC-TI-010 | [TIDA-010047](https://www.ti.com/tool/TIDA-010047) | 22-W/in3, 93.1% peak efficiency, 100-W USB-PD 3.0 AC/DC adapter reference design with Si MOSFET | UCC28056, UCC28780, UCC24612 | 100 W USB-PD power stage | Yes |
| 6 | DCDC-TI-015 | [SPRABU2](https://www.ti.com/lit/pdf/sprabu2) | Peak Current Control Realization for Boost Circuit Based On C2000 MCU | TMS320F28027 | Peak current control on a C2000 device | Yes |
| 6 | PFC-TI-010 | [TIDA-010203](https://www.ti.com/tool/TIDA-010203) | 4-kW single-phase totem pole PFC reference design with C2000 and GaN | LMG342x, TMS320F28004x, OPA607 | PWM and ADC timing in a C2000 PFC | Yes |
| 6 | PFC-TI-012 | [TIDM-02008](https://www.ti.com/tool/TIDM-02008) | Bidirectional high density GaN CCM totem pole PFC using C2000&trade; MCU | LMG3410R070, TMS320F28004x | Digital control of a CCM PFC | Yes |
| 6 | DCAC-TI-004 | [SPRABT3](https://www.ti.com/lit/pdf/sprabt3) | Software Phase Locked Loop Design Using C2000 Microcontrollers for Single Phase Grid Connected Inverter | C2000 MCUs | Line-synchronised interrupt code | Yes |
| 6 | DCAC-ADI-002 | [AN-1265](https://www.analog.com/en/resources/app-notes/an-1265.html) | Isolated Motor Control Feedback Using the ADSP-CM402F/ADSP-CM403F/ADSP-CM407F/ADSP-CM408F Sinc Filters and the AD7403 | ADSP-CM402F, ADSP-CM403F, ADSP-CM407F, ADSP-CM408F, AD7403 | Isolated current feedback timing | No, listing only |
| 7 | DCAC-TI-006 | [TIDA-00366](https://www.ti.com/tool/TIDA-00366) | Reference design for reinforced isolation 3-phase inverter with current, voltage and temp protection | UCC21530, AMC1301, AMC1311, TMS320F28027 | Reinforced isolation of current and voltage sensing | Yes |
| 7 | DCAC-TI-011 | [TIDA-01540](https://www.ti.com/tool/TIDA-01540) | Three-Phase Inverter Reference Design Using Gate Driver With Built-in Dead Time Insertion | UCC21520, AMC1301, AMC1311 | Gate driver with built-in dead time | Yes |
| 7 | GATE-TI-007 | [SLUA909](https://www.ti.com/lit/pdf/slua909) | Common Mode Transient Immunity (CMTI) for UCC2122x Isolated Gate Drivers | UCC2122x | Noise immunity across the isolation barrier | Yes |
| 7 | ACDC-TI-008 | [TIDA-00709](https://www.ti.com/tool/TIDA-00709) | 36W, Universal Input, >90% Efficiency, Dual Output Aux Supply Ref Design for PSU | UCC28740, UCC24636 | Universal-input auxiliary supply with two outputs | Yes |
| 7 | SMPS-ADI-007 | [AN155](https://www.analog.com/media/en/technical-documentation/application-notes/an155f.pdf) | Fault Log Decoding with Linduino PSM | LTC2974, LTC2980 | Black-box fault log | No, listing only |
| 7 | SMPS-ADI-002 | [AN136](https://www.analog.com/en/resources/app-notes/an-136.html) | PCB Layout Considerations for Non-Isolated Switching Power Supplies | None (general) | Ground and power loop layout | No, listing only |
<!-- app-notes:end -->

## 8.2 MATLAB/Simulink & PLECS Fault-Injection Verification Checklist

_To be written._
