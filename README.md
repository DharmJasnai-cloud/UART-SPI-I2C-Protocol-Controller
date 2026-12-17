# UART-SPI-I2C Protocol Controller

A Verilog-based digital design project focused on RTL development,
functional verification, synthesis, and ASIC physical design using
the SkyWater Sky130 PDK.

## Project Status

- UART baud-rate generator: Implemented.
- UART transmitter: Implemented and verified.
- UART receiver: Implemented and verified.
- Integrated full-duplex UART: Implemented and verified.
- UART Sky130 ASIC implementation: Completed.
- AND-gate ASIC learning project: Completed.
- SPI master: Planned.
- I2C master: Planned.
- Multi-protocol integration: Planned.

## UART Features

- 8-bit UART transmission and reception.
- One start bit and one stop bit.
- LSB-first transmission.
- Synchronous active-high reset.
- Busy status output.
- Configurable clock frequency and baud rate.
- Default clock: 50 MHz.
- Default baud rate: 9600.
- Full-duplex TX and RX integration.

## Verification

- Baud-rate generator, transmitter, receiver, and integrated RTL testbenches completed.
- TX patterns: 00, FF, 55, AA, A5.
- RX patterns: 00, FF, 55, AA, A5.
- Full-duplex test: TX C3 and RX 3C.
- Production gate-level simulation completed.
- Verilator RTL lint clean after corrections.

## ASIC Physical Design

- Technology: SkyWater Sky130A.
- Standard-cell library: `sky130_fd_sc_hd`.
- Flow: OpenLane and OpenROAD.
- Integrated run: `UART_FULL_CLASSIC_01`.

| Parameter | Result |
|---|---:|
| Standard-cell instances | 642 |
| Standard-cell area | 4292.87 µm² |
| Core utilization | 22.65% |
| Flip-flops | 70 |
| Clock period constraint | 20 ns |

Selected GDSII layouts:

- `physical_design/gds/uart_top.gds`
- `physical_design/gds/uart_receiver.gds`
- `physical_design/gds/uart_full_top.gds`

DRC, LVS, and antenna checks passed for the selected integrated run.
Remaining physical-design limitations are documented in
[UART Design Status](docs/UART_STATUS.md).

## Power Estimation

Activity-based OpenROAD power estimation using simulated VCD activity:

| Design | Estimated power |
|---|---:|
| Transmitter-focused design | 107.16 µW |
| Receiver design | Approximately 92 µW |
| Integrated UART | Approximately 313 µW |

These are simulation-based estimates, not measurements from fabricated
silicon. Results depend on workload and switching-activity annotation.

## UART Waveforms

### Transmitter
![UART transmitter waveform](docs/images/uart_transmitter_waveform.png)

### Receiver
![UART receiver waveform](docs/images/uart_receiver_waveform.png)

### Integrated UART
![Integrated UART waveform](docs/images/uart_integrated_waveform.png)

## ASIC Layout Previews

### Full-chip layout
![UART full-chip layout](docs/images/uart_full_chip_layout.png)

### Zoomed routing view
![UART zoomed layout](docs/images/uart_zoomed_layout.png)

### Integrated UART top-level view
![Integrated UART top-level layout](docs/images/uart_top_layout.png)

## Repository Structure

| Directory | Contents |
|---|---|
| `rtl/` | Verilog RTL modules |
| `tb/` | Simulation testbenches |
| `sim/waveforms/` | VCD simulation waveforms |
| `synthesis/netlist/` | Synthesized netlists |
| `synthesis/reports/` | Synthesis and mapping reports |
| `physical_design/` | ASIC physical-design files |
| `physical_design/gds/` | Selected GDSII layouts |
| `docs/` | Documentation and screenshots |

## Tools

Verilog, Icarus Verilog, GTKWave, Verilator, Yosys,
OpenLane, OpenROAD, SkyWater Sky130 PDK, and KLayout.

## Run Integrated UART RTL Simulation

From the repository root:

```bash
iverilog -g2012 -s uart_top_tb -o /tmp/uart_top_tb \
  tb/uart/uart_top_tb.v \
  rtl/uart/baud_rate_generator.v \
  rtl/uart/uart_transmitter.v \
  rtl/uart/uart_receiver.v \
  rtl/uart/uart_top.v

vvp /tmp/uart_top_tb
```

## Future Work

- Implement SPI master.
- Implement I2C master.
- Add protocol-selection logic.
- Integrate and verify all three protocols.

## Project Screenshots

### Integrated ASIC Layout
![Integrated ASIC Layout](docs/images/protocol_controller_top_layout.png)

### SPI Master Simulation
![SPI Master Waveform](docs/images/spi_master_waveform.png)

### I2C Master Simulation
![I2C Master Waveform](docs/images/i2c_master_waveform.png)
