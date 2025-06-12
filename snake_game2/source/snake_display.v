`include "video_define.v"
module snake_display(
    input                 clk,           // 25MHz像素时钟
    input                 rst,           // 复位信号
    input [11:0]          snake_colour,  // 来自HDMI_module的颜色数据
    input                 hs,            // 来自HDMI_module的同步信号
    input                 vs,            // 来自HDMI_module的同步信号
    input                 de,            // 来自HDMI_module的数据使能
    output[7:0]           rgb_r,         // 输出到DVI编码器
    output[7:0]           rgb_g,         // 输出到DVI编码器
    output[7:0]           rgb_b,         // 输出到DVI编码器
    output[9:0]           pixel_x,       // 不使用
    output[8:0]           pixel_y        // 不使用
);

// 直接进行颜色格式转换：12位RGB → 24位RGB
assign rgb_r = {snake_colour[11:8], snake_colour[11:8]};  // 红色4位扩展到8位
assign rgb_g = {snake_colour[7:4], snake_colour[7:4]};    // 绿色4位扩展到8位  
assign rgb_b = {snake_colour[3:0], snake_colour[3:0]};    // 蓝色4位扩展到8位

// 不使用的输出
assign pixel_x = 10'b0;
assign pixel_y = 9'b0;

endmodule