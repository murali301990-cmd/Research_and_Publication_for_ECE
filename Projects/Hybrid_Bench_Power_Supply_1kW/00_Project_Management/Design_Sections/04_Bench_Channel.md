# Section 4: Stage 4 — Programmable 0–60 V / 0–20 A Precision Bench Channel

**Status:** not started

Values, names and thresholds come from [Section 0](00_System_Overview.md). Change them there first.

## 4.1 Hybrid Stage Design (4-Switch Buck-Boost Pre-Regulator + Parallel Linear Pass-Bank)

_To be written._

## 4.2 Flowchart 4: Stage 4 CC/CV/CP Arbitration, Protection & Lab Add-On Logic

_To be written._

## 4.3 Seamless Buck / Transition / Boost Region Selection ($V_{\text{pre}} = V_{\text{out}} + 2.5\text{ V}$)

_To be written._

## 4.4 Stage 4 Protection Sub-Circuits

_To be written._

### Prot 4.1: Hardware OVP Active Crowbar & Fast Output Bleeder ($V_{\text{set}} + 10\%$ or 63 V Max)

_To be written._

### Prot 4.2: Reverse-Polarity & External Battery Back-Feed Blocking (Back-to-Back Output MOSFETs)

_To be written._

### Prot 4.3: Output Isolation Relay & Hardware `REMOTE_INHIBIT` Interlock

_To be written._

### Prot 4.4: Linear Pass-Bank Safe Operating Area (SOA) & Thermal Foldback

_To be written._

### Prot 4.5: Open-Sense Wire & Sense-Short Protection (Clamping Diodes + Local Sense Auto-Fallback)

_To be written._

## 4.5 Stage 4 Add-On Modules

_To be written._

### Add-On 4A: Programmable Electronic Fuse (eFuse) & I²t Thermal Trip Curve

_To be written._

### Add-On 4B: Arbitrary Waveform / Multi-Step Sequence Generator & `TRIG_IN` Sync

_To be written._

### Add-On 4C: Foldback Current Limiting for Short-Circuit Testing

_To be written._

### Add-On 4D: 4-Wire Kelvin Remote Sense Compensation (Up to 2.0 V Drop)

_To be written._

## Library documents for this section

<!-- app-notes:start -->
| id | Document | Official title | Key ICs | Use it for | Opened when verified? |
|---|---|---|---|---|---|
| DCDC-TI-009 | [SLVA477](https://www.ti.com/lit/pdf/slva477) | Basic Calculation of a Buck Converter's Power Stage | None (general) | Buck region sizing | Yes |
| DCDC-TI-008 | [SLVA372](https://www.ti.com/lit/pdf/slva372) | Basic Calculation of a Boost Converter's Power Stage | None (general) | Boost region sizing | Yes |
| SMPS-ADI-006 | [AN149](https://www.analog.com/en/resources/app-notes/an-149.html) | Modeling and Loop Compensation Design of Switching Mode Power Supplies | None (general) | Loop compensation | No, listing only |
| ACDC-ADI-001 | [AN32](https://www.analog.com/media/en/technical-documentation/application-notes/an32f.pdf) | High Efficiency Linear Regulators | LT1086 | Switching pre-regulator ahead of a linear regulator | No, listing only |
| SMPS-ADI-001 | [AN118](https://www.analog.com/media/en/technical-documentation/application-notes/AN118fb.pdf) | High Voltage, Low Noise, DC/DC Converters | Not confirmed | Low-noise high-voltage outputs | No, listing only |
| SMPS-ADI-011 | [AN70](https://www.analog.com/media/en/technical-documentation/application-notes/an70.pdf) | A Monolithic Switching Regulator with 100µV Output Noise | LT1533 | Very low switching noise | No, listing only |
| SMPS-ADI-002 | [AN136](https://www.analog.com/en/resources/app-notes/an-136.html) | PCB Layout Considerations for Non-Isolated Switching Power Supplies | None (general) | Layout of non-isolated converters | No, listing only |
| GATE-TI-006 | [SLUA887](https://www.ti.com/lit/pdf/slua887) | Bootstrap Circuitry Selection for Half-Bridge Configurations | UCC27710 | Bootstrap sizing for half bridges | Yes |
<!-- app-notes:end -->
