# Lab05: Single-Cycle Microprocessor Design

A single-cycle MIPS microprocessor in Verilog: building blocks, controller, datapath built step by step, self-checking testbenches with a golden model, the processor running on the DE2-115, and an extended instruction set (bne, ori).

| Item | Details |
|---|---|
| Board | Terasic DE2-115 (Cyclone IV E EP4CE115F29C7) |
| Tools | Quartus Prime Lite, Icarus Verilog + GTKWave, Python 3 (`mipsasm.py`) |
| Report | [report/DSD_Lab5_Report_ITITIU21268.pdf](report/DSD_Lab5_Report_ITITIU21268.pdf) |

## 1. Objectives

- Explain how each of the ten instructions flows through the single-cycle datapath and which control signals it needs.
- Write the main decoder and the ALU decoder from their truth tables.
- Assemble a hierarchical Verilog design from tested building blocks, with ports connected by name.
- Verify the processor with unit testbenches, a manual cycle-by-cycle check, and a self-checking testbench that compares every cycle with a golden model.
- Run the processor on the DE2-115 with a clock enable (single step and run mode) and observe the PC, registers, memory and control signals.
- Extend the instruction set (bne, ori) and prove with a regression test that the old instructions still work.

## 2. Design Specifications

**Instruction set**

| Type | Instructions | Operation |
|---|---|---|
| R-type | add, sub, and, or, slt | R[rd] = R[rs] op R[rt] |
| I-type | addi | R[rt] = R[rs] + SignImm |
| Memory | lw, sw | address = R[rs] + SignImm |
| Branch | beq | if R[rs] == R[rt]: PC = PC + 4 + SignImm × 4 |
| Jump | j | PC = {PC+4[31:28], addr, 00} |
| Experiment 6 | bne, ori | branch if not equal; OR with zero-extended immediate |

**Experiments**

| Exp. | Content | Test |
|---|---|---|
| 1 | Building blocks and unit testbenches | 9 unit testbenches |
| 2 | Controller (main decoder + ALU decoder) | `tb_controller` |
| 3 | Datapath built in steps A (fetch), B (R-type, addi), C (lw, sw), D (beq, j) | `tb_fetch`, `prog_b_alu`, `prog_c_mem`, `prog_d_branch` |
| 4 | Complete processor | `tb_top_manual`, `tb_top` with `memfile` and `fib` |
| 5 | Processor on the DE2-115 | single step through `memfile`, Fibonacci demo |
| 6 | Extended ISA: bne, ori | `test_ext`, `lab6_prog1/2`, memfile regression |

![The six experiments](evidence/design_six_experiments.jpg)

## 3. Design Methodology

The processor (`mips`) is the controller plus the datapath; `top` adds the instruction and data memories. The datapath was built and tested in four steps, each one proved with a test program that uses only the instructions built so far.

| Design | Figure |
|---|---|
| Module hierarchy | ![](evidence/design_module_hierarchy.jpg) |
| Complete single-cycle datapath | ![](evidence/design_single_cycle_mips_datapath.jpg) |
| Step A: fetch | ![](evidence/design_ex3_step_a_fetch.jpg) |
| Step B: register file, ALU (R-type, addi) | ![](evidence/design_ex3_step_b_rtype_addi.jpg) |
| Step C: data memory (lw, sw) | ![](evidence/design_ex3_step_c_lw_sw.jpg) |
| Step D: branch and jump | ![](evidence/design_ex3_step_d_beq_j.jpg) |
| Board user interface (`lab8_top`) | ![](evidence/design_ex5_board_user_interface.jpg) |

On the board the processor runs on CLOCK_50 with a clock enable `en`: one instruction per KEY0 press (step mode) or 2 / 50 instructions per second (run mode). `en` also gates the register-file and memory writes.

## 4. Source Code Description

| Folder | Files |
|---|---|
| [`src/rtl/`](src/rtl/) | `mux2`, `adder`, `sl2`, `signext`, `flopr`, `flopenr`, `regfile`, `alu`, `aludec`, `maindec`, `controller`, `datapath`, `mips`, `imem`, `dmem`, `top`, `fetch` |
| [`src/exp6/`](src/exp6/) | `maindec`, `aludec`, `controller`, `immext`, `datapath`, `mips` with bne and ori |
| [`src/board/`](src/board/) | `lab8_top.v`, `lab8_top_exp6.v`, `lab8_board.v` (`hex7seg`, `tick_gen`, `key_pulse`), `lab8.sdc` |
| [`src/prog/`](src/prog/) | `*.asm` test programs, `mipsasm.py` (assembler + golden model), generated `.dat`, `.lst`, `_trace.tv`, `_final.txt` |
| [`src/quartus/`](src/quartus/) | Quartus project `lab8.qpf` with revisions `lab8` (Exp. 5) and `lab8_exp6` (Exp. 6), program `.dat` files, pin CSV |
| [`testbench/`](testbench/) | All unit and processor testbenches, `alu.tv`, `run_all.sh` (Icarus), `run_questa.do` (ModelSim / Questa) |

To rebuild: open `src/quartus/lab8.qpf`, choose the revision (Project > Revisions) and compile. The simulation scripts expect the original project layout (`rtl/`, `exp6/`, `board/`, `prog/`, `tb/` side by side): copy the folders of `src/` and `testbench/` (as `tb/`) into one folder before running them.

## 5. Simulation Procedure

1. Unit testbenches for every block (exhaustive, reference model or test-vector file).
2. `tb_controller` checks all ten instructions against the truth table.
3. `tb_top` with each step program of Experiment 3.
4. `mipsasm.py` assembles each program and executes it in Python, writing the expected trace `PROG_trace.tv` (one line per instruction). `tb_top` compares the PC, the instruction, the register write and the memory write with this trace at every falling clock edge.
5. `sh sim/run_all.sh` runs everything; `tb_lab8_top` simulates the board top level with shortened tick dividers.

## 6. Simulation Results

All testbenches pass (full log: [simulation/sim_log.txt](simulation/sim_log.txt)):

| Test | Result |
|---|---|
| 9 unit testbenches | 0 errors, PASS |
| `tb_controller` | 11 rows, PASS |
| `prog_b_alu` / `prog_c_mem` / `prog_d_branch` | 11 / 11 / 46 instructions, PASS |
| `memfile` | 16 instructions, PASS; wrote 7 to address 84 |
| `fib` | 119 instructions, PASS; $s0 = 0x3DB |
| `test_ext`, `lab6_prog1`, `lab6_prog2` (Exp. 6) | 22 / 11 / 9 instructions, PASS |
| memfile regression on the extended processor | PASS |

| Waveform | Figure |
|---|---|
| Step A fetch | ![](simulation/ex3_fetch_waveform.jpg) |
| Complete processor running memfile | ![](simulation/ex4_memfile_waveform.jpg) |
| beq $4, $0, around taken at PC 0x20 | ![](simulation/ex4_beq_taken_waveform.jpg) |
| lw $2, 80($0) at PC 0x38 | ![](simulation/ex4_lw_waveform.jpg) |

## 7. Hardware Implementation Results

Quartus compilation reports (Flow Summary, Fitter, Analysis & Synthesis and TimeQuest summaries): [`evidence/quartus_reports/`](evidence/quartus_reports/).

| Check | Expected | Observed |
|---|---|---|
| memfile single step: LEDs of every instruction (Table 22) | control signals per instruction | all rows match |
| PASS LED, mem word 21 (address 84) | 00000007 | 00000007, LEDG0 on |
| fib: mem word 10 / word 15 | 0x37 / 0x262 | 0x37 / 0x262 |
| fib: $s0 | 0x3DB = 987 | 0x3DB |
| Total logic elements / registers | - | 5,602 (5 %) / 3,187 |
| Memory bits / M9K | - | 0 / 0 |
| Fmax (Slow 1200 mV 85 °C) | > 50 MHz | 50.28 MHz (Exp. 5), 50.89 MHz (Exp. 6) |

| Photo | Description |
|---|---|
| ![](evidence/ex5_memfile_step_mode_board.jpg) | Exp. 5, memfile in step mode: PC = 0x0C (or $4, $7, $2), LEDR11-9 = 001, LEDR8-0 = 000000011 |
| ![](evidence/ex6_test_ext_ori_board.jpg) | Exp. 6, test_ext after reset: instruction 34088001 (ori $t0, $zero, 0x8001), LEDR8-0 = 000000101 |

The register file and data memory use asynchronous reads, so Quartus builds them from flip-flops and LUTs instead of M9K blocks. The critical path is the lw path PC → instruction memory → register file → ALU → data memory → result mux → register file, with only +0.111 ns of slack at 50 MHz.

## 8. Problems Encountered and Solutions

| Problem | Solution |
|---|---|
| In the Experiment 6 board revision, SW12 = 1 still ran `fib` instead of `test_ext`, although the bne/ori processor compiled correctly. | The top-level entity of revision `lab8_exp6` was set to `lab8_top` instead of `lab8_top_exp6`. Found by reading the Flow Summary (Top-level Entity Name); after fixing the setting `test_ext` ran on the board. |
| With the Lecture 9 `slt` (no overflow correction), memfile and fib still pass, but `tb_alu` fails vectors #14 and #15. | Keep the overflow correction `sum[31] ^ ovf`; the unit test with corner cases catches the bug that the system tests miss. |
| A deliberately swapped `wrmux` gives only x values and a timeout in the manual trace. | `tb_top` stops at cycle 0 and names the wrong signal (write register), which points straight to RegDst / wrmux. |
| The base processor runs `bne` with x control signals (unknown opcode). | Add bne and ori to the main decoder, a new Bne signal for PCSrc and the `immext` unit (zero extension for ori), then rerun memfile as a regression test. |

## 9. Conclusion

All six experiments were completed. Every unit test, the controller test, the step-by-step programs, the complete processor (memfile, fib) and the extended processor (test_ext, lab6_prog1/2, memfile regression) pass in simulation, and the processor runs on the DE2-115 at 50 MHz in single-step and run mode. The self-checking testbench with the golden model found errors in seconds that would have taken a long time to find on the board alone.

## 10. Laboratory Report

[DSD_Lab5_Report_ITITIU21268.pdf](report/DSD_Lab5_Report_ITITIU21268.pdf)
