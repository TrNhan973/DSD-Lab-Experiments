# run_questa.do - all testbenches of Experiments 1 - 6 with ModelSim / Questa
#   in the Transcript window:  cd <project folder>/sim   then   do run_questa.do
onerror {resume}
foreach f [glob ../prog/*.dat ../prog/*_trace.tv ../tb/alu.tv] { file copy -force $f . }
proc build {lib files} {
  if {![file exists $lib]} { vlib $lib }
  foreach f $files { vlog -quiet -work $lib $f }
}
proc t {lib tb args} {
  eval vsim -quiet -onfinish stop $args $lib.$tb
  run -all
  quit -sim
}
set common {}
foreach m {mux2 adder sl2 flopenr regfile alu imem dmem} { lappend common ../rtl/$m.v }
set base $common
foreach m {signext flopr fetch aludec maindec controller datapath mips top} { lappend base ../rtl/$m.v }
lappend base ../board/lab8_board.v ../board/lab8_top.v
foreach m {tb_mux2 tb_adder tb_signext tb_flopenr tb_regfile tb_alu tb_aludec tb_maindec tb_mem tb_controller tb_fetch tb_top tb_top_manual tb_lab8_top} { lappend base ../tb/$m.v }
set ext $common
foreach m {immext aludec maindec controller datapath mips} { lappend ext ../exp6/$m.v }
lappend ext ../rtl/top.v ../board/lab8_board.v ../board/lab8_top.v ../board/lab8_top_exp6.v
lappend ext ../tb/tb_controller_x.v ../tb/tb_top.v ../tb/tb_lab8_top_exp6.v
build base $base
build ext  $ext
foreach tb {tb_mux2 tb_adder tb_signext tb_flopenr tb_regfile tb_alu tb_aludec tb_maindec tb_mem tb_controller tb_fetch} { t base $tb }
foreach p {prog_b_alu prog_c_mem prog_d_branch memfile fib} { t base tb_top "-GPROG=\"$p\"" }
t base tb_top_manual
t base tb_lab8_top
t ext tb_controller_x
foreach p {test_ext lab6_prog1 lab6_prog2 memfile} { t ext tb_top "-GPROG=\"$p\"" }
t ext tb_lab8_top_exp6
