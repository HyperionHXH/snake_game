# FPGA Snake Game (HDMI Display Output)

## 📖 Project Overview (项目简介)
This project implements a classic **Snake Game** on the **PangoMicro PGL22G** (or your board model) FPGA development board. Unlike traditional VGA implementations, this design features a **High-Definition Multimedia Interface (HDMI)** for digital video output, utilizing **TMDS encoding** and high-speed serialization logic.

**Keywords:** Verilog, FSM, HDMI, TMDS, High-Speed Interface, Pango Design Suite

---

## 🏗 System Architecture (系统架构)
The system is designed with a modular architecture, separating the game logic core from the high-speed video transmission layer.

![System Block Diagram](./doc/architecture_diagram.png)
*(Note: Please refer to the 'doc' folder for the detailed block diagram.)*

### Key Modules:
* **Game Control FSM:** Manages game states (Idle, Play, Game Over) and collision logic.
* **Snake Body Logic:** Uses shift registers to update snake coordinates dynamically.
* **Video Timing Generator:** Generates standard 1280x720p (or 640x480) display timing parameters.
* **HDMI Transmitter (TMDS):**
    * Encodes 8-bit RGB color data into **10-bit TMDS symbols**.
    * Serializes parallel data into high-speed differential signals for HDMI output.
* **Apple Generator:** Pseudo-random number generator (LFSR) for apple positioning.

---

## 📂 Repository Structure (文件目录说明)
**⚠️ Note to Reviewers:** This repository contains the full PDS engineering directory. Please focus on the following key directories for source code:

```text
snake_game2/
├── src/ (or source/)      # 🔴 [CORE] RTL Verilog Source Code
│   ├── top_snake.v        # Top Level Module
│   ├── hdmi_tx.v          # HDMI/DVI Transmitter & TMDS Logic
│   ├── video_timing.v     # Display Timing Generator
│   ├── game_ctrl.v        # FSM & Game Logic
│   └── ...
├── snake_game2.fdc        # 🔵 Pin Constraints File (HDMI Differential Pairs)
├── snake_game2.pds        # 🟡 Pango Design Suite Project File
│
├── place_route/           # (Auto-generated) Implementation Reports
└── [Others]               # Intermediate build files
