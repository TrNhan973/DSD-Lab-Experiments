# Lab02: Arithmetic, Display and Sequential Building Blocks

7-segment decoder, ALU with flags, latches and flip-flops, clock enables and counters, shift registers and LFSR, and a mixed Verilog/VHDL design on the DE2-115 FPGA kit.

| Item | Details |
|---|---|
| Board | Terasic DE2-115 (Cyclone IV E EP4CE115F29C7) |
| Tools | Quartus Prime Lite, Icarus Verilog, GHDL |
| Report | [report/DSD_Lab2_Report_ITITIU21268.pdf](report/DSD_Lab2_Report_ITITIU21268.pdf) |

## 1. Objectives

- Write synthesizable combinational logic with `always @(*)` and `case` without inferring latches.
- Observe the difference between a latch and a flip-flop, and between asynchronous and synchronous reset, on the board.
- Build slow events (1 Hz, 10 Hz, ...) from the 50 MHz clock with a clock enable instead of a divided clock.
- Write parameterized modules and reuse them in a hierarchy.
- Read the Quartus compilation report: resource usage, warnings and Fmax from TimeQuest.
- Combine Verilog and VHDL files in one Quartus project.

## 2. Design Specifications

| Exercise | Module(s) | Inputs | Outputs | Description |
|---|---|---|---|---|
| Ex1 | `hex7seg`, `lab2_ex1` | SW15..0, SW17 (blank) | HEX3..0 = switches, HEX7..4 = student ID 1268 | Hex-to-7-segment decoder (active low) |
| Ex2 | `alu4`, `lab2_ex2` | A = SW3..0, B = SW7..4, op = SW10..8 | Y on HEX0, flags N V C Z on LEDG3..0 | 4-bit ALU, 8 operations |
| Ex3 | `d_latch`, `dff_async`, `dff_sync`, `reg_en`, `lab2_ex3` | d = SW0, g = SW1, en = SW2, data = SW17..10, KEY0 = clock, KEY1 = reset | LEDR0..2, HEX1..0 | Storage elements and reset styles |
| Ex4 | `tick_gen`, `bcd_counter`, `lab2_ex4` | SW0 run, KEY0 clear, KEY3 reset, SW17 fast | HEX3..0 = MM:SS | Stopwatch with clock enables, one clock |
| Ex5 | `knight_rider`, `lfsr8`, `lab2_ex5` | SW1..0 speed, SW2 LFSR run, SW17..10 seed, KEY1 load | LEDR17..0, HEX1..0 | Bouncing light bar and 8-bit LFSR |
| Ex6 | `bcd_counter_vhd` (VHDL), `lab2_ex6` | as Ex4 | as Ex4 | Stopwatch with VHDL counters in a Verilog top level |
| Bonus | `pwm_gen`, `lab2_bonus_pwm` | SW7..0 duty, SW17 | LEDR, HEX1..0 | PWM LED dimmer (additional exercise 5) |

## 3. Design Methodology

- **RTL coding rules R1 - R8**: default values in combinational blocks (no latch), non-blocking `<=` in clocked blocks, one clock (CLOCK_50) for the whole design, active-low `rst_n`, synchronized asynchronous inputs, named port connections, parameters for sizes.
- **Clock enable instead of clock divider**: `tick_gen` produces a one-clock pulse every N clocks; slow logic changes only when its enable is 1.
- **Cascaded counters**: the carry `co = en && (q == MAX)` is a one-clock pulse that enables the next stage.
- **One Quartus project** for all six experiments; the top-level entity is changed per experiment, with `lab2.sdc` constraining CLOCK_50 to 50 MHz.

| Design | Figure |
|---|---|
| 7-segment codes | ![](evidence/design_ex1_7seg_codes.jpg) |
| ALU block | ![](evidence/design_ex2_alu4_block.jpg) |
| Register with enable (one bit) | ![](evidence/design_ex3_reg_en_one_bit.jpg) |
| Stopwatch architecture | ![](evidence/design_ex4_stopwatch_architecture.jpg) |
| 8-bit LFSR | ![](evidence/design_ex5_lfsr8.jpg) |
| Mixed-language stopwatch | ![](evidence/design_ex6_mixed_language.jpg) |

## 4. Source Code Description

| File | Description |
|---|---|
| `src/lab2_ex1.v` | `hex7seg` decoder and the display top level |
| `src/lab2_ex2.v` | `alu4` (ADD, SUB, AND, OR, XOR, NOT, SHL, SHR with Z, C, V, N) and top level |
| `src/lab2_ex3.v` | `d_latch`, `dff_async`, `dff_sync`, `reg_en #(N)` and top level |
| `src/lab2_ex4.v` | `tick_gen #(N)`, `bcd_counter #(MAX)` and the MM:SS stopwatch |
| `src/lab2_ex5.v` | `knight_rider #(N)`, `lfsr8` and top level |
| `src/lab2_ex6.v`, `src/bcd_counter_vhd.vhd` | Verilog top level using the VHDL BCD counter |
| `src/lab2_bonus_pwm.v`, `src/lab2_die.v` | PWM LED dimmer (bonus) and electronic die (Ex5 question 3) |
| `src/extras/` | `alu_n.v`, `hex7seg_vhd.vhd`, `hours_counter.v`, `reset_sync.v` (answers to report questions) |
| `src/lab2.qpf`, `src/lab2.qsf`, `src/lab2.sdc` | Quartus project and 50 MHz clock constraint |
| [`testbench/`](testbench/) | `tb_lab2.v` (self-checking, all experiments), `tb_bcd_vhd.vhd` (VHDL counter) |

To rebuild: open `src/lab2.qpf`, set `lab2_exN` as top-level entity and compile.

## 5. Simulation Procedure

The code was simulated at home before the lab with the self-checking testbench `tb_lab2.v` (Icarus Verilog), which prints PASS/FAIL for each experiment. The stopwatch is simulated with `lab2_ex4 #(.CLK_HZ(1000))`, so one simulated second is 1000 clock cycles instead of 50 million. The VHDL counter is checked with `tb_bcd_vhd.vhd` in GHDL.

## 6. Simulation Results

All testbenches pass: `tb_lab2.v` reports **RESULT: 0 errors → PASS** (hex decoder 16 patterns, ALU all 2048 input combinations, storage elements, stopwatch, LFSR period 255, Knight Rider), and `tb_bcd_vhd.vhd` reports PASS. Full log: [simulation/sim_log.txt](simulation/sim_log.txt).

| Waveform | Figure |
|---|---|
| D latch vs D flip-flop (pre-lab) | ![](simulation/prelab_latch_vs_flipflop_waveform.jpg) |
| Ex3 latch, async and sync reset flip-flops | ![](simulation/ex3_latch_flipflop_waveform.jpg) |
| Ex4 tick generator driving the counters | ![](simulation/ex4_tick_gen_counters_waveform.jpg) |
| Ex4 carry with and without `en` | ![](simulation/ex4_carry_with_without_en_waveform.jpg) |
| Ex5 LFSR and Knight Rider | ![](simulation/ex5_lfsr_knight_rider_waveform.jpg) |

## 7. Hardware Implementation Results

Quartus compilation reports (Flow Summary, Fitter, Analysis & Synthesis and TimeQuest summaries): [`evidence/quartus_reports/`](evidence/quartus_reports/).

| Exercise | Result on the board | Photo |
|---|---|---|
| Ex1 | SW = 0x1234 → HEX3..0 = 1234, ID 1268 on HEX7..4; SW17 blanks the digits; no latch warning | ![](evidence/ex1_hex7seg_board_P1.jpg) |
| Ex2 | All 12 rows of the test table correct, e.g. 3 + 4 = 7, NVCZ = 0000 | ![](evidence/ex2_alu4_board_P2.jpg) |
| Ex3 | Latch transparent/hold, async reset acts at once, sync reset at the clock edge, register loads 0xA5 | ![](evidence/ex3_register_board_P3.jpg) |
| Ex4 | Stopwatch counts 1 s per step, 01:00 after 60 s; fast mode wraps 59:59 → 00:00 | ![](evidence/ex4_stopwatch_board_P4.jpg) |
| Ex5 | Knight Rider at 2/5/10/20 steps/s; LFSR 01 02 04 08 11 23 47 8E 1C ...; zero seed replaced by 01 | ![](evidence/ex5_knight_rider_lfsr_board_P5.jpg) |
| Ex6 | Mixed-language stopwatch behaves exactly as Ex4 | ![](evidence/ex6_vhdl_stopwatch_board_P6.jpg) |

**Quartus results**

| Design | Logic elements | Registers | Fmax (Slow 1200 mV 85 °C) |
|---|---|---|---|
| `lab2_ex1` | 56 | 0 | combinational |
| `lab2_ex2` | 64 | 0 | combinational |
| `lab2_ex4` (Verilog counters) | 141 | 62 | 191.06 MHz |
| `lab2_ex6` (VHDL counters) | 141 | 61 | 168.1 MHz |

## 8. Problems Encountered and Solutions

| Problem | Solution |
|---|---|
| Removing the default assignments in the ALU `always` block made Quartus infer latches for `c` and `v` (Warning 10240), and the flags kept old values. | Assign default values to every output at the top of the `always @(*)` block (rule R1). |
| A carry written as `co = (q == MAX)` stays 1 for the whole second, so the tens digit counts at 50 MHz. | The carry must include the enable: `co = en && (q == MAX)`, a one-clock pulse. |
| Simulating the stopwatch at 50 MHz would need billions of cycles. | Override the parameter: `lab2_ex4 #(.CLK_HZ(1000))` in the testbench. |
| Flow Summary showed 62 registers instead of the expected 64. | Bit 3 of the two MAX = 5 counters is always 0, so Quartus removed these constant registers. |
| Fmax of `lab2_ex6` differs from `lab2_ex4` although the logic is the same. | A placement and routing effect (one register fewer changes the placement), not a language effect; both are far above 50 MHz. |

## 9. Conclusion

All six experiments and the PWM bonus exercise were completed and pass their testbenches. Running the designs on the FPGA showed what simulation alone hides: the real time scale of the 50 MHz clock, the limited visibility through LEDs and displays, the importance of the synthesis reports (latch warnings, resources, Fmax) and the need for one clock with clock-enable ticks and synchronized inputs.

## 10. Laboratory Report

[DSD_Lab2_Report_ITITIU21268.pdf](report/DSD_Lab2_Report_ITITIU21268.pdf)
