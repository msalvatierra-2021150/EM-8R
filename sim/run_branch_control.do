# EM-8R branch control + existing Program Counter -- Questa GUI
# Run from project root: do sim/run_branch_control.do
set sources {
    rtl/em8r_isa_pkg.sv
    rtl/program_counter.sv
    rtl/branch_control.sv
    tb/tb_branch_control.sv
}
foreach f $sources {
    if {![file exists $f]} {error "Missing $f. Current directory: [pwd]"}
}
if {![file isdirectory work]} {vlib work}
vmap work work
vlog -sv {*}$sources
vsim -voptargs=+acc work.tb_branch_control
view wave
add wave sim:/tb_branch_control/clk
add wave sim:/tb_branch_control/reset
add wave sim:/tb_branch_control/execute_enable
add wave sim:/tb_branch_control/valid
add wave -radix unsigned sim:/tb_branch_control/branch_type
add wave sim:/tb_branch_control/z_flag
add wave sim:/tb_branch_control/c_flag
add wave sim:/tb_branch_control/n_flag
add wave -radix hex sim:/tb_branch_control/branch_addr
add wave sim:/tb_branch_control/pc_enable
add wave sim:/tb_branch_control/pc_load
add wave -radix hex sim:/tb_branch_control/pc_jump_addr
add wave -radix hex sim:/tb_branch_control/pc
run -all
wave zoom full
# Leave GUI open for inspection.
