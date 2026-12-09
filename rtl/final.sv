`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 04.08.2025 10:44:16
// Design Name:   AES Encryption/Decryption System
// Module Name:   PowerAnalysisTop
// Project Name:
// Target Devices:
// Tool Versions:
// Description:
// This module contains the complete synthesizable architecture for an AES
// encryption/decryption system with UART communication. It is suitable for
// synthesis and power analysis. All testbench-specific constructs have been
// replaced with synthesizable control logic (FSMs).
//
// Revision:
// Revision 0.01 - File Created
// Revision 0.02 - Added FSM controllers and corrected connections
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////

module Top (
    // Global Signals
    input  logic clk,
    input  logic rst,

    // External Data Input Interface (to be driven by stimulus)
    input  logic [127:0] data_in_ext,
    input  logic         wr_en_ext,
    input logic  [127:0] key,
    // Final Data Output
    output logic [127:0] decrypted_out,
    output logic         valid_out_dec,

    // UART Serial Output for monitoring
    output logic         tx
);



    //--------------------------------------------------------------------------
    // Parameters and Internal Signals
    //--------------------------------------------------------------------------
    parameter Depth = 16;
   

    // AXI4-Stream MASTER (UART TX)
    logic [7:0]   m_axis_tdata;
    logic         m_axis_tvalid;
    logic         tx_done;

    // AXI4-Stream SLAVE (UART RX)
    logic [7:0]   s_axis_tdata;
    logic         s_axis_tvalid;
    logic         s_axis_tready;

    // Data Converter Signals
    logic [127:0] data_out_bb2;
    logic         block_valid;
    logic [7:0]   data_out_bb1;
    logic         load;

    // Inter-module Data Buses
    logic [127:0] data_out_fifo;
    logic [127:0] ciphertext;
    logic [127:0] enc_block_out;
    logic [127:0] data_out;

    // Control Signals
    logic         start_enc, start_dec;
    logic         valid_out_enc;

    // FIFO Signals
    logic         rd_en_rx, full_rx, empty_rx;
    logic         wr_en_tx, rd_en_tx, full_tx, empty_tx;
    logic         wr_en_encout, rd_en_encout, full_encout, empty_encout;

    //--------------------------------------------------------------------------
    // Module Instantiations
    //--------------------------------------------------------------------------

    // Input FIFO for plaintext
    // CORRECTED: Ports are now connected to top-level inputs and internal control signals.
    fifo #(.Depth(Depth)) fifo_rx (
        .clk(clk), .rst(rst), .wr_en(wr_en_ext), .rd_en(rd_en_rx),
        .data_in(data_in_ext), .data_out(data_out_fifo),
        .empty(empty_rx), .full(full_rx)
    );

    // Intermediate FIFO for encrypted blocks
    fifo #(.Depth(Depth)) fifo_encout (
        .clk(clk), .rst(rst), .wr_en(wr_en_encout), .rd_en(rd_en_encout),
        .data_in(ciphertext), .data_out(enc_block_out),
        .empty(empty_encout), .full(full_encout)
    );

    // Output FIFO for received blocks before decryption
    fifo #(.Depth(Depth)) fifo_out (
        .clk(clk), .rst(rst), .wr_en(wr_en_tx), .rd_en(rd_en_tx),
        .data_in(data_out_bb2), .data_out(data_out),
        .empty(empty_tx), .full(full_tx)
    );

    // AES Encryption Pipeline
    AESPipelineEncryptor dut_enc (
        .clk(clk), .rst(rst), .start(start_enc),
        .plaintext(data_out_fifo), .key(key),
        .ciphertext(ciphertext), .valid_out(valid_out_enc)
    );

    // AES Decryption Pipeline
    AESPipelineDecryptor dut_dec (
        .clk(clk), .rst(rst), .start(start_dec),
        .ciphertext(data_out), .key(key),
        .plaintext(decrypted_out), .valid_out(valid_out_dec)
    );

    // Block-to-Bit (Serializer)
    blocktobit uut1 (
        .clk(clk), .rst(rst), .load(load), .next(tx_done),
        .data_in(enc_block_out), .data_out(data_out_bb1), .valid(m_axis_tvalid)
    );

    // AXI to UART TX Wrapper
    axi_uart_tx_wrapper uart_tx_axi (
        .aclk(clk), .rst(rst),
        .m_axis_tdata(m_axis_tdata),
        .m_axis_tvalid(m_axis_tvalid),
        .tx(tx), .tx_done(tx_done)
    );

    // UART Loopback for self-test
    logic rx_in;
    assign rx_in = tx;

    // AXI to UART RX Wrapper
    axi_uart_rx_wrapper uart_rx_axi (
        .aclk(clk), .reset(rst),
        .s_axis_tdata(s_axis_tdata),
        .s_axis_tvalid(s_axis_tvalid),
        .s_axis_tready(s_axis_tready),
        .rx(rx_in)
    );

    // Bit-to-Block (Deserializer)
    bittoblock uut2 (
        .clk(clk), .rst(rst), .byte_ready(s_axis_tready),
        .data_in(s_axis_tdata),
        .data_out(data_out_bb2), .block_valid(block_valid)
    );

    //--------------------------------------------------------------------------
    // Synthesizable Control Logic -- THIS ENTIRE SECTION WAS MISSING
    //--------------------------------------------------------------------------

    // --- Controller 1: Encryption Pipeline (FIFO_RX -> AES_ENC -> FIFO_ENCOUT) ---
    typedef enum logic [2:0] { ENC_IDLE, ENC_READ, ENC_START, ENC_WAIT_VALID, ENC_WRITE } enc_state_t;
    enc_state_t enc_state, next_enc_state;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) enc_state <= ENC_IDLE;
        else     enc_state <= next_enc_state;
    end

    always_comb begin
        next_enc_state = enc_state;
        rd_en_rx       = 1'b0;
        start_enc      = 1'b0;
        wr_en_encout   = 1'b0;
        case (enc_state)
            ENC_IDLE:       if (!empty_rx) next_enc_state = ENC_READ;
            ENC_READ:       begin rd_en_rx = 1'b1; next_enc_state = ENC_START; end
            ENC_START:      begin start_enc = 1'b1; next_enc_state = ENC_WAIT_VALID; end
            ENC_WAIT_VALID: if (valid_out_enc) next_enc_state = ENC_WRITE;
            ENC_WRITE:      if (!full_encout) begin wr_en_encout = 1'b1; next_enc_state = ENC_IDLE; end
        endcase
    end

    // --- Controller 2: UART TX Pipeline (FIFO_ENCOUT -> BLOCK2BIT -> UART_TX) ---
    typedef enum logic [1:0] { TX_IDLE, TX_READ_FIFO, TX_LOAD, TX_WAIT_BLOCK_DONE } tx_state_t;
    tx_state_t tx_state, next_tx_state;
    logic [3:0] tx_done_count;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            tx_state <= TX_IDLE;
            tx_done_count <= '0;
        end else begin
            tx_state <= next_tx_state;
            if (tx_state == TX_WAIT_BLOCK_DONE && tx_done && m_axis_tvalid) begin
                tx_done_count <= tx_done_count + 1;
            end else if (next_tx_state != tx_state) begin // Reset count on state change
                tx_done_count <= '0;
            end
        end
    end

    always_comb begin
        next_tx_state = tx_state;
        rd_en_encout  = 1'b0;
        load          = 1'b0;
        case (tx_state)
            TX_IDLE:            if (!empty_encout) next_tx_state = TX_READ_FIFO;
            TX_READ_FIFO:       begin rd_en_encout = 1'b1; next_tx_state = TX_LOAD; end
            TX_LOAD:            begin load = 1'b1; next_tx_state = TX_WAIT_BLOCK_DONE; end
            TX_WAIT_BLOCK_DONE: if (tx_done_count == 4'd15 && tx_done && m_axis_tvalid) next_tx_state = TX_IDLE;
        endcase
    end

    // --- Controller 3: UART RX Logic (BIT2BLOCK -> FIFO_OUT) ---
    // Assert write enable to the output FIFO when a full block has been received.
    assign wr_en_tx = block_valid && !full_tx;
    // The UART RX slave is always ready to accept data.
    assign s_axis_tready = 1'b1;

    // --- Controller 4: Decryption Pipeline (FIFO_OUT -> AES_DEC) ---
    typedef enum logic [1:0] { DEC_IDLE, DEC_READ, DEC_START, DEC_WAIT_VALID } dec_state_t;
    dec_state_t dec_state, next_dec_state;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) dec_state <= DEC_IDLE;
        else     dec_state <= next_dec_state;
    end

    always_comb begin
        next_dec_state = dec_state;
        rd_en_tx       = 1'b0;
        start_dec      = 1'b0;
        case (dec_state)
            DEC_IDLE:       if (!empty_tx) next_dec_state = DEC_READ;
            DEC_READ:       begin rd_en_tx = 1'b1; next_dec_state = DEC_START; end
            DEC_START:      begin start_dec = 1'b1; next_dec_state = DEC_WAIT_VALID; end
            DEC_WAIT_VALID: if (valid_out_dec) next_dec_state = DEC_IDLE;
        endcase
    end

endmodule