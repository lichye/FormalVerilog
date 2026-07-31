`default_nettype none
module child_formal_top(input wire ap_clk);
`include "child_harness.svh"
    wire child_hardware_structure_signal =
        ap_rst || ($onehot(formal_fsm) && (!ap_ready || ap_done) &&
        (!A_we0 || A_ce0) &&
        (!(formal_iter0_reg || formal_iter1) ||
         (formal_j >= 11'd1 && formal_j <= boundary)) &&
        (transaction_active || (!formal_iter0_reg && !formal_iter1)) &&
        (!A_we0 || {1'b0, A_address0} < boundary));
    wire fresh_read_precondition_signal =
        ap_rst ||
        (!(transaction_active && selected_old_suffix_bound_is_valid_signal &&
           formal_iter0_reg && pp_s1 &&
           {1'b0, A_address1} < boundary) ||
         current_read_value_is_below_selected_old_suffix_signal) &&
        (!(transaction_active && selected_old_suffix_bound_is_valid_signal &&
           formal_iter0_reg && pp_s2 && formal_j == 11'd1 &&
           {1'b0, A_address1} < boundary) ||
         current_read_value_is_below_selected_old_suffix_signal);
    wire loaded_right_bound_signal =
        ap_rst || !(transaction_active &&
        selected_old_suffix_bound_is_valid_signal &&
        ((formal_iter0_reg && pp_s4) || (formal_iter1 && pp_s0))) ||
        loaded_right_operand_is_below_selected_old_suffix_signal;
    wire loaded_left_bound_signal =
        ap_rst || !(transaction_active &&
        selected_old_suffix_bound_is_valid_signal &&
        formal_iter1 && pp_s0) ||
        loaded_left_operand_is_below_selected_old_suffix_signal;
    wire write_data_bound_signal =
        ap_rst || !(transaction_active &&
        selected_old_suffix_bound_is_valid_signal && A_we0) ||
        write_data_is_below_selected_old_suffix_signal;
    wire promoted_maximum_bound_signal =
        ap_rst || !(ap_ready && selected_old_suffix_bound_is_valid_signal) ||
        promoted_maximum_is_below_selected_old_suffix_signal;
    always @(*) assume property (boundary_is_within_array_signal);
    always @(posedge ap_clk) begin
        assume property (child_hardware_structure_signal);
        assume property (fresh_read_precondition_signal);
        if (ap_start && !transaction_active && boundary == 11'd1 &&
            selected_old_suffix_bound_is_valid_signal)
            assume property (single_element_prefix_is_below_selected_old_suffix_on_entry_signal);
        assert property (loaded_right_bound_signal);
        assert property (loaded_left_bound_signal);
        assert property (write_data_bound_signal);
        assert property (promoted_maximum_bound_signal);
    end
endmodule
`default_nettype wire
