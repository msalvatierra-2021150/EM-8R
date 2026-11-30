# Run from project root in Questa GUI
set sources {
    rtl/em8r_isa_pkg.sv
    rtl/program_counter.sv
    rtl/instruction_memory.sv
    rtl/instruction_fetch.sv
    rtl/instruction_decoder.sv
    rtl/register_file.sv
    rtl/alu.sv
    rtl/execution_datapath.sv
    rtl/status_register.sv
    rtl/execution_with_status.sv
    rtl/branch_control.sv
    rtl/em8r_cpu.sv
    tb/tb_em8r_extended.sv
}
foreach f $sources {if {![file exists $f]} {error "Missing $f in [pwd]"}}
if {![file exists mem/program_extended.hex]} {error "Missing program ROM"}
if {![file isdirectory work]} {vlib work}
vmap work work
vlog -sv {*}$sources
vsim -voptargs=+acc work.tb_em8r_extended
view wave
add wave sim:/tb_em8r_extended/clk sim:/tb_em8r_extended/reset sim:/tb_em8r_extended/execute_enable
add wave -radix hex sim:/tb_em8r_extended/dut/pc sim:/tb_em8r_extended/dut/instruction
add wave sim:/tb_em8r_extended/dut/pc_load sim:/tb_em8r_extended/dut/pc_enable
add wave -radix hex sim:/tb_em8r_extended/dut/pc_jump_addr
add wave sim:/tb_em8r_extended/dut/z_flag sim:/tb_em8r_extended/dut/c_flag sim:/tb_em8r_extended/dut/n_flag
add wave -radix unsigned sim:/tb_em8r_extended/dut/u_execute/u_datapath/u_regs/regs
add wave sim:/tb_em8r_extended/dut/reg_write sim:/tb_em8r_extended/dut/flag_write sim:/tb_em8r_extended/dut/valid
add wave -radix hex sim:/tb_em8r_extended/dut/io_in sim:/tb_em8r_extended/dut/io_out
add wave sim:/tb_em8r_extended/dut/halted sim:/tb_em8r_extended/dut/halt_request
run -all
wave zoom full
