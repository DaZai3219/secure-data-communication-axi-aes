`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.07.2025 11:39:13
// Design Name: 
// Module Name: tb_axi4slave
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

module tb_axi4s_slave_uart_wrapper;

    logic clk, rst;

    // AXI4S interface
    logic [7:0]   tdata;
    logic         tvalid;
    logic         tready;
    logic         tlast;

    // Outputs from DUT
    logic [127:0] data_out;
    logic         block_valid;

    // Instantiate the DUT
    axi4s_slave_uart_wrapper dut (
        .clk(clk),
        .rst(rst),
        .tdata(tdata),
        .tvalid(tvalid),
        .tlast(tlast),
        .tready(tready),
        .data_out(data_out),
        .block_valid(block_valid)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Test sequence
    initial begin
        clk = 0;
        rst = 1;
        tvalid = 0;
        tdata = 8'h00;
        tlast = 0;

        #20 rst = 0;

        // Send 2 blocks
        repeat (2) begin
            for (int i = 0; i < 16; i++) begin
                @(posedge clk);
                tdata  = i;
                tvalid = 1;
                @(posedge clk);
                tvalid = 0;
                repeat(2) @(posedge clk);
            end
            @(posedge clk);
        end

        @(posedge clk);
        $finish;
    end

    // Monitor output
    always_ff @(posedge clk) begin
        if (block_valid)
            $display("Block received: %h at time %t", data_out, $time);
    end
endmodule



