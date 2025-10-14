//////////////////////////////////////////////////////////////////
// In environment class we created a custom constructor by using mailboxes for
// generator, driver, scoreboard, reference and interface . Here by using task
// method we are calling every class by object handle.
/////////////////////////////////////////////////////////////////

class environment;

  // virtual interface to DUT
  virtual de_skew des;

  // mailboxes
  mailbox #(transaction) gdmbx;  // generator → driver
  mailbox #(transaction) msmbx;  // monitor → scoreboard
  mailbox #(transaction) rsmbx;  // reference → scoreboard
  event done;
  // components
  generator gen;
  driver    drv;
  monitor   mon;
  reference refe;
  scoreboard sco;

  // constructor
  function new(virtual de_skew des);
    this.des = des;

    // create mailboxes
    gdmbx = new();
    msmbx = new();
    rsmbx = new();

    // instantiate components with correct constructor calls
    gen  = new(gdmbx);                   // generator(mailbox)
    drv  = new(gdmbx, des);              // driver(mailbox, vif)
    mon  = new(des,msmbx, rsmbx);              // monitor(mailbox, vif)
    refe = new(msmbx, rsmbx);            // reference(mbx_from_mon, mbx_to_sco)
    sco  = new(rsmbx, msmbx);            // scoreboard(mbx_from_ref, mbx_from_mon)
  endfunction

  // run all components
  task main();
    fork
      gen.main();
      drv.main();
      mon.main();
      refe.main();
      sco.main();
    join_none
  endtask

endclass

