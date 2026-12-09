`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 26.06.2025 01:13:17
// Design Name: 
// Module Name: shiftrow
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
module shiftrow (
    input  logic [127:0] data,
    output logic [127:0] out
);
    logic [7:0] s[0:15];  // Unpacked input
    logic [7:0] t[0:15];  // Shifted output

    always_comb begin
    //row0
    // Row 0: No shift
        out[127:120] = data[127:120]; // B0
        out[95:88]   = data[95:88];   // B4
        out[63:56]   = data[63:56];   // B8
        out[31:24]   = data[31:24];   // B12
        
        // Row 1: Left shift by 1
        out[119:112] = data[87:80];   // B5
        out[87:80]   = data[55:48];   // B9
        out[55:48]   = data[23:16];   // B13
        out[23:16]   = data[119:112]; // B1
        
        // Row 2: Left shift by 2
        out[111:104] = data[47:40];   // B10
        out[79:72]   = data[15:8];    // B14
        out[47:40]   = data[111:104]; // B2
        out[15:8]    = data[79:72];   // B6
        
        // Row 3: Left shift by 3
        out[103:96]  = data[7:0];     // B15
        out[71:64]   = data[103:96];  // B3
        out[39:32]   = data[71:64];   // B7
        out[7:0]     = data[39:32];   // B11
    end
endmodule



