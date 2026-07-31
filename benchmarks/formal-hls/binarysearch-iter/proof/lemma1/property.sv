`default_nettype none

module formal_top(input wire ap_clk);
`include "formal_harness.svh"

    wire bram_interface_is_read_only_and_well_formed_signal =
        ap_rst ||
        (A_WEN_A == 4'h0 &&
         A_Din_A == 32'd0 &&
         (!A_EN_A ||
          (A_Addr_A[1:0] == 2'b00 &&
           A_Addr_A[31:12] == 20'd0)));
    wire pipeline_control_state_is_valid_signal =
        ap_rst ||
        formal_fsm == 8'd1   || formal_fsm == 8'd2  ||
        formal_fsm == 8'd4   || formal_fsm == 8'd8  ||
        formal_fsm == 8'd16  || formal_fsm == 8'd32 ||
        formal_fsm == 8'd64  || formal_fsm == 8'd128;
    wire read_request_matches_midpoint_signal =
        ap_rst || !A_EN_A ||
        (formal_fsm == 8'd32 && A_Addr_A[11:2] == formal_mid);
    wire target_observation_is_stable_signal =
        ap_rst || !transaction_active || formal_v == target_value;

    wire bram_read_data_matches_requested_index_signal =
        ap_rst || !comparison_result_is_available ||
        $signed(formal_read_data) == $signed(mem_A[formal_mid]);
    wire search_interval_is_within_bounds_signal =
        ap_rst || !transaction_active ||
        (formal_lo <= formal_hi && formal_hi <= 32'd1024);

    always @(posedge ap_clk) begin
        // Proved together in lemma0.
        assume property (bram_interface_is_read_only_and_well_formed_signal);
        assume property (pipeline_control_state_is_valid_signal);
        assume property (read_request_matches_midpoint_signal);
        assume property (target_observation_is_stable_signal);

        assert property (bram_read_data_matches_requested_index_signal);
        assert property (search_interval_is_within_bounds_signal);
    end
endmodule

`default_nettype wire
