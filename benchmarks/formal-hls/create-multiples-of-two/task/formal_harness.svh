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

    wire [31:0] A_Addr_A;
    wire A_EN_A;
    wire [3:0] A_WEN_A;
    wire [31:0] A_Din_A;
    wire [31:0] A_Dout_A = 32'd0;
    wire A_Clk_A;
    wire A_Rst_A;

    wire [1:0] formal_fsm;
    wire [9:0] formal_loop_i;
    wire formal_iter0;
    wire formal_iter1;
    wire [9:0] formal_write_i;
    wire formal_start_int;

    reg [31:0] mem_A [0:N-1];

    wire write_commit = A_EN_A && A_WEN_A == 4'hf;
    wire [9:0] write_index = A_Addr_A[11:2];

    always @(posedge ap_clk)
        if (write_commit)
            mem_A[write_index] <= A_Din_A;

    create_multiples_of_two dut (
        .ap_clk(ap_clk),
        .ap_rst(ap_rst),
        .ap_start(ap_start),
        .ap_done(ap_done),
        .ap_idle(ap_idle),
        .ap_ready(ap_ready),
        .A_Addr_A(A_Addr_A),
        .A_EN_A(A_EN_A),
        .A_WEN_A(A_WEN_A),
        .A_Din_A(A_Din_A),
        .A_Dout_A(A_Dout_A),
        .A_Clk_A(A_Clk_A),
        .A_Rst_A(A_Rst_A),
        .formal_fsm(formal_fsm),
        .formal_loop_i(formal_loop_i),
        .formal_iter0(formal_iter0),
        .formal_iter1(formal_iter1),
        .formal_write_i(formal_write_i),
        .formal_start_int(formal_start_int)
    );

    (* anyconst *) wire [9:0] selected_index;
    wire [31:0] selected_expected_value =
        {21'd0, selected_index, 1'b0};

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
