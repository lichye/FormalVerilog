    localparam integer N = 1024;

    reg [1:0] cycle = 2'd0;
    always @(posedge ap_clk)
        if (cycle != 2'd3)
            cycle <= cycle + 2'd1;

    wire ap_rst   = (cycle == 2'd0);
    wire ap_start = (cycle != 2'd0);

    wire        ap_done;
    wire        ap_idle;
    wire        ap_ready;
    wire [9:0]  A_address0;
    wire        A_ce0;
    wire        A_we0;
    wire [31:0] A_d0;
    wire [9:0]  A_address1;
    wire        A_ce1;
    reg  [31:0] A_q1_pipe;
    reg  [31:0] A_q1;

    // Observation ports used only by the proof build (`FORMAL`).
    wire [2:0]  formal_top_fsm;
    wire [10:0] formal_i;
    wire [10:0] formal_indvars;
    wire [4:0]  formal_pp_fsm;
    wire [10:0] formal_j;
    wire        formal_iter0_reg;
    wire [10:0] formal_i2_reg;
    wire [10:0] formal_add_ln45_reg;
    wire        formal_donecache;
    wire [9:0]  formal_waddr2;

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
        .formal_j(formal_j),
        .formal_iter0_reg(formal_iter0_reg),
        .formal_i2_reg(formal_i2_reg),
        .formal_add_ln45_reg(formal_add_ln45_reg),
        .formal_donecache(formal_donecache),
        .formal_waddr2(formal_waddr2)
    );

    // -----------------------------------------------------------------
    // Quantified witnesses for the ACSL predicates.
    //
    // Each anyconst is arbitrary but fixed for a formal trace.  Proving the
    // associated assertion for every formal choice implements the ACSL
    // universal quantifier without expanding 1024 (or 1024^2) cases.
    // -----------------------------------------------------------------
    // Outer/inner copies of the same ACSL predicate share witnesses.  This
    // lets an assumed loop-head instance serve as the induction hypothesis
    // for the asserted copy at the next cutpoint.
    (* anyconst *) wire [9:0] part_left;
    (* anyconst *) wire [9:0] part_right;
    wire [9:0] sorted_left = part_left;
    wire [9:0] sorted_right = part_right;

    wire [10:0] acsl_boundary = 11'd1024 - formal_i;

    // The outer while head is top-level state 2.  It contains both the
    // initial i=0 check and every check reached after an inner loop exits.
    wire outer_loop_head = accepted && formal_top_fsm == 3'b010;

    // A C inner-loop head is observed only when the physical BRAM contains
    // an atomic C state.  At pipeline stage 4, the next compare/swap has
    // been read but not written, so C's j is formal_j-1.  The done-cache
    // cutpoint observes the loop-exit head after the final two writes, where
    // C's j is formal_j.
    wire inner_body_head = accepted &&
                           formal_top_fsm == 3'b100 &&
                           formal_pp_fsm == 5'b10000 &&
                           formal_iter0_reg;
    wire inner_exit_head = accepted &&
                           formal_top_fsm == 3'b100 &&
                           formal_pp_fsm == 5'b00001 &&
                           formal_donecache;
    wire inner_loop_head = inner_body_head || inner_exit_head;
    wire [10:0] acsl_j = inner_exit_head ? formal_j : formal_j - 11'd1;
    wire [9:0] acsl_j_minus_one = acsl_j[9:0] - 10'd1;

    // predicate partitioned(A, N-i, N), instantiated independently at the
    // outer and inner loop heads.
    wire outer_partition_boundary_pair_is_ordered_signal =
        (acsl_boundary <= 11'd1024) &&
        (!(({1'b0, part_left} < acsl_boundary) &&
           ({1'b0, part_right} >= acsl_boundary)) ||
         ($signed(mem_A[part_left]) <=
          $signed(mem_A[part_right])));

    wire inner_partition_boundary_pair_is_ordered_signal =
        (acsl_boundary <= 11'd1024) &&
        (!(({1'b0, part_left} < acsl_boundary) &&
           ({1'b0, part_right} >= acsl_boundary)) ||
         ($signed(mem_A[part_left]) <=
          $signed(mem_A[part_right])));

    // predicate sorted_between(A, N-i, N, N), independently instantiated
    // at the two loop heads.
    wire outer_suffix_projection_is_sorted_signal =
        (acsl_boundary <= 11'd1024) &&
        (!(({1'b0, sorted_left} >= acsl_boundary) &&
           (sorted_left < sorted_right)) ||
         ($signed(mem_A[sorted_left]) <=
          $signed(mem_A[sorted_right])));

    wire inner_suffix_projection_is_sorted_signal =
        (acsl_boundary <= 11'd1024) &&
        (!(({1'b0, sorted_left} >= acsl_boundary) &&
           (sorted_left < sorted_right)) ||
         ($signed(mem_A[sorted_left]) <=
          $signed(mem_A[sorted_right])));

    // forall m; 0 <= m < j-1 ==> A[m] <= A[j-1].
    wire inner_running_maximum_holds_signal =
        !({1'b0, part_left} < acsl_j - 11'd1) ||
        ($signed(mem_A[part_left]) <=
         $signed(mem_A[acsl_j_minus_one]));

    // ACSL postcondition: sorted(A, N). Reusing the outer sorted-suffix
    // witnesses makes the implication pointwise at ap_done.
    wire entire_array_is_sorted_signal =
        !(sorted_left < sorted_right) ||
        ($signed(mem_A[sorted_left]) <=
         $signed(mem_A[sorted_right]));

    reg accepted = 1'b0;
    wire top_control_state_is_onehot = $onehot(formal_top_fsm);
    wire inner_pipeline_state_is_onehot = $onehot(formal_pp_fsm);
    wire start_has_been_accepted = accepted;
    wire completion_and_ready_match = ap_done == ap_ready;
    wire write_enable_has_port_enable = !A_we0 || A_ce0;
    wire no_write_occurs_before_acceptance = !A_we0;
    wire live_boundary_matches_outer_index =
        formal_indvars == 11'd1024 - formal_i;
    wire scheduled_next_outer_index_is_correct =
        formal_i2_reg == formal_i + 11'd1;
    wire scheduled_next_boundary_is_correct =
        formal_add_ln45_reg == formal_indvars - 11'd1;
    wire outer_index_is_within_array_signal = formal_i <= 11'd1024;
    wire inner_index_is_positive_signal = acsl_j > 11'd0;
    wire inner_index_is_within_active_prefix_signal = acsl_j <= acsl_boundary;
    wire outer_loop_has_completed_all_passes = formal_i == 11'd1024;

    always @(posedge ap_clk) begin
        if (ap_rst) accepted <= 1'b0;
        else if (ap_start && formal_top_fsm == 3'b001) accepted <= 1'b1;
    end
