================================================================================
DSD Lab 4 - Quartus Prime Lite Setup Guide
================================================================================

STEP 1: Open the project
   - Open Quartus Prime Lite Edition
   - File -> Open Project -> navigate to lab4/quartus/lab4.qpf

STEP 2: Select the experiment to compile
   The project includes 10 top-level modules (lab4_e1_top through lab4_e10_top).
   The default is lab4_e1_top.

   To switch to a different experiment (e.g., Experiment 5):
   - Assignments -> Settings -> General
   - Change "Top-level entity" to: lab4_e5_top
   - Click OK

   Or use Tcl console:
     set_global_assignment -name TOP_LEVEL_ENTITY lab4_e5_top

STEP 3: Compile
   - Processing -> Start Compilation (Ctrl+L)
   - Wait for compilation to complete (should take 1-3 minutes per experiment)

STEP 4: Program the FPGA
   - Connect the DE2-115 board via USB-Blaster
   - Tools -> Programmer
   - Click "Hardware Setup" and select USB-Blaster
   - The .sof file will be in quartus/output_files/lab4.sof
   - Click "Start" to program

NOTES:
   - lab4_prog.dat must be in the quartus/ folder (already included)
     This file is loaded by imem via $readmemh at synthesis time.
   - The .sdc file sets a 50 MHz clock constraint for CLOCK_50.
   - All pin assignments for CLOCK_50, KEY[3:0], SW[17:0], LEDR[17:0],
     LEDG[8:0], and HEX0-HEX7 are pre-configured in lab4.qsf.

EXPERIMENT TOP-LEVEL MODULES:
   E1:  lab4_e1_top   - flopenr (PC register with enable)
   E2:  lab4_e2_top   - adder (32-bit)
   E3:  lab4_e3_top   - PC = PC + 4
   E4:  lab4_e4_top   - imem (instruction memory)
   E5:  lab4_e5_top   - fetch (PC + imem)
   E6:  lab4_e6_top   - mux2, signext, sl2
   E7:  lab4_e7_top   - regfile (register file)
   E8:  lab4_e8_top   - ALU
   E9:  lab4_e9_top   - dmem (data memory)
   E10: lab4_e10_top  - rtype_dp (regfile + ALU + dmem)
================================================================================
