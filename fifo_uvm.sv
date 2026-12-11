
`ifndef FIFO_TOPOLOGY_SV
`define FIFO_TOPOLOGY_SV

// FIFO AGENT
class fifo_agent extends uvm_agent;

    `uvm_component_utils(fifo_agent)

    // UVM components defining part
    fifo_sequencer sequencer;
    fifo_driver    driver;
    fifo_monitor   monitor;

    // Using Constructor
    function new(string name = "fifo_agent",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // Build Phase
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        // Creating Monitor  using this
        monitor = fifo_monitor::type_id::create(
            "monitor", this
        );

        // Create driver and sequencer only when the agent is active
      
        if (get_is_active() == UVM_ACTIVE) begin

            sequencer = fifo_sequencer::type_id::create(
                "sequencer", this
            );

            driver = fifo_driver::type_id::create(
                "driver", this
            );

        end

    endfunction

    // Uding Connect Phase
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        // Connect driver with sequencer
        if (get_is_active() == UVM_ACTIVE) begin

            driver.seq_item_port.connect(
                sequencer.seq_item_export
            );

        end

    endfunction

endclass


// FIFO ENVIRONMENT

class fifo_env extends uvm_env;

    `uvm_component_utils(fifo_env)

    // Environment components defining
    fifo_agent      agent;
    fifo_scoreboard scoreboard;

    // Using Constructor
    function new(string name = "fifo_env",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // Build Phase
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        // Create FIFO agent
        agent = fifo_agent::type_id::create(
            "agent", this
        );

        // Create FIFO scoreboard
        scoreboard = fifo_scoreboard::type_id::create(
            "scoreboard", this
        );

    endfunction

    // Using Connect Phase
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        // Connect monitor analysis to scoreboard analysis implementation
        // 
        agent.monitor.ap.connect(
            scoreboard.analysis_export
        );

    endfunction

endclass

`endif
