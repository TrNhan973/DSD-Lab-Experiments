# DSD-Lab-Experiments

Digital System Design Laboratory Experiments

## Student Information

| Item | Details |
|---|---|
| Student name | Tran Trong Nhan |
| Student ID | ITITIU21268 |
| Course | Digital System Design Laboratory |
| University | International University – VNU-HCM |
| Semester | Semester 1, 2026–2027 |
| GitHub username | [TrNhan973](https://github.com/TrNhan973) |
| Target board | Terasic DE2-115 (Intel Cyclone IV E EP4CE115F29C7) |
| Tools | Intel Quartus Prime Lite, ModelSim / Questa – Intel FPGA Edition |

## Course Objectives

- Model combinational and sequential digital circuits in Verilog HDL and VHDL.
- Verify every design by writing testbenches and running functional simulation.
- Synthesize, assign pins, compile and program designs onto the DE2-115 FPGA board.
- Design finite state machines, controller–datapath systems and on-chip memories (ROM/RAM).
- Build the building blocks of a processor and integrate them into a single-cycle MIPS CPU.
- Document engineering work and track its development with Git version control.

## Laboratory Experiments

| Experiment | Title | Status |
|---|---|---|
| [Lab01](Lab01/) | Basic Combinational Logic Circuits | Completed |
| [Lab02](Lab02/) | Arithmetic, Display and Sequential Building Blocks | Completed |
| [Lab03](Lab03/) | Finite State Machines, Controller-Datapath Design and Memories (ROM, RAM) | Completed |
| [Lab04](Lab04/) | Building Blocks of CPU Design | Completed |
| [Lab05](Lab05/) | Single-Cycle Microprocessor Design | Completed |
| [Lab06](Lab06/) | Multicycle MIPS Microprocessor on an FPGA Kit | In Progress |
| [Lab07](Lab07/) | *To be announced* | Not Started |
| [Lab08](Lab08/) | *To be announced* | Not Started |

## Repository Structure

```
DSD-Lab-Experiments/
├── README.md            # This file – course overview and progress summary
├── .gitignore           # Excludes Quartus/ModelSim generated files
├── Lab01/
│   ├── README.md        # Experiment description and results
│   ├── src/             # Verilog/VHDL design source code
│   ├── testbench/       # Testbench files
│   ├── simulation/      # Waveforms, simulation logs
│   ├── evidence/        # Screenshots: design, simulation, FPGA implementation
│   └── report/          # Final laboratory report (PDF)
├── Lab02/  ...          # Same structure as Lab01
├── Lab03/  ...
├── Lab04/  ...
├── Lab05/  ...
├── Lab06/  ...
├── Lab07/  ...
└── Lab08/  ...
```

## Workflow

For each experiment the repository is updated step by step:

1. Upload and commit the initial design source code (`src/`).
2. Upload and commit the testbench and simulation results (`testbench/`, `simulation/`, `evidence/`).
3. Upload FPGA implementation evidence (pin assignment, compilation report, programming, hardware test).
4. Update the experiment README and laboratory report, then commit the final version.
