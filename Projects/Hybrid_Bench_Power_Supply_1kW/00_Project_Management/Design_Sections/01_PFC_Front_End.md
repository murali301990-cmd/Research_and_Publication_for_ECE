# Section 1: Stage 1 — Universal AC-DC Front-End & 1 kW CCM Boost PFC

**Status:** not started

Values, names and thresholds come from [Section 0](00_System_Overview.md). Change them there first.

## 1.1 Power Stage Calculations (Inductor, MOSFETs, Boost Diode, 400 V Bulk Capacitor, EMI Filter)

_To be written._

## 1.2 Flowchart 1: Stage 1 Internal Control, Protection & Add-On Execution Logic

_To be written._

## 1.3 Dual-Loop Compensator Design (65 kHz Mid-Point Current Loop + 6.5 kHz 100/120 Hz Notch-Filtered Voltage Loop)

_To be written._

## 1.4 Stage 1 Protection Sub-Circuits

_To be written._

### Prot 1.1: Input Surge & Transient Clamp (MOV + GDT + CM/DM EMI Choke)

_To be written._

### Prot 1.2: Inrush Current Limiter (NTC Thermistor + Zero-Crossing Bypass Relay + Weld Detection)

_To be written._

### Prot 1.3: AC Missing-Cycle / Brownout / Overvoltage Lockout ($V_{\text{AC}} < 75\text{ V}$ or > 275 V)

_To be written._

### Prot 1.4: 400 V Bulk Bus OVP & Cycle-by-Cycle Inductor Peak Current Limit (Comparator → HRPWM Trip Zone)

_To be written._

## 1.5 Stage 1 Add-On Modules

_To be written._

### Add-On 1A: Grid Sag Ride-Through (Voltage Integrator Freeze)

_To be written._

### Add-On 1B: Light-Load Burst / Phase-Shedding Mode (< 10% Load)

_To be written._

### Add-On 1C: Real-Time AC Line Metering ($V_{\text{rms}}, I_{\text{rms}}, \text{PF}, \text{THD}$)

_To be written._

## Library documents for this section

<!-- app-notes:start -->
| id | Document | Official title | Key ICs | Use it for | Opened when verified? |
|---|---|---|---|---|---|
| PFC-TI-001 | [SLUA144](https://www.ti.com/lit/pdf/slua144) | UC3854 Controlled Power Factor Correction Circuit Design | UC3854 | Average-current-mode CCM boost design steps | Yes |
| PFC-TI-008 | [SLUA896](https://www.ti.com/lit/pdf/slua896) | Power Factor Correction design for On-Board Chargers in Electric Vehicles | UCC28070, UCC2818A | PFC sizing for 85-270 V AC input | Yes |
| PFC-TI-010 | [TIDA-010203](https://www.ti.com/tool/TIDA-010203) | 4-kW single-phase totem pole PFC reference design with C2000 and GaN | LMG342x, TMS320F28004x, OPA607 | PFC controlled by a C2000 device | Yes |
| PFC-TI-014 | [TIDM-2PHILPFC](https://www.ti.com/tool/TIDM-2PHILPFC) | Two-Phase Interleaved Power Factor Correction Converter Reference Design with Power Metering | TMS320F28035, UCC27524 | PFC with built-in power metering (Add-On 1C) | Yes |
| PFC-TI-006 | [SLUA644](https://www.ti.com/lit/pdf/slua644) | PFC THD Reduction and Efficiency Improvement by ZVS or Valley Switching | UCD3xxx | Lowering THD | Yes |
| DCAC-TI-004 | [SPRABT3](https://www.ti.com/lit/pdf/sprabt3) | Software Phase Locked Loop Design Using C2000 Microcontrollers for Single Phase Grid Connected Inverter | C2000 MCUs | Line synchronisation in software | Yes |
| SMPS-ADI-003 | [AN139](https://www.analog.com/en/resources/app-notes/an-139.html) | Power Supply Layout and EMI | None (general) | Layout and EMI for the front end | No, listing only |
| GATE-TI-001 | [SLUA618](https://www.ti.com/lit/pdf/slua618) | Fundamentals of MOSFET and IGBT Gate Driver Circuits | None (general) | Gate drive basics | Yes |
<!-- app-notes:end -->
