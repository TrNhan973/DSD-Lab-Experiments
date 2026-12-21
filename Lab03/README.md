# Lab03: Finite State Machines, Controller-Datapath Design and Memories

Synchronizer and edge detector, Moore and Mealy FSMs, a traffic-light controller, a ROM message scroller and a RAM recorder on the DE2-115 FPGA kit, in Verilog and VHDL.

| Item | Details |
|---|---|
| Board | Terasic DE2-115 (Cyclone IV E EP4CE115F29C7) |
| Tools | Quartus Prime Lite, Icarus Verilog, GHDL |
| Report | [report/DSD_Lab3_Report_ITITIU21268.pdf](report/DSD_Lab3_Report_ITITIU21268.pdf) |

## 1. Objectives

- Explain metastability and synchronize every asynchronous input before it reaches a state machine.
- Draw a state diagram from a word specification, choose Moore or Mealy, and code it in the three-block style in Verilog and VHDL.
- Split a design into a controller and a datapath, with clear control and status signals.
- Describe ROM and RAM that Quartus can map into M9K memory blocks; understand synchronous read and read-during-write.
- Read the Quartus reports that matter for FSMs and memories: State Machine Viewer, RAM Summary, Fmax.

## 2. Design Specifications

| Exercise | Module(s) | Inputs | Outputs | Description |
|---|---|---|---|---|
| Ex1 | `key_pulse`, `lab3_ex1` | KEY1 counted, KEY0 clear, KEY3 reset | HEX1..0 presses, HEX7..4 level counter | 2-FF synchronizer + falling-edge detector |
| Ex2 | `seq1011_moore`, `seq1011_mealy`, `seq1011_moore_vhd`, `lab3_ex2` | x = SW0, KEY1 = enter one bit | HEX0/HEX2 states, LEDG0/LEDG1 z, HEX5..4 detections | Overlapping "1011" detector |
| Ex3 | `tl_timer`, `tl_fsm`, `lab3_ex3` | KEY1 pedestrian, SW17 fast | NS/EW lamps, HEX0 seconds left, HEX4 state | Traffic light: 8 s green, 2 s yellow, 1 s all red |
| Ex4 | `msg_rom`, `scroller`, `lab3_ex4` | SW1..0 speed, SW2 pause | HEX7..0 scrolling text | ROM message "HELLO dSd LAb3 - IU-21268" |
| Ex5 | `ram16x8`, `recorder`, `lab3_ex5` | SW7..0 data, SW17 mode, KEY1 store, KEY0 clear | LEDR, HEX1..0 data, HEX7..6 length | 16 × 8 RAM pattern recorder and player |

## 3. Design Methodology

- **Three-block FSM template**: (1) state register, (2) combinational next-state logic with a default, (3) output logic (Moore from the state, Mealy from the state and inputs).
- **Clock enable**: the FSMs run on CLOCK_50; the state register advances only on a `key_pulse` or a `tick_gen` pulse.
- **Controller + datapath**: the traffic-light FSM drives the timer with `load`, `load_val`, `dec`, and reads back `t` and `last`; the recorder FSM drives the RAM with `we` and `addr`.
- **Memory templates**: synchronous-read ROM (`case` in a clocked block) and single-port read-first RAM.

| Design | Figure |
|---|---|
| key_pulse synchronizer and edge detector | ![](evidence/design_ex1_key_pulse.jpg) |
| Moore "1011" detector | ![](evidence/design_ex2_moore_state_diagram.jpg) |
| Mealy "1011" detector | ![](evidence/design_ex2_mealy_state_diagram.jpg) |
| Traffic light: controller + datapath | ![](evidence/design_ex3_traffic_light_controller_datapath.jpg) |
| Traffic light state diagram | ![](evidence/design_ex3_traffic_light_state_diagram.jpg) |
| ROM scroller | ![](evidence/design_ex4_scroller_architecture.jpg) |
| RAM recorder | ![](evidence/design_ex5_recorder_architecture.jpg) |
| Recorder state diagram | ![](evidence/design_ex5_recorder_state_diagram.jpg) |

## 4. Source Code Description

| File | Description |
|---|---|
| `src/rtl/lab3_common.v` | `hex7seg`, `tick_gen` (from Lab 2) |
| `src/rtl/key_pulse.v` | Synchronizer + edge detector, reused in Ex1, Ex2, Ex3, Ex5 |
| `src/rtl/lab3_ex1.v` | Press counter vs level counter |
| `src/rtl/lab3_ex2.v`, `src/rtl/seq1011_moore_vhd.vhd` | Moore (5 states) and Mealy (4 states) detectors; VHDL Moore with an enumerated type |
| `src/rtl/lab3_ex3.v` | `tl_timer` (4-bit down counter), `tl_fsm` (6-state Moore controller), top level |
| `src/rtl/lab3_ex4.v` | `msg_rom` (32 × 7 synchronous ROM), `scroller` (56-bit shift register), top level |
| `src/rtl/lab3_ex5.v` | `ram16x8` (read-first RAM), `recorder` (REC / WRITE / PLAY FSM), top level |
| `src/lab3.qpf`, `src/lab3.qsf`, `src/lab3.sdc` | Quartus project and 50 MHz clock constraint |
| [`testbench/`](testbench/) | `tb_lab3.v` (31 self-checks), `tb_seq1011_vhd.vhd` (GHDL) |

To rebuild: open `src/lab3.qpf`, set `lab3_exN` as top-level entity and compile.

## 5. Simulation Procedure

All experiments were simulated with the self-checking testbench `tb_lab3.v` in Icarus Verilog. It simulates key presses, checks the states and outputs of each FSM against the test tables, and prints one PASS/FAIL line per check. The VHDL Moore machine was checked with `tb_seq1011_vhd.vhd` in GHDL.

## 6. Simulation Results

**31 checks, 0 errors: ALL PASS**; the VHDL Moore detector also passes (3 detections). Full log: [simulation/sim_log.txt](simulation/sim_log.txt).

| Waveform | Figure |
|---|---|
| Ex1 key_pulse: two presses give two one-clock pulses | ![](simulation/ex1_key_pulse_waveform.jpg) |
| Ex2 Moore vs Mealy for 1 0 1 1 0 1 1 0 | ![](simulation/ex2_moore_mealy_waveform.jpg) |
| Ex3 one cycle and a pedestrian request | ![](simulation/ex3_traffic_light_waveform.jpg) |
| Ex5 record 3C, A5, 81 and play back | ![](simulation/ex5_recorder_waveform.jpg) |

## 7. Hardware Implementation Results

Quartus compilation reports (Flow Summary, Fitter, Analysis & Synthesis and TimeQuest summaries): [`evidence/quartus_reports/`](evidence/quartus_reports/).

| Exercise | Result on the board | Photo |
|---|---|---|
| Ex1 | One count per press on HEX1..0; the level counter grows by about 0x02FA per second while the key is held | ![](evidence/ex1_key_pulse_board_photo1.jpg) |
| Ex2 | All 11 rows of the test table correct; Mealy z comes one step before Moore z; 3 detections, LEDR = 1011 1011 | ![](evidence/ex2_seq1011_board_photo2.jpg) |
| Ex3 | States 0-1-2-3-4-5 with 8, 2, 1, 8, 2, 1 s (22 s per cycle); pedestrian request shortens green to 2 s | ![](evidence/ex3_traffic_light_board_photo3.jpg) |
| Ex4 | Message and student ID scroll at 1, 2, 4, 8 characters/s; SW2 pauses | ![](evidence/ex4_rom_scroller_board_photo4.jpg) |
| Ex5 | Records and plays 3C, A5, 81 (, 0F) in a loop; full at 16 words; clear works | ![](evidence/ex5_ram_recorder_board_photo5.jpg) |

**Quartus results**

| Design | Logic elements | Registers | Memory | Fmax |
|---|---|---|---|---|
| `lab3_ex3` traffic light | 154 | 76 | - | 181.06 MHz |
| `lab3_ex4` ROM scroller | 303 | 185 | 0 M9K (ROM built in logic) | - |
| `lab3_ex5` RAM recorder | 131 | 52 | `ram16x8` in M9K, 128 bits | 168.8 MHz |

State Machine Viewer: Quartus re-encodes both "1011" detectors as one-hot (5 flip-flops for Moore, 4 for Mealy).

![Flow Summary of lab3_ex4](evidence/ex4_quartus_flow_summary_memory.jpg)

## 8. Problems Encountered and Solutions

| Problem | Solution |
|---|---|
| A key press lasts millions of clock cycles, so a counter enabled by the key level counts millions of times (seen on HEX7..4 in Ex1). | Use `key_pulse`: a 2-FF synchronizer plus an edge detector gives exactly one one-clock pulse per press. |
| The 32 × 7 message ROM was implemented in logic elements, not in an M9K block (0 memory bits in the Flow Summary). | The ROM is very small, so Quartus decided an M9K would be wasteful; the attribute `(* romstyle = "M9K" *)` would force a memory block. |
| The student ID ITITIU21268 contains the letter T, which cannot be drawn on a 7-segment display. | The ID is shown as I U - 2 1 2 6 8. |
| The Mealy output depends directly on SW0, so a bouncing switch could make it glitch. | Synchronize/debounce the input, register the output, or use z only together with the enable strobe. |
| A pedestrian request during yellow or all-red is remembered and shortens the next green on the other road. | Accept a request only during a green phase (proposed change in the report). |

## 9. Conclusion

All five experiments work on the DE2-115 and pass the 31 checks of `tb_lab3.v`. The lab showed the complete RTL method: synchronize inputs, write FSMs in the three-block style, split a system into controller and datapath, and use memory templates that the synthesis tool recognises. The Quartus reports (State Machine Viewer, Flow Summary, RAM Summary, Fmax) confirmed how the FSMs and memories were implemented.

## 10. Laboratory Report

[DSD_Lab3_Report_ITITIU21268.pdf](report/DSD_Lab3_Report_ITITIU21268.pdf)
