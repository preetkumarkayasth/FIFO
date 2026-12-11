module FIFO_tb;

  timeunit 1ns;
  timeprecision 1ps;

  import uvm_pkg::*;
  import FIFO_pkg::*;

  bit clk;
  logic reset;

  // Clock generation
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  // Interface instance
  FIFO_intf #(32) intf (
    .clk   (clk),
    .reset (reset)
  );

  // DUT instance
  FIFO #(
    .WIDTH (32),
    .DEPTH (16)
  ) dut (
    .clk      (clk),
    .reset    (reset),
    .cs       (intf.cs),
    .wr_en    (intf.wr_en),
    .rd_en    (intf.rd_en),
    .data_in  (intf.data_in),
    .data_out (intf.data_out),
    .empty    (intf.empty),
    .full     (intf.full)
  );

  // Reset generation
  initial begin
    reset = 1'b1;
    repeat (3) @(negedge clk);
    reset = 1'b0;
  end

  // UVM configuration and test execution
  initial begin

    uvm_config_db#(virtual FIFO_intf #(32).DRV)::set(
      null,
      "uvm_test_top.env.agent.driver",
      "vif",
      intf
    );

    uvm_config_db#(virtual FIFO_intf #(32).MON)::set(
      null,
      "uvm_test_top.env.agent.monitor",
      "vif",
      intf
    );

    run_test("FIFO_test");

  end

endmodule