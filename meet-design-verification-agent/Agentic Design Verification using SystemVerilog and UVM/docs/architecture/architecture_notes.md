# Architecture Notes: 2-Client Round-Robin Request Arbiter with Backpressure Support

## 1. High-Level Block Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                    rr_arbiter (Top Module)                          │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│   clk ──────────────────────────────────────────────────────────►  │
│   rst_n ────────────────────────────────────────────────────────►  │
│                                                                     │
│   req[1:0] ──►┌──────────────┐                                      │
│               │ Request      │                                      │
│   grant_ready ─► Capture     │──► req_reg[1:0]                     │
│               │ & Register   │                                      │
│               └──────┬───────┘                                      │
│                      │                                              │
│                      ▼                                              │
│               ┌──────────────┐     ┌─────────────────┐             │
│               │   FSM        │────►│ Round-Robin     │             │
│               │   Control    │     │ Pointer (rr_ptr)│             │
│               │              │◄────│                 │             │
│               └──────┬───────┘     └────────┬────────┘             │
│                      │                      │                      │
│         ┌────────────┼────────────┐         │                      │
│         ▼            ▼            ▼         ▼                      │
│   ┌─────────┐ ┌──────────┐ ┌──────────┐ ┌────────┐                │
│   │ grant   │ │ grant_   │ │ state    │ │ rr_ptr │                │
│   │ _reg    │ │ valid_reg│ │ _reg     │ │ _reg   │                │
│   └────┬────┘ └────┬─────┘ └────┬─────┘ └───┬────┘                │
│        │           │            │           │                      │
│        └───────────┼────────────┼───────────┘                      │
│                    ▼            ▼                                  │
│              ┌─────────────────────┐                               │
│              │ Output Logic        │                               │
│              │ (Registered)        │                               │
│              └──────────┬──────────┘                               │
│                         │                                          │
│        ┌────────────────┼────────────────┐                         │
│        ▼                ▼                ▼                         │
│   grant[1:0]      grant_valid        (Internal)                   │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

### Signal Flow Description

1. **Request Capture**: Input requests `req[1:0]` are registered into `req_reg` every cycle to capture requests during stall conditions.

2. **FSM Control**: Three-state FSM (`IDLE`, `GRANT_0`, `GRANT_1`) manages the arbitration lifecycle.

3. **Round-Robin Pointer**: Single-bit `rr_ptr` tracks which client has priority when both request simultaneously. Advances **only** on accepted transactions (`grant_valid && grant_ready`).

4. **Output Logic**: Registered outputs ensure clean timing and single-cycle latency from request to grant.

---

## 2. FSM State Diagram

```
                    ┌─────────────────────────────────────┐
                    │                                     │
                    ▼                                     │
              ┌─────────┐                                 │
              │  IDLE   │                                 │
              │ grant_v=0│                                 │
              │ grant=00  │                                 │
              └────┬────┘                                 │
                   │                                       │
        ┌──────────┴──────────┐                           │
        │                     │                           │
  req_reg[0]&&                │                  req_reg[1]&&
  (!req_reg[1]||rr_ptr==0)    │                  (!req_reg[0]||rr_ptr==1)
        │                     │                           │
        ▼                     │                           ▼
   ┌─────────┐                │                    ┌─────────┐
   │GRANT_0  │                │                    │GRANT_1  │
   │grant_v=1│                │                    │grant_v=1│
   │grant=01 │                │                    │grant=10 │
   └────┬────┘                │                    └────┬────┘
        │                     │                         │
   grant_ready=1         grant_ready=0            grant_ready=1
        │                     │                         │
        ▼                     │                         ▼
   ┌─────────┐                │                    ┌─────────┐
   │  IDLE   │◄───────────────┘                    │  IDLE   │
   │         │     (hold grant,                    │         │
   │         │      register req)                  │         │
   └────┬────┘                                     └────┬────┘
        │                                               │
        │              grant_ready=1                    │
        └──────────────┬────────────────────────────────┘
                       │
                       ▼
            ┌──────────────────┐
            │ Advance rr_ptr   │
            │ (rr_ptr <= ~rr_ptr)│
            └──────────────────┘
```

### State Definitions

| State | Encoding | Description |
|-------|----------|-------------|
| `IDLE` | 2'b00 | No active grant. Waiting for requests. `grant_valid=0`, `grant=2'b00` |
| `GRANT_0` | 2'b01 | Granting client 0. `grant_valid=1`, `grant=2'b01`. Waiting for `grant_ready`. |
| `GRANT_1` | 2'b10 | Granting client 1. `grant_valid=1`, `grant=2'b10`. Waiting for `grant_ready`. |

### State Transitions

| Current State | Condition | Next State | Actions |
|---------------|-----------|------------|---------|
| `IDLE` | `req_reg[0] && (!req_reg[1] || rr_ptr == 1'b0)` | `GRANT_0` | Assert grant for client 0 |
| `IDLE` | `req_reg[1] && (!req_reg[0] || rr_ptr == 1'b1)` | `GRANT_1` | Assert grant for client 1 |
| `IDLE` | `req_reg == 2'b00` | `IDLE` | Remain idle |
| `GRANT_0` | `grant_ready` | `IDLE` | Transaction accepted; advance `rr_ptr` |
| `GRANT_0` | `!grant_ready` | `GRANT_0` | Hold grant; register new requests |
| `GRANT_1` | `grant_ready` | `IDLE` | Transaction accepted; advance `rr_ptr` |
| `GRANT_1` | `!grant_ready` | `GRANT_1` | Hold grant; register new requests |

---

## 3. Key Design Decisions

### 3.1 Three-Process FSM Architecture
Following the `fsm-design` skill, the design uses a canonical three-process FSM:
- **Process 1 (Sequential)**: State register with asynchronous active-low reset
- **Process 2 (Combinational)**: Next-state logic with default assignments before `case`
- **Process 3 (Combinational/Sequential)**: Output logic and datapath (round-robin pointer, request capture)

This separation ensures:
- No inferred latches (default assignments in all combinational blocks)
- Clear separation of concerns for lint and code coverage
- Registered outputs for timing closure

### 3.2 Round-Robin Fairness Implementation
- **Pointer width**: Single bit (`rr_ptr`) sufficient for 2 clients
- **Advance condition**: Only on `grant_valid && grant_ready` (accepted transaction)
- **Initial value**: `1'b0` (client 0 priority after reset)
- **Behavior**: When both clients request simultaneously, the client indicated by `rr_ptr` wins; pointer toggles on acceptance

### 3.3 Backpressure Handling
- **Grant holding**: When `grant_ready == 0`, the FSM remains in `GRANT_0` or `GRANT_1`, keeping `grant_valid` and `grant` asserted
- **Request registration**: `req_reg` captures `req` every cycle, including during stall, ensuring new requests are recorded for the next arbitration cycle
- **Request withdrawal**: If the granted client deasserts `req` during stall, the grant is still honored until `grant_ready` arrives (transaction completes)

### 3.4 Reset Strategy
- **Active-low asynchronous reset** (`rst_n`) on all state registers
- **Reset values**:
  - `state_reg <= IDLE`
  - `rr_ptr_reg <= 1'b0` (client 0 priority)
  - `grant_reg <= 2'b00`
  - `grant_valid_reg <= 1'b0`
  - `req_reg <= 2'b00`
- Consistent with ASIC best practices per `clean-rtl` skill

### 3.5 Output Registration
- All outputs (`grant`, `grant_valid`) are registered
- **Latency**: 1 cycle from request assertion to grant assertion
- Eliminates combinational paths from inputs to outputs
- Improves timing closure and avoids glitches

### 3.6 Coding Style Compliance
| Requirement | Implementation |
|-------------|----------------|
| `default_nettype none` | File header |
| `logic` everywhere | All signals declared as `logic` |
| `always_ff`/`always_comb` | Used exclusively (no `always @*`) |
| Port ordering | clk, rst_n, control in, data in, control out, data out |
| Named parameters | `NUM_CLIENTS` parameter with `initial assert` validation |
| No magic numbers | Localparams for state encoding, grant values |
| Inline SVA | `translate_off`/`translate_on` assertions for protocol checks |
| One-hot FSM encoding | Explicit enum with one-hot values |

### 3.7 Parameterization
- `NUM_CLIENTS` parameter (default 2) with `initial assert (NUM_CLIENTS == 2)` for current specification
- Enables future extension while validating current use case
- Grant width derived from parameter

---

## 4. Timing Diagram: Key Scenarios

### Scenario 1: Single Request, Immediate Ready
```
clk         ──┬──┬──┬──┬──┬──┬──┬──┬──┬──
req[0]      ──┼──┼──┤▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁
req[1]      ──┼──┼──┼──┼──┼──┼──┼──┼──┼──
grant_ready ──┼──┼──┤▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁
grant[0]    ──┼──┼──┼──┤▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁ (1 cycle latency)
grant[1]    ──┼──┼──┼──┼──┼──┼──┼──┼──┼──
grant_valid ──┼──┼──┼──┤▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁
rr_ptr      ──┼──┼──┼──┼──┼──┼──┼──┼──┼── (advances on accept)
```

### Scenario 2: Simultaneous Requests, Backpressure
```
clk         ──┬──┬──┬──┬──┬──┬──┬──┬──┬──┬──┬──
req[0]      ──┼──┤▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁
req[1]      ──┼──┤▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁
grant_ready ──┼──┼──┼──┼──┤▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁
grant[0]    ──┼──┼──┤▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁ (held during stall)
grant[1]    ──┼──┼──┼──┼──┼──┼──┼──┼──┼──┼──
grant_valid ──┼──┼──┤▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁
rr_ptr      ──┼──┼──┼──┼──┼──┤▁▁▁▁▁▁▁▁▁▁▁▁▁▁ (advances only on ready)
```

### Scenario 3: Request Withdrawal During Stall
```
clk         ──┬──┬──┬──┬──┬──┬──┬──┬──┬──┬──┬──
req[0]      ──┼──┤▁▁▁▁▁▁▁▁┤▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁ (withdrawn during stall)
req[1]      ──┼──┼──┼──┤▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁ (asserted during stall)
grant_ready ──┼──┼──┼──┼──┤▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁
grant[0]    ──┼──┼──┤▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁ (held until ready)
grant[1]    ──┼──┼──┼──┼──┼──┼──┼──┼──┼──┼──
grant_valid ──┼──┼──┤▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁
rr_ptr      ──┼──┼──┼──┼──┼──┤▁▁▁▁▁▁▁▁▁▁▁▁▁▁
```
*Grant for client 0 completes despite withdrawal. Client 1's request registered for next cycle.*

---

## 5. Verification Considerations (Architecture-Level)

| Area | Check |
|------|-------|
| **Reset recovery** | All registers reach known state; FSM enters `IDLE` |
| **Single request** | Immediate grant (1-cycle latency) for sole requestor |
| **Simultaneous requests** | Alternation via `rr_ptr`; pointer advances only on `grant_ready` |
| **Backpressure** | Grant held for arbitrary cycles; `req` changes captured |
| **Request withdrawal** | Held grant completes; new requests registered |
| **Pointer retention** | `rr_ptr` retains value during `IDLE` (does not reset) |
| **Illegal states** | `default` case in FSM forces return to `IDLE` |
| **X-propagation** | SVA assertions check `$isunknown` on outputs |

---

## 6. Synthesis & Implementation Notes

- **Target**: Technology-agnostic SystemVerilog (IEEE 1800-2017)
- **Clock domain**: Single (`clk`)
- **Reset domain**: Single async active-low (`rst_n`)
- **Area**: Minimal — ~3 FFs for state, 1 FF for `rr_ptr`, 2 FFs for `grant`, 1 FF for `grant_valid`, 2 FFs for `req_reg` = ~9 FFs total
- **Critical path**: Next-state logic (simple combinational) → State register
- **No vendor primitives**: Pure RTL, portable across ASIC/FPGA flows

---