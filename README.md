# UVM-Based Synchronous FIFO Verification Project

## Project Overview
This project focuses on the design and verification of an 8-bit, 8-depth synchronous FIFO (First-In First-Out) using SystemVerilog.

The project includes RTL design, a self-checking testbench, scoreboard-based data checking, and UVM verification components.

## Design Specifications
- FIFO Type: Synchronous FIFO
- Data Width: 8 bits
- FIFO Depth: 8 entries
- Design Language: SystemVerilog
- Verification Approach: Self-checking testbench and UVM components

## Project Structure
- `rtl/` – FIFO RTL design
- `tb/` – SystemVerilog testbench
- `sv_oop/` – SystemVerilog OOP demonstration
- `sv_oop/uvm/` – UVM verification components
- `sim/` – Local simulation outputs (not uploaded)

## Verification Features
The self-checking testbench covers:
- Reset operation
- FIFO empty and full conditions
- Write and read operations
- Simultaneous read and write
- Boundary conditions
- Data integrity checking
- Pointer wrap-around
- Reset during active operation
- Random testing
- Final drain and scoreboard checking

## Simulation Results
The RTL and self-checking testbench were simulated using Icarus Verilog.

**Result:** All implemented testbench checks passed, including random testing and final drain verification.

## UVM Components
The project includes the following UVM components:
- Transaction
- Interface
- Sequence
- Driver
- Monitor
- Scoreboard
- Environment
- Test
- Testbench top
- Package

**Note:** UVM simulation with a UVM-compatible simulator is pending. The UVM components are included as source code but have not yet been validated through a complete UVM simulation.

## Tools Used
- Visual Studio Code
- Icarus Verilog
- GTKWave
- Git and GitHub

## Author
Netra

## Project Status
RTL design and self-checking verification completed. UVM simulation validation is pending.