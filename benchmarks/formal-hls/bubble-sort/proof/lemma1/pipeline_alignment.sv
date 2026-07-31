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
    wire right_read_alignment_signal =
        ap_rst || !(formal_iter0_reg && pp_s1) ||
        right_read_address_matches_iteration_index_signal;
    wire left_read_alignment_signal =
        ap_rst || !(formal_iter0_reg && pp_s2) ||
        left_read_address_matches_previous_iteration_index_signal;
    wire write_alignment_signal =
        ap_rst || !A_we0 || write_address_precedes_iteration_index_signal;
    always @(*) assume property (boundary_is_within_array_signal);
    always @(posedge ap_clk) begin
        assume property (child_hardware_structure_signal);
        assert property (right_read_alignment_signal);
        assert property (left_read_alignment_signal);
        assert property (write_alignment_signal);
    end
endmodule
`default_nettype wire
