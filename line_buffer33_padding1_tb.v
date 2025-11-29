`timescale 1ns / 1ps

module tb_line_buffer_simple();

    // 基础参数
    parameter IMG_W = 32;
    parameter IMG_H = 32;
    parameter CLK_PERIOD = 10;
    
    // 信号
    reg clk;
    reg rst_n;
    reg data_in_valid;
    reg [7:0] data_in;
    
    wire data_out_valid;
    wire [7:0] data_out_0, data_out_1, data_out_2;
    wire [7:0] data_out_3, data_out_4, data_out_5;
    wire [7:0] data_out_6, data_out_7, data_out_8;

    // 时钟
    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    // 实例化DUT
    line_buffer33_padding1 #(
        .IMG_W(IMG_W),
        .IMG_H(IMG_H)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .data_in_valid(data_in_valid),
        .data_in(data_in),
        .data_out_valid(data_out_valid),
        .data_out_0(data_out_0),
        .data_out_1(data_out_1),
        .data_out_2(data_out_2),
        .data_out_3(data_out_3),
        .data_out_4(data_out_4),
        .data_out_5(data_out_5),
        .data_out_6(data_out_6),
        .data_out_7(data_out_7),
        .data_out_8(data_out_8)
    );

    // 波形记录
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_line_buffer_simple);
    end

    // 简单激励
    integer i, j, frame;
    initial begin
        // 初始化
        rst_n = 0;
        data_in_valid = 0;
        data_in = 0;
        
        // 复位
        #100;
        rst_n = 1;
        #100;
        
        // 发送3帧32x32图像
        for (frame = 0; frame < 3; frame = frame + 1) begin
            for (i = 0; i < IMG_H; i = i + 1) begin
                // 发送一行
                data_in_valid = 1;
                for (j = 0; j < IMG_W; j = j + 1) begin
                    data_in = i + j + frame*10;  // 简单测试数据
                    #10;
                end
                
                // 行间空白16周期
                data_in_valid = 0;
                #160;
            end
            
            // 帧间空白（约8行）
            data_in_valid = 0;
            #(8 * (32 * 10 + 160));
        end
        
        // 结束
        #10000;
        $finish;
    end

endmodule