`timescale 1ns/1ps
module tb;
reg [1:0] buttonin, buttonout;
reg clk, reset;
wire [1:0] liftpos;
wire doorpos;

lift uut(buttonout, buttonin, clk, reset, liftpos, doorpos);

always #5 clk = ~clk;

  always @(posedge clk) begin
    #1;
    $display("%4d ns | liftpos=%b doorpos=%b | out=%b in=%b | pending=%b",
             $time - 1, liftpos, doorpos, buttonout, buttonin, uut.requestedfloor);
end

initial begin
    clk = 0; reset = 1; buttonin = 0; buttonout = 0;
    #22 reset = 0;
    #20;

    // case 1: call F1, lift at GND
    @(negedge clk); buttonout = 2'b10;
    @(negedge clk); buttonout = 2'b00;
    #300;

    // case 2: GND inside, lift at F1
    @(negedge clk); buttonin = 2'b01;
    @(negedge clk); buttonin = 2'b00;
    #300;

    // case 3: two buttons at once, lift at GND
    @(negedge clk); buttonout = 2'b10; buttonin = 2'b01;
    @(negedge clk); buttonout = 2'b00; buttonin = 2'b00;
    #400;

    // case 4: two buttons at once, lift at F1
    @(negedge clk); buttonout = 2'b01; buttonin = 2'b10;
    @(negedge clk); buttonout = 2'b00; buttonin = 2'b00;
    #400;

    // case 5: lift at GND, F1 inside, then GND outside during MOVING
    @(negedge clk); buttonin = 2'b10;
    @(negedge clk); buttonin = 2'b00;
    wait (uut.state == 3'b001);
    #30;
    @(negedge clk); buttonout = 2'b01;
    @(negedge clk); buttonout = 2'b00;
    #500;

    // case 6: lift at GND, F1 inside, then two buttons together during MOVING
    @(negedge clk); buttonin = 2'b10;
    @(negedge clk); buttonin = 2'b00;
    wait (uut.state == 3'b001);
    #30;
    @(negedge clk); buttonout = 2'b01; buttonin = 2'b10;
    @(negedge clk); buttonout = 2'b00; buttonin = 2'b00;
    #500;

    $finish;
end

initial begin
    #5000;
    $display("TIMEOUT");
    $finish;
end
endmodule
