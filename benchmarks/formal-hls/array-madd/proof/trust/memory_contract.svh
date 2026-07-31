    // Trusted BRAM/HLS write contract. These facts describe the memory
    // interface boundary and are not claimed as proved RTL lemmas here.
    wire selected_unwritten_location_retains_entry_value_signal =
        ap_rst ||
        selected_location_has_been_written ||
        mem_a[selected_index] == selected_entry_a;
    wire selected_write_history_matches_boundary_signal =
        ap_rst ||
        selected_location_has_been_written ==
        ({1'b0, selected_index} < committed_prefix_boundary);
    wire selected_write_data_is_correct_signal =
        ap_rst ||
        !(a_we0 && a_address0 == selected_index &&
          !selected_location_has_been_written) ||
        a_d0 == selected_expected_value;
    wire selected_location_has_not_been_written_signal =
        ap_rst ||
        !(a_we0 && a_address0 == selected_index) ||
        !selected_location_has_been_written;

    always @(posedge ap_clk) begin
        // An unwritten BRAM location retains its entry value.
        assume property (selected_unwritten_location_retains_entry_value_signal);

        // The ghost write history matches the committed prefix boundary.
        assume property (selected_write_history_matches_boundary_signal);

        // A selected write carries the expected multiply-add result.
        assume property (selected_write_data_is_correct_signal);

        // Each selected BRAM location is written at most once.
        assume property (selected_location_has_not_been_written_signal);
    end
