# Practical Lab: AXI4-Lite Slave Peripheral Design

## Objective

Act as an RTL Design Engineer and implement a simple, synthesizable AXI4-Lite slave peripheral using the available VLSI agent kit.

Analyze the specification, plan the architecture, generate the SystemVerilog RTL, and review the implementation.

Use the relevant capabilities available in the project for RTL coding, code quality, FSM implementation, and AXI4-Lite protocol design.

Keep the task strictly limited to RTL design. Do not invoke verification, testbench-generation, debugging, lint-reviewer, physical-design, synthesis, DFT, CDC, or other unrelated workflows. Do not create UVM components or a verification environment.

## 1. Problem Statement

Design a **32-bit AXI4-Lite slave peripheral containing two memory-mapped registers**.

The peripheral must allow a bus master to read and write a control register and read a status register.

### Register map

| Register | Address | Access | Description |
|---|---:|---|---|
| CTRL_REG | 0x00 | Read/Write | Stores a 32-bit control value |
| STATUS_REG | 0x04 | Read-only | Returns a 32-bit status value |

### 2. Functional specifications

**A. AXI4-Lite interface**

Implement all five standard AXI4-Lite channels:

- Write address: `AWADDR`, `AWVALID`, `AWREADY`
- Write data: `WDATA`, `WSTRB`, `WVALID`, `WREADY`
- Write response: `BRESP`, `BVALID`, `BREADY`
- Read address: `ARADDR`, `ARVALID`, `ARREADY`
- Read data: `RDATA`, `RRESP`, `RVALID`, `RREADY`

Use 32-bit addresses and 32-bit data.

**B. Write operation**

- Accept write address and write data independently.
- Support the AXI4-Lite VALID/READY handshake.
- Update `CTRL_REG` only after the corresponding write address and write data have both been accepted.
- Support byte-level writes using all four `WSTRB` bits.
- Preserve bytes whose corresponding strobe bits are not asserted.
- Ignore writes to `STATUS_REG`.
- Generate an appropriate write response.
- Do not accept another write transaction while the previous write response is pending.

**C. Read operation**

- Accept read addresses using the AXI4-Lite handshake.
- Return `CTRL_REG` when the address is `0x00`.
- Return `STATUS_REG` when the address is `0x04`.
- Return zero for unsupported addresses.
- Generate appropriate read responses.
- Hold read data and response valid until the master accepts them using `RREADY`.
- Do not accept another read transaction while the previous read response is pending.

**D. Reset**

- Use an active-low asynchronous reset named `ARESETn`.
- Reset all internal control state.
- Initialize `CTRL_REG` to zero.
- Ensure reset behavior is consistent throughout the design.

**E. Read and write control**

- Implement separate read and write FSMs.
- Handle read and write transactions independently.
- Clearly define state transitions and response handling.
- Avoid unintended latch inference and incomplete state handling.

## 3. Design assumptions

Use the following assumptions unless the protocol requirements require otherwise. Document any additional assumptions you make.

- This is an educational AXI4-Lite peripheral, not production-ready IP.
- Support one outstanding write transaction and one outstanding read transaction at a time.
- Read and write transactions can operate independently.
- The peripheral operates in a single clock domain.
- No internal memory or external hardware interface is required.
- `STATUS_REG` may return a constant or an internally defined status value. Choose a simple implementation and explain it.
- Unsupported read addresses return zero with an appropriate response.
- Writes to unsupported addresses do not modify any register and return an appropriate response.
- Use standard AXI4-Lite response encodings and document the response behavior.

## 4. Execution workflow

Work through these stages in order.

### Stage 1: Specification analysis

- Analyze the complete specification.
- Identify interface signals, register behavior, reset requirements, and protocol constraints.
- Identify ambiguities or missing requirements.
- Document your assumptions before implementation.

### Stage 2: Architecture planning

Prepare the following before generating RTL:

- High-level block diagram.
- Register map.
- Write FSM state diagram.
- Read FSM state diagram.
- Brief explanation of the five AXI4-Lite channels.
- Explanation of how write address and write data are accepted independently.

### Stage 3: RTL implementation

- Generate the complete synthesizable SystemVerilog RTL.
- Use conventional module ports rather than requiring SystemVerilog interfaces or modports, to maintain compatibility with common open-source simulators.
- Save the final RTL in the designated `rtl/` directory.

### Stage 4: RTL review

Review the generated RTL against the original specification.

Check the complete implementation for:

- AXI4-Lite handshake behavior.
- Independent write address and data acceptance.
- Byte-strobe handling.
- Register access permissions.
- Read and write response behavior.
- Reset behavior.
- FSM transitions.
- Potential coding issues.

If issues are identified, explain them and provide corrections.

Do not claim functional verification merely because the RTL was generated or reviewed.

## 5. GitHub project organization

Create the following folder structure and save all generated files accordingly.

```text
meet-rtl-designer-agent/
│
├── README.md
│
├── problem-statement/
│   └── axi4_lite_specification.md
│
├── prompts/
│   └── rtl_design_prompt.md
│
├── architecture/
│   ├── block_diagram.png
│   ├── write_fsm.png
│   ├── read_fsm.png
│   └── architecture_notes.md
│
├── rtl/
│   └── axi4_lite_slave.sv
│
├── review/
│   └── rtl_review_report.md
│
├── screenshots/
│   └── README.md
│
└── results/
    └── execution_summary.md
```

### Documentation requirements

**README.md**
- Project overview and objective.
- Problem statement and features.
- Folder structure.
- Design assumptions.
- Register map.
- Architecture overview.
- Tools and environment.
- Implementation status and limitations.

**architecture/architecture_notes.md**
- Overall architecture.
- Read and write FSM explanations.
- AXI4-Lite channel interactions.

**review/rtl_review_report.md**
- Review checks performed.
- Issues identified.
- Corrections made.
- Remaining concerns.

**results/execution_summary.md**
- Summary of the actual execution.
- Files generated.
- Relevant agent capabilities and instructions actually used.
- Errors and corrections.
- Tool checks actually performed and their results.
- Remaining limitations.

**screenshots/README.md**
- List the screenshots to capture.
- Briefly describe what each screenshot demonstrates.

## 6. Final response

After completing the task, provide:

1. Design summary.
2. Architecture and FSM explanation.
3. Final RTL file location.
4. Relevant capabilities and instructions actually used.
5. RTL review findings.
6. Any compilation or tool checks performed, with actual results.
7. Remaining limitations or unresolved issues.

Work incrementally and explain each stage briefly. Do not silently skip stages, fabricate results, or claim a check passed unless it was actually performed.

**Scope restriction:** This practical covers RTL design only. Do not generate testbenches, perform functional verification, or invoke unrelated verification and downstream design workflows.