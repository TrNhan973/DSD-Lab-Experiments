# Lab01: Basic Combinational Logic Circuits

Implementation of basic combinational logic circuits on the DE2-115 FPGA kit using Verilog.

| Item | Details |
|---|---|
| Board | Terasic DE2-115 (Cyclone IV E EP4CE115F29C7) |
| Tools | Quartus Prime Lite |
| Report | [report/DSD_Lab1_Report_ITITIU21268.pdf](report/DSD_Lab1_Report_ITITIU21268.pdf) |

## 1. Objectives

- Describe basic combinational circuits in Verilog using three modelling styles: dataflow, behavioral and gate-level (structural).
- Write a top-level module for each model and implement it on the DE2-115 board with switches as inputs and LEDs as outputs.
- Analyze the FPGA implementation results of each model.

## 2. Design Specifications

| Exercise | Circuit | Models | Board inputs | Board outputs |
|---|---|---|---|---|
| Ex1 | All logic gates (AND, OR, NOT, NAND, NOR, XOR, XNOR) | dataflow, behavior, gate-level | a = SW1, b = SW2 | LEDG5..0 = AND, OR, NOT a, NAND, NOR, XOR; LEDG6 = XNOR |
| Ex2 | Half adder | dataflow, behavior, gate-level | a = SW0, b = SW1 | Sum = LEDG0, Carry = LEDG1 |
| Ex3 | Full adder | dataflow, behavior (case, if-else), gate-level | A = SW0, B = SW1, Cin = SW2 | Sum = LEDG0, Cout = LEDG1 |
| Ex4 | 4-bit ripple-carry adder | dataflow, structural (4 full adders) | A = SW3..0, B = SW7..4, Cin = SW8 | Sum = LEDG3..0, Cout = LEDG4 |
| Ex5 | 2:1 multiplexer | dataflow, behavior, gate-level | i0 = SW0, i1 = SW1, sel = SW2 | y = LEDG0 |
| Ex6 | 4:1 multiplexer | gate-level, dataflow, behavior (if-else, case) | in = SW3..0, s0 = SW4, s1 = SW5 | y = LEDG0 |
| Ex7 | 16:1 multiplexer built from five 4:1 multiplexers | structural | data = SW15..0, s3..s0 = KEY3..0 | y = LEDG0, LEDG7..4 = s |

In every top-level module `LEDR = SW` mirrors the switches.

## 3. Design Methodology

Each circuit is first described by its truth table and gate-level schematic, then written in the three Verilog styles:

- **Dataflow**: continuous `assign` statements with logic operators.
- **Behavioral**: `always` blocks with `if-else` or `case`.
- **Gate-level**: Verilog primitives (`and`, `or`, `xor`, `not`, ...) wired together.

Larger circuits are built hierarchically: the ripple-carry adder chains four full adders, and the 16:1 multiplexer uses four 4:1 multiplexers for the data and a fifth one to select the output. One Quartus project is used for the whole lab, and the top-level entity is switched for each experiment (`lab1_ex1` ... `lab1_ex7`).

| Design | Figure |
|---|---|
| Logic gates | ![](evidence/design_logic_gates_truth_tables.jpg) |
| Full adder | ![](evidence/design_ex3_full_adder_schematic.jpg) |
| 4-bit ripple-carry adder | ![](evidence/design_ex4_ripple_carry_block.jpg) |
| 16:1 mux from 4:1 muxes | ![](evidence/design_ex7_mux161_from_mux41.jpg) |

## 4. Source Code Description

| Folder / file | Description |
|---|---|
| [`src/ex1_all_gates/`](src/ex1_all_gates/) | `ex1_allgate.v` (`allgate_DF`, `allgate_BH`, `allgate_GL`) and top levels `lab1_ex1_DF/BH/GL.v` |
| [`src/ex2_half_adder/`](src/ex2_half_adder/) | `ex2_half_adder.v` (dataflow, behavior, structural) and top levels `lab1_ex2_*.v` |
| [`src/ex3_full_adder/`](src/ex3_full_adder/) | `ex3_full_adder.v` (`full_adder_DF`, `full_adder_BH`, `full_adder_BH1` (case), `full_adder` (if-else), `full_adder_STRU`) and top levels `lab1_ex3_DF/BH/CASE/IF/GL.v` |
| [`src/ex4_ripple_carry_adder/`](src/ex4_ripple_carry_adder/) | `ex4_rca.v` (`four_bit_adder_STRU`, `Four_bit_Adder_DF`) and top levels `lab1_ex4_*.v` |
| [`src/ex5_mux2to1/`](src/ex5_mux2to1/) | `ex5_mux21.v` (`mux21_data_flow`, `mux21_Behavioural`, `mux21_structural`) and top levels |
| [`src/ex6_mux4to1/`](src/ex6_mux4to1/) | `ex6_mux41.v` (`mux41_strutural`, `mux41_df`, `mux41beh_v1`, `mux41beh_v2`) and top levels |
| [`src/ex7_mux16to1/`](src/ex7_mux16to1/) | `ex7_mux16.v` (`mux16_structural`, five 4:1 muxes) and top level `lab1_ex7.v` |
| `src/DSD_Lab1.qpf`, `src/DSD_Lab1.qsf` | Quartus project (one project, top-level entity changed per experiment) |
| [`testbench/`](testbench/) | `tb_ex1.v` ... `tb_ex7.v`, one testbench per experiment |

To rebuild: open `src/DSD_Lab1.qpf` in Quartus, set the wanted `lab1_exN_*` module as top-level entity and compile.

## 5. Simulation Procedure

Each experiment has a testbench in [`testbench/`](testbench/) (`tb_ex1.v` ... `tb_ex7.v`). Each testbench applies every input combination of the truth table, and the outputs are compared with the expected truth table values in ModelSim / Icarus Verilog (Homework 3).

## 6. Simulation Results

The simulation results are reported in Homework 3. This repository contains the hardware results of the lab session (Section 7).

## 7. Hardware Implementation Results

Quartus compilation reports (Flow Summary, Fitter, Analysis & Synthesis and TimeQuest summaries): [`evidence/quartus_reports/`](evidence/quartus_reports/).

All models were compiled in Quartus with the DE2-115 pin assignment file and tested on the board.

| Exercise | Test | Result | Photo |
|---|---|---|---|
| Ex1 dataflow | a = 0, b = 0 | NOT, NAND, NOR, XNOR = 1 | ![](evidence/ex1_allgate_dataflow_board.jpg) |
| Ex1 behavior | a = 1, b = 0 | OR, NAND, XOR = 1 | ![](evidence/ex1_allgate_behavior_board.jpg) |
| Ex1 gate-level | a = 1, b = 1 | AND, OR, XNOR = 1 | ![](evidence/ex1_allgate_gatelevel_board.jpg) |
| Ex2 dataflow | a = 1, b = 0 | Sum = 1, Carry = 0 | ![](evidence/ex2_half_adder_dataflow_board.jpg) |
| Ex2 behavior | a = 0, b = 1 | Sum = 1, Carry = 0 | ![](evidence/ex2_half_adder_behavior_board.jpg) |
| Ex3 dataflow | A = 0, B = 1, Cin = 1 | Sum = 0, Cout = 1 | ![](evidence/ex3_full_adder_dataflow_board.jpg) |
| Ex3 gate-level | A = 0, B = 0, Cin = 1 | Sum = 1, Cout = 0 | ![](evidence/ex3_full_adder_gatelevel_board.jpg) |
| Ex3 case | A = 0, B = 1, Cin = 0 | Sum = 1, Cout = 0 | ![](evidence/ex3_full_adder_case_board.jpg) |
| Ex4 dataflow | 5 + 3, Cin = 0 | Sum = 1000 (8), Cout = 0 | ![](evidence/ex4_ripple_carry_dataflow_board.jpg) |
| Ex4 gate-level | 9 + 7, Cin = 1 | Sum = 0001, Cout = 1 (17) | ![](evidence/ex4_ripple_carry_gatelevel_board.jpg) |
| Ex5 dataflow | i0 = 1, i1 = 1, sel = 1 | y = i1 = 1 | ![](evidence/ex5_mux21_dataflow_board.jpg) |
| Ex5 gate-level | i0 = 1, i1 = 0, sel = 1 | y = i1 = 0 | ![](evidence/ex5_mux21_gatelevel_board.jpg) |
| Ex6 gate-level | s1s0 = 10 | y = in[2] = 1 | ![](evidence/ex6_mux41_gatelevel_board.jpg) |
| Ex6 behavior v1 | s1s0 = 11 | y = in[3] = 1 | ![](evidence/ex6_mux41_behavior_v1_board.jpg) |
| Ex7 | KEY2 + KEY1 held, s = 0110 | y = SW6 = 0 | ![](evidence/ex7_mux161_board.jpg) |

## 8. Problems Encountered and Solutions

| Problem | Solution |
|---|---|
| Creating a new Quartus project for every model takes a long time. | One project (`DSD_Lab1_code`) is used and the top-level entity is changed for each experiment. |
| The 16:1 multiplexer needs 4 select inputs but only 18 switches exist and SW15..0 are used for data. | The push-buttons KEY3..0 are used as the select inputs and LEDG7..4 show the select value. |
| The KEY buttons are active low. | The select value is taken while the keys are held pressed, and it is displayed on LEDG7..4 to check it. |

## 9. Conclusion

All seven circuits were described in dataflow, behavioral and gate-level Verilog and implemented on the DE2-115. In every test the LED outputs matched the truth table, for each modelling style. The three styles give the same hardware behaviour: the style changes how the circuit is written, not what it does. The hierarchical designs (ripple-carry adder and 16:1 multiplexer) showed how tested small modules are reused to build larger circuits.

## 10. Laboratory Report

[DSD_Lab1_Report_ITITIU21268.pdf](report/DSD_Lab1_Report_ITITIU21268.pdf)
