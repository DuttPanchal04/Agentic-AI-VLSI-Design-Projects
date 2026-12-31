# Experiment Prompts

The prompt files preserve the instructions used to conduct this experiment with Claude Code and VLSI-agkit.

- [Main master prompt](main_master_prompt): original project setup, skill discovery, RTL generation, validation, synthesis, STA, and initial timing-driven optimization.
- [Iteration-2 prompt](iteration_2_prompt): asks the agent to independently inspect new timing feedback and evaluate multiple candidate RTL restructurings under fixed requirements.
- [SKY130 Liberty setup prompt](skywater_sky130_liberty_library_installation_prompt): library acquisition and integration guidance.

These are experiment records. Review them before re-running; prompts alone do not guarantee that tools executed or results reproduced.