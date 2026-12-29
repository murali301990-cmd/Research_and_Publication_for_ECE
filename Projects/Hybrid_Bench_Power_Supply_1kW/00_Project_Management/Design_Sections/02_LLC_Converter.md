# Section 2: Stage 2 — 1 kW Isolated LLC Resonant DC-DC Converter

**Status:** not started

Values, names and thresholds come from [Section 0](00_System_Overview.md). Change them there first.

## 2.1 Resonant Tank & Transformer Design ($L_r, C_r, L_m$, Turns Ratio $n$, FHA Gain Curves, ZVS Margin)

_To be written._

## 2.2 Flowchart 2: Stage 2 PFM Resonant Control, Protection & Add-On Logic

_To be written._

## 2.3 High-Frequency Soft-Start Sweep (250 kHz → 120 kHz)

_To be written._

## 2.4 Stage 2 Protection Sub-Circuits

_To be written._

### Prot 2.1: Hardware Shoot-Through & Dead-Time Interlock (`74LVC` Logic Gates + HRPWM Deadband)

_To be written._

### Prot 2.2: Capacitive-Mode Switching Prevention (Hard $f_{\min}$ Frequency Clamp Above Resonant Peak)

_To be written._

### Prot 2.3: Primary Resonant Tank Overcurrent & Transformer Saturation Guard

_To be written._

### Prot 2.4: 48 V Secondary Bus OVP & Synchronous Rectifier Reverse-Current Block ($V_{\text{DS}}$ Zero-Current Turn-Off)

_To be written._

## 2.5 Stage 2 Add-On Modules

_To be written._

### Add-On 2A: Adaptive Dead-Time Optimization

_To be written._

### Add-On 2B: Light-Load Burst / Skip Mode (< 15% Load)

_To be written._

## Library documents for this section

<!-- app-notes:start -->
| id | Document | Official title | Key ICs | Use it for | Opened when verified? |
|---|---|---|---|---|---|
| SMPS-TI-011 | [SLUP263](https://www.ti.com/lit/slup263) | Designing an LLC Resonant Half-Bridge Power Converter | Not confirmed | LLC half-bridge design method | No, needs a TI login |
| SMPS-TI-007 | [SLUA923](https://www.ti.com/lit/pdf/slua923) | Improving ZVS and Efficiency in LLC Converters | UCC256301, UCC24624 | ZVS margin and efficiency in LLC converters | Yes |
| PFC-TI-009 | [TIDA-010062](https://www.ti.com/tool/TIDA-010062) | 1-kW, 80+ titanium, GaN CCM totem pole bridgeless PFC and half-bridge LLC with LFU reference design | LMG341x, INA180 | 1 kW half-bridge LLC example | Yes |
| ACDC-TI-009 | [TIDA-010015](https://www.ti.com/tool/TIDA-010015) | 94.5% Efficiency, 500W industrial AC-DC reference design | UCC28064A, UCC256301, UCC24612 | LLC with synchronous rectifier controller | Yes |
| ACDC-TI-011 | [TIDA-01495](https://www.ti.com/tool/TIDA-01495) | 480W, <17 mm, Thin Profile, 94% Efficiency, Fast Transient Response AC/DC SMPS Reference Design | UCC28063A, UCC256301, UCC24612 | LLC with fast load response | Yes |
| GATE-TI-005 | [SLUA778](https://www.ti.com/lit/pdf/slua778) | UCC21520: A Universal Isolated Gate Driver with Fast Dynamic Response | UCC21520 | Isolated half-bridge gate driver | Yes |
| GATE-TI-007 | [SLUA909](https://www.ti.com/lit/pdf/slua909) | Common Mode Transient Immunity (CMTI) for UCC2122x Isolated Gate Drivers | UCC2122x | Common-mode transient immunity of the driver | Yes |
<!-- app-notes:end -->
