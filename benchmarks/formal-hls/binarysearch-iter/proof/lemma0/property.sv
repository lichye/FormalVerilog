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

    always @(posedge ap_clk) begin
        assert property (bram_interface_is_read_only_and_well_formed_signal);
        assert property (pipeline_control_state_is_valid_signal);
        assert property (read_request_matches_midpoint_signal);
        assert property (target_observation_is_stable_signal);
    end
endmodule

`default_nettype wire
