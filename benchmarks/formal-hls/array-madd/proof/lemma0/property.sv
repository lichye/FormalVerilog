`default_nettype none

module formal_top(input wire ap_clk);
`include "formal_harness.svh"
`include "memory_contract.svh"

    // One-to-one translation of the three Frama-C loop invariants.
    wire loop_index_is_within_array_signal =
        ap_rst || {1'b0, formal_i} < 11'd1024;
    wire selected_processed_prefix_value_is_correct_signal =
        ap_rst ||
        !({1'b0, selected_index} < committed_prefix_boundary) ||
        mem_a[selected_index] == selected_expected_value;
    wire selected_unprocessed_suffix_value_is_unchanged_signal =
        ap_rst ||
        !({1'b0, selected_index} >= committed_prefix_boundary) ||
        mem_a[selected_index] == selected_entry_a;

    always @(posedge ap_clk) begin
        assert property (loop_index_is_within_array_signal);
        assert property (selected_processed_prefix_value_is_correct_signal);
        assert property (selected_unprocessed_suffix_value_is_unchanged_signal);
    end
endmodule

`default_nettype wire
