#!/usr/bin/env bash
# MiniMatrix test runner. Run from anywhere: scripts/run_tests.sh
# Lint RTL and run implemented testbenches.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "== Lint: rtl/ =="
for f in rtl/*.sv; do
    # Skip stubs that don't define a module yet.
    grep -q '^\s*module\b' "$f" || { echo "  skip  $f (no module yet)"; continue; }
    verilator --lint-only -Wall -y rtl "$f" || { echo "  FAIL  $f"; exit 1; }
    echo "  ok    $f"
done

echo "== Simulation: tb_mac_unit.sv, tb_processing_element.sv, and tb_systolic_array.sv =="
build_dir=$(mktemp -d)
trap 'rm -rf "$build_dir"' EXIT
mkdir "$build_dir/mac_unit" "$build_dir/processing_element" "$build_dir/systolic_array"

verilator --binary --timing -Wall -y rtl --x-initial unique --x-assign unique \
    --Mdir "$build_dir/mac_unit" \
    --top-module tb_mac_unit rtl/mac_unit.sv tb/tb_mac_unit.sv
"$build_dir/mac_unit/Vtb_mac_unit" +verilator+rand+reset+2

verilator --binary --timing -Wall -y rtl --x-initial unique --x-assign unique \
    --Mdir "$build_dir/processing_element" \
    --top-module tb_processing_element tb/tb_processing_element.sv
"$build_dir/processing_element/Vtb_processing_element" +verilator+rand+reset+2

verilator --binary --timing -Wall -y rtl --x-initial unique --x-assign unique \
    --Mdir "$build_dir/systolic_array" \
    --top-module tb_systolic_array tb/tb_systolic_array.sv
"$build_dir/systolic_array/Vtb_systolic_array" +verilator+rand+reset+2
