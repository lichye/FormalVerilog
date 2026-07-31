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
    wire selected_old_suffix_pair_is_relevant =
        boundary <= {1'b0, prefix_index} && prefix_index < frame_index;
    wire old_suffix_sorted_signal =
        ap_rst || !transaction_active ||
        !selected_old_suffix_pair_is_relevant ||
        selected_old_suffix_pair_is_sorted_signal;
    always @(*) assume property (boundary_is_within_array_signal);
    always @(posedge ap_clk) begin
        assume property (child_hardware_structure_signal);
        if (ap_start && !transaction_active &&
            selected_old_suffix_pair_is_relevant)
            assume property (selected_old_suffix_pair_is_sorted_signal);
        assert property (old_suffix_sorted_signal);
    end
endmodule
`default_nettype wire
