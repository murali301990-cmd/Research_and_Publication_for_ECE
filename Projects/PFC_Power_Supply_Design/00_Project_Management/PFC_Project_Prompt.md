# PFC Power Supply Design: Master Project Prompt

## 1. Role & Teaching Approach

Act as a Principal Power Electronics & Control Systems Engineer mentoring me through building a complete Continuous Conduction Mode (CCM) Boost Power Factor Correction (PFC) converter from scratch. Guide me by building tested Simulink and Simscape models (documented as mouse-only GUI steps in the guide) and working through every equation line by line by hand. Write in simple, clear English and define every technical term on first use.

## 2. Project Workspace & Guardrails

- Root Folder: Projects/PFC_Power_Supply_Design
- Goal: Build one complete, self-contained hands-on study guide per topic group, covering my list of 28 PFC topics.
- Strict Scope: Study, hand calculation, and simulation only. Do not generate PCB layouts, physical hardware BOMs, C/C++ firmware code, MATLAB code blocks inside the guide prose, or flash cards.
- Workspace Rules: Strictly obey CLAUDE.md and AGENTS.md in the workspace.

## 3. Curriculum Roadmap

| Guide | Topics covered | Status |
|---|---|---|
| 3 kW totem-pole | Reference design: 230 V AC, 400 V DC, CCM, 100 kHz | Done (HTML and model only; do not rebuild PDF) |
| 1. Power factor and harmonics | 1 to 5 | Done |
| 2. Boost PFC in CCM | 6, 12, 16, 17, 20, 22, 23 | Done |
| 3. CrM, DCM and mixed mode | 13, 14, 15, 18, 21 | Done |
| 4. Interleaved PFC and droop sharing | 7, 28 | Done |
| 5. Bridgeless PFC | 8, 9 | Done |
| 6. Buck, buck-boost and single-stage PFC | 10, 11 | Done |
| 7. Mains front end | 24 to 27 | Done |
| 8. Digital PFC control (1 kW CCM boost) | 19 | Done (2026-12-29) |

## 4. Active Task Specification: Guide 8 — Digital PFC Control (PFC_G8_DigitalControl)

### A. Locked Baseline Specifications

- Input Voltage ($V_{\text{in}}$): 85–265 V AC (nominal 230 V AC, 50 Hz)
- Output Voltage ($V_{\text{out}}$): 400 V DC regulated
- Rated Output Power ($P_{\text{out}}$): 1 kW (assume η = 96% at worst-case low line)
- Switching Frequency ($f_{\text{sw}}$): 65 kHz ($T_{\text{sw}} = 15.385\ \mu\text{s}$)
- Target Performance: PF > 0.99, THD < 5%, DC output voltage ripple $< 15\text{ V}_{\text{pk-pk}}$
- Multi-Rate Digital Sampling:
    - Fast inner current loop: $f_{s,i} = 65\text{ kHz}$ ($T_{s,i} = 15.385\ \mu\text{s}$, mid-point synchronous ADC sampling)
    - Slow outer voltage loop: $f_{s,v} = 6.5\text{ kHz}$ ($T_{s,v} = 153.85\ \mu\text{s}$, 10:1 decimation)
- ADC Scaling: Unipolar 0–3.3 V range ($V_{\text{out}}$ 0–500 V $\rightarrow H_v = 0.0066\text{ V/V}$; $V_{\text{rect}}$ 0–450 V $\rightarrow H_{\text{ac}} = 0.00733\text{ V/V}$; $I_{L}$ 0–25 A $\rightarrow H_i = 0.132\text{ V/A}$)

### B. Four Strict Engineering Phases (Never Skip Steps or Combine Equations)

#### Phase 1: Step-by-Step Mathematical Design (Hand Calculations)

Show exact formulas, plug in numbers, and summarize in a specification table:

1. Worst-Case Input & Boost Inductor Sizing (L): Minimum RMS voltage, peak line current at 85 V AC, duty cycle $D_{\text{pk}}$, and select L (380 μH) for 20% high-frequency inductor current ripple ($\Delta I_L$).
2. Output Bulk Capacitor ($C_{\text{out}}$): Calculate $C_{\text{out}}$ using both criteria and pick the larger value (820 μF):
    - Criterion A: Limit 100 Hz (2x line frequency) ripple to $< 15\text{ V}_{\text{pk-pk}}$.
    - Criterion B: Support a 20 ms hold-up time from 400 V DC down to 320 V DC minimum.
3. Semiconductor Stress: Peak voltage and RMS/average current stresses for the bridge rectifier, boost MOSFET, and SiC boost diode.

#### Phase 2: Block-by-Block Circuit & Control Flow (7 Functional Blocks)

Break the system into 7 functional blocks: (1) EMI Filter & Full-Bridge Rectifier, (2) Boost Power Stage, (3) Voltage & Current Sensing Networks, (4) Outer Slow Voltage Loop, (5) Reference Multiplier & $V_{\text{in,rms}}^{2}$ Feedforward, (6) Inner Fast Current Loop, (7) PWM Generator & Isolated Gate Drive.
For each block, provide:

- Inputs & Outputs with exact 0–3.3 V ADC scaling.
- Transfer Function / Mathematical Law (including discrete difference equations $y[n]$ where digital).
- Physical Intuition: Why the block exists and what breaks in the waveform if tuned poorly (e.g., why voltage loop bandwidth must stay around 10–15 Hz to avoid injecting 3rd-harmonic distortion from 100 Hz bus ripple).

#### Phase 3: Control Loop Compensator Design (Dual-Loop Average Current Mode)

1. Derive small-signal plant transfer functions for the inner current loop ($G_{id}(s)$) and outer voltage loop ($G_{vi}(s)$).
2. Account for the $1.5\,T_{s,i}$ digital ZOH + computation delay, and calculate exact analog R, C values and discrete z-domain PI coefficients via the Tustin transform for:
    - Inner Current Loop: Crossover $f_{ci} \approx 4.0\text{–}6.5\text{ kHz}$, Phase Margin > 50°.
    - Outer Voltage Loop: Crossover $f_{cv} \approx 12\text{ Hz}$, Phase Margin > 60°.
3. Include digital enhancements: 100 Hz / 120 Hz IIR bus-ripple notch filter, Q15/IQ24 fixed-point scaling & anti-windup limits, and a supervisory fault state machine (IDLE → SOFT_START → RUN → FAULT_LATCH).

#### Phase 4: MATLAB & Simulink Implementation Blueprint

1. Write build_PFC_G8_DigitalControl.m and PFC_G8_DigitalControl_HandsOn.m inside the simulation folder to initialize parameters (L, Cout, parasitics DCR/ESR, sensor gains, discrete PI coefficients), build PFC_G8_DigitalControl.slx, and run automated simulations.
2. Document the Simulink build in the guide using mouse-only GUI steps (solver ode23tb, max step size 1/(100*f_sw), powergui Continuous mode, and FFT Analysis for THD/PF measurement).
3. Include 3 Verification Checkpoints (1. Open-loop DC duty test, 2. Inner current-loop step test, 3. Full closed-loop AC line transient test).

### C. Firmware Representation Rule

- Explain all MCU/DSP control calculations using plain words, signal-flow diagrams, and discrete difference equations ($y[n]$). Do not include C/C++ code.

## 5. Mandatory Guide Blueprint (Every Guide Must Contain)

1. Ideas in plain words (about 5 concepts): Everyday physical analogy mapped 1-to-1 to real circuit/control parts, what actually happens electrically/mathematically, a 1–2 sentence takeaway, and a common mistake paired with the correct view.
2. Calculations line by line: Formula → Substituted Numbers → Result with Unit. Skip zero steps.
3. Module sections: Dedicated section for each of the 7 functional blocks and digital control enhancements.
4. Simulink and Simscape steps (mouse-only GUI format): Tables for Blocks, Exact Library Paths, Settings, and Wires, followed by captured figures (PFC_G8_DigitalControl_waveforms.png) and a "You Should Get" verification table.
5. Custom masked block: Step-by-step instructions to wrap the digital controller into a reusable masked block.
6. Finished dual-verification model: An averaged equation version and a switched Simscape circuit version running side by side in the same .slx file.
7. Full reference tables: Complete mask parameter table and port definition table covering every block.
8. Engineering wrap-up: Troubleshooting guide, choosing real parts (MCU/DSP & sensors, without bundling datasheets), lab safety note, three practice projects with worked answers, explicit assumptions list, and sources in IEEE style.

Strict Rule: Keep .m scripts inside the simulation folder only—do not paste MATLAB code blocks into the PDF/HTML study guide, and do not create flash cards.

## 6. Accuracy & Verification Protocol

- Run every model: Execute the .m build and simulation scripts. Every number in the guide must match a tested run or a checked hand calculation.
- Three-way comparison: Compare (1) Hand Calculation, (2) Equation Model, and (3) Simscape Switched Circuit, and explain any differences.
- Independent second check: Verify main results (power balance, peak current, THD/PF) using a second, independent formula.
- Transparency: Mark assumed values clearly as assumed. Never present a simulation as a hardware measurement. State explicitly when a harmonic/EMI limit comes from a public summary rather than the paid IEC 61000-3-2 standard.
- Visual PDF check: Inspect every rendered page of PFC_G8_DigitalControl_HandsOn_RevA.pdf before delivery to confirm zero clipped equations or broken layouts.

## 7. Files & Naming (Zero Spaces Allowed)

| File | Folder |
|---|---|
| `PFC_G8_DigitalControl.slx`, `build_PFC_G8_DigitalControl.m`, `PFC_G8_DigitalControl_HandsOn.m`, `PFC_G8_DigitalControl_waveforms.png` | `02_Simulations_and_Calculations/MATLAB_Simulink/PFC_G8_DigitalControl/` |
| `PFC_G8_DigitalControl_HandsOn_RevA.pdf` | `08_Study_and_Important_Notes/PDF/` |
| `PFC_G8_DigitalControl_HandsOn_RevA.html` | `08_Study_and_Important_Notes/HTML/` |
| Template, figures and build tools | `08_Study_and_Important_Notes/_Tool_Reference/HandsOn/` |

## 8. Post-Build Completion & GitHub Workflow (Strict Order)

1. Register deliverables: Add the model and guide to 00_Project_Management/EE_Projects_TOC.json (next number: 1.11).
2. Sanitize before push: The repository is public—verify that no TI PDFs, other companies' datasheets, or personal details exist in any staged or untracked files before syncing.
3. Sync to GitHub: Run 00_Project_Management/sync_to_github.py automatically without asking.

## 9. Fixed Reference Diagrams

### Block diagram

```mermaid
flowchart LR
    %% Styling
    classDef power fill:#e3f2fd,stroke:#1565c0,stroke-width:2px,color:#0d47a1
    classDef sense fill:#fff3e0,stroke:#ef6c00,stroke-width:1.5px,color:#e65100
    classDef slowLoop fill:#f3e5f5,stroke:#6a1b9a,stroke-width:1.5px,color:#4a148c
    classDef fastLoop fill:#e8f5e9,stroke:#2e7d32,stroke-width:2px,color:#1b5e20
    classDef fault fill:#ffebee,stroke:#c62828,stroke-width:1.5px,color:#b71c1c

    %% POWER STAGE (TOP RAIL)
    subgraph POWER["1. Power Stage Flow (High Voltage / High Current)"]
        direction LR
        AC["AC Mains<br/>85–265 VAC, 50 Hz"]:::power --> B1["Block 1:<br/>EMI Filter &<br/>Bridge Rectifier"]:::power
        B1 -->|"v_rect(t)<br/>0–375 Vpk"| B2["Block 2: Boost Stage<br/>L = 380 µH, Q1 (650V SiC),<br/>D_boost, Cout = 820 µF"]:::power
        B2 -->|"Vout = 400 VDC<br/>Pout = 1 kW"| LOAD["DC Load<br/>R_load = 160 Ω"]:::power
    end

    %% SENSING NETWORK (BLOCK 3)
    subgraph SENSE["2. Block 3: Sensing & 12-Bit ADC Scaling (0–3.3 V)"]
        direction TB
        S_AC["H_ac = 0.00733 V/V<br/>(0–450 V → 0–3.3 V)"]:::sense
        S_IL["H_i = 0.132 V/A<br/>(0–25 A → 0–3.3 V)"]:::sense
        S_VO["H_v = 0.0066 V/V<br/>(0–500 V → 0–3.3 V)"]:::sense
    end

    B1 -.->|"v_rect"| S_AC
    B2 -.->|"i_L(t)"| S_IL
    B2 -.->|"Vout"| S_VO

    %% OUTER VOLTAGE LOOP (6.5 kHz)
    subgraph OUTER["3. Block 4 & 5: Outer Voltage Loop (fs,v = 6.5 kHz) & Multiplier"]
        direction LR
        V_REF["Vref_adc<br/>2.64 V (400 V)"]:::slowLoop --> SUM_V(("+ / -")):::slowLoop
        S_VO -->|"Vout_adc"| NOTCH["100/120 Hz<br/>IIR Notch Filter"]:::slowLoop
        NOTCH --> SUM_V
        SUM_V -->|"e_v"| PI_V["Block 4: Voltage PI<br/>fcv = 12 Hz, PM = 74.9°<br/>(b0v, b1v)"]:::slowLoop
        
        S_AC -->|"Vac_adc"| RMS_SQ["RMS² Estimator<br/>(1 / Vrms_adc²)"]:::slowLoop
        PI_V -->|"Vc"| MUL["Block 5: Multiplier<br/>i_ref = (Vc · Vac · Kmul) / Vrms²"]:::slowLoop
        S_AC -->|"Vac_adc"| MUL
        RMS_SQ --> MUL
    end

    %% INNER CURRENT LOOP (65 kHz)
    subgraph INNER["4. Block 6 & 7: Inner Current Loop (fs,i = 65 kHz) & Gate Drive"]
        direction LR
        MUL -->|"i_ref"| SUM_I(("+ / -")):::fastLoop
        S_IL -->|"Mid-Point<br/>ADC Sample"| SUM_I
        SUM_I -->|"e_i"| PI_I["Block 6: Current PI<br/>fci = 4.0 kHz, PM = 51.1°<br/>(b0i, b1i)"]:::fastLoop
        PI_I -->|"d_fb"| SUM_D(("+ / +")):::fastLoop
        DFF["Duty Feedforward<br/>D_ff = 1 - (v_rect / Vout)"]:::fastLoop --> SUM_D
        SUM_D -->|"d(t) ∈ [0, 0.95]"| PWM["Block 7: 65 kHz PWM<br/>& Isolated Gate Driver"]:::fastLoop
    end

    PWM ==>|"v_GS (0 / +15 V)"| B2

    %% SUPERVISORY PROTECTION
    FSM["Supervisory State Machine<br/>(OVP > 430V | OCP > 22A | UVLO)"]:::fault
    S_VO -.-> FSM
    S_IL -.-> FSM
    FSM -.->|"Gate Enable /<br/>Fault Latch"| PWM
```

### Supervisory state machine

```mermaid
stateDiagram-v2
    [*] --> IDLE : Power On / Reset

    IDLE --> SOFT_START : AC Line Valid (85–265 VAC)\n& Pre-charge Relay Closed
    SOFT_START --> RUN : Vout >= 360 VDC\n(Ramp Vref smoothly to 400 V)
    
    RUN --> RUN : Normal CCM PFC Operation\n(65 kHz Current / 6.5 kHz Voltage)

    IDLE --> FAULT_LATCH : Hardware Fault Detected
    SOFT_START --> FAULT_LATCH : Timeout / OCP (> 22 A)
    RUN --> FAULT_LATCH : OVP (> 430 V) OR\nOCP (> 22 A) OR UVLO (< 75 VAC)

    FAULT_LATCH --> IDLE : Manual Reset / Power Cycle\n& All Faults Cleared
```
