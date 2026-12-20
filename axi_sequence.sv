//==============================================================
// AXI Sequence
//==============================================================
class axi_sequence extends uvm_sequence #(axi_transaction);
  `uvm_object_utils(axi_sequence)

  function new(string name = "axi_sequence");
    super.new(name);
  endfunction

  task body();
    axi_transaction tr;
    int i = 0;

    `uvm_info("SEQ", "Starting to generate transactions", UVM_LOW)

    // ---- Group A: mid-region 0x10-0x1C, full strobe ----
    for (int k = 0; k < 4; k++) begin
      tr = axi_transaction::type_id::create($sformatf("tr_%0d", i));
      start_item(tr);
      tr.addr = 32'h10 + (k*4);
      tr.data = 32'h12345678 + k;
      tr.strb = 4'hF;
      `uvm_info("SEQ", $sformatf("Tx %0d addr=0x%08h data=0x%08h strb=0x%0h",
                                  i, tr.addr, tr.data, tr.strb), UVM_LOW)
      finish_item(tr);
      i++;
    end

    // ---- Group B: low-region 0x00-0x0C, full strobe ----
    for (int k = 0; k < 4; k++) begin
      tr = axi_transaction::type_id::create($sformatf("tr_%0d", i));
      start_item(tr);
      tr.addr = 32'h00 + (k*4);
      tr.data = 32'hDEAD0000 + k;
      tr.strb = 4'hF;
      `uvm_info("SEQ", $sformatf("Tx %0d addr=0x%08h data=0x%08h strb=0x%0h",
                                  i, tr.addr, tr.data, tr.strb), UVM_LOW)
      finish_item(tr);
      i++;
    end

    // ---- Group C: high-region 0x20, full strobe ----
    tr = axi_transaction::type_id::create($sformatf("tr_%0d", i));
    start_item(tr);
    tr.addr = 32'h20; tr.data = 32'hCAFEF00D; tr.strb = 4'hF;
    `uvm_info("SEQ", $sformatf("Tx %0d addr=0x%08h data=0x%08h strb=0x%0h (high+full)",
                                i, tr.addr, tr.data, tr.strb), UVM_LOW)
    finish_item(tr);
    i++;

    // ---- Group D: edge-case data values ----
    tr = axi_transaction::type_id::create($sformatf("tr_%0d", i));
    start_item(tr);
    tr.addr = 32'h08; tr.data = 32'h00000000; tr.strb = 4'hF;
    `uvm_info("SEQ", $sformatf("Tx %0d addr=0x%08h data=0x%08h strb=0x%0h (all-zeros)",
                                i, tr.addr, tr.data, tr.strb), UVM_LOW)
    finish_item(tr);
    i++;

    tr = axi_transaction::type_id::create($sformatf("tr_%0d", i));
    start_item(tr);
    tr.addr = 32'h0C; tr.data = 32'hFFFFFFFF; tr.strb = 4'hF;
    `uvm_info("SEQ", $sformatf("Tx %0d addr=0x%08h data=0x%08h strb=0x%0h (all-ones)",
                                i, tr.addr, tr.data, tr.strb), UVM_LOW)
    finish_item(tr);
    i++;

    // ---- Group E: half-word strobes on mid-region ----
    tr = axi_transaction::type_id::create($sformatf("tr_%0d", i));
    start_item(tr);
    tr.addr = 32'h10; tr.data = 32'hAABBCCDD; tr.strb = 4'hC;
    `uvm_info("SEQ", $sformatf("Tx %0d addr=0x%08h data=0x%08h strb=0x%0h (upper-half mid)",
                                i, tr.addr, tr.data, tr.strb), UVM_LOW)
    finish_item(tr);
    i++;

    tr = axi_transaction::type_id::create($sformatf("tr_%0d", i));
    start_item(tr);
    tr.addr = 32'h14; tr.data = 32'h11223344; tr.strb = 4'h3;
    `uvm_info("SEQ", $sformatf("Tx %0d addr=0x%08h data=0x%08h strb=0x%0h (lower-half mid)",
                                i, tr.addr, tr.data, tr.strb), UVM_LOW)
    finish_item(tr);
    i++;

    // ---- Group F: single-byte strobes ----
    tr = axi_transaction::type_id::create($sformatf("tr_%0d", i));
    start_item(tr);
    tr.addr = 32'h00; tr.data = 32'hAA000000; tr.strb = 4'h8;
    `uvm_info("SEQ", $sformatf("Tx %0d addr=0x%08h data=0x%08h strb=0x%0h (byte3)",
                                i, tr.addr, tr.data, tr.strb), UVM_LOW)
    finish_item(tr);
    i++;

    tr = axi_transaction::type_id::create($sformatf("tr_%0d", i));
    start_item(tr);
    tr.addr = 32'h04; tr.data = 32'h00BB0000; tr.strb = 4'h4;
    `uvm_info("SEQ", $sformatf("Tx %0d addr=0x%08h data=0x%08h strb=0x%0h (byte2)",
                                i, tr.addr, tr.data, tr.strb), UVM_LOW)
    finish_item(tr);
    i++;

    tr = axi_transaction::type_id::create($sformatf("tr_%0d", i));
    start_item(tr);
    tr.addr = 32'h18; tr.data = 32'h0000CC00; tr.strb = 4'h2;
    `uvm_info("SEQ", $sformatf("Tx %0d addr=0x%08h data=0x%08h strb=0x%0h (byte1)",
                                i, tr.addr, tr.data, tr.strb), UVM_LOW)
    finish_item(tr);
    i++;

    tr = axi_transaction::type_id::create($sformatf("tr_%0d", i));
    start_item(tr);
    tr.addr = 32'h1C; tr.data = 32'h000000DD; tr.strb = 4'h1;
    `uvm_info("SEQ", $sformatf("Tx %0d addr=0x%08h data=0x%08h strb=0x%0h (byte0)",
                                i, tr.addr, tr.data, tr.strb), UVM_LOW)
    finish_item(tr);
    i++;

    // ---- Group G: high-region + partial strobe ----
    tr = axi_transaction::type_id::create($sformatf("tr_%0d", i));
    start_item(tr);
    tr.addr = 32'h20; tr.data = 32'hAABBCCDD; tr.strb = 4'hC;
    `uvm_info("SEQ", $sformatf("Tx %0d addr=0x%08h data=0x%08h strb=0x%0h (high+upper-half)",
                                i, tr.addr, tr.data, tr.strb), UVM_LOW)
    finish_item(tr);
    i++;

    tr = axi_transaction::type_id::create($sformatf("tr_%0d", i));
    start_item(tr);
    tr.addr = 32'h24; tr.data = 32'hAABBCCDD; tr.strb = 4'hC;
    `uvm_info("SEQ", $sformatf("Tx %0d addr=0x%08h data=0x%08h strb=0x%0h (high+partial-2)",
                                i, tr.addr, tr.data, tr.strb), UVM_LOW)
    finish_item(tr);
    i++;

    tr = axi_transaction::type_id::create($sformatf("tr_%0d", i));
    start_item(tr);
    tr.addr = 32'h24; tr.data = 32'h11223344; tr.strb = 4'h3;
    `uvm_info("SEQ", $sformatf("Tx %0d addr=0x%08h data=0x%08h strb=0x%0h (high+lower-half)",
                                i, tr.addr, tr.data, tr.strb), UVM_LOW)
    finish_item(tr);
    i++;

    `uvm_info("SEQ", $sformatf("All %0d transactions generated", i), UVM_LOW)
  endtask

endclass
