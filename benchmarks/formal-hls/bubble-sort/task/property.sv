`default_nettype none

module parent_formal_top(input wire ap_clk);
`include "formal_harness.svh"

    wire entire_array_is_sorted_at_completion_signal =
        ap_rst || !ap_done ||
        !(selected_prefix_index < selected_suffix_index) ||
        $signed(mem_A[selected_prefix_index]) <=
        $signed(mem_A[selected_suffix_index]);

    always @(posedge ap_clk)
        assert property (entire_array_is_sorted_at_completion_signal);
endmodule

`default_nettype wire
