module tb_traffic_ctrl; 
	reg clk, rst, VS, PB;
	wire [1:0] light_main,light_side;
	wire walk; 
	wire [31:0] timer;
	wire [2:0] state;	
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
	traffic_ctrl #(.clk_frequency(50))tb(clk, rst,VS, PB,light_main,light_side, walk,timer,state); 

	always #10ms clk=~clk;
	initial 
		begin 
		clk=1; rst=1; VS=0; PB=0;    
		#1ms rst=1'b0;	 
		#1ms rst=1'b1;
		// case 1: VS=0,PB=0 should stay in M_Green
    	$display("case 1: no requests should stay in M_Green");
    	#300ms;
		self_check(clk, rst, VS, PB,light_main,light_side,walk,timer,state,GRN,RED,M_Green,0);  
		// case 2: Vehical sensor 1 but t60=0  	
		$display("case 2:Vehical sensor=1 but t60=0 should stay in M_Green");
		#3000ms;
		VS=1;
		self_check(clk, rst, VS, PB,light_main,light_side,walk,timer,state,GRN,RED,M_Green,0); 
		// case 3: t60=1
		$display("case 3:Vehical sensor=1 and t60=1 should move to M_Yellow");
		#58000ms;  
		VS=0;
		self_check(clk, rst, VS, PB,light_main,light_side,walk,timer,state,YEL,RED,M_Yellow,0); 
		// case 4: t5=0	should remain in M_Yellow  
		$display("case 4: t5=0 should remain in M_Yellow ");
		#2000ms self_check(clk, rst, VS, PB,light_main,light_side,walk,timer,state,YEL,RED,M_Yellow,0);
		// case 5: t5=1 should move to All_Red1 
		$display("case 5: t5=1 should move to All_Red1");
		#2000ms self_check(clk, rst, VS, PB,light_main,light_side,walk,timer,state,RED,RED,All_Red1,0);	
		// case 6: t5=0 should stay in All_Red1 
		$display("case 6: t5=0 should stay in All_Red1");
		#2000ms self_check(clk, rst, VS, PB,light_main,light_side,walk,timer,state,RED,RED,All_Red1,0);	
		// case 7: t5=1 should move to S_Green	 
		$display("case 7: t5=1 should move to S_Green");			
		#3000ms self_check(clk, rst, VS, PB,light_main,light_side,walk,timer,state,RED,GRN,S_Green,0);
		// case 8: t40=0 should stay in S_Green
		$display("case 8: t40=0 should stay in S_Green");	
		#3000ms self_check(clk, rst, VS, PB,light_main,light_side,walk,timer,state,RED,GRN,S_Green,0);
		// case 9: t40=0 and PB=1 should stay in S_Green
		$display("case 9: t40=0 and PB=1 should stay in S_Green");	
		#3000ms 
		PB=1;
		self_check(clk, rst, VS, PB,light_main,light_side,walk,timer,state,RED,GRN,S_Green,0); 	
		// case 10: t40=1 should move to S_Yellow  
		$display(" case 10: t40=1 should move to S_Yellow");		
		#30000ms PB=0;
		#4000ms self_check(clk, rst, VS, PB,light_main,light_side,walk,timer,state,RED,YEL,S_Yellow,0); 
		// case 11: t5=0 should stay in S_Yellow 
		$display("case 11: t5=0 should stay in S_Yellow");	
		#3000ms self_check(clk, rst, VS, PB,light_main,light_side,walk,timer,state,RED,YEL,S_Yellow,0);  
		// case 12: t5=1 should move all_Red2 
		$display("case 12: t5=1 should move all_Red2");		
		#3000ms self_check(clk, rst, VS, PB,light_main,light_side,walk,timer,state,RED,RED,All_Red2,0);
		// case 13: move to M_Green	 
		$display("case 13: move to M_Green");		
		#5000ms self_check(clk, rst, VS, PB,light_main,light_side,walk,timer,state,GRN,RED,M_Green,0);
		// case 14: move to M_Yellow  
		$display("case 14: move to M_Yellow");	
		#60000ms self_check(clk, rst, VS, PB,light_main,light_side,walk,timer,state,YEL,RED,M_Yellow,0);
		// case 15: move to All_Red1 
		$display("case 15: move to All_Red1");		
		#5000ms self_check(clk, rst, VS, PB,light_main,light_side,walk,timer,state,RED,RED,All_Red1,0);	
		// case 16: move to W_Green		
		$display("case 16: move to W_Green");		
		#5000ms self_check(clk, rst, VS, PB,light_main,light_side,walk,timer,state,RED,RED,W_Green,1);	
		// case 17: move to All_Red2  
		$display("case 17: move to All_Red2");		
		#40000ms self_check(clk, rst, VS, PB,light_main,light_side,walk,timer,state,RED,RED,All_Red2,0);	
		// case 18: move to M_Green	 
		$display("case 18: move to M_Green");		
		#5000ms self_check(clk, rst, VS, PB,light_main,light_side,walk,timer,state,GRN,RED,M_Green,0);
		// case 19: stay in M_Green without any requests	  
		$display("case 19: stay in M_Green without any requests");		
		#65000ms self_check(clk, rst, VS, PB,light_main,light_side,walk,timer,state,GRN,RED,M_Green,0);
		// case 20: both VS=1 and PB=1 requested should move to M-Yellow  
		$display("case 20: both VS=1 and PB=1 should prioritize pedestrian");
		PB=1;VS=1;
		#1000ms PB=0;VS=0;
		#15000ms self_check(clk, rst, VS, PB,light_main,light_side,walk,timer,state,RED,RED,W_Green,1);
		$finish;
end		
		
	task self_check(
	input clk, rst, VS, PB,
	input [1:0] light_main,light_side,
	input walk,
	input [31:0] timer,input [2:0]state,input [1:0] light_main_exp,light_side_exp,input [2:0] state_exp,
	input walk_exp);			  
	begin
		if (light_main!=light_main_exp||light_side!=light_side_exp||walk!=walk_exp||state!=state_exp)	begin 
		$display("Failed: inputs: Time=%0d | VS=%b PB=%b, rst=%b, | Expected state: %b | Actual state: %b | Expected main light: %b | Actual main light: %b| Expected side light: %b | Actual side light: %b| Expected walk: %b | Actual walk: %b",
		$time,VS, PB,rst,state_exp,state, light_main,light_main_exp,light_side,light_side_exp,walk,walk_exp);
        $finish;
		end 
		  else begin 	$display("Passed: inputs: Time=%0d | VS=%b PB=%b, rst=%b, | Expected state: %b | Actual state: %b | Expected main light: %b | Actual main light: %b| Expected side light: %b | Actual side light: %b| Expected walk: %b | Actual walk: %b",$time,VS, PB,rst,state_exp,state, light_main,light_main_exp,light_side,light_side_exp,walk,walk_exp);
		   end 
	end 
	endtask 
	
	
	
	endmodule  
