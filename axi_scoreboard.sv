//==============================================================
// AXI Scoreboard
//==============================================================

`uvm_analysis_imp_decl(_wr)

class axi_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(axi_scoreboard)

  uvm_analysis_imp    #(axi_read_txn,  axi_scoreboard) imp;   // reads  -> write()
  uvm_analysis_imp_wr #(axi_write_txn, axi_scoreboard) wimp;  // writes -> write_wr()

  bit [31:0] expected [0:15];
  int        num_checked = 0;
  int        num_errors  = 0;

  function new(string name = "axi_scoreboard", uvm_component parent = null);
    super.new(name, parent);
    // Model starts at the DUT's reset value (all regs 0 out of reset).
    for (int i = 0; i < 16; i++) expected[i] = 0;
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    imp  = new("imp", this);
    wimp = new("wimp", this);
  endfunction

  function void write_expected(int idx, bit [31:0] val);
    expected[idx] = val;
  endfunction

  function void write_wr(axi_write_txn t);
    int idx = t.addr >> 2;
    for (int j = 0; j < 4; j++)
      if (t.strb[j])
        expected[idx][8*j +: 8] = t.data[8*j +: 8];
  endfunction

  function void write(axi_read_txn t);
    int idx = t.addr >> 2;
    num_checked++;

    if (expected[idx] !== t.data) begin
      num_errors++;
      `uvm_error("SB", $sformatf("idx=%0d exp=0x%08h got=0x%08h", idx, expected[idx], t.data))
    end else begin
      `uvm_info("SB", $sformatf("OK idx=%0d val=0x%08h", idx, t.data), UVM_LOW)
    end
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("SB", $sformatf("Scoreboard summary: %0d checked, %0d errors",
                               num_checked, num_errors), UVM_LOW)
  endfunction

endclass
