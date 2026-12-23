
class tx3_data_vseq extends htax_base_vseq;

    `uvm_object_utils(tx3_data_vseq)

    function new(string name = "tx3_data_vseq");
        super.new(name);
    endfunction

    task body();

        htax_packet_c pkt;

        `uvm_do_on_with(pkt,
            p_sequencer.htax_seqr[3],
            {
                dest_port == 0;
                vc == 2'b01;
                length == 23;
                delay == 1;
            })

    endtask

endclass

class tx3_data_test extends base_test;

    `uvm_component_utils(tx3_data_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);

        uvm_config_wrapper::set(
            this,
            "tb.vsequencer.run_phase",
            "default_sequence",
            tx3_data_vseq::type_id::get()
        );

        super.build_phase(phase);

    endfunction

endclass : tx3_data_test