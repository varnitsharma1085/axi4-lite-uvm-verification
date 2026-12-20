//==============================================================
// AXI Base Test
//==============================================================

class axi_base_test extends uvm_test;
  `uvm_component_utils(axi_base_test)

  axi_env env;

  function new(string name = "axi_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = axi_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);
    axi_sequence seq;

    phase.raise_objection(this, "Starting AXI layered->UVM test");
    `uvm_info("TEST", "Starting AXI UVM test", UVM_LOW)

    seq = axi_sequence::type_id::create("seq");
    seq.start(env.agt.sqr);

    // small settle margin so the last transaction's response/read
    // is fully observed by monitor/scoreboard before phase ends
    #200;

    `uvm_info("TEST", "Test completed", UVM_LOW)
    phase.drop_objection(this, "AXI UVM test finished");
  endtask

  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();
  endfunction

endclass
