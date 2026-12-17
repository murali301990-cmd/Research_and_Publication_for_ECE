# Q2.3 — q2_3_beta_vs_ic

- **Topic:** T2.1 First Transistor Model: Current Amplifier, β
- **Circuit / Question:** A power NPN must switch a 3 A solenoid. The datasheet says "h_FE = 25 min at 3 A", but the typical curve shows about 80. How much base current do you design for, and why?
- **Simulink Model File:** [`q2_3_beta_vs_ic.slx`](../../../../simulations/models/q2_3_beta_vs_ic.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch02.m`](../../../../simulations/make_waveforms_ch02.m) (`q3`)
- **Reference Waveform:** [`q2_3.png`](../../../../diagrams/waveforms/q2_3.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `1` |
| `MaxStep` | `1e-3` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_vb` | `FromWorkspace` | `VariableName` | `u_vb` |
| `FW_vb` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `Vb` | `controlled_voltage` | `BlockRotation` | `270` |
| `Vb` | `controlled_voltage` | `BlockMirror` | `on` |
| `Vb` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `Vb` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `Vb` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `Vb` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `Vb` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `Vb` | `controlled_voltage` | `SchemaVersion` | `1` |
| `Vc` | `dc_voltage` | `BlockRotation` | `270` |
| `Vc` | `dc_voltage` | `BlockMirror` | `on` |
| `Vc` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vc` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vc` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vc` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vc` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vc` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vc` | `dc_voltage` | `v0` | `4 V` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_vb` | `Vb:R1` | `[0 0.45; 1 1.35]` | `V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (13 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `FW_vb` | `FromWorkspace` | `FromWorkspace` | — |
| 2 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 3 | `IS_ib` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 4 | `IS_ic` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 5 | `PS2S_ib` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 6 | `PS2S_ic` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 7 | `Q` | `spice_npn` | `ee_lib/Additional Components/SPICE Semiconductors/SPICE NPN` | `bx`, `cx`, `sx`, `ex` |
| 8 | `S2PS_vb` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 9 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 10 | `Vb` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 11 | `Vc` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 12 | `log_ib` | `ToWorkspace` | `ToWorkspace` | — |
| 13 | `log_ic` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `FW_vb` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_vb` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 2. `GND` — `reference`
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

#### 3. `IS_ib` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 4. `IS_ic` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 5. `PS2S_ib` — `PS-Simulink Converter`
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

#### 6. `PS2S_ic` — `PS-Simulink Converter`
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

#### 7. `Q` — `spice_npn`
- **Library Path:** `ee_lib/Additional Components/SPICE Semiconductors/SPICE NPN`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.additional.spice_semiconductors.spice_npn` |
| `ComponentPath` | `ee.additional.spice_semiconductors.spice_npn` |
| `ComponentVariants` | `["ee.additional.spice_semiconductors.spice_npn"]` |
| `ComponentVariantNames` | `["spice_npn"]` |
| `SchemaVersion` | `1` |
| `AREA` | `1.0 m^2` |
| `SCALE` | `1 1` |
| `IS` | `1e-12 A/m^2` |
| `BF` | `120 1` |
| `NF` | `1 1` |
| `VAF` | `100 V` |
| `IKF` | `1.2 A/m^2` |
| `ISE` | `5e-11 A/m^2` |
| `NE` | `1.6 1` |
| `BR` | `1 1` |
| `NR` | `1 1` |
| `VAR` | `Inf V` |
| `IKR` | `Inf A/m^2` |
| `ISC` | `0 A/m^2` |
| `NC` | `2 1` |
| `RB` | `2 Ohm*m^2` |
| `IRB` | `Inf A/m^2` |
| `RBM` | `0 Ohm*m^2` |
| `RE` | `0.02 Ohm*m^2` |
| `RC` | `0.03 Ohm*m^2` |
| `C_param` | `1 1` |
| `FC` | `0.5 1` |
| `IC_given` | `1 1` |
| `ICVBE` | `0 V` |
| `ICVCE` | `0 V` |
| `CJE` | `0 F/m^2` |
| `VJE` | `0.75 V` |
| `MJE` | `0.33 1` |
| `TF` | `0 s` |
| `XTF` | `0 1` |
| `VTF` | `Inf V` |
| `ITF` | `0 A/m^2` |
| `CJC` | `0 F/m^2` |
| `VJC` | `0.75 V` |
| `MJC` | `0.33 1` |
| `XCJC` | `1 1` |
| `TR` | `0 s` |
| `CJS` | `0 F/m^2` |
| `VJS` | `0.75 V` |
| `MJS` | `0 1` |
| `T_param` | `1 1` |
| `XTB` | `0 1` |
| `EG` | `1.11 eV` |
| `XTI` | `3 1` |
| `TFIXED` | `300.15 K` |
| `TMEAS` | `300.15 K` |
| `TOFFSET` | `0 K` |

#### 8. `S2PS_vb` — `Simulink-PS Converter`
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

#### 10. `Vb` — `controlled_voltage`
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

#### 11. `Vc` — `dc_voltage`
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
| `v0` | `4 V` |

#### 12. `log_ib` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ib` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 13. `log_ic` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `ic` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `IS_ic [I]` ↔ `PS2S_ic [lconn:1]`
2. Connect `Vb [p]` ↔ `IS_ib [p]`
3. Connect `S2PS_vb [rconn:1]` ↔ `Vb [vT]`
4. Connect `IS_ic [n]` ↔ `Q [cx]`
5. Connect `Vc [p]` ↔ `IS_ic [p]`
6. Connect `IS_ib [n]` ↔ `Q [bx]`
7. Connect `IS_ib [I]` ↔ `PS2S_ib [lconn:1]`
8. Connect `Q [sx]` ↔ `Vb [n]`, `Solver [rconn:1]`, `Vc [n]`, `GND [V]`, `Q [ex]`

### Signal (Simulink) Connections

1. Route `FW_vb [out:1]` → `S2PS_vb [in:1]`
2. Route `PS2S_ic [out:1]` → `log_ic [in:1]`
3. Route `PS2S_ib [out:1]` → `log_ib [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q2_3_beta_vs_ic.slx');
out = sim('q2_3_beta_vs_ic');
```

![Waveform for q2_3_beta_vs_ic](../../../../diagrams/waveforms/q2_3.png)
