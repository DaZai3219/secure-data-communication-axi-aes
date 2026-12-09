`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 26.06.2025 09:50:16
// Design Name: 
// Module Name: subbyte_tb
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


module subbyte_tb;
    logic [127:0] data;
    logic [127:0] out;

    subbyte uut (
        .data(data),
        .out(out)
    );

    initial begin
        $display("Testing SubBytes...");
        data = 128'h00112233445566778899aabbccddeeff;
        #10;
        $display("Input:  %h", data);
        $display("Output: %h", out);
    end
endmodule

