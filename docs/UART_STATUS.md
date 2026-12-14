# UART Design — RTL to GDSII

## Overview
Integrated UART controller with transmitter, receiver and baud-rate generator.

## Verification
- RTL simulation: PASS
- Verilator lint: PASS
- Sky130 standard-cell mapping: completed
- Production gate-level simulation: PASS
- TX patterns: 00, FF, 55, AA, A5
- RX patterns: 00, FF, 55, AA, A5
- Full duplex: TX C3 and RX 3C

## Physical Design
Technology: SkyWater Sky130A
Standard-cell library: sky130_fd_sc_hd
Clock period: 20 ns
Standard-cell instances: 642
Standard-cell area: 4292.87 um^2
Core utilization: 22.65%
Flip-flops: 70

## Power Estimate
VCD-based estimated total power: approximately 313 uW.
This is an activity-based estimate, not measured silicon power.

## Physical Verification
- GDSII generated
- DRC: PASS
- LVS: PASS
- Antenna check: PASS

## Remaining Limitations
- Maximum fanout violation: 1 branch, fanout 12 against limit 10.
- Maximum slew violations in the slow corner.
- Seven unannotated parasitic drivers.
- Generic fallback SDC used.
- 441 lint warnings reported by the physical-design flow.

These limitations are documented rather than represented as fully clean signoff.

## Layout Screenshots
- `images/uart_full_chip_layout.png`
- `images/uart_zoomed_layout.png`

## Main Physical Design Run
`UART_FULL_CLASSIC_01`
