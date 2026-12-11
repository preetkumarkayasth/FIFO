class FIFO_scoreboard extends uvm_scoreboard;

  `uvm_component_utils(FIFO_scoreboard)

  uvm_analysis_imp #(FIFO_seq_item, FIFO_scoreboard) analysis_export;

  bit [31:0] expected_queue[$];

  bit [31:0] expected_data;

  int write_count = 0;
  int read_count  = 0;
  int error_count = 0;

  function new(string name = "FIFO_scoreboard",
               uvm_component parent = null);
    super.new(name, parent);
    analysis_export = new("analysis_export", this);
  endfunction

  function void write(FIFO_seq_item item);

    bit can_write;
    bit can_read;

    if (item.cs) begin

      can_write = (expected_queue.size() < 16);
      can_read  = (expected_queue.size() > 0);

      if (item.rd_en && can_read) begin

        expected_data = expected_queue.pop_front();
        read_count++;

        if (item.data_out !== expected_data) begin
          error_count++;

          `uvm_error("FIFO_SCB",
            $sformatf("READ MISMATCH: Expected = %0h, Actual = %0h",
                      expected_data, item.data_out))
        end
        else begin
          `uvm_info("FIFO_SCB",
            $sformatf("READ PASS: Data = %0h", item.data_out),
            UVM_MEDIUM)
        end

      end

      if (item.wr_en && can_write) begin

        expected_queue.push_back(item.data_in);
        write_count++;

        `uvm_info("FIFO_SCB",
          $sformatf("WRITE: Data = %0h", item.data_in),
          UVM_MEDIUM)

      end

    end

  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);

    `uvm_info("FIFO_SCB",
      $sformatf("Total Writes = %0d | Total Reads = %0d | Errors = %0d | Remaining Items = %0d",
                write_count, read_count, error_count,
                expected_queue.size()),
      UVM_LOW)

    if (error_count == 0)
      `uvm_info("FIFO_SCB", "FIFO DATA CHECK PASSED", UVM_LOW)
    else
      `uvm_error("FIFO_SCB", "FIFO DATA CHECK FAILED")

  endfunction

endclass