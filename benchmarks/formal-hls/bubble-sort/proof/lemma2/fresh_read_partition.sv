`default_nettype none
module child_formal_top(input wire ap_clk);
`include "child_harness.svh"
    wire child_hardware_structure_signal =
        ap_rst || ($onehot(formal_fsm) && (!ap_ready || ap_done) &&
        (!A_we0 || A_ce0) &&
        (!(formal_iter0_reg || formal_iter1) ||
         (formal_j >= 11'd1 && formal_j <= boundary)) &&
        (transaction_active || (!formal_iter0_reg && !formal_iter1)) &&
        (!A_we0 || {1'b0, A_address0} < boundary));
    wire pipeline_alignment_signal =
        ap_rst ||
        ((!(formal_iter0_reg && pp_s1) ||
          right_read_address_matches_iteration_index_signal) &&
         (!(formal_iter0_reg && pp_s2) ||
          left_read_address_matches_previous_iteration_index_signal) &&
         (!A_we0 || write_address_precedes_iteration_index_signal));
    wire captured_entry_bound_signal =
        ap_rst || !transaction_active ||
        !selected_prefix_and_suffix_indices_are_valid_signal ||
        captured_entry_prefix_value_is_below_suffix_bound_signal;
    wire unread_prefix_unchanged_signal =
        ap_rst || !(transaction_active &&
        selected_prefix_and_suffix_indices_are_valid_signal &&
        selected_prefix_location_is_waiting_for_fresh_read_signal) ||
        selected_unread_prefix_location_is_unchanged_signal;
    wire unread_prefix_not_written_signal =
        ap_rst || !(transaction_active &&
        selected_prefix_and_suffix_indices_are_valid_signal &&
        selected_prefix_location_is_waiting_for_fresh_read_signal && A_we0) ||
        write_does_not_target_selected_unread_prefix_location_signal;
    wire fresh_read_partition_signal =
        ap_rst || !(transaction_active &&
        selected_prefix_and_suffix_indices_are_valid_signal &&
        selected_fresh_prefix_read_event) ||
        current_read_value_is_below_selected_old_suffix_signal;
    always @(*) assume property (boundary_is_within_array_signal);
    always @(posedge ap_clk) begin
        assume property (child_hardware_structure_signal);
        assume property (pipeline_alignment_signal);
        // Parent partition precondition at child entry.
        if (ap_start && !transaction_active &&
            selected_prefix_and_suffix_indices_are_valid_signal)
            assume property (selected_prefix_value_is_below_selected_old_suffix_on_entry_signal);
        assert property (captured_entry_bound_signal);
        assert property (unread_prefix_unchanged_signal);
        assert property (unread_prefix_not_written_signal);
        assert property (fresh_read_partition_signal);
    end
endmodule
`default_nettype wire
