`default_nettype none

module formal_top(input wire ap_clk);
`include "formal_harness.svh"

    wire selected_processed_prefix_is_correct_signal =
        ap_rst ||
        {1'b0, selected_index} >= committed_prefix_boundary ||
        mem_ys[selected_index] == selected_expected_value;
    wire completion_reaches_full_boundary_signal =
        ap_rst || !transaction_result_is_observable ||
        committed_prefix_boundary == 11'd1024;
    wire selected_final_value_is_correct_signal =
        ap_rst || !transaction_result_is_observable ||
        mem_ys[selected_index] == selected_expected_value;

    always @(posedge ap_clk) begin
        // Proved together in lemma2.
        assume property (selected_processed_prefix_is_correct_signal);
        assume property (completion_reaches_full_boundary_signal);

        assert property (selected_final_value_is_correct_signal);
    end
endmodule

`default_nettype wire
