# 📚 Project Documentation

This directory contains the specification, architecture notes, verification plan, and agent workflow for the 2-client round-robin arbiter project.

## 🧭 Recommended Reading Order

| Order | Document | Purpose |
|---|---|---|
| 1 | [Design specification](problem_statement/design_specification.md) | Defines the required external behavior |
| 2 | [Architecture notes](architecture/architecture_notes.md) | Explains the RTL implementation |
| 3 | [Verification plan](verification_plan/verification_plan.md) | Maps requirements to tests, properties, and coverage |
| 4 | [Agent workflow](workflow/agent_workflow.md) | Describes the RTL-agent and DV-agent phases |

## 📂 Directory Map

```text
docs/
├── README.md
├── problem_statement/
│   └── design_specification.md
├── architecture/
│   └── architecture_notes.md
├── verification_plan/
│   └── verification_plan.md
└── workflow/
    └── agent_workflow.md
```

## 📌 What Each Document Contains

### 1. Design Specification
The interface, reset expectations, arbitration behavior, backpressure behavior, request changes, and observable requirements. Treat this as the behavioral contract for both design and verification.

### 2. Architecture Notes
The block-level view, FSM description, state transitions, and implementation decisions used in the current RTL. These notes describe the implementation; they do not replace the specification.

### 3. Verification Plan
The requirement traceability matrix, directed and randomized test intent, assertion list, functional coverage model, formal-property candidates, and risk assessment.

**Status:** the plan and source definitions are complete as documentation deliverables. Test execution, measured coverage, and formal proof remain pending because the simulator flow has not completed.

### 4. Agent Workflow
The sequence of work across the RTL Design Agent and Design Verification Agent, including inputs, outputs, human review, and the current tool-integration limitation.

## ⚠️ Evidence and Status Convention

Use these terms consistently throughout the repository:

- **Generated:** produced as a source or documentation artifact.
- **Reviewed:** inspected by a human or agent; state the scope of review.
- **Compiled:** accepted by a specified tool and version.
- **Executed:** actually run with recorded command and inputs.
- **Passed:** completed with a passing result in recorded tool output.
- **Measured:** derived from a generated report, such as coverage.
- **Proven:** formally discharged by a formal engine.

A plan or generated testbench is not a simulation result. A property declaration is not a formal proof. A coverage model is not a coverage percentage.

## 🔗 Related Files

- [Main project guide](../README.md)
- [Design RTL](../design/rtl/rr_arbiter.sv)
- [Verification source](../verification/README.md)
- [Agent reasoning outputs](../agent_outputs/README.md)
- [Current execution status](../results/verification_status.md)
