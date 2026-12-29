
class coverage_closure_vseq extends htax_base_vseq;

    `uvm_object_utils(coverage_closure_vseq)

    function new(string name = "coverage_closure_vseq");
        super.new(name);
    endfunction


    // =====================================================
    // Helper: Send one constrained packet
    // =====================================================
    task automatic send_pkt(
        int src,
        int dst,
        int req_vc,
        int pkt_len
    );
        htax_packet_c pkt;

        `uvm_do_on_with(pkt,
            p_sequencer.htax_seqr[src],
            {
                dest_port == local::dst;
                vc        == local::req_vc;
                length    == local::pkt_len;
                delay     == 1;
            })
    endtask


    // =====================================================
    // Phase A: TX Monitor Coverage
    //
    // Target:
    //   DEST_PORT              : 4 bins
    //   VC                     : 2 bins
    //   LENGTH                 : 16 bins
    //   DEST_PORT x VC         : 8 bins
    //   DEST_PORT x LENGTH     : 64 bins
    //   VC x LENGTH            : 32 bins
    //   OUTPORT_REQ            : 4 bins
    //   TX_VC_REQ              : 3 bins
    // =====================================================
    task automatic cover_source(int src);

        int pkt_len;
        int req_vc;

        for (int dst = 0; dst < 4; dst++) begin

            for (int v = 0; v < 2; v++) begin

                req_vc = (v == 0) ? 2'b01 : 2'b10;

                // 21 lengths: 3, 6, 9, ..., 63
                for (int i = 0; i < 21; i++) begin

                    pkt_len = 3 + 3*i;

                    send_pkt(src, dst, req_vc, pkt_len);

                end
            end
        end

        // Cover TX_VC_REQ = 2'b11
        // Only legal for long packets
        for (int dst = 0; dst < 4; dst++) begin
            repeat (5)
                send_pkt(src, dst, 2'b11, 20);
        end

    endtask


    // =====================================================
    // Phase B: Directed Contention Coverage
    //
    // num_sources = 1 -> target WAITING = 0
    // num_sources = 2 -> target WAITING = 1
    // num_sources = 3 -> target WAITING = 2
    // num_sources = 4 -> target WAITING = 3
    //
    // Same destination, same VC0, long packets
    // =====================================================
    task automatic directed_contention(
        int dst,
        int num_sources
    );

        `uvm_info("COV_TEST",
            $sformatf(
                "Contention: DEST=%0d, SOURCES=%0d",
                dst, num_sources
            ),
            UVM_LOW)

        fork
            begin
                if (num_sources >= 1) begin
                    repeat (5)
                        send_pkt(0, dst, 2'b01, 63);
                end
            end

            begin
                if (num_sources >= 2) begin
                    repeat (5)
                        send_pkt(1, dst, 2'b01, 63);
                end
            end

            begin
                if (num_sources >= 3) begin
                    repeat (5)
                        send_pkt(2, dst, 2'b01, 63);
                end
            end

            begin
                if (num_sources >= 4) begin
                    repeat (5)
                        send_pkt(3, dst, 2'b01, 63);
                end
            end
        join

    endtask


    // =====================================================
    // Phase C: Dual VC Contention
    //
    // Target:
    //   TX_VC_REQ = 2'b11
    //   TX_VC_GNT coverage
    //   Additional arbitration combinations
    // =====================================================
    task automatic dual_vc_contention(int dst);

        fork
            begin
                repeat (5)
                    send_pkt(0, dst, 2'b11, 63);
            end

            begin
                repeat (5)
                    send_pkt(1, dst, 2'b11, 63);
            end

            begin
                repeat (5)
                    send_pkt(2, dst, 2'b11, 63);
            end

            begin
                repeat (5)
                    send_pkt(3, dst, 2'b11, 63);
            end
        join

    endtask


    // =====================================================
    // Main Virtual Sequence
    // =====================================================
    virtual task body();

        `uvm_info(get_type_name(),
            "Starting coverage closure sequence",
            UVM_NONE)


        // ---------------------------------------------
        // Phase A: Cover all TX Monitor combinations
        // ---------------------------------------------
        `uvm_info("COV_TEST",
            "Phase A: TX Monitor Coverage",
            UVM_NONE)

        fork
            cover_source(0);
            cover_source(1);
            cover_source(2);
            cover_source(3);
        join


        // ---------------------------------------------
        // Phase B: WAITING = 0, 1, 2, 3
        // for every destination
        // ---------------------------------------------
        `uvm_info("COV_TEST",
            "Phase B: Directed Contention",
            UVM_NONE)

        for (int dst = 0; dst < 4; dst++) begin

            for (int n = 1; n <= 4; n++) begin

                directed_contention(dst, n);

            end
        end


        // ---------------------------------------------
        // Phase C: Dual VC Contention
        // ---------------------------------------------
        `uvm_info("COV_TEST",
            "Phase C: Dual VC Contention",
            UVM_NONE)

        for (int dst = 0; dst < 4; dst++) begin

            dual_vc_contention(dst);

        end


        `uvm_info(get_type_name(),
            "Coverage closure sequence completed",
            UVM_NONE)

    endtask

endclass



// =====================================================
// UVM Test
// =====================================================
class coverage_closure_test extends base_test;

    `uvm_component_utils(coverage_closure_test)

    function new(
        string name = "coverage_closure_test",
        uvm_component parent = null
    );
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        uvm_config_wrapper::set(
            this,
            "tb.vsequencer.run_phase",
            "default_sequence",
            coverage_closure_vseq::type_id::get()
        );

    endfunction

endclass
