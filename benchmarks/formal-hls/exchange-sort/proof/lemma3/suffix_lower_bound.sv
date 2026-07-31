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
    wire read_history_signal =
        ap_rst || !comparison_data_valid ||
        (formal_read_i == outer_i &&
         $signed(formal_left_data) == $signed(mem_A[formal_read_i]) &&
         $signed(formal_right_data) == $signed(mem_A[formal_read_j]));
    wire iteration_address_signal =
        ap_rst || !current_iteration_in_flight ||
        (formal_j == {1'b0, formal_read_j} + 11'd1 &&
         formal_read_i == outer_i);
    wire inner_index_range_signal =
        ap_rst || !transaction_active ||
        (initial_j <= processed_boundary &&
         processed_boundary <= 11'd1024);
    wire selected_unscanned_value_respects_lower_bound_signal =
        ap_rst || !transaction_active ||
        {1'b0, selected_index} < processed_boundary ||
        $signed(mem_A[selected_index]) >= selected_lower_bound;
    wire current_right_operand_respects_lower_bound_signal =
        ap_rst || !comparison_data_valid ||
        $signed(formal_right_data) >= selected_lower_bound;
    wire selected_entry_suffix_respects_lower_bound_signal =
        ap_rst || !(ap_start && ap_idle) ||
        {1'b0, selected_index} < {1'b0, outer_i} ||
        $signed(mem_A[selected_index]) >= selected_lower_bound;

    wire running_minimum_respects_lower_bound_signal =
        ap_rst || !transaction_active ||
        $signed(mem_A[outer_i]) >= selected_lower_bound;
    wire selected_suffix_value_respects_lower_bound_signal =
        ap_rst || !transaction_active ||
        {1'b0, selected_index} < {1'b0, outer_i} ||
        $signed(mem_A[selected_index]) >= selected_lower_bound;
    wire pipeline_operands_respect_lower_bound_signal =
        ap_rst || !comparison_data_valid ||
        ($signed(formal_left_data) >= selected_lower_bound &&
         $signed(formal_right_data) >= selected_lower_bound);
    wire write_data_respects_lower_bound_signal =
        ap_rst || !transaction_active || A_WEN_A == 0 ||
        ($signed(A_Din_A) >= selected_lower_bound &&
         $signed(A_Din_B) >= selected_lower_bound);
    wire child_preserves_selected_lower_bound_signal =
        ap_rst || !child_completion_event ||
        {1'b0, selected_index} < {1'b0, outer_i} ||
        $signed(mem_A[selected_index]) >= selected_lower_bound;

    always @(posedge ap_clk) begin
        // Proved in lemma0 through lemma2.
        assume property (hardware_structure_signal);
        assume property (read_history_signal);
        assume property (iteration_address_signal);
        assume property (inner_index_range_signal);
        assume property (selected_unscanned_value_respects_lower_bound_signal);
        assume property (current_right_operand_respects_lower_bound_signal);

        // Source-level lower-bound precondition for the active suffix.
        assume property (selected_entry_suffix_respects_lower_bound_signal);

        assert property (running_minimum_respects_lower_bound_signal);
        assert property (selected_suffix_value_respects_lower_bound_signal);
        assert property (pipeline_operands_respect_lower_bound_signal);
        assert property (write_data_respects_lower_bound_signal);
        assert property (child_preserves_selected_lower_bound_signal);
    end
endmodule

`default_nettype wire
