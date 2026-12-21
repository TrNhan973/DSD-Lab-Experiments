#!/bin/sh
# run_all.sh - run every Lab 4 testbench (call from the lab4 folder: sh sim/run_all.sh)
cd "$(dirname "$0")/.." || exit 1
mkdir -p sim/out; cp prog/lab4_prog.dat tb/alu.tv sim/out/ 2>/dev/null
R=rtl; B=board
run() { name=$1; shift; iverilog -g2005 -Wall -o sim/out/$name.vvp "$@" > sim/out/$name.log 2>&1 &&
        (cd sim/out && vvp -n $name.vvp >> $name.log 2>&1); grep -E "PASS|FAIL" sim/out/$name.log || echo "$name: did not compile (see sim/out/$name.log)"; }
echo "== Exp 1 PC register";        run flopenr  $R/flopr.v $R/flopenr.v tb/tb_flopenr.v
echo "== Exp 2 adder";              run adder    $R/adder.v tb/tb_adder.v
echo "== Exp 3 PC = PC + 4";        run pc_inc   $R/flopenr.v $R/adder.v $R/pc_inc.v tb/tb_pc_inc.v
echo "== Exp 4 instruction memory"; run imem     $R/imem.v tb/tb_imem.v
echo "== Exp 5 instruction fetch";  run fetch    $R/flopenr.v $R/adder.v $R/pc_inc.v $R/imem.v $R/fetch.v tb/tb_fetch.v
echo "== Exp 6 mux, sign extension, shift"
                                    run mux2     $R/mux2.v tb/tb_mux2.v
                                    run signext  $R/signext.v $R/sl2.v tb/tb_signext.v
echo "== Exp 7 register file";      run regfile  $R/regfile.v tb/tb_regfile.v
echo "== Exp 8 ALU";                run alu      $R/alu.v tb/tb_alu.v
echo "== Exp 9 data memory";        run dmem     $R/dmem.v tb/tb_dmem.v
echo "== Exp 10 register file + ALU"; run rtype_dp $R/regfile.v $R/alu.v $R/mux2.v $R/rtype_dp.v tb/tb_rtype_dp.v
ALL="$R/flopenr.v $R/adder.v $R/pc_inc.v $R/imem.v $R/fetch.v $R/mux2.v $R/signext.v $R/sl2.v $R/regfile.v $R/alu.v $R/dmem.v $R/rtype_dp.v $B/lab4_board.v"
echo "== board top levels (simulated buttons and switches)"
                                    run boards   $ALL $B/lab4_e1_top.v $B/lab4_e3_top.v $B/lab4_e5_top.v $B/lab4_e7_top.v $B/lab4_e9_top.v $B/lab4_e10_top.v tb/tb_boards.v
echo "== board tables E2, E4, E6, E8 (extra check)"
                                    run tables   $ALL $B/lab4_e2_top.v $B/lab4_e4_top.v $B/lab4_e6_top.v $B/lab4_e8_top.v tb/tb_tables.v
