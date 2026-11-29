# EM-8R Execution Datapath -- Interactive Questa GUI script
# Run from your project root, e.g.:
#   cd C:/FPGA/alu_cpu
#   do sim/run_execution_datapath.do

if {![file isdirectory work]} { vlib work }
vmap work work

# Package FIRST. Existing modules use the interfaces from previous stages.
vlog -sv rtl/em8r_isa_pkg.sv rtl/instruction_decoder.sv rtl/register_file.sv rtl/alu.sv rtl/execution_datapath.sv tb/tb_execution_datapath.sv
vsim -voptargs=+acc work.tb_execution_datapath

view wave
add wave sim:/tb_execution_datapath/clk
add wave sim:/tb_execution_datapath/reset
add wave sim:/tb_execution_datapath/execute_enable
add wave -radix hex sim:/tb_execution_datapath/instruction
add wave -radix unsigned sim:/tb_execution_datapath/rd_addr
add wave -radix unsigned sim:/tb_execution_datapath/rs_addr
add wave -radix hex sim:/tb_execution_datapath/read_data_a
add wave -radix hex sim:/tb_execution_datapath/read_data_b
add wave -radix hex sim:/tb_execution_datapath/alu_result
add wave -radix hex sim:/tb_execution_datapath/writeback_data
add wave sim:/tb_execution_datapath/valid
add wave sim:/tb_execution_datapath/reg_write
add wave sim:/tb_execution_datapath/flag_write
add wave sim:/tb_execution_datapath/alu_zero
add wave sim:/tb_execution_datapath/alu_carry
add wave sim:/tb_execution_datapath/alu_negative
add wave -radix unsigned sim:/tb_execution_datapath/branch_type
add wave -radix hex sim:/tb_execution_datapath/branch_addr

run -all
wave zoom full
# Deliberately no 'quit' so GUI and waveforms remain open.
