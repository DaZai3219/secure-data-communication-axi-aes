# Verification & Testbench Documentation (`tb/`)

This directory contains unit-level and system-level SystemVerilog testbenches for verifying the AES-128 core, UART modules, AXI-Stream wrapper, and end-to-end secure communication datapath.

## Testbench Suite

### System-Level Testbenches
| File | Target | Description |
|------|--------|-------------|
| `uart_aes_tb.sv` | `uart_aes.sv` | End-to-end UART reception, AES processing, and transmission |
| `aes_uart_tb.sv` | AES -> UART | Verifies AES output streaming over UART |
| `tb_nofifo.sv` | Non-FIFO path | Verifies direct datapath without intermediate FIFO buffering |
| `tb.sv` | Top-level | General system-level simulation testbench |

### AES Unit Testbenches
| File | Target | Description |
|------|--------|-------------|
| `tb_aes.sv` | `AESPipelineEncryptor` / `aes_top` | Verifies full AES-128 encryption against test vectors |
| `tb_aesdecryptor.sv` | `AESPipelineDecryptor` | Verifies full AES-128 decryption |
| `subbyte_tb.sv` | `subbyte.sv` | Unit test for S-Box byte substitution |
| `tb_shiftrow.sv` | `shiftrow.sv` | Unit test for ShiftRows transformation |

### UART & AXI-Stream Unit Testbenches
| File | Target | Description |
|------|--------|-------------|
| `tb_sender.sv` | `sender.sv` | Verifies UART TX frame timing and serialization |
| `tb_axi4slave.sv` | AXI4-Stream slave | Verifies AXI-Stream handshaking behavior |
| `tb_axi_uart_tx_wrapper.sv` | `axistream_uart_wrapper.sv` | Verifies AXI-Stream to UART TX bridge |

## Running a Testbench (Vivado xsim)

```bash
xvlog --sv rtl/*.sv tb/<testbench_name>.sv
xelab <top_module_name> -debug typical -s sim_run
xsim sim_run -runall
```