//==============================================================
// AXI4-Lite Functional Coverage (UVM component)
//==============================================================
class axi_coverage extends uvm_component;
  `uvm_component_utils(axi_coverage)

  virtual axi_if vif;

  // Snapshot variables (sampled every clock, same as original)
  logic        s_awvalid, s_awready;
  logic [31:0] s_awaddr;
  logic        s_wvalid,  s_wready;
  logic [31:0] s_wdata;
  logic  [3:0] s_wstrb;
  logic        s_bvalid,  s_bready;
  logic  [1:0] s_bresp;
  logic        s_arvalid, s_arready;
  logic [31:0] s_araddr;
  logic        s_rvalid,  s_rready;
  logic [31:0] s_rdata;
  logic  [1:0] s_rresp;
  logic        s_aresetn;

  // Latched values for AW x W cross coverage (AW/W handshake on
  // different cycles, same reasoning as the original class)
  logic [31:0] cross_awaddr;
  logic  [3:0] cross_wstrb;

  //------------------------------------------------------------
  // Covergroup 1 - Write Address Channel
  //------------------------------------------------------------
  covergroup cg_aw_channel;
    cp_aw_handshake: coverpoint (s_awvalid & s_awready) {
      bins handshake = {1'b1};
    }
    cp_aw_addr_region: coverpoint s_awaddr[7:0]
        iff (s_awvalid & s_awready) {
      bins low_regs  = {[8'h00 : 8'h0F]};
      bins mid_regs  = {[8'h10 : 8'h1F]};
      bins high_regs = {[8'h20 : 8'hFF]};
    }
    cp_aw_addr_align: coverpoint s_awaddr[3:2]
        iff (s_awvalid & s_awready) {
      bins offset_0 = {2'b00};
      bins offset_1 = {2'b01};
      bins offset_2 = {2'b10};
      bins offset_3 = {2'b11};
    }
  endgroup

  //------------------------------------------------------------
  // Covergroup 2 - Write Data Channel
  //------------------------------------------------------------
  covergroup cg_w_channel;
    cp_w_handshake: coverpoint (s_wvalid & s_wready) {
      bins handshake = {1'b1};
    }
    cp_w_strb: coverpoint s_wstrb iff (s_wvalid & s_wready) {
      bins full_word  = {4'hF};
      bins upper_half = {4'hC};
      bins lower_half = {4'h3};
      bins byte3      = {4'h8};
      bins byte2      = {4'h4};
      bins byte1      = {4'h2};
      bins byte0      = {4'h1};
      bins other      = default;
    }
    cp_w_data_range: coverpoint s_wdata iff (s_wvalid & s_wready) {
      bins all_zeros = {32'h0000_0000};
      bins all_ones  = {32'hFFFF_FFFF};
      bins mid_range = {[32'h0000_0001 : 32'hFFFFFFFE]};
    }
  endgroup

  //------------------------------------------------------------
  // Covergroup 3 - Write Response Channel
  //------------------------------------------------------------
  covergroup cg_b_channel;
    cp_b_handshake: coverpoint (s_bvalid & s_bready) {
      bins handshake = {1'b1};
    }
    cp_bresp: coverpoint s_bresp iff (s_bvalid) {
      bins        okay   = {2'b00};
      ignore_bins exokay = {2'b01};
      ignore_bins slverr = {2'b10};
      ignore_bins decerr = {2'b11};
    }
  endgroup

  //------------------------------------------------------------
  // Covergroup 4 - Read Address Channel
  //------------------------------------------------------------
  covergroup cg_ar_channel;
    cp_ar_handshake: coverpoint (s_arvalid & s_arready) {
      bins handshake = {1'b1};
    }
    cp_ar_addr_region: coverpoint s_araddr[7:0]
        iff (s_arvalid & s_arready) {
      bins low_regs  = {[8'h00 : 8'h0F]};
      bins mid_regs  = {[8'h10 : 8'h1F]};
      bins high_regs = {[8'h20 : 8'hFF]};
    }
    cp_ar_addr_align: coverpoint s_araddr[3:2]
        iff (s_arvalid & s_arready) {
      bins offset_0 = {2'b00};
      bins offset_1 = {2'b01};
      bins offset_2 = {2'b10};
      bins offset_3 = {2'b11};
    }
  endgroup

  //------------------------------------------------------------
  // Covergroup 5 - Read Data Channel
  //------------------------------------------------------------
  covergroup cg_r_channel;
    cp_r_handshake: coverpoint (s_rvalid & s_rready) {
      bins handshake = {1'b1};
    }
    cp_rresp: coverpoint s_rresp iff (s_rvalid) {
      bins        okay   = {2'b00};
      ignore_bins exokay = {2'b01};
      ignore_bins slverr = {2'b10};
      ignore_bins decerr = {2'b11};
    }
    cp_r_data_range: coverpoint s_rdata iff (s_rvalid & s_rready) {
      bins all_zeros = {32'h0000_0000};
      bins all_ones  = {32'hFFFF_FFFF};
      bins mid_range = {[32'h0000_0001 : 32'hFFFFFFFE]};
    }
  endgroup

  //------------------------------------------------------------
  // Covergroup 6 - Cross: AW address region x W strobe type
  //------------------------------------------------------------
  covergroup cg_aw_w_cross;
    cp_addr_rgn: coverpoint cross_awaddr[7:5] {
      bins region_low  = {3'b000};
      bins region_high = {[3'b001:3'b111]};
    }
    cp_strb_type: coverpoint cross_wstrb {
      bins full_word = {4'hF};
      bins partial   = {[4'h1 : 4'hE]};
    }
    cx_addr_strb: cross cp_addr_rgn, cp_strb_type;
  endgroup

  //------------------------------------------------------------
  // Covergroup 7 - Reset behavior
  //------------------------------------------------------------
  covergroup cg_reset;
    cp_reset: coverpoint s_aresetn {
      bins in_reset     = {1'b0};
      bins out_of_reset = {1'b1};
    }
    cp_valids_during_reset: coverpoint ((s_awvalid==0) &&
                                         (s_wvalid ==0) &&
                                         (s_arvalid==0))
        iff (!s_aresetn) {
      bins all_low = {1'b1};
    }
  endgroup

  function new(string name = "axi_coverage", uvm_component parent = null);
    super.new(name, parent);
    cg_aw_channel = new();
    cg_w_channel  = new();
    cg_b_channel  = new();
    cg_ar_channel = new();
    cg_r_channel  = new();
    cg_aw_w_cross = new();
    cg_reset      = new();
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual axi_if)::get(this, "", "vif", vif))
      `uvm_fatal("COV", "Virtual interface 'vif' not set in config_db")
  endfunction

  task run_phase(uvm_phase phase);
    forever begin
      @(posedge vif.aclk);
      sample();
    end
  endtask

  function void sample();
    s_awvalid = vif.awvalid;  s_awready = vif.awready;
    s_awaddr  = vif.awaddr;
    s_wvalid  = vif.wvalid;   s_wready  = vif.wready;
    s_wdata   = vif.wdata;    s_wstrb   = vif.wstrb;
    s_bvalid  = vif.bvalid;   s_bready  = vif.bready;
    s_bresp   = vif.bresp;
    s_arvalid = vif.arvalid;  s_arready = vif.arready;
    s_araddr  = vif.araddr;
    s_rvalid  = vif.rvalid;   s_rready  = vif.rready;
    s_rdata   = vif.rdata;    s_rresp   = vif.rresp;
    s_aresetn = vif.aresetn;

    if (s_awvalid & s_awready)
      cross_awaddr = s_awaddr;

    cg_aw_channel.sample();
    cg_w_channel.sample();
    cg_b_channel.sample();
    cg_ar_channel.sample();
    cg_r_channel.sample();
    cg_reset.sample();

    if (s_wvalid & s_wready) begin
      cross_wstrb = s_wstrb;
      cg_aw_w_cross.sample();
    end
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("COV", "----------------------------------------------------", UVM_LOW)
    `uvm_info("COV", " AXI4-Lite Functional Coverage Report", UVM_LOW)
    `uvm_info("COV", "----------------------------------------------------", UVM_LOW)
    `uvm_info("COV", $sformatf("  AW Channel  : %.1f%%", cg_aw_channel.get_coverage()), UVM_LOW)
    `uvm_info("COV", $sformatf("  W  Channel  : %.1f%%", cg_w_channel.get_coverage()), UVM_LOW)
    `uvm_info("COV", $sformatf("  B  Channel  : %.1f%%", cg_b_channel.get_coverage()), UVM_LOW)
    `uvm_info("COV", $sformatf("  AR Channel  : %.1f%%", cg_ar_channel.get_coverage()), UVM_LOW)
    `uvm_info("COV", $sformatf("  R  Channel  : %.1f%%", cg_r_channel.get_coverage()), UVM_LOW)
    `uvm_info("COV", $sformatf("  AW x W Cross: %.1f%%", cg_aw_w_cross.get_coverage()), UVM_LOW)
    `uvm_info("COV", $sformatf("  Reset       : %.1f%%", cg_reset.get_coverage()), UVM_LOW)
    `uvm_info("COV", $sformatf("  TOTAL       : %.1f%%", $get_coverage()), UVM_LOW)
    `uvm_info("COV", "----------------------------------------------------", UVM_LOW)
  endfunction

endclass
