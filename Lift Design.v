
`timescale 1ns/1ps

module lift( buttonout, buttonin, clk, reset, liftpos, doorpos);
input [1:0]buttonout, buttonin;
input clk, reset;
output reg [1:0]liftpos; 
output reg doorpos;

reg [1:0]requestedfloor;

reg[2:0]state;

reg[31:0]timer;

parameter OPEN=1'b1, CLOSE=1'b0;
parameter GND=2'b01, F1=2'b10;
parameter REST=3'b000, MOVING=3'b001, DOOROPEN=3'b010, DOORCLOSE=3'b011;
parameter TRAVELTIME=10, DOORTIME=2, OPENTIME=4;

always@(posedge clk or posedge reset)

if(reset)
begin
state<=REST;
liftpos<=GND;
doorpos<=CLOSE;
requestedfloor<=2'b00;
timer<=0;
end 

else
begin

 requestedfloor <= requestedfloor | {(buttonin[1] | buttonout[1]),(buttonin[0] | buttonout[0])};


case(state)

REST:
begin
timer<=0;
if(liftpos==GND && (requestedfloor & GND)!=0)
state<=DOOROPEN;

else if(liftpos==GND && (requestedfloor & F1)!=0)
state<=MOVING;

else if(liftpos==F1 && (requestedfloor & F1)!=0)
state<=DOOROPEN;

else if(liftpos==F1 && (requestedfloor & GND)!=0)
state<=MOVING;


end

MOVING:
begin

if(timer<TRAVELTIME-1)
   timer <= timer+1;
else
begin
if(liftpos==GND)
liftpos<=F1;

else if(liftpos==F1)
liftpos<=GND;

timer<=0;
state<=DOOROPEN;
end
end

DOOROPEN:
begin

if(timer==DOORTIME-1)  
   doorpos<=OPEN;  
  
if(timer<DOORTIME+OPENTIME-1)
timer<=timer+1;


else
begin
state<=DOORCLOSE;
timer<=0;
end
end


DOORCLOSE:
begin
doorpos<=CLOSE;

if(timer < DOORTIME-1)
timer <= timer + 1;

else
begin
state<=REST;
timer<=0;
requestedfloor<=(requestedfloor & ~liftpos) | {(buttonin[1] | buttonout[1]),(buttonin[0] | buttonout[0])};
end
end



default: state<=REST;

endcase

end

endmodule
