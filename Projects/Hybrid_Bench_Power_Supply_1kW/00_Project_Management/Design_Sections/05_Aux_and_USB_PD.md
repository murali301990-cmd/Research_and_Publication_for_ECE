# Section 5: Stage 5 — Isolated Auxiliary Rails & USB-C PD 3.1 Port

**Status:** not started

Values, names and thresholds come from [Section 0](00_System_Overview.md). Change them there first.

## 5.1 Auxiliary Converter & PD Power Stage Specifications (±15 V, 5 V/3.3 V, 100 W USB-C PD 3.1)

_To be written._

## 5.2 Flowchart 5: Stage 5 Auxiliary Power, PD Negotiation & Per-Rail Protection Logic

_To be written._

## 5.3 Stage 5 Protection Sub-Circuits

_To be written._

### Prot 5.1: Per-Rail Solid-State Electronic Fuse (eFuse) for ±15 V, 5 V/3.3 V, and USB-PD

_To be written._

### Prot 5.2: Bipolar Anti-Latch-Up Tracking Clamp (Schottky Cross-Clamps + Symmetric ±15 V Ramp)

_To be written._

### Prot 5.3: USB-C CC1/CC2 Overvoltage & ESD Protection (24 V VBUS-Short Tolerance)

_To be written._

## 5.4 Stage 5 Add-On Modules

_To be written._

### Add-On 5A: Dynamic USB-C PD 3.1 Profile Negotiation & Low-SoC UPS Power Derating

_To be written._

### Add-On 5B: Per-Rail Live Current/Power Telemetry & Independent Enable Toggles

_To be written._

## Library documents for this section

<!-- app-notes:start -->
| id | Document | Official title | Key ICs | Use it for | Opened when verified? |
|---|---|---|---|---|---|
| DCDC-TI-012 | [SNVA761](https://www.ti.com/lit/pdf/snva761) | How to Design Flyback Converter With LM3481 Boost Controller | LM3481 | Flyback design with a boost controller | Yes |
| DCDC-TI-014 | [SNVA866](https://www.ti.com/lit/pdf/snva866) | How to Design an Isolated Flyback Using the LM5155 | LM5155 | Isolated flyback design | Yes |
| SMPS-TI-010 | [SLUP254](https://www.ti.com/lit/pdf/slup254) | Under the Hood of Flyback SMPS Designs | None (general) | Flyback behaviour and stresses | Yes |
| DCDC-ADI-003 | [AN-1106](https://www.analog.com/media/en/technical-documentation/application-notes/AN-1106.pdf) | An Improved Topology for Creating Split Rails from a Single Input Voltage | ADP161x | Split positive and negative rails | No, listing only |
| DCDC-ADI-007 | [APP 2400](https://www.analog.com/en/resources/technical-articles/a-compact-3672v-dc-input-33v10a-output-power-supplyrn.html) | A Compact 36-72V DC Input, 3.3V/10A Output Power Supply | MAX5052A | 36-72 V input to 3.3 V | No, listing only |
| ACDC-TI-010 | [TIDA-010047](https://www.ti.com/tool/TIDA-010047) | 22-W/in3, 93.1% peak efficiency, 100-W USB-PD 3.0 AC/DC adapter reference design with Si MOSFET | UCC28056, UCC28780, UCC24612 | 100 W USB-PD power stage | Yes |
<!-- app-notes:end -->
