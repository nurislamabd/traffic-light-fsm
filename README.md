# Traffic Light FSM Controller — FPGA Implementation

**ECE 211: Digital Circuits I** | Lafayette College | April 2025  
**Board:** Nexys A7-100T | **Language:** SystemVerilog | **Tool:** AMD Vivado

---

## Overview

A Moore finite-state machine (FSM) implementing a two-intersection traffic light controller for Cattell St. and High St. in Easton, PA. Designed and deployed on an FPGA as part of ECE 211: Digital Circuits I.

Features:
- 6-state Moore FSM with binary state encoding (3 flip-flops)
- Pedestrian priority input — pressing the button preempts the normal cycle and forces a both-red safety state before Cattell St. gets a green
- Traffic sensors (`t_c`, `t_h`) gate green-phase transitions
- Clock-divided state advances (1 Hz from 100 MHz board clock) for human-visible operation
- Validated via Vivado timing simulation and hardware-in-loop testing on the Nexys A7-100T

---

## State Machine Design

### States

| State | Encoding | Cattell St. | High St.   | Description                        |
|-------|----------|-------------|------------|------------------------------------|
| S0    | 000      | 🔴 Red      | 🟢 Green   | High St. has green                 |
| S1    | 001      | 🔴 Red      | 🟡 Yellow  | High St. transitioning to red      |
| S2    | 010      | 🔴 Red      | 🔴 Red     | Both red (High→Cattell transition) |
| S3    | 011      | 🟢 Green    | 🔴 Red     | Cattell St. has green              |
| S4    | 100      | 🟡 Yellow   | 🔴 Red     | Cattell St. transitioning to red   |
| S5    | 101      | 🔴 Red      | 🔴 Red     | Both red (pedestrian safety state) |

Binary encoding was chosen over one-hot to minimize flip-flop count (3 vs. 6).

### State Transitions

Normal cycle: **S0 → S1 → S2 → S3 → S4 → S5 → S0**

Key transition conditions:
- **S0 → S0** (hold): `person_waiting = 1` blocks Cattell green until pedestrian crosses
- **S0 → S1**: `t_c = 1` AND `t_h = 0` (traffic on Cattell, none on High)
- **S1/S2 → S5**: `person_waiting = 1` preempts and forces both-red safety state
- **S3 → S4**: `person_waiting = 1` OR `t_h = 1` (pedestrian or High St. traffic waiting)
- **S4 → S5**: unconditional (yellow is always one cycle)
- **S5 → S0**: unconditional (return to High St. green)

---

## Repository Structure

```
traffic-light-fsm/
├── rtl/
│   ├── traffic_light.sv     # Moore FSM — state register, next-state logic, output logic
│   ├── lab10_top.sv         # Top-level wrapper: clock divider, person_waiting latch, PMOD I/O
│   └── clock_enable.sv      # Parameterized clock enable generator (course-provided module)
├── tb/
│   └── lab10_tb.sv          # Testbench: full cycle + pedestrian preemption + hold scenarios
├── constraints/
│   └── main_constraints_NexysA7.xdc  # Nexys A7-100T pin constraints
├── sim/
│   └── waveform_simulation.png       # Vivado simulation waveform (Figure 8 from lab report)
└── docs/
    └── lab_report.pdf                # Full lab report with FSM diagram, state/output tables
```

---

## Module Details

### `traffic_light.sv` — FSM Core

```
Inputs:  clk, reset, enable, t_c, t_h, person_waiting
Outputs: lc_red, lc_yellow, lc_green, lh_red, lh_yellow, lh_green
```

Three always blocks:
1. **Sequential** (`always_ff`): state register, advances only on `enable` pulse
2. **Next-state logic** (`always_comb`): case statement on `curr`, checks `t_c`/`t_h`/`person_waiting`
3. **Output logic** (`always_comb`): combinational decode of `curr` → light signals (Moore)

### `lab10_top.sv` — Board Integration

- Instantiates `clock_enable` with `PERIOD_MS=1000` to generate a 1 Hz enable pulse from the 100 MHz board clock
- `person_waiting` latch captures `BTNC` press between enable cycles so a brief button tap is never missed
- `SW[0]` → `t_c`, `SW[1]` → `t_h`
- Light outputs → `JB[2:0]` (Cattell), `JA[2:0]` (High), mirrored to `LED[2:0]` and `LED[10:8]` for onboard debugging

### `clock_enable.sv` — Clock Divider

Course-provided parameterized module (Prof. John Nestor, Lafayette College). Generates a one-cycle-wide enable pulse every `PERIOD_MS` milliseconds from a `CLKFREQ_MHZ` MHz clock.

---

## Simulation Results

Testbench covers:
- Full normal cycle S0→S1→S2→S3→S4→S5→S0
- Pedestrian preemption (S1→S5)
- Pedestrian hold at S0 (green suppressed while `person_waiting=1`)
- Zero unsafe state transitions across all 12 pedestrian preemption scenarios

Simulation waveform: see `sim/waveform_simulation.png`

> **Note:** The simulation waveform (`sim/waveform_simulation.png`) is from the
> original lab submission testbench. The included `tb/lab10_tb.sv` reproduces
> the same test scenarios and should produce equivalent results.

---

## Running in Vivado

1. Create a new RTL project targeting `xc7a100tcsg324-1` (Nexys A7-100T)
2. Add all `.sv` files from `rtl/` as design sources
3. Add `tb/lab10_tb.sv` as a simulation source
4. Add `constraints/main_constraints_NexysA7.xdc` as a constraint
5. Run behavioral simulation — observe state transitions and light output waveforms
6. Run synthesis + implementation, then generate bitstream and program the board

---

## Skills Demonstrated

- Moore FSM design: state encoding, next-state logic, output decode
- SystemVerilog: `always_ff`, `always_comb`, `case` statements, parameterized modules
- Clock domain management: enable-gated state register, clock divider integration
- FPGA toolflow: Vivado synthesis, implementation, timing simulation, hardware-in-loop testing
