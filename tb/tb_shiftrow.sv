`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 26.06.2025 09:53:12
// Design Name: 
// Module Name: tb_shiftrow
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


module tb_shiftrow;
    logic [127:0] data;
    logic [127:0] out;

    shiftrow uut (
        .data(data),
        .out(out)
    );

    initial begin
        $display("Testing ShiftRows...");
        data = 128'hd42711aee0bf98f1b8b45de51e415230;
        #10;
        $display("Input:  %h", data);
        $display("Output: %h", out);
    end
endmodule
