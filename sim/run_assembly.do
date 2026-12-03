# Run from project root in Questa GUI.
# Optional: add +EXPECT_OUT=08 to the vsim line to assert a result.
# Add +INPUT=A5 to the vsim line to supply external input.
set sources {
    rtl/em8r_isa_pkg.sv
    rtl/program_counter.sv
    rtl/instruction_memory.sv
    rtl/instruction_fetch.sv
    rtl/instruction_decoder.sv
    rtl/register_file.sv
    rtl/alu.sv
    rtl/data_memory.sv
    rtl/execution_datapath.sv
    rtl/status_register.sv
    rtl/execution_with_status.sv
    rtl/branch_control.sv
    rtl/em8r_cpu.sv
    tb/tb_assembly.sv
}
foreach f $sources {if {![file exists $f]} {error "Missing $f in [pwd]"}}
# Always assemble the latest source before loading the ROM.
# Change python to your Python executable if needed.
if {[catch {exec python isa/pss1_pass2_assembler.py isa/program_user.asm mem/program_user.hex 2>@1} result]} {
    error "Assembly failed; simulation stopped:\n$result"
}
puts $result
if {![file exists mem/program_user.hex]} {error "Missing program ROM"}
catch {quit -sim}
if {![file isdirectory work]} {vlib work}
vmap work work
vlog -sv {*}$sources
vsim -voptargs=+acc work.tb_assembly
view wave
add wave sim:/tb_assembly/clk sim:/tb_assembly/reset sim:/tb_assembly/execute_enable
add wave -radix hex sim:/tb_assembly/dut/pc sim:/tb_assembly/dut/instruction
add wave sim:/tb_assembly/dut/pc_load sim:/tb_assembly/dut/pc_enable
add wave -radix hex sim:/tb_assembly/dut/pc_jump_addr
add wave sim:/tb_assembly/dut/z_flag sim:/tb_assembly/dut/c_flag sim:/tb_assembly/dut/n_flag
add wave -radix unsigned sim:/tb_assembly/dut/u_execute/u_datapath/u_regs/regs
add wave sim:/tb_assembly/dut/reg_write sim:/tb_assembly/dut/flag_write sim:/tb_assembly/dut/valid
add wave -radix hex sim:/tb_assembly/dut/io_in sim:/tb_assembly/dut/io_out
add wave sim:/tb_assembly/dut/halted sim:/tb_assembly/dut/halt_request
run -all
wave zoom full
