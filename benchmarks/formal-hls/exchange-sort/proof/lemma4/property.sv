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
    wire child_entry_contract_preconditions_hold_signal =
        ap_rst || formal_parent_fsm != 5'd8 ||
        (child_entry_prefix_to_suffix_relation &&
         child_entry_sorted_prefix_relation);

    wire child_places_suffix_minimum_signal =
        {1'b0, selected_right_index} < {1'b0, formal_outer_i} ||
        $signed(mem_A[formal_outer_i]) <=
        $signed(mem_A[selected_right_index]);
    wire child_preserves_old_prefix_lower_bound_signal =
        !(({1'b0, selected_left_index} < {1'b0, formal_outer_i}) &&
          ({1'b0, selected_right_index} >= {1'b0, formal_outer_i})) ||
        $signed(mem_A[selected_left_index]) <=
        $signed(mem_A[selected_right_index]);
    wire child_preserves_old_sorted_prefix_signal =
        !(selected_left_index < selected_right_index &&
          {1'b0, selected_right_index} < {1'b0, formal_outer_i}) ||
        $signed(mem_A[selected_left_index]) <=
        $signed(mem_A[selected_right_index]);
    wire child_places_suffix_minimum_at_handoff_signal =
        ap_rst || !child_completion_handoff ||
        child_places_suffix_minimum_signal;
    wire child_preserves_prefix_to_suffix_at_handoff_signal =
        ap_rst || !child_completion_handoff ||
        !child_entry_prefix_to_suffix_relation ||
        child_preserves_old_prefix_lower_bound_signal;
    wire child_preserves_sorted_prefix_at_handoff_signal =
        ap_rst || !child_completion_handoff ||
        !child_entry_sorted_prefix_relation ||
        child_preserves_old_sorted_prefix_signal;

    always @(posedge ap_clk) begin
        // Parent structure was proved in lemma0.
        assume property (parent_control_state_is_onehot_signal);
        assume property (outer_index_is_within_array_signal);
        assume property (child_live_in_matches_outer_index_signal);
        assume property (scheduled_outer_step_is_correct_signal);
        assume property (outer_loop_exit_test_matches_index_signal);
        assume property (child_execution_has_nonfinal_outer_index_signal);
        assume property (child_done_handoff_is_ready_signal);

        // Child completion contracts were proved through lemma3.
        assume property (child_places_suffix_minimum_at_handoff_signal);
        assume property (child_preserves_prefix_to_suffix_at_handoff_signal);
        assume property (child_preserves_sorted_prefix_at_handoff_signal);

        assert property (child_entry_contract_preconditions_hold_signal);
        assert property (outer_loop_invariant_bundle_signal);
    end
endmodule

`default_nettype wire
