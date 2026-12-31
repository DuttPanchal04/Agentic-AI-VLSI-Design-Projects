# Timing Analysis — 16-bit Registered ALU

## Agent used

`timing-analyst` (`.agent/agents/timing-analyst.md`) — skills applied: `sta`, `timing-constraints`.

## Timing environment (genuine, tool-generated)

| Item | Value |
|---|---|
| STA tool | OpenSTA 2.0.17 |
| Liberty library | `sky130_fd_sc_hd__tt_025C_1v80.lib` (genuine SKY130 HD, TT corner, 0.25C, 1.80V) |
| Netlist | Yosys-synthesized, SKY130 HD technology-mapped gate-level netlist |
| Synthesis tool | Yosys 0.9 |
| Library source | https://raw.githubusercontent.com/praharshapm/vsdmixedsignalflow/master/LIB/sky130_fd_sc_hd__tt_025C_1v80.lib |

## Constraints analyzed

| Constraint | Period | Frequency | Report |
|---|---|---|---|
| Baseline (relaxed) | 10.0 ns | 100 MHz | `reports/baseline_timing/sta_output.log` |
| Tight comparison | 4.0 ns | 250 MHz | `reports/optimized_timing/sta_tight_4ns.log` |

Same Liberty library, same netlist, same uncertainty (0.10 ns setup / 0.05 ns hold), same I/O delays. Only the clock period differs.

## Slack equation (per `sta` SKILL.md)

```
Setup slack = T_capture_clk_arrival + T_period - T_uncertainty
              - (T_launch_clk_arrival + T_cq + T_logic + T_setup)
              + T_CRPR_credit
```

With ideal clock network (0 ns latency) and no CRPR credit on this simple single-clock design:

```
Setup slack = T_period - T_uncertainty - T_cq - T_logic - T_setup
```

## Baseline STA result (10.0 ns, 100 MHz) — MEETS TIMING

- **Worst path:** Startpoint `_958_` (dfxtp_1 Q) → Endpoint `_930_` (dfxtp_1 D)
- **Path group:** clk, Path type: max (setup)
- **Startpoint:** stage-1 register output (`a_q`, `b_q`, or `op_q`)
- **Endpoint:** stage-2 output register input (`result` D pin)
- **T_cq (clock-to-Q):** 0.32 ns
- **T_logic (combinational):** 4.87 ns (through nor4_1 → nand2_1 → nor4_1 → nand2_1 → nor2_1 → a31oi_1 → mux2_1 → a211o_1 → a21oi_1 → a221oi_1 → o21ai_0 → a21oi_1)
- **Data arrival time:** 5.19 ns
- **T_setup (library):** 0.07 ns
- **Clock uncertainty:** 0.10 ns
- **Data required time:** 9.83 ns
- **Setup slack:** +4.64 ns (**MET**)

The design comfortably meets 100 MHz with 4.64 ns of slack.

## Tight STA result (4.0 ns, 250 MHz) — VIOLATED

- **Same worst path** as baseline (same netlist, same data arrival time)
- **Data arrival time:** 5.19 ns (unchanged)
- **Data required time:** 3.83 ns
- **Setup slack:** **-1.36 ns (VIOLATED)**

The design **fails** the 250 MHz requirement by 1.36 ns. To meet 4.0 ns, the combinational delay must be reduced from 4.87 ns to under:

```
T_logic_max = T_period - T_uncertainty - T_cq - T_setup
            = 4.0 - 0.10 - 0.32 - 0.07
            = 3.51 ns
```

Required reduction: 4.87 → 3.51 ns = **1.36 ns improvement needed**.

## Critical path explanation

The timing-critical register-to-register path is:

```
stage-1 reg Q (_958_) [dfxtp_1]
   → nor4_1 (0.26 ns)
   → nand2_1 (0.07 ns)
   → nor4_1 (2.82 ns)   ← largest single-cell delay
   → nand2_1 (0.19 ns)
   → nor2_1 (0.18 ns)
   → a31oi_1 (0.06 ns)
   → mux2_1 (0.45 ns)   ← operation selection mux
   → a211o_1 (0.29 ns)
   → a21oi_1 (0.10 ns)
   → a221oi_1 (0.06 ns)
   → o21ai_0 (0.19 ns)
   → a21oi_1 (0.05 ns)
   → a21oi_1 (0.15 ns)
   → stage-2 reg D (_930_) [dfxtp_1]
```

Total combinational delay: **4.87 ns**

### Logic involved

The path traverses the ALU operation computation and operation-selection mux:
- **nor4_1 (2.82 ns):** Largest contributor — part of the adder/subtractor carry logic (multi-input NOR used in carry propagation)
- **mux2_1 (0.45 ns):** 2:1 mux for operation selection
- **a211o_1 / a21oi_1 / a221oi_1 / o21ai_0:** Complex AOI/OAI gates forming the remainder of the arithmetic and mux tree

The startpoint `_958_` is a stage-1 register output (one of `a_q`, `b_q`, `op_q`), and the endpoint `_930_` is the stage-2 `result` register D pin. This is the register-to-register combinational cone through the ALU operation logic.

## Data arrival time

```
T_arrival = T_clk_arrival + T_cq + T_logic
          = 0.00 + 0.32 + 4.87
          = 5.19 ns
```

## Data required time

```
T_required = T_capture_clk_arrival + T_period - T_uncertainty - T_setup
           = 0.00 + 4.00 - 0.10 - 0.07
           = 3.83 ns
```

## Slack

```
Slack = T_required - T_arrival = 3.83 - 5.19 = -1.36 ns (VIOLATED)
```

## Why the path violates

The combinational logic delay (4.87 ns) exceeds the available time budget (3.51 ns) at 250 MHz. The two largest contributors are:
1. The adder carry logic (nor4_1 at 2.82 ns)
2. The operation-selection mux (mux2_1 at 0.45 ns) feeding additional logic levels

## Does the RTL structure contribute?

Yes. The original RTL uses a single `case` statement with a default assignment, which Yosys maps to a multi-level mux tree (mux2_1 → a211o_1 → a21oi_1 → ...). The arithmetic operations (add/sub) are mapped to carry-propagate logic with the nor4_1 as the deepest cell. Both contribute to the 4.87 ns combinational delay.

## Recommended optimization

Based on the `sta` fix-tiers (constraint → skew → logic restructure → pipeline):

1. **Constraint audit:** The 4.0 ns constraint is honest (not a constraint bug). No fix here.
2. **Logic restructure (no pipeline, per spec constraints):** Restructure the RTL to:
   - Reduce mux depth in operation selection
   - Flatten the arithmetic logic
   - Minimize logic levels between stage-1 registers and stage-2 output register
3. **No pipeline insertion:** Spec forbids adding pipeline stages (latency must be preserved).

## Expected trade-offs

- **Timing:** Expected reduction in worst-path delay from 4.87 ns to under 3.51 ns
- **Area:** Possible increase due to parallel computation or wider mux structures
- **Functionality:** Must be preserved (same interface, same operations, same latency, same reset behavior)

## Report references

- `reports/baseline_timing/sta_output.log` — baseline (10 ns) STA output, slack +4.64 ns
- `reports/optimized_timing/sta_tight_4ns.log` — tight (4 ns) STA output, slack -1.36 ns
