# 💬 DV Agent Prompt

This folder contains the prompt used to define the Design Verification Agent task for the round-robin arbiter project.

## 📄 Main file

- [Prompt.txt](Prompt.txt) — project context, inputs, verification objectives, expected deliverables, and reporting requirements.

## 🧭 How to use it

1. Read the [design specification](../docs/problem_statement/design_specification.md).
2. Confirm the RTL path and supporting architecture notes.
3. Open the prompt and check that its file paths match the current repository layout.
4. Provide the prompt to the configured verification agent.
5. Review generated code and documentation before treating them as project deliverables.
6. Record tool execution separately; do not describe generated artifacts as passing results.

## ⚠️ Reproducibility note

The prompt documents the requested task. It does not prove that every requested activity executed successfully. In particular, simulation, coverage measurement, formal proof, and regression status must be supported by tool logs and reports.

## 🔗 Related files

- [Design specification](../docs/problem_statement/design_specification.md)
- [Verification plan](../verification/verification_plan/verification_plan.md)
- [DV reasoning output](../agent_outputs/dv_agent/verification_reasoning.md)
- [Project status](../results/verification_status.md)
