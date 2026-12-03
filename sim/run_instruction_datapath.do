
# EM-8R Instruction Datapath -- Interactive Questa GUI script
# Run from the project root:
# do sim/run_instruction_datapath.do

if {![file isdirectory work]} { vlib work }
vmap work work

# Compile ISA package first
vlog -sv rtl/em8r_isa_pkg.sv

# Compile hardware modules
vlog -sv rtl/instruction_decoder.sv
vlog -sv rtl/register_file.sv
vlog -sv rtl/alu.sv
vlog -sv rtl/data_memory.sv
vlog -sv rtl/execution_datapath.sv

# Compile testbench
vlog -sv tb/tb_instruction_datapath.sv

# Load simulation
vsim -voptargs=+acc -onfinish stop work.tb_instruction_datapath

# Open waveform window
view wave

# Clock and control signals
add wave -divider "Clock and Control"
add wave sim:/tb_instruction_datapath/clk
add wave sim:/tb_instruction_datapath/reset
add wave sim:/tb_instruction_datapath/execute_enable
add wave sim:/tb_instruction_datapath/valid

# Instruction decoding
add wave -divider "Instruction Decoder"
add wave -radix hex sim:/tb_instruction_datapath/instruction
add wave -radix unsigned sim:/tb_instruction_datapath/rd_addr
add wave -radix unsigned sim:/tb_instruction_datapath/rs_addr
add wave sim:/tb_instruction_datapath/alu_op

# Register file
add wave -divider "Register File"
add wave -radix hex sim:/tb_instruction_datapath/read_data_a
add wave -radix hex sim:/tb_instruction_datapath/read_data_b
add wave sim:/tb_instruction_datapath/reg_write

# ALU
add wave -divider "ALU"
add wave -radix hex sim:/tb_instruction_datapath/alu_result
add wave sim:/tb_instruction_datapath/alu_zero
add wave sim:/tb_instruction_datapath/alu_carry
add wave sim:/tb_instruction_datapath/alu_negative
add wave sim:/tb_instruction_datapath/flag_write

# Writeback
add wave -divider "Writeback"
add wave sim:/tb_instruction_datapath/writeback_sel
add wave -radix hex sim:/tb_instruction_datapath/writeback_data

# Branch control outputs
add wave -divider "Branch Outputs"
add wave -radix unsigned sim:/tb_instruction_datapath/branch_type
add wave -radix hex sim:/tb_instruction_datapath/branch_addr

# Testbench progress
add wave -divider "Testbench"
add wave -radix unsigned sim:/tb_instruction_datapath/passed

# Execute simulation
run -all
wave zoom full

# Keep GUI and waveforms open
