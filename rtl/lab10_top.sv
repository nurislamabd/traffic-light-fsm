`timescale 1ns / 1ps

module lab10_top(
    input  logic        clk100MHz,
    input  logic        BTNC,
    input  logic [15:0] SW,
    output logic [15:0] LED,
    output logic  [7:0] JA,
    output logic  [7:0] JB
);

    // Periodic enable signal: 1 Hz tick from 100 MHz clock
    logic enable;
    clock_enable #(.PERIOD_MS(1000)) D0(.clk(clk100MHz), .reset(1'b0), .enb_out(enable));

    // Person-Waiting Memory: stores button press until next enable pulse
    logic person_waiting;
    always_ff @(posedge clk100MHz) begin
        if (BTNC)
            person_waiting <= 1'b1;
        else if (enable)
            person_waiting <= 1'b0;
        else
            person_waiting <= person_waiting;
    end

    // Traffic Light FSM
    // SW[2]=reset, SW[1]=t_c, SW[0]=t_h, BTNC->person_waiting
    // JB[0]=Cattell Red, JB[1]=Cattell Yellow, JB[2]=Cattell Green
    // JA[2]=High Red,    JA[1]=High Yellow,    JA[0]=High Green
    traffic_light D1(
        .clk           (clk100MHz),
        .reset         (SW[2]),
        .enable        (enable),
        .t_c           (SW[1]),
        .t_h           (SW[0]),
        .person_waiting(person_waiting),
        .lc_red        (JB[0]),
        .lc_yellow     (JB[1]),
        .lc_green      (JB[2]),
        .lh_red        (JA[2]),
        .lh_yellow     (JA[1]),
        .lh_green      (JA[0])
    );

endmodule
