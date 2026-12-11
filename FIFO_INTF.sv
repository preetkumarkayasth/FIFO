
`timescale 1ns/1ps

interface FIFO_intf #(
  parameter int WIDTH = 32
)(
  input logic clk,
  input logic reset
);

  // Control and Data Signals
  logic             cs;
  logic             wr_en;
  logic             rd_en;
  logic [WIDTH-1:0] data_in;
  logic [WIDTH-1:0] data_out;
  logic             empty;
  logic             full;

  // Driver Clocking Block
  clocking drv_cb @(posedge clk);
    default input #1step output #1ns;
    output cs;
    output wr_en;
    output rd_en;
    output data_in;
    input  empty;
    input  full;
  endclocking

  // Output Monitor Clocking Block
clocking omon_cb @(posedge clk);
  default input #0;
  input cs, wr_en, rd_en, data_in;
  input data_out, empty, full;
endclocking

  // Modports
  modport DRV (
    clocking drv_cb,
    input clk,
    input reset
  );

  modport MON (
    clocking omon_cb,
    input clk,
    input reset
  );

endinterface
