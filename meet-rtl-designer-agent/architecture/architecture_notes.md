# Architecture Documentation: AXI4-Lite Slave Peripheral

## Overall Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                          AXI4-Lite Slave Peripheral                          │
│                                                                              │
│  ┌─────────────┐     ┌─────────────┐     ┌──────────────────────────────┐  │
│  │ Write Addr  │     │ Write Data  │     │       Write Response         │  │
│  │   Channel   │     │   Channel   │     │        Channel               │  │
│  │ (AWADDR,    │     │ (WDATA,     │     │  (BRESP, BVALID, BREADY)     │  │
│  │  AWVALID,   │     │  WSTRB,     │     └──────────────┬───────────────┘  │
│  │  AWREADY)   │     │  WVALID,    │                    │                  │
│  └──────┬──────┘     │  WREADY)    │                    │                  │
│         │            └──────┬──────┘                    │                  │
│         │                   │                           │                  │
│         ▼                   ▼                           ▼                  │
│  ┌────────────────────────────────────────────────────────────────────┐   │
│  │                    Write FSM (One-Hot, 5 States)                    │   │
│  │  States: IDLE → ADDR_ACCEPTED → DATA_ACCEPTED → RESP_PENDING → IDLE│   │
│  │                    (WR_ERROR for illegal state recovery)            │   │
│  │                                                                     │   │
│  │  • Tracks AW and W acceptance independently                         │   │
│  │  • Registers write address when AW accepted                         │   │
│  │  • Updates CTRL_REG when both AW and W accepted (with WSTRB)       │   │
│  │  • Generates BVALID/BRESP after register update                     │   │
│  │  • Waits for BREADY before returning to IDLE                        │   │
│  │  • Returns SLVERR for STATUS_REG writes, DECERR for unsupported     │   │
│  └────────────────────────────────┬────────────────────────────────────┘   │
│                                   │                                        │
│                                   ▼                                        │
│  ┌────────────────────────────────────────────────────────────────────┐   │
│  │                       Register File                                 │   │
│  │  ┌──────────────────────────┐  ┌────────────────────────────────┐  │   │
│  │  │       CTRL_REG           │  │        STATUS_REG              │  │   │
│  │  │   Address: 0x0000_0000   │  │   Address: 0x0000_0004         │  │   │
│  │  │   Access: Read/Write     │  │   Access: Read-only            │  │   │
│  │  │   Reset: 0x0000_0000     │  │   Value: 0xDEAD_BEEF (const)   │  │   │
│  │  │   Byte-write via WSTRB   │  │   Ignores writes (SLVERR)      │  │   │
│  │  └──────────────────────────┘  └────────────────────────────────┘  │   │
│  └────────────────────────────────┬────────────────────────────────────┘   │
│                                   ▲                                        │
│                                   │                                        │
│  ┌────────────────────────────────┴────────────────────────────────────┐   │
│  │                    Read FSM (One-Hot, 3 States)                      │   │
│  │  States: IDLE → ADDR_ACCEPTED → (wait RREADY) → IDLE                │   │
│  │                    (RD_ERROR for illegal state recovery)            │   │
│  │                                                                     │   │
│  │  • Accepts ARADDR with ARVALID/ARREADY handshake                    │   │
│  │  • Combinational read: data available next cycle                    │   │
│  │  • Returns CTRL_REG for 0x00, STATUS_REG for 0x04, DECERR for others│   │
│  │  • Generates RVALID/RDATA/RRESP, waits for RREADY                   │   │
│  └────────────────────────────────┬────────────────────────────────────┘   │
│                                   │                                        │
│         ┌─────────────────────────┼─────────────────────────┐             │
│         ▼                         ▼                         ▼             │
│  ┌─────────────┐          ┌─────────────┐          ┌─────────────────┐  │
│  │ Read Addr   │          │             │          │ Read Data       │  │
│  │ Channel     │          │             │          │ Channel         │  │
│  │ (ARADDR,    │          │             │          │ (RDATA, RRESP,  │  │
│  │  ARVALID,   │          │             │          │  RVALID, RREADY)│  │
│  │  ARREADY)   │          │             │          └─────────────────┘  │
│  └─────────────┘          └─────────────┘                               │
│                                                                              │
└─────────────────────────────────────────────────────────────────────────────┘
```

## AXI4-Lite Channel Descriptions

### 1. Write Address Channel (AW)
- **AWADDR[31:0]**: Write address
- **AWVALID**: Master asserts when address is valid
- **AWREADY**: Slave asserts when ready to accept address
- **Handshake**: Transaction occurs when both AWVALID and AWREADY are high

### 2. Write Data Channel (W)
- **WDATA[31:0]**: Write data
- **WSTRB[3:0]**: Byte strobes (1 bit per byte, bit 0 = byte 0)
- **WVALID**: Master asserts when data is valid
- **WREADY**: Slave asserts when ready to accept data
- **Handshake**: Transaction occurs when both WVALID and WREADY are high

### 3. Write Response Channel (B)
- **BRESP[1:0]**: Write response (OKAY=2'b00, EXOKAY=2'b01, SLVERR=2'b10, DECERR=2'b11)
- **BVALID**: Slave asserts when response is valid
- **BREADY**: Master asserts when ready to accept response
- **Handshake**: Transaction occurs when both BVALID and BREADY are high

### 4. Read Address Channel (AR)
- **ARADDR[31:0]**: Read address
- **ARVALID**: Master asserts when address is valid
- **ARREADY**: Slave asserts when ready to accept address
- **Handshake**: Transaction occurs when both ARVALID and ARREADY are high

### 5. Read Data Channel (R)
- **RDATA[31:0]**: Read data
- **RRESP[1:0]**: Read response (same encoding as BRESP)
- **RVALID**: Slave asserts when data is valid
- **RREADY**: Master asserts when ready to accept data
- **Handshake**: Transaction occurs when both RVALID and RREADY are high

## Independent Write Address and Data Acceptance

AXI4-Lite allows the write address (AW) and write data (W) channels to operate independently:
- The master can send AW before W, W before AW, or simultaneously
- The slave must be able to accept either channel first
- The actual register write occurs only after **both** channels have been accepted
- This requires tracking which channel(s) have been accepted in the write FSM

```
Master can send:
  Option 1: AW → W → B
  Option 2: W → AW → B  
  Option 3: AW + W (simultaneous) → B
```

## Write FSM State Diagram

```
                    ┌─────────────────────────────────────┐
                    │                                   │
                    │         ┌─────────────┐             │
                    │         │  WR_IDLE    │             │
                    │         │  (awready=1,│             │
                    │         │   wready=1, │             │
                    │         │   bvalid=0) │             │
                    │         └──────┬──────┘             │
                    │                │                    │
                    │    ┌───────────┼───────────┐        │
                    │    │           │           │        │
                    │    ▼           ▼           ▼        │
                    │ ┌─────────┐ ┌─────────┐ ┌─────────┐ │
                    │ │         │ │         │ │         │ │
                    │ │  AW & W │ │   AW    │ │   W     │ │
                    │ │  arrive │ │ arrives │ │ arrives │ │
                    │ │simultane-│ │ first   │ │ first   │ │
                    │ │ ously   │ │         │ │         │ │
                    │ └────┬────┘ └────┬────┘ └────┬────┘ │
                    │      │           │           │      │
                    │      ▼           ▼           ▼      │
                    │ ┌─────────────────────────────────┐  │
                    │ │         WR_RESP_PENDING         │  │
                    │ │  (awready=0, wready=0,          │  │
                    │ │   bvalid=1, bresp=varies,       │  │
                    │ │   CTRL_REG updated if addr=0x00)│  │
                    │ └─────────────────┬───────────────┘  │
                    │                 │                    │
                    │              BREADY                 │
                    │                 │                    │
                    │                 ▼                    │
                    └─────────────────────────────────────┘
                              │
                              ▼
                       ┌─────────────┐
                       │  WR_IDLE    │
                       └─────────────┘


Detailed Transitions:

WR_IDLE (4'b0001):
├── AWVALID=1 && WVALID=1  → WR_RESP_PENDING  (both arrive same cycle)
├── AWVALID=1              → WR_ADDR_ACCEPTED (AW first)
├── WVALID=1               → WR_DATA_ACCEPTED (W first)
└── default                → WR_IDLE

WR_ADDR_ACCEPTED (4'b0010):
├── WVALID=1               → WR_RESP_PENDING  (W arrives)
└── default                → WR_ADDR_ACCEPTED (wait for W)

WR_DATA_ACCEPTED (4'b0100):
├── AWVALID=1              → WR_RESP_PENDING  (AW arrives)
└── default                → WR_DATA_ACCEPTED (wait for AW)

WR_RESP_PENDING (4'b1000):
├── BREADY=1               → WR_IDLE          (master accepts response)
└── default                → WR_RESP_PENDING  (wait for BREADY)

WR_ERROR (4'b0000):
└── default                → WR_IDLE          (recovery)


## Output Logic per State

| State | AWREADY | WREADY | BVALID | BRESP | Action |
|-------|---------|--------|--------|-------|--------|
| WR_IDLE | 1 | 1 | 0 | - | Accept AW and/or W |
| WR_ADDR_ACCEPTED | 0 | 1 | 0 | - | Wait for W, hold address |
| WR_DATA_ACCEPTED | 1 | 0 | 0 | - | Wait for AW, hold data |
| WR_RESP_PENDING | 0 | 0 | 1 | OKAY/SLVERR/DECERR | Send response, wait BREADY |
| WR_ERROR | 0 | 0 | 0 | SLVERR | Recovery |


## Register Update Logic

CTRL_REG update occurs when: wr_both_accepted == 1 AND wr_addr_reg == CTRL_REG_ADDR (0x00)

Byte-level write using WSTRB:
```systemverilog
for (int i = 0; i < 4; i++) begin
    if (wstrb[i]) begin
        ctrl_reg[i*8 +: 8] <= wdata[i*8 +: 8];
    end
end
```

Writes to STATUS_REG (0x04):
- No register modification
- Returns SLVERR response

Writes to unsupported addresses:
- No register modification
- Returns DECERR response


## Timing Diagram Example

Scenario: AW arrives first, then W, then BREADY

Cycle:    1    2    3    4    5    6
────────────────────────────────────────
AWVALID:  1    0    0    0    0    0
AWREADY:  1    0    0    0    0    1
WVALID:   0    1    0    0    0    0
WREADY:   0    1    0    0    0    1
BVALID:   0    0    1    1    1    0
BREADY:   0    0    0    0    1    0
State:    IDLE ADDR RESP RESP RESP IDLE
CTRL_REG: -    -    UPD  -    -    -


## Key Properties

1. **No combinational path from VALID to READY**: awready/wready are pure combinational functions of state only
2. **VALID stability**: Once awvalid/wvalid asserted, they remain until accepted (protocol requirement)
3. **Independent channels**: AW and W can arrive in any order
4. **Single outstanding transaction**: New AW/W not accepted until BREADY received
5. **Reset behavior**: All state and flags cleared on rst_n deassertion
6. **One-hot encoding**: 4 state bits, single bit per state for FPGA timing optimization
7. **ERROR state**: Illegal state recovery with default transition to IDLE