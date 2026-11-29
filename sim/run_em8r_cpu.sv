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
    tb/tb_em8r_cpu.sv
}
foreach f $sources {if {![file exists $f]} {error "Missing $f in [pwd]"}}
if {![file exists mem/program_isa.hex]} {error "Missing program ROM"}
if {![file isdirectory work]} {vlib work}
vmap work work
vlog -sv {*}$sources
vsim -voptargs=+acc work.tb_em8r_cpu
view wave
add wave sim:/tb_em8r_cpu/clk sim:/tb_em8r_cpu/reset sim:/tb_em8r_cpu/execute_enable
add wave -radix hex sim:/tb_em8r_cpu/dut/pc sim:/tb_em8r_cpu/dut/instruction
add wave sim:/tb_em8r_cpu/dut/pc_load sim:/tb_em8r_cpu/dut/pc_enable
add wave -radix hex sim:/tb_em8r_cpu/dut/pc_jump_addr
add wave sim:/tb_em8r_cpu/dut/z_flag sim:/tb_em8r_cpu/dut/c_flag sim:/tb_em8r_cpu/dut/n_flag
add wave -radix unsigned sim:/tb_em8r_cpu/dut/u_execute/u_datapath/u_regs/regs
add wave sim:/tb_em8r_cpu/dut/reg_write sim:/tb_em8r_cpu/dut/flag_write sim:/tb_em8r_cpu/dut/valid
run -all
wave zoom full
