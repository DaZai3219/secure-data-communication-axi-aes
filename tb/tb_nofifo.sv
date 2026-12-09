`timescale 1ns / 1ps

module tb_nofifo;

    logic clk, rst;

    // AXI4-Stream MASTER (UART TX)
    logic [7:0] m_axis_tdata;
    logic       m_axis_tvalid;
    logic       tx, tx_done;

    // AXI4-Stream SLAVE (UART RX)
    logic [7:0] s_axis_tdata;
    logic       s_axis_tvalid;
    logic       s_axis_tready;

    // Encryption/Decryption Signals
    logic [127:0] plaintext, ciphertext, data_out, decrypted_out;
    logic [7:0]   data_out_bb1;
    logic         start_enc, start_dec, load;
    logic         valid_out_enc, valid_out_dec;
    logic         block_valid;

    logic [127:0] key = 128'h2b7e151628aed2a6abf7158809cf4f3c;

    // Message Preparation
    string message = "Hello, This message is encrypted!! Date: 17/07/2025";
    logic [7:0] test_data [0:15];
    int total_blocks = (message.len() + 15) / 16;
    string final_decrypted = "";
    int i, b;

    // <<< Throughput measurement >>>
    time start_time = 0;
    time end_time = 0;
    int total_bits_sent = 0;
    bit start_time_recorded = 0;
    real time_taken_ns;
    real throughput_mbps;

    // Clock Generation
    always #5 clk = ~clk;

    // AES Encryption
    AESPipelineEncryptor dut_enc (
        .clk(clk), .rst(rst), .start(start_enc),
        .plaintext(plaintext), .key(key),
        .ciphertext(ciphertext), .valid_out(valid_out_enc)
    );

    // AES Decryption
    AESPipelineDecryptor dut_dec (
        .clk(clk), .rst(rst), .start(start_dec),
        .ciphertext(data_out), .key(key),
        .plaintext(decrypted_out), .valid_out(valid_out_dec)
    );

    // Block-to-Byte Stream
    blocktobit b2bit (
        .clk(clk), .rst(rst), .load(load), .next(tx_done),
        .data_in(ciphertext), .data_out(data_out_bb1), .valid(m_axis_tvalid)
    );

    // UART TX
    axi_uart_tx_wrapper uart_tx (
        .aclk(clk), .rst(rst),
        .m_axis_tdata(m_axis_tdata),
        .m_axis_tvalid(m_axis_tvalid),
        .tx(tx), .tx_done(tx_done)
    );

    // UART RX
    axi_uart_rx_wrapper uart_rx (
        .aclk(clk), .reset(rst),
        .s_axis_tdata(s_axis_tdata),
        .s_axis_tvalid(s_axis_tvalid),
        .s_axis_tready(s_axis_tready),
        .rx(tx)
    );

    // Byte-to-Block Reassembly
    bittoblock bit2block (
        .clk(clk), .rst(rst), .byte_ready(s_axis_tready),
        .data_in(s_axis_tdata),
        .data_out(data_out), .block_valid(block_valid)
    );

    // Test Sequence
    initial begin
        clk = 0;
        rst = 1;
        start_enc = 0; start_dec = 0;
        load = 0;
        m_axis_tvalid = 0;
        s_axis_tready = 0;

        #50 rst = 0;
        $display("Original Message: %s", message);

        for (b = 0; b < total_blocks; b++) begin
            // Load 16-byte plaintext
            for (i = 0; i < 16; i++) begin
                if ((16*b + i) < message.len())
                    test_data[i] = message[16*b + i];
                else
                    test_data[i] = 8'h20;
            end

            for (i = 0; i < 16; i++)
                plaintext[127 - i*8 -: 8] = test_data[i];

            // Start AES Encryption
            @(posedge clk) start_enc = 1;
            @(posedge clk) start_enc = 0;
            wait(valid_out_enc);
            @(posedge clk);

            $display("Encrypted Block %0d: %h at %t", b, ciphertext, $time);

            // Stream ciphertext via UART
            load = 1;
            @(posedge clk) load = 0;

            for (i = 0; i < 16; i++) begin
                m_axis_tvalid = 1;
                m_axis_tdata = data_out_bb1;

                // <<< Record start time on first byte >>>
                if (!start_time_recorded) begin
                    start_time = $time;
                    start_time_recorded = 1;
                end

                wait(tx_done);
                m_axis_tvalid = 0;
                @(posedge clk);

                // <<< Count bits transmitted >>>
                total_bits_sent += 8;

                s_axis_tready = 1;
                @(posedge clk);
                s_axis_tready = 0;
            end

            // Wait for full block reception
            wait(block_valid);
            @(posedge clk);

            // Start AES Decryption
            start_dec = 1;
            @(posedge clk) start_dec = 0;

            wait(valid_out_dec);
            @(posedge clk);

            // Append decrypted text
            for (i = 0; i < 16; i++)
                final_decrypted = {final_decrypted, decrypted_out[8*(15-i)+:8]};

            repeat(2) @(posedge clk);
        end

        // <<< Record end time and calculate throughput >>>
        end_time = $time;
        time_taken_ns = end_time - start_time;
        throughput_mbps = (total_bits_sent * 1000.0) / time_taken_ns;

        $display("Decrypted Message: %s", final_decrypted);
        $display("Total Bits Sent: %0d", total_bits_sent);
        $display("Time Elapsed: %0t ns", time_taken_ns);
        $display("Throughput: %0.3f Mbps", throughput_mbps);

        $finish;
    end

endmodule
