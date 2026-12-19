# Design Specification: 2-Client Round-Robin Request Arbiter with Backpressure Support

## Project Overview

This document specifies a **2-Client Round-Robin Request Arbiter with Backpressure Support** — a common arbitration mechanism used when multiple requesters compete for access to a shared resource. The design must handle competing requests, grant selection, acceptance conditions, and arbitration fairness.

---

## Interface Specification

| Signal | Direction | Width | Description |
|--------|-----------|-------|-------------|
| `clk` | Input | 1 | Rising-edge clock |
| `rst_n` | Input | 1 | Active-low asynchronous reset |
| `req` | Input | 2 | Request from two clients (req[0], req[1]) |
| `grant` | Output | 2 | Grant selection (grant[0], grant[1]) |
| `grant_valid` | Output | 1 | Indicates a valid grant is being issued |
| `grant_ready` | Input | 1 | Downstream acceptance indication (backpressure) |

---

## Behavioral Requirements

### 1. Basic Arbitration
- The arbiter receives requests from two independent clients via `req[1:0]`.
- When one or both clients assert their request, the arbiter must select one client and assert the corresponding `grant` bit.
- Exactly one grant bit may be asserted at any time when `grant_valid` is high.
- `grant_valid` is asserted when a grant is being offered to a client.

### 2. Round-Robin Fairness
- When both clients request simultaneously (`req == 2'b11`), the arbiter must alternate grants between client 0 and client 1.
- The arbitration priority must rotate after each **accepted** transaction (i.e., when `grant_valid && grant_ready` are both high).
- If only one client requests, that client is granted immediately (no fairness penalty).
- The initial priority after reset favors client 0.

### 3. Backpressure Handling
- The downstream consumer signals readiness via `grant_ready`.
- A grant transaction is considered **accepted** only when `grant_valid == 1` AND `grant_ready == 1` in the same cycle.
- If `grant_ready == 0`, the current grant must be **held** (both `grant` and `grant_valid` remain asserted) until `grant_ready` becomes 1.
- During a stall (grant held due to `grant_ready == 0`), new requests or request changes must be registered but must not alter the held grant.
- The round-robin pointer must only advance on an **accepted** transaction.

### 4. Request Changes During Arbitration
- If a client withdraws its request (`req` goes from 1 to 0) while its grant is held waiting for `grant_ready`, the grant must still be honored (the transaction completes).
- If the non-granted client asserts a request during a stall, it must be recorded for the next arbitration cycle.
- Simultaneous request assertion and withdrawal in the same cycle must be handled deterministically.

### 5. Reset Behavior
- On active-low reset (`rst_n == 0`):
  - `grant` = 2'b00
  - `grant_valid` = 1'b0
  - Internal round-robin pointer = 0 (client 0 has priority)
  - Any pending grant state is cleared
- After reset release, the arbiter starts in idle state ready to accept new requests.

### 6. Idle Behavior
- When no requests are pending (`req == 2'b00`) and no grant is held:
  - `grant_valid` = 1'b0
  - `grant` = 2'b00
  - Round-robin pointer retains its last value (does not reset to 0)

---

## Externally Observable Behavior Summary

| Scenario | Expected Behavior |
|----------|-------------------|
| Single request (req[0]=1, req[1]=0) | grant[0]=1, grant_valid=1 immediately |
| Single request (req[0]=0, req[1]=1) | grant[1]=1, grant_valid=1 immediately |
| Simultaneous requests, pointer=0 | grant[0]=1, grant_valid=1; pointer→1 on accept |
| Simultaneous requests, pointer=1 | grant[1]=1, grant_valid=1; pointer→0 on accept |
| grant_ready=0 during grant | grant/grant_valid held until grant_ready=1 |
| Request withdrawal during stall | Held grant completes; new requests registered for next |
| Reset during active grant | All outputs cleared; pointer reset to 0 |
| Reset during stall | All outputs cleared; pointer reset to 0 |

---

## Design Constraints

- **No internal architecture prescribed** — the implementer may choose any valid architecture (FSM, combinatorial with registered outputs, etc.)
- **Single clock domain** — all signals synchronous to `clk`
- **Active-low asynchronous reset** — `rst_n`
- **Synthesizable SystemVerilog** — IEEE 1800-2017
- **No vendor-specific primitives** — portable RTL

---

## Verification Considerations (for Phase 2)

The following areas should be verified:
1. **Functional correctness** — all interface behaviors per specification
2. **Fairness** — round-robin alternation under continuous competing requests
3. **Backpressure** — grant holding, request registration during stall, correct pointer update
4. **Reset** — during idle, active grant, and stall conditions
5. **Corner cases** — request changes during stall, simultaneous assertion/withdrawal
6. **Randomized stimulus** — extended sequences with random `req` and `grant_ready` patterns

---

## References

- VLSI Agent Kit skills: `systemverilog-coding`, `fsm-design`, `clean-rtl`
- RTL Designer agent: `rtl-designer`
- Verification Engineer agent: `verification-engineer`