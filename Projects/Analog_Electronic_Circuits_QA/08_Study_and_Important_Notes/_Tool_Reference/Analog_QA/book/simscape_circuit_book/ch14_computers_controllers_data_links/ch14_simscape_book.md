# Chapter 14 — Computers, Controllers, and Data Links — MATLAB Simulink / Simscape Step-by-Step Circuit Book

Total models in this chapter: **10** (neatly arranged Block Inventory, per-block Mask & Parameter tables, Input & Stimulus details, and step-by-step wiring).

## Table of Contents

- [Q14.1 — `q14_1_bus_read_timing`](models/q14_1_bus_read_timing.md): Memory read on a 20 MHz bus: 70 ns access time, 60 pF data line, with and without a wait state
- [Q14.2 — `q14_2_bus_contention`](models/q14_2_bus_contention.md): Bus contention: two 25 ohm drivers enabled together for 300 ns (turn-around overlap)
- [Q14.3 — `q14_3_bus_crosstalk`](models/q14_3_bus_crosstalk.md): Crosstalk on adjacent bus lines: 3 pF mutual capacitance, victim driven low vs only pulled down
- [Q14.4 — `q14_4_floating_bus`](models/q14_4_floating_bus.md): Floating bus line (all drivers tri-stated): leakage drifts it into the undefined zone; bus keeper / pull-up
- [Q14.5 — `q14_5_power_on_reset`](models/q14_5_power_on_reset.md): Power-on reset: RC reset (47 k, 1 uF) with and without a discharge diode during a 5 ms supply dropout
- [Q14.6 — `q14_6_wired_or_irq`](models/q14_6_wired_or_irq.md): Shared open-drain interrupt line (wired-OR): three devices, 10 k pull-up, 100 pF
- [Q14.7 — `q14_7_wakeup_droop`](models/q14_7_wakeup_droop.md): Waking from sleep: 2 uA -> 20 mA load step on a 3.3 V LDO (100 kHz loop) with 1 uF vs 10 uF output capacitor
- [Q14.8 — `q14_8_irq_ringing`](models/q14_8_irq_ringing.md): Edge-triggered interrupt over 30 cm of trace: ringing causes extra edges; 47 ohm series termination
- [Q14.9 — `q14_9_slow_noisy_irq`](models/q14_9_slow_noisy_irq.md): Slow, noisy interrupt signal (optocoupler + RC, 50 mV noise): plain input vs Schmitt trigger
- [Q14.10 — `q14_10_drdy_polling`](models/q14_10_drdy_polling.md): A 150 ns data-ready pulse: polled every 1 us vs captured by an edge-triggered interrupt latch

---

# Q14.1 — q14_1_bus_read_timing

- **Circuit / Question:** Memory read on a 20 MHz bus: 70 ns access time, 60 pF data line, with and without a wait state
- **Simulink Model File:** [`q14_1_bus_read_timing.slx`](../../../simulations/models/q14_1_bus_read_timing.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch14.m`](../../../simulations/make_waveforms_ch14.m) (`q1`)
- **Reference Waveform:** [`q14_1.png`](../../../diagrams/waveforms/q14_1.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `1.6e-07` |
| `MaxStep` | `1e-10` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_hm` | `FromWorkspace` | `VariableName` | `u_hm` |
| `FW_hm` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_lm` | `FromWorkspace` | `VariableName` | `u_lm` |
| `FW_lm` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Vddm` | `dc_voltage` | `BlockRotation` | `270` |
| `Vddm` | `dc_voltage` | `BlockMirror` | `on` |
| `Vddm` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vddm` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vddm` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vddm` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vddm` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vddm` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vddm` | `dc_voltage` | `v0` | `3.3 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (17 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Cb` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `FW_hm` | `FromWorkspace` | `FromWorkspace` | — |
| 3 | `FW_lm` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 5 | `IS_iddm` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 6 | `PS2S_d` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 7 | `PS2S_iddm` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `Rk` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 9 | `S2PS_hm` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 10 | `S2PS_lm` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 11 | `Snm` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 12 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 13 | `Spm` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 14 | `VS_d` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 15 | `Vddm` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 16 | `log_d` | `ToWorkspace` | `ToWorkspace` | — |
| 17 | `log_iddm` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Cb` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `60e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 2. `FW_hm` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_hm` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 3. `FW_lm` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_lm` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 4. `GND` — `reference`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Electrical Reference`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.reference` |
| `ComponentPath` | `foundation.electrical.elements.reference` |
| `ComponentVariants` | `["foundation.electrical.elements.reference"]` |
| `ComponentVariantNames` | `["reference"]` |
| `SchemaVersion` | `1` |

#### 5. `IS_iddm` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 6. `PS2S_d` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `V` |
| `AffineConversion` | `off` |

#### 7. `PS2S_iddm` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `A` |
| `AffineConversion` | `off` |

#### 8. `Rk` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `100e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 9. `S2PS_hm` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `1` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 10. `S2PS_lm` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `1` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 11. `Snm` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `30 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 12. `Solver` — `Solver Configuration`
- **Library Path:** `nesl_utility/Solver Configuration`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `solver` |
| `LeftPortType` | `input` |
| `RightPortType` | `generic` |
| `SimulateNoise` | `off` |
| `Profile` | `off` |
| `UseLocalSampling` | `off` |
| `EnableSwitchedLinearOptims` | `on` |
| `FrequencyDomain` | `off` |
| `UseCCode` | `off` |
| `RelTol` | `0.001` |
| `AbsTol` | `0.001` |
| `MinStep` | `1e-09` |
| `ToWorkspace` | `off` |
| `RevertToSquareIcSolve` | `off` |
| `NumHomotopyIterations` | `100` |
| `PhasorMode` | `off` |
| `PhasorModeNumHarmonics` | `1` |
| `ConsistencySolver` | `NEWTON_XTOL_AFTER_FTOL` |
| `CanonicalOrdering` | `CANONICAL` |
| `OptimizeIntermediates` | `OPTIMIZED` |
| `MulticoreSolverChoice` | `BACKWARD_EULER` |
| `IndexReductionMethod` | `DerivativeReplacement` |
| `DoDC` | `off` |
| `ResidualTolerance` | `1e-09` |
| `ConsistencyTolSource` | `GLOBAL` |
| `ConsistencyAbsTol` | `0.001` |
| `ConsistencyRelTol` | `0.001` |
| `ConsistencyTolFactor` | `0.001` |
| `UseLocalSolver` | `off` |
| `LocalSolverChoice` | `NE_BACKWARD_EULER_ADVANCER` |
| `ResolveIndetEquations` | `on` |
| `FunctionEvalNumThread` | `1` |
| `LocalSolverSampleTime` | `0.001` |
| `DoFixedCost` | `off` |
| `MaxNonlinIter` | `3` |
| `MaxModeIter` | `2` |
| `ComputeImpulses` | `off` |
| `ImpulseIterations` | `2` |
| `LinearAlgebra` | `auto` |
| `LinearAlgebraNumThread` | `0` |
| `EquationFormulation` | `NE_TIME_EF` |
| `DelaysMemoryBudget` | `1024` |
| `AutomaticFiltering` | `on` |
| `FilteringTimeConstant` | `0.001` |
| `PartitionStorageMethod` | `AS_NEEDED` |
| `PartitionMemoryBudget` | `1024` |
| `PartitionMethod` | `BALANCED` |
| `MultibodyUseLocalSolver` | `off` |
| `MultibodyLocalSolverChoice` | `ODE1` |
| `MultibodyLocalSolverSampleTime` | `0.001` |

#### 13. `Spm` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `30 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 14. `VS_d` — `voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Voltage Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.voltage` |
| `ComponentPath` | `foundation.electrical.sensors.voltage` |
| `ComponentVariants` | `["foundation.electrical.sensors.voltage"]` |
| `ComponentVariantNames` | `["voltage"]` |
| `SchemaVersion` | `1` |

#### 15. `Vddm` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `3.3 V` |

#### 16. `log_d` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `d` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 17. `log_iddm` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `iddm` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `GND [V]` ↔ `Vddm [n]`, `VS_d [n]`, `Cb [n]`, `Rk [n]`, `Snm [n]`, `Solver [rconn:1]`
2. Connect `S2PS_lm [rconn:1]` ↔ `Snm [vT]`
3. Connect `VS_d [V]` ↔ `PS2S_d [lconn:1]`
4. Connect `VS_d [p]` ↔ `Rk [p]`, `Cb [p]`, `Snm [p]`, `Spm [n]`
5. Connect `Vddm [p]` ↔ `IS_iddm [p]`
6. Connect `IS_iddm [I]` ↔ `PS2S_iddm [lconn:1]`
7. Connect `IS_iddm [n]` ↔ `Spm [p]`
8. Connect `S2PS_hm [rconn:1]` ↔ `Spm [vT]`

### Signal (Simulink) Connections

1. Route `FW_lm [out:1]` → `S2PS_lm [in:1]`
2. Route `PS2S_d [out:1]` → `log_d [in:1]`
3. Route `FW_hm [out:1]` → `S2PS_hm [in:1]`
4. Route `PS2S_iddm [out:1]` → `log_iddm [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q14_1_bus_read_timing.slx');
out = sim('q14_1_bus_read_timing');
```

![Waveform for q14_1_bus_read_timing](../../../diagrams/waveforms/q14_1.png)

---

# Q14.2 — q14_2_bus_contention

- **Circuit / Question:** Bus contention: two 25 ohm drivers enabled together for 300 ns (turn-around overlap)
- **Simulink Model File:** [`q14_2_bus_contention.slx`](../../../simulations/models/q14_2_bus_contention.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch14.m`](../../../simulations/make_waveforms_ch14.m) (`q2`)
- **Reference Waveform:** [`q14_2.png`](../../../diagrams/waveforms/q14_2.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `1e-06` |
| `MaxStep` | `2e-9` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_ha` | `FromWorkspace` | `VariableName` | `u_ha` |
| `FW_ha` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_hb` | `FromWorkspace` | `VariableName` | `u_hb` |
| `FW_hb` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_la` | `FromWorkspace` | `VariableName` | `u_la` |
| `FW_la` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_lb` | `FromWorkspace` | `VariableName` | `u_lb` |
| `FW_lb` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Vdda` | `dc_voltage` | `BlockRotation` | `270` |
| `Vdda` | `dc_voltage` | `BlockMirror` | `on` |
| `Vdda` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vdda` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vdda` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vdda` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vdda` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vdda` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vdda` | `dc_voltage` | `v0` | `3.3 V` |
| `Vddb` | `dc_voltage` | `BlockRotation` | `270` |
| `Vddb` | `dc_voltage` | `BlockMirror` | `on` |
| `Vddb` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vddb` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vddb` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vddb` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vddb` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vddb` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vddb` | `dc_voltage` | `v0` | `3.3 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (26 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Cb` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `FW_ha` | `FromWorkspace` | `FromWorkspace` | — |
| 3 | `FW_hb` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `FW_la` | `FromWorkspace` | `FromWorkspace` | — |
| 5 | `FW_lb` | `FromWorkspace` | `FromWorkspace` | — |
| 6 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 7 | `IS_idda` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 8 | `IS_iddb` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 9 | `PS2S_idda` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 10 | `PS2S_iddb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 11 | `PS2S_v` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 12 | `S2PS_ha` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 13 | `S2PS_hb` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 14 | `S2PS_la` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 15 | `S2PS_lb` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 16 | `Sna` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 17 | `Snb` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 18 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 19 | `Spa` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 20 | `Spb` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 21 | `VS_v` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 22 | `Vdda` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 23 | `Vddb` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 24 | `log_idda` | `ToWorkspace` | `ToWorkspace` | — |
| 25 | `log_iddb` | `ToWorkspace` | `ToWorkspace` | — |
| 26 | `log_v` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Cb` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `30e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 2. `FW_ha` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_ha` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 3. `FW_hb` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_hb` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 4. `FW_la` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_la` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 5. `FW_lb` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_lb` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 6. `GND` — `reference`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Electrical Reference`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.reference` |
| `ComponentPath` | `foundation.electrical.elements.reference` |
| `ComponentVariants` | `["foundation.electrical.elements.reference"]` |
| `ComponentVariantNames` | `["reference"]` |
| `SchemaVersion` | `1` |

#### 7. `IS_idda` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 8. `IS_iddb` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 9. `PS2S_idda` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `A` |
| `AffineConversion` | `off` |

#### 10. `PS2S_iddb` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `A` |
| `AffineConversion` | `off` |

#### 11. `PS2S_v` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `V` |
| `AffineConversion` | `off` |

#### 12. `S2PS_ha` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `1` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 13. `S2PS_hb` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `1` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 14. `S2PS_la` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `1` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 15. `S2PS_lb` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `1` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 16. `Sna` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `25 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 17. `Snb` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `25 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 18. `Solver` — `Solver Configuration`
- **Library Path:** `nesl_utility/Solver Configuration`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `solver` |
| `LeftPortType` | `input` |
| `RightPortType` | `generic` |
| `SimulateNoise` | `off` |
| `Profile` | `off` |
| `UseLocalSampling` | `off` |
| `EnableSwitchedLinearOptims` | `on` |
| `FrequencyDomain` | `off` |
| `UseCCode` | `off` |
| `RelTol` | `0.001` |
| `AbsTol` | `0.001` |
| `MinStep` | `1e-09` |
| `ToWorkspace` | `off` |
| `RevertToSquareIcSolve` | `off` |
| `NumHomotopyIterations` | `100` |
| `PhasorMode` | `off` |
| `PhasorModeNumHarmonics` | `1` |
| `ConsistencySolver` | `NEWTON_XTOL_AFTER_FTOL` |
| `CanonicalOrdering` | `CANONICAL` |
| `OptimizeIntermediates` | `OPTIMIZED` |
| `MulticoreSolverChoice` | `BACKWARD_EULER` |
| `IndexReductionMethod` | `DerivativeReplacement` |
| `DoDC` | `off` |
| `ResidualTolerance` | `1e-09` |
| `ConsistencyTolSource` | `GLOBAL` |
| `ConsistencyAbsTol` | `0.001` |
| `ConsistencyRelTol` | `0.001` |
| `ConsistencyTolFactor` | `0.001` |
| `UseLocalSolver` | `off` |
| `LocalSolverChoice` | `NE_BACKWARD_EULER_ADVANCER` |
| `ResolveIndetEquations` | `on` |
| `FunctionEvalNumThread` | `1` |
| `LocalSolverSampleTime` | `0.001` |
| `DoFixedCost` | `off` |
| `MaxNonlinIter` | `3` |
| `MaxModeIter` | `2` |
| `ComputeImpulses` | `off` |
| `ImpulseIterations` | `2` |
| `LinearAlgebra` | `auto` |
| `LinearAlgebraNumThread` | `0` |
| `EquationFormulation` | `NE_TIME_EF` |
| `DelaysMemoryBudget` | `1024` |
| `AutomaticFiltering` | `on` |
| `FilteringTimeConstant` | `0.001` |
| `PartitionStorageMethod` | `AS_NEEDED` |
| `PartitionMemoryBudget` | `1024` |
| `PartitionMethod` | `BALANCED` |
| `MultibodyUseLocalSolver` | `off` |
| `MultibodyLocalSolverChoice` | `ODE1` |
| `MultibodyLocalSolverSampleTime` | `0.001` |

#### 19. `Spa` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `25 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 20. `Spb` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `25 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 21. `VS_v` — `voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Voltage Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.voltage` |
| `ComponentPath` | `foundation.electrical.sensors.voltage` |
| `ComponentVariants` | `["foundation.electrical.sensors.voltage"]` |
| `ComponentVariantNames` | `["voltage"]` |
| `SchemaVersion` | `1` |

#### 22. `Vdda` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `3.3 V` |

#### 23. `Vddb` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `3.3 V` |

#### 24. `log_idda` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `idda` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 25. `log_iddb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `iddb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 26. `log_v` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Vdda [p]` ↔ `IS_idda [p]`
2. Connect `GND [V]` ↔ `Sna [n]`, `Vdda [n]`, `Vddb [n]`, `Cb [n]`, `Solver [rconn:1]`, `VS_v [n]`, `Snb [n]`
3. Connect `S2PS_lb [rconn:1]` ↔ `Snb [vT]`
4. Connect `VS_v [V]` ↔ `PS2S_v [lconn:1]`
5. Connect `Vddb [p]` ↔ `IS_iddb [p]`
6. Connect `VS_v [p]` ↔ `Sna [p]`, `Snb [p]`, `Spa [n]`, `Cb [p]`, `Spb [n]`
7. Connect `S2PS_la [rconn:1]` ↔ `Sna [vT]`
8. Connect `IS_iddb [I]` ↔ `PS2S_iddb [lconn:1]`
9. Connect `IS_iddb [n]` ↔ `Spb [p]`
10. Connect `S2PS_hb [rconn:1]` ↔ `Spb [vT]`
11. Connect `IS_idda [I]` ↔ `PS2S_idda [lconn:1]`
12. Connect `IS_idda [n]` ↔ `Spa [p]`
13. Connect `S2PS_ha [rconn:1]` ↔ `Spa [vT]`

### Signal (Simulink) Connections

1. Route `FW_lb [out:1]` → `S2PS_lb [in:1]`
2. Route `FW_la [out:1]` → `S2PS_la [in:1]`
3. Route `PS2S_v [out:1]` → `log_v [in:1]`
4. Route `FW_hb [out:1]` → `S2PS_hb [in:1]`
5. Route `FW_ha [out:1]` → `S2PS_ha [in:1]`
6. Route `PS2S_iddb [out:1]` → `log_iddb [in:1]`
7. Route `PS2S_idda [out:1]` → `log_idda [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q14_2_bus_contention.slx');
out = sim('q14_2_bus_contention');
```

![Waveform for q14_2_bus_contention](../../../diagrams/waveforms/q14_2.png)

---

# Q14.3 — q14_3_bus_crosstalk

- **Circuit / Question:** Crosstalk on adjacent bus lines: 3 pF mutual capacitance, victim driven low vs only pulled down
- **Simulink Model File:** [`q14_3_bus_crosstalk.slx`](../../../simulations/models/q14_3_bus_crosstalk.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch14.m`](../../../simulations/make_waveforms_ch14.m) (`q3`)
- **Reference Waveform:** [`q14_3.png`](../../../diagrams/waveforms/q14_3.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `6e-08` |
| `MaxStep` | `5e-11` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_hg` | `FromWorkspace` | `VariableName` | `u_hg` |
| `FW_hg` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_lg` | `FromWorkspace` | `VariableName` | `u_lg` |
| `FW_lg` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Vddg` | `dc_voltage` | `BlockRotation` | `270` |
| `Vddg` | `dc_voltage` | `BlockMirror` | `on` |
| `Vddg` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vddg` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vddg` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vddg` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vddg` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vddg` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vddg` | `dc_voltage` | `v0` | `3.3 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (28 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Ca` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Cma` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `Cmb` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 4 | `Cva` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 5 | `Cvb` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 6 | `FW_hg` | `FromWorkspace` | `FromWorkspace` | — |
| 7 | `FW_lg` | `FromWorkspace` | `FromWorkspace` | — |
| 8 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 9 | `IS_iddg` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 10 | `PS2S_ag` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 11 | `PS2S_iddg` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 12 | `PS2S_va` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 13 | `PS2S_vb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 14 | `Rva` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 15 | `Rvb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 16 | `S2PS_hg` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 17 | `S2PS_lg` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 18 | `Sng` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 19 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 20 | `Spg` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 21 | `VS_ag` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 22 | `VS_va` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 23 | `VS_vb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 24 | `Vddg` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 25 | `log_ag` | `ToWorkspace` | `ToWorkspace` | — |
| 26 | `log_iddg` | `ToWorkspace` | `ToWorkspace` | — |
| 27 | `log_va` | `ToWorkspace` | `ToWorkspace` | — |
| 28 | `log_vb` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Ca` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `30e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 2. `Cma` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `3e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 3. `Cmb` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `3e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 4. `Cva` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `30e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 5. `Cvb` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `30e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 6. `FW_hg` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_hg` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 7. `FW_lg` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_lg` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 8. `GND` — `reference`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Electrical Reference`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.reference` |
| `ComponentPath` | `foundation.electrical.elements.reference` |
| `ComponentVariants` | `["foundation.electrical.elements.reference"]` |
| `ComponentVariantNames` | `["reference"]` |
| `SchemaVersion` | `1` |

#### 9. `IS_iddg` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 10. `PS2S_ag` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `V` |
| `AffineConversion` | `off` |

#### 11. `PS2S_iddg` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `A` |
| `AffineConversion` | `off` |

#### 12. `PS2S_va` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `V` |
| `AffineConversion` | `off` |

#### 13. `PS2S_vb` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `V` |
| `AffineConversion` | `off` |

#### 14. `Rva` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `30 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 15. `Rvb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `10e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 16. `S2PS_hg` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `1` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 17. `S2PS_lg` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `1` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 18. `Sng` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `30 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 19. `Solver` — `Solver Configuration`
- **Library Path:** `nesl_utility/Solver Configuration`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `solver` |
| `LeftPortType` | `input` |
| `RightPortType` | `generic` |
| `SimulateNoise` | `off` |
| `Profile` | `off` |
| `UseLocalSampling` | `off` |
| `EnableSwitchedLinearOptims` | `on` |
| `FrequencyDomain` | `off` |
| `UseCCode` | `off` |
| `RelTol` | `0.001` |
| `AbsTol` | `0.001` |
| `MinStep` | `1e-09` |
| `ToWorkspace` | `off` |
| `RevertToSquareIcSolve` | `off` |
| `NumHomotopyIterations` | `100` |
| `PhasorMode` | `off` |
| `PhasorModeNumHarmonics` | `1` |
| `ConsistencySolver` | `NEWTON_XTOL_AFTER_FTOL` |
| `CanonicalOrdering` | `CANONICAL` |
| `OptimizeIntermediates` | `OPTIMIZED` |
| `MulticoreSolverChoice` | `BACKWARD_EULER` |
| `IndexReductionMethod` | `DerivativeReplacement` |
| `DoDC` | `off` |
| `ResidualTolerance` | `1e-09` |
| `ConsistencyTolSource` | `GLOBAL` |
| `ConsistencyAbsTol` | `0.001` |
| `ConsistencyRelTol` | `0.001` |
| `ConsistencyTolFactor` | `0.001` |
| `UseLocalSolver` | `off` |
| `LocalSolverChoice` | `NE_BACKWARD_EULER_ADVANCER` |
| `ResolveIndetEquations` | `on` |
| `FunctionEvalNumThread` | `1` |
| `LocalSolverSampleTime` | `0.001` |
| `DoFixedCost` | `off` |
| `MaxNonlinIter` | `3` |
| `MaxModeIter` | `2` |
| `ComputeImpulses` | `off` |
| `ImpulseIterations` | `2` |
| `LinearAlgebra` | `auto` |
| `LinearAlgebraNumThread` | `0` |
| `EquationFormulation` | `NE_TIME_EF` |
| `DelaysMemoryBudget` | `1024` |
| `AutomaticFiltering` | `on` |
| `FilteringTimeConstant` | `0.001` |
| `PartitionStorageMethod` | `AS_NEEDED` |
| `PartitionMemoryBudget` | `1024` |
| `PartitionMethod` | `BALANCED` |
| `MultibodyUseLocalSolver` | `off` |
| `MultibodyLocalSolverChoice` | `ODE1` |
| `MultibodyLocalSolverSampleTime` | `0.001` |

#### 20. `Spg` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `30 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 21. `VS_ag` — `voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Voltage Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.voltage` |
| `ComponentPath` | `foundation.electrical.sensors.voltage` |
| `ComponentVariants` | `["foundation.electrical.sensors.voltage"]` |
| `ComponentVariantNames` | `["voltage"]` |
| `SchemaVersion` | `1` |

#### 22. `VS_va` — `voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Voltage Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.voltage` |
| `ComponentPath` | `foundation.electrical.sensors.voltage` |
| `ComponentVariants` | `["foundation.electrical.sensors.voltage"]` |
| `ComponentVariantNames` | `["voltage"]` |
| `SchemaVersion` | `1` |

#### 23. `VS_vb` — `voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Voltage Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.voltage` |
| `ComponentPath` | `foundation.electrical.sensors.voltage` |
| `ComponentVariants` | `["foundation.electrical.sensors.voltage"]` |
| `ComponentVariantNames` | `["voltage"]` |
| `SchemaVersion` | `1` |

#### 24. `Vddg` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `3.3 V` |

#### 25. `log_ag` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ag` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 26. `log_iddg` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `iddg` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 27. `log_va` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `va` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 28. `log_vb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `VS_va [V]` ↔ `PS2S_va [lconn:1]`
2. Connect `Vddg [p]` ↔ `IS_iddg [p]`
3. Connect `GND [V]` ↔ `Solver [rconn:1]`, `VS_vb [n]`, `VS_ag [n]`, `VS_va [n]`, `Vddg [n]`, `Ca [n]`, `Sng [n]`, `Cva [n]`, `Rvb [n]`, `Cvb [n]`, `Rva [n]`
4. Connect `IS_iddg [I]` ↔ `PS2S_iddg [lconn:1]`
5. Connect `VS_ag [V]` ↔ `PS2S_ag [lconn:1]`
6. Connect `VS_vb [V]` ↔ `PS2S_vb [lconn:1]`
7. Connect `S2PS_lg [rconn:1]` ↔ `Sng [vT]`
8. Connect `VS_va [p]` ↔ `Cma [n]`, `Rva [p]`, `Cva [p]`
9. Connect `VS_ag [p]` ↔ `Sng [p]`, `Cmb [p]`, `Ca [p]`, `Spg [n]`, `Cma [p]`
10. Connect `VS_vb [p]` ↔ `Rvb [p]`, `Cmb [n]`, `Cvb [p]`
11. Connect `S2PS_hg [rconn:1]` ↔ `Spg [vT]`
12. Connect `IS_iddg [n]` ↔ `Spg [p]`

### Signal (Simulink) Connections

1. Route `FW_lg [out:1]` → `S2PS_lg [in:1]`
2. Route `FW_hg [out:1]` → `S2PS_hg [in:1]`
3. Route `PS2S_va [out:1]` → `log_va [in:1]`
4. Route `PS2S_ag [out:1]` → `log_ag [in:1]`
5. Route `PS2S_vb [out:1]` → `log_vb [in:1]`
6. Route `PS2S_iddg [out:1]` → `log_iddg [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q14_3_bus_crosstalk.slx');
out = sim('q14_3_bus_crosstalk');
```

![Waveform for q14_3_bus_crosstalk](../../../diagrams/waveforms/q14_3.png)

---

# Q14.4 — q14_4_floating_bus

- **Circuit / Question:** Floating bus line (all drivers tri-stated): leakage drifts it into the undefined zone; bus keeper / pull-up
- **Simulink Model File:** [`q14_4_floating_bus.slx`](../../../simulations/models/q14_4_floating_bus.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch14.m`](../../../simulations/make_waveforms_ch14.m) (`q4`)
- **Reference Waveform:** [`q14_4.png`](../../../diagrams/waveforms/q14_4.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.02` |
| `MaxStep` | `1e-5` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_il` | `FromWorkspace` | `VariableName` | `u_il` |
| `FW_il` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Ila` | `controlled_current` | `BlockRotation` | `270` |
| `Ila` | `controlled_current` | `BlockMirror` | `on` |
| `Ila` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Ila` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Ila` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Ila` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Ila` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Ila` | `controlled_current` | `SchemaVersion` | `1` |
| `Ilb` | `controlled_current` | `BlockRotation` | `270` |
| `Ilb` | `controlled_current` | `BlockMirror` | `on` |
| `Ilb` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Ilb` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Ilb` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Ilb` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Ilb` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Ilb` | `controlled_current` | `SchemaVersion` | `1` |
| `Vk` | `dc_voltage` | `BlockRotation` | `270` |
| `Vk` | `dc_voltage` | `BlockMirror` | `on` |
| `Vk` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vk` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vk` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vk` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vk` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vk` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vk` | `dc_voltage` | `v0` | `3.3 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (17 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Cba` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Cbb` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `FW_il` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 5 | `Ila` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 6 | `Ilb` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 7 | `PS2S_va` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `PS2S_vb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 9 | `Rin` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 10 | `Rk` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 11 | `S2PS_il` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 12 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 13 | `VS_va` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 14 | `VS_vb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 15 | `Vk` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 16 | `log_va` | `ToWorkspace` | `ToWorkspace` | — |
| 17 | `log_vb` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Cba` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `50e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 2. `Cbb` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `50e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 3. `FW_il` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_il` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 4. `GND` — `reference`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Electrical Reference`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.reference` |
| `ComponentPath` | `foundation.electrical.elements.reference` |
| `ComponentVariants` | `["foundation.electrical.elements.reference"]` |
| `ComponentVariantNames` | `["reference"]` |
| `SchemaVersion` | `1` |

#### 5. `Ila` — `controlled_current`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Current Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `ComponentVariantNames` | `["controlled_current"]` |
| `SchemaVersion` | `1` |

#### 6. `Ilb` — `controlled_current`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Current Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `ComponentVariantNames` | `["controlled_current"]` |
| `SchemaVersion` | `1` |

#### 7. `PS2S_va` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `V` |
| `AffineConversion` | `off` |

#### 8. `PS2S_vb` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `V` |
| `AffineConversion` | `off` |

#### 9. `Rin` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1e12 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 10. `Rk` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `100e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 11. `S2PS_il` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `A` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 12. `Solver` — `Solver Configuration`
- **Library Path:** `nesl_utility/Solver Configuration`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `solver` |
| `LeftPortType` | `input` |
| `RightPortType` | `generic` |
| `SimulateNoise` | `off` |
| `Profile` | `off` |
| `UseLocalSampling` | `off` |
| `EnableSwitchedLinearOptims` | `on` |
| `FrequencyDomain` | `off` |
| `UseCCode` | `off` |
| `RelTol` | `0.001` |
| `AbsTol` | `0.001` |
| `MinStep` | `1e-09` |
| `ToWorkspace` | `off` |
| `RevertToSquareIcSolve` | `off` |
| `NumHomotopyIterations` | `100` |
| `PhasorMode` | `off` |
| `PhasorModeNumHarmonics` | `1` |
| `ConsistencySolver` | `NEWTON_XTOL_AFTER_FTOL` |
| `CanonicalOrdering` | `CANONICAL` |
| `OptimizeIntermediates` | `OPTIMIZED` |
| `MulticoreSolverChoice` | `BACKWARD_EULER` |
| `IndexReductionMethod` | `DerivativeReplacement` |
| `DoDC` | `off` |
| `ResidualTolerance` | `1e-09` |
| `ConsistencyTolSource` | `GLOBAL` |
| `ConsistencyAbsTol` | `0.001` |
| `ConsistencyRelTol` | `0.001` |
| `ConsistencyTolFactor` | `0.001` |
| `UseLocalSolver` | `off` |
| `LocalSolverChoice` | `NE_BACKWARD_EULER_ADVANCER` |
| `ResolveIndetEquations` | `on` |
| `FunctionEvalNumThread` | `1` |
| `LocalSolverSampleTime` | `0.001` |
| `DoFixedCost` | `off` |
| `MaxNonlinIter` | `3` |
| `MaxModeIter` | `2` |
| `ComputeImpulses` | `off` |
| `ImpulseIterations` | `2` |
| `LinearAlgebra` | `auto` |
| `LinearAlgebraNumThread` | `0` |
| `EquationFormulation` | `NE_TIME_EF` |
| `DelaysMemoryBudget` | `1024` |
| `AutomaticFiltering` | `on` |
| `FilteringTimeConstant` | `0.001` |
| `PartitionStorageMethod` | `AS_NEEDED` |
| `PartitionMemoryBudget` | `1024` |
| `PartitionMethod` | `BALANCED` |
| `MultibodyUseLocalSolver` | `off` |
| `MultibodyLocalSolverChoice` | `ODE1` |
| `MultibodyLocalSolverSampleTime` | `0.001` |

#### 13. `VS_va` — `voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Voltage Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.voltage` |
| `ComponentPath` | `foundation.electrical.sensors.voltage` |
| `ComponentVariants` | `["foundation.electrical.sensors.voltage"]` |
| `ComponentVariantNames` | `["voltage"]` |
| `SchemaVersion` | `1` |

#### 14. `VS_vb` — `voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Voltage Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.voltage` |
| `ComponentPath` | `foundation.electrical.sensors.voltage` |
| `ComponentVariants` | `["foundation.electrical.sensors.voltage"]` |
| `ComponentVariantNames` | `["voltage"]` |
| `SchemaVersion` | `1` |

#### 15. `Vk` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `3.3 V` |

#### 16. `log_va` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `va` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 17. `log_vb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `S2PS_il [rconn:1]` ↔ `Ila [iT]`, `Ilb [iT]`
2. Connect `VS_va [V]` ↔ `PS2S_va [lconn:1]`
3. Connect `VS_va [p]` ↔ `Rin [p]`, `Cba [p]`, `Ila [tail]`
4. Connect `Rk [n]` ↔ `Ilb [tail]`, `VS_vb [p]`, `Cbb [p]`
5. Connect `Vk [p]` ↔ `Rk [p]`
6. Connect `Rin [n]` ↔ `VS_va [n]`, `Solver [rconn:1]`, `Vk [n]`, `Ila [head]`, `GND [V]`, `Cba [n]`, `Cbb [n]`, `Ilb [head]`, `VS_vb [n]`
7. Connect `VS_vb [V]` ↔ `PS2S_vb [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_il [out:1]` → `S2PS_il [in:1]`
2. Route `PS2S_va [out:1]` → `log_va [in:1]`
3. Route `PS2S_vb [out:1]` → `log_vb [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q14_4_floating_bus.slx');
out = sim('q14_4_floating_bus');
```

![Waveform for q14_4_floating_bus](../../../diagrams/waveforms/q14_4.png)

---

# Q14.5 — q14_5_power_on_reset

- **Circuit / Question:** Power-on reset: RC reset (47 k, 1 uF) with and without a discharge diode during a 5 ms supply dropout
- **Simulink Model File:** [`q14_5_power_on_reset.slx`](../../../simulations/models/q14_5_power_on_reset.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch14.m`](../../../simulations/make_waveforms_ch14.m) (`q5`)
- **Reference Waveform:** [`q14_5.png`](../../../diagrams/waveforms/q14_5.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.4` |
| `MaxStep` | `5e-5` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_vd` | `FromWorkspace` | `VariableName` | `u_vd` |
| `FW_vd` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Vd` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vd` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vd` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vd` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vd` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vd` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vd` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vd` | `controlled_voltage` | `SchemaVersion` | `1` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_vd` | `Vd:R1` | `[0 0; 2e-3 3.3; 0.2 3.3; 0.2005 0.3; 0.205 0.3; 0.2055 3.3; T 3.3]` | `V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (21 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Ca` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Cb` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `Dd` | `pwl_diode` | `fl_lib/Electrical/Electrical Elements/Diode` | `p`, `n` |
| 4 | `FW_vd` | `FromWorkspace` | `FromWorkspace` | — |
| 5 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 6 | `PS2S_ra` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 7 | `PS2S_rb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `PS2S_vdd` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 9 | `Ra` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 10 | `Rb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 11 | `Rl` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 12 | `Rs` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 13 | `S2PS_vd` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 14 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 15 | `VS_ra` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 16 | `VS_rb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 17 | `VS_vdd` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 18 | `Vd` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 19 | `log_ra` | `ToWorkspace` | `ToWorkspace` | — |
| 20 | `log_rb` | `ToWorkspace` | `ToWorkspace` | — |
| 21 | `log_vdd` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Ca` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-6 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 2. `Cb` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-6 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 3. `Dd` — `pwl_diode`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Diode`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.pwl_diode` |
| `ComponentPath` | `foundation.electrical.elements.pwl_diode` |
| `ComponentVariants` | `["foundation.electrical.elements.pwl_diode"]` |
| `ComponentVariantNames` | `["pwl_diode"]` |
| `SchemaVersion` | `1` |
| `Vf` | `0.3 V` |
| `Ron` | `1 Ohm` |
| `Goff` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 4. `FW_vd` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_vd` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 5. `GND` — `reference`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Electrical Reference`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.reference` |
| `ComponentPath` | `foundation.electrical.elements.reference` |
| `ComponentVariants` | `["foundation.electrical.elements.reference"]` |
| `ComponentVariantNames` | `["reference"]` |
| `SchemaVersion` | `1` |

#### 6. `PS2S_ra` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `V` |
| `AffineConversion` | `off` |

#### 7. `PS2S_rb` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `V` |
| `AffineConversion` | `off` |

#### 8. `PS2S_vdd` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `V` |
| `AffineConversion` | `off` |

#### 9. `Ra` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `47e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 10. `Rb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `47e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 11. `Rl` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `330 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 12. `Rs` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 13. `S2PS_vd` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 14. `Solver` — `Solver Configuration`
- **Library Path:** `nesl_utility/Solver Configuration`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `solver` |
| `LeftPortType` | `input` |
| `RightPortType` | `generic` |
| `SimulateNoise` | `off` |
| `Profile` | `off` |
| `UseLocalSampling` | `off` |
| `EnableSwitchedLinearOptims` | `on` |
| `FrequencyDomain` | `off` |
| `UseCCode` | `off` |
| `RelTol` | `0.001` |
| `AbsTol` | `0.001` |
| `MinStep` | `1e-09` |
| `ToWorkspace` | `off` |
| `RevertToSquareIcSolve` | `off` |
| `NumHomotopyIterations` | `100` |
| `PhasorMode` | `off` |
| `PhasorModeNumHarmonics` | `1` |
| `ConsistencySolver` | `NEWTON_XTOL_AFTER_FTOL` |
| `CanonicalOrdering` | `CANONICAL` |
| `OptimizeIntermediates` | `OPTIMIZED` |
| `MulticoreSolverChoice` | `BACKWARD_EULER` |
| `IndexReductionMethod` | `DerivativeReplacement` |
| `DoDC` | `off` |
| `ResidualTolerance` | `1e-09` |
| `ConsistencyTolSource` | `GLOBAL` |
| `ConsistencyAbsTol` | `0.001` |
| `ConsistencyRelTol` | `0.001` |
| `ConsistencyTolFactor` | `0.001` |
| `UseLocalSolver` | `off` |
| `LocalSolverChoice` | `NE_BACKWARD_EULER_ADVANCER` |
| `ResolveIndetEquations` | `on` |
| `FunctionEvalNumThread` | `1` |
| `LocalSolverSampleTime` | `0.001` |
| `DoFixedCost` | `off` |
| `MaxNonlinIter` | `3` |
| `MaxModeIter` | `2` |
| `ComputeImpulses` | `off` |
| `ImpulseIterations` | `2` |
| `LinearAlgebra` | `auto` |
| `LinearAlgebraNumThread` | `0` |
| `EquationFormulation` | `NE_TIME_EF` |
| `DelaysMemoryBudget` | `1024` |
| `AutomaticFiltering` | `on` |
| `FilteringTimeConstant` | `0.001` |
| `PartitionStorageMethod` | `AS_NEEDED` |
| `PartitionMemoryBudget` | `1024` |
| `PartitionMethod` | `BALANCED` |
| `MultibodyUseLocalSolver` | `off` |
| `MultibodyLocalSolverChoice` | `ODE1` |
| `MultibodyLocalSolverSampleTime` | `0.001` |

#### 15. `VS_ra` — `voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Voltage Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.voltage` |
| `ComponentPath` | `foundation.electrical.sensors.voltage` |
| `ComponentVariants` | `["foundation.electrical.sensors.voltage"]` |
| `ComponentVariantNames` | `["voltage"]` |
| `SchemaVersion` | `1` |

#### 16. `VS_rb` — `voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Voltage Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.voltage` |
| `ComponentPath` | `foundation.electrical.sensors.voltage` |
| `ComponentVariants` | `["foundation.electrical.sensors.voltage"]` |
| `ComponentVariantNames` | `["voltage"]` |
| `SchemaVersion` | `1` |

#### 17. `VS_vdd` — `voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Voltage Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.voltage` |
| `ComponentPath` | `foundation.electrical.sensors.voltage` |
| `ComponentVariants` | `["foundation.electrical.sensors.voltage"]` |
| `ComponentVariantNames` | `["voltage"]` |
| `SchemaVersion` | `1` |

#### 18. `Vd` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 19. `log_ra` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ra` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 20. `log_rb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `rb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 21. `log_vdd` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vdd` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Vd [p]` ↔ `Rs [p]`
2. Connect `GND [V]` ↔ `Solver [rconn:1]`, `Vd [n]`, `VS_ra [n]`, `VS_rb [n]`, `VS_vdd [n]`, `Rl [n]`, `Ca [n]`, `Cb [n]`
3. Connect `S2PS_vd [rconn:1]` ↔ `Vd [vT]`
4. Connect `VS_rb [V]` ↔ `PS2S_rb [lconn:1]`
5. Connect `VS_vdd [V]` ↔ `PS2S_vdd [lconn:1]`
6. Connect `VS_ra [V]` ↔ `PS2S_ra [lconn:1]`
7. Connect `VS_rb [p]` ↔ `Dd [p]`, `Rb [n]`, `Cb [p]`
8. Connect `VS_vdd [p]` ↔ `Ra [p]`, `Dd [n]`, `Rb [p]`, `Rs [n]`, `Rl [p]`
9. Connect `VS_ra [p]` ↔ `Ca [p]`, `Ra [n]`

### Signal (Simulink) Connections

1. Route `FW_vd [out:1]` → `S2PS_vd [in:1]`
2. Route `PS2S_rb [out:1]` → `log_rb [in:1]`
3. Route `PS2S_vdd [out:1]` → `log_vdd [in:1]`
4. Route `PS2S_ra [out:1]` → `log_ra [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q14_5_power_on_reset.slx');
out = sim('q14_5_power_on_reset');
```

![Waveform for q14_5_power_on_reset](../../../diagrams/waveforms/q14_5.png)

---

# Q14.6 — q14_6_wired_or_irq

- **Circuit / Question:** Shared open-drain interrupt line (wired-OR): three devices, 10 k pull-up, 100 pF
- **Simulink Model File:** [`q14_6_wired_or_irq.slx`](../../../simulations/models/q14_6_wired_or_irq.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch14.m`](../../../simulations/make_waveforms_ch14.m) (`q6`)
- **Reference Waveform:** [`q14_6.png`](../../../diagrams/waveforms/q14_6.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `4e-05` |
| `MaxStep` | `2e-8` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_g1` | `FromWorkspace` | `VariableName` | `u_g1` |
| `FW_g1` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_g2` | `FromWorkspace` | `VariableName` | `u_g2` |
| `FW_g2` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_g3` | `FromWorkspace` | `VariableName` | `u_g3` |
| `FW_g3` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Vp` | `dc_voltage` | `BlockRotation` | `270` |
| `Vp` | `dc_voltage` | `BlockMirror` | `on` |
| `Vp` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vp` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vp` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vp` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vp` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vp` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vp` | `dc_voltage` | `v0` | `3.3 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (17 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Cb` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `FW_g1` | `FromWorkspace` | `FromWorkspace` | — |
| 3 | `FW_g2` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `FW_g3` | `FromWorkspace` | `FromWorkspace` | — |
| 5 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 6 | `PS2S_irq` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 7 | `Q1` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 8 | `Q2` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 9 | `Q3` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 10 | `Rp` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 11 | `S2PS_g1` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 12 | `S2PS_g2` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 13 | `S2PS_g3` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 14 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 15 | `VS_irq` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 16 | `Vp` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 17 | `log_irq` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Cb` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `100e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 2. `FW_g1` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_g1` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 3. `FW_g2` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_g2` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 4. `FW_g3` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_g3` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 5. `GND` — `reference`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Electrical Reference`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.reference` |
| `ComponentPath` | `foundation.electrical.elements.reference` |
| `ComponentVariants` | `["foundation.electrical.elements.reference"]` |
| `ComponentVariantNames` | `["reference"]` |
| `SchemaVersion` | `1` |

#### 6. `PS2S_irq` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `V` |
| `AffineConversion` | `off` |

#### 7. `Q1` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `20 Ohm` |
| `G_open` | `1e-10 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 8. `Q2` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `20 Ohm` |
| `G_open` | `1e-10 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 9. `Q3` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `20 Ohm` |
| `G_open` | `1e-10 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 10. `Rp` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `10e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 11. `S2PS_g1` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `1` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 12. `S2PS_g2` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `1` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 13. `S2PS_g3` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `1` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 14. `Solver` — `Solver Configuration`
- **Library Path:** `nesl_utility/Solver Configuration`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `solver` |
| `LeftPortType` | `input` |
| `RightPortType` | `generic` |
| `SimulateNoise` | `off` |
| `Profile` | `off` |
| `UseLocalSampling` | `off` |
| `EnableSwitchedLinearOptims` | `on` |
| `FrequencyDomain` | `off` |
| `UseCCode` | `off` |
| `RelTol` | `0.001` |
| `AbsTol` | `0.001` |
| `MinStep` | `1e-09` |
| `ToWorkspace` | `off` |
| `RevertToSquareIcSolve` | `off` |
| `NumHomotopyIterations` | `100` |
| `PhasorMode` | `off` |
| `PhasorModeNumHarmonics` | `1` |
| `ConsistencySolver` | `NEWTON_XTOL_AFTER_FTOL` |
| `CanonicalOrdering` | `CANONICAL` |
| `OptimizeIntermediates` | `OPTIMIZED` |
| `MulticoreSolverChoice` | `BACKWARD_EULER` |
| `IndexReductionMethod` | `DerivativeReplacement` |
| `DoDC` | `off` |
| `ResidualTolerance` | `1e-09` |
| `ConsistencyTolSource` | `GLOBAL` |
| `ConsistencyAbsTol` | `0.001` |
| `ConsistencyRelTol` | `0.001` |
| `ConsistencyTolFactor` | `0.001` |
| `UseLocalSolver` | `off` |
| `LocalSolverChoice` | `NE_BACKWARD_EULER_ADVANCER` |
| `ResolveIndetEquations` | `on` |
| `FunctionEvalNumThread` | `1` |
| `LocalSolverSampleTime` | `0.001` |
| `DoFixedCost` | `off` |
| `MaxNonlinIter` | `3` |
| `MaxModeIter` | `2` |
| `ComputeImpulses` | `off` |
| `ImpulseIterations` | `2` |
| `LinearAlgebra` | `auto` |
| `LinearAlgebraNumThread` | `0` |
| `EquationFormulation` | `NE_TIME_EF` |
| `DelaysMemoryBudget` | `1024` |
| `AutomaticFiltering` | `on` |
| `FilteringTimeConstant` | `0.001` |
| `PartitionStorageMethod` | `AS_NEEDED` |
| `PartitionMemoryBudget` | `1024` |
| `PartitionMethod` | `BALANCED` |
| `MultibodyUseLocalSolver` | `off` |
| `MultibodyLocalSolverChoice` | `ODE1` |
| `MultibodyLocalSolverSampleTime` | `0.001` |

#### 15. `VS_irq` — `voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Voltage Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.voltage` |
| `ComponentPath` | `foundation.electrical.sensors.voltage` |
| `ComponentVariants` | `["foundation.electrical.sensors.voltage"]` |
| `ComponentVariantNames` | `["voltage"]` |
| `SchemaVersion` | `1` |

#### 16. `Vp` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `3.3 V` |

#### 17. `log_irq` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `irq` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `GND [V]` ↔ `Q2 [n]`, `Q1 [n]`, `Vp [n]`, `Q3 [n]`, `VS_irq [n]`, `Cb [n]`, `Solver [rconn:1]`
2. Connect `S2PS_g3 [rconn:1]` ↔ `Q3 [vT]`
3. Connect `S2PS_g2 [rconn:1]` ↔ `Q2 [vT]`
4. Connect `VS_irq [V]` ↔ `PS2S_irq [lconn:1]`
5. Connect `VS_irq [p]` ↔ `Cb [p]`, `Q1 [p]`, `Q2 [p]`, `Q3 [p]`, `Rp [n]`
6. Connect `S2PS_g1 [rconn:1]` ↔ `Q1 [vT]`
7. Connect `Vp [p]` ↔ `Rp [p]`

### Signal (Simulink) Connections

1. Route `FW_g2 [out:1]` → `S2PS_g2 [in:1]`
2. Route `FW_g1 [out:1]` → `S2PS_g1 [in:1]`
3. Route `FW_g3 [out:1]` → `S2PS_g3 [in:1]`
4. Route `PS2S_irq [out:1]` → `log_irq [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q14_6_wired_or_irq.slx');
out = sim('q14_6_wired_or_irq');
```

![Waveform for q14_6_wired_or_irq](../../../diagrams/waveforms/q14_6.png)

---

# Q14.7 — q14_7_wakeup_droop

- **Circuit / Question:** Waking from sleep: 2 uA -> 20 mA load step on a 3.3 V LDO (100 kHz loop) with 1 uF vs 10 uF output capacitor
- **Simulink Model File:** [`q14_7_wakeup_droop.slx`](../../../simulations/models/q14_7_wakeup_droop.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch14.m`](../../../simulations/make_waveforms_ch14.m) (`q7`)
- **Reference Waveform:** [`q14_7.png`](../../../diagrams/waveforms/q14_7.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.0001` |
| `MaxStep` | `5e-8` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_il` | `FromWorkspace` | `VariableName` | `u_il` |
| `FW_il` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Ila` | `controlled_current` | `BlockRotation` | `270` |
| `Ila` | `controlled_current` | `BlockMirror` | `on` |
| `Ila` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Ila` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Ila` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Ila` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Ila` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Ila` | `controlled_current` | `SchemaVersion` | `1` |
| `Ilb` | `controlled_current` | `BlockRotation` | `270` |
| `Ilb` | `controlled_current` | `BlockMirror` | `on` |
| `Ilb` | `controlled_current` | `LibraryVersion` | `26002000.1` |
| `Ilb` | `controlled_current` | `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `Ilb` | `controlled_current` | `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `Ilb` | `controlled_current` | `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `Ilb` | `controlled_current` | `ComponentVariantNames` | `["controlled_current"]` |
| `Ilb` | `controlled_current` | `SchemaVersion` | `1` |
| `Vr` | `dc_voltage` | `BlockRotation` | `270` |
| `Vr` | `dc_voltage` | `BlockMirror` | `on` |
| `Vr` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vr` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vr` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vr` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vr` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vr` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vr` | `dc_voltage` | `v0` | `3.3 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (17 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Coa` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Cob` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `FW_il` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 5 | `Ila` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 6 | `Ilb` | `controlled_current` | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `head`, `iT`, `tail` |
| 7 | `PS2S_va` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `PS2S_vb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 9 | `S2PS_il` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 10 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 11 | `Ua` | `bandlimited_opamp` | `ee_lib/Integrated Circuits/Band-Limited Op-Amp` | `p`, `n`, `out` |
| 12 | `Ub` | `bandlimited_opamp` | `ee_lib/Integrated Circuits/Band-Limited Op-Amp` | `p`, `n`, `out` |
| 13 | `VS_va` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 14 | `VS_vb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 15 | `Vr` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 16 | `log_va` | `ToWorkspace` | `ToWorkspace` | — |
| 17 | `log_vb` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Coa` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-6 F` |
| `r` | `0.02 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 2. `Cob` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `10e-6 F` |
| `r` | `0.02 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 3. `FW_il` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_il` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 4. `GND` — `reference`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Electrical Reference`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.reference` |
| `ComponentPath` | `foundation.electrical.elements.reference` |
| `ComponentVariants` | `["foundation.electrical.elements.reference"]` |
| `ComponentVariantNames` | `["reference"]` |
| `SchemaVersion` | `1` |

#### 5. `Ila` — `controlled_current`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Current Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `ComponentVariantNames` | `["controlled_current"]` |
| `SchemaVersion` | `1` |

#### 6. `Ilb` — `controlled_current`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Current Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_current` |
| `ComponentPath` | `foundation.electrical.sources.controlled_current` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_current"]` |
| `ComponentVariantNames` | `["controlled_current"]` |
| `SchemaVersion` | `1` |

#### 7. `PS2S_va` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `V` |
| `AffineConversion` | `off` |

#### 8. `PS2S_vb` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `V` |
| `AffineConversion` | `off` |

#### 9. `S2PS_il` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `A` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 10. `Solver` — `Solver Configuration`
- **Library Path:** `nesl_utility/Solver Configuration`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `solver` |
| `LeftPortType` | `input` |
| `RightPortType` | `generic` |
| `SimulateNoise` | `off` |
| `Profile` | `off` |
| `UseLocalSampling` | `off` |
| `EnableSwitchedLinearOptims` | `on` |
| `FrequencyDomain` | `off` |
| `UseCCode` | `off` |
| `RelTol` | `0.001` |
| `AbsTol` | `0.001` |
| `MinStep` | `1e-09` |
| `ToWorkspace` | `off` |
| `RevertToSquareIcSolve` | `off` |
| `NumHomotopyIterations` | `100` |
| `PhasorMode` | `off` |
| `PhasorModeNumHarmonics` | `1` |
| `ConsistencySolver` | `NEWTON_XTOL_AFTER_FTOL` |
| `CanonicalOrdering` | `CANONICAL` |
| `OptimizeIntermediates` | `OPTIMIZED` |
| `MulticoreSolverChoice` | `BACKWARD_EULER` |
| `IndexReductionMethod` | `DerivativeReplacement` |
| `DoDC` | `off` |
| `ResidualTolerance` | `1e-09` |
| `ConsistencyTolSource` | `GLOBAL` |
| `ConsistencyAbsTol` | `0.001` |
| `ConsistencyRelTol` | `0.001` |
| `ConsistencyTolFactor` | `0.001` |
| `UseLocalSolver` | `off` |
| `LocalSolverChoice` | `NE_BACKWARD_EULER_ADVANCER` |
| `ResolveIndetEquations` | `on` |
| `FunctionEvalNumThread` | `1` |
| `LocalSolverSampleTime` | `0.001` |
| `DoFixedCost` | `off` |
| `MaxNonlinIter` | `3` |
| `MaxModeIter` | `2` |
| `ComputeImpulses` | `off` |
| `ImpulseIterations` | `2` |
| `LinearAlgebra` | `auto` |
| `LinearAlgebraNumThread` | `0` |
| `EquationFormulation` | `NE_TIME_EF` |
| `DelaysMemoryBudget` | `1024` |
| `AutomaticFiltering` | `on` |
| `FilteringTimeConstant` | `0.001` |
| `PartitionStorageMethod` | `AS_NEEDED` |
| `PartitionMemoryBudget` | `1024` |
| `PartitionMethod` | `BALANCED` |
| `MultibodyUseLocalSolver` | `off` |
| `MultibodyLocalSolverChoice` | `ODE1` |
| `MultibodyLocalSolverSampleTime` | `0.001` |

#### 11. `Ua` — `bandlimited_opamp`
- **Library Path:** `ee_lib/Integrated Circuits/Band-Limited Op-Amp`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.bandlimited_opamp` |
| `ComponentPath` | `ee.ic.bandlimited_opamp` |
| `ComponentVariants` | `["ee.ic.bandlimited_opamp"]` |
| `ComponentVariantNames` | `["bandlimited_opamp"]` |
| `SchemaVersion` | `1` |
| `A` | `1e3 1` |
| `Rin` | `1e6 Ohm` |
| `Rout` | `2 Ohm` |
| `Vmin` | `0 V` |
| `Vmax` | `5 V` |
| `Vdotmax` | `1e6 V/s` |
| `f` | `100 Hz` |
| `V0` | `3.3 V` |

#### 12. `Ub` — `bandlimited_opamp`
- **Library Path:** `ee_lib/Integrated Circuits/Band-Limited Op-Amp`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.ic.bandlimited_opamp` |
| `ComponentPath` | `ee.ic.bandlimited_opamp` |
| `ComponentVariants` | `["ee.ic.bandlimited_opamp"]` |
| `ComponentVariantNames` | `["bandlimited_opamp"]` |
| `SchemaVersion` | `1` |
| `A` | `1e3 1` |
| `Rin` | `1e6 Ohm` |
| `Rout` | `2 Ohm` |
| `Vmin` | `0 V` |
| `Vmax` | `5 V` |
| `Vdotmax` | `1e6 V/s` |
| `f` | `100 Hz` |
| `V0` | `3.3 V` |

#### 13. `VS_va` — `voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Voltage Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.voltage` |
| `ComponentPath` | `foundation.electrical.sensors.voltage` |
| `ComponentVariants` | `["foundation.electrical.sensors.voltage"]` |
| `ComponentVariantNames` | `["voltage"]` |
| `SchemaVersion` | `1` |

#### 14. `VS_vb` — `voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Voltage Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.voltage` |
| `ComponentPath` | `foundation.electrical.sensors.voltage` |
| `ComponentVariants` | `["foundation.electrical.sensors.voltage"]` |
| `ComponentVariantNames` | `["voltage"]` |
| `SchemaVersion` | `1` |

#### 15. `Vr` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `3.3 V` |

#### 16. `log_va` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `va` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 17. `log_vb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `GND [V]` ↔ `Solver [rconn:1]`, `Vr [n]`, `VS_va [n]`, `Ilb [head]`, `Cob [n]`, `Ila [head]`, `VS_vb [n]`, `Coa [n]`
2. Connect `S2PS_il [rconn:1]` ↔ `Ilb [iT]`, `Ila [iT]`
3. Connect `Vr [p]` ↔ `Ua [p]`, `Ub [p]`
4. Connect `VS_va [V]` ↔ `PS2S_va [lconn:1]`
5. Connect `VS_vb [V]` ↔ `PS2S_vb [lconn:1]`
6. Connect `VS_va [p]` ↔ `Ua [n]`, `Ila [tail]`, `Coa [p]`, `Ua [out]`
7. Connect `VS_vb [p]` ↔ `Ilb [tail]`, `Ub [out]`, `Cob [p]`, `Ub [n]`

### Signal (Simulink) Connections

1. Route `FW_il [out:1]` → `S2PS_il [in:1]`
2. Route `PS2S_va [out:1]` → `log_va [in:1]`
3. Route `PS2S_vb [out:1]` → `log_vb [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q14_7_wakeup_droop.slx');
out = sim('q14_7_wakeup_droop');
```

![Waveform for q14_7_wakeup_droop](../../../diagrams/waveforms/q14_7.png)

---

# Q14.8 — q14_8_irq_ringing

- **Circuit / Question:** Edge-triggered interrupt over 30 cm of trace: ringing causes extra edges; 47 ohm series termination
- **Simulink Model File:** [`q14_8_irq_ringing.slx`](../../../simulations/models/q14_8_irq_ringing.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch14.m`](../../../simulations/make_waveforms_ch14.m) (`q8`)
- **Reference Waveform:** [`q14_8.png`](../../../diagrams/waveforms/q14_8.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `8e-08` |
| `MaxStep` | `2e-11` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_d` | `FromWorkspace` | `VariableName` | `u_d` |
| `FW_d` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Vca` | `dc_voltage` | `BlockRotation` | `270` |
| `Vca` | `dc_voltage` | `BlockMirror` | `on` |
| `Vca` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vca` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vca` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vca` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vca` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vca` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vca` | `dc_voltage` | `v0` | `3.3 V` |
| `Vcb` | `dc_voltage` | `BlockRotation` | `270` |
| `Vcb` | `dc_voltage` | `BlockMirror` | `on` |
| `Vcb` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vcb` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vcb` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vcb` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vcb` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vcb` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vcb` | `dc_voltage` | `v0` | `3.3 V` |
| `Vda` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vda` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vda` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vda` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vda` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vda` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vda` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vda` | `controlled_voltage` | `SchemaVersion` | `1` |
| `Vdb` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vdb` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vdb` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vdb` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vdb` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vdb` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vdb` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vdb` | `controlled_voltage` | `SchemaVersion` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (26 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Cia` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `Cib` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `Dha` | `pwl_diode` | `fl_lib/Electrical/Electrical Elements/Diode` | `p`, `n` |
| 4 | `Dhb` | `pwl_diode` | `fl_lib/Electrical/Electrical Elements/Diode` | `p`, `n` |
| 5 | `Dla` | `pwl_diode` | `fl_lib/Electrical/Electrical Elements/Diode` | `p`, `n` |
| 6 | `Dlb` | `pwl_diode` | `fl_lib/Electrical/Electrical Elements/Diode` | `p`, `n` |
| 7 | `FW_d` | `FromWorkspace` | `FromWorkspace` | — |
| 8 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 9 | `PS2S_ra` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 10 | `PS2S_rb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 11 | `Rsa` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 12 | `Rsb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 13 | `Rxa` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 14 | `Rxb` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 15 | `S2PS_d` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 16 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 17 | `Ta` | `transmission_line` | `ee_lib/Passive/Lines/Transmission Line` | `p1`, `n1`, `p2`, `n2` |
| 18 | `Tb` | `transmission_line` | `ee_lib/Passive/Lines/Transmission Line` | `p1`, `n1`, `p2`, `n2` |
| 19 | `VS_ra` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 20 | `VS_rb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 21 | `Vca` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 22 | `Vcb` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 23 | `Vda` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 24 | `Vdb` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 25 | `log_ra` | `ToWorkspace` | `ToWorkspace` | — |
| 26 | `log_rb` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Cia` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `4e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 2. `Cib` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `4e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 3. `Dha` — `pwl_diode`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Diode`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.pwl_diode` |
| `ComponentPath` | `foundation.electrical.elements.pwl_diode` |
| `ComponentVariants` | `["foundation.electrical.elements.pwl_diode"]` |
| `ComponentVariantNames` | `["pwl_diode"]` |
| `SchemaVersion` | `1` |
| `Vf` | `0.6 V` |
| `Ron` | `5 Ohm` |
| `Goff` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 4. `Dhb` — `pwl_diode`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Diode`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.pwl_diode` |
| `ComponentPath` | `foundation.electrical.elements.pwl_diode` |
| `ComponentVariants` | `["foundation.electrical.elements.pwl_diode"]` |
| `ComponentVariantNames` | `["pwl_diode"]` |
| `SchemaVersion` | `1` |
| `Vf` | `0.6 V` |
| `Ron` | `5 Ohm` |
| `Goff` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 5. `Dla` — `pwl_diode`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Diode`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.pwl_diode` |
| `ComponentPath` | `foundation.electrical.elements.pwl_diode` |
| `ComponentVariants` | `["foundation.electrical.elements.pwl_diode"]` |
| `ComponentVariantNames` | `["pwl_diode"]` |
| `SchemaVersion` | `1` |
| `Vf` | `0.6 V` |
| `Ron` | `5 Ohm` |
| `Goff` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 6. `Dlb` — `pwl_diode`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Diode`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.pwl_diode` |
| `ComponentPath` | `foundation.electrical.elements.pwl_diode` |
| `ComponentVariants` | `["foundation.electrical.elements.pwl_diode"]` |
| `ComponentVariantNames` | `["pwl_diode"]` |
| `SchemaVersion` | `1` |
| `Vf` | `0.6 V` |
| `Ron` | `5 Ohm` |
| `Goff` | `1e-9 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 7. `FW_d` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_d` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 8. `GND` — `reference`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Electrical Reference`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.reference` |
| `ComponentPath` | `foundation.electrical.elements.reference` |
| `ComponentVariants` | `["foundation.electrical.elements.reference"]` |
| `ComponentVariantNames` | `["reference"]` |
| `SchemaVersion` | `1` |

#### 9. `PS2S_ra` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `V` |
| `AffineConversion` | `off` |

#### 10. `PS2S_rb` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `V` |
| `AffineConversion` | `off` |

#### 11. `Rsa` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `8 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 12. `Rsb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `55 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 13. `Rxa` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 14. `Rxb` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `1 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 15. `S2PS_d` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 16. `Solver` — `Solver Configuration`
- **Library Path:** `nesl_utility/Solver Configuration`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `solver` |
| `LeftPortType` | `input` |
| `RightPortType` | `generic` |
| `SimulateNoise` | `off` |
| `Profile` | `off` |
| `UseLocalSampling` | `off` |
| `EnableSwitchedLinearOptims` | `on` |
| `FrequencyDomain` | `off` |
| `UseCCode` | `off` |
| `RelTol` | `0.001` |
| `AbsTol` | `0.001` |
| `MinStep` | `1e-09` |
| `ToWorkspace` | `off` |
| `RevertToSquareIcSolve` | `off` |
| `NumHomotopyIterations` | `100` |
| `PhasorMode` | `off` |
| `PhasorModeNumHarmonics` | `1` |
| `ConsistencySolver` | `NEWTON_XTOL_AFTER_FTOL` |
| `CanonicalOrdering` | `CANONICAL` |
| `OptimizeIntermediates` | `OPTIMIZED` |
| `MulticoreSolverChoice` | `BACKWARD_EULER` |
| `IndexReductionMethod` | `DerivativeReplacement` |
| `DoDC` | `off` |
| `ResidualTolerance` | `1e-09` |
| `ConsistencyTolSource` | `GLOBAL` |
| `ConsistencyAbsTol` | `0.001` |
| `ConsistencyRelTol` | `0.001` |
| `ConsistencyTolFactor` | `0.001` |
| `UseLocalSolver` | `off` |
| `LocalSolverChoice` | `NE_BACKWARD_EULER_ADVANCER` |
| `ResolveIndetEquations` | `on` |
| `FunctionEvalNumThread` | `1` |
| `LocalSolverSampleTime` | `0.001` |
| `DoFixedCost` | `off` |
| `MaxNonlinIter` | `3` |
| `MaxModeIter` | `2` |
| `ComputeImpulses` | `off` |
| `ImpulseIterations` | `2` |
| `LinearAlgebra` | `auto` |
| `LinearAlgebraNumThread` | `0` |
| `EquationFormulation` | `NE_TIME_EF` |
| `DelaysMemoryBudget` | `1024` |
| `AutomaticFiltering` | `on` |
| `FilteringTimeConstant` | `0.001` |
| `PartitionStorageMethod` | `AS_NEEDED` |
| `PartitionMemoryBudget` | `1024` |
| `PartitionMethod` | `BALANCED` |
| `MultibodyUseLocalSolver` | `off` |
| `MultibodyLocalSolverChoice` | `ODE1` |
| `MultibodyLocalSolverSampleTime` | `0.001` |

#### 17. `Ta` — `transmission_line`
- **Library Path:** `ee_lib/Passive/Lines/Transmission Line`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.passive.lines.transmission_line` |
| `ComponentPath` | `ee.passive.lines.transmission_line` |
| `ComponentVariants` | `["ee.passive.lines.transmission_line"]` |
| `ComponentVariantNames` | `["transmission_line"]` |
| `SchemaVersion` | `1` |
| `model_type` | `ee.enum.lines.modelType.DelayBasedAndLossless 1` |
| `LC_param` | `ee.enum.lines.parameterization.Z0AndCap 1` |
| `TD` | `2 ns` |
| `Z0_delay_based` | `63 Ohm` |
| `Z0` | `50 Ohm` |
| `freq` | `60 Hz` |
| `Ll` | `220 uH/m` |
| `L` | `220 uH/m` |
| `C` | `90 pF/m` |
| `R` | `0.3 Ohm/m` |
| `G` | `5e-6 S/m` |
| `LEN` | `1 m` |
| `N` | `1 1` |

#### 18. `Tb` — `transmission_line`
- **Library Path:** `ee_lib/Passive/Lines/Transmission Line`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.passive.lines.transmission_line` |
| `ComponentPath` | `ee.passive.lines.transmission_line` |
| `ComponentVariants` | `["ee.passive.lines.transmission_line"]` |
| `ComponentVariantNames` | `["transmission_line"]` |
| `SchemaVersion` | `1` |
| `model_type` | `ee.enum.lines.modelType.DelayBasedAndLossless 1` |
| `LC_param` | `ee.enum.lines.parameterization.Z0AndCap 1` |
| `TD` | `2 ns` |
| `Z0_delay_based` | `63 Ohm` |
| `Z0` | `50 Ohm` |
| `freq` | `60 Hz` |
| `Ll` | `220 uH/m` |
| `L` | `220 uH/m` |
| `C` | `90 pF/m` |
| `R` | `0.3 Ohm/m` |
| `G` | `5e-6 S/m` |
| `LEN` | `1 m` |
| `N` | `1 1` |

#### 19. `VS_ra` — `voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Voltage Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.voltage` |
| `ComponentPath` | `foundation.electrical.sensors.voltage` |
| `ComponentVariants` | `["foundation.electrical.sensors.voltage"]` |
| `ComponentVariantNames` | `["voltage"]` |
| `SchemaVersion` | `1` |

#### 20. `VS_rb` — `voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Voltage Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.voltage` |
| `ComponentPath` | `foundation.electrical.sensors.voltage` |
| `ComponentVariants` | `["foundation.electrical.sensors.voltage"]` |
| `ComponentVariantNames` | `["voltage"]` |
| `SchemaVersion` | `1` |

#### 21. `Vca` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `3.3 V` |

#### 22. `Vcb` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `3.3 V` |

#### 23. `Vda` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 24. `Vdb` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 25. `log_ra` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ra` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 26. `log_rb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `rb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Vda [p]` ↔ `Rsa [p]`
2. Connect `Ta [p2]` ↔ `Rxa [p]`
3. Connect `VS_ra [V]` ↔ `PS2S_ra [lconn:1]`
4. Connect `GND [V]` ↔ `Solver [rconn:1]`, `Vda [n]`, `VS_ra [n]`, `VS_rb [n]`, `Ta [n1]`, `Dla [p]`, `Cia [n]`, `Vdb [n]`, `Tb [n2]`, `Cib [n]`, `Vcb [n]`, `Vca [n]`, `Tb [n1]`, `Dlb [p]`, `Ta [n2]`
5. Connect `Dha [n]` ↔ `Vca [p]`
6. Connect `S2PS_d [rconn:1]` ↔ `Vdb [vT]`, `Vda [vT]`
7. Connect `VS_rb [V]` ↔ `PS2S_rb [lconn:1]`
8. Connect `VS_ra [p]` ↔ `Dha [p]`, `Cia [p]`, `Dla [n]`, `Rxa [n]`
9. Connect `VS_rb [p]` ↔ `Dhb [p]`, `Dlb [n]`, `Cib [p]`, `Rxb [n]`
10. Connect `Vdb [p]` ↔ `Rsb [p]`
11. Connect `Rsa [n]` ↔ `Ta [p1]`
12. Connect `Dhb [n]` ↔ `Vcb [p]`
13. Connect `Rsb [n]` ↔ `Tb [p1]`
14. Connect `Tb [p2]` ↔ `Rxb [p]`

### Signal (Simulink) Connections

1. Route `FW_d [out:1]` → `S2PS_d [in:1]`
2. Route `PS2S_ra [out:1]` → `log_ra [in:1]`
3. Route `PS2S_rb [out:1]` → `log_rb [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q14_8_irq_ringing.slx');
out = sim('q14_8_irq_ringing');
```

![Waveform for q14_8_irq_ringing](../../../diagrams/waveforms/q14_8.png)

---

# Q14.9 — q14_9_slow_noisy_irq

- **Circuit / Question:** Slow, noisy interrupt signal (optocoupler + RC, 50 mV noise): plain input vs Schmitt trigger
- **Simulink Model File:** [`q14_9_slow_noisy_irq.slx`](../../../simulations/models/q14_9_slow_noisy_irq.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch14.m`](../../../simulations/make_waveforms_ch14.m) (`q9`)
- **Reference Waveform:** [`q14_9.png`](../../../diagrams/waveforms/q14_9.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.0006` |
| `MaxStep` | `1e-7` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_g` | `FromWorkspace` | `VariableName` | `u_g` |
| `FW_g` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_n` | `FromWorkspace` | `VariableName` | `u_n` |
| `FW_n` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Vn` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vn` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vn` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vn` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vn` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vn` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vn` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vn` | `controlled_voltage` | `SchemaVersion` | `1` |
| `Vp` | `dc_voltage` | `BlockRotation` | `270` |
| `Vp` | `dc_voltage` | `BlockMirror` | `on` |
| `Vp` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vp` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vp` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vp` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vp` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vp` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vp` | `dc_voltage` | `v0` | `3.3 V` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_n` | `Vn:R1` | `[t n]` | `V` |
| `u_g` | `Sw:R1` | `[0 0; 50e-6 0; 50.01e-6 1; 300e-6 1; 300.01e-6 0; T 0]` | `1` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (14 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Cp` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `FW_g` | `FromWorkspace` | `FromWorkspace` | — |
| 3 | `FW_n` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 5 | `PS2S_v` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 6 | `Rp` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 7 | `S2PS_g` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 8 | `S2PS_n` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 9 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 10 | `Sw` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 11 | `VS_v` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 12 | `Vn` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 13 | `Vp` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 14 | `log_v` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Cp` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `10e-9 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 2. `FW_g` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_g` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 3. `FW_n` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_n` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 4. `GND` — `reference`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Electrical Reference`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.reference` |
| `ComponentPath` | `foundation.electrical.elements.reference` |
| `ComponentVariants` | `["foundation.electrical.elements.reference"]` |
| `ComponentVariantNames` | `["reference"]` |
| `SchemaVersion` | `1` |

#### 5. `PS2S_v` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `V` |
| `AffineConversion` | `off` |

#### 6. `Rp` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `10e3 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 7. `S2PS_g` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `1` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 8. `S2PS_n` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 9. `Solver` — `Solver Configuration`
- **Library Path:** `nesl_utility/Solver Configuration`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `solver` |
| `LeftPortType` | `input` |
| `RightPortType` | `generic` |
| `SimulateNoise` | `off` |
| `Profile` | `off` |
| `UseLocalSampling` | `off` |
| `EnableSwitchedLinearOptims` | `on` |
| `FrequencyDomain` | `off` |
| `UseCCode` | `off` |
| `RelTol` | `0.001` |
| `AbsTol` | `0.001` |
| `MinStep` | `1e-09` |
| `ToWorkspace` | `off` |
| `RevertToSquareIcSolve` | `off` |
| `NumHomotopyIterations` | `100` |
| `PhasorMode` | `off` |
| `PhasorModeNumHarmonics` | `1` |
| `ConsistencySolver` | `NEWTON_XTOL_AFTER_FTOL` |
| `CanonicalOrdering` | `CANONICAL` |
| `OptimizeIntermediates` | `OPTIMIZED` |
| `MulticoreSolverChoice` | `BACKWARD_EULER` |
| `IndexReductionMethod` | `DerivativeReplacement` |
| `DoDC` | `off` |
| `ResidualTolerance` | `1e-09` |
| `ConsistencyTolSource` | `GLOBAL` |
| `ConsistencyAbsTol` | `0.001` |
| `ConsistencyRelTol` | `0.001` |
| `ConsistencyTolFactor` | `0.001` |
| `UseLocalSolver` | `off` |
| `LocalSolverChoice` | `NE_BACKWARD_EULER_ADVANCER` |
| `ResolveIndetEquations` | `on` |
| `FunctionEvalNumThread` | `1` |
| `LocalSolverSampleTime` | `0.001` |
| `DoFixedCost` | `off` |
| `MaxNonlinIter` | `3` |
| `MaxModeIter` | `2` |
| `ComputeImpulses` | `off` |
| `ImpulseIterations` | `2` |
| `LinearAlgebra` | `auto` |
| `LinearAlgebraNumThread` | `0` |
| `EquationFormulation` | `NE_TIME_EF` |
| `DelaysMemoryBudget` | `1024` |
| `AutomaticFiltering` | `on` |
| `FilteringTimeConstant` | `0.001` |
| `PartitionStorageMethod` | `AS_NEEDED` |
| `PartitionMemoryBudget` | `1024` |
| `PartitionMethod` | `BALANCED` |
| `MultibodyUseLocalSolver` | `off` |
| `MultibodyLocalSolverChoice` | `ODE1` |
| `MultibodyLocalSolverSampleTime` | `0.001` |

#### 10. `Sw` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `50 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 11. `VS_v` — `voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Voltage Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.voltage` |
| `ComponentPath` | `foundation.electrical.sensors.voltage` |
| `ComponentVariants` | `["foundation.electrical.sensors.voltage"]` |
| `ComponentVariantNames` | `["voltage"]` |
| `SchemaVersion` | `1` |

#### 12. `Vn` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 13. `Vp` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `3.3 V` |

#### 14. `log_v` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `GND [V]` ↔ `VS_v [n]`, `Vp [n]`, `Vn [n]`, `Solver [rconn:1]`
2. Connect `VS_v [V]` ↔ `PS2S_v [lconn:1]`
3. Connect `VS_v [p]` ↔ `Cp [p]`, `Rp [n]`, `Sw [p]`
4. Connect `Cp [n]` ↔ `Sw [n]`, `Vn [p]`
5. Connect `Vp [p]` ↔ `Rp [p]`
6. Connect `S2PS_g [rconn:1]` ↔ `Sw [vT]`
7. Connect `S2PS_n [rconn:1]` ↔ `Vn [vT]`

### Signal (Simulink) Connections

1. Route `FW_n [out:1]` → `S2PS_n [in:1]`
2. Route `FW_g [out:1]` → `S2PS_g [in:1]`
3. Route `PS2S_v [out:1]` → `log_v [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q14_9_slow_noisy_irq.slx');
out = sim('q14_9_slow_noisy_irq');
```

![Waveform for q14_9_slow_noisy_irq](../../../diagrams/waveforms/q14_9.png)

---

# Q14.10 — q14_10_drdy_polling

- **Circuit / Question:** A 150 ns data-ready pulse: polled every 1 us vs captured by an edge-triggered interrupt latch
- **Simulink Model File:** [`q14_10_drdy_polling.slx`](../../../simulations/models/q14_10_drdy_polling.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch14.m`](../../../simulations/make_waveforms_ch14.m) (`q10`)
- **Reference Waveform:** [`q14_10.png`](../../../diagrams/waveforms/q14_10.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `2e-05` |
| `MaxStep` | `2e-9` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_hd` | `FromWorkspace` | `VariableName` | `u_hd` |
| `FW_hd` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_ld` | `FromWorkspace` | `VariableName` | `u_ld` |
| `FW_ld` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Vddd` | `dc_voltage` | `BlockRotation` | `270` |
| `Vddd` | `dc_voltage` | `BlockMirror` | `on` |
| `Vddd` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vddd` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vddd` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vddd` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vddd` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vddd` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vddd` | `dc_voltage` | `v0` | `3.3 V` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_vac` | `Vac:R1` | `[t vrms*sqrt(2)*sin(2*pi*50*t)]` | `V` |
| `u_vs` | `Vs:R1` | `[t 230*sqrt(2)*sin(2*pi*50*t)]` | `V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (16 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `Cl` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `FW_hd` | `FromWorkspace` | `FromWorkspace` | — |
| 3 | `FW_ld` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 5 | `IS_iddd` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 6 | `PS2S_iddd` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 7 | `PS2S_v` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `S2PS_hd` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 9 | `S2PS_ld` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 10 | `Snd` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 11 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 12 | `Spd` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 13 | `VS_v` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 14 | `Vddd` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 15 | `log_iddd` | `ToWorkspace` | `ToWorkspace` | — |
| 16 | `log_v` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `Cl` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `15e-12 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `3.3 V` |

#### 2. `FW_hd` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_hd` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 3. `FW_ld` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_ld` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 4. `GND` — `reference`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Electrical Reference`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.reference` |
| `ComponentPath` | `foundation.electrical.elements.reference` |
| `ComponentVariants` | `["foundation.electrical.elements.reference"]` |
| `ComponentVariantNames` | `["reference"]` |
| `SchemaVersion` | `1` |

#### 5. `IS_iddd` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 6. `PS2S_iddd` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `A` |
| `AffineConversion` | `off` |

#### 7. `PS2S_v` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `V` |
| `AffineConversion` | `off` |

#### 8. `S2PS_hd` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `1` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 9. `S2PS_ld` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `1` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 10. `Snd` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `40 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 11. `Solver` — `Solver Configuration`
- **Library Path:** `nesl_utility/Solver Configuration`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `solver` |
| `LeftPortType` | `input` |
| `RightPortType` | `generic` |
| `SimulateNoise` | `off` |
| `Profile` | `off` |
| `UseLocalSampling` | `off` |
| `EnableSwitchedLinearOptims` | `on` |
| `FrequencyDomain` | `off` |
| `UseCCode` | `off` |
| `RelTol` | `0.001` |
| `AbsTol` | `0.001` |
| `MinStep` | `1e-09` |
| `ToWorkspace` | `off` |
| `RevertToSquareIcSolve` | `off` |
| `NumHomotopyIterations` | `100` |
| `PhasorMode` | `off` |
| `PhasorModeNumHarmonics` | `1` |
| `ConsistencySolver` | `NEWTON_XTOL_AFTER_FTOL` |
| `CanonicalOrdering` | `CANONICAL` |
| `OptimizeIntermediates` | `OPTIMIZED` |
| `MulticoreSolverChoice` | `BACKWARD_EULER` |
| `IndexReductionMethod` | `DerivativeReplacement` |
| `DoDC` | `off` |
| `ResidualTolerance` | `1e-09` |
| `ConsistencyTolSource` | `GLOBAL` |
| `ConsistencyAbsTol` | `0.001` |
| `ConsistencyRelTol` | `0.001` |
| `ConsistencyTolFactor` | `0.001` |
| `UseLocalSolver` | `off` |
| `LocalSolverChoice` | `NE_BACKWARD_EULER_ADVANCER` |
| `ResolveIndetEquations` | `on` |
| `FunctionEvalNumThread` | `1` |
| `LocalSolverSampleTime` | `0.001` |
| `DoFixedCost` | `off` |
| `MaxNonlinIter` | `3` |
| `MaxModeIter` | `2` |
| `ComputeImpulses` | `off` |
| `ImpulseIterations` | `2` |
| `LinearAlgebra` | `auto` |
| `LinearAlgebraNumThread` | `0` |
| `EquationFormulation` | `NE_TIME_EF` |
| `DelaysMemoryBudget` | `1024` |
| `AutomaticFiltering` | `on` |
| `FilteringTimeConstant` | `0.001` |
| `PartitionStorageMethod` | `AS_NEEDED` |
| `PartitionMemoryBudget` | `1024` |
| `PartitionMethod` | `BALANCED` |
| `MultibodyUseLocalSolver` | `off` |
| `MultibodyLocalSolverChoice` | `ODE1` |
| `MultibodyLocalSolverSampleTime` | `0.001` |

#### 12. `Spd` — `controlled_switch`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Switch`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.controlled_switch` |
| `ComponentPath` | `foundation.electrical.elements.controlled_switch` |
| `ComponentVariants` | `["foundation.electrical.elements.controlled_switch"]` |
| `ComponentVariantNames` | `["controlled_switch"]` |
| `SchemaVersion` | `1` |
| `R_closed` | `40 Ohm` |
| `G_open` | `1e-9 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 13. `VS_v` — `voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Voltage Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.voltage` |
| `ComponentPath` | `foundation.electrical.sensors.voltage` |
| `ComponentVariants` | `["foundation.electrical.sensors.voltage"]` |
| `ComponentVariantNames` | `["voltage"]` |
| `SchemaVersion` | `1` |

#### 14. `Vddd` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `3.3 V` |

#### 15. `log_iddd` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `iddd` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 16. `log_v` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `v` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `GND [V]` ↔ `Vddd [n]`, `VS_v [n]`, `Solver [rconn:1]`, `Cl [n]`, `Snd [n]`
2. Connect `S2PS_ld [rconn:1]` ↔ `Snd [vT]`
3. Connect `VS_v [V]` ↔ `PS2S_v [lconn:1]`
4. Connect `IS_iddd [I]` ↔ `PS2S_iddd [lconn:1]`
5. Connect `Vddd [p]` ↔ `IS_iddd [p]`
6. Connect `VS_v [p]` ↔ `Snd [p]`, `Cl [p]`, `Spd [n]`
7. Connect `IS_iddd [n]` ↔ `Spd [p]`
8. Connect `S2PS_hd [rconn:1]` ↔ `Spd [vT]`

### Signal (Simulink) Connections

1. Route `FW_ld [out:1]` → `S2PS_ld [in:1]`
2. Route `FW_hd [out:1]` → `S2PS_hd [in:1]`
3. Route `PS2S_v [out:1]` → `log_v [in:1]`
4. Route `PS2S_iddd [out:1]` → `log_iddd [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q14_10_drdy_polling.slx');
out = sim('q14_10_drdy_polling');
```

![Waveform for q14_10_drdy_polling](../../../diagrams/waveforms/q14_10.png)

---
