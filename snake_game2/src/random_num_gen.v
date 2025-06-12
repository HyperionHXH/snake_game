`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: University of Edinburgh
// Engineer: Vladislav Rumiantsev
// 
// Create Date: 14.11.2016 09:25:20
// Design Name: Snake Game 2016
// Module Name: random_num_gen
// Project Name: Snake_Game
// Target Devices: BASYS3 by Digilent
// Tool Versions: 2015.3
// Description: the aim of this module is to generate two random numbers each time the target is reached by the snake. 
//              Once it happens, the two generated numbers will act as the x and y coordinates for the new target.
// 
// Dependencies: none
// 
// Revision 0.01 - File Created
// 
//////////////////////////////////////////////////////////////////////////////////

//随机位置生成食物
module random_num_gen(
        input RESET,
        input CLK,
        input TARGET_REACHED,
        output reg [7:0] TARGET_ADDR_H,
        output reg [6:0] TARGET_ADDR_V
    );
    
    wire R_INPUT_1 = (LFSR_1[3] ~^ (LFSR_1[4] ~^ (LFSR_1[5] ~^ LFSR_1[7])));
    wire R_INPUT_2 = LFSR_2[6] ~^ LFSR_2[5];
    wire RandomUpdate;
    
    reg [7:0] LFSR_1;
    reg [6:0] LFSR_2;

    // **修正：初始化位置改为屏幕中心**
    initial begin
        LFSR_1 = 8'b01010101;      // 改为不同的初始值
        TARGET_ADDR_H = 80;        // 屏幕中心X坐标（160/2）
    end
    
    initial begin
        LFSR_2 = 7'b0101010;       // 改为不同的初始值
        TARGET_ADDR_V = 60;        // 屏幕中心Y坐标（120/2）
    end
    
    // LFSR随机数生成
    always@(posedge CLK) begin
        if(RESET)
            LFSR_1 <= 8'b01010101;  // 修改初始值
        else if(RandomUpdate) begin
            LFSR_1[7] <= LFSR_1[6];
            LFSR_1[6] <= LFSR_1[5];
            LFSR_1[5] <= LFSR_1[4];
            LFSR_1[4] <= LFSR_1[3];
            LFSR_1[3] <= LFSR_1[2];
            LFSR_1[2] <= LFSR_1[1];
            LFSR_1[1] <= LFSR_1[0];
            LFSR_1[0] <= R_INPUT_1;
        end
    end    
    
    always@(posedge CLK) begin
        if(RESET) 
            LFSR_2 <= 7'b0101010;   // 修改初始值
        else if(RandomUpdate) begin
            LFSR_2[6] <= LFSR_2[5];
            LFSR_2[5] <= LFSR_2[4];
            LFSR_2[4] <= LFSR_2[3];
            LFSR_2[3] <= LFSR_2[2];
            LFSR_2[2] <= LFSR_2[1];
            LFSR_2[1] <= LFSR_2[0];
            LFSR_2[0] <= R_INPUT_2;
        end
    end
 
    // **修正：限制苹果生成范围，避免边角**
    always@(posedge CLK) begin
        if (TARGET_REACHED) begin
            // **限制X坐标：20-140（避免左右边界20像素）**
            if (LFSR_1 >= 20 && LFSR_1 <= 140)
                TARGET_ADDR_H <= LFSR_1;
            else if (LFSR_1 < 20)
                TARGET_ADDR_H <= 20 + (LFSR_1 % 121);  // 映射到20-140范围
            else
                TARGET_ADDR_H <= 20 + ((LFSR_1 - 140) % 121);
            
            // **限制Y坐标：15-105（避免上下边界15像素）**
            if (LFSR_2 >= 15 && LFSR_2 <= 105)
                TARGET_ADDR_V <= LFSR_2;
            else if (LFSR_2 < 15)
                TARGET_ADDR_V <= 15 + (LFSR_2 % 91);   // 映射到15-105范围
            else
                TARGET_ADDR_V <= 15 + ((LFSR_2 - 105) % 91);
        end
        else if(RESET) begin
            TARGET_ADDR_H <= 80;    // 复位时设置为屏幕中心
            TARGET_ADDR_V <= 60;
        end
    end
     
    // 保持随机数更新计数器
    Generic_counter # (.COUNTER_WIDTH(20),
                       .COUNTER_MAX(524287)
                       )
                       RandomCounter (
                       .CLK(CLK),
                       .ENABLE_IN(1'b1),
                       .RESET(1'b0),
                       .TRIG_OUT(RandomUpdate)
                       );
    
endmodule
