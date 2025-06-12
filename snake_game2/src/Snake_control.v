`timescale 1ns / 1ps

module Snake_control(
    input       CLK,
    input       RESET,
    input [1:0] MSM_STATE,
    input [1:0] NAV_STATE,
    input [7:0] TARGET_ADDR_H,
    input [6:0] TARGET_ADDR_V,
    input [9:0] ADDRH,      
    input [8:0] ADDRY,
    input       GAME_IN,
    input       LOST,
    input       WIN,
    output reg [11:0] COLOUR_OUT,
    output reg TARGET_REACHED,
    output reg Timed_Mode,
    output reg SELF_COLLISION
);

    //定义蛇和屏幕参数
    parameter SnakeLength = 20;
    parameter SmallSnake = 2;
    parameter MaxX = 159;
    parameter MaxY = 119;
    
    // **修正：颜色定义（RGB格式：RRRRGGGGBBBB）**
    parameter RED = 12'b111100000000;      // 红色：R=15, G=0, B=0
    parameter BLUE = 12'b000000001111;     // 蓝色：R=0, G=0, B=15
    parameter YELLOW = 12'b111111110000;   // 黄色：R=15, G=15, B=0
    parameter GREEN = 12'b000011110000;    // 绿色：R=0, G=15, B=0
    parameter BLACK = 12'b000000000000;    // 黑色：R=0, G=0, B=0

    // 蛇坐标与遍历用的蛇长
    reg [7:0] SnakeState_X [0 : SnakeLength - 1];
    reg [6:0] SnakeState_Y [0 : SnakeLength - 1];
    reg [4:0] SnakeVar;
    reg [15:0] FrameCount;
    
    wire TRIG_1;
    wire TRIGC;
    wire [11:0] ColourCount;
    
    integer i;
    
    initial begin
        TARGET_REACHED <= 0;
        Timed_Mode <= 0;
        SnakeVar <= SmallSnake;
    end

    // 调用计数器输出蛇运动频率
    Generic_counter # (.COUNTER_WIDTH(23),
                       .COUNTER_MAX(1999999)
                       )
                       FreqCounter (
                       .CLK(CLK),
                       .ENABLE_IN(1'b1),
                       .RESET(1'b0),
                       .TRIG_OUT(TRIG_1)
                       );

    // 调用计数器输出屏幕图像更新频率
    Generic_counter # (.COUNTER_WIDTH(23),
                       .COUNTER_MAX(1499999)
                       )
                       ColourFreqCounter (
                       .CLK(CLK),
                       .ENABLE_IN(1'b1),
                       .RESET(1'b0),
                       .TRIG_OUT(TRIGC)
                       );                   

    // This counter goes through all of the possible colours in the range
    Generic_counter # (.COUNTER_WIDTH(12),
                       .COUNTER_MAX(4094)
                       )
                       ColCounter (
                       .CLK(TRIGC),
                       .ENABLE_IN(1'b1),
                       .RESET(1'b0),
                       .COUNT(ColourCount)
                       );

    // **修正：主要的屏幕行为描述**
    always@(posedge CLK) begin
        case (MSM_STATE)
            2'b00: begin
                // START状态 - 显示"PLAY"文字
                if((ADDRH >= 100 && ADDRH <= 110 && ADDRY >= 120 && ADDRY <= 360) ||
                   (ADDRH >= 110 && ADDRH <= 190 && ADDRY >= 120 && ADDRY <= 130) ||
                   (ADDRH >= 180 && ADDRH <= 190 && ADDRY >= 130 && ADDRY <= 200) ||
                   (ADDRH >= 110 && ADDRH <= 190 && ADDRY >= 200 && ADDRY <= 210) ||
                   (ADDRH >= 220 && ADDRH <= 230 && ADDRY >= 120 && ADDRY <= 360) ||
                   (ADDRH >= 230 && ADDRH <= 320 && ADDRY >= 350 && ADDRY <= 360) ||
                   (ADDRH >= 350 && ADDRH <= 360 && ADDRY >= 130 && ADDRY <= 360) ||
                   (ADDRH >= 360 && ADDRH <= 420 && ADDRY >= 120 && ADDRY <= 130) ||
                   (ADDRH >= 360 && ADDRH <= 420 && ADDRY >= 200 && ADDRY <= 210) ||
                   (ADDRH >= 420 && ADDRH <= 430 && ADDRY >= 130 && ADDRY <= 360) ||
                   (ADDRH >= 460 && ADDRH <= 470 && ADDRY >= 120 && ADDRY <= 200) ||
                   (ADDRH >= 470 && ADDRH <= 530 && ADDRY >= 200 && ADDRY <= 210) ||
                   (ADDRH >= 530 && ADDRH <= 540 && ADDRY >= 120 && ADDRY <= 350) ||
                   (ADDRH >= 470 && ADDRH <= 530 && ADDRY >= 350 && ADDRY <= 360))
                    COLOUR_OUT <= ColourCount;
                else
                    COLOUR_OUT <= BLACK;
                
                SnakeVar <= SmallSnake;
                Timed_Mode <= 0;
            end

            // **修正：游戏状态的颜色渲染逻辑**
            2'b01: begin   
                // 默认背景色
                COLOUR_OUT <= BLACK;  // **修改：使用黑色背景**
                
                // **首先检查是否是食物位置**
                if(ADDRH[9:2] == TARGET_ADDR_H && ADDRY[8:2] == TARGET_ADDR_V) begin
                    COLOUR_OUT <= RED;  // 食物红色
                end
                // **然后检查是否是蛇身**
                else begin
                    // 检查蛇头
                    if(ADDRH[9:2] == SnakeState_X[0] && ADDRY[8:2] == SnakeState_Y[0]) begin
                        COLOUR_OUT <= YELLOW;  // 蛇头黄色
                    end
                    else begin
                        // 检查蛇身（从索引1开始，避免重复检查蛇头）
                        for (i = 1; i < SnakeVar && i < SnakeLength; i = i + 1) begin
                            if (ADDRH[9:2] == SnakeState_X[i] && ADDRY[8:2] == SnakeState_Y[i]) begin
                                COLOUR_OUT <= GREEN;  // **修改：蛇身绿色，便于区分**
                            end
                        end
                    end
                end
                
                // 保持原有的吃食物逻辑
                if (SnakeState_X[0] == TARGET_ADDR_H && SnakeState_Y[0] == TARGET_ADDR_V) begin
                    TARGET_REACHED <= 1; 
                    if(SnakeVar < SnakeLength)
                        SnakeVar <= SnakeVar + 1; 
                end 
                else
                    TARGET_REACHED <= 0;
                
                // 保持原有的计时逻辑
                if (MSM_STATE == 2'd1) begin     
                    if (GAME_IN)
                        Timed_Mode <= 1;
                    else if (LOST && GAME_IN)
                        Timed_Mode <= 0;
                    else if (WIN && GAME_IN)
                        Timed_Mode <= 0;
                end
                else if (GAME_IN == 0)
                    Timed_Mode <= 0;
            end 

            // WIN状态
            2'b10: begin
                SnakeVar <= SmallSnake;
                Timed_Mode <= 0;                 
                if(ADDRY == 479) begin
                    FrameCount <= FrameCount + 1;  
                end
                
                if(ADDRY[8:0] > 240) begin
                    if(ADDRH > 320)
                        COLOUR_OUT <= FrameCount[15:8] + ADDRY[7:0] + ADDRH[7:0] -240 - 320;
                    else
                        COLOUR_OUT <= FrameCount[15:8] + ADDRY[7:0] - ADDRH[7:0] -240 + 320;
                end
                else begin
                    if(ADDRH > 320)
                        COLOUR_OUT <= FrameCount[15:8] - ADDRY[7:0] + ADDRH[7:0] + 240 - 320;
                    else
                        COLOUR_OUT <= FrameCount[15:8] - ADDRY[7:0] - ADDRH[7:0] + 240 + 320;
                end
            end

            // LOSE状态
            2'b11: begin
                COLOUR_OUT <= RED;
                SnakeVar <= SmallSnake;
                Timed_Mode <= 0;
            end
        endcase     
    end    

    // 蛇身生成
    genvar PixNo;
    generate 
        for (PixNo = 0; PixNo < SnakeLength - 1; PixNo = PixNo + 1)
        begin: PixShift
            always@(posedge CLK) begin
                if(RESET) begin
                    SnakeState_X[PixNo+1] <= 80;
                    SnakeState_Y[PixNo+1] <= 100;
                end
                else if (TRIG_1 == 1) begin
                    SnakeState_X[PixNo+1] <= SnakeState_X[PixNo];
                    SnakeState_Y[PixNo+1] <= SnakeState_Y[PixNo];
                end
            end
        end
    endgenerate

    // **修正：蛇头移动和边界检测**
    always@(posedge CLK) begin
        if(RESET) begin
            SnakeState_X[0] <= 80;
            SnakeState_Y[0] <= 100;
            SELF_COLLISION <= 0;
        end
        else if (TRIG_1 == 1) begin
            case (NAV_STATE)
                // UP
                2'b00: begin
                    if(SnakeState_Y[0] == 0)
                        SELF_COLLISION <= 1;  // **修改：撞墙死亡**
                    else
                        SnakeState_Y[0] <= SnakeState_Y[0] - 1;
                end
                
                // RIGHT 
                2'b10: begin
                    if(SnakeState_X[0] == MaxX)
                        SELF_COLLISION <= 1;  // **修改：撞墙死亡**
                    else
                        SnakeState_X[0] <= SnakeState_X[0] + 1;
                end 
                
                // LEFT 
                2'b01: begin
                    if(SnakeState_X[0] == 0)
                        SELF_COLLISION <= 1;  // **修改：撞墙死亡**
                    else
                        SnakeState_X[0] <= SnakeState_X[0] - 1;
                end
                
                // DOWN
                2'b11: begin
                    if(SnakeState_Y[0] == MaxY)
                        SELF_COLLISION <= 1;  // **修改：撞墙死亡**
                    else
                        SnakeState_Y[0] <= SnakeState_Y[0] + 1;
                end
            endcase
            
            // 蛇撞自己检测
            if (SnakeVar > 3) begin
                for (i = 1; i < SnakeVar && i < SnakeLength; i = i + 1) begin
                    if (SnakeState_X[0] == SnakeState_X[i] && SnakeState_Y[0] == SnakeState_Y[i]) begin
                        SELF_COLLISION <= 1;
                    end
                end
            end
        end
    end 

endmodule




