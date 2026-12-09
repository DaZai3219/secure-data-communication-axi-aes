// AXI4S UART TX Wrapper (Master)
module axi_uart_tx_wrapper (
    input  logic        aclk,
    input  logic        rst,                 // Active-high reset
    input  logic [7:0]  m_axis_tdata,        // AXI tdata
    input  logic        m_axis_tvalid,       // AXI tvalid
    output logic        tx,
    output logic        tx_done
);

    logic        tx_start;
    logic [7:0]  uart_data;

    typedef enum logic [1:0] {
        IDLE,
        LOAD,
        SEND
    } state_t;

    state_t state, next;

    // Instantiate UART TX with start signal (no tready)
    UART_TX #(.clk_freq(100_000_000), .baud_rate(9600)) uart_inst (
        .clk(aclk),
        .rst(rst),
        .data_in(uart_data),
        .tx_ready(tx_start),
        .tx(tx),
        .done(tx_done)
    );

    // FSM for flow control
    always_ff @(posedge aclk or posedge rst) begin
        if (rst)
            state <= IDLE;
        else
            state <= next;
    end

    always_comb begin
        next      = state;
        tx_start  = 0;

        case (state)
            IDLE: begin
                if (m_axis_tvalid)
                    next = LOAD;
            end

            LOAD: begin
                next = SEND;
            end

            SEND: begin
                tx_start = 1;
                next = IDLE;
            end
        endcase
    end

    always_ff @(posedge aclk or posedge rst) begin
        if (rst)
            uart_data <= 8'h00;
        else if (state == LOAD)
            uart_data <= m_axis_tdata;
    end

endmodule




// AXI4S UART RX Wrapper (Passive Slave)
module axi_uart_rx_wrapper #(
    parameter CLK_FREQ = 100_000_000,
    parameter BAUD_RATE = 9600
)(
    input  logic        aclk,
    input  logic        reset,

    // AXI4-Stream Interface (Slave)
    output logic [7:0]  s_axis_tdata,
    output logic        s_axis_tvalid,
    input  logic        s_axis_tready,

    // UART input
    input  logic        rx
);

    logic [7:0] data_uart;
    logic valid_uart;

    UART_RX #(
        .clk_freq(CLK_FREQ),
        .baud_rate(BAUD_RATE)
    ) uart_rx_inst (
        .clk(aclk),
        .rst(reset),
        .rx(rx),
        .data_out(data_uart),
        .valid(valid_uart)
    );

    assign s_axis_tdata  = data_uart;
    assign s_axis_tvalid = valid_uart;

endmodule

