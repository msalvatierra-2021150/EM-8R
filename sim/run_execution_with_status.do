# Run from the same project root as the existing EM-8R files:
#   cd C:/FPGA/alu_cpu
#   do sim/run_execution_with_status.do
set sources {
    rtl/em8r_isa_pkg.sv
    rtl/instruction_decoder.sv
    rtl/register_file.sv
    rtl/alu.sv
    rtl/execution_datapath.sv
    rtl/status_register.sv
    rtl/execution_with_status.sv
    tb/tb_execution_with_status.sv
}
foreach f $sources {
    if {![file exists $f]} {error "Missing $f. Current directory: [pwd]"}
}
if {![file isdirectory work]} {vlib work}
vmap work work
# Package first; the rest in dependency order.
vlog -sv {*}$sources
vsim -voptargs=+acc work.tb_execution_with_status
view wave
add wave sim:/tb_execution_with_status/clk
add wave sim:/tb_execution_with_status/reset
add wave sim:/tb_execution_with_status/execute_enable
add wave -radix hex sim:/tb_execution_with_status/instruction
add wave -radix hex sim:/tb_execution_with_status/read_data_a
add wave -radix hex sim:/tb_execution_with_status/read_data_b
add wave -radix hex sim:/tb_execution_with_status/alu_result
add wave -radix hex sim:/tb_execution_with_status/writeback_data
add wave sim:/tb_execution_with_status/reg_write
add wave sim:/tb_execution_with_status/flag_write
add wave sim:/tb_execution_with_status/alu_zero
add wave sim:/tb_execution_with_status/alu_carry
add wave sim:/tb_execution_with_status/alu_negative
add wave sim:/tb_execution_with_status/z_flag
add wave sim:/tb_execution_with_status/c_flag
add wave sim:/tb_execution_with_status/n_flag
# Register contents are verified by the self-checking testbench.
# In the GUI, expand dut > u_datapath > u_regs to inspect individual words.
run -all
wave zoom full
# Intentionally do NOT quit.
