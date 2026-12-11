class FIFO_driver extends uvm_driver #(FIFO_seq_item);

  `uvm_component_utils(FIFO_driver)

  virtual FIFO_intf #(32).DRV vif;

  function new(string name = "FIFO_driver",
               uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual FIFO_intf #(32).DRV)::get(
          this, "", "vif", vif))
      `uvm_fatal("DRV", "Virtual interface not found")
  endfunction

  task run_phase(uvm_phase phase);
    FIFO_seq_item req;

    vif.drv_cb.cs     <= 0;
    vif.drv_cb.wr_en  <= 0;
    vif.drv_cb.rd_en  <= 0;
    vif.drv_cb.data_in <= '0;

    wait (vif.reset == 0);

    forever begin
      seq_item_port.get_next_item(req);

      @(vif.drv_cb);

      vif.drv_cb.cs      <= req.cs;
      vif.drv_cb.wr_en   <= req.wr_en;
      vif.drv_cb.rd_en   <= req.rd_en;
      vif.drv_cb.data_in <= req.data_in;

      seq_item_port.item_done();
    end
  endtask

endclass