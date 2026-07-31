`default_nettype none

module formal_top(input wire ap_clk);
`include "formal_harness.svh"

    wire mapped_loop_index_is_within_bounds_signal =
        ap_rst || committed_prefix_boundary <= 11'd1024;
    wire write_address_matches_committed_boundary_signal =
        ap_rst || !write_commit ||
        {1'b0, write_index} == committed_prefix_boundary;
    wire selected_write_data_is_reversed_input_signal =
        ap_rst || !(write_commit && write_index == selected_index) ||
        ys_Din_A == selected_expected_value;
    wire completion_signal_aligns_with_last_write_signal =
        ap_rst || !(ap_done && have_committed_write) ||
        (write_commit && write_index == 10'd1023);

    wire selected_processed_prefix_is_correct_signal =
        ap_rst ||
        {1'b0, selected_index} >= committed_prefix_boundary ||
        mem_ys[selected_index] == selected_expected_value;
    wire completion_reaches_full_boundary_signal =
        ap_rst || !transaction_result_is_observable ||
        committed_prefix_boundary == 11'd1024;

    always @(posedge ap_clk) begin
        // Proved together in lemma1.
        assume property (mapped_loop_index_is_within_bounds_signal);
        assume property (write_address_matches_committed_boundary_signal);
        assume property (selected_write_data_is_reversed_input_signal);
        assume property (completion_signal_aligns_with_last_write_signal);

        assert property (selected_processed_prefix_is_correct_signal);
        assert property (completion_reaches_full_boundary_signal);
    end
endmodule

`default_nettype wire
