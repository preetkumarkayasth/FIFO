class FIFO_agent extends uvm_agent;

  `uvm_component_utils(FIFO_agent)

  FIFO_sequencer sequencer;
  FIFO_driver    driver;
  FIFO_monitor   monitor;

  function new(string name = "FIFO_agent",
               uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    monitor = FIFO_monitor::type_id::create("monitor", this);

    if (get_is_active() == UVM_ACTIVE) begin
      sequencer = FIFO_sequencer::type_id::create("sequencer", this);
      driver    = FIFO_driver::type_id::create("driver", this);
    end
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (get_is_active() == UVM_ACTIVE) begin
      driver.seq_item_port.connect(sequencer.seq_item_export);
    end
  endfunction

endclass