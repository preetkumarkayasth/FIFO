class FIFO_env extends uvm_env;

  `uvm_component_utils(FIFO_env)

  FIFO_agent      agent;
  FIFO_scoreboard scoreboard;

  function new(string name = "FIFO_env",
               uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    agent = FIFO_agent::type_id::create("agent", this);

    scoreboard = FIFO_scoreboard::type_id::create(
      "scoreboard", this
    );
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    agent.monitor.analysis_port.connect(
      scoreboard.analysis_export
    );
  endfunction

endclass