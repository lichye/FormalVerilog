`default_nettype none

module formal_top(input wire ap_clk);
`include "child_harness.svh"

    wire iteration_address_signal =
        ap_rst || !current_iteration_in_flight ||
        (formal_j == {1'b0, formal_read_j} + 11'd1 &&
         formal_read_i == outer_i);
    wire inner_index_range_signal =
        ap_rst || !transaction_active ||
        (initial_j <= processed_boundary &&
         processed_boundary <= 11'd1024);
    wire selected_scanned_range_has_minimum_at_outer_index_signal =
        ap_rst || !transaction_active ||
        {1'b0, selected_index} < {1'b0, outer_i} ||
        {1'b0, selected_index} >= processed_boundary ||
        $signed(mem_A[outer_i]) <= $signed(mem_A[selected_index]);
    wire child_completion_places_minimum_at_outer_index_signal =
        ap_rst || !child_completion_event ||
        (processed_boundary == 11'd1024 &&
         ({1'b0, selected_index} < {1'b0, outer_i} ||
          $signed(mem_A[outer_i]) <=
          $signed(mem_A[selected_index])));

    always @(posedge ap_clk) begin
        // Proved in lemma1 and lemma2.
        assume property (iteration_address_signal);
        assume property (inner_index_range_signal);
        assume property (selected_scanned_range_has_minimum_at_outer_index_signal);

        assert property (child_completion_places_minimum_at_outer_index_signal);
    end
endmodule

`default_nettype wire
