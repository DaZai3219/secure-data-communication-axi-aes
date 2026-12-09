`timescale 1ns / 1ps

module tb_axi_uart_tx;

    logic clk, rst;
    logic [7:0] tdata;
    logic       tvalid;
    logic       tx, tx_done;

    // Instantiate wrapper
    axi_uart_tx_wrapper uut (
        .aclk(clk),
        .rst(rst),
        .m_axis_tdata(tdata),
        .m_axis_tvalid(tvalid),
        .tx(tx),
        .tx_done(tx_done)
    );

    // Clock: 10ns period = 100 MHz
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
        tvalid = 0;
        tdata = 8'h00;

        #20 rst = 0;

        // Send byte 1
        @(posedge clk);
        tdata  = 8'h41;  // ASCII 'A'
        tvalid = 1;

        @(posedge clk);
        tvalid = 0;

        wait(tx_done);  // Wait until UART finishes transmitting

        // Send byte 2
        repeat(1000) @(posedge clk);  // simulate time delay between bytes

        @(posedge clk);
        tdata  = 8'h42;  // ASCII 'B'
        tvalid = 1;

        @(posedge clk);
        tvalid = 0;

        wait(tx_done);

        $display("Test finished at %t", $time);
        $finish;
    end

endmodule
