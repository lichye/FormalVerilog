`default_nettype none

module formal_top(input wire ap_clk);
`include "formal_harness.svh"

    // Source precondition: the input array is sorted.
    wire selected_sorted_relation_to_midpoint_signal =
        ap_rst || !comparison_result_is_available ||
        (selected_index < formal_mid
            ? $signed(mem_A[selected_index]) <= $signed(formal_read_data)
            : selected_index > formal_mid
                ? $signed(formal_read_data) <=
                  $signed(mem_A[selected_index])
                : $signed(mem_A[selected_index]) ==
                  $signed(formal_read_data));

    wire final_result_matches_membership_signal =
        ap_rst || !accepted_completion_event ||
        (ap_return != 32'd0
            ? $signed(mem_A[formal_mid]) == target_value
            : $signed(mem_A[selected_index]) != target_value);

    always @(posedge ap_clk) begin
        assume property (selected_sorted_relation_to_midpoint_signal);
        assert property (final_result_matches_membership_signal);
    end
endmodule

`default_nettype wire
