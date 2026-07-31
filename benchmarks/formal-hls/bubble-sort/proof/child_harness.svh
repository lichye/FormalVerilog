    localparam integer N = 1024;
    // One transaction, matching the parent module's start protocol.
    reg [1:0] reset_cycle = 2'd0;
    reg stop_start = 1'b0;
    always @(posedge ap_clk) begin
        if (reset_cycle != 2'd3)
            reset_cycle <= reset_cycle + 2'd1;
        if (ap_ready)
            stop_start <= 1'b1;
    end

    wire ap_rst = (reset_cycle == 2'd0);
    wire ap_start = (reset_cycle != 2'd0) && !stop_start;

    // The parent supplies N-i as a transaction-level live-in.
    (* anyconst *) wire [10:0] boundary;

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

    wire [4:0]  formal_fsm;
    wire [10:0] formal_j;
    wire        formal_iter0_reg;
    wire        formal_iter1;
    wire        formal_start_int;
    wire [31:0] formal_tmp_reg;
    wire [31:0] formal_load1_reg;
    wire [9:0]  formal_waddr1;
    wire [9:0]  formal_waddr2;
    wire        formal_icmp57;
    wire        formal_icmp56;
    wire [9:0]  formal_add57;
    wire        formal_donecache;
    wire [10:0] formal_jnextreg;
    wire        formal_loopinit;

    reg [31:0] mem_A [0:N-1];
    always @(posedge ap_clk) begin
        if (A_ce0 && A_we0)
            mem_A[A_address0] <= A_d0;
        if (A_ce1)
            A_q1_pipe <= mem_A[A_address1];
        A_q1 <= A_q1_pipe;
    end

    bubble_sort_top_bubble_sort_top_Pipeline_VITIS_LOOP_56_2 dut (
        .ap_clk(ap_clk),
        .ap_rst(ap_rst),
        .ap_start(ap_start),
        .ap_done(ap_done),
        .ap_idle(ap_idle),
        .ap_ready(ap_ready),
        .indvars_iv7_i(boundary),
        .A_address0(A_address0),
        .A_ce0(A_ce0),
        .A_we0(A_we0),
        .A_d0(A_d0),
        .A_address1(A_address1),
        .A_ce1(A_ce1),
        .A_q1(A_q1),
        .formal_fsm(formal_fsm),
        .formal_j(formal_j),
        .formal_iter0_reg(formal_iter0_reg),
        .formal_iter1(formal_iter1),
        .formal_start_int(formal_start_int),
        .formal_tmp_reg(formal_tmp_reg),
        .formal_load1_reg(formal_load1_reg),
        .formal_waddr1(formal_waddr1),
        .formal_waddr2(formal_waddr2),
        .formal_icmp57(formal_icmp57),
        .formal_icmp56(formal_icmp56),
        .formal_add57(formal_add57),
        .formal_donecache(formal_donecache),
        .formal_jnextreg(formal_jnextreg),
        .formal_loopinit(formal_loopinit)
    );

    wire pp_s0 = formal_fsm == 5'b00001;
    wire pp_s1 = formal_fsm == 5'b00010;
    wire pp_s2 = formal_fsm == 5'b00100;
    wire pp_s3 = formal_fsm == 5'b01000;
    wire pp_s4 = formal_fsm == 5'b10000;

    wire body_head = pp_s4 && formal_iter0_reg;
    wire exit_head = pp_s0 && formal_donecache;
    wire [10:0] logical_j = exit_head ? formal_j : formal_j - 11'd1;
    wire [9:0] logical_j_minus_one = logical_j[9:0] - 10'd1;
    wire [9:0] boundary_minus_one = boundary[9:0] - 10'd1;
    wire [10:0] next_boundary = boundary - 11'd1;

    (* anyconst *) wire [9:0] prefix_index;
    (* anyconst *) wire [9:0] frame_index;
    reg [31:0] frame_value;
    reg [31:0] selected_entry_prefix_value;
    reg transaction_active = 1'b0;

    // Named property signals are the child module's formal contract.
    wire boundary_is_within_array_signal =
        boundary >= 11'd1 && boundary <= 11'd1024;
    wire pipeline_control_state_is_onehot_signal = $onehot(formal_fsm);
    wire completion_implies_done_signal = !ap_ready || ap_done;
    wire write_enable_has_port_enable_signal = !A_we0 || A_ce0;
    wire active_iteration_index_is_within_boundary_signal =
        formal_j >= 11'd1 && formal_j <= boundary;
    wire inactive_transaction_has_no_pipeline_iteration_signal =
        !formal_iter0_reg && !formal_iter1;
    wire write_address_is_in_active_prefix_signal =
        {1'b0, A_address0} < boundary;
    wire right_read_address_matches_iteration_index_signal =
        A_address1 == formal_j[9:0];
    wire left_read_address_matches_previous_iteration_index_signal =
        A_address1 == formal_j[9:0] - 10'd1;
    wire write_address_precedes_iteration_index_signal =
        {1'b0, A_address0} < formal_j;

    wire selected_prefix_value_is_below_running_maximum_signal =
        $signed(mem_A[prefix_index]) <=
        $signed(mem_A[logical_j_minus_one]);
    wire selected_prefix_value_is_below_promoted_maximum_signal =
        $signed(mem_A[prefix_index]) <=
        $signed(mem_A[boundary_minus_one]);
    wire selected_old_suffix_location_is_unchanged_signal =
        mem_A[frame_index] == frame_value;
    wire selected_prefix_value_is_below_selected_old_suffix_signal =
        $signed(mem_A[prefix_index]) <=
        $signed(mem_A[frame_index]);
    wire selected_old_suffix_pair_is_sorted_signal =
        $signed(mem_A[prefix_index]) <=
        $signed(mem_A[frame_index]);
    wire selected_next_partition_pair_is_ordered_signal =
        $signed(mem_A[prefix_index]) <=
        $signed(mem_A[frame_index]);
    wire selected_next_suffix_pair_is_sorted_signal =
        $signed(mem_A[prefix_index]) <=
        $signed(mem_A[frame_index]);
    wire selected_old_suffix_bound_is_valid_signal =
        boundary <= {1'b0, frame_index};
    wire current_read_value_is_below_selected_old_suffix_signal =
        $signed(mem_A[A_address1]) <= $signed(frame_value);
    wire loaded_right_operand_is_below_selected_old_suffix_signal =
        $signed(formal_load1_reg) <= $signed(frame_value);
    wire loaded_left_operand_is_below_selected_old_suffix_signal =
        $signed(formal_tmp_reg) <= $signed(frame_value);
    wire write_data_is_below_selected_old_suffix_signal =
        $signed(A_d0) <= $signed(frame_value);
    wire promoted_maximum_is_below_selected_old_suffix_signal =
        $signed(mem_A[boundary_minus_one]) <= $signed(frame_value);
    wire single_element_prefix_is_below_selected_old_suffix_on_entry_signal =
        $signed(mem_A[0]) <= $signed(mem_A[frame_index]);
    wire selected_prefix_and_suffix_indices_are_valid_signal =
        {1'b0, prefix_index} < boundary &&
        selected_old_suffix_bound_is_valid_signal;
    wire selected_prefix_value_is_below_selected_old_suffix_on_entry_signal =
        $signed(mem_A[prefix_index]) <= $signed(mem_A[frame_index]);
    wire selected_unread_prefix_location_is_unchanged_signal =
        mem_A[prefix_index] == selected_entry_prefix_value;
    wire captured_entry_prefix_value_is_below_suffix_bound_signal =
        $signed(selected_entry_prefix_value) <= $signed(frame_value);
    wire write_does_not_target_selected_unread_prefix_location_signal =
        A_address0 != prefix_index;
    wire selected_fresh_right_read_event =
        formal_iter0_reg && pp_s1 &&
        A_address1 == prefix_index;
    wire selected_first_left_read_event =
        formal_iter0_reg && pp_s2 &&
        formal_j == 11'd1 &&
        A_address1 == prefix_index;
    wire selected_fresh_prefix_read_event =
        selected_fresh_right_read_event ||
        selected_first_left_read_event;
    wire selected_prefix_location_is_waiting_for_fresh_read_signal =
        formal_iter0_reg &&
        ((prefix_index == 10'd0 &&
          formal_j == 11'd1 &&
          (pp_s0 || pp_s1 || pp_s2)) ||
         (prefix_index != 10'd0 &&
          formal_j <= {1'b0, prefix_index}));

    always @(posedge ap_clk) begin
        if (ap_rst) transaction_active <= 1'b0;
        else if (ap_start && !transaction_active) begin
            transaction_active <= 1'b1;
            frame_value <= mem_A[frame_index];
            selected_entry_prefix_value <= mem_A[prefix_index];
        end
    end
