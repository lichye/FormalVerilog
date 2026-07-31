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

    always @(posedge ap_clk) begin
        assert property (parent_control_state_is_onehot_signal);
        assert property (outer_index_is_within_array_signal);
        assert property (child_live_in_matches_outer_index_signal);
        assert property (scheduled_outer_step_is_correct_signal);
        assert property (outer_loop_exit_test_matches_index_signal);
        assert property (child_execution_has_nonfinal_outer_index_signal);
        assert property (child_done_handoff_is_ready_signal);
    end
endmodule

`default_nettype wire
