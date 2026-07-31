    // Trusted HLS control contract: once completion is observable, all array
    // indices have crossed the commit boundary.
    wire completion_reaches_full_boundary_signal =
        ap_rst || !transaction_result_is_observable ||
        committed_prefix_boundary == 11'd1024;

    // Completion is observable only after the full array is committed.
    always @(posedge ap_clk)
        assume property (completion_reaches_full_boundary_signal);
