# 🤖 Meet the RTL Designer Agent

**32-bit AXI4-Lite Slave Peripheral | SystemVerilog | Claude Code + VLSI-agkit**

This project explores how an RTL-focused AI agent can work through a small but realistic digital-design task: interpret a protocol-oriented specification, plan an architecture, write synthesizable RTL, and produce reviewable engineering documentation.

## 🎯 Design Problem

Implement a 32-bit AXI4-Lite slave peripheral with two memory-mapped registers:

- **CTRL_REG — 0x00:** 32-bit read/write control register.
- **STATUS_REG — 0x04:** read-only status register returning the specified constant value.
- Implement the AXI4-Lite write-address, write-data, write-response, read-address and read-data channels.
- Respect VALID/READY handshakes and the behavior defined in the project specification.
- Keep the implementation synthesizable and document design assumptions.

The full requirements are in [axi4_lite_specification.md](problem-statement/axi4_lite_specification.md). Treat that specification as the source of truth for exact behavior.

## 🧠 Agent Workflow

The RTL Designer Agent is used as an engineering assistant through stages:

1. **Understand requirements** — extract interface, register map, reset and protocol expectations.
2. **Plan architecture** — identify control/data paths and read/write FSM behavior.
3. **Generate RTL** — implement the peripheral in SystemVerilog with clear state and handshake logic.
4. **Review the result** — inspect protocol handling, synthesizability, reset behavior, register access and maintainability.
5. **Document decisions** — preserve architecture notes, prompt, execution summary and review findings for human evaluation.

The workflow uses VLSI-agkit skills such as SystemVerilog coding, FSM design, AXI protocol guidance and RTL cleanup. Skills support the agent; they do not replace a specification or independent review.

## 📁 Contents

| Path | Purpose |
|---|---|
| [problem-statement/](problem-statement/) | AXI4-Lite peripheral requirements |
| [prompts/rtl_design_prompt.md](prompts/rtl_design_prompt.md) | Task prompt used for the agent |
| [architecture/architecture_notes.md](architecture/architecture_notes.md) | Architecture and implementation rationale |
| [architecture/block_diagram.txt](architecture/block_diagram.txt) | Block-level structure |
| [architecture/read_fsm.txt](architecture/read_fsm.txt) | Read-side FSM notes |
| [architecture/write_fsm.txt](architecture/write_fsm.txt) | Write-side FSM notes |
| [rtl/axi4_lite_slave.sv](rtl/axi4_lite_slave.sv) | Generated RTL implementation |
| [review/rtl_review_report.md](review/rtl_review_report.md) | Design review and findings |
| [results/execution_summary.md](results/execution_summary.md) | Agent workflow and outcome record |
| [screenshots/](screenshots/) | Visual evidence from the workflow |

## 🏗️ Architecture and Agent Mindflow

### AXI4-Lite Slave Peripheral Architecture

The peripheral has separate write and read paths. Both paths access the same register bank, but each follows its own AXI4-Lite handshakes.

**Write path**

1. The AXI4-Lite master sends the write address on the **AW channel** and write data/byte strobes on the **W channel**. These handshakes can happen independently.
2. The **Write Control FSM** tracks which channel transfers have been accepted. It waits until both the address and data are available before updating a register.
3. The **Register File** decodes the address and applies the write to **CTRL_REG (0x00)** using the accepted byte strobes. **STATUS_REG (0x04)** is read-only and must not be changed by a write.
4. After handling the write, the peripheral returns a write response on the **B channel**. The response remains valid until the master accepts it with READY.

**Read path**

1. The master presents a read address on the **AR channel**.
2. The **Read Control FSM** accepts the address, decodes it and selects the corresponding register value from the Register File.
3. The peripheral presents the data and response on the **R channel**. It holds them stable while waiting for the master’s READY handshake to complete.
4. The register map defines **CTRL_REG (0x00)** as read/write and **STATUS_REG (0x04)** as read-only with the specified constant value.

**Block-level view**

```text
                         AXI4-Lite Master
                          /            \
                 Write channels      Read channels
                  AW + W                 AR
                     |                    |
              Write Control FSM     Read Control FSM
                     |                    |
                     +------ Register File ------+
                            |             |
                       CTRL_REG       STATUS_REG
                       0x00 R/W        0x04 R/O
                     |                    |
                 B response          R data/response
                     \                    /
                       AXI4-Lite Master
```

### RTL Designer Agent Mindflow

The agent’s workflow can be read as a simple engineering sequence:

### RTL Designer Agent mindflow

```mermaid
flowchart TD
    A[AXI4-Lite spec + register map] --> B[Extract interface, reset and protocol rules]
    B --> C[Plan register file and read/write FSMs]
    C --> D[Generate synthesizable SystemVerilog RTL]
    D --> E[Review handshakes, strobes, responses and reset]
    E --> F[Lint / compile with available tools]
    F --> G[Inspect findings and correct source if needed]
    G --> E
    E --> H[Document RTL, review and execution evidence]
    H --> I[Human review]
```

The agent is an implementation assistant—not a substitute for protocol expertise or independent verification. RTL presence, lint/compile results and passing simulation are distinct claims; consult the saved reports for the evidence actually available.

- **Specification →** understand interface signals, register map, reset requirements and protocol rules.
- **Architecture →** plan the register bank and separate read/write control FSMs.
- **RTL generation →** write synthesizable SystemVerilog from the approved requirements and architecture.
- **Review →** inspect handshake behavior, byte strobes, register permissions, reset and response handling.
- **Tool checks →** run available lint/compile checks and inspect the actual logs.
- **Iteration →** fix confirmed issues and repeat relevant checks.
- **Documentation →** save the prompt, architecture notes, review report and execution evidence.
- **Human review →** validate design intent and results; the agent’s output is not automatically sign-off.

The agent is an implementation assistant—not a substitute for protocol expertise or independent verification. RTL presence, lint/compile results and passing simulation are distinct claims; consult the saved reports for the evidence actually available.

## 🔍 What to Review

- How the agent translates the register map and bus requirements into logic.
- Whether read and write channels handle independent handshakes correctly.
- FSM sequencing, reset values, response behavior and register permissions.
- Whether architecture notes align with the RTL.
- Review findings and any assumptions or limitations.

## 🛠️ Reproduction

Clone the repository and inspect the project files:

```bash
git clone https://github.com/DuttPanchal04/Agentic-AI-VLSI-Design-Projects.git
cd Agentic-AI-VLSI-Design-Projects/meet-rtl-designer-agent
```

This README documents the agent workflow and artifacts. For simulation or synthesis, use the tool-specific setup and commands recorded in the project's execution summary; do not infer a passing simulation or synthesis result from the presence of RTL or screenshots.

## 📌 Status and Scope

The RTL project artifacts and documentation are complete for this portfolio exercise. The RTL is preserved as requested; this README is explanatory and does not modify the design source. Any claims about tool execution should be supported by the saved logs/report and independently reproducible.


## 📖 Related Newsletter

[Read the LinkedIn newsletter: Meet RTL Design Engineer AI Agent](https://www.linkedin.com/pulse/meet-rtl-design-engineer-ai-agent-dutt-panchal-oeoff)

## 🙏 Credits

The workflow uses [VLSI-agkit](https://github.com/KishoreDamam/VLSI-agkit) by [Kishore Damam](https://github.com/KishoreDamam), alongside [Claude Code](https://docs.anthropic.com/en/docs/claude-code). This is an independent project using those resources.
