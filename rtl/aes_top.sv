`timescale 1ns / 1ps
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

    // Clock enable signals for each stage
    logic [PIPE_DEPTH-1:0] ce;
    logic key_valid;

    // Key schedule (generates round_keys)
    AESKeySchedule keygen (
        .clk(clk),
        .rst(rst),
        .key(key),
        .round_keys(round_keys),
        .valid(key_valid)
    );

    // AES Round Logic (Gated)
    genvar i;
    generate
        for (i = 1; i < PIPE_DEPTH; i++) begin : round_gen
            AESRoundGated round_stage (
                .enable(pipeline[i-1].valid),
                .in(pipeline[i-1].state),
                .round_key(round_keys[i]),
                .skip_mix(i == 10),
                .out(round_out[i])
            );
        end
    endgenerate

    // Pipeline Update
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
            // Clock enable logic
            ce[0] = start && key_valid;
            for (int j = 1; j < PIPE_DEPTH; j++) begin
                ce[j] = pipeline[j-1].valid;
            end

            // Stage 0: AddRoundKey
            if (ce[0]) begin
                pipeline[0].state <= plaintext ^ round_keys[0];
                pipeline[0].round <= 1;
                pipeline[0].valid <= 1;
            end else begin
                pipeline[0].valid <= 0;
            end

            // Update pipeline stages
            for (int j = 1; j < PIPE_DEPTH; j++) begin
                if (ce[j]) begin
                    pipeline[j].state <= round_out[j];
                    pipeline[j].round <= pipeline[j-1].round + 1;
                    pipeline[j].valid <= 1;
                end else begin
                    pipeline[j].valid <= 0;
                end
            end

            // Output
            if (pipeline[PIPE_DEPTH-1].valid) begin
                ciphertext <= pipeline[PIPE_DEPTH-1].state;
                valid_out <= 1;
            end else begin
                valid_out <= 0;
            end
        end
    end
endmodule

module AESRoundGated (
    input  logic        enable,
    input  logic [127:0] in,
    input  logic [127:0] round_key,
    input  logic         skip_mix,
    output logic [127:0] out
);
    logic [127:0] sb_out, sr_out, mc_out, ark_out;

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
        .out(ark_out)
    );

    assign out = enable ? ark_out : 128'd0;
endmodule
