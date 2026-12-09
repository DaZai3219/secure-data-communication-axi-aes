# RTL Design Documentation (`rtl/`)

This directory contains all synthesizable SystemVerilog modules for the AES-128 cryptographic core, UART serial transceiver, AXI-Stream interface, and top-level system integration.

## Module Breakdown

### Top-Level Integration
| File | Description |
|------|-------------|
| `final.sv` | Top-level integrated secure communication system |
| `uart_aes.sv` | Integrated UART + AES-128 datapath |
| `aes_top.sv` | Top-level AES-128 wrapper combining encryption/decryption paths |

### AES-128 Core
| File | Description |
|------|-------------|
| `AESPipelineEncryptor.sv` | Pipelined AES-128 encryption engine |
| `AESPipelineDecryptor.sv` | Pipelined AES-128 decryption engine |
| `aeskeyschedule.sv` | AES-128 round key expansion module |
| `subbyte.sv` | S-Box / Inverse S-Box byte substitution |
| `shiftrow.sv` | Row-shifting transformation |
| `mixcolumn.sv` | Galois Field $GF(2^8)$ column mixing transformation |
| `addroundkey.sv` | Bitwise XOR with round key |
| `aesencryptor_nopipeline.sv` | *(Optional/Reference)* Non-pipelined AES encryptor variant |

### UART & AXI-Stream Interface
| File | Description |
|------|-------------|
| `sender.sv` | UART transmitter (TX) |
| `receiver.sv` | UART receiver (RX) |
| `axistream_uart_wrapper.sv` | AXI4-Stream wrapper for UART transmission |