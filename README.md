# UART-SPI-I2C Protocol Controller

A Verilog-based digital design project focused on RTL development,
simulation, synthesis, and ASIC physical design using SkyWater Sky130.

## Current Status

- UART transmitter: Implemented.
- Baud-rate generator: Implemented.
- UART ASIC physical design: Completed.
- AND-gate ASIC learning project: Completed.
- SPI: Planned.
- I2C: Planned.
- Integrated protocol controller: Planned.

## UART Features

- 8-bit UART transmission.
- One start bit and one stop bit.
- LSB-first transmission.
- Synchronous active-high reset.
- Busy status output.
- Configurable clock frequency and baud rate.
- Default clock: 50 MHz.
- Default baud rate: 9600.

## Verification

- UART RTL top-level: 50 checks passed.
- Sky130 gate-level simulation: 60 checks passed.
- Verilator lint: No reported warnings after correction.
- Test patterns: 00, FF, 55, AA, A5.

## ASIC Physical Design

Technology: SkyWater Sky130A.
Flow: OpenLane and OpenROAD.
Selected UART run: UART_ASIC_03.

| Parameter | Result |
|---|---:|
| Die dimensions | 160 x 160 um |
| Die area | 25,600 um2 |
| Core area | 13,988.4 um2 |
| Instance area | 1,816.74 um2 |
| Utilization | 12.99% |

DRC, LVS and antenna checks passed.

Timing qualification: Fallback SDC constraints were used.
Formal EQY equivalence checking was skipped.

## Power Estimation

Tool: OpenROAD report_power.
Library corner: Sky130 TT, 25 C, 1.80 V.

| Component | Estimated power |
|---|---:|
| Sequential | 55.78857 uW |
| Combinational | 0.16561 uW |
| Clock | 51.20725 uW |
| Total | 107.1615 uW |

OpenROAD reported 13 annotated pin activities. Internal-net activity
annotation is not complete, so this is a preliminary simulation-based
estimate, not a measurement from fabricated silicon.

See:
physical_design/uart_asic/power_analysis/POWER_ANALYSIS.md

## Layout Preview

![UART ASIC layout](results/uart/uart_asic_layout.png)

Final UART GDS: `physical_design/gds/uart_top.gds`.

## Repository Structure

- rtl/                 Verilog source files
- tb/                  Testbenches
- sim/                 Simulation waveforms
- synthesis/           Netlists and synthesis reports
- physical_design/gds/ Final GDS layouts
- physical_design/lef/ LEF files
- physical_design/def/ DEF files
- physical_design/reports/ Physical-design reports
- results/             Project images

## Tools

Verilog, Icarus Verilog, GTKWave, Verilator, Yosys,
OpenLane, OpenROAD, Sky130 PDK and KLayout.

## Run UART Simulation

```bash
iverilog -g2012 -o sim/uart_top_sim.vvp \
rtl/uart/baud_rate_generator.v \
rtl/uart/uart_transmitter.v \
rtl/uart/uart_top.v \
tb/uart/uart_top_tb.v

vvp sim/uart_top_sim.vvp

```
## Future Work

- Implement SPI master.
- Implement I2C master.
- Add protocol-selection logic.
- Integrate and verify all three protocols.
