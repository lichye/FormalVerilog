    localparam integer N = 1024;

    reg [2:0] reset_cycle = 3'd0;
    reg stop_start = 1'b0;
    always @(posedge ap_clk) begin
        if (reset_cycle != 3'd7)
            reset_cycle <= reset_cycle + 3'd1;
        if (ap_ready)
            stop_start <= 1'b1;
    end

    wire ap_rst = reset_cycle < 3'd4;
    wire ap_start = !ap_rst && !stop_start;
    wire ap_done;
    wire ap_idle;
    wire ap_ready;

    wire [31:0] xs_Addr_A;
    wire xs_EN_A;
    wire [3:0] xs_WEN_A;
    wire [31:0] xs_Din_A;
    reg [31:0] xs_Dout_A;
    wire xs_Clk_A;
    wire xs_Rst_A;

    wire [31:0] ys_Addr_A;
    wire ys_EN_A;
    wire [3:0] ys_WEN_A;
    wire [31:0] ys_Din_A;
    wire [31:0] ys_Dout_A = 32'd0;
    wire ys_Clk_A;
    wire ys_Rst_A;

    wire [1:0] formal_fsm;
    wire [9:0] formal_loop_i;
    wire formal_iter0;
    wire formal_iter1;
    wire formal_iter2;
    wire [9:0] formal_write_i;
    wire [9:0] formal_reverse_i;
    wire [31:0] formal_xs_data;
    wire formal_start_int;

    reg [31:0] mem_xs [0:N-1];
    reg [31:0] mem_ys [0:N-1];

    always @(posedge ap_clk)
        if (xs_EN_A)
            xs_Dout_A <= mem_xs[xs_Addr_A[11:2]];

    wire write_commit = ys_EN_A && ys_WEN_A == 4'hf;
    wire [9:0] write_index = ys_Addr_A[11:2];

    always @(posedge ap_clk)
        if (write_commit)
            mem_ys[write_index] <= ys_Din_A;

    reverse_symbols dut (
        .ap_clk(ap_clk),
        .ap_rst(ap_rst),
        .ap_start(ap_start),
        .ap_done(ap_done),
        .ap_idle(ap_idle),
        .ap_ready(ap_ready),
        .xs_Addr_A(xs_Addr_A),
        .xs_EN_A(xs_EN_A),
        .xs_WEN_A(xs_WEN_A),
        .xs_Din_A(xs_Din_A),
        .xs_Dout_A(xs_Dout_A),
        .xs_Clk_A(xs_Clk_A),
        .xs_Rst_A(xs_Rst_A),
        .ys_Addr_A(ys_Addr_A),
        .ys_EN_A(ys_EN_A),
        .ys_WEN_A(ys_WEN_A),
        .ys_Din_A(ys_Din_A),
        .ys_Dout_A(ys_Dout_A),
        .ys_Clk_A(ys_Clk_A),
        .ys_Rst_A(ys_Rst_A),
        .formal_fsm(formal_fsm),
        .formal_loop_i(formal_loop_i),
        .formal_iter0(formal_iter0),
        .formal_iter1(formal_iter1),
        .formal_iter2(formal_iter2),
        .formal_write_i(formal_write_i),
        .formal_reverse_i(formal_reverse_i),
        .formal_xs_data(formal_xs_data),
        .formal_start_int(formal_start_int)
    );

    (* anyconst *) wire [9:0] selected_index;
    wire [9:0] selected_reverse_index = 10'd1023 - selected_index;
    wire [31:0] selected_expected_value =
        mem_xs[selected_reverse_index];

    reg [10:0] committed_prefix_boundary = 11'd0;
    reg have_committed_write = 1'b0;
    reg transaction_result_is_observable = 1'b0;
    always @(posedge ap_clk) begin
        if (ap_rst) begin
            committed_prefix_boundary <= 11'd0;
            have_committed_write <= 1'b0;
            transaction_result_is_observable <= 1'b0;
        end else begin
            if (write_commit) begin
                committed_prefix_boundary <=
                    {1'b0, write_index} + 11'd1;
                have_committed_write <= 1'b1;
            end
            if (ap_done && have_committed_write)
                transaction_result_is_observable <= 1'b1;
        end
    end
