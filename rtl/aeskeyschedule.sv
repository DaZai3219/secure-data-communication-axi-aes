`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 26.06.2025 01:28:42
// Design Name: 
// Module Name: aeskeyschedule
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

module AESKeySchedule (
    input  logic        clk,
    input  logic        rst,
    input  logic [127:0] key,
    output logic [127:0] round_keys [0:10],
    output logic valid
);
    logic [31:0] w [0:43];
    logic [7:0] sbox [0:255];
    logic [7:0] rcon [0:10];
    logic [31:0] temp;
    
    initial $readmemh("sbox.mem", sbox);
    initial begin
        rcon[0]=8'h01; rcon[1]=8'h02; rcon[2]=8'h04;
        rcon[3]=8'h08; rcon[4]=8'h10; rcon[5]=8'h20;
        rcon[6]=8'h40; rcon[7]=8'h80; rcon[8]=8'h1B;
        rcon[9]=8'h36; rcon[10]=8'h6C;
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            for (int i = 0; i < 44; i++) w[i] <= 0;
        end else begin
            w[0] <= key[127:96];
            w[1] <= key[95:64];
            w[2] <= key[63:32];
            w[3] <= key[31:0];

            for (int i = 4; i < 44; i++) begin
                temp = w[i-1];
                if (i % 4 == 0)
                    temp = {sbox[temp[23:16]], sbox[temp[15:8]], sbox[temp[7:0]], sbox[temp[31:24]]} ^ {rcon[(i/4)-1], 24'b0};
                w[i] = w[i-4] ^ temp;
            end

            for (int i = 0; i < 11; i++) begin
                round_keys[i] = {w[4*i], w[4*i+1], w[4*i+2], w[4*i+3]}; 
            end
            valid<= 1;
        end
    end
endmodule
