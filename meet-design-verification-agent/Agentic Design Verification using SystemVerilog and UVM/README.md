# 🧪 DV Agent Project 2 — SystemVerilog + UVM Verification Artifacts

**2-Client Round-Robin Arbiter with Backpressure | UVM 1.2 | SVA | Functional Coverage**

This project explores how a Design Verification Agent can plan and develop a structured verification environment for a small arbitration block. It is intentionally separate from the plain SystemVerilog ALU simulation and the VCD waveform-debugging exercise.

> **Status:** Verification planning and source artifacts are complete. Simulation integration with Vivado/xsim and Verilator remains unresolved. This repository does not claim a successful UVM regression, measured coverage closure, executed assertions, or formal proof.

## 🎯 Design Under Verification

A two-client round-robin request arbiter with downstream backpressure. The interface includes clock/reset, two request inputs, one-hot grant output, grant-valid and downstream-ready behavior. See the detailed [design specification](docs/problem_statement/design_specification.md) and RTL under [design/](design/).

Verification concerns include:
- Arbitration for either individual request and simultaneous requests
- Round-robin priority updates and fairness intent
- One-hot/valid grant behavior
- Grant stability while downstream is not ready
- Reset behavior in idle, grant and stall scenarios
- Request withdrawal/change during a stall
- Repeated transactions, random stimulus and stress scenarios
- No unintended duplicate acceptance or starvation

## 🧠 Agent Workflow and Deliverables

The DV agent's work is organized around a verification-first process:

1. Read the specification and design interface.
2. Identify requirements, corner cases and observable outcomes.
3. Develop architecture and a verification plan/traceability approach.
4. Build UVM transaction, sequencer, driver, monitor, agent, environment and test structure.
5. Develop directed and constrained/random test scenarios.
6. Create scoreboard/reference-model checking.
7. Plan and implement assertion/property checks and functional coverage model.
8. Document verification reasoning, workflow and intended tool execution.
9. Attempt simulator integration; record the unresolved compatibility/configuration issue honestly.

The project includes UVM source files, test classes, interface/top, verification plan, design and architecture notes, agent outputs, prompts, scripts, screenshots and status documentation.

## 📁 Navigation

- [design/README.md](design/README.md) — DUT source and design-file notes
- [docs/README.md](docs/README.md) — specifications, architecture, plan and workflow documentation
- [docs/problem_statement/design_specification.md](docs/problem_statement/design_specification.md) — design requirements
- [docs/architecture/architecture_notes.md](docs/architecture/architecture_notes.md) — design/verification context
- [docs/verification_plan/verification_plan.md](docs/verification_plan/verification_plan.md) — scenarios, checks and coverage goals
- [docs/workflow/agent_workflow.md](docs/workflow/agent_workflow.md) — agent phases and workflow
- [verification/README.md](verification/README.md) — testbench architecture and file guide
- [verification/uvm_tb/](verification/uvm_tb/) — UVM source components, tests and top
- [verification/verification_plan/verification_plan.md](verification/verification_plan/verification_plan.md) — plan copy/reference in verification area
- [verification/scripts/run_simulation.tcl](verification/scripts/run_simulation.tcl) — intended Vivado/xsim script
- [verification/uvm_tb/simulate_verilator.sh](verification/uvm_tb/simulate_verilator.sh) — experimental Verilator route
- [agent_outputs/README.md](agent_outputs/README.md) — agent-generated outputs
- [agent_outputs/dv_agent/verification_reasoning.md](agent_outputs/dv_agent/verification_reasoning.md) — DV agent reasoning
- [agent_outputs/rtl_agent/design_reasoning.md](agent_outputs/rtl_agent/design_reasoning.md) — RTL/design reasoning
- [prompting/Prompt.txt](prompting/Prompt.txt) — agent task prompt
- [screenshots/](screenshots/) — workflow and source-generation snapshots

## 🏗️ UVM Verification Architecture and Agent Mindflow

### UVM testbench architecture

```mermaid
flowchart TB
    T[Test / Sequence] --> SQ[Sequencer]
    SQ --> DR[Driver]
    DR --> IF[Arbiter Interface]
    IF --> DUT[2-Client Round-Robin Arbiter]
    DUT --> IF
    IF --> MON[Monitor]
    MON --> AP[Observed Transaction / Analysis Port]
    AP --> SB[Scoreboard / Reference Model]
    AP --> FC[Functional Coverage Model]
    DUT --> AS[Assertions / Protocol Checks]
    SB --> RES[Expected checks and result reporting]
    FC --> COV[Coverage goals / bins]
```

The testbench is designed to drive requests and ready/backpressure, observe accepted grants, compare behavior against a reference model, and collect coverage samples. Assertions and coverage are verification components in the source/planning artifacts; their successful execution and coverage closure have not yet been demonstrated.

### DV Agent mindflow

```mermaid
flowchart TD
    A[Read arbiter specification and RTL] --> B[Extract requirements and corner cases]
    B --> C[Create verification plan and traceability]
    C --> D[Design UVM components and transaction flow]
    D --> E[Write sequences, directed and random tests]
    E --> F[Add scoreboard, assertions and coverage model]
    F --> G[Review source and simulator compatibility]
    G --> H[Attempt compile / simulation integration]
    H --> I{Successful run demonstrated?}
    I -->|No: current status| J[Record blockers; no PASS or coverage closure claim]
    I -->|Yes in future| K[Analyze logs, failures and coverage]
    J --> L[Human review and next iteration]
    K --> L
```

This diagram describes the planned UVM verification architecture and agent workflow. The current project status remains **source and planning artifacts complete; Vivado/xsim and Verilator end-to-end simulation unresolved**.

## ⚠️ Simulator Status

The UVM environment has been written and adapted in attempts to use Vivado/xsim and Verilator, but neither simulator flow has been demonstrated as a successful end-to-end run in this project.

Consequently:
- Test classes and test scenarios are source artifacts, not proven passing results.
- Coverage is a model/plan until collected by a successful simulator run.
- Assertions are authored/planned checks, not evidence of executed assertion results.
- Formal-property planning is not a formal proof.
- The separate ALU VCD in the waveform-debugging project is not an arbiter waveform.

This limitation is being worked on and will be covered in future simulator-integration work. Do not represent the current project as fully simulated or verified.

## 🔍 Reviewing the Work

Start with the specification and verification plan, then follow the UVM component connections and tests. Check that the scoreboard expectations match the stated arbiter behavior, test stimulus drives legal scenarios, and assertions/coverage map back to requirements. Source presence does not guarantee compile compatibility or correctness; simulator validation remains a separate milestone.

## 🛠️ Reproduction

The included Vivado Tcl and experimental Verilator scripts are retained as work-in-progress routes. Inspect the scripts and tool/library versions before running. A successful setup must be recorded with real compile/run output and test summaries; no guaranteed one-command pass is currently documented.


## 📖 Related Newsletter

[Read the LinkedIn newsletter: Meet Design Verification AI Agent](https://www.linkedin.com/pulse/meet-design-verification-ai-agent-engineer-dutt-panchal-afw6f)

## 🙏 Credits

Created as an independent experiment using [VLSI-agkit](https://github.com/KishoreDamam/VLSI-agkit) by [Kishore Damam](https://github.com/KishoreDamam) and [Claude Code](https://docs.anthropic.com/en/docs/claude-code).
