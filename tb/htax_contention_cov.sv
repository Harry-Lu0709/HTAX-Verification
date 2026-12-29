///////////////////////////////////////////////////////////////////////////
// Texas A&M University
// CSCE 616 Hardware Design Verification
///////////////////////////////////////////////////////////////////////////
// htax_contention_cov - coverage of arbitration at the HTAX outports
//
// Watches the four TX interfaces. Every cycle in which port s holds a
// tx_vc_gnt is one grant: s is the source, dest is the outport it requested,
// waiting is how many OTHER ports were requesting the same outport in that
// cycle, and gnt is the channel or channels granted.
///////////////////////////////////////////////////////////////////////////
module htax_contention_cov #(parameter PORTS = 4, parameter VC = 2) (
	input logic                  clk,
	input logic                  rst_n,
	input logic [PORTS*PORTS-1:0] outport_req,   // {port 3, port 2, port 1, port 0}
	input logic [PORTS*VC-1:0]    vc_req,        // {port 3, port 2, port 1, port 0}
	input logic [PORTS*VC-1:0]    vc_gnt         // {port 3, port 2, port 1, port 0}
);

	covergroup cg_contention with function sample(int src, int dest, int waiting, bit [VC-1:0] gnt);
		option.per_instance = 1;
		// TO DO (Task 1): the coverpoints and crosses in the handout's table
		SRC : coverpoint src{
			bins ports [] = {[0:PORTS-1]};
		}
		DEST : coverpoint dest{
			bins dest_port [] = {[0:PORTS-1]};
		}
		WAITING : coverpoint waiting{
			bins value [] = {[0:3]};
		}
		GNT_VC : coverpoint gnt{
			bins gnt_vc [] = {2'b01, 2'b10, 2'b11};
		}
		X_SRC_DEST : cross SRC, DEST;
		X_DEST_WAITING : cross DEST, WAITING;
	endgroup

	cg_contention contention_cov = new();

	// Sampled on the falling edge, when every signal is stable.
	always @(negedge clk) begin
		if (rst_n) begin
			for (int s = 0; s < PORTS; s++) begin
				logic [PORTS-1:0] req_s;
				logic [VC-1:0]    gnt_s;
				int               dest, waiting;
				req_s = outport_req[s*PORTS +: PORTS];
				gnt_s = vc_gnt[s*VC +: VC];
				if (|gnt_s && $onehot(req_s)) begin
					dest    = $clog2(req_s);
					waiting = 0;
					for (int p = 0; p < PORTS; p++)
						if (p != s && outport_req[p*PORTS + dest] && |vc_req[p*VC +: VC]) waiting++;
					contention_cov.sample(s, dest, waiting, gnt_s);
				end
			end
		end
	end

endmodule
