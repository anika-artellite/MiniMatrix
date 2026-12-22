# MiniMatrix

A 2×2 output-stationary systolic array for signed INT8 matrix multiplication
(INT32 accumulation), written in SystemVerilog and verified with
self-checking Verilator testbenches.

## Status
Phases 1–4 complete; Phase 5 (controller and top level) is next.

| Phase | Module | Status |
|-------|--------|--------|
| 1 | `sandbox/mult8.sv`: signed 8×8 → 16 multiplier (learning exercise) | ✅ |
| 2 | `rtl/mac_unit.sv`: multiply-accumulate into an INT32 register | ✅ |
| 3 | `rtl/processing_element.sv`: MAC plus operand forwarding | ✅ |
| 4 | `rtl/systolic_array.sv`: parameterized N×N grid of PEs (default 2×2) | ✅ |
| 5 | `rtl/array_controller.sv`, `rtl/minimatrix_top.sv`: input scheduling and top level | ⬜ |
| 6 | `reference/matrix_multiply.py`: NumPy golden model | ⬜ |

## How it works
Rows of A enter the array from the left and columns of B from the top.
Each processing element (PE) multiplies the operands it receives, adds the
product to its own accumulator, and passes `a` to the right and `b` downward
one clock cycle later. Row *i* of A and column *j* of B are fed *i* and *j*
cycles late, so that `A[i][k]` and `B[k][j]` reach PE(*i*,*j*) in the same
cycle. After 3N − 2 cycles, PE(*i*,*j*) holds `C[i][j]`.

```
            b_in[0]        b_in[1]
               ↓              ↓
a_in[0] →  PE(0,0)  →  PE(0,1)
               ↓              ↓
a_in[1] →  PE(1,0)  →  PE(1,1)
```

Each operand travels with a valid bit, and a PE accumulates only when both of
its operands are valid. `clear` zeroes every accumulator between jobs.

## Layout
| Folder       | Contents                                        |
|--------------|-------------------------------------------------|
| `rtl/`       | Synthesizable design sources                    |
| `tb/`        | Self-checking testbenches                       |
| `reference/` | NumPy golden model                              |
| `scripts/`   | Build / test automation                         |
| `reports/`   | Yosys synthesis reports                         |
| `sandbox/`   | Learning exercises, not part of the design      |

## Verification
Each module has a self-checking testbench covering directed edge cases
(for example −128 × −128, mixed signs, clear/enable priority, and operand
forwarding timing) plus randomized stimulus. Simulations start from randomized
register values so that missing resets are caught.

## Toolchain
Verilator 5.054 · Yosys 0.71 · Python 3 + NumPy · Surfer (waveforms)

## Running
```bash
scripts/run_tests.sh
```
Lints every module in `rtl/` with `-Wall`, then builds and runs each
testbench.
