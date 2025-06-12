`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: University of Edinburgh
// Engineer: Vladislav Rumiantsev
// 
// Create Date: 15.11.2016 16:36:06
// Design Name: Snake Game 2016
// Module Name: Navigation_state_machine
// Project Name: Snake_Game
// Target Devices: BASYS3 
// Tool Versions: 2015.3
// Description: This module is designed to choose the direction of the movement of the snake based on the button inputs
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

//方向状态机
module Navigation_state_machine(
    input CLK,
    input BTNR,
    input BTNL,
    input BTND,
    input BTNU,
    input RESET,
    output [1:0] NAV_STATE
);

parameter UP = 2'd0;
parameter LEFT = 2'd1;
parameter RIGHT = 2'd2;
parameter DOWN = 2'd3;

reg [1:0] Curr_state;
reg [1:0] Next_state;

// **新增：按钮边沿检测**
reg BTNR_prev, BTNL_prev, BTND_prev, BTNU_prev;
wire BTNR_edge, BTNL_edge, BTND_edge, BTNU_edge;

// 边沿检测：只在按钮从0变1时触发
assign BTNR_edge = BTNR & ~BTNR_prev;
assign BTNL_edge = BTNL & ~BTNL_prev;
assign BTND_edge = BTND & ~BTND_prev;
assign BTNU_edge = BTNU & ~BTNU_prev;

// 存储上一个时钟周期的按钮状态
always@(posedge CLK) begin
    if(RESET) begin
        BTNR_prev <= 0;
        BTNL_prev <= 0;
        BTND_prev <= 0;
        BTNU_prev <= 0;
    end else begin
        BTNR_prev <= BTNR;
        BTNL_prev <= BTNL;
        BTND_prev <= BTND;
        BTNU_prev <= BTNU;
    end
end

// Always make NAV_STATE equal to the current state        
assign NAV_STATE = Curr_state;

// default direction is set to upwards
always@(posedge CLK or posedge RESET) begin
    if (RESET) 
        Curr_state <= UP;  // 初始方向向上
    else 
        Curr_state <= Next_state;
end

// **修正：完整的方向转换逻辑，禁止反向移动**
always@(*) begin
    Next_state = Curr_state;  // 默认保持当前状态
    
    case (Curr_state)
        // 当前向上：可以转左或右，不能向下
        UP: begin
            if (BTNL_edge)
                Next_state = LEFT;
            else if (BTNR_edge)
                Next_state = RIGHT;
            // 禁止向下：不处理BTND_edge
        end
        
        // 当前向左：可以转上或下，不能向右
        LEFT: begin
            if (BTNU_edge)
                Next_state = UP;
            else if (BTND_edge)
                Next_state = DOWN;
            // 禁止向右：不处理BTNR_edge
        end
        
        // 当前向右：可以转上或下，不能向左
        RIGHT: begin
            if (BTNU_edge)
                Next_state = UP;
            else if (BTND_edge)
                Next_state = DOWN;
            // 禁止向左：不处理BTNL_edge
        end
        
        // 当前向下：可以转左或右，不能向上
        DOWN: begin
            if (BTNL_edge)
                Next_state = LEFT;
            else if (BTNR_edge)
                Next_state = RIGHT;
            // 禁止向上：不处理BTNU_edge
        end
    endcase
end

endmodule

`timescale 1ns / 1ps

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
    
    // **修正：删除initial块，统一使用always块初始化**
    
    // LFSR随机数生成
    always@(posedge CLK) begin
        if(RESET) begin
            LFSR_1 <= 8'b01010101;  // 复位时设置LFSR初始值
            TARGET_ADDR_H <= 80;    // 复位时食物在屏幕中心
        end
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
        else if (TARGET_REACHED) begin
            // **修正：简化随机数范围限制**
            // 直接限制X坐标到安全范围：20-140
            if (LFSR_1 >= 8'd20 && LFSR_1 <= 8'd140)
                TARGET_ADDR_H <= LFSR_1;
            else 
                TARGET_ADDR_H <= 8'd20 + (LFSR_1[6:0] % 7'd121);  // 使用低7位，范围0-120，映射到20-140
        end
    end    
    
    always@(posedge CLK) begin
        if(RESET) begin
            LFSR_2 <= 7'b0101010;   // 复位时设置LFSR初始值  
            TARGET_ADDR_V <= 60;    // 复位时食物在屏幕中心
        end
        else if(RandomUpdate) begin
            LFSR_2[6] <= LFSR_2[5];
            LFSR_2[5] <= LFSR_2[4];
            LFSR_2[4] <= LFSR_2[3];
            LFSR_2[3] <= LFSR_2[2];
            LFSR_2[2] <= LFSR_2[1];
            LFSR_2[1] <= LFSR_2[0];
            LFSR_2[0] <= R_INPUT_2;
        end
        else if (TARGET_REACHED) begin
            // **修正：简化随机数范围限制**
            // 直接限制Y坐标到安全范围：15-105
            if (LFSR_2 >= 7'd15 && LFSR_2 <= 7'd105)
                TARGET_ADDR_V <= LFSR_2;
            else 
                TARGET_ADDR_V <= 7'd15 + (LFSR_2[5:0] % 6'd91);   // 使用低6位，范围0-90，映射到15-105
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
