`timescale 1ns / 1ps

module tb_top;

    logic clk, rst;
    logic block_valid_sticky = 0;

    // AXI4-Stream MASTER (UART TX)
    logic [7:0] m_axis_tdata;
    logic       m_axis_tvalid;
    logic       tx, tx_done;

    // AXI4-Stream SLAVE (UART RX)
    logic [7:0] s_axis_tdata;
    logic       s_axis_tvalid;
    logic       s_axis_tready;

    // Block to Bit
    logic [127:0] data_out_bb2, data_out_fifo, ciphertext, data_out, decrypted_out;
    logic [127:0] enc_block_out;
    logic block_valid, valid_out_enc, valid_out_dec;
    logic [7:0] data_out_bb1;
    logic start_enc, start_dec, load;

    // FIFO
    parameter Depth = 16;
    logic wr_en, rd_en, full, empty;
    logic wr_en_tx, rd_en_tx, full_tx, empty_tx;
    logic [127:0] data_in;

    // Intermediate FIFO for encrypted blocks
    logic wr_en_encout, rd_en_encout, full_encout, empty_encout;

    logic [127:0] key = 128'h2b7e151628aed2a6abf7158809cf4f3c;

    string message = "Hello, This message is encrypted!! Date: 17/07/2025";
    logic [7:0] test_data [0:15];
    int total_blocks = (message.len() + 15) / 16;
    string final_decrypted = "";
    int i,j,k,l,b;

    // Clock generation
    always #5 clk = ~clk;

    always_ff @(posedge clk) begin
        if (block_valid && !full_tx)
            wr_en_tx <= 1;
        else
            wr_en_tx <= 0;
    end

    // FIFOs
    fifo #(.Depth(Depth)) fifo_rx (
        .clk(clk), .rst(rst), .wr_en(wr_en), .rd_en(rd_en),
        .data_in(data_in), .data_out(data_out_fifo),
        .empty(empty), .full(full)
    );

    fifo #(.Depth(Depth)) fifo_out (
        .clk(clk), .rst(rst), .wr_en(wr_en_tx), .rd_en(rd_en_tx),
        .data_in(data_out_bb2), .data_out(data_out),
        .empty(empty_tx), .full(full_tx)
    );

    fifo #(.Depth(Depth)) fifo_encout (
        .clk(clk), .rst(rst), .wr_en(wr_en_encout), .rd_en(rd_en_encout),
        .data_in(ciphertext), .data_out(enc_block_out),
        .empty(empty_encout), .full(full_encout)
    );

    // AES Encryption & Decryption
    AESPipelineEncryptor dut_enc (
        .clk(clk), .rst(rst), .start(start_enc),
        .plaintext(data_out_fifo), .key(key),
        .ciphertext(ciphertext), .valid_out(valid_out_enc)
    );

    AESPipelineDecryptor dut_dec (
        .clk(clk), .rst(rst), .start(start_dec),
        .ciphertext(data_out), .key(key),
        .plaintext(decrypted_out), .valid_out(valid_out_dec)
    );

    // UART & Converters
    axi_uart_tx_wrapper uart_tx_axi (
        .aclk(clk), .rst(rst),
        .m_axis_tdata(m_axis_tdata),
        .m_axis_tvalid(m_axis_tvalid),
        .tx(tx), .tx_done(tx_done)
    );

    axi_uart_rx_wrapper uart_rx_axi (
        .aclk(clk), .reset(rst),
        .s_axis_tdata(s_axis_tdata),
        .s_axis_tvalid(s_axis_tvalid),
        .s_axis_tready(s_axis_tready),
        .rx(tx) // Loopback
    );

    blocktobit uut1 (
        .clk(clk), .rst(rst), .load(load), .next(tx_done),
        .data_in(enc_block_out), .data_out(data_out_bb1), .valid(m_axis_tvalid)
    );

    bittoblock uut2 (
        .clk(clk), .rst(rst), .byte_ready(s_axis_tready),
        .data_in(s_axis_tdata),
        .data_out(data_out_bb2), .block_valid(block_valid)
    );

    // Initial Setup and Message Injection
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_top);

        clk = 0;
        rst = 1;
        wr_en = 0; rd_en = 0;
        wr_en_encout = 0; rd_en_encout = 0;
        rd_en_tx = 0;
        start_enc = 0; start_dec = 0;
        load = 0;
        m_axis_tvalid = 0;
        s_axis_tready = 0;

        #50 rst = 0;
        $display("-----------------------------------------------------");
        $display("INFO: Original Message: %s", message);
        $display("INFO: Starting message injection into input FIFO...");
        $display("-----------------------------------------------------");

        for (b = 0; b < total_blocks; b++) begin
            for (i = 0; i < 16; i++)
                test_data[i] = (16 * b + i < message.len()) ? message[16 * b + i] : 8'h20;

            for (j = 0; j < 16; j++)
                data_in[127 - j * 8 -: 8] = test_data[j];

            wr_en = 1;
            repeat(2) @(posedge clk);
            wr_en = 0;

            $display("INFO: Block %0d written to input FIFO: %p", b, test_data);
            #20;
        end
    end

    // Encryption pipeline
    initial begin
        fork
            // Encryption Process
            begin
                forever begin
                    wait(!empty);
                    $display("INFO: Reading block from input FIFO for encryption...");
                    @(posedge clk); rd_en = 1;
                    @(posedge clk); rd_en = 0;

                    start_enc = 1;
                    @(posedge clk); start_enc = 0;

                    wait(valid_out_enc);
                    @(posedge clk);
                    $display("INFO: Encryption done. Ciphertext: %h", ciphertext);

                    wait(!full_encout);
                    $display("INFO: Writing encrypted block to intermediate FIFO...");
                    wr_en_encout = 1;
                    @(posedge clk); wr_en_encout = 0;
                end
            end

            // UART TX Process
            begin
                forever begin
                    wait(!empty_encout);
                    $display("INFO: UART TX - Reading encrypted block for transmission...");
                    @(posedge clk); rd_en_encout = 1;
                    @(posedge clk); rd_en_encout = 0;

                    load = 1;
                    @(posedge clk); load = 0;
                    $display("INFO: Encrypted block loaded into block-to-bit converter.");

                    @(posedge clk);

                    for (l = 0; l < 16; l++) begin
                        m_axis_tvalid = 1;
                        m_axis_tdata  = data_out_bb1;

                        wait (tx_done);
                        //$display("INFO: Sent Byte via UART");
                        m_axis_tvalid = 0;
                        @(posedge clk);

                        wait (s_axis_tvalid);
                        s_axis_tready = 1;
                        @(posedge clk);
                        s_axis_tready = 0;

                        @(posedge clk);
                    end
                end
            end
        join_none
    end

    // Decryption pipeline
    int decrypted_blocks = 0;

    initial begin
        fork
            begin : decrypt_process
                forever begin
                    wait(!empty_tx);
                    //$display("INFO: Reading block from UART RX FIFO for decryption...");
                    @(posedge clk); rd_en_tx = 1;
                    @(posedge clk); rd_en_tx = 0;

                    start_dec = 1;
                    @(posedge clk); start_dec = 0;

                    wait(valid_out_dec);
                    @(posedge clk);
                    $display("INFO: Decryption done. Plaintext block: %h", decrypted_out);

                    for (k = 0; k < 16; k++)
                        final_decrypted = {final_decrypted, decrypted_out[8 * (15 - k) +: 8]};

                    decrypted_blocks++;
                    $display("INFO: Block %0d decrypted and appended to message.", decrypted_blocks);
                end
            end
        join_none

        wait(decrypted_blocks == total_blocks);
        $display("-----------------------------------------------------");
        $display("FINAL DECRYPTED MESSAGE: %s", final_decrypted);
        $display("-----------------------------------------------------");
        $finish;
    end

endmodule
