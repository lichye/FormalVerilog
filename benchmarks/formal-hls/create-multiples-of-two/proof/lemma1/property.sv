`default_nettype none

module formal_top(input wire ap_clk);
`include "formal_harness.svh"

    wire bram_interface_is_well_formed_signal =
        ap_rst ||
        ((!A_EN_A ||
          (A_Addr_A[1:0] == 2'b00 &&
           A_Addr_A[31:12] == 20'd0)) &&
         (A_WEN_A == 4'h0 || A_WEN_A == 4'hf));
    wire pipeline_control_state_is_valid_signal =
        ap_rst || formal_fsm == 2'd1 || formal_fsm == 2'd2;
    wire write_observation_matches_bram_signal =
        ap_rst || !write_commit ||
        (formal_iter1 && formal_write_i == write_index);

    wire mapped_loop_index_is_within_bounds_signal =
        ap_rst || committed_prefix_boundary <= 11'd1024;
    wire write_address_matches_committed_boundary_signal =
        ap_rst || !write_commit ||
        {1'b0, write_index} == committed_prefix_boundary;
    wire selected_write_data_is_twice_index_signal =
        ap_rst || !(write_commit && write_index == selected_index) ||
        A_Din_A == selected_expected_value;
    wire completion_signal_aligns_with_last_write_signal =
        ap_rst || !(ap_done && have_committed_write) ||
        (write_commit && write_index == 10'd1023);

    always @(posedge ap_clk) begin
        // Proved together in lemma0.
        assume property (bram_interface_is_well_formed_signal);
        assume property (pipeline_control_state_is_valid_signal);
        assume property (write_observation_matches_bram_signal);

        assert property (mapped_loop_index_is_within_bounds_signal);
        assert property (write_address_matches_committed_boundary_signal);
        assert property (selected_write_data_is_twice_index_signal);
        assert property (completion_signal_aligns_with_last_write_signal);
    end
endmodule

`default_nettype wire
