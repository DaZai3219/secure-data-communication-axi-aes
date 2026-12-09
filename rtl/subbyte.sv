`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 26.06.2025 01:12:44
// Design Name: 
// Module Name: subbyte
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


module subbyte(input logic [127:0] data, output logic [127:0]out);
        logic [7:0] sbox [0:255];
        always_comb begin
        $readmemh("sbox.mem", sbox);
        for (int i = 0; i < 16; i++) begin
            out[i*8 +: 8] = sbox[data[i*8 +:8]];
        end
     end
endmodule
