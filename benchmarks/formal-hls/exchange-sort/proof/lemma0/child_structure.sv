`default_nettype none

module formal_top(input wire ap_clk);
`include "child_harness.svh"

    wire hardware_structure_signal =
        ap_rst ||
        ($onehot(formal_fsm) &&
         formal_i == outer_i &&
         formal_start_j == initial_j &&
         (A_WEN_A == 0 || A_WEN_A == 4'hf) &&
         (A_WEN_B == 0 || A_WEN_B == 4'hf) &&
         A_WEN_A == A_WEN_B &&
         (!(A_WEN_A != 0 || formal_fsm == 5'd2) ||
          (A_Addr_A[1:0] == 0 && A_Addr_A[31:13] == 0)) &&
         (!(A_WEN_B != 0 || formal_fsm == 5'd2) ||
          (A_Addr_B[1:0] == 0 && A_Addr_B[31:12] == 0)));

    always @(posedge ap_clk)
        assert property (hardware_structure_signal);
endmodule

`default_nettype wire
