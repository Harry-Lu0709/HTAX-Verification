class simultaneous_eot_vseq extends htax_base_vseq;

    `uvm_object_utils(simultaneous_eot_vseq)

    function new(string name = "simultaneous_eot_vseq");
        super.new(name);
    endfunction

    task body();

        fork
            // TX0
            begin
                htax_packet_c pkt0;
                `uvm_do_on_with(pkt0, p_sequencer.htax_seqr[0], 
                {
                    dest_port == 1;
                    vc == 2'b01;
                    length == 23;
                    delay == 1;
                })               
            end

            // TX3
            begin
                htax_packet_c pkt3;
                `uvm_do_on_with(pkt3, p_sequencer.htax_seqr[3], 
                {
                    dest_port == 2;
                    vc == 2'b01;
                    length == 23;
                    delay == 1;
                })
            end
        join
    endtask

endclass : simultaneous_eot_vseq



class simultaneous_eot_test extends base_test;

	`uvm_component_utils(simultaneous_eot_test)

	//Constructor
	function new (string name, uvm_component parent);
		super.new(name, parent);
	endfunction : new

	//UVM build phase
	function void build_phase(uvm_phase phase);
        uvm_config_wrapper::set(this, "tb.vsequencer.run_phase", "default_sequence",
		                        simultaneous_eot_vseq::type_id::get());
		super.build_phase(phase);
	endfunction : build_phase


endclass : simultaneous_eot_test


