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

    wire [31:0] A_Addr_A, A_Addr_B;
    wire A_EN_A, A_EN_B;
    wire [3:0] A_WEN_A, A_WEN_B;
    wire [31:0] A_Din_A, A_Din_B;
    (* anyseq *) wire [31:0] A_Dout_A;
    (* anyseq *) wire [31:0] A_Dout_B;

    wire [4:0] formal_parent_fsm;
    wire [9:0] formal_outer_i;
    wire [10:0] formal_inner_start_j;
    wire formal_child_start, formal_child_done, formal_child_ready;
    wire [9:0] formal_scheduled_outer_i;
    wire [10:0] formal_scheduled_inner_start_j;
    wire formal_outer_loop_exit;

    reg signed [31:0] mem_A [0:N-1];
    always @(posedge ap_clk) begin
        if (!formal_child_ready && !formal_child_done &&
            A_EN_A && A_WEN_A == 4'hf)
            mem_A[A_Addr_A[11:2]] <= A_Din_A;
        if (!formal_child_ready && !formal_child_done &&
            A_EN_B && A_WEN_B == 4'hf)
            mem_A[A_Addr_B[11:2]] <= A_Din_B;
    end

    exchange_sort dut (
        .ap_clk(ap_clk), .ap_rst(ap_rst), .ap_start(ap_start),
        .ap_done(ap_done), .ap_idle(ap_idle), .ap_ready(ap_ready),
        .A_Addr_A(A_Addr_A), .A_EN_A(A_EN_A), .A_WEN_A(A_WEN_A),
        .A_Din_A(A_Din_A), .A_Dout_A(A_Dout_A), .A_Clk_A(),
        .A_Rst_A(),
        .A_Addr_B(A_Addr_B), .A_EN_B(A_EN_B), .A_WEN_B(A_WEN_B),
        .A_Din_B(A_Din_B), .A_Dout_B(A_Dout_B), .A_Clk_B(),
        .A_Rst_B(),
        .formal_parent_fsm(formal_parent_fsm),
        .formal_outer_i(formal_outer_i),
        .formal_inner_start_j(formal_inner_start_j),
        .formal_child_start(formal_child_start),
        .formal_child_done(formal_child_done),
        .formal_child_ready(formal_child_ready),
        .formal_scheduled_outer_i(formal_scheduled_outer_i),
        .formal_scheduled_inner_start_j(
            formal_scheduled_inner_start_j),
        .formal_outer_loop_exit(formal_outer_loop_exit)
    );

    (* anyconst *) wire [9:0] selected_left_index;
    (* anyconst *) wire [9:0] selected_right_index;

    reg child_entry_prefix_to_suffix_relation;
    reg child_entry_sorted_prefix_relation;
    always @(posedge ap_clk) begin
        if (!ap_rst && formal_parent_fsm == 5'd4 &&
            !formal_outer_loop_exit) begin
            child_entry_prefix_to_suffix_relation <=
                !(({1'b0, selected_left_index} <
                   {1'b0, formal_outer_i}) &&
                  ({1'b0, selected_right_index} >=
                   {1'b0, formal_outer_i})) ||
                $signed(mem_A[selected_left_index]) <=
                $signed(mem_A[selected_right_index]);
            child_entry_sorted_prefix_relation <=
                !(selected_left_index < selected_right_index &&
                  {1'b0, selected_right_index} <
                  {1'b0, formal_outer_i}) ||
                $signed(mem_A[selected_left_index]) <=
                $signed(mem_A[selected_right_index]);
        end
    end

    wire outer_loop_observation =
        formal_parent_fsm == 5'd2 || formal_parent_fsm == 5'd4;
    wire child_completion_handoff =
        formal_parent_fsm == 5'd8 && formal_child_done;
