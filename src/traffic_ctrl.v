`timescale 1s/1ps 
module traffic_ctrl(
 input clk, rst,
 input VS, PB,
 output reg [1:0] light_main, // {RED,YEL,GRN}
 output reg [1:0] light_side, // {RED,YEL,GRN}
 output reg walk, // pedestrian walk signal {RED ,GRN}
 output reg [31:0] timer_out,output reg[2:0] state_out);			   
							  
parameter [2:0] 
	M_Green=3'b000,
	M_Yellow=3'b001,
	All_Red1=3'b010,
	S_Green=3'b011,
	S_Yellow=3'b100,
	All_Red2=3'b101,
	W_Green=3'b110;	
parameter [1:0] RED=2'b00;
parameter [1:0] YEL=2'b01;
parameter [1:0] GRN=2'b10;
reg req,p_req;
reg [2:0]prstate,nxtstate; 
reg [31:0] timer;
reg T60,T5,T40;

parameter clk_frequency=50_000_000;	  //number of clk cycles in one second
always @(posedge clk, negedge rst) begin 
	if (~rst)begin
		timer<=0; 
		T5<=0;
		T60<=0;
		T40<=0;
	end 
else if(prstate!=nxtstate)begin 
		timer<=0; 
		T5<=0;
		T60<=0;
		T40<=0;
		end 
	else 
	begin 
		timer<=timer+1;
		T60<=(timer>=clk_frequency*60);
		T5<=(timer>=clk_frequency*5);
		T40<=(timer>=clk_frequency*40);
	end 
end  
always @(posedge clk,negedge rst)begin 
	
	if (~rst)begin
		req<=0;
		p_req<=0;
	end 
	else
	if ((PB||VS)&&prstate==M_Green)
		req<=1'b1; 
	if (PB==1'b1&&prstate==M_Green)
		p_req<=1'b1; 
	if (nxtstate==S_Green&&prstate==All_Red1)
		req=1'b0;
	if (nxtstate==W_Green&&prstate==All_Red1) begin
		req<=1'b0;
		p_req<=1'b0;
					end
	
	else if ((prstate == S_Green || prstate == W_Green) && PB) //check
		begin req<=1;
			p_req<=1;
		end 

	end 
always @(posedge clk, negedge rst)begin 
	if (~rst)
		prstate<=M_Green; 
	else prstate<=nxtstate;
	end 
	

always @(posedge clk)
	begin 
	case(prstate)
	M_Green:		if (T60==1'b1 && req!=1'b0) nxtstate=M_Yellow; else nxtstate=M_Green;
	M_Yellow:	if (T5==1'b1)nxtstate=All_Red1; else nxtstate=M_Yellow;
	All_Red1:	if (T5==1'b1 && p_req!=1'b1) nxtstate=S_Green; else if (T5==1'b1 && p_req==1'b1) nxtstate=W_Green; else nxtstate=All_Red1;
	S_Green:	    	if(T40==1'b1)nxtstate=S_Yellow; else nxtstate=S_Green; 
	S_Yellow:	if (T5==1'b1)nxtstate=All_Red2; else nxtstate=S_Yellow;
	All_Red2:	if (T5==1'b1) nxtstate=M_Green; else nxtstate= All_Red2;
	W_Green:		if (T40==1'b1)nxtstate=All_Red2; else nxtstate=W_Green;
	default: nxtstate=M_Green;
	 endcase 
	end
	always @(posedge clk)
		case (prstate)
		M_Green:	begin light_main=GRN;light_side=RED;walk=1'b0;end
		M_Yellow:	begin light_main=YEL;light_side=RED;walk=1'b0;end
		All_Red1:	begin light_main=RED;light_side=RED;walk=1'b0;end
		S_Green:	begin light_main=RED;light_side=GRN;walk=1'b0;end 
		S_Yellow:	begin light_main=RED;light_side=YEL;walk=1'b0;end
		All_Red2:	begin light_main=RED;light_side=RED;walk=1'b0;end
		W_Green:	begin light_main=RED;light_side=RED;walk=1'b1;end
		endcase
	assign timer_out=timer;
	assign state_out=prstate;
endmodule 

