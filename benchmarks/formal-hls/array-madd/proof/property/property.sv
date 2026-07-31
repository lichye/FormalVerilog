`default_nettype none

module formal_top(input wire ap_clk);
`include "formal_harness.svh"
`include "completion_contract.svh"

    wire selected_processed_prefix_value_is_correct_signal =
        ap_rst ||
        !({1'b0, selected_index} < committed_prefix_boundary) ||
        mem_a[selected_index] == selected_expected_value;
    wire selected_final_value_is_correct_signal =
        ap_rst || !transaction_result_is_observable ||
        mem_a[selected_index] == selected_expected_value;

    always @(posedge ap_clk) begin
        assume property (selected_processed_prefix_value_is_correct_signal);

        assert property (selected_final_value_is_correct_signal);
    end
endmodule

`default_nettype wire
