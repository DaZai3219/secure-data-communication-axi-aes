`timescale 1ns / 1ps


module sender (
    input  logic        clk, rst,
    input  logic        start_enc,
    input  logic [127:0] data_in,
    input  logic         data_valid,
    input  logic [127:0] key,

    output logic        done_uart,
    output logic [7:0]  tx
);
    logic [127:0] ciphertext;
    logic [7:0]   data_out_bb;
    logic         valid, tx_ready, uart_done;
    logic         load, byte_ready;
    logic         valid_out_enc;

    AESPipelineEncryptor dut_enc (
        .clk(clk), .rst(rst), .start(start_enc),
        .plaintext(data_in), .key(key),
        .ciphertext(ciphertext), .valid_out(valid_out_enc)
    );

    blocktobit bb (
        .clk(clk), .rst(rst), .load(load), .next(uart_done),
        .data_in(ciphertext), .data_out(data_out_bb), .valid(valid)
    );

    UART_TX #( .clk_freq(100_000_000), .baud_rate(9600) ) uart_tx (
        .clk(clk), .rst(rst),
        .data_in(data_out_bb),
        .tx_ready(tx_ready), .tx(tx), .done(uart_done)
    );

    logic [3:0] byte_count;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            tx_ready     <= 0;
            load         <= 0;
            byte_ready   <= 0;
            done_uart    <= 0;
            byte_count   <= 0;
        end else begin
            if (valid_out_enc) begin
                load <= 1;
            end else begin
                load <= 0;
            end

            if (valid) begin
                tx_ready <= 1;
            end else begin
                tx_ready <= 0;
            end

            if (uart_done) begin
                byte_ready <= 1;
                byte_count <= byte_count + 1;
            end else begin
                byte_ready <= 0;
            end

            if (byte_count == 16) begin
                done_uart <= 1;
                byte_count <= 0;
            end else begin
                done_uart <= 0;
            end
        end
    end
endmodule
