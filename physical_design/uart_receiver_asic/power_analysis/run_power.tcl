# 1. Load Sky130 standard-cell power models
read_liberty $::env(PDK_ROOT)/volare/sky130/versions/0fe599b2afb6708d281543108caf8310912f54af/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

# 2. Load the final physical design
read_db physical_design/uart_receiver_asic/runs/UART_RECEIVER_CLASSIC_01/final/odb/uart_receiver.odb

# 3. Load timing constraints
read_sdc physical_design/uart_receiver_asic/runs/UART_RECEIVER_CLASSIC_01/final/sdc/uart_receiver.sdc

# 4. Load extracted wire parasitics
read_spef physical_design/uart_receiver_asic/runs/UART_RECEIVER_CLASSIC_01/final/spef/nom/uart_receiver.nom.spef

# 5. Load gate-level switching activity
read_vcd -scope uart_receiver_gatelevel_tb/dut sim/waveforms/uart_receiver_production_gatelevel.vcd

# 6. Calculate power
report_power
