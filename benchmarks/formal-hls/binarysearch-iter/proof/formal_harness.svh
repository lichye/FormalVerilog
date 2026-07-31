    localparam integer N = 1024;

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
    wire ap_done;
    wire ap_idle;
    wire ap_ready;
    wire [31:0] ap_return;

    (* anyconst *) wire signed [31:0] target_value;

    wire [31:0] A_Addr_A;
    wire A_EN_A;
    wire [3:0] A_WEN_A;
    wire [31:0] A_Din_A;
    reg [31:0] A_Dout_A;
    wire A_Clk_A;
    wire A_Rst_A;

    wire [7:0] formal_fsm;
    wire [31:0] formal_lo;
    wire [31:0] formal_hi;
    wire [9:0] formal_mid;
    wire [31:0] formal_read_data;
    wire [31:0] formal_v;
    wire formal_iter0;
    wire formal_iter1;
    wire formal_interval_update;
    wire formal_found;
    wire formal_go_left;
    wire formal_start_int;

    reg signed [31:0] mem_A [0:N-1];

    always @(posedge ap_clk)
        if (A_EN_A)
            A_Dout_A <= mem_A[A_Addr_A[11:2]];

    binarysearch_iter dut (
        .ap_clk(ap_clk),
        .ap_rst(ap_rst),
        .ap_start(ap_start),
        .ap_done(ap_done),
        .ap_idle(ap_idle),
        .ap_ready(ap_ready),
        .A_Addr_A(A_Addr_A),
        .A_EN_A(A_EN_A),
        .A_WEN_A(A_WEN_A),
        .A_Din_A(A_Din_A),
        .A_Dout_A(A_Dout_A),
        .A_Clk_A(A_Clk_A),
        .A_Rst_A(A_Rst_A),
        .v(target_value),
        .ap_return(ap_return),
        .formal_fsm(formal_fsm),
        .formal_lo(formal_lo),
        .formal_hi(formal_hi),
        .formal_mid(formal_mid),
        .formal_read_data(formal_read_data),
        .formal_v(formal_v),
        .formal_iter0(formal_iter0),
        .formal_iter1(formal_iter1),
        .formal_interval_update(formal_interval_update),
        .formal_found(formal_found),
        .formal_go_left(formal_go_left),
        .formal_start_int(formal_start_int)
    );

    (* anyconst *) wire [9:0] selected_index;

    reg transaction_active = 1'b0;
    always @(posedge ap_clk) begin
        if (ap_rst)
            transaction_active <= 1'b0;
        else begin
            if (ap_start && ap_idle)
                transaction_active <= 1'b1;
            if (ap_done)
                transaction_active <= 1'b0;
        end
    end

    wire comparison_result_is_available =
        transaction_active &&
        ((formal_fsm == 8'd128 && formal_iter0) ||
         formal_interval_update ||
         formal_found);
    wire accepted_completion_event = ap_done && transaction_active;
