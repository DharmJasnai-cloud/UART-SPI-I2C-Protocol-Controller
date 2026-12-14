# UART Design — RTL to GDSII

## 1. Overview

The UART subsystem contains a baud-rate generator, transmitter,
receiver, and integrated full-duplex top-level controller.

The implementation was developed in Verilog and taken through
simulation, synthesis, Sky130 standard-cell mapping, and ASIC
physical-design implementation.

## 2. RTL Modules

| Module | Source |
|---|---|
| Baud-rate generator | `rtl/uart/baud_rate_generator.v` |
| UART transmitter | `rtl/uart/uart_transmitter.v` |
| UART receiver | `rtl/uart/uart_receiver.v` |
| Integrated UART | `rtl/uart/uart_top.v` |

Default configuration:
- Clock frequency: 50 MHz
- Baud rate: 9600
- Data width: 8 bits
- One start bit and one stop bit
- LSB-first transmission
- Synchronous active-high reset

## 3. Functional Verification

RTL simulation:
- Baud-rate generator testbench completed.
- Transmitter testbench completed.
- Receiver testbench completed.
- Integrated UART testbench completed.

Verified byte patterns:
`00`, `FF`, `55`, `AA`, `A5`

Integrated full-duplex test:
- TX data: `C3`
- RX data: `3C`
- Result: PASS

Production gate-level simulation was also completed.

Verilator lint was clean for the UART RTL after corrections.
The physical-design flow separately reported 441 lint warnings;
these are documented under physical-design limitations.

## 4. Synthesis

Yosys was used for RTL synthesis and Sky130 standard-cell mapping.

Generated netlists and reports are stored in:
- `synthesis/netlist/`
- `synthesis/reports/`

## 5. Physical Design

Technology: SkyWater Sky130A
Standard-cell library: `sky130_fd_sc_hd`
Tools: OpenLane and OpenROAD

### Integrated UART

Main run: `UART_FULL_CLASSIC_01`

| Parameter | Result |
|---|---:|
| Standard-cell instances | 642 |
| Standard-cell area | 4292.87 µm² |
| Core utilization | 22.65% |
| Flip-flops | 70 |
| Clock period constraint | 20 ns |

### Selected GDSII Deliverables

| Design | GDS file |
|---|---|
| Transmitter-focused UART | `physical_design/gds/uart_top.gds` |
| UART receiver | `physical_design/gds/uart_receiver.gds` |
| Integrated UART | `physical_design/gds/uart_full_top.gds` |

## 6. Power Estimation

Activity-based power estimation was performed with OpenROAD using
simulated switching activity from VCD files.

| Design | Estimated total power |
|---|---:|
| Transmitter-focused design | 107.16 µW |
| Receiver design | Approximately 92 µW |
| Integrated UART | Approximately 313 µW |

These are simulation-based estimates, not measurements from fabricated
silicon. Results depend on the testbench workload, library corner,
and completeness of switching-activity annotation.

The transmitter-focused power report documents 13 annotated pin
activities. Internal activity annotation is not complete.

Detailed reports and scripts are stored in each design's
`power_analysis/` directory.

## 7. Physical Verification

For the selected integrated run:
- GDSII generation: PASS
- DRC: PASS
- LVS: PASS
- Antenna check: PASS

## 8. Remaining Limitations

The integrated physical-design run has the following limitations:

- Maximum fanout violation: one branch with fanout 12 against a limit of 10.
- Maximum slew violations in the slow corner.
- Seven unannotated parasitic drivers.
- Generic fallback SDC constraints were used.
- 441 lint warnings were reported by the physical-design flow.

These limitations mean the implementation should not be described
as fully clean signoff.

## 9. Waveform and Layout Evidence

### RTL Simulation Waveforms

![UART transmitter waveform](images/uart_transmitter_waveform.png)

![UART receiver waveform](images/uart_receiver_waveform.png)

![Integrated UART waveform](images/uart_integrated_waveform.png)

### ASIC Layout Screenshots

![UART full-chip layout](images/uart_full_chip_layout.png)

![UART zoomed routing view](images/uart_zoomed_layout.png)

![Integrated UART top-level layout](images/uart_top_layout.png)

## 10. Main Integrated Physical-Design Run

`physical_design/uart_full_asic/runs/UART_FULL_CLASSIC_01/`

The run directory is excluded from Git to avoid uploading large
intermediate physical-design files. Selected final GDSII deliverables
are retained under `physical_design/gds/`.
