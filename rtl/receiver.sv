`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.07.2025 21:08:04
// Design Name: 
// Module Name: receiver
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

module receiver (
    input  logic        clk, rst,
    input  logic [7:0]  rx,
    input  logic [127:0] key,

    output logic [127:0] decrypted_out,
    output logic         valid_out_dec,
    output logic         block_ready
);
    logic [7:0] data_out_uart;
    logic       valid_in;
    logic [127:0] block_data;
    logic         block_valid;

    UART_RX #( .clk_freq(100_000_000), .baud_rate(9600) ) uart_rx (
        .clk(clk), .rst(rst), .rx(rx),
        .data_out(data_out_uart), .valid(valid_in)
    );

    bittoblock bb2 (
        .clk(clk), .rst(rst), .byte_ready(valid_in), .data_in(data_out_uart),
        .data_out(block_data), .block_valid(block_valid)
    );

    AESPipelineDecryptor dec (
        .clk(clk), .rst(rst), .start(block_valid),
        .ciphertext(block_data), .key(key),
        .plaintext(decrypted_out), .valid_out(valid_out_dec)
    );

    assign block_ready = block_valid;
endmodule
