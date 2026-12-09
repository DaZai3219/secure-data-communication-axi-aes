`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 26.06.2025 01:37:44
// Design Name: 
// Module Name: tb_aes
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


// Testbench to demonstrate pipelining in AESPipelineEncryptor
module tb_aes_pipeline_demo;
    logic clk;
    logic rst;
    logic start;
    logic [127:0] plaintext;
    logic [127:0] key;
    logic [127:0] ciphertext;
    logic valid_out;

    AESPipelineEncryptor dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .plaintext(plaintext),
        .key(key),
        .ciphertext(ciphertext),
        .valid_out(valid_out)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Test plaintexts
    logic [127:0] blocks [0:2];
    initial begin
        blocks[0] = 80'h0123456789ABCDEF0123;
        blocks[1] = 128'h00112233445566778899aabbccddeeff;
        blocks[2] = 128'hffeeddccbbaa99887766554433221100;
    end

    initial begin
        // Initialize
        clk = 0;
        rst = 1;
        start = 0;
        key = 128'h2b7e151628aed2a6abf7158809cf4f3c;
        #12; rst = 0;
        // Feed 3 blocks on consecutive clocks
       for (int i = 0; i < 3; i++) begin
            @(negedge clk);
            plaintext = blocks[i];
            $display("[T=%0t] Plaintext: %h", $time, plaintext);
            start = 1;
            @(negedge clk);
            start = 0;
        end

        // Wait for outputs
        repeat (15) @(posedge clk);

        $finish;
    end

    // Output log
    always_ff @(posedge clk) begin
        if (valid_out) begin
            $display("[T=%0t] Ciphertext: %h", $time, ciphertext);
        end
    end
endmodule

