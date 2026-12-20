//==============================================================
// TB Top 
//==============================================================

`timescale 1ns/1ps

import uvm_pkg::*;
`include "uvm_macros.svh"
import axi_pkg::*;

module tb_top;
  localparam CLK_PERIOD = 10;
  bit clk  = 0;
  bit rstn = 0;

  always #(CLK_PERIOD/2) clk = ~clk;

  axi_if axi_if_i();
  assign axi_if_i.aclk    = clk;
  assign axi_if_i.aresetn = rstn;

  axi_slave dut (
    .aclk     (axi_if_i.aclk),    .aresetn  (axi_if_i.aresetn),
    .s_awvalid(axi_if_i.awvalid), .s_awready(axi_if_i.awready),
    .s_awaddr (axi_if_i.awaddr),
    .s_wvalid (axi_if_i.wvalid),  .s_wready (axi_if_i.wready),
    .s_wdata  (axi_if_i.wdata),   .s_wstrb  (axi_if_i.wstrb),
    .s_bvalid (axi_if_i.bvalid),  .s_bready (axi_if_i.bready),
    .s_bresp  (axi_if_i.bresp),
    .s_arvalid(axi_if_i.arvalid), .s_arready(axi_if_i.arready),
    .s_araddr (axi_if_i.araddr),
    .s_rvalid (axi_if_i.rvalid),  .s_rready (axi_if_i.rready),
    .s_rdata  (axi_if_i.rdata),   .s_rresp  (axi_if_i.rresp)
  );

  axi_assertions u_assertions (.axi(axi_if_i));

  // Force all master-side signals to a known 0 at time 0 so
  // {awvalid,wvalid,arvalid} = 3'b000 during reset (same as before).
  initial begin
    axi_if_i.awvalid = 0; axi_if_i.awaddr  = 0;
    axi_if_i.wvalid  = 0; axi_if_i.wdata   = 0; axi_if_i.wstrb  = 0;
    axi_if_i.bready  = 0;
    axi_if_i.arvalid = 0; axi_if_i.araddr  = 0;
    axi_if_i.rready  = 0;
  end

  // Reset generation - concurrent with, not gated by, run_test()
  initial begin
    rstn = 0;
    repeat (8) @(posedge clk);
    rstn = 1;
    $display("[%0t] Reset deasserted", $time);
  end

  // Publish the virtual interface and hand control to UVM
  initial begin
    uvm_config_db#(virtual axi_if)::set(null, "*", "vif", axi_if_i);
    uvm_config_db#(virtual axi_if.TB)::set(null, "*", "vif", axi_if_i);
    run_test("axi_base_test");
  end

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_top);
  end
endmodule
