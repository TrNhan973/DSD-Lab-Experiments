DSD Lab 4 - Basic building blocks of the single-cycle microprocessor - student files
1. Read the manual DSD_Lab4_Building_Blocks.docx.
2. Complete every '// TODO' in rtl/ (Experiments 1-10) and board/lab4_e3_top.v ... lab4_e10_top.v.
   lab4_e1_top.v and lab4_e2_top.v are complete examples.
3. Run:  sh sim/run_all.sh   (Icarus Verilog). Every line must end with PASS. Logs and waveforms: sim/out/.
Quartus: ONE project, device EP4CE115F29C7; add rtl/ (not flopr.v) and board/; add board/lab4.sdc;
copy prog/lab4_prog.dat into the project folder; import DE2_115_pin_assignments.csv;
for each experiment: Set as Top-Level Entity -> lab4_eN_top.v, compile, program.
