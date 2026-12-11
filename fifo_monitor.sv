class FIFO_monitor extends uvm_monitor;

  `uvm_component_utils(FIFO_monitor)

  virtual FIFO_intf #(32).MON vif;

  uvm_analysis_port #(FIFO_seq_item) analysis_port;

  function new(string name = "FIFO_monitor",
               uvm_component parent = null);
    super.new(name, parent);
    analysis_port = new("analysis_port", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual FIFO_intf #(32).MON)::get(
          this, "", "vif", vif))
      `uvm_fatal("MON", "Virtual interface not found")
  endfunction

  task run_phase(uvm_phase phase);
    FIFO_seq_item item;

    forever begin
      @(vif.omon_cb);

      if (!vif.reset) begin
        item = FIFO_seq_item::type_id::create("item");

        item.cs       = vif.omon_cb.cs;
        item.wr_en    = vif.omon_cb.wr_en;
        item.rd_en    = vif.omon_cb.rd_en;
        item.data_in  = vif.omon_cb.data_in;
        item.data_out = vif.omon_cb.data_out;
        item.empty    = vif.omon_cb.empty;
        item.full     = vif.omon_cb.full;

        analysis_port.write(item);
      end
    end
  endtask

endclass