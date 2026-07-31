`default_nettype none

module formal_top(input wire ap_clk);
`include "formal_harness.svh"

    wire selected_sorted_relation_to_midpoint_signal =
        ap_rst || !comparison_result_is_available ||
        (selected_index < formal_mid
            ? $signed(mem_A[selected_index]) <=
              $signed(formal_read_data)
            : selected_index > formal_mid
                ? $signed(formal_read_data) <=
                  $signed(mem_A[selected_index])
                : $signed(mem_A[selected_index]) ==
                  $signed(formal_read_data));
    wire bram_read_data_matches_requested_index_signal =
        ap_rst || !comparison_result_is_available ||
        $signed(formal_read_data) == $signed(mem_A[formal_mid]);
    wire selected_below_lower_bound_is_smaller_signal =
        ap_rst || !transaction_active ||
        {22'd0, selected_index} >= formal_lo ||
        $signed(mem_A[selected_index]) < target_value;
    wire selected_at_or_above_upper_bound_is_greater_signal =
        ap_rst || !transaction_active ||
        {22'd0, selected_index} < formal_hi ||
        target_value < $signed(mem_A[selected_index]);
    wire completion_reason_is_valid_signal =
        ap_rst || !accepted_completion_event ||
        (ap_return != 32'd0
            ? (formal_found &&
               $signed(formal_read_data) == target_value)
            : formal_lo == formal_hi);
    wire final_result_matches_membership_signal =
        ap_rst || !accepted_completion_event ||
        (ap_return != 32'd0
            ? $signed(mem_A[formal_mid]) == target_value
            : $signed(mem_A[selected_index]) != target_value);

    always @(posedge ap_clk) begin
        // Sorted input is a source precondition.
        assume property (selected_sorted_relation_to_midpoint_signal);

        // Proved in lemma1 and lemma2.
        assume property (bram_read_data_matches_requested_index_signal);
        assume property (selected_below_lower_bound_is_smaller_signal);
        assume property (selected_at_or_above_upper_bound_is_greater_signal);
        assume property (completion_reason_is_valid_signal);

        assert property (final_result_matches_membership_signal);
    end
endmodule

`default_nettype wire
