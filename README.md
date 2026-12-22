# MiniMatrix

A 2×2 output-stationary systolic array for signed INT8 matrix multiplication
(INT32 accumulation), written in SystemVerilog and verified against a
Python/NumPy reference model.

## Status
Work in progress. Currently in Phase 1 (SystemVerilog fundamentals).

## Layout
| Folder       | Contents                                        |
|--------------|-------------------------------------------------|
| `rtl/`       | Synthesizable design sources                    |
| `tb/`        | Self-checking testbenches                       |
| `reference/` | NumPy golden model                              |
| `scripts/`   | Build / test automation                         |
| `reports/`   | Yosys synthesis reports                         |
| `sandbox/`   | Learning exercises, not part of the design      |

## Toolchain
Verilator 5.054 · Yosys 0.71 · Python 3 + NumPy · Surfer (waveforms)

## Running
```bash
scripts/run_tests.sh
```
