DSD Lab 3 - Quartus Prime Lite project (DE2-115, Cyclone IV E EP4CE115F29C7)
Student: Tran Trong Nhan - ITITIU21268
============================================================================

Folder
  lab3.qpf / lab3.qsf   Quartus project (device, files, all DE2-115 pins, 3.3-V LVTTL)
  lab3.sdc              CLOCK_50 = 50 MHz timing constraint
  rtl/                  design files (added to the project)
  sim/                  testbenches (NOT in the Quartus project)
  doc/Lab3_Answers.md   pre-lab + report answers

1. Open
   Unzip to a path WITHOUT spaces or Vietnamese characters, e.g. D:\DSD\lab3
   Quartus: File > Open Project > lab3.qpf

2. Choose the experiment (top-level entity)
   Assignments > Settings > General > Top-level entity, type one of:
     lab3_ex1  synchronizer + edge detector
     lab3_ex2  1011 detector Moore / Mealy
     lab3_ex3  traffic-light controller
     lab3_ex4  ROM message scroller
     lab3_ex5  RAM recorder / player
   (or Project Navigator > Hierarchy/Files > right-click > Set as Top-Level Entity)
   Default top = lab3_ex1.

3. Compile:  Processing > Start Compilation (Ctrl+L)
   Reports to screenshot for the lab report:
     Flow Summary, Timing Analyzer > Slow 1200mV 85C Model > Fmax Summary,
     Tools > Netlist Viewers > State Machine Viewer (Ex2, Ex3, Ex5),
     Fitter > Resource Section > RAM Summary (Ex4, Ex5)

4. Program:  Tools > Programmer > Hardware Setup = USB-Blaster,
   Mode JTAG, add output_files/lab3.sof, Start.
   (DE2-115: RUN/PROG switch on RUN, board powered on.)

5. VHDL Moore machine (Ex2 part 6)
   In lab3.qsf uncomment:
     set_global_assignment -name VERILOG_MACRO "USE_VHDL_MOORE=1"
   set top = lab3_ex2, recompile, program, repeat the test table.

Pin assignments are already inside lab3.qsf. If your teacher's
DE2_115_pin_assignments.csv uses the same names (CLOCK_50, KEY, SW, LEDR,
LEDG, HEX0..HEX7) you do not need to import it again.

Simulation (optional, outside Quartus)
   cd sim
   iverilog -g2012 -o sim tb_lab3.v ../rtl/lab3_common.v ../rtl/key_pulse.v ../rtl/lab3_ex1.v ../rtl/lab3_ex2.v ../rtl/lab3_ex3.v ../rtl/lab3_ex4.v ../rtl/lab3_ex5.v
   vvp sim        -> 31 checks, ALL PASS
   ghdl -a ../rtl/seq1011_moore_vhd.vhd tb_seq1011_vhd.vhd && ghdl -e tb_seq1011_vhd && ghdl -r tb_seq1011_vhd --stop-time=1us
