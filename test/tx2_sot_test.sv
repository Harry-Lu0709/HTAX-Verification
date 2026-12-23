class tx2_sot_vseq extends htax_base_vseq;

    `uvm_object_utils(tx2_sot_vseq)

    function new(string name = "tx2_sot_vseq");
        super.new(name);
    endfunction

    
task body();

    htax_packet_c pkt2;

    `uvm_do_on_with(pkt2,
        p_sequencer.htax_seqr[2],
            {
            dest_port == 3;
            delay == 1;
            length == 20;
            vc == 2'b01;
        })


endtask


endclass : tx2_sot_vseq


class tx2_sot_test extends base_test;

    `uvm_component_utils(tx2_sot_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);

        uvm_config_wrapper::set(
            this,
            "tb.vsequencer.run_phase",
            "default_sequence",
            tx2_sot_vseq::type_id::get()
        );

        super.build_phase(phase);

    endfunction

endclass : tx2_sot_test
