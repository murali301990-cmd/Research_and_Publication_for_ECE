# Q13.24 — q13_24_undersampling

- **Topic:** T13.5 Flash ADCs and Undersampling
- **Circuit / Question:** Can you digitise a 10.7 MHz IF signal with a 4 MS/s ADC? What does the ADC's input bandwidth have to be?
- **Simulink Model File:** [`q13_24_undersampling.slx`](../../../../simulations/models/q13_24_undersampling.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch13.m`](../../../../simulations/make_waveforms_ch13.m) (`q24`)
- **Reference Waveform:** [`q13_24.png`](../../../../diagrams/waveforms/q13_24.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `6e-06` |
| `MaxStep` | `2e-10` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_ga` | `FromWorkspace` | `VariableName` | `u_ga` |
| `FW_ga` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_gb` | `FromWorkspace` | `VariableName` | `u_gb` |
| `FW_gb` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `FW_vs` | `FromWorkspace` | `VariableName` | `u_vs` |
| `FW_vs` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Vs` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vs` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vs` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vs` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vs` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vs` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vs` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vs` | `controlled_voltage` | `SchemaVersion` | `1` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_vs` | `Vs:R1` | `[t sin(2*pi*f0*t)]` | `V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (23 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `CHa` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 2 | `CHb` | `capacitor` | `fl_lib/Electrical/Electrical Elements/Capacitor` | `p`, `n` |
| 3 | `FW_ga` | `FromWorkspace` | `FromWorkspace` | — |
| 4 | `FW_gb` | `FromWorkspace` | `FromWorkspace` | — |
| 5 | `FW_vs` | `FromWorkspace` | `FromWorkspace` | — |
| 6 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 7 | `PS2S_ha` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 8 | `PS2S_hb` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 9 | `PS2S_vin` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 10 | `Rs` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 11 | `S2PS_ga` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 12 | `S2PS_gb` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 13 | `S2PS_vs` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 14 | `SWa` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 15 | `SWb` | `controlled_switch` | `fl_lib/Electrical/Electrical Elements/Switch` | `p`, `vT`, `n` |
| 16 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 17 | `VS_ha` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 18 | `VS_hb` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 19 | `VS_vin` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 20 | `Vs` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 21 | `log_ha` | `ToWorkspace` | `ToWorkspace` | — |
| 22 | `log_hb` | `ToWorkspace` | `ToWorkspace` | — |
| 23 | `log_vin` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `CHa` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 2. `CHb` — `capacitor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Capacitor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.capacitor` |
| `ComponentPath` | `foundation.electrical.elements.capacitor` |
| `ComponentVariants` | `["foundation.electrical.elements.capacitor"]` |
| `ComponentVariantNames` | `["capacitor"]` |
| `SchemaVersion` | `1` |
| `c` | `1e-11 F` |
| `r` | `1e-6 Ohm` |
| `g` | `0 1/Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |
| `vc_specify` | `on` |
| `vc_priority` | `High` |
| `vc` | `0 V` |

#### 3. `FW_ga` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_ga` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 4. `FW_gb` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_gb` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 5. `FW_vs` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_vs` |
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

#### 7. `PS2S_ha` — `PS-Simulink Converter`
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

#### 8. `PS2S_hb` — `PS-Simulink Converter`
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

#### 9. `PS2S_vin` — `PS-Simulink Converter`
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

#### 10. `Rs` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `25 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 11. `S2PS_ga` — `Simulink-PS Converter`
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

#### 12. `S2PS_gb` — `Simulink-PS Converter`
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

#### 13. `S2PS_vs` — `Simulink-PS Converter`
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

#### 14. `SWa` — `controlled_switch`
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
| `G_open` | `1e-12 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 15. `SWb` — `controlled_switch`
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
| `R_closed` | `2000 Ohm` |
| `G_open` | `1e-12 1/Ohm` |
| `Threshold` | `0.5 1` |
| `i` | `0 A` |
| `v` | `0 V` |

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

#### 17. `VS_ha` — `voltage`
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

#### 18. `VS_hb` — `voltage`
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

#### 19. `VS_vin` — `voltage`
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

#### 20. `Vs` — `controlled_voltage`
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

#### 21. `log_ha` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ha` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 22. `log_hb` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `hb` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 23. `log_vin` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vin` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `S2PS_vs [rconn:1]` ↔ `Vs [vT]`
2. Connect `S2PS_gb [rconn:1]` ↔ `SWb [vT]`
3. Connect `Vs [p]` ↔ `Rs [p]`
4. Connect `GND [V]` ↔ `VS_vin [n]`, `CHa [n]`, `Vs [n]`, `VS_ha [n]`, `VS_hb [n]`, `CHb [n]`, `Solver [rconn:1]`
5. Connect `VS_ha [V]` ↔ `PS2S_ha [lconn:1]`
6. Connect `VS_hb [V]` ↔ `PS2S_hb [lconn:1]`
7. Connect `VS_hb [p]` ↔ `CHb [p]`, `SWb [n]`
8. Connect `VS_ha [p]` ↔ `CHa [p]`, `SWa [n]`
9. Connect `SWb [p]` ↔ `VS_vin [p]`, `SWa [p]`, `Rs [n]`
10. Connect `S2PS_ga [rconn:1]` ↔ `SWa [vT]`
11. Connect `VS_vin [V]` ↔ `PS2S_vin [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_vs [out:1]` → `S2PS_vs [in:1]`
2. Route `FW_gb [out:1]` → `S2PS_gb [in:1]`
3. Route `FW_ga [out:1]` → `S2PS_ga [in:1]`
4. Route `PS2S_hb [out:1]` → `log_hb [in:1]`
5. Route `PS2S_ha [out:1]` → `log_ha [in:1]`
6. Route `PS2S_vin [out:1]` → `log_vin [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q13_24_undersampling.slx');
out = sim('q13_24_undersampling');
```

![Waveform for q13_24_undersampling](../../../../diagrams/waveforms/q13_24.png)
