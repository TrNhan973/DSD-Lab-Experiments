DSD LAB 5 - SINGLE-CYCLE MIPS PROCESSOR - QUARTUS PROJECT (DE2-115)
===================================================================

Open quartus/lab8.qpf. It holds two revisions:
  lab8       Experiment 5: base processor    SW12 = 0 memfile, 1 fib
  lab8_exp6  Experiment 6: with bne and ori  SW12 = 0 memfile, 1 test_ext

Change revision: Project > Revisions, double-click the revision.
Compile:         Processing > Start Compilation.
Program:         Tools > Programmer, USB-Blaster, JTAG:
                 quartus/output_files/lab8/lab8.sof
                 quartus/output_files/lab8_exp6/lab8_exp6.sof

Device, pins, I/O standards and the 50 MHz constraint are already set.
Keep the folder structure: the project reads ../rtl, ../exp6, ../board, and the
.dat programs must stay in quartus/.

Simulation (Experiments 1 - 6), in ModelSim / Questa Transcript:
  cd <this folder>/sim
  do run_questa.do
or with Icarus Verilog, from this folder:  sh sim/run_all.sh

Added to the lab files: board/lab8_top_exp6.v, tb/tb_lab8_top_exp6.v,
sim/run_questa.do, quartus/, and one extra test in sim/run_all.sh.
