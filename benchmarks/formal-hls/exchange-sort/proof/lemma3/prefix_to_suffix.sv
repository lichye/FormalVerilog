`default_nettype none

module formal_top(input wire ap_clk);
`include "child_harness.svh"

    wire child_preserves_selected_lower_bound_signal =
        ap_rst || !child_completion_event ||
        {1'b0, selected_index} < {1'b0, outer_i} ||
        $signed(mem_A[selected_index]) >= selected_lower_bound;
    wire child_preserves_selected_prefix_location_signal =
        ap_rst || !transaction_active ||
        {1'b0, selected_index} >= {1'b0, outer_i} ||
        mem_A[selected_index] == selected_entry_value;
    wire child_preserves_selected_other_prefix_location_signal =
        ap_rst || !transaction_active ||
        {1'b0, selected_other_index} >= {1'b0, outer_i} ||
        mem_A[selected_other_index] == selected_other_entry_value;
    wire selected_entry_prefix_is_below_suffix_signal =
        ap_rst || !(ap_start && ap_idle) ||
        !({1'b0, selected_other_index} < {1'b0, outer_i} &&
          {1'b0, selected_index} >= {1'b0, outer_i}) ||
        $signed(mem_A[selected_other_index]) <=
        $signed(mem_A[selected_index]);
    wire selected_lower_bound_matches_prefix_entry_signal =
        ap_rst || !(ap_start && ap_idle) ||
        !({1'b0, selected_other_index} < {1'b0, outer_i} &&
          {1'b0, selected_index} >= {1'b0, outer_i}) ||
        selected_lower_bound == $signed(mem_A[selected_other_index]);

    wire selected_other_entry_matches_lower_bound_signal =
        ap_rst || !transaction_active ||
        !({1'b0, selected_other_index} < {1'b0, outer_i} &&
          {1'b0, selected_index} >= {1'b0, outer_i}) ||
        $signed(selected_other_entry_value) == selected_lower_bound;
    wire child_preserves_old_prefix_lower_bound_signal =
        ap_rst || !child_completion_event ||
        !({1'b0, selected_other_index} < {1'b0, outer_i} &&
          {1'b0, selected_index} >= {1'b0, outer_i}) ||
        $signed(mem_A[selected_other_index]) <=
        $signed(mem_A[selected_index]);

    always @(posedge ap_clk) begin
        // Proved in lemma2 and lemma3.
        assume property (child_preserves_selected_lower_bound_signal);
        assume property (child_preserves_selected_prefix_location_signal);
        assume property (child_preserves_selected_other_prefix_location_signal);

        // Source outer-invariant instances captured at child entry.
        assume property (selected_entry_prefix_is_below_suffix_signal);
        assume property (selected_lower_bound_matches_prefix_entry_signal);

        assert property (selected_other_entry_matches_lower_bound_signal);
        assert property (child_preserves_old_prefix_lower_bound_signal);
    end
endmodule

`default_nettype wire
