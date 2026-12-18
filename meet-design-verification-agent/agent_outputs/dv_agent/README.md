# 🧪 Design Verification Agent Output

This folder contains the verification agent's reasoning and decision record for the 2-client round-robin arbiter.

## 📄 Main artifact

- [verification_reasoning.md](verification_reasoning.md) — verification architecture, test intent, assertions, coverage strategy, debug approach, risks, and formal-property candidates.

## 🔍 How to review it

1. Start with the [design specification](../../docs/problem_statement/design_specification.md).
2. Inspect the [RTL implementation](../../design/rtl/rr_arbiter.sv).
3. Read the [verification plan](../../verification/verification_plan/verification_plan.md).
4. Compare the reasoning against the actual UVM source in [verification/uvm](../../verification/uvm/).
5. Separate the agent's intended strategy from results produced by tools.

## ⚠️ Execution status

This document records generated verification reasoning. It does not report a completed arbiter simulation. UVM execution, testcase outcomes, assertion runtime results, measured coverage, formal proof, and final sign-off remain pending.

## 🔗 Related

- [Agent outputs overview](../README.md)
- [Verification source overview](../../verification/README.md)
- [Project status](../../results/verification_status.md)
