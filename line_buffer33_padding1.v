`timescale 1 ps/ 1 ps



module line_buffer33_padding1
#(
	parameter IMG_W = 640,
	parameter IMG_H = 480
)(
	input				clk,
	input		wire		rst_n,
	input				data_in_valid,
	input		[7:0]	data_in,
	output		reg		data_out_valid,
	output		reg	[7:0]	data_out_0,
	output		reg	[7:0]	data_out_1,
	output		reg	[7:0]	data_out_2,
	output		reg	[7:0]	data_out_3,
	output		reg	[7:0]	data_out_4,
	output		reg	[7:0]	data_out_5,
	output		reg	[7:0]	data_out_6,
	output		reg	[7:0]	data_out_7,
	output		reg	[7:0]	data_out_8
    );
	
wire	data_out_valid_1;
wire	busy;	
reg	busy_d,busy_ne;
always@(posedge clk or negedge rst_n)begin
	if(!rst_n)begin
		busy_d<=0;
		busy_ne<=0;
	end
	else	if(busy==0&&busy_d==1)begin
		busy_d<=busy;
		busy_ne<=1;
	end	
	else	begin busy_d<=busy;
					busy_ne<=0;
			end
end

wire	shift=(busy_ne)?1:0;
wire	[71:0]data_out;
rsgister_ctrl #(
	.IMG_W (IMG_W),
	 .IMG_H (IMG_H))	
u_rsgister_ctrl(
	.clk				(clk)	,
	.rst_n				(rst_n)	,
	.shift				(shift)	,
	.data_in_valid	(data_in_valid)	,
	.data_in			(data_in)	,
	.busy				(busy),
	.data_out			(data_out)	,
	.data_out_valid	(data_out_valid_1)
);


always@(posedge clk or negedge rst_n)begin
	if(!rst_n)begin
		data_out_0<=0;
		data_out_1<=0;
		data_out_2<=0;
		data_out_3<=0;
		data_out_4<=0;
		data_out_5<=0;
		data_out_6<=0;
		data_out_7<=0;
		data_out_8<=0;	
	end
	else begin
		data_out_0<=data_out[7:0]	;
		data_out_1<=data_out[15:8];
		data_out_2<=data_out[23:16];
		data_out_3<=data_out[31:24];
		data_out_4<=data_out[39:32];
		data_out_5<=data_out[47:40];
		data_out_6<=data_out[55:48];
		data_out_7<=data_out[63:56];
		data_out_8<=data_out[71:64];
	end
end

//data_out_valid
always@(posedge clk or negedge rst_n)begin
	if(!rst_n)begin
		data_out_valid<=0;
	end
	else if(data_out_valid_1)begin
		data_out_valid<=1;
	end
	else	data_out_valid<=0;
	end
endmodule
