# Lab04: Building Blocks of CPU Design

The basic building blocks of the single-cycle MIPS microprocessor, each designed in Verilog, verified with a self-checking testbench and tested on the DE2-115 FPGA kit.

| Item | Details |
|---|---|
| Board | Terasic DE2-115 (Cyclone IV E EP4CE115F29C7) |
| Tools | Quartus Prime Lite, Icarus Verilog + GTKWave |
| Report | [report/DSD_Lab4_Report_ITITIU21268.pdf](report/DSD_Lab4_Report_ITITIU21268.pdf) |

## 1. Objectives

- Explain the function and port widths of every block of the single-cycle datapath.
- Write combinational blocks with `assign` / `always @(*)` and sequential blocks with `always @(posedge clk)`.
- Describe memories in Verilog: a ROM initialized with `$readmemh`, a RAM with synchronous write and asynchronous read, a register file with two read ports.
- Explain byte addressing, PC + 4 and why the memories use address bits [7:2].
- Write self-checking testbenches with a reference model, and read waveforms.
- Use a clock enable (one step per key press) on the board instead of a slow or gated clock.

## 2. Design Specifications

| Exp. | Module | Function | Board test (DE2-115) |
|---|---|---|---|
| E1 | `flopr`, `flopenr` | 32-bit PC register with async reset (and clock enable) | KEY0 loads SW, KEY1 resets, HEX7..0 = q |
| E2 | `adder` | 32-bit adder (PC + 4, branch target) | two 8-bit signed operands from SW, sum on HEX |
| E3 | `pc_inc` | PC = PC + 4 | step with KEY0 or run at 1 step/s |
| E4 | `imem` | 64 × 32 instruction ROM from `lab4_prog.dat` | SW5..0 = word number, HEX = instruction |
| E5 | `fetch` | PC → instruction memory | step through the program |
| E6 | `mux2`, `signext`, `sl2` | multiplexer, sign extension, shift left 2 | SW15..0 immediate, SW17 select |
| E7 | `regfile` | 32 × 32 register file, 2 read + 1 write port ($0 = 0) | write R[A] with KEY0, read R[A], R[B] |
| E8 | `alu` | 32-bit ALU: AND, OR, add, sub, slt (with overflow correction), Zero flag | ALUControl = SW17..15, 7-bit signed operands |
| E9 | `dmem` | 64 × 32 data memory, sync write, async read | write with SW17 + KEY0, read on HEX |
| E10 | `rtype_dp` | register file + ALU executing R-type instructions | switches = instruction fields, KEY0 executes |

![The ten experiments](evidence/design_ten_experiments.jpg)

## 3. Design Methodology

Every block is a small, separately tested module. Three experiments connect tested blocks into larger pieces of the datapath: PC + 4 (E3), instruction fetch (E5) and register file + ALU (E10). All modules use named port connections, `<=` in clocked blocks, no latches and one clock. Each experiment has its own board top level `lab4_eN_top` with the same ports, so one Quartus project is used and only the top-level entity changes.

![Single-cycle MIPS processor, blocks built in Lab 4](evidence/design_datapath_blocks_overview.jpg)

Board I/O diagrams: [E1](evidence/design_e1_board_io.jpg), [E2](evidence/design_e2_board_io.jpg), [E3](evidence/design_e3_board_io.jpg), [E4](evidence/design_e4_board_io.jpg), [E5](evidence/design_e5_board_io.jpg), [E6](evidence/design_e6_board_io.jpg), [E7](evidence/design_e7_board_io.jpg), [E8](evidence/design_e8_board_io.jpg), [E9](evidence/design_e9_board_io.jpg), [E10](evidence/design_e10_board_io.jpg).

## 4. Source Code Description

| Folder / file | Description |
|---|---|
| [`src/rtl/`](src/rtl/) | `flopr`, `flopenr`, `adder`, `pc_inc`, `imem`, `fetch`, `mux2`, `signext`, `sl2`, `regfile`, `alu`, `dmem`, `rtype_dp` |
| [`src/board/`](src/board/) | `lab4_board.v` (`hex7seg`, `tick_gen`, `key_pulse`), `lab4_e1_top.v` ... `lab4_e10_top.v`, `lab4.sdc` |
| [`src/prog/`](src/prog/) | `lab4_prog.asm`, `lab4_prog.dat`, listing, golden-model trace, `mipsasm.py` |
| [`src/quartus/`](src/quartus/) | Quartus project `lab4.qpf` / `lab4.qsf` (reads `../rtl`, `../board`) and `lab4_prog.dat` |
| [`testbench/`](testbench/) | One self-checking testbench per module, `tb_boards.v`, `tb_tables.v`, `alu.tv`, `run_all.sh` |

To rebuild: open `src/quartus/lab4.qpf`, set `lab4_eN_top` as top-level entity and compile. `run_all.sh` expects the original project layout (`rtl/`, `tb/`, `prog/` side by side): copy `src/rtl`, `src/board`, `src/prog` and `testbench/` (as `tb/`) into one folder before running it.

## 5. Simulation Procedure

Each testbench is run with Icarus Verilog (`iverilog -g2005 -Wall`), and all of them together with `sh sim/run_all.sh`. The testbenches use three techniques: exhaustive testing (mux2, 512 cases), a reference model inside the testbench (adder with 1004 random sums, pc_inc, regfile, dmem), and a test-vector file (`alu.tv` for the ALU). Waveforms are viewed in GTKWave.

## 6. Simulation Results

All 13 testbenches print **0 errors → PASS**. Full log: [simulation/sim_log.txt](simulation/sim_log.txt).

| Exp. | Testbench | Result | Waveform |
|---|---|---|---|
| E1 | `tb_flopenr` | PASS | ![](simulation/e1_flopenr_waveform.jpg) |
| E2 | `tb_adder` | 1004 tests, PASS | ![](simulation/e2_adder_waveform.jpg) |
| E3 | `tb_pc_inc` | final pc = 00000060, PASS | ![](simulation/e3_pc_inc_waveform.jpg) |
| E4 | `tb_imem` | PASS | ![](simulation/e4_imem_waveform.jpg) |
| E5 | `tb_fetch` | PASS | ![](simulation/e5_fetch_waveform.jpg) |
| E6 | `tb_mux2`, `tb_signext` | 512 tests, PASS | ![](simulation/e6_signext_waveform.jpg) |
| E7 | `tb_regfile` | PASS | ![](simulation/e7_regfile_write_waveform.jpg) ![](simulation/e7_regfile_read_waveform.jpg) |
| E8 | `tb_alu` | 16 vectors, PASS | ![](simulation/e8_alu_waveform_a.jpg) ![](simulation/e8_alu_waveform_b.jpg) |
| E9 | `tb_dmem` | PASS | ![](simulation/e9_dmem_waveform.jpg) |
| E10 | `tb_rtype_dp` | PASS | ![](simulation/e10_rtype_dp_waveform.jpg) |

## 7. Hardware Implementation Results

Quartus compilation reports (Flow Summary, Fitter, Analysis & Synthesis and TimeQuest summaries): [`evidence/quartus_reports/`](evidence/quartus_reports/).

Every row of the ten board test tables was observed on the board as expected.

| Exp. | Example result | Photo |
|---|---|---|
| E1 | load 0x00400, then 0x3FFFF; holding KEY0 loads only once | ![](evidence/e1_pc_register_board.jpg) |
| E2 | 5 + 7 = 000C; −128 + −1 = FFFFFF7F (−129) | ![](evidence/e2_adder_board.jpg) |
| E3 | PC 0000 → 0004 → ... +4 per step, about 0x38 after 10 s in run mode | ![](evidence/e3_pc_inc_board.jpg) |
| E4 | word 0x28 = 32320048 (andi $s2, $s1, 0x48) | ![](evidence/e4_imem_board.jpg) |
| E5 | step through the program; after 0xFC the PC wraps to the first instruction | ![](evidence/e5_fetch_board.jpg) |
| E6 | 0x8000 → FFFF8000, << 2 = FFFE0000 | ![](evidence/e6_signext_sl2_mux_board.jpg) |
| E7 | writes R1..R5 and R31; a write to R0 is ignored | ![](evidence/e7_regfile_board.jpg) |
| E8 | slt(−5, 3) = 1, slt(3, −5) = 0; −64 − 63 = FFFFFF81 | ![](evidence/e8_alu_board.jpg) |
| E9 | sw 55 to address 4, 0xAB to the last word; no write while SW17 = 0 | ![](evidence/e9_dmem_board_1.jpg) ![](evidence/e9_dmem_board_2.jpg) |
| E10 | and / or / add / sub / slt of lab4_prog executed by hand; add to $zero stays 0 | ![](evidence/e10_rtype_dp_board.jpg) |

**Quartus resource usage (board top levels)**

| | E7 register file | E9 data memory |
|---|---|---|
| Total registers | about 251 (31 × 8 + 3) | about 515 (64 × 8 + 3) |
| M9K memory bits | 0 | 0 |

Both memories have combinational read ports, so Quartus builds them from flip-flops and LUT multiplexers instead of M9K blocks (M9K blocks only have a synchronous read).

## 8. Problems Encountered and Solutions

| Problem | Solution |
|---|---|
| The simple `slt` (sign of a − b only) passes every small-number test and every board test with 7-bit operands, but fails ALU vectors #14 and #15 (0x80000000 vs 0x7FFFFFFF). | Correct the result with the overflow bit: `less = sum[31] ^ ovf`. The corner-case vector file found the bug that the board test never could. |
| Connecting the enable directly to `~KEY[0]` keeps it high for millions of clocks per press (PC + 4 would advance millions of steps). | Use `key_pulse` to make exactly one enable pulse per press; never gate the clock. |
| If `lab4_prog.dat` is not in the Quartus project folder, the instruction memory reads 00000000 everywhere. | Copy the `.dat` file into the project folder and check the `$readmemh` warning. |
| The old reference code loaded the ROM with `always @(posedge reset)` and read the register file with an `always` block that compared outputs. | Use `initial $readmemh(...)` for the ROM and `assign` reads with a check for register 0. |

## 9. Conclusion

All building blocks of the single-cycle MIPS datapath were written, verified with 13 self-checking testbenches (all PASS) and tested on the DE2-115. The most difficult block was the ALU `slt`, which needs the overflow correction. With every block tested alone, the processor of Lab 5 only needs to connect them.

## 10. Laboratory Report

[DSD_Lab4_Report_ITITIU21268.pdf](report/DSD_Lab4_Report_ITITIU21268.pdf)
