class FIFO_seq_item extends uvm_sequence_item;

  rand bit             cs;
  rand bit             wr_en;
  rand bit             rd_en;
  rand bit [31:0]      data_in;

  bit [31:0]           data_out;
  bit                  empty;
  bit                  full;

  `uvm_object_utils_begin(FIFO_seq_item)
    `uvm_field_int(cs,       UVM_ALL_ON)
    `uvm_field_int(wr_en,    UVM_ALL_ON)
    `uvm_field_int(rd_en,    UVM_ALL_ON)
    `uvm_field_int(data_in,  UVM_ALL_ON)
    `uvm_field_int(data_out, UVM_ALL_ON)
    `uvm_field_int(empty,    UVM_ALL_ON)
    `uvm_field_int(full,     UVM_ALL_ON)
  `uvm_object_utils_end

  constraint control_c {
    if (!cs) {
      wr_en == 0;
      rd_en == 0;
    }
  }

  function new(string name = "FIFO_seq_item");
    super.new(name);
  endfunction

endclass