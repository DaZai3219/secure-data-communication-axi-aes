`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.07.2025 22:45:21
// Design Name: 
// Module Name: uart_aes_tb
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

module tb_uart_aes;

    // Clock and reset
    logic clk;
    logic rst;

    // Inputs to DUT
    logic         start_process;
    logic [127:0] key_in;
    logic [127:0] plaintext_in;

    // Outputs from DUT
    logic [127:0] final_plaintext_out;
    logic         final_data_valid;
    logic         busy;

    // Clock generation
    initial clk = 0;
    always #10 clk = ~clk;  // 50 MHz clock

    // DUT instantiation
    uart_aes uut (
        .clk(clk),
        .rst(rst),
        .start_process(start_process),
        .key_in(key_in),
        .plaintext_in(plaintext_in),
        .final_plaintext_out(final_plaintext_out),
        .final_data_valid(final_data_valid),
        .busy(busy)
    );

    // VCD Dump for power analysis
    initial begin
        $dumpfile("uart_aes.vcd");
        $dumpvars(0, tb_uart_aes);
    end

    // Stimulus
    initial begin
        // Initialize inputs
        rst = 1;
        start_process = 0;
        key_in = 128'h2b7e151628aed2a6abf7158809cf4f3c;  // Standard AES test key
        plaintext_in = 128'h3243f6a8885a308d313198a2e0370734;  // Standard AES test vector

        #100;
        rst = 0;

        // Start the process
        #100;
        start_process = 1;
        #20;
        start_process = 0;

        // Wait for decryption output
        wait (final_data_valid);
        $display("Decrypted Output: %h", final_plaintext_out);

        // Finish simulation after output
        #100;
        $finish;
    end

endmodule
