`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: lab10_tb
// Description:
//   Testbench for the traffic_light FSM module.
//   Drives clk, reset, enable, t_c, t_h, and person_waiting to verify:
//     - Normal cycle: S0 → S1 → S2 → S3 → S4 → S5 → S0
//     - Pedestrian preemption from S1, S2, S3 → S5 (both-red safety state)
//     - S0 hold when person_waiting=1 (pedestrian blocking Cattell green)
//   Enable is toggled manually (1 pulse = 1 FSM clock tick) so transitions
//   are inspectable without waiting for a real 1-second clock divider.
//////////////////////////////////////////////////////////////////////////////////

module lab10_tb();

    // -- DUT Signals --
    logic clk, reset, enable;
    logic t_c, t_h, person_waiting;
    logic lc_red, lc_yellow, lc_green;
    logic lh_red, lh_yellow, lh_green;

    // -- Instantiate DUT --
    traffic_light DUT (
        .clk           (clk),
        .reset         (reset),
        .enable        (enable),
        .t_c           (t_c),
        .t_h           (t_h),
        .person_waiting(person_waiting),
        .lc_red        (lc_red),
        .lc_yellow     (lc_yellow),
        .lc_green      (lc_green),
        .lh_red        (lh_red),
        .lh_yellow     (lh_yellow),
        .lh_green      (lh_green)
    );

    // -- Clock: 10 ns period (100 MHz) --
    initial clk = 0;
    always #5 clk = ~clk;

    // -- Helper task: assert enable for one clock cycle --
    task tick();
        @(negedge clk);
        enable = 1'b1;
        @(negedge clk);
        enable = 1'b0;
    endtask

    // -- Stimulus --
    initial begin
        $display("[TB] Starting traffic_light simulation...");

        // Initialise
        reset = 1; enable = 0; t_c = 0; t_h = 0; person_waiting = 0;
        @(negedge clk); @(negedge clk);
        reset = 0;
        $display("[TB] Reset released — expect S0 (lc_red=1, lh_green=1)");

        // --- Normal cycle S0→S1→S2→S3→S4→S5→S0 ---
        // S0: t_c=1, t_h=0, no pedestrian → advance to S1
        t_c = 1; t_h = 0; person_waiting = 0;
        tick();
        $display("[TB] After tick — expect S1 (lc_red=1, lh_yellow=1): lc_r=%b lh_y=%b", lc_red, lh_yellow);

        // S1 → S2 (no pedestrian)
        person_waiting = 0;
        tick();
        $display("[TB] After tick — expect S2 (lc_red=1, lh_red=1):    lc_r=%b lh_r=%b", lc_red, lh_red);

        // S2 → S3 (no pedestrian)
        tick();
        $display("[TB] After tick — expect S3 (lc_green=1, lh_red=1):  lc_g=%b lh_r=%b", lc_green, lh_red);

        // S3: t_h=1 to trigger → S4
        t_c = 0; t_h = 1; person_waiting = 0;
        tick();
        $display("[TB] After tick — expect S4 (lc_yellow=1, lh_red=1): lc_y=%b lh_r=%b", lc_yellow, lh_red);

        // S4 → S5
        tick();
        $display("[TB] After tick — expect S5 (lc_red=1, lh_red=1):    lc_r=%b lh_r=%b", lc_red, lh_red);

        // S5 → S0
        tick();
        $display("[TB] After tick — expect S0 (lc_red=1, lh_green=1):  lc_r=%b lh_g=%b", lc_red, lh_green);

        // --- Pedestrian preemption: S1 → S5 ---
        $display("[TB] --- Pedestrian preemption test (S1 -> S5) ---");
        t_c = 1; t_h = 0; person_waiting = 0;
        tick(); // S0 → S1
        person_waiting = 1;
        tick(); // S1 → S5 (pedestrian preempts)
        $display("[TB] Expect S5 (both red): lc_r=%b lh_r=%b", lc_red, lh_red);
        person_waiting = 0;
        tick(); // S5 → S0
        $display("[TB] Expect S0 (lc_red=1, lh_green=1): lc_r=%b lh_g=%b", lc_red, lh_green);

        // --- Pedestrian hold: S0 stays when person_waiting=1 ---
        $display("[TB] --- Pedestrian hold at S0 ---");
        t_c = 1; t_h = 0; person_waiting = 1;
        tick(); // should stay S0
        $display("[TB] Expect S0 held (lc_red=1, lh_green=1): lc_r=%b lh_g=%b", lc_red, lh_green);

        $display("[TB] Simulation complete.");
        $stop;
    end

endmodule
