# 🤖 Agentic AI for VLSI Design Projects

A practical portfolio exploring how specialized AI agents can support semiconductor design workflows — from RTL development to design verification.

This repository currently contains two hands-on projects:

1. **Meet the RTL Designer Agent** — an AXI4-Lite slave peripheral design exercise.
2. **Meet the Design Verification Agent** — an independent verification exercise for a 2-client round-robin arbiter with backpressure.

The projects use [VLSI-agkit](https://github.com/KishoreDamam/VLSI-agkit) with [Claude Code](https://docs.anthropic.com/en/docs/claude-code). The aim is not to claim that AI replaces design or verification engineers. It is to examine how role-specific agents can contribute to engineering tasks, produce reviewable artifacts, and work under human supervision.

---

## 🧭 Start Here

| Project | Focus | Project status |
|---|---|---|
| [🤖 RTL Designer Agent](meet-rtl-designer-agent/README.md) | AXI4-Lite slave RTL, architecture, design review | RTL project documentation and implementation are complete |
| [🧪 Design Verification Agent](meet-design-verification-agent/README.md) | Round-robin arbiter verification planning, UVM coding, assertions, coverage architecture, waveform-debug workflow | Verification artifacts are generated and documented; simulation execution and measured coverage remain pending |

**Recommended reading order:** start with the RTL project, then explore the DV project to see how a separate agent approaches verification of a different design.

## 🗂️ Repository Layout

```text
Agentic-AI-VLSI-Design-Projects/
├── README.md
├── meet-rtl-designer-agent/
│   ├── README.md
│   ├── problem-statement/
│   ├── prompts/
│   ├── architecture/
│   ├── rtl/
│   ├── review/
│   ├── results/
│   └── screenshots/
└── meet-design-verification-agent/
    ├── README.md
    ├── design/
    ├── docs/
    ├── prompting/
    ├── agent_outputs/
    ├── verification/
    ├── scripts/
    ├── waveform_debugging_example/
    └── results/
```

Each project has its own README with its problem statement, workflow, files, reproduction guidance, and status. Follow the links below for detailed documentation.

## 🧪 Project 1 — Meet the RTL Designer Agent

**Design:** 32-bit AXI4-Lite slave peripheral with a control register and a read-only status register.

The project demonstrates how an RTL-focused agent can interpret a specification, develop an architecture, generate synthesizable SystemVerilog, and produce design documentation and a review report.

- [Project guide and implementation details](meet-rtl-designer-agent/README.md)
- [AXI4-Lite specification](meet-rtl-designer-agent/problem-statement/axi4_lite_specification.md)
- [RTL source](meet-rtl-designer-agent/rtl/axi4_lite_slave.sv)
- [Architecture notes](meet-rtl-designer-agent/architecture/architecture_notes.md)
- [RTL review report](meet-rtl-designer-agent/review/rtl_review_report.md)

## 🔬 Project 2 — Meet the Design Verification Agent

**Design under verification:** 2-client round-robin request arbiter with backpressure.

The RTL and DV phases are intentionally separate. The RTL implementation is treated as the design input; the verification agent receives the specification and RTL and develops an independent verification approach.

The DV deliverables include:

- Verification planning and requirement traceability.
- UVM 1.2 testbench source and component architecture.
- Directed and constrained-random test classes.
- Scoreboard and reference-model implementation.
- SystemVerilog assertions and cover properties.
- Functional coverage model and coverage objectives.
- Formal-property planning and waveform-debug methodology.
- Agent reasoning and workflow documentation.

### ⚠️ Current DV execution status

The UVM and verification source files have been generated and reviewed as project artifacts. However, the simulation flow has **not yet completed successfully**. Attempts to connect Claude Code with Vivado/xsim and Verilator encountered tool configuration and compatibility issues.

Therefore, this repository does **not** claim:
- Passing directed or randomized test results.
- Measured functional or code coverage percentages.
- Successful assertion execution.
- Completed formal proofs.
- An arbiter simulation waveform or a confirmed DUT bug found by simulation.

The testbench, assertions, coverage model, and plans are available for inspection. Running them and collecting genuine tool output is a follow-up task. The simulator integration and automation work will be covered in a future project/update.

See the [DV project README](meet-design-verification-agent/README.md) and [verification status](meet-design-verification-agent/results/verification_status.md) for details.

## 🧰 Tools and Technologies

| Tool / technology | Role in the projects |
|---|---|
| Claude Code | Agent runtime and engineering workflow interface |
| VLSI-agkit | Specialized VLSI agent and skill definitions |
| SystemVerilog | RTL and verification language |
| UVM 1.2 | Verification environment source architecture |
| SVA | Protocol and design-property checks |
| Vivado 2024.2 / xsim | Intended simulation environment for the DV project; execution remains pending |
| Verilator | Evaluated as an alternative simulation route; UVM compatibility/configuration remains unresolved |

Tool availability and successful execution are different things. A tool listed here is not automatically evidence that a particular project run passed.

## 🔁 How to Explore or Reproduce the Work

1. Clone the repository.
2. Open the project-specific README.
3. Read the design specification before inspecting the generated implementation.
4. Review the agent prompt and reasoning output to understand the task context.
5. Inspect the generated RTL or verification source.
6. Reproduce tool checks only after confirming the required simulator, UVM library, compile options, and project paths.
7. Record exact commands, tool versions, logs, and results. Do not convert planned checks into claimed results.

```bash
git clone https://github.com/DuttPanchal04/Agentic-AI-VLSI-Design-Projects.git
cd Agentic-AI-VLSI-Design-Projects
```

## 🧑‍💻 Engineering Principles

- **Specification first:** requirements should be understandable before code generation.
- **Independent verification:** the DV agent should challenge the RTL rather than assume it is correct.
- **Human review:** agent-generated code and reasoning require engineering review.
- **Evidence over claims:** distinguish generated, compiled, executed, and passed artifacts.
- **Reproducibility:** preserve prompts, source files, tool versions, scripts, and logs.
- **Transparent limitations:** document incomplete tool integration and pending validation.

## 🙏 Acknowledgements

The agentic VLSI workflow is built using [VLSI-agkit](https://github.com/KishoreDamam/VLSI-agkit), created by [Kishore Damam](https://github.com/KishoreDamam). Thanks to Kishore for making the agent kit and its VLSI-focused workflows available to the community.

This repository is an independent learning and demonstration project. The underlying agent kit remains the work of its original author.

## 📚 References

- [VLSI-agkit — GitHub](https://github.com/KishoreDamam/VLSI-agkit)
- [Claude Code documentation](https://docs.anthropic.com/en/docs/claude-code)
- [IEEE SystemVerilog standard overview](https://standards.ieee.org/ieee/1800/7743/)
- [Accellera UVM resources](https://www.accellera.org/downloads/standards/uvm)

---

⭐ If this project is useful, feel free to explore the source, open an issue, or share suggestions. More AI-assisted VLSI and EDA experiments will be added over time.
