# Documentation Directory

## Overview
All project documentation organized by phase: **Problem Statement → Architecture → Verification Plan → Agent Workflow**.

---

## Document Index

| Document | Phase | Description | Read Order |
|----------|-------|-------------|------------|
| [Design Specification](problem_statement/design_specification.md) | 1️⃣ Spec | Complete interface & behavioral requirements | **1** |
| [Architecture Notes](architecture/architecture_notes.md) | 2️⃣ Design | Block diagram, FSM, design decisions, timing | **2** |
| [Verification Plan](verification_plan/verification_plan.md) | 3️⃣ Verify | Test matrix, SVA, coverage targets, schedule | **3** |
| [Agent Workflow](workflow/agent_workflow.md) | 4️⃣ Process | How AI agents collaborated step-by-step | **4** |

---

## Quick Reference

### Design Specification (`problem_statement/design_specification.md`)
- **Interface table**: All signals with direction, width, description
- **6 Behavioral Requirements**: Basic arbitration, round-robin fairness, backpressure, request changes, reset, idle
- **Observable behavior summary**: 8 scenarios with expected outputs
- **Design constraints**: Single clock, async reset, synthesizable SV, no vendor primitives
- **Verification considerations**: 6 areas for Phase 2

### Architecture Notes (`architecture/architecture_notes.md`)
- **Block diagram**: Signal flow from req → capture → FSM → RR pointer → outputs
- **FSM state diagram**: 3 states (IDLE, GRANT_0, GRANT_1) with transitions
- **State transition table**: Current state, condition, next state, actions
- **7 Key design decisions**: Three-process FSM, one-hot encoding, RR pointer, backpressure, reset, output registration, coding style
- **3 Timing diagrams**: Single request, simultaneous with backpressure, withdrawal during stall
- **Verification considerations table**: 8 architecture-level checks
- **Synthesis notes**: FF count, critical path, max frequency, portability

### Verification Plan (`verification_plan/verification_plan.md`)
- **Requirement traceability matrix**: 49 rows mapping spec → test type → test cases → assertions → coverage
- **15 Directed tests**: Table with descriptions and key scenarios
- **5 Randomized test classes**: Sequences, focus, transaction counts
- **8 Corner cases**: Explicitly listed with test coverage
- **26 SVA assertions**: 10 safety + 1 liveness + 16 cover properties
- **11 Functional covergroups**: All coverpoints, crosses, targets
- **Code coverage targets**: Line/branch/toggle/FSM/assertion = 100%
- **Formal verification scope**: 6 properties for formal proof, 3 assumptions
- **Testbench architecture diagram**: DUT + UVM Env + Assertions
- **Regression modes**: Smoke (30s), Nightly (2hr), Full (8hr), Coverage-driven
- **Risk assessment**: 7 risks with likelihood/impact/mitigation
- **Deliverables checklist**: 14 items with completion status
- **Schedule**: 7 milestones over 5 days

### Agent Workflow (`workflow/agent_workflow.md`)
- **Prerequisites**: VLSI Agent Kit, Claude Code, skills
- **Phase 0**: Setup (install kit, configure agents)
- **Phase 1**: RTL Design Agent (spec → RTL + arch notes + reasoning)
- **Phase 2**: Verification Agent (RTL + spec → UVM TB + plan + reasoning)
- **Phase 3**: Integration & Simulation (run tests, coverage, debug)
- **Phase 4**: Sign-off (checklist, regression, documentation)
- **Agent communication patterns**: Shared context via docs, reasoning docs as handoff
- **Tools & commands**: `vlsi-agkit`, `make verify`, Vivado xsim

---

## Directory Structure

```
docs/
├── README.md                          ← THIS FILE
├── architecture/
│   └── architecture_notes.md          ← Block diagram, FSM, design rationale
├── problem_statement/
│   └── design_specification.md        ← Complete behavioral specification
├── verification_plan/
│   └── verification_plan.md           ← Test matrix, SVA, coverage, schedule
├── workflow/
│   └── agent_workflow.md              ← Step-by-step AI agent collaboration
├── bug_analysis/                      ← (Empty - for future bug reports)
├── screenshots/                       ← (Empty - for waveform screenshots)
└── verification_summary/              ← (Empty - for final sign-off report)
```

---

## How to Use This Documentation

### For Beginners (Start Here)
1. Read **Design Specification** to understand WHAT the DUT does
2. Read **Architecture Notes** to understand HOW it's implemented
3. Read **Verification Plan** to understand HOW it's verified
4. Read **Agent Workflow** to understand the AI-driven process

### For RTL Designers
- Focus on: Architecture Notes (design decisions), Design Specification (requirements)
- Reference: `design/rtl/rr_arbiter.sv` for implementation

### For Verification Engineers
- Focus on: Verification Plan (test matrix, coverage), UVM testbench in `verification/uvm/`
- Reference: `agent_outputs/dv_agent/verification_reasoning.md` for strategy

### For AI-Agent Curious
- Focus on: Agent Workflow (step-by-step), both agent reasoning docs
- Shows practical AI-agent-driven VLSI flow

---

## Document Maintenance

| Document | Updated By | When |
|----------|------------|------|
| Design Specification | Human (spec owner) | Before design starts |
| Architecture Notes | RTL Agent + Human review | After RTL complete |
| Verification Plan | DV Agent + Human review | Before verification starts |
| Agent Workflow | Project lead | After project complete |

---

## Related Files

| File | Location | Purpose |
|------|----------|---------|
| RTL Design Reasoning | `../agent_outputs/rtl_agent/design_reasoning.md` | AI agent's design decisions |
| DV Reasoning | `../agent_outputs/dv_agent/verification_reasoning.md` | AI agent's verification strategy |
| Main Project README | `../README.md` | Project overview, quick start |
| Design README | `../design/README.md` | RTL details, coding style |
| Verification README | `../verification/README.md` | UVM testbench details |