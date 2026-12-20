//==============================================================
// AXI Driver
//==============================================================

class axi_driver extends uvm_driver #(axi_transaction);
  `uvm_component_utils(axi_driver)

  virtual axi_if vif;
  int transaction_count = 0;

  function new(string name = "axi_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual axi_if)::get(this, "", "vif", vif))
      `uvm_fatal("DRV", "Virtual interface 'vif' not set in config_db")
  endfunction

  task run_phase(uvm_phase phase);
    axi_transaction tr;
    bit aw_done, w_done;

    `uvm_info("DRV", "Initializing signals", UVM_LOW)

    vif.awvalid = 0; vif.awaddr  = 0;
    vif.wvalid  = 0; vif.wdata   = 0; vif.wstrb = 0;
    vif.bready  = 0;
    vif.arvalid = 0; vif.araddr  = 0;
    vif.rready  = 0;

    wait (vif.aresetn);
    repeat (2) @(posedge vif.aclk);

    `uvm_info("DRV", "Starting transaction loop", UVM_LOW)

    forever begin
      seq_item_port.get_next_item(tr);
      transaction_count++;

      `uvm_info("DRV", $sformatf("Transaction #%0d addr=0x%08h data=0x%08h strb=0x%0h",
                                  transaction_count, tr.addr, tr.data, tr.strb), UVM_LOW)

      // WRITE
      @(posedge vif.aclk);
      vif.awaddr  <= tr.addr;
      vif.awvalid <= 1;
      vif.wdata   <= tr.data;
      vif.wstrb   <= tr.strb;
      vif.wvalid  <= 1;
      `uvm_info("DRV", "WRITE - Asserted AWVALID and WVALID", UVM_HIGH)

      aw_done = 0; w_done = 0;
      while (!aw_done || !w_done) begin
        @(posedge vif.aclk);
        if (vif.awready && !aw_done) begin
          vif.awvalid <= 0; vif.awaddr <= 0;
          aw_done = 1;
          `uvm_info("DRV", "WRITE - AWREADY received", UVM_HIGH)
        end
        if (vif.wready && !w_done) begin
          vif.wvalid <= 0; vif.wdata <= 0; vif.wstrb <= 0;
          w_done = 1;
          `uvm_info("DRV", "WRITE - WREADY received", UVM_HIGH)
        end
      end

      @(posedge vif.aclk);
      vif.bready <= 1;
      while (!vif.bvalid) @(posedge vif.aclk);
      `uvm_info("DRV", $sformatf("WRITE - Response received (bresp=0x%0h)", vif.bresp), UVM_HIGH)
      @(posedge vif.aclk);
      vif.bready <= 0;
      repeat (2) @(posedge vif.aclk);

      // READ
      vif.araddr  <= tr.addr;
      vif.arvalid <= 1;
      vif.rready  <= 1;
      `uvm_info("DRV", "READ - Asserted ARVALID", UVM_HIGH)

      @(posedge vif.aclk);
      while (!vif.arready) @(posedge vif.aclk);
      vif.arvalid <= 0; vif.araddr <= 0;
      `uvm_info("DRV", "READ - ARREADY received", UVM_HIGH)

      while (!vif.rvalid) @(posedge vif.aclk);
      `uvm_info("DRV", $sformatf("READ - Data: 0x%08h (rresp=0x%0h)", vif.rdata, vif.rresp), UVM_HIGH)
      @(posedge vif.aclk);
      vif.rready <= 0;

      seq_item_port.item_done();
      `uvm_info("DRV", $sformatf("Transaction #%0d COMPLETE", transaction_count), UVM_LOW)
      repeat (2) @(posedge vif.aclk);
    end
  endtask

endclass
