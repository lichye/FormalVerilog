    // Common executable model shared by every proof layer.  This file contains
    // only the DUT, BRAM environment, ghost state, and named Boolean signals.
    // Proof-layer assumptions and assertions belong in property.sv.
    localparam integer N = 1024;
    localparam integer BC_MAX = 100;
    localparam integer A_MAX = 1000000000;

    reg [2:0] reset_cycle = 3'd0;
    reg stop_start = 1'b0;
    always @(posedge ap_clk) begin
        if (reset_cycle != 3'd7)
            reset_cycle <= reset_cycle + 3'd1;
        if (ap_ready)
            stop_start <= 1'b1;
    end

    wire ap_rst = reset_cycle < 3'd4;
    wire ap_start = !ap_rst && !stop_start;
    wire transaction_active = !ap_rst && !stop_start;

    wire ap_done;
    wire ap_idle;
    wire ap_ready;

    wire [9:0] a_address0;
    wire a_ce0;
    wire a_we0;
    wire [31:0] a_d0;
    wire [31:0] a_q0;
    wire [9:0] b_address0;
    wire b_ce0;
    wire [31:0] b_q0;
    wire [9:0] c_address0;
    wire c_ce0;
    wire [31:0] c_q0;

    wire [9:0] formal_i;
    wire [1:0] formal_fsm;
    wire [7:0] formal_pipeline_valid;
    wire formal_start_int;
    wire [6:0] formal_exit_ready_pipeline;
    wire [6:0] formal_last_iteration_pipeline;
    wire [69:0] formal_address_pipeline;

    reg [31:0] mem_a [0:N-1];
    reg [31:0] mem_b [0:N-1];
    reg [31:0] mem_c [0:N-1];
    reg [31:0] a_q0_reg;
    reg [31:0] b_q0_reg;
    reg [31:0] c_q0_reg;

    always @(posedge ap_clk) begin
        if (a_ce0) begin
            if (a_we0)
                mem_a[a_address0] <= a_d0;
            else if (formal_fsm == 2'd2)
                a_q0_reg <= mem_a[a_address0];
        end
        if (b_ce0)
            b_q0_reg <= mem_b[b_address0];
        if (c_ce0)
            c_q0_reg <= mem_c[c_address0];
    end

    assign a_q0 = a_q0_reg;
    assign b_q0 = b_q0_reg;
    assign c_q0 = c_q0_reg;

    array_madd_top dut (
        .ap_clk(ap_clk),
        .ap_rst(ap_rst),
        .ap_start(ap_start),
        .ap_done(ap_done),
        .ap_idle(ap_idle),
        .ap_ready(ap_ready),
        .a_address0(a_address0),
        .a_ce0(a_ce0),
        .a_we0(a_we0),
        .a_d0(a_d0),
        .a_q0(a_q0),
        .b_address0(b_address0),
        .b_ce0(b_ce0),
        .b_q0(b_q0),
        .c_address0(c_address0),
        .c_ce0(c_ce0),
        .c_q0(c_q0),
        .formal_i(formal_i),
        .formal_fsm(formal_fsm),
        .formal_pipeline_valid(formal_pipeline_valid),
        .formal_start_int(formal_start_int),
        .formal_exit_ready_pipeline(formal_exit_ready_pipeline),
        .formal_last_iteration_pipeline(formal_last_iteration_pipeline),
        .formal_address_pipeline(formal_address_pipeline)
    );

    (* anyconst *) wire [9:0] selected_index;
    (* anyconst *) wire [31:0] selected_entry_a;

    wire signed [31:0] selected_b = mem_b[selected_index];
    wire signed [31:0] selected_c = mem_c[selected_index];
    wire signed [31:0] selected_b_squared = selected_b * selected_b;
    wire signed [31:0] selected_c_squared = selected_c * selected_c;
    wire [31:0] selected_product =
        selected_b_squared * selected_c_squared;
    wire [31:0] selected_expected_value =
        selected_entry_a + selected_product;

    initial begin
        assume property (mem_a[selected_index] == selected_entry_a);
        assume property ($signed(selected_entry_a) >= -A_MAX);
        assume property ($signed(selected_entry_a) <= A_MAX);
        assume property ($signed(mem_b[selected_index]) >= -BC_MAX);
        assume property ($signed(mem_b[selected_index]) <= BC_MAX);
        assume property ($signed(mem_c[selected_index]) >= -BC_MAX);
        assume property ($signed(mem_c[selected_index]) <= BC_MAX);
    end

    // b[] and c[] are read-only BRAMs, so their selected values remain
    // source-precondition values for the complete transaction.
    always @(*) begin
        assume property ($signed(mem_b[selected_index]) >= -BC_MAX);
        assume property ($signed(mem_b[selected_index]) <= BC_MAX);
        assume property ($signed(mem_c[selected_index]) >= -BC_MAX);
        assume property ($signed(mem_c[selected_index]) <= BC_MAX);
    end

    reg selected_location_has_been_written = 1'b0;
    reg [10:0] committed_prefix_boundary = 11'd0;
    reg transaction_result_is_observable = 1'b0;
    always @(posedge ap_clk) begin
        if (ap_rst) begin
            selected_location_has_been_written <= 1'b0;
            committed_prefix_boundary <= 11'd0;
            transaction_result_is_observable <= 1'b0;
        end else if (a_ce0 && a_we0) begin
            if (a_address0 == selected_index)
                selected_location_has_been_written <= 1'b1;
            committed_prefix_boundary <= {1'b0, a_address0} + 11'd1;
        end

        if (!ap_rst && ap_done)
            transaction_result_is_observable <= 1'b1;
    end
