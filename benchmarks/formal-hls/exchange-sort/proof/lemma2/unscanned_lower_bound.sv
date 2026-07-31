`default_nettype none

module formal_top(input wire ap_clk);
`include "child_harness.svh"

    wire hardware_structure_signal =
        ap_rst ||
        ($onehot(formal_fsm) && formal_i == outer_i &&
         formal_start_j == initial_j &&
         (A_WEN_A == 0 || A_WEN_A == 4'hf) &&
         (A_WEN_B == 0 || A_WEN_B == 4'hf) &&
         A_WEN_A == A_WEN_B &&
         (!(A_WEN_A != 0 || formal_fsm == 5'd2) ||
          (A_Addr_A[1:0] == 0 && A_Addr_A[31:13] == 0)) &&
         (!(A_WEN_B != 0 || formal_fsm == 5'd2) ||
          (A_Addr_B[1:0] == 0 && A_Addr_B[31:12] == 0)));
    wire iteration_address_signal =
        ap_rst || !current_iteration_in_flight ||
        (formal_j == {1'b0, formal_read_j} + 11'd1 &&
         formal_read_i == outer_i);
    wire inner_index_range_signal =
        ap_rst || !transaction_active ||
        (initial_j <= processed_boundary &&
         processed_boundary <= 11'd1024);

    wire selected_unscanned_entry_respects_lower_bound_signal =
        ap_rst || !(ap_start && ap_idle) ||
        {1'b0, selected_index} < initial_j ||
        $signed(mem_A[selected_index]) >= selected_lower_bound;
    wire selected_unscanned_value_respects_lower_bound_signal =
        ap_rst || !transaction_active ||
        {1'b0, selected_index} < processed_boundary ||
        $signed(mem_A[selected_index]) >= selected_lower_bound;

    always @(posedge ap_clk) begin
        // Proved in lemma0 and lemma1.
        assume property (hardware_structure_signal);
        assume property (iteration_address_signal);
        assume property (inner_index_range_signal);

        // Source-level lower-bound precondition for the active suffix.
        assume property (selected_unscanned_entry_respects_lower_bound_signal);

        assert property (selected_unscanned_value_respects_lower_bound_signal);
    end
endmodule

`default_nettype wire
