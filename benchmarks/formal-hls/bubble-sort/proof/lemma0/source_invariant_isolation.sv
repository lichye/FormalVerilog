`default_nettype none
module formal_top(input wire ap_clk);
`include "source_harness.svh"

    // One arbitrary fixed selector represents six separate isolation tasks.
    // For each selector value, exactly one translated Frama-C invariant is
    // asserted; no other source invariant is assumed.
    (* anyconst *) wire [2:0] selected_invariant;
    wire outer_index_range_invariant_signal =
        ap_rst || !(outer_loop_head && formal_indvars <= 11'd1024) ||
        outer_index_is_within_array_signal;
    wire outer_partition_invariant_signal =
        ap_rst || !(outer_loop_head &&
        {1'b0, part_right} == acsl_boundary &&
        {1'b0, part_right} == {1'b0, part_left} + 11'd1) ||
        outer_partition_boundary_pair_is_ordered_signal;
    wire inner_outer_index_range_invariant_signal =
        ap_rst || !inner_loop_head || outer_index_is_within_array_signal;
    wire inner_index_range_invariant_signal =
        ap_rst || !(inner_loop_head && inner_body_head) ||
        (inner_index_is_positive_signal &&
         inner_index_is_within_active_prefix_signal);
    wire inner_partition_invariant_signal =
        ap_rst || !(inner_loop_head && inner_body_head &&
        formal_waddr2 == 10'd0 &&
        {1'b0, part_right} == {1'b0, part_left} + 11'd1 &&
        {1'b0, part_right} == acsl_boundary) ||
        inner_partition_boundary_pair_is_ordered_signal;
    wire inner_running_maximum_invariant_signal =
        ap_rst || !inner_loop_head ||
        inner_running_maximum_holds_signal;

    wire selected_source_invariant_signal =
        selected_invariant == 3'd0 ? outer_index_range_invariant_signal :
        selected_invariant == 3'd1 ? outer_partition_invariant_signal :
        selected_invariant == 3'd2 ? inner_outer_index_range_invariant_signal :
        selected_invariant == 3'd3 ? inner_index_range_invariant_signal :
        selected_invariant == 3'd4 ? inner_partition_invariant_signal :
        selected_invariant == 3'd5 ? inner_running_maximum_invariant_signal :
                                     1'b1;

    always @(posedge ap_clk) begin
        if (!ap_rst) begin
            assert property (top_control_state_is_onehot);
            assert property (inner_pipeline_state_is_onehot);
            if (formal_top_fsm != 3'b001)
                assert property (start_has_been_accepted);
            assert property (completion_and_ready_match);
            assert property (write_enable_has_port_enable);
            if (!accepted)
                assert property (no_write_occurs_before_acceptance);
            if (accepted && formal_top_fsm != 3'b001) begin
                assert property (live_boundary_matches_outer_index);
                if (formal_top_fsm == 3'b100) begin
                    assert property (scheduled_next_outer_index_is_correct);
                    assert property (scheduled_next_boundary_is_correct);
                end
            end
        end

        assert property (selected_source_invariant_signal);
    end
endmodule
`default_nettype wire
