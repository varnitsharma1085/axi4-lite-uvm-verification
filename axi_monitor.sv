//==============================================================
// AXI Monitor
//==============================================================

class axi_monitor extends uvm_monitor;
  `uvm_component_utils(axi_monitor)

  virtual axi_if.TB vif;
  uvm_analysis_port #(axi_read_txn)  ap;   // completed reads
  uvm_analysis_port #(axi_write_txn) wap;  // completed writes

  bit [31:0] latched_awaddr;
  bit [31:0] latched_wdata;
  bit [3:0]  latched_wstrb;

  function new(string name = "axi_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap  = new("ap", this);
    wap = new("wap", this);
    if (!uvm_config_db#(virtual axi_if.TB)::get(this, "", "vif", vif))
      `uvm_fatal("MON", "Virtual interface 'vif' not set in config_db")
  endfunction

  task run_phase(uvm_phase phase);
    axi_read_txn  rt;
    axi_write_txn wt;
    forever begin
      @(posedge vif.aclk);

      // Latch AW address as soon as the AW handshake completes
      if (vif.awvalid && vif.awready)
        latched_awaddr = vif.awaddr;

      // Latch W data/strb as soon as the W handshake completes
      if (vif.wvalid && vif.wready) begin
        latched_wdata = vif.wdata;
        latched_wstrb = vif.wstrb;
      end

      // Write is fully committed once the B response handshakes
      if (vif.bvalid && vif.bready) begin
        wt = axi_write_txn::type_id::create("wt");
        wt.addr = latched_awaddr;
        wt.data = latched_wdata;
        wt.strb = latched_wstrb;
        wap.write(wt);
        `uvm_info("MON", $sformatf("WRITE COMMIT addr=0x%08h data=0x%08h strb=0x%0h",
                                    wt.addr, wt.data, wt.strb), UVM_LOW)
      end

      // Capture completed read beats for the scoreboard
      if (vif.rvalid && vif.rready) begin
        rt = axi_read_txn::type_id::create("rt");
        rt.addr = vif.araddr;
        rt.data = vif.rdata;
        ap.write(rt);
        `uvm_info("MON", $sformatf("addr=0x%08h data=0x%08h", rt.addr, rt.data), UVM_LOW)
      end
    end
  endtask

endclass
