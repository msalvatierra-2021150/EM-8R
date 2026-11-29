# Run from the project root in Questa GUI:
#   cd C:/FPGA/alu_cpu
#   do sim/run_status_register.do
foreach f {rtl/status_register.sv tb/tb_status_register.sv} {
    if {![file exists $f]} {error "Missing $f. Current directory: [pwd]"}
}
if {![file isdirectory work]} {vlib work}
vmap work work
vlog -sv rtl/status_register.sv tb/tb_status_register.sv
vsim -voptargs=+acc work.tb_status_register
view wave
add wave sim:/tb_status_register/clk
add wave sim:/tb_status_register/reset
add wave sim:/tb_status_register/flag_write
add wave sim:/tb_status_register/alu_zero
add wave sim:/tb_status_register/alu_carry
add wave sim:/tb_status_register/alu_negative
add wave sim:/tb_status_register/z_flag
add wave sim:/tb_status_register/c_flag
add wave sim:/tb_status_register/n_flag
run -all
wave zoom full
# No quit command: leave Questa GUI and waveforms open.
