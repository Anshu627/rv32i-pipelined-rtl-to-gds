# RTL-to-GDSII Design of Pipelined RV32I Processor

A complete RTL-to-GDSII implementation of a 5-stage pipelined RV32I processor using Verilog, OpenLane, OpenROAD, and the SkyWater 130nm (Sky130) PDK.

## Project Overview

This project implements a 32-bit RISC-V processor based on the RV32I base integer instruction set.

The processor follows a classic five-stage pipeline:

```text
IF -> ID -> EX -> MEM -> WB
[200~The RTL implements instruction decoding, arithmetic and logical execution, register-file access, branch handling, data forwarding, load-use hazard detection, pipeline stalling, and pipeline flushing.

Processor Features
32-bit RV32I architecture
32 general-purpose registers
Five-stage pipeline
Instruction Fetch
Instruction Decode
Execute
Memory Access
Write Back
EX/MEM data forwarding
MEM/WB data forwarding
Load-use hazard detection
Pipeline stalling
Branch comparison
Pipeline flushing
Jump and control-transfer support
External instruction-memory interface
External data-memory interface
RTL Architecture
                  +----------------+
Instruction ----->|                |
                  |     IF         |
                  +-------+--------+
                          |
                          v
                  +-------+--------+
                  |     ID         |
                  | Decode / RF    |
                  +-------+--------+
                          |
                          v
                  +-------+--------+
                  |     EX         |
                  | ALU / Branch   |
                  +-------+--------+
                          |
                          v
                  +-------+--------+
                  |     MEM        |
                  | Load / Store   |
                  +-------+--------+
                          |
                          v
                  +-------+--------+
                  |     WB         |
                  | Register Write |
                  +----------------+
RTL Modules
| Module              | Description                                    |
| ------------------- | ---------------------------------------------- |
| `rv32i_core.v`      | Top-level five-stage pipelined processor       |
| `alu.v`             | Arithmetic and logical execution unit          |
| `control_unit.v`    | Instruction decoding and control generation    |
| `branch_unit.v`     | Branch condition evaluation                    |
| `forwarding_unit.v` | EX/MEM and MEM/WB forwarding control           |
| `hazard_unit.v`     | Load-use hazard detection and pipeline control |
| `imm_gen.v`         | Immediate value generation                     |
| `register_file.v`   | 32-entry general-purpose register file         |

Hazard Handling
Data Forwarding

The processor implements forwarding from EX/MEM and MEM/WB pipeline stages to the execute stage to reduce unnecessary stalls caused by RAW dependencies.

Load-Use Hazard

The hazard unit detects dependencies involving a value loaded from memory and stalls the pipeline when the required value is not yet available.

Control Hazards

Branch conditions are evaluated by the branch unit. Pipeline flushing is used when a control-transfer instruction changes the sequential execution path.

RTL-to-GDSII Flow

The design was implemented using OpenLane/OpenROAD and the Sky130 standard-cell library.
Verilog RTL
     |
     v
RTL Elaboration
     |
     v
Yosys Synthesis
     |
     v
Floorplanning
     |
     v
Global Placement
     |
     v
Detailed Placement
     |
     v
Clock Tree Synthesis
     |
     v
Global Routing
     |
     v
Detailed Routing
     |
     v
RC Extraction
     |
     v
Static Timing Analysis
     |
     +---- Setup
     |
     +---- Hold
     |
     v
DRC / LVS
     |
     v
GDSII
Technology and Tools
| Parameter             | Value             |
| --------------------- | ----------------- |
| Process               | SkyWater 130nm    |
| PDK                   | Sky130            |
| Standard Cell Library | `sky130_fd_sc_hd` |
| Physical Design Flow  | OpenLane 1.0.2    |
| PnR                   | OpenROAD          |
| Logic Synthesis       | Yosys             |

Physical Design Results

The successful implementation used a 10 ns clock constraint.
| Metric            |      Result |
| ----------------- | ----------: |
| Clock Period      |       10 ns |
| Target Frequency  |     100 MHz |
| Core Utilization  |     ~30.74% |
| Die Area          | ~0.3655 mm2 |
| Synthesized Cells |      ~9,883 |
| Routing Vias      |       ~107K |
| Setup Slack       |    +3.64 ns |
| Hold Slack        |    +0.33 ns |
| Setup Violations  |           0 |
| Hold Violations   |           0 |

Routing Optimization

The first implementation encountered global-routing congestion.

Initial Configuration
FP_CORE_UTIL      = 45%
PL_TARGET_DENSITY = 55%
GLB_RT_MAXLAYER   = 5
The router reported excessive congestion and the initial implementation did not complete routing.
Optimized Configuration

The physical design was modified to provide additional placement and routing resources:

FP_CORE_UTIL      = 30%
PL_TARGET_DENSITY = 40%
GLB_RT_MAXLAYER   = 6

The optimized implementation successfully completed the OpenLane flow.

Timing

Post-route signoff timing reported:

Clock Period     : 10.00 ns
Target Frequency : 100 MHz
Setup Slack      : +3.64 ns
Setup Violations : 0
Hold Violations  : 0
Max Slew Violations   : 10
Max Fanout Violations : 338

The design meets the specified 100 MHz setup/hold timing requirement in the reported signoff analysis. Remaining max-slew and max-fanout violations are documented for further timing optimization.

Signoff

The final implementation generated:

GDSII layout
LEF abstract
DEF placement/routing database
Gate-level Verilog netlist
Liberty timing model
SDC timing constraints
SPEF parasitic extraction
SDF timing annotation
LVS SPICE netlist
DRC reports
LVS reports
STA reports
IR-drop reports
Repository Structure
rv32i-pipelined-rtl-to-gds/
|
+-- README.md
+-- LICENSE
+-- .gitignore
|
+-- rtl/
|   +-- alu.v
|   +-- branch_unit.v
|   +-- control_unit.v
|   +-- forwarding_unit.v
|   +-- hazard_unit.v
|   +-- imm_gen.v
|   +-- register_file.v
|   +-- rv32i_core.v
|
+-- constraints/
|   +-- config.tcl
|   +-- pin_order.cfg
|
+-- reports/
|   +-- synthesis/
|   +-- floorplan/
|   +-- placement/
|   +-- cts/
|   +-- signoff/
|   +-- optimization/
|   +-- metrics.csv
|   +-- project_summary.md
|
+-- results/
|   +-- gds/
|   +-- lef/
|   +-- def/
|   +-- netlist/
|   +-- spef/
|   +-- sdf/
|   +-- rv32i_core.lib
|   +-- rv32i_core.sdc
|   +-- rv32i_core.spice
|
+-- scripts/
+-- docs/
Physical Design Artifacts
GDSII

results/gds/rv32i_core.gds

Final GDSII layout generated by the physical-design flow.

LEF

results/lef/rv32i_core.lef

Abstract physical representation of the implemented core.

DEF

results/def/rv32i_core.def

Final placement and routing database.

Timing and Parasitics
results/rv32i_core.sdc
results/spef/rv32i_core.spef
results/sdf/rv32i_core.sdf
Gate-Level Netlist
results/netlist/rv32i_core.v
results/netlist/rv32i_core.nl.v
Reproducibility

The repository contains the RTL and physical-design configuration used for the implementation.

RTL:

rtl/

OpenLane configuration:

constraints/config.tcl
constraints/pin_order.cfg

Reports:

reports/

Final physical-design artifacts:

results/
Future Work
Maximum-frequency characterization
Timing-driven synthesis optimization
Higher core utilization while maintaining routability
Clock-tree optimization
Routing congestion analysis
Power optimization
Static IR-drop analysis
OpenROAD GUI analysis
Setup and hold optimization
Physical-design tradeoff analysis
Author

Karthik Pranav

RTL Design | Computer Architecture | ASIC Physical Design | RISC-V
