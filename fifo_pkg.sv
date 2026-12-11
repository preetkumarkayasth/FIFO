package FIFO_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  parameter int WIDTH = 32;
  parameter int DEPTH = 16;

  `include "FIFO_seq_item.sv"
  `include "FIFO_sequence.sv"
  `include "FIFO_sequencer.sv"
  `include "FIFO_driver.sv"
  `include "FIFO_monitor.sv"
  `include "FIFO_scoreboard.sv"
  `include "FIFO_agent.sv"
  `include "FIFO_env.sv"
  `include "FIFO_test.sv"

endpackage