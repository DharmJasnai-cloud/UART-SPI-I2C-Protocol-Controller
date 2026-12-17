# UART-SPI-I2C Protocol Controller — Integrated ASIC Status

## Design Overview

Integrated RTL controller containing:
- UART transmitter and receiver
- SPI Mode 0 master and slave
- I2C master with open-drain SDA interface
- Protocol selection: UART (00), SPI (01), I2C (10)

All three protocol blocks are instantiated in the top-level design.
Only request enables are gated by protocol selection.

## Functional Verification

Integrated testbench: `tb/top/protocol_controller_tb.v`

Verified:
- UART loopback: A5
- SPI master-to-slave: A5
- SPI slave-to-master: 3C
- I2C write: A5 with ACK
- I2C read: 3C with ACK

Result: ALL PROTOCOL INTEGRATION TESTS PASSED.

## RTL and Synthesis

- Verilator lint: passed.
- Generic Yosys synthesis: completed.
- Sky130 standard-cell mapping: completed.
- Flattened mapped netlist check: 0 problems.
- Separate Yosys mapped area: 7438.384 µm².

OpenLane synthesis:
- Cell area: 8927.312 µm²
- Sequential area: 4157.7376 µm²
- Sequential area fraction: 46.57%

## Physical Design

Technology: SkyWater SKY130A
Standard-cell library: sky130_fd_sc_hd
Flow: OpenLane Classic
Die area: 180 × 180 µm
Core area: 140 × 140 µm
Clock period constraint: 20 ns

Final GDS:
`physical_design/gds/protocol_controller_top.gds`

Verification:
- OpenLane flow: 78/78 stages completed
- Magic DRC errors: 0
- KLayout DRC errors: 0
- LVS device differences: 0
- LVS net differences: 0
- LVS unmatched pins: 0
- Antenna check: passed
- XOR differences: 0
- Maximum capacitance violations: 0

## Timing and Power

Reported slow-corner power estimate:
- Total: 0.5014163 mW
- Sequential: 54.3%
- Combinational: 8.3%
- Clock: 37.4%

This is a tool-estimated value, not measured silicon power.

At the reported max-FF corner:
- Setup TNS: 0
- Hold TNS: 0
- Setup violations: 0
- Hold violations: 0
- Hold worst slack: 0.111045 ns

Limitations:
- OpenLane used generic fallback SDC files.
- Max-slew violations were reported in three slow corners.
- 14 unannotated nets were reported.
- 442 lint warnings were reported.

This implementation has passed physical DRC, LVS and antenna checks,
but is not claimed as timing signoff-clean or fabrication-ready.

## Reproducibility

Configuration:
`physical_design/protocol_controller_asic/config.json`

Simulation waveform:
`sim/waveforms/protocol_controller.vcd`

Mapped netlist:
`synthesis/netlist/protocol_controller_flat_sky130.v`

Metrics:
`physical_design/reports/protocol_controller_metrics.json`
