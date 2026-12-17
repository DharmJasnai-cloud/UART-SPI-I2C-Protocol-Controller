# UART-SPI-I2C Protocol Controller

A multi-protocol digital controller designed in **Verilog HDL**, integrating UART, SPI, and I2C communication interfaces into a single top-level design. The project covers the complete digital-design workflow, from RTL development and functional verification to synthesis, standard-cell mapping, and ASIC physical design using the **SkyWater Sky130A PDK**.

**[GitHub Repository](https://github.com/DharmJasnai-cloud/UART-SPI-I2C-Protocol-Controller)**

## Project Overview

This project implements three widely used serial communication protocols and integrates them through a common protocol-selection interface.

The design was developed and evaluated using open-source EDA tools, including Icarus Verilog, GTKWave, Verilator, Yosys, OpenLane, OpenROAD, and KLayout.

## Key Features

- Modular Verilog RTL architecture.
- UART transmitter and receiver with full-duplex integration.
- SPI master and slave communication.
- I2C master with read/write transactions and ACK handling.
- Integrated top-level protocol selection.
- Functional simulation and waveform verification.
- Verilator RTL linting.
- Generic synthesis and Sky130 standard-cell mapping.
- ASIC floorplanning, placement, clock-tree synthesis, routing, and GDSII generation.
- DRC and LVS verification.

## Architecture

The top-level controller selects one of the three protocol blocks using `protocol_select`.

| `protocol_select` | Selected protocol |
|---|---|
| `2'b00` | UART |
| `2'b01` | SPI |
| `2'b10` | I2C |
| `2'b11` | Reserved |

The protocol blocks operate through their respective interfaces. The selector should remain stable during an active transaction.

## Implemented Protocols

### UART

- Baud-rate generator.
- 8-bit transmitter and receiver.
- Start-bit and stop-bit handling.
- LSB-first serial transmission.
- Full-duplex UART integration.
- Configurable clock frequency and baud rate.
- Default configuration: 50 MHz clock and 9600 baud.

### SPI

- SPI master and slave RTL.
- Full-duplex data transfer.
- Serial clock and chip-select control.
- Verified using master-to-slave and slave-to-master transactions.
- Current implementation uses SPI Mode 0.

### I2C

- I2C master RTL.
- START and STOP condition generation.
- Data write and read operations.
- ACK handling.
- Open-drain SDA control interface; an appropriate pull-up is required on the physical bus.

## Functional Verification

The integrated testbench verifies communication across all three protocols.

| Test | Result |
|---|---|
| UART loopback — `A5` | PASS |
| SPI master-to-slave — `A5` | PASS |
| SPI slave-to-master — `3C` | PASS |
| I2C write — `A5` with ACK | PASS |
| I2C read — `3C` with ACK | PASS |

**Result: ALL PROTOCOL INTEGRATION TESTS PASSED.**

Additional verification:
- Verilator RTL lint: passed.
- Generic Yosys synthesis: completed.
- Sky130 standard-cell mapping: completed.
- Flattened mapped-netlist check: 0 problems.

## Synthesis Results

| Metric | Result |
|---|---:|
| Flattened Sky130 mapped cell area | 7,438.384 µm² |
| OpenLane synthesis cell area | 8,927.312 µm² |
| OpenLane sequential cell area | 4,157.7376 µm² |

The two area figures come from different synthesis flows and should not be treated as directly interchangeable.

## ASIC Physical Design

The integrated design was implemented using:

- **PDK:** SkyWater Sky130A
- **Standard-cell library:** `sky130_fd_sc_hd`
- **Physical-design flow:** OpenLane / OpenROAD
- **Layout format:** GDSII
- **Clock-period constraint:** 20 ns
- **Die dimensions:** 180 µm × 180 µm
- **Core dimensions:** 140 µm × 140 µm

### Physical verification

| Check | Result |
|---|---|
| OpenLane flow | 78/78 stages completed |
| Magic DRC | 0 violations |
| KLayout DRC | 0 violations |
| LVS | Passed |
| Antenna check | Passed |

The implementation also has documented timing and annotation limitations, including slow-corner maximum-slew violations and unannotated nets. It is an educational ASIC implementation, not a fabrication-ready signoff result.

### Estimated power

OpenROAD activity-based power estimation reported approximately **0.501 mW** at the reported nominal slow corner.

This is a simulation-based estimate, not a measurement from fabricated silicon.

## Project Screenshots

### Integrated ASIC Layout

![Integrated UART-SPI-I2C ASIC layout](docs/images/protocol_controller_top_layout.png)

### SPI Master Simulation

![SPI master waveform](docs/images/spi_master_waveform.png)

### I2C Master Simulation

![I2C master waveform](docs/images/i2c_master_waveform.png)

## Repository Structure

```text
UART-SPI-I2C-Protocol-Controller/
├── rtl/
│   ├── uart/
│   ├── spi/
│   ├── i2c/
│   └── top/
├── tb/
│   ├── uart/
│   ├── spi/
│   ├── i2c/
│   └── top/
├── sim/
│   └── waveforms/
├── synthesis/
│   ├── netlist/
│   └── reports/
├── physical_design/
│   ├── protocol_controller_asic/
│   └── gds/
└── docs/
    └── images/
```

## Tools and Technologies

| Category | Tools |
|---|---|
| RTL design | Verilog HDL |
| Simulation | Icarus Verilog |
| Waveform analysis | GTKWave |
| RTL linting | Verilator |
| Logic synthesis | Yosys |
| ASIC implementation | OpenLane, OpenROAD |
| PDK | SkyWater Sky130A |
| Layout inspection | KLayout |
| Version control | Git, GitHub |

## Learning Outcomes

- RTL design and modular hardware architecture.
- FSM-based serial protocol implementation.
- Testbench development and functional debugging.
- Waveform-based verification.
- Logic synthesis and standard-cell mapping.
- ASIC physical-design flow and GDSII generation.
- Timing, area, power, DRC, and LVS report interpretation.

## Author

**Dharm Jasani**  
Electronics and Communication Engineering  
SVNIT Surat

---

*Developed as a hands-on digital VLSI design and ASIC implementation project.*
### Integrated UART-SPI-I2C Simulation

The integrated testbench verifies UART, SPI, and I2C protocol selection and operation in a single simulation.

![Integrated Protocol Controller Waveform](docs/images/protocol_controller_waveform.png)
