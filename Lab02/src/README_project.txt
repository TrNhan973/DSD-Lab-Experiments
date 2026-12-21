DSD Lab 2 - Quartus Prime Lite project  (Tran Trong Nhan - ITITIU21268)
=========================================================================
Board: DE2-115, device EP4CE115F29C7.  One project for the whole lab
(section II.0 of the manual). Pins (CLOCK_50, KEY, SW, LEDR, LEDG,
HEX0-HEX7) and lab2.sdc (50 MHz clock) are already in lab2.qsf.

1. Unzip, then File -> Open Project -> lab2.qpf
2. Pick the experiment: Project Navigator, "Files" tab -> open the file ->
   right-click the module name in the Hierarchy tab, or simply
   Assignments -> Settings -> General -> Top-level entity, and choose
       lab2_ex1   hex 7-seg decoder + student ID        (Exp 1)
       lab2_ex2   ALU with flags                        (Exp 2)
       lab2_ex3   latch / flip-flops, KEY0 = clock      (Exp 3)
       lab2_ex4   MM:SS stopwatch                       (Exp 4)
       lab2_ex5   Knight Rider + LFSR                   (Exp 5)
       lab2_ex6   stopwatch with VHDL counters          (Exp 6)
       lab2_bonus_pwm  PWM LED dimmer                   (additional ex.)
       lab2_die   electronic die, KEY2 = roll           (Exp 5, question 3)
3. Processing -> Start Compilation (Ctrl+L)
4. Tools -> Programmer -> Hardware Setup: USB-Blaster -> Add File:
   output_files/lab2.sof -> Start   (board switch on RUN, USB on "BLASTER")

Notes
- Expected warnings that are NOT errors: unused KEY/SW inputs, constant
  outputs ("stuck at VCC/GND"), and in Exp 3 the latch warning (10240) and
  "KEY[0] used as clock / not constrained" - both are part of the experiment.
- After each compile, write down Flow Summary (logic elements, registers) and
  TimeQuest Fmax (Slow 1200mV 85C model) for the report, BEFORE switching the
  top level: the next compile overwrites the reports.
- sim/ : testbenches (Icarus/GHDL, not part of the Quartus project)
     iverilog -g2012 -s tb_lab2 -o sim ../lab2_ex1.v ../lab2_ex2.v ../lab2_ex3.v ../lab2_ex4.v ../lab2_ex5.v tb_lab2.v && vvp sim
- extras/ : code used only in the report answers (not added to the project).
- If you prefer, Assignments -> Import Assignments -> DE2_115_pin_assignments.csv
  (from Lab 1) gives the same pin locations.
