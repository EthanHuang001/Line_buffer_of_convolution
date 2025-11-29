`timescale 1 ps/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 11-29-2025 00:23:15
// Design Name:
// Module Name: rsgister_ctrl
// Project Name:
// Target Devices:
// Tool Versions:
// Description:
//
// Dependencies:
//
// Revision:
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////


module rsgister_ctrl
#(
	parameter IMG_W = 640,
	parameter IMG_H = 480
)(
input				clk,
input				rst_n,
input				shift,
input				data_in_valid,
input		[7:0]	data_in,
output		reg		busy,
output	reg[71:0]		data_out,
output		reg		data_out_valid

    );

reg		[7:0]register_A[0:IMG_W+1];
reg		[7:0]register_B[0:IMG_W+1];
reg		[7:0]register_C[0:IMG_W+1];
reg		[10:0]		h_cnt;
reg		[10:0]		v_cnt;
reg		[10:0]		h_flag;
reg		[10:0]		v_flag;
wire	line_start 	=(h_cnt==1&&data_in_valid)?1:0;
wire	v_start		=(v_cnt==1&&data_in_valid)?1:0;
wire	line_end		=(h_flag==IMG_W-1)?1:0;
wire	v_end			=(v_flag==IMG_H-1)?1:0;


//h_cnt v_cnt
always@(posedge clk or negedge rst_n)begin
	if(!rst_n)begin
		h_cnt<=0;
		v_cnt<=0;
	end
	else if(data_in_valid)begin
		if(h_cnt==IMG_W-1)begin
			if(v_cnt==IMG_H-1)begin
			h_cnt<=0;
			v_cnt<=0;
			end
			else	begin	
			v_cnt<=v_cnt+1;
			h_cnt<=0;
		end
	end
	else	h_cnt<=h_cnt+1;
end
end	

// busy
always@(posedge clk or negedge rst_n)begin
	if(!rst_n)begin
		
		busy<=0;
	end
	else 	if(h_flag==0&&v_flag==0&&line_start==1&&v_start==1)begin
			busy<=1;
	end	
	else 	if(h_flag==0&&v_flag>0&&line_start==1)begin
			busy<=1;
			end
	else	if(h_flag>0&&h_flag<IMG_W-1)begin
			busy<=1;
			end
	else	if(h_flag==IMG_W-1) busy<=0;
end
//h_flag,v_flag
always@(posedge clk or negedge rst_n)begin
	if(!rst_n)begin
	h_flag<=11'b0;
	v_flag<=11'b0;
	end
	else if(busy==1)begin
		if(h_flag==IMG_W-1)begin
			h_flag<=0;
			if(v_flag==IMG_H-1) v_flag<=0;
		else	v_flag<=v_flag+1;
	end
		else	h_flag<=h_flag+1;
		end

			
end

//register
integer i,j;	
wire		shift_1=(h_cnt==0&&v_cnt==1)?1:0;
reg		shift_2;
wire		shift_1_ne=(shift_1==1&&shift_2==0)?1:0;
always@(posedge clk or negedge rst_n)begin
	if(!rst_n)begin
		for(i=0;i	<	IMG_W+2;i=i+1)begin
			register_A[i]<=0;
			register_B[i]<=0;
			register_C[i]<=0;
		end
		shift_2<=0;
	end
	else	begin
			shift_2<=shift_1;
			if(shift||shift_1_ne)begin
			for(j=0;j	<	IMG_W+2;j=j+1)begin
				register_A[j]<=register_B[j];
				register_B[j]<=register_C[j];
			end
	end
	else 	if(data_in_valid)begin
			register_C[h_cnt+1]<=data_in;
	end
	
end
end
//data_out
always@(posedge clk or negedge rst_n)begin
	if(!rst_n)begin
		data_out<=0;
	end
	else	if(busy==1)begin
		data_out[7:0]	<=register_A[h_flag];
		data_out[15:8]	<=register_A[h_flag+1];
		data_out[23:16]	<=register_A[h_flag+2];
		data_out[41:24]	<=register_B[h_flag];
		data_out[39:32]	<=register_B[h_flag+1];
		data_out[47:40]	<=register_B[h_flag+2];
		data_out[55:48]	<=register_C[h_flag];
		data_out[63:56]	<=register_C[h_flag+1];
		data_out[71:64]	<=register_C[h_flag+2];
	end
	
end
//data_out_valid
always@(posedge clk or negedge rst_n)begin
	if(!rst_n)begin
		data_out_valid<=0;
	end
	else if(busy)begin
		data_out_valid<=1;
	end
	else	data_out_valid<=0;
end

endmodule
