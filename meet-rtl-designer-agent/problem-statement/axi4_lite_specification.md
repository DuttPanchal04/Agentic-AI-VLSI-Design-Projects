# AXI4-Lite Slave Peripheral Specification

## Objective
Design a 32-bit AXI4-Lite slave peripheral containing two memory-mapped registers.

## Register Map

| Register | Address | Access | Description |
|----------|---------|--------|-------------|
| CTRL_REG | 0x00    | Read/Write | Stores a 32-bit control value |
| STATUS_REG | 0x04  | Read-only | Returns a 32-bit status value |

## Functional Specifications

### A. AXI4-Lite Interface
Implement all five standard AXI4-Lite channels:
- **Write Address**: AWADDR, AWVALID, AWREADY
- **Write Data**: WDATA, WSTRB, WVALID, WREADY
- **Write Response**: BRESP, BVALID, BREADY
- **Read Address**: ARADDR, ARVALID, ARREADY
- **Read Data**: RDATA, RRESP, RVALID, RREADY

Use 32-bit addresses and 32-bit data.

### B. Write Operation
- Accept write address and write data independently
- Support AXI4-Lite VALID/READY handshake
- Update CTRL_REG only after both write address and write data have been accepted
- Support byte-level writes using all four WSTRB bits
- Preserve bytes whose corresponding strobe bits are not asserted
- Ignore writes to STATUS_REG
- Generate appropriate write response
- Do not accept another write transaction while previous write response is pending

### C. Read Operation
- Accept read addresses using AXI4-Lite handshake
- Return CTRL_REG when address is 0x00
- Return STATUS_REG when address is 0x04
- Return zero for unsupported addresses
- Generate appropriate read responses
- Hold read data and response valid until master accepts them using RREADY
- Do not accept another read transaction while previous read response is pending

### D. Reset
- Use active-low asynchronous reset named ARESETn
- Reset all internal control state
- Initialize CTRL_REG to zero
- Ensure reset behavior is consistent throughout the design

### E. Read and Write Control
- Implement separate read and write FSMs
- Handle read and write transactions independently
- Clearly define state transitions and response handling
- Avoid unintended latch inference and incomplete state handling

## Design Assumptions
1. Educational AXI4-Lite peripheral, not production-ready IP
2. Support one outstanding write transaction and one outstanding read transaction at a time
3. Read and write transactions can operate independently
4. Single clock domain operation
5. No internal memory or external hardware interface required
6. STATUS_REG returns a constant value (0xDEADBEEF) for demonstration
7. Unsupported read addresses return zero with OKAY response
8. Writes to unsupported addresses do not modify any register and return OKAY response
9. Standard AXI4-Lite response encodings: OKAY (2'b00), EXOKAY (2'b01), SLVERR (2'b10), DECERR (2'b11)
10. All responses use OKAY for this simple peripheral

## AXI4-Lite Response Encodings
- **OKAY (2'b00)**: Normal access success
- **EXOKAY (2'b01)**: Exclusive access success (not used here)
- **SLVERR (2'b10)**: Slave error
- **DECERR (2'b11)**: Decode error (not used here)