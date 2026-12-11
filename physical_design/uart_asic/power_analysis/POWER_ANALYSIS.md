# UART ASIC Power Analysis

## Tool and Technology
- Tool: OpenROAD
- Process: SkyWater Sky130A
- Standard-cell library: sky130_fd_sc_hd
- Library corner: TT, 25°C, 1.80 V
- Design: uart_top
- Clock frequency: 50 MHz

## Methodology
1. Completed the UART RTL design and simulation.
2. Generated the gate-level netlist using the OpenLane physical-design flow.
3. Simulated the gate-level netlist using Icarus Verilog and
   Sky130 functional cell models.
4. Generated a VCD switching-activity file.
5. Loaded the final ODB, SDC, extracted SPEF, and Sky130 Liberty
   into OpenROAD.
6. Loaded switching activity from the VCD using the testbench
   top-level scope.
7. Generated the power report using report_power.

## Results

| Component | Power |
|---|---:|
| Sequential | 55.78857 µW |
| Combinational | 0.16561 µW |
| Clock | 51.20725 µW |
| Macro | 0 µW |
| Pad | 0 µW |
| **Total** | **107.1615 µW** |

### Power Breakdown

- Internal power: 86.39877 µW
- Switching power: 20.76067 µW
- Leakage power: 0.002020 µW
- Total estimated power: 107.1615 µW

## Activity Annotation

OpenROAD reported 13 annotated pin activities.

The VCD was read using the `uart_top_tb` scope.
This confirms top-level pin activity matching, but does not
confirm complete switching-activity annotation of every
internal net.

## Limitations

- These results are simulation-based estimates, not physical
  measurements from a fabricated chip.
- The estimate depends on the simulated input patterns and
  activity assumptions for unannotated internal signals.
- Results are specific to the selected Sky130 library corner
  and operating conditions.
- Further validation with more complete internal activity
  annotation is recommended.
