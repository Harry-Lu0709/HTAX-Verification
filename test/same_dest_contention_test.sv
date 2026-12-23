class same_dest_contention_vseq extends htax_base_vseq;

    `uvm_object_utils(same_dest_contention_vseq)

    function new(string name = "same_dest_contention_vseq");
        super.new(name);
    endfunction

    
    
    
    
    task body();

            fork
                begin
                    htax_packet_c pkt0;

                    `uvm_do_on_with(pkt0,
                        p_sequencer.htax_seqr[0],
                        {
                            dest_port == 3;
                            vc == 2'b01;
                            length == 8;
                            delay == 1;
                        })
                end

                begin
                    htax_packet_c pkt2;

                    `uvm_do_on_with(pkt2,
                        p_sequencer.htax_seqr[2],
                        {
                            dest_port == 3;
                            vc == 2'b01;
                            length == 46;
                            delay == 1;
                        })
                end
            join

    endtask



endclass

class same_dest_contention_test extends base_test;

    `uvm_component_utils(same_dest_contention_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);

        uvm_config_wrapper::set(
            this,
            "tb.vsequencer.run_phase",
            "default_sequence",
            same_dest_contention_vseq::type_id::get()
        );

        super.build_phase(phase);

    endfunction

endclass : same_dest_contention_test