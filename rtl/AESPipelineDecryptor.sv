`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 28.06.2025 10:49:57
// Design Name: 
// Module Name: AESPipelineDecryptor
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


module AESPipelineDecryptor #(
    parameter PIPE_DEPTH = 11
)(
    input  logic        clk,
    input  logic        rst,
    input  logic        start,
    input  logic [127:0] ciphertext,
    input  logic [127:0] key,
    output logic [127:0] plaintext,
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

    // Key schedule (same as encryption)
    AESKeySchedule keygen (
        .clk(clk),
        .rst(rst),
        .key(key),
        .round_keys(round_keys)
    );

    // Decryption round modules (reverse key order)
    genvar i;
    generate
        for (i = 1; i < PIPE_DEPTH; i++) begin : round_gen
            AESDecryptRound round_stage (
                .in(pipeline[i-1].state),
                .round_key(round_keys[10 - i]),
                .skip_mix(i ==10),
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
            plaintext <= 0;
        end else begin
            // Input stage: XOR with round_keys[10]
            if (start) begin
                pipeline[0].state <= ciphertext ^ round_keys[10];
                pipeline[0].round <= 1;
                pipeline[0].valid <= 1;
            end else begin
                pipeline[0].valid <= 0;
            end

            // Pipeline propagation
            for (int j = 1; j < PIPE_DEPTH; j++) begin
                if (pipeline[j-1].valid) begin
                    pipeline[j].state <= round_out[j];
                    pipeline[j].round <= pipeline[j-1].round + 1;
                    pipeline[j].valid <= 1;
                end else begin
                    pipeline[j].valid <= 0;
                end
            end

            // Output
            if (pipeline[PIPE_DEPTH-1].valid) begin
                plaintext <= pipeline[PIPE_DEPTH-1].state;
                valid_out <= 1;
            end else begin
                valid_out <= 0;
            end
        end
    end
endmodule


module AESDecryptRound (
    input  logic [127:0] in,
    input  logic [127:0] round_key,
    input  logic         skip_mix,
    output logic [127:0] out
);
    logic [127:0] isr_out, isb_out, imc_out,ark_out;

   invshiftrow u_isr (
    .data(in),
    .out(isr_out)
);

invsubbyte u_isb (
    .data(isr_out),
    .out(isb_out)
);

addroundkey u_ark (
    .state(isb_out),
    .round_key(round_key),
    .out(ark_out)
);

invMixColumns u_imc (
    .in(ark_out),
    .out(imc_out)
);

// Select MixColumns only if not final round
assign out = skip_mix ? ark_out : imc_out;

endmodule


