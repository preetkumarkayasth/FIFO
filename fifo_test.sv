class FIFO_test extends uvm_test;

  `uvm_component_utils(FIFO_test)

  FIFO_env      env;
  FIFO_sequence seq;

  function new(string name = "FIFO_test",
               uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    env = FIFO_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);
    super.run_phase(phase);

    phase.raise_objection(this);

    seq = FIFO_sequence::type_id::create("seq");

    seq.start(env.agent.sequencer);

    #100ns;

    phase.drop_objection(this);
  endtask

endclass