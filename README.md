# Agentic AI in VLSI Design — Practical Projects

> Exploring how AI agents can participate in real semiconductor design workflows through hands-on, reproducible engineering projects.

This repository is a growing collection of practical experiments focused on **Agentic AI for VLSI and semiconductor design**. Each project explores a specific engineering role or workflow, documents how an AI agent approaches the task, and preserves the design artifacts and execution evidence.

The goal is to move beyond theory and understand what AI agents can—and cannot—do in real hardware-design workflows.

## 🚀 What this repository contains

The repository will grow project by project. Each project focuses on a specific VLSI design activity and may include:

- Problem statements and design specifications.
- Prompts and practical execution steps.
- Architecture diagrams and design notes.
- RTL or other engineering source files.
- Agent-generated outputs and review reports.
- Screenshots and execution evidence.
- Tool information, observations, limitations, and results.

Projects are organized independently so that each experiment can be explored without navigating unrelated work.

## 🧩 Projects

### 01 — Meet the RTL Design Engineer Agent

**Design task:** AXI4-Lite slave peripheral using SystemVerilog.

A practical exploration of an AI-assisted RTL design workflow, from understanding a hardware specification to architecture planning, RTL generation, and code review.

**What it includes:**
- AXI4-Lite slave peripheral with a 32-bit address and data interface.
- Memory-mapped `CTRL_REG` and `STATUS_REG`.
- Read and write control using separate FSMs.
- SystemVerilog RTL source.
- Architecture notes and FSM descriptions.
- Design prompt, review report, and execution summary.

📂 **[Open the RTL Design Agent project](./meet-rtl-designer-agent/README.md)**

## 🛠️ Tools and technologies

The tools may vary between projects. The current RTL design project uses or references:

- **SystemVerilog** — RTL implementation.
- **Claude Code** — agent-assisted practical execution.
- **VLSI-agkit** — reusable agent skills and workflows.
- **Verilator / Icarus Verilog** — RTL checks documented in the project.
- **GTKWave** — waveform viewing when applicable.

Refer to each project's README for its actual setup, tool versions, and execution details.

## 🧭 How to explore a project

1. Open the project's folder.
2. Read its README and problem statement.
3. Review the prompt used for the practical.
4. Explore the architecture and source files.
5. Check the review report and execution summary.
6. Use the documented setup and limitations when reproducing the work.

**Note:** Generated RTL, code review, compilation, simulation, and functional verification are different stages. A successful result at one stage should not be treated as proof of the next.

## 🎯 Project goals

- Explore practical applications of agentic AI across VLSI design.
- Understand how AI agents interpret specifications and produce engineering artifacts.
- Compare traditional engineering workflows with agent-assisted workflows.
- Evaluate outputs using tools and engineering judgment.
- Document limitations, errors, corrections, and lessons learned.
- Build a reproducible learning and reference collection for the semiconductor community.

## 🙌 Acknowledgements

The practical workflows in this repository use **[VLSI-agkit](https://github.com/KishoreDamam/VLSI-agkit)**, created by **[Kishore Damam](https://github.com/KishoreDamam)**.

The kit provides the VLSI-focused agent capabilities and workflow foundation used in these experiments. Credit for the agent kit and its underlying work belongs to its original author. This repository documents my own practical explorations and project-specific outputs using that kit.

## 📌 Scope and disclaimer

This is a personal learning and experimentation repository. The projects are intended for educational exploration and should not be considered production-ready semiconductor IP or a substitute for established design, verification, and sign-off processes.

Results and capabilities are documented project by project. Not every experiment will involve the same tools or stages of the design flow.

## 📬 Follow the project

More practical explorations covering additional VLSI design roles and workflows will be added over time. Check back as the repository expands.

---

<p align="center">
  <b>Learning Agentic AI by building and evaluating real VLSI design workflows.</b>
</p>
