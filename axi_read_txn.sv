//==============================================================
// AXI Read Observation (UVM analysis object)
//==============================================================

class axi_read_txn extends uvm_object;

  bit [31:0] addr;
  bit [31:0] data;

  `uvm_object_utils_begin(axi_read_txn)
    `uvm_field_int(addr, UVM_ALL_ON)
    `uvm_field_int(data, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "axi_read_txn");
    super.new(name);
  endfunction

endclass
