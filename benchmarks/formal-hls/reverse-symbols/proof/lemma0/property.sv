`default_nettype none

module formal_top(input wire ap_clk);
`include "formal_harness.svh"

    wire bram_interfaces_are_well_formed_signal =
        ap_rst ||
        (xs_WEN_A == 4'h0 &&
         (!xs_EN_A ||
          (xs_Addr_A[1:0] == 2'b00 &&
           xs_Addr_A[31:12] == 20'd0)) &&
         (!ys_EN_A ||
          (ys_Addr_A[1:0] == 2'b00 &&
           ys_Addr_A[31:12] == 20'd0)) &&
         (ys_WEN_A == 4'h0 || ys_WEN_A == 4'hf));
    wire pipeline_control_state_is_valid_signal =
        ap_rst || formal_fsm == 2'd1 || formal_fsm == 2'd2;
    wire write_observations_match_bram_signal =
        ap_rst || !write_commit ||
        (formal_iter2 &&
         formal_write_i == write_index &&
         formal_xs_data == ys_Din_A);

    always @(posedge ap_clk) begin
        assert property (bram_interfaces_are_well_formed_signal);
        assert property (pipeline_control_state_is_valid_signal);
        assert property (write_observations_match_bram_signal);
    end
endmodule

`default_nettype wire
