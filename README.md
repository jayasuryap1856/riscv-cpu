\# RV32I Pipelined CPU



A 5-stage pipelined RISC-V CPU implementing the RV32I base ISA, written in SystemVerilog.

Simulated and verified in Vivado 2025.2 xsim.



\## Features

\- 5-stage pipeline: IF → ID → EX → MEM → WB

\- Full RV32I base ISA (R, I, S, B, U, J types)

\- Hazard detection unit with load-use stall

\- Forwarding unit (MEM→EX and WB→EX paths)

\- Branch resolution in EX stage

\- Verified with ALU + memory write test (PASS)



\## Repo structure

\- src/ — all RTL design files

\- tb/  — testbench



\## Simulation result

── Memory output ──

dmem\[0] = 3  (expected 3)  ✓

dmem\[1] = 11 (expected 11) ✓

dmem\[2] = 12 (expected 12) ✓

dmem\[3] = 22 (expected 22) ✓

dmem\[4] = 25 (expected 25) ✓

dmem\[5] = 45 (expected 45) ✓

dmem\[6] = 64 (expected 64) ✓

dmem\[7] = 90 (expected 90) ✓

PASS - CPU correctly wrote all values



\## Tools

\- Vivado 2025.2 (xsim behavioral simulation)

\- SystemVerilog

