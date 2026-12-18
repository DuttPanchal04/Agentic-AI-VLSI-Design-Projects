# 🧠 Agent Outputs and Engineering Reasoning

This directory stores the reasoning documents associated with the two-agent arbiter workflow. These documents explain design and verification decisions and provide context for reviewing the generated source.

## 📁 Structure

```text
agent_outputs/
├── README.md
├── rtl_agent/
│   └── design_reasoning.md
└── dv_agent/
    └── verification_reasoning.md
```

## 🤖 RTL Design Agent

**File:** [design_reasoning.md](rtl_agent/design_reasoning.md)

Captures the RTL agent's design approach, architecture decisions, state-machine rationale, arbitration pointer behavior, reset and backpressure considerations, and design-review notes.

The RTL reasoning is included as a handoff artifact for the DV phase. It is not a substitute for reading the specification or RTL.

## 🧪 Design Verification Agent

**File:** [verification_reasoning.md](dv_agent/verification_reasoning.md)

Captures the verification agent's intended approach, including:

- UVM environment structure.
- Transaction and stimulus strategy.
- Driver, monitor, and scoreboard responsibilities.
- Directed and randomized test intent.
- Assertion and cover-property strategy.
- Functional coverage model.
- Waveform-debug methodology.
- Risk analysis and formal-property candidates.

The document describes generated verification strategy and source artifacts. It must not be interpreted as a report of completed simulation, measured coverage, or formal proof.

## 🔄 How to Review the Agent Handoff

1. Read the design specification.
2. Inspect the RTL and architecture notes.
3. Read the RTL agent reasoning.
4. Independently inspect the DV agent reasoning.
5. Compare verification objectives against the actual testbench source.
6. Record human review findings separately from tool execution results.

## ⚠️ Important

Agent reasoning is useful for traceability, but it is not automatically correct. Review assumptions, check that the source matches the documented intent, and update the reasoning document when implementation changes.

## 🔗 Related Documents

- [Design specification](../docs/problem_statement/design_specification.md)
- [RTL source](../design/rtl/rr_arbiter.sv)
- [UVM verification source](../verification/README.md)
- [Verification plan](../verification/verification_plan/verification_plan.md)
- [Current project status](../results/verification_status.md)
