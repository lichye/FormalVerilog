`default_nettype none
module parent_formal_top(input wire ap_clk);
`include "parent_harness.svh"
    wire parent_hardware_structure_signal =
        ap_rst || ($onehot(formal_top_fsm) && $onehot(formal_pp_fsm) &&
        ap_done == ap_ready && (!A_we0 || A_ce0) &&
        (formal_top_fsm == 3'b001 || start_has_been_accepted) &&
        (!(start_has_been_accepted && formal_top_fsm != 3'b001) ||
         (formal_indvars == active_prefix_boundary &&
          formal_i <= 11'd1024 && formal_indvars <= 11'd1024 &&
          (formal_top_fsm != 3'b100 ||
           (formal_indvars > 11'd0 &&
            formal_i2_reg == formal_i + 11'd1 &&
            formal_add_ln45_reg == formal_indvars - 11'd1)))));
    wire child_contract_at_handoff_signal =
        !child_completion_handoff || child_completion_postcondition_signal;
    wire outer_loop_invariant_signal =
        ap_rst || !outer_loop_head || outer_loop_invariant_bundle_signal;
    always @(posedge ap_clk) begin
        assume property (parent_hardware_structure_signal);
        // Child contract proved in lemma4; consume it only at handoff.
        assume property (child_contract_at_handoff_signal);
        assert property (outer_loop_invariant_signal);
    end
endmodule
`default_nettype wire
