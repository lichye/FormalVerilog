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

    always @(posedge ap_clk) begin
        assert property (bram_interface_is_well_formed_signal);
        assert property (pipeline_control_state_is_valid_signal);
        assert property (write_observation_matches_bram_signal);
    end
endmodule

`default_nettype wire
