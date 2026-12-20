//==============================================================
// AXI Write Obseravtion
//==============================================================
class axi_write_txn extends uvm_object;

  bit [31:0] addr;
  bit [31:0] data;
  bit [3:0]  strb;

  `uvm_object_utils_begin(axi_write_txn)
    `uvm_field_int(addr, UVM_ALL_ON)
    `uvm_field_int(data, UVM_ALL_ON)
    `uvm_field_int(strb, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "axi_write_txn");
    super.new(name);
  endfunction

endclass