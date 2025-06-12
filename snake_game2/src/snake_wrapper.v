`timescale 1ns / 1ps

module snake_wrapper(
    input                       sys_clk,    // 50MHz系统时钟
    input                       rst_n,      // 复位
    
    // 游戏控制按钮
    input                       BTNU,
    input                       BTND,
    input                       BTNL,
    input                       BTNR,
    input                       GAME_IN,
    
    // HDMI输出        
    output                      tmds_clk_p,
    output                      tmds_clk_n,
    output[2:0]                 tmds_data_p,       
    output[2:0]                 tmds_data_n
);

// HDMI相关信号
wire                            video_clk;      // 25MHz像素时钟
wire                            video_clk5x;    // 125MHz串行时钟
wire[7:0]                       video_r;
wire[7:0]                       video_g;
wire[7:0]                       video_b;
wire                            hs;
wire                            vs;
wire                            de;

// 贪吃蛇游戏相关信号
wire [1:0]                      MSM_STATE;
wire                            SCORE_WIN;
wire [1:0]                      NAV_STATE;
wire [7:0]                      TARGET_ADDR_H;
wire [6:0]                      TARGET_ADDR_V;
wire                            TARGET_REACHED;
wire                            Timed_Mode;
wire                            LOST;
wire                            WIN;
wire                            SELF_COLLISION;

// HDMI_module和Snake_control之间的信号
wire [11:0]                     COLOUR_OUTS;    // Snake_control的颜色输出
wire [11:0]                     COLOUR_OUT;     // HDMI_module的颜色输出
wire [9:0]                      ADDRH;          // HDMI_module生成的地址
wire [8:0]                      ADDRV;          // HDMI_module生成的地址

wire                            sys_clk_g;
wire                            video_clk_w;       
wire                            video_clk5x_w;

// 时钟缓冲
GTP_CLKBUFG sys_clkbufg (
    .CLKOUT(sys_clk_g),
    .CLKIN(sys_clk)
);

GTP_CLKBUFG video_clk5xbufg (
    .CLKOUT(video_clk5x),
    .CLKIN(video_clk5x_w)
);

GTP_CLKBUFG video_clkbufg (
    .CLKOUT(video_clk),
    .CLKIN(video_clk_w)
);

// 添加HDMI_module - 负责时序生成和地址生成
HDMI_module HDMI (
    .COLOUR_IN(COLOUR_OUTS),
    .CLK(sys_clk_g),            // 50MHz系统时钟
    .HS(hs),
    .VS(vs),
    .DE(de),
    .HDMI_CLK(),                // 不使用这个输出
    .ADDRH(ADDRH),
    .ADDRY(ADDRV),
    .COLOUR_OUT(COLOUR_OUT)
);

// 修改snake_display - 简化为颜色转换器
snake_display snake_display_inst (
    .clk(video_clk),
    .rst(~rst_n),
    .snake_colour(COLOUR_OUT),   // 使用HDMI_module的颜色输出
    .hs(hs),                     // 直通HDMI_module的同步信号
    .vs(vs),
    .de(de),
    .rgb_r(video_r),
    .rgb_g(video_g),
    .rgb_b(video_b),
    .pixel_x(),                  // 不使用，地址由HDMI_module提供
    .pixel_y()                   // 不使用，地址由HDMI_module提供
);

// PLL生成25MHz和125MHz时钟
video_pll video_pll_m0 (
    .pll_rst(~rst_n),
    .clkin1(sys_clk_g),
    .pll_lock(),
    .clkout0(video_clk5x_w),    // 125MHz
    .clkout1(video_clk_w)       // 25MHz
);

// Master状态机
Master_state_machine Master (
    .BTNU(BTNU),
    .BTND(BTND),
    .BTNR(BTNR),
    .BTNL(BTNL),
    .CLK(sys_clk_g),
    .RESET(~rst_n),
    .SCORE_WIN(SCORE_WIN),
    .LOST(LOST),
    .WIN(WIN),
    .SELF_COLLISION(SELF_COLLISION),
    .MSM_STATE(MSM_STATE)
);

// 导航状态机                        
Navigation_state_machine Navigation (
    .BTNU(BTNU),
    .BTND(BTND),
    .BTNR(BTNR),
    .BTNL(BTNL),
    .CLK(sys_clk_g),
    .RESET(~rst_n),
    .NAV_STATE(NAV_STATE)
);

// 随机数生成器
random_num_gen Target (
    .RESET(~rst_n),
    .CLK(sys_clk_g),
    .TARGET_REACHED(TARGET_REACHED),
    .TARGET_ADDR_H(TARGET_ADDR_H),
    .TARGET_ADDR_V(TARGET_ADDR_V)
);

// 计分器                        
Score_counter Score (
    .RESET(~rst_n),
    .CLK(sys_clk_g),
    .TARGET_REACHED(TARGET_REACHED),
    .SCORE_WIN(SCORE_WIN),
    .MSM_STATE(MSM_STATE),
    .Timed_Mode(Timed_Mode),
    .LOST(LOST),
    .WIN(WIN)
);

// 贪吃蛇控制器 - 使用HDMI_module提供的地址                        
Snake_control Control (
    .MSM_STATE(MSM_STATE),
    .NAV_STATE(NAV_STATE),
    .TARGET_ADDR_H(TARGET_ADDR_H),
    .TARGET_ADDR_V(TARGET_ADDR_V),
    .ADDRH(ADDRH),               // 使用HDMI_module的地址
    .ADDRY(ADDRV),               // 使用HDMI_module的地址
    .COLOUR_OUT(COLOUR_OUTS),    // 输出到HDMI_module
    .TARGET_REACHED(TARGET_REACHED),
    .CLK(sys_clk_g),
    .GAME_IN(GAME_IN),
    .Timed_Mode(Timed_Mode),
    .LOST(LOST),
    .WIN(WIN),
    .RESET(~rst_n),
    .SELF_COLLISION(SELF_COLLISION)
);

// DVI编码器
dvi_encoder dvi_encoder_m0 (
    .pixelclk(video_clk),
    .pixelclk5x(video_clk5x),
    .rstin(~rst_n),
    .blue_din(video_b),
    .green_din(video_g),
    .red_din(video_r),
    .hsync(hs),
    .vsync(vs),
    .de(de),
    .tmds_clk_p(tmds_clk_p),
    .tmds_clk_n(tmds_clk_n),
    .tmds_data_p(tmds_data_p),
    .tmds_data_n(tmds_data_n)
);

endmodule




