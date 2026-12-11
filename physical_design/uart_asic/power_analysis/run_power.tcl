set run_dir "physical_design/uart_asic/runs/UART_ASIC_03/final"
set power_dir "physical_design/uart_asic/power_analysis"

set lib [file join $::env(PDK_ROOT) volare sky130 versions \
    0fe599b2afb6708d281543108caf8310912f54af sky130A libs.ref \
    sky130_fd_sc_hd lib sky130_fd_sc_hd__tt_025C_1v80.lib]

set odb [file join $run_dir odb uart_top.odb]
set sdc [file join $run_dir sdc uart_top.sdc]
set spef [file join $run_dir spef nom uart_top.nom.spef]
set vcd [file join $power_dir uart_gatelevel.vcd]

foreach file [list $lib $odb $sdc $spef $vcd] {
    if {![file exists $file]} {
        error "Required file not found: $file"
    }
}

puts "===== 1. Loading Sky130 Liberty ====="
define_corners nom
read_liberty -corner nom $lib

puts "===== 2. Loading final layout database ====="
read_db $odb

puts "===== 3. Loading timing constraints ====="
read_sdc $sdc

puts "===== 4. Loading extracted parasitics ====="
read_spef -corner nom $spef

puts "===== 5. Loading gate-level switching activity ====="
read_vcd -scope uart_top_tb $vcd

puts "===== 6. Reporting power ====="
report_power -corner nom -digits 6
