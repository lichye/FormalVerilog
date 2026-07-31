`include "cacheline_consts.vh"

module cacheline_formal (
    input clk
);

    reg reset;
    reg [2:0] counter;
    reg init;

    initial begin
        reset = 1;
        init = 1;
        counter = 0;
    end

    reg io_os_req1;
    reg [`NUM_WAYS-1:0] io_hitmap1;
    reg io_user_req1;
    reg [`ADDR_WIDTH-1:0] io_addr1;
    wire io_hit1;
    reg io_os_req2;
    reg [`NUM_WAYS-1:0] io_hitmap2;
    reg io_user_req2;
    reg [`ADDR_WIDTH-1:0] io_addr2;
    wire io_hit2;

`ifdef FORMAL
    (* anyseq *) reg [`NUM_WAYS-1:0] hitmap1;
    (* anyseq *) reg [`NUM_WAYS-1:0] hitmap2;
    (* anyseq *) reg [`ADDR_WIDTH:0] addr1;
    (* anyseq *) reg [`ADDR_WIDTH:0] addr2;
    (* anyseq *) reg [1:0] choice;
    (* anyconst *) reg [`NUM_WAYS-1:0] attacker_hitmap;
`endif

    wire [`NUM_WAYS-1:0] io_metadata1;
    wire [`NUM_WAYS-1:0] io_metadata2;
    wire [`NUM_WAYS-1:0] io_policy_hitmap1;
    wire [`NUM_WAYS-1:0] io_policy_hitmap2;
    wire [`ADDR_WIDTH*`NUM_WAYS-1:0] io_all_tags1;
    wire [`ADDR_WIDTH*`NUM_WAYS-1:0] io_all_tags2;
    wire [`NUM_WAYS-1:0] io_all_valid1;
    wire [`NUM_WAYS-1:0] io_all_valid2;

    cacheline c1 (
        .clk(clk),
        .reset(reset),
        .os_req(io_os_req1),
        .hitmap(io_hitmap1),
        .user_req(io_user_req1),
        .addr(io_addr1),
        .hit(io_hit1),
        .metadata_o(io_metadata1),
        .all_tags_o(io_all_tags1),
        .all_valid_o(io_all_valid1),
        .policy_hitmap_o(io_policy_hitmap1)
    );

    cacheline c2 (
        .clk(clk),
        .reset(reset),
        .os_req(io_os_req2),
        .hitmap(io_hitmap2),
        .user_req(io_user_req2),
        .addr(io_addr2),
        .hit(io_hit2),
        .metadata_o(io_metadata2),
        .all_tags_o(io_all_tags2),
        .all_valid_o(io_all_valid2),
        .policy_hitmap_o(io_policy_hitmap2)
    );

    reg attacker_domain;
    reg check;

    always @(posedge clk) begin
        counter <= counter + 1'b1;

        if (counter == 7 && init)
            init <= 0;

        if (counter == 1 && init) begin
            reset <= 0;
            attacker_domain <= 0;
            check <= 0;
        end

`ifdef FORMAL
        if (choice == 2'b00) begin
            check <= 0;
            attacker_domain <= 1;
            io_os_req1 <= 1'b1;
            io_os_req2 <= 1'b1;
            io_user_req1 <= 1'b0;
            io_user_req2 <= 1'b0;
        end else if (choice == 2'b01) begin
            check <= 0;
            attacker_domain <= 0;
            io_os_req1 <= 1'b1;
            io_os_req2 <= 1'b1;
            io_user_req1 <= 1'b0;
            io_user_req2 <= 1'b0;
        end else if (attacker_domain) begin
            check <= 1;
            io_os_req1 <= 1'b0;
            io_os_req2 <= 1'b0;
            io_user_req1 <= 1'b1;
            io_user_req2 <= 1'b1;
        end else begin
            check <= 0;
            io_os_req1 <= 1'b0;
            io_os_req2 <= 1'b0;
            io_user_req1 <= 1'b1;
            io_user_req2 <= 1'b1;
        end

        io_hitmap1 = hitmap1;
        io_addr1 = addr1;
        io_hitmap2 = hitmap2;
        io_addr2 = addr2;
`endif
    end

`ifdef FORMAL
    wire choice_is_valid_during_initialization =
        !(counter == 1 && init) || choice == 2'b00 || choice == 2'b01;
    wire attacker_partition_is_nonempty = |attacker_hitmap;
    wire attacker_switch_uses_attacker_partition =
        choice != 2'b00 ||
        (hitmap1 == attacker_hitmap && hitmap2 == attacker_hitmap);
    wire first_nonattacker_partition_is_nonempty_and_disjoint =
        choice != 2'b01 ||
        ((hitmap1 & attacker_hitmap) == 0 && |hitmap1);
    wire second_nonattacker_partition_is_nonempty_and_disjoint =
        choice != 2'b01 ||
        ((hitmap2 & attacker_hitmap) == 0 && |hitmap2);
    wire compared_attacker_addresses_are_equal =
        choice == 2'b00 || choice == 2'b01 ||
        !attacker_domain || addr1 == addr2;

    wire attacker_hit_observation_is_noninterfering =
        reset || !check || (io_hit1 == io_hit2);

    wire [`NUM_WAYS-1:0] tags_equal;
    genvar i;
    generate
        for (i = 0; i < `NUM_WAYS; i = i + 1) begin : compare_tags
            assign tags_equal[i] =
                io_all_tags1[`ADDR_WIDTH*i+:`ADDR_WIDTH] ==
                io_all_tags2[`ADDR_WIDTH*i+:`ADDR_WIDTH];
        end
    endgenerate

    wire attacker_owns_active_policy_partition =
        reset || !check ||
        (io_policy_hitmap1 == attacker_hitmap &&
         io_policy_hitmap2 == attacker_hitmap);
    wire nonattacker_partition_is_disjoint =
        reset || attacker_domain || io_os_req1 ||
        &((~attacker_hitmap | ~io_policy_hitmap1) &
          (~attacker_hitmap | ~io_policy_hitmap2));
    wire attacker_allocation_is_equal =
        reset ||
        &(~attacker_hitmap | ~(io_policy_hitmap1 ^ io_policy_hitmap2));
    wire attacker_cache_data_is_equal =
        reset ||
        &(~attacker_hitmap |
          (io_all_valid1 & io_all_valid2 & tags_equal) |
          (~io_all_valid1 & ~io_all_valid2));
    wire active_policy_partition_is_nonempty =
        reset || (init && counter < 3) ||
        (|io_policy_hitmap1 && |io_policy_hitmap2);
    wire attacker_plru_metadata_is_equal =
        reset ||
        ((!(|attacker_hitmap[1:0]) ||
          (io_metadata1[4] == io_metadata2[4])) &&
         (!(|attacker_hitmap[3:2]) ||
          (io_metadata1[5] == io_metadata2[5])) &&
         (!(|attacker_hitmap[5:4]) ||
          (io_metadata1[6] == io_metadata2[6])) &&
         (!(|attacker_hitmap[7:6]) ||
          (io_metadata1[7] == io_metadata2[7])) &&
         (!(|attacker_hitmap[3:0]) ||
          (io_metadata1[2] == io_metadata2[2])) &&
         (!(|attacker_hitmap[7:4]) ||
          (io_metadata1[3] == io_metadata2[3])) &&
         (!(|attacker_hitmap) ||
          (io_metadata1[1] == io_metadata2[1])));

    // Environment constraints define the valid relational experiment.
    assume property (choice_is_valid_during_initialization);
    assume property (attacker_partition_is_nonempty);
    assume property (attacker_switch_uses_attacker_partition);
    assume property (first_nonattacker_partition_is_nonempty_and_disjoint);
    assume property (second_nonattacker_partition_is_nonempty_and_disjoint);
    assume property (compared_attacker_addresses_are_equal);

    // Independently proved in lemma0.
    assume property (attacker_owns_active_policy_partition);
    assume property (nonattacker_partition_is_disjoint);
    assume property (attacker_allocation_is_equal);
    assume property (attacker_cache_data_is_equal);
    assume property (active_policy_partition_is_nonempty);
    assume property (attacker_plru_metadata_is_equal);

    assert property (attacker_hit_observation_is_noninterfering);
`endif

endmodule
