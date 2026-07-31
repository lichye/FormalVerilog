    localparam integer N = 1024;

    reg [2:0] reset_cycle = 0;
    reg stop_start = 0;
    always @(posedge ap_clk) begin
        if (reset_cycle != 7)
            reset_cycle <= reset_cycle + 1;
        if (ap_ready)
            stop_start <= 1;
    end
    wire ap_rst = reset_cycle < 4;
    wire ap_start = !ap_rst && !stop_start;
    wire ap_done, ap_idle, ap_ready;

    (* anyconst *) wire [9:0] outer_i;
    wire [10:0] initial_j = {1'b0, outer_i} + 11'd1;

    // The child is called only for a nonfinal outer-loop index.
    always @(*)
        assume property (outer_i < 10'd1023);

    wire [31:0] A_Addr_A, A_Addr_B;
    wire A_EN_A, A_EN_B;
    wire [3:0] A_WEN_A, A_WEN_B;
    wire [31:0] A_Din_A, A_Din_B;
    reg [31:0] A_Dout_A, A_Dout_B;

    wire [4:0] formal_fsm;
    wire [10:0] formal_j;
    wire formal_iter0, formal_iter0_reg, formal_iter1;
    wire [9:0] formal_i;
    wire [10:0] formal_start_j;
    wire [9:0] formal_read_i, formal_read_j;
    wire [31:0] formal_left_data, formal_right_data;
    wire formal_swap, formal_start_int;

    reg signed [31:0] mem_A [0:N-1];
    always @(posedge ap_clk) begin
        if (A_EN_A && A_WEN_A == 0 && formal_fsm == 5'd2)
            A_Dout_A <= mem_A[A_Addr_A[11:2]];
        if (A_EN_B && A_WEN_B == 0 && formal_fsm == 5'd2)
            A_Dout_B <= mem_A[A_Addr_B[11:2]];
        if (A_EN_A && A_WEN_A == 4'hf)
            mem_A[A_Addr_A[11:2]] <= A_Din_A;
        if (A_EN_B && A_WEN_B == 4'hf)
            mem_A[A_Addr_B[11:2]] <= A_Din_B;
    end

    exchange_sort_exchange_sort_Pipeline_VITIS_LOOP_45_2 dut (
        .ap_clk(ap_clk), .ap_rst(ap_rst), .ap_start(ap_start),
        .ap_done(ap_done), .ap_idle(ap_idle), .ap_ready(ap_ready),
        .indvars_iv(initial_j), .zext_ln34(outer_i),
        .A_Addr_A(A_Addr_A), .A_EN_A(A_EN_A), .A_WEN_A(A_WEN_A),
        .A_Din_A(A_Din_A), .A_Dout_A(A_Dout_A),
        .A_Addr_B(A_Addr_B), .A_EN_B(A_EN_B), .A_WEN_B(A_WEN_B),
        .A_Din_B(A_Din_B), .A_Dout_B(A_Dout_B),
        .formal_fsm(formal_fsm), .formal_j(formal_j),
        .formal_iter0(formal_iter0),
        .formal_iter0_reg(formal_iter0_reg),
        .formal_iter1(formal_iter1), .formal_i(formal_i),
        .formal_start_j(formal_start_j),
        .formal_read_i(formal_read_i), .formal_read_j(formal_read_j),
        .formal_left_data(formal_left_data),
        .formal_right_data(formal_right_data),
        .formal_swap(formal_swap), .formal_start_int(formal_start_int)
    );

    reg transaction_active = 0;
    always @(posedge ap_clk) begin
        if (ap_rst)
            transaction_active <= 0;
        else begin
            if (ap_start && ap_idle)
                transaction_active <= 1;
            if (ap_ready)
                transaction_active <= 0;
        end
    end

    (* anyconst *) wire [9:0] selected_index;
    (* anyconst *) wire [9:0] selected_other_index;
    (* anyconst *) wire signed [31:0] selected_lower_bound;
    reg [31:0] selected_entry_value;
    reg [31:0] selected_other_entry_value;
    always @(posedge ap_clk)
        if (!ap_rst && ap_start && ap_idle) begin
            selected_entry_value <= mem_A[selected_index];
            selected_other_entry_value <= mem_A[selected_other_index];
        end

    wire iteration_commit = transaction_active &&
        formal_iter1 && formal_fsm == 5'd1;
    wire current_iteration_in_flight = transaction_active &&
        ((formal_fsm == 5'd8) || (formal_fsm == 5'd16) ||
         (formal_fsm == 5'd1 && formal_iter1));
    wire [10:0] processed_boundary =
        current_iteration_in_flight ? {1'b0, formal_read_j} : formal_j;
    wire comparison_data_valid = transaction_active &&
        ((formal_iter0_reg && formal_fsm == 5'd16) ||
         iteration_commit);
    wire child_completion_event =
        ap_done && ap_ready && transaction_active;
