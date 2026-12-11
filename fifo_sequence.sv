class FIFO_sequence extends uvm_sequence #(FIFO_seq_item);

  `uvm_object_utils(FIFO_sequence)

  function new(string name = "FIFO_sequence");
    super.new(name);
  endfunction

  virtual task body();

    FIFO_seq_item req;

    repeat (50) begin

      req = FIFO_seq_item::type_id::create("req");

      start_item(req);

      if (!req.randomize())
        `uvm_fatal("SEQ", "FIFO transaction randomization failed")

      finish_item(req);

    end

  endtask

endclass