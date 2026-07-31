    localparam integer N = 1024;

    reg [1:0] reset_cycle = 2'd0;
    always @(posedge ap_clk)
        if (reset_cycle != 2'd3)
            reset_cycle <= reset_cycle + 2'd1;

    wire ap_rst = reset_cycle == 2'd0;
    wire ap_start = reset_cycle != 2'd0;

    wire ap_done;
    wire ap_idle;
    wire ap_ready;
    wire [9:0] A_address0;
    wire A_ce0;
    wire A_we0;
    wire [31:0] A_d0;
    wire [9:0] A_address1;
    wire A_ce1;
    reg [31:0] A_q1_pipe;
    reg [31:0] A_q1;

    wire [2:0] formal_top_fsm;
    wire [10:0] formal_i;
    wire [10:0] formal_indvars;
    wire [4:0] formal_pp_fsm;
    wire [10:0] formal_i2_reg;
    wire [10:0] formal_add_ln45_reg;

    reg [31:0] mem_A [0:N-1];
    always @(posedge ap_clk) begin
        if (A_ce0 && A_we0)
            mem_A[A_address0] <= A_d0;
        if (A_ce1)
            A_q1_pipe <= mem_A[A_address1];
        A_q1 <= A_q1_pipe;
    end

    bubble_sort_top dut (
        .ap_clk(ap_clk),
        .ap_rst(ap_rst),
        .ap_start(ap_start),
        .ap_done(ap_done),
        .ap_idle(ap_idle),
        .ap_ready(ap_ready),
        .A_address0(A_address0),
        .A_ce0(A_ce0),
        .A_we0(A_we0),
        .A_d0(A_d0),
        .A_address1(A_address1),
        .A_ce1(A_ce1),
        .A_q1(A_q1),
        .formal_top_fsm(formal_top_fsm),
        .formal_i(formal_i),
        .formal_indvars(formal_indvars),
        .formal_pp_fsm(formal_pp_fsm),
        .formal_i2_reg(formal_i2_reg),
        .formal_add_ln45_reg(formal_add_ln45_reg),
        .formal_j(),
        .formal_iter0_reg(),
        .formal_iter1(),
        .formal_pp_start_int(),
        .formal_tmp_reg(),
        .formal_load1_reg(),
        .formal_waddr1(),
        .formal_waddr2(),
        .formal_icmp57(),
        .formal_icmp56(),
        .formal_add57(),
        .formal_donecache(),
        .formal_jnextreg(),
        .formal_loopinit()
    );

    (* anyconst *) wire [9:0] selected_prefix_index;
    (* anyconst *) wire [9:0] selected_suffix_index;

    reg start_has_been_accepted = 1'b0;
    always @(posedge ap_clk) begin
        if (ap_rst)
            start_has_been_accepted <= 1'b0;
        else if (ap_start && formal_top_fsm == 3'b001)
            start_has_been_accepted <= 1'b1;
    end

    wire [10:0] active_prefix_boundary =
        11'd1024 - formal_i;
    wire outer_loop_head =
        start_has_been_accepted && formal_top_fsm == 3'b010;
    wire child_completion_handoff =
        outer_loop_head && formal_i > 11'd0;

    // Named parent structure signals.
    wire top_control_state_is_onehot_signal =
        $onehot(formal_top_fsm);
    wire child_pipeline_state_is_onehot_signal =
        $onehot(formal_pp_fsm);
    wire completion_and_ready_match_signal =
        ap_done == ap_ready;
    wire write_enable_has_port_enable_signal =
        !A_we0 || A_ce0;
    wire transaction_is_accepted_outside_idle_signal =
        start_has_been_accepted;
    wire live_boundary_matches_outer_index_signal =
        formal_indvars == active_prefix_boundary;
    wire outer_index_is_within_array_signal =
        formal_i <= 11'd1024;
    wire active_prefix_boundary_is_within_array_signal =
        formal_indvars <= 11'd1024;
    wire active_child_has_nonempty_prefix_signal =
        formal_indvars > 11'd0;
    wire scheduled_next_outer_index_is_correct_signal =
        formal_i2_reg == formal_i + 11'd1;
    wire scheduled_next_boundary_is_correct_signal =
        formal_add_ln45_reg == formal_indvars - 11'd1;

    // Named Frama-C predicates and the final postcondition.
    wire active_prefix_is_below_established_suffix_signal =
        !(({1'b0, selected_prefix_index} < active_prefix_boundary) &&
          ({1'b0, selected_suffix_index} >= active_prefix_boundary)) ||
        ($signed(mem_A[selected_prefix_index]) <=
         $signed(mem_A[selected_suffix_index]));
    wire established_suffix_is_sorted_signal =
        !(({1'b0, selected_prefix_index} >= active_prefix_boundary) &&
          (selected_prefix_index < selected_suffix_index)) ||
        ($signed(mem_A[selected_prefix_index]) <=
         $signed(mem_A[selected_suffix_index]));
    wire entire_array_is_sorted_signal =
        !(selected_prefix_index < selected_suffix_index) ||
        ($signed(mem_A[selected_prefix_index]) <=
         $signed(mem_A[selected_suffix_index]));

    wire child_completion_postcondition_signal =
        active_prefix_is_below_established_suffix_signal &&
        established_suffix_is_sorted_signal;
    wire outer_loop_invariant_bundle_signal =
        outer_index_is_within_array_signal &&
        active_prefix_is_below_established_suffix_signal &&
        established_suffix_is_sorted_signal;
    wire outer_loop_has_completed_all_passes_signal =
        formal_i == 11'd1024;
    wire final_boundary_is_zero_signal =
        active_prefix_boundary == 11'd0;
