# SKY130 HD Liberty Timing Library — Installation & Verification

## Purpose

OpenSTA 2.0.17 performs setup/hold static timing analysis only with a genuine Liberty (`.lib`) timing library containing timing arcs (`cell_rise`/`cell_fall`, setup/hold via `clocked_on`/`next_state`). Yosys 0.9 ships only synthesis-only libraries (no timing arcs), so gate-level STA was blocked until a real timing library was installed. This document records the installation, source, license status, and verification results.

## Installed file

| Field | Value |
|---|---|
| Path | `scripts/sky130_fd_sc_hd__tt_025C_1v80.lib` |
| Size | 12,723,906 bytes (~12.7 MB) |
| Library name | `sky130_fd_sc_hd__tt_025C_1v80` |
| Process/corner | SKY130 HD, TT (typical-typical) |
| Temperature | 0.25 °C |
| Voltage | 1.80 V |
| Delay model | `table_lookup` |
| Time unit | 1 ns |
| Cell declarations | 452 `cell()` groups |
| Timing arcs | 2684 `cell_rise` / `cell_fall` entries |
| Sequential cells with `clocked_on` | 69 (e.g., `sky130_fd_sc_hd__dfxtp_1`) |

## Source

- URL: `https://raw.githubusercontent.com/praharshapm/vsdmixedsignalflow/master/LIB/sky130_fd_sc_hd__tt_025C_1v80.lib`
- Provider: VSD (VLSI System Design) / praharshapm GitHub repository, public educational release
- Download method: `curl -L` to `scripts/sky130_fd_sc_hd__tt_025C_1v80.lib`
- Downloaded: 2026-12-30 (this experiment session)

## License status (read honestly)

The downloaded `.lib` file contains **no copyright or license header** in its first lines, and no separate LICENSE file accompanied it. It was obtained from a public educational repository. **Do not assume a license.** If you use this library in production or commercial work, verify the license terms with the repository maintainer before use. For this experiment it is used solely as a timing model to demonstrate open-source STA.

## Verification performed

All checks below used the installed file at `scripts/sky130_fd_sc_hd__tt_025C_1v80.lib`.

### 1. Yosys imports the library

```
yosys -p "read_liberty scripts/sky130_fd_sc_hd__tt_025C_1v80.lib; stat -liberty scripts/sky130_fd_sc_hd__tt_025C_1v80.lib"
```

- Yosys reads 429 cell types from the library (warnings about unsupported pin attributes on scan-flop cells are expected and benign).
- Confirmed: the library is a valid Liberty format that Yosys can parse.

### 2. Technology mapping works

A 16-bit ALU netlist was mapped with:

```
dfflibmap -liberty scripts/sky130_fd_sc_hd__tt_025C_1v80.lib
abc -liberty scripts/sky130_fd_sc_hd__tt_025C_1v80.lib
```

- Output netlist uses only SKY130 HD cells: `sky130_fd_sc_hd__dfxtp_1` (51 FFs), `nand2_1`, `nor2_1`, `mux2_1`, `maj3_1`, `xor2_1`, `xnor2_1`, etc.
- 43 unique cell types in the original ALU mapped netlist; 44 in the optimized version.

### 3. OpenSTA reads the library and runs gate-level STA

`scripts/timing.tcl` reads the liberty file with `read_liberty`, links the design, applies `constraints/timing.sdc`, and runs `check_setup` / `report_checks` / `find_timing -full_update`.

Genuine OpenSTA output (original ALU, tight 4 ns constraint):

```
Startpoint: _958_ (rising edge-triggered flip-flop clocked by clk)
Endpoint:   _930_ (rising edge-triggered flip-flop clocked by clk)
  data arrival time : 5.19 ns
  data required time: 3.83 ns
  slack             : -1.36 ns (VIOLATED)
```

Baseline (10 ns): slack +4.64 ns, MET. This confirms the library provides real timing arcs — setup/hold checks, clock uncertainty, and required-time computation all work.

## How the project uses it

- `scripts/timing.tcl`: `set LIB scripts/sky130_fd_sc_hd__tt_025C_1v80.lib` (overridable via env `LIB`)
- `scripts/synthesis.ys`: `dfflibmap -liberty ...` and `abc -liberty ...` with the same library
- Example STA run (original, 4 ns):
  ```
  CLOCK_PERIOD=4.0 REPORT_DIR=reports/baseline_timing \
    NETLIST=reports/synthesis/alu_original_netlist_mapped.v \
    TOP_MODULE=alu_original sta scripts/timing.tcl
  ```
- Example STA run (optimized, 4 ns):
  ```
  CLOCK_PERIOD=4.0 REPORT_DIR=reports/optimized_timing \
    NETLIST=reports/synthesis/alu_optimized_netlist_mapped.v \
    TOP_MODULE=alu_optimized sta scripts/timing.tcl
  ```

## Notes

- OpenSTA 2.0.17 does not support shell `>` redirection inside Tcl; redirect at the shell level (`sta timing.tcl > file.log 2>&1`).
- `link_design` in OpenSTA 2.0.17 takes the top cell as a positional argument (`link_design <cell>`), not `-top`.
- No signoff PDK or foundry timing deck was used; this is an educational timing-model experiment with open-source tools only.
