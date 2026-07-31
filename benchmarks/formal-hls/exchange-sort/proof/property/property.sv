`default_nettype none

module parent_formal_top(input wire ap_clk);
`include "parent_harness.svh"

    wire parent_control_state_is_onehot_signal =
        ap_rst || $onehot(formal_parent_fsm);
    wire outer_index_is_within_array_signal =
        ap_rst || formal_outer_i <= 10'd1023;
    wire child_live_in_matches_outer_index_signal =
        ap_rst || formal_parent_fsm == 5'd1 ||
        formal_inner_start_j == {1'b0, formal_outer_i} + 11'd1;
    wire scheduled_outer_step_is_correct_signal =
        ap_rst ||
        (((formal_parent_fsm != 5'd8 &&
           formal_parent_fsm != 5'd16) ||
          formal_scheduled_outer_i == formal_outer_i + 10'd1) &&
         (formal_parent_fsm != 5'd16 ||
          formal_scheduled_inner_start_j ==
              formal_inner_start_j + 11'd1));
    wire outer_loop_exit_test_matches_index_signal =
        ap_rst || formal_parent_fsm != 5'd4 ||
        formal_outer_loop_exit == (formal_outer_i == 10'd1023);
    wire child_execution_has_nonfinal_outer_index_signal =
        ap_rst ||
        (formal_parent_fsm != 5'd8 &&
         formal_parent_fsm != 5'd16) ||
        formal_outer_i < 10'd1023;
    wire child_done_handoff_is_ready_signal =
        ap_rst ||
        !(formal_parent_fsm == 5'd8 && formal_child_done) ||
        formal_child_ready;

    wire placed_prefix_is_below_remaining_suffix_signal =
        !(({1'b0, selected_left_index} < {1'b0, formal_outer_i}) &&
          ({1'b0, selected_right_index} >= {1'b0, formal_outer_i})) ||
        $signed(mem_A[selected_left_index]) <=
        $signed(mem_A[selected_right_index]);
    wire placed_prefix_is_sorted_signal =
        !(selected_left_index < selected_right_index &&
          {1'b0, selected_right_index} < {1'b0, formal_outer_i}) ||
        $signed(mem_A[selected_left_index]) <=
        $signed(mem_A[selected_right_index]);
    wire outer_loop_invariant_bundle_signal =
        ap_rst || !outer_loop_observation ||
        (outer_index_is_within_array_signal &&
         placed_prefix_is_below_remaining_suffix_signal &&
         placed_prefix_is_sorted_signal);
    wire completion_reaches_final_outer_index_signal =
        ap_rst || !ap_done || formal_outer_i == 10'd1023;
    wire entire_array_is_sorted_signal =
        ap_rst || !ap_done ||
        !(selected_left_index < selected_right_index) ||
        $signed(mem_A[selected_left_index]) <=
        $signed(mem_A[selected_right_index]);

    always @(posedge ap_clk) begin
        // Parent structure and outer invariants were proved earlier.
        assume property (parent_control_state_is_onehot_signal);
        assume property (outer_index_is_within_array_signal);
        assume property (child_live_in_matches_outer_index_signal);
        assume property (scheduled_outer_step_is_correct_signal);
        assume property (outer_loop_exit_test_matches_index_signal);
        assume property (child_execution_has_nonfinal_outer_index_signal);
        assume property (child_done_handoff_is_ready_signal);
        assume property (outer_loop_invariant_bundle_signal);

        assert property (completion_reaches_final_outer_index_signal);
        assert property (entire_array_is_sorted_signal);
    end
endmodule

`default_nettype wire
