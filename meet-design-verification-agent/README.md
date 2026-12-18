# 🧪 Meet the Design Verification AI Agent

### 2-Client Round-Robin Request Arbiter with Backpressure | SystemVerilog + UVM 1.2

This project explores how a specialized AI verification agent can independently analyze an RTL design, translate requirements into a verification strategy, and generate a structured verification environment.

It is the second practical project in this repository. The RTL design and verification work are handled as two separate agent phases: the RTL agent creates the arbiter, and the DV agent receives the specification and RTL as inputs.

> **Important status note:** The UVM source, verification plan, assertions, coverage model, and debugging documentation have been generated. End-to-end simulation has not yet completed because the Vivado/xsim and Verilator integration attempts encountered configuration and compatibility issues. No simulation pass, measured coverage, formal proof, or arbiter bug discovery is claimed in this project at this stage.

---

## 🎯 1. Project Objective

Demonstrate a practical agent-assisted design verification workflow using a compact but meaningful hardware block.

The design is a 2-client round-robin arbiter. Two requesters compete for access to a shared resource. The arbiter selects a requester, presents a grant, and waits for downstream acceptance. Backpressure and changing requests introduce corner cases that require careful verification.

The focus is not just generating testbench code. It is showing how a verification agent can:

- Understand a behavioral specification and RTL implementation.
- Identify requirements, corner cases, and verification risks.
- Build a verification plan with requirement traceability.
- Develop a UVM environment and test scenarios.
- Express protocol expectations using assertions.
- Define functional coverage models.
- Prepare formal properties and waveform-debug strategies.
- Produce structured reasoning and reviewable artifacts.

## 🧩 2. Design Under Verification

**2-client Round-Robin Request Arbiter with Backpressure Support**

| Signal | Direction | Description |
|---|---|---|
| `clk` | Input | Clock |
| `rst_n` | Input | Active-low reset |
| `req[1:0]` | Input | Request from client 0 and client 1 |
| `grant[1:0]` | Output | One-hot grant selection |
| `grant_valid` | Output | Indicates that a grant is being offered |
| `grant_ready` | Input | Indicates downstream acceptance |

The arbiter is expected to provide deterministic arbitration, rotate priority according to accepted transactions, hold a valid grant during backpressure, and respond predictably to reset and request changes.

Read the [complete design specification](docs/problem_statement/design_specification.md) before examining the implementation.

## 🤖 3. Two-Agent Project Flow

```text
                    Behavioral Specification
                              |
                 +------------+------------+
                 |                         |
                 v                         |
          RTL Design Agent                 |
                 |                         |
                 v                         |
           Arbiter RTL                     |
                 |                         |
           Human Review                    |
                 |                         |
                 +------------+------------+
                              |
                              v
                   Design Verification Agent
                              |
          +-------------------+-------------------+
          |                   |                   |
          v                   v                   v
    Verification Plan    UVM Testbench       Assertions &
    & Traceability        & Scoreboard        Coverage Model
          |                   |                   |
          +-------------------+-------------------+
                              |
                              v
                  Tool Execution / Regression
                     (pending completion)
```

The DV agent is not asked to trust the RTL agent's output. It receives the specification and RTL and develops an independent verification approach. Human review remains part of the workflow.

## 📁 4. Repository Structure

```text
meet-design-verification-agent/
├── README.md
├── design/
│   ├── README.md
│   ├── original/rr_arbiter.sv
│   └── rtl/rr_arbiter.sv
├── docs/
│   ├── README.md
│   ├── problem_statement/design_specification.md
│   ├── architecture/architecture_notes.md
│   ├── verification_plan/verification_plan.md
│   └── workflow/agent_workflow.md
├── prompting/
│   ├── README.md
│   └── Prompt.txt
├── agent_outputs/
│   ├── README.md
│   ├── rtl_agent/design_reasoning.md
│   └── dv_agent/verification_reasoning.md
├── verification/
│   ├── README.md
│   ├── uvm/
│   │   ├── rr_arbiter_pkg.sv
│   │   ├── rr_arbiter_if.sv
│   │   ├── rr_arbiter_seq_item.sv
│   │   ├── rr_arbiter_sequencer.sv
│   │   ├── rr_arbiter_driver.sv
│   │   ├── rr_arbiter_monitor.sv
│   │   ├── rr_arbiter_agent.sv
│   │   ├── rr_arbiter_scoreboard.sv
│   │   ├── rr_arbiter_coverage.sv
│   │   ├── rr_arbiter_env.sv
│   │   ├── rr_arbiter_base_test.sv
│   │   ├── rr_arbiter_directed_test.sv
│   │   ├── rr_arbiter_random_test.sv
│   │   └── rr_arbiter_top.sv
│   ├── verification_plan/verification_plan.md
│   └── scripts/run_simulation.tcl
├── scripts/run_simulation.tcl
├── waveform_debugging_example/
│   ├── README.md
│   ├── test_alu_8bit.vcd
│   └── vcd_analysis_summary.txt
└── results/
    └── verification_status.md
```

## 🧠 5. What the DV Agent Produced

### 5.1 Verification planning

The plan maps design requirements to test scenarios, assertions, and coverage goals. It covers:

- Single-client and simultaneous requests.
- Round-robin priority behavior.
- Grant acceptance and backpressure.
- Grant stability while stalled.
- Request assertion and withdrawal during a stall.
- Reset during idle, active grant, and stall conditions.
- Repeated arbitration and extended idle behavior.
- Randomized request and readiness patterns.

See [Verification Plan](verification/verification_plan/verification_plan.md).

### 5.2 UVM environment source

The generated source is organized into recognizable UVM components:

| Component | Responsibility |
|---|---|
| Interface | DUT/testbench connectivity, clocking blocks, assertions |
| Sequence item | Transaction fields and stimulus constraints |
| Sequencer | Supplies transactions to the driver |
| Driver | Drives requests and downstream readiness |
| Monitor | Observes interface activity and publishes transactions |
| Agent | Groups sequencer, driver, and monitor |
| Scoreboard | Compares observed behavior against expected behavior |
| Coverage collector | Samples functional coverage |
| Environment | Integrates verification components |
| Tests | Defines directed and randomized test scenarios |
| Top | Connects DUT, interface, and UVM test |

Browse the [UVM source directory](verification/uvm/).

### 5.3 Assertions and property planning

The interface source includes SystemVerilog assertion code for checks such as:

- One-hot grant behavior.
- Valid grant consistency.
- Grant stability under backpressure.
- Reset behavior.
- Arbitration and fairness-related behavior.
- Unknown-value checks.
- Reachability cover properties.

The verification plan also documents formal-property candidates. These are **written verification artifacts**, not evidence that a formal engine has proven the properties.

### 5.4 Functional coverage model

The coverage source defines covergroups and coverpoints for request patterns, grant behavior, state transitions, arbitration behavior, stalls, and reset scenarios.

Coverage goals in the plan are targets only. Actual percentages require a successful simulation and coverage collection run.

### 5.5 Waveform-debugging methodology

The project documents a systematic debug approach: reproduce a failure, isolate relevant signals, identify the first divergence, form a hypothesis, trace the signal path, and compare expected versus observed behavior.

The included VCD example is an **8-bit ALU waveform-analysis example**, not an arbiter simulation waveform. It is retained as a separate demonstration artifact and must not be interpreted as evidence that the arbiter testbench ran.

## 🛠️ 6. Tools and Environment

| Tool | Intended use | Current status |
|---|---|---|
| Claude Code | Agent runtime and code/document generation | Used |
| VLSI-agkit | VLSI agent definitions and supporting workflows | Used |
| SystemVerilog | RTL and verification source | Generated |
| UVM 1.2 | Testbench architecture and coding | Source generated; execution pending |
| Vivado 2024.2 / xsim | Intended simulation environment | Integration/configuration issue unresolved |
| Verilator | Alternative simulator investigated | UVM compatibility/configuration issue unresolved |
| Waveform viewer | Inspect simulator-generated traces | No arbiter trace available yet |

## ⚠️ 7. Verification Status — Read Before Interpreting the Artifacts

| Activity | Status | What this means |
|---|---|---|
| Design specification | Complete | Behavioral requirements documented |
| Arbiter RTL | Available | RTL source is present |
| Verification planning | Complete | Scenarios and traceability are documented |
| UVM coding | Complete as source deliverable | Components and test classes are present; execution not established |
| Assertions | Complete as source deliverable | Properties are written; runtime results pending |
| Functional coverage model | Complete as source deliverable | Coverage model is written; measured coverage pending |
| Formal property planning | Complete | Candidate properties and assumptions are documented; proof pending |
| Waveform-debug methodology | Complete | Debug process documented; arbiter waveform evidence pending |
| Simulation execution | **Pending** | Tool integration/configuration has not produced a completed run |
| Testcase results | **Pending** | No passing/failing regression result is claimed |
| Functional/code coverage results | **Pending** | No percentages are reported |
| Final verification sign-off | **Pending** | Cannot be issued without execution evidence |

### Why simulation is pending

Attempts were made to connect the agent workflow with Vivado/xsim and Verilator. Configuration and compatibility issues prevented completion of the simulation flow. The issue is being treated as a separate tool-integration task rather than hiding it or presenting generated code as executed verification.

The next iteration will focus on establishing a minimal reproducible simulator setup, compiling the DUT independently, then bringing up a small testbench before attempting the complete UVM environment.

See [Verification Status and Next Steps](results/verification_status.md).

## 🚀 8. How to Explore the Project

1. Read the [design specification](docs/problem_statement/design_specification.md).
2. Review the [RTL architecture notes](docs/architecture/architecture_notes.md).
3. Inspect the [arbiter RTL](design/rtl/rr_arbiter.sv).
4. Read the [agent workflow](docs/workflow/agent_workflow.md).
5. Review the [DV agent reasoning](agent_outputs/dv_agent/verification_reasoning.md).
6. Read the [verification plan](verification/verification_plan/verification_plan.md).
7. Browse the [UVM source files](verification/uvm/).
8. Check the [current execution status](results/verification_status.md).

The Tcl scripts are retained as work-in-progress automation artifacts. They should not be treated as validated run instructions until the simulator setup and command-line flow have been confirmed.

## 📚 9. Key Documents

| Document | Why read it |
|---|---|
| [Design Specification](docs/problem_statement/design_specification.md) | Defines externally observable behavior |
| [Architecture Notes](docs/architecture/architecture_notes.md) | Explains the RTL structure |
| [Verification Plan](verification/verification_plan/verification_plan.md) | Maps requirements to verification scenarios |
| [Agent Workflow](docs/workflow/agent_workflow.md) | Explains the two-agent process |
| [DV Reasoning](agent_outputs/dv_agent/verification_reasoning.md) | Captures verification decisions and risk analysis |
| [UVM README](verification/README.md) | Explains the testbench source tree |
| [Verification Status](results/verification_status.md) | Separates completed artifacts from pending execution |

## 🙏 Acknowledgement

This project uses [VLSI-agkit](https://github.com/KishoreDamam/VLSI-agkit), created by [Kishore Damam](https://github.com/KishoreDamam). Credit for the agent kit and its underlying work belongs to its original author.

---

**Project principle:** generated code is not the same as executed verification. Every pass, failure, coverage percentage, and sign-off claim must be backed by actual tool evidence.
