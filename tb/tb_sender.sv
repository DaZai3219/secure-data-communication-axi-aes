`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.07.2025 21:47:02
// Design Name: 
// Module Name: tb_sender
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


`timescale 1ns / 1ps

module tb_sender;

    logic clk, rst;
    logic start_enc, done_uart;
    logic [127:0] data_in;
    logic [127:0] key = 128'h2b7e151628aed2a6abf7158809cf4f3c;
    logic rd_en_fifo, data_valid;
    logic [7:0] tx;

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Instantiate the sender module
    sender uut (
        .clk(clk), .rst(rst),
        .start_enc(start_enc),
        .data_in(data_in),
        .data_valid(data_valid),
        .key(key),
        .done_uart(done_uart),
        .tx(tx)
    );

    // Test string to send
    string message = "Hello AES World!";
    logic [7:0] padded_block[0:15];
    int i;

    initial begin
        rst = 1;
        start_enc = 0;
        data_valid = 0;
        #50 rst = 0;

        // Pad the message and pack into 128-bit block
        for (i = 0; i < 16; i++) begin
            if (i < message.len())
                padded_block[i] = message[i];
            else
                padded_block[i] = 8'h20;
        end

        for (i = 0; i < 16; i++)
            data_in[127 - i*8 -: 8] = padded_block[i];

        $display("Input Block: %s", message);

        // Feed data into sender
        data_valid = 1;
        @(posedge clk);
        start_enc = 1;
        @(posedge clk);
        start_enc = 0;
        data_valid = 0;

        // Wait for entire block to be sent
        wait(done_uart);
        $display("Encryption and UART Transmission done at time %t", $time);

        $finish;
    end

    // Monitor UART transmission
    always_ff @(posedge clk) begin
        if (uut.tx_ready)
            $display("TX Byte Sent: %02x at time %t", uut.data_out_bb, $time);
    end

endmodule

