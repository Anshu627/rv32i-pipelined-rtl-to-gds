# RV32I Processor — Physical Design Summary

## Implementation

- Technology: SkyWater 130nm
- Standard Cell Library: sky130_fd_sc_hd
- Flow: OpenLane / OpenROAD
- Design: rv32i_core
- Clock Period: 10 ns
- Target Frequency: 100 MHz

## Physical Design

- Core Utilization: 30.74%
- Die Area: ~0.3655 mm²
- Synthesized Cell Count: ~9,883
- Routing Vias: ~107K

## Timing

- Setup Slack: +3.64 ns
- Hold Slack: +0.33 ns
- Setup Violations: 0
- Hold Violations: 0

## Signoff

- Global Routing: PASS
- Setup Timing: PASS
- Hold Timing: PASS
- GDSII: Generated
- LEF: Generated
- DEF: Generated
- SPEF: Generated
- SDF: Generated
- Gate-Level Netlist: Generated
- LVS Report: Generated
- DRC Report: Generated

## Optimization

The initial implementation encountered global routing congestion.

The physical design was subsequently modified by reducing core utilization and placement density and increasing the available global routing layer limit. The optimized configuration completed the OpenLane flow successfully.
