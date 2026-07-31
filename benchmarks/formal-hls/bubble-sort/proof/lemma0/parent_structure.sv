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
    always @(posedge ap_clk)
        assert property (parent_hardware_structure_signal);
endmodule
`default_nettype wire
