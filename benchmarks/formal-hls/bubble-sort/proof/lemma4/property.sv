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
    wire completed_pass_maximum_signal =
        ap_rst || !(ap_ready && boundary > 11'd1 &&
        {1'b0, prefix_index} < boundary - 11'd1) ||
        selected_prefix_value_is_below_promoted_maximum_signal;
    wire prefix_to_old_suffix_signal =
        ap_rst || !(ap_ready && {1'b0, prefix_index} < boundary &&
        boundary <= {1'b0, frame_index}) ||
        selected_prefix_value_is_below_selected_old_suffix_signal;
    wire old_suffix_sorted_signal =
        ap_rst || !(ap_ready && boundary <= {1'b0, prefix_index} &&
        prefix_index < frame_index) ||
        selected_old_suffix_pair_is_sorted_signal;
    wire next_partition_signal =
        ap_rst || !(ap_ready && {1'b0, prefix_index} < next_boundary &&
        next_boundary <= {1'b0, frame_index}) ||
        selected_next_partition_pair_is_ordered_signal;
    wire next_suffix_signal =
        ap_rst || !(ap_ready && next_boundary <= {1'b0, prefix_index} &&
        prefix_index < frame_index) ||
        selected_next_suffix_pair_is_sorted_signal;
    always @(*) assume property (boundary_is_within_array_signal);
    always @(posedge ap_clk) begin
        assume property (child_hardware_structure_signal);
        assume property (completed_pass_maximum_signal);
        assume property (prefix_to_old_suffix_signal);
        assume property (old_suffix_sorted_signal);
        assert property (next_partition_signal);
        assert property (next_suffix_signal);
    end
endmodule
`default_nettype wire
