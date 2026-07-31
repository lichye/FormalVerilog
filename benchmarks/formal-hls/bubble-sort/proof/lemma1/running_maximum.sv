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
    wire running_maximum_signal =
        ap_rst || !((body_head || exit_head) && logical_j > 11'd0 &&
        {1'b0, prefix_index} < logical_j - 11'd1) ||
        selected_prefix_value_is_below_running_maximum_signal;
    always @(*) assume property (boundary_is_within_array_signal);
    always @(posedge ap_clk) begin
        assume property (child_hardware_structure_signal);
        assert property (running_maximum_signal);
    end
endmodule
`default_nettype wire
