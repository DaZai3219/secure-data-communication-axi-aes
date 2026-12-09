# Secure Data Communication System (AES-128 + UART + AXI-Stream)

A hardware-accelerated secure data communication system implemented in synthesizable SystemVerilog, combining a pipelined AES-128 encryption/decryption engine with UART serial transceivers and an AXI-Stream wrapper for FPGA deployment.

## Repository Navigation

| Directory | Contents | Documentation |
|-----------|----------|---------------|
| `rtl/` | Synthesizable SystemVerilog AES-128 pipeline, UART TX/RX, AXI-Stream wrapper, and top-level integration modules | [RTL Architecture & Module Guide](rtl/README.md) |
| `tb/` | Unit-level and end-to-end SystemVerilog testbenches for AES, UART, and AXI-Stream | [Verification & Testbench Guide](tb/README.md) |
| `constraints/` | Vivado XDC constraints (`power.xdc`) | — |

---

## Key Features

* **Pipelined AES-128 Engine:** Dedicated `AESPipelineEncryptor` and `AESPipelineDecryptor` modules built from modular `subbyte`, `shiftrow`, `mixcolumn`, `addroundkey`, and `aeskeyschedule` blocks.
* **UART Serial Communication:** Custom `sender` (TX) and `receiver` (RX) modules for byte-level serial data transmission.
* **AXI-Stream Interface:** `axistream_uart_wrapper` bridges standard AXI-Stream handshaking (`TVALID`/`TREADY`/`TDATA`) with the UART transceiver.
* **End-to-End Integration:** Top-level wrappers (`uart_aes.sv`, `aes_top.sv`, `final.sv`) connect serial reception, AES encryption/decryption, and serial transmission.
* **Comprehensive Verification:** Modular testbenches covering individual AES transformations, full encryption/decryption, AXI-Stream/UART wrappers, and integrated UART-AES datapaths.

---

## System Dataflow

```text
[UART RX] ---> [UART-to-AES Bridge] ---> [AES-128 Pipeline Encryptor/Decryptor] ---> [AXI-Stream / UART TX]
```

---

## Quick Start (Vivado xsim)

### Command Line
```bash
# Example: Run integrated UART + AES testbench
xvlog --sv rtl/*.sv tb/uart_aes_tb.sv
xelab uart_aes_tb -debug typical -s sim_uart_aes
xsim sim_uart_aes -runall
```

### Vivado GUI
1. Create a new RTL project and add all `.sv` files from `rtl/` as **Design Sources**.
2. Add `constraints/power.xdc` as a **Constraint Source**.
3. Add the desired testbench from `tb/` as a **Simulation Source**, set it as top, and run **Behavioral Simulation**.

---

## License

This project is licensed under the MIT License — see [LICENSE](LICENSE) for details.