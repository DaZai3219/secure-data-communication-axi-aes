`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.07.2025 11:35:02
// Design Name: 
// Module Name: AESPipelineEncryptor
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
module AESPipelineEncryptor #(
    parameter PIPE_DEPTH = 11
)(
    input  logic        clk,
    input  logic        rst,
    input  logic        start,
    input  logic [127:0] plaintext,
    input  logic [127:0] key,
    output logic [127:0] ciphertext,
    output logic        valid_out
);

    typedef struct packed {
        logic [127:0] state;
        logic [3:0]   round;
        logic         valid;
    } stage_t;

    stage_t pipeline [PIPE_DEPTH];
    logic [127:0] round_keys [0:10];
    logic [127:0] round_out [1:PIPE_DEPTH-1];

    AESKeySchedule keygen (
        .clk(clk),
        .rst(rst),
        .key(key),
        .round_keys(round_keys)
    );

    // Generate combinational AES rounds
    genvar i;
    generate
        for (i = 1; i < PIPE_DEPTH; i++) begin : round_gen
            AESRound round_stage (
                .in(pipeline[i-1].state),
                .round_key(round_keys[i]),
                .skip_mix(i == 10),
                .out(round_out[i])
            );
        end
    endgenerate

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            for (int i = 0; i < PIPE_DEPTH; i++) begin
                pipeline[i].state <= 0;
                pipeline[i].round <= 0;
                pipeline[i].valid <= 0;
            end
            valid_out <= 0;
            ciphertext <= 0;
        end else begin
            // Input stage
            if (start) begin
                pipeline[0].state <= plaintext ^ round_keys[0];
                pipeline[0].round <= 1;
                pipeline[0].valid <= 1;
            end else begin
                pipeline[0].valid <= 0;
            end

            // Pipeline stage updates
            for (int j = 1; j < PIPE_DEPTH; j++) begin
                if (pipeline[j-1].valid) begin
                    pipeline[j].state <= round_out[j];
                    pipeline[j].round <= pipeline[j-1].round + 1;
                    pipeline[j].valid <= 1;
                end else begin
                    pipeline[j].valid <= 0;
                end
            end

            // Output stage
            if (pipeline[PIPE_DEPTH-1].valid) begin
                ciphertext <= pipeline[PIPE_DEPTH-1].state;
                valid_out <= 1;
            end else begin
                valid_out <= 0;
            end
        end
    end
endmodule

module AESRound (
    input  logic [127:0] in,
    input  logic [127:0] round_key,
    input  logic         skip_mix,
    output logic [127:0] out
);
    logic [127:0] sb_out, sr_out, mc_out;

    subbyte u_sub (
        .data(in),
        .out(sb_out)
    );

    shiftrow u_shift (
        .data(sb_out),
        .out(sr_out)
    );

    MixColumns u_mix (
        .in(sr_out),
        .out(mc_out)
    );

    addroundkey u_ark (
        .state(skip_mix ? sr_out : mc_out),
        .round_key(round_key),
        .out(out)
    );
endmodule

