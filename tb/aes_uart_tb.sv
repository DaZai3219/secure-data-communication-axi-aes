`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 25.07.2025 12:08:38
// Design Name: 
// Module Name: aes_uart_tb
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


module tb_uart_aes_wrapper;

    logic clk, rst;
    logic start_enc, start_dec, load;
    logic [127:0] plaintext, decrypted_out;
    logic [127:0] key = 128'h2b7e151628aed2a6abf7158809cf4f3c;
    logic valid_out_enc, valid_out_dec;

    uart_aes_wrapper dut (
        .clk(clk), .rst(rst),
        .start_enc(start_enc), .start_dec(start_dec),
        .load(load), .plaintext(plaintext), .key(key),
        .decrypted_out(decrypted_out),
        .valid_out_enc(valid_out_enc), .valid_out_dec(valid_out_dec)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Simulation and activity
    initial begin
        clk = 0;
        rst = 1;
        start_enc = 0;
        start_dec = 0;
        load = 0;

        #100;
        rst = 0;

        // <<< 1 Block of Plaintext >>>
        plaintext = 128'h48656c6c6f2c20776f726c642121202020;  // "Hello, world!!   "

        // Start Encryption
        @(posedge clk);
        start_enc = 1;
        @(posedge clk);
        start_enc = 0;

        wait(valid_out_enc);

        // Load for TX
        @(posedge clk);
        load = 1;
        @(posedge clk);
        load = 0;

        // Dummy wait for 16 UART bytes
        repeat (20) @(posedge clk);

        // Start Decryption
        @(posedge clk);
        start_dec = 1;
        @(posedge clk);
        start_dec = 0;

        wait(valid_out_dec);

        // Wait few more cycles
        repeat (10) @(posedge clk);

        $finish;
    end

endmodule

