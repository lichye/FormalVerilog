`default_nettype none

module formal_top(input wire ap_clk);
`include "formal_harness.svh"

    wire selected_final_value_is_correct_signal =
        ap_rst || !transaction_result_is_observable ||
        mem_a[selected_index] == selected_expected_value;

    // Frama-C postcondition at the arbitrary selected array index.
    always @(posedge ap_clk)
        assert property (selected_final_value_is_correct_signal);
endmodule

`default_nettype wire
