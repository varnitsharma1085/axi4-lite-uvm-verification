//==============================================================
// AXI Transaction (UVM sequence item)
//==============================================================

class axi_transaction extends uvm_sequence_item;

  rand bit [31:0] addr;
  rand bit [31:0] data;
  rand bit [3:0]  strb;   // write strobe (default full-word)

  `uvm_object_utils_begin(axi_transaction)
    `uvm_field_int(addr, UVM_ALL_ON)
    `uvm_field_int(data, UVM_ALL_ON)
    `uvm_field_int(strb, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "axi_transaction");
    super.new(name);
    strb = 4'hF;  // default: full word write (same default as layered TB)
  endfunction

endclass
