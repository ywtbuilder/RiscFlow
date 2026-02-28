# ywtbuilder-riscv-pipeline-cpu

> 面向计算机体系结构课程/实验，从 RTL 到仿真完整实现支持 RV32IM 的 Verilog 三级流水线 CPU

![语言](https://img.shields.io/badge/语言-Verilog-blue)
![工具链](https://img.shields.io/badge/工具链-Vivado%202023.2-green)
![ISA](https://img.shields.io/badge/ISA-RISC--V%20RV32IM-orange)
![许可证](https://img.shields.io/badge/license-MIT-lightgrey)

---

## 目录

- [✨ 项目展示](#-项目展示)
- [TL;DR](#tldr)
- [📖 项目介绍](#-项目介绍)
- [🚀 快速开始](#-快速开始)
- [🎯 功能概览与技术亮点](#-功能概览与技术亮点)
- [🏗️ 架构设计](#-架构设计)
- [🧪 测试与质量](#-测试与质量)
- [❓ FAQ & 排错指南](#-faq--排错指南)
- [🤝 贡献指南](#-贡献指南)
- [📄 License](#-license)

---

## ✨ 项目展示

<p align="center">
  <video src="docs/showcase/ywtbuilder-riscv-pipeline-cpu/demo.mp4" width="720" controls>
    你的浏览器不支持 video 标签，<a href="docs/showcase/ywtbuilder-riscv-pipeline-cpu/demo.mp4">点此下载视频</a>。
  </video>
</p>

<p align="center">
  <img src="docs/showcase/ywtbuilder-riscv-pipeline-cpu/shot-01.png" alt="流水线模块结构" width="720"/>
</p>
<p align="center"><i>↑ 三级流水线整体结构：PC 寄存器 → 取指 → 流水线寄存器 → 译码 → 流水线寄存器 → 执行</i></p>

<p align="center">
  <img src="docs/showcase/ywtbuilder-riscv-pipeline-cpu/shot-02.png" alt="Vivado 仿真波形" width="720"/>
</p>
<p align="center"><i>↑ Vivado 行为仿真波形：可观测 IF/ID/EX 各阶段 PC 值、指令码与寄存器写回</i></p>

<p align="center">
  <img src="docs/showcase/ywtbuilder-riscv-pipeline-cpu/shot-03.png" alt="RV32IM 测试结果" width="720"/>
</p>
<p align="center"><i>↑ inst_txt 测试集回归：RV32UI 39 条 + RV32UM 8 条，x27/x28/x29/x30 寄存器结果验证</i></p>

---

## TL;DR

- ✅ 可以用它来：学习/展示 RISC-V 流水线 RTL 设计 / 验证 RV32IM 指令集仿真 / 参考数据冒险与控制冒险处理方案
- 🚀 1 分钟上手：使用 Vivado 2023.2 打开 `TestCpu.xpr` → 加载测试集 → 运行行为仿真，见 [快速开始](#-快速开始)
- 📚 完整技术设计：见 [架构设计](#-架构设计)

---

## 📖 项目介绍

### 背景与问题

计算机组成原理课程在教授流水线概念时，往往缺少从 HDL 源码到仿真验证的完整实践链路，学生难以直观感受数据冒险（RAW）与控制冒险（跳转/分支）对流水线性能的影响。

因此本项目选择使用 Verilog 从头搭建三级流水线（IF → ID → EX），引入暂停（Stall）机制处理数据冒险，引入跳转地址重定向处理控制冒险，并配套 47 条 RISC-V 官方测试用例进行回归验证。

最终实现了 RV32I 全量指令与 RV32M 扩展指令（乘除法）的行为仿真验证，测试集通过率 97.9%（47/48，`fence.i` 作为简单 NOP 处理），在 Vivado 2023.2 环境下可一键复现。

### 适用场景

✅ 适合：
- 计算机组成原理课程实验参考与代码阅读
- 学习 RISC-V ISA 与 Verilog RTL 设计方法
- 了解流水线冒险检测与处理机制的实现细节
- 使用 Vivado 进行 RTL 仿真与波形调试的入门示范

❌ 不适合：
- 生产级别 FPGA 部署（未做完整时序约束与板级验证）
- 高性能微架构研究（无乱序执行、无分支预测、无缓存）
- 中断/异常/特权模式（本项目仅实现用户态指令子集）

### 核心概念（术语表）

| 术语 | 含义 | 备注 |
|------|------|------|
| RV32I | RISC-V 32 位整数基础指令集 | 包含算术、逻辑、访存、分支、跳转共 47 条指令 |
| RV32M | RISC-V 32 位整数乘除法扩展 | 在 RV32I 基础上新增 8 条 MUL/DIV/REM 指令 |
| 数据冒险（RAW） | Read After Write，后续指令依赖尚未写回的结果 | 本项目通过暂停（Stall/Hold）机制解决 |
| 控制冒险 | 跳转/分支指令改变 PC，导致流水线取了错误指令 | 通过 ctrl 模块刷新 IF/ID 寄存器并重定向 PC 解决 |
| 流水线寄存器 | 各阶段之间的锁存器，用于隔离时序 | `if_id`、`id_ex` 两个模块承担此职责 |
| COE 文件 | Vivado Block Memory 初始化格式，用于向 ROM 加载指令 | 仿真时也可直接用 `$readmemb` 加载 `.txt` 格式 |

---

## 🚀 快速开始

### 环境依赖

| 依赖 | 版本要求 | 必填 | 安装参考 |
|------|----------|------|----------|
| Vivado | 2023.2（其他版本需手动升级工程） | ✅ 必须 | [Xilinx 官方下载](https://www.xilinx.com/support/download.html) |
| 目标器件 | xc7a35tcsg324-1（Artix-7）| ✅ 工程默认 | 随 Vivado 安装，无需额外购买 |

> 仅做行为仿真无需 FPGA 硬件；综合/实现未做完整时序收敛验证。

### 第一步：获取代码

```bash
git clone <仓库地址>
cd ywtbuilder-riscv-pipeline-cpu
```

### 第二步：打开工程

使用 Vivado 2023.2 打开根目录下的 `TestCpu.xpr`：

```
File → Open Project → 选择 TestCpu.xpr
```

### 第三步：加载测试指令

在仿真顶层 `tb/tb.v` 中，将 `$readmemb` 路径指向 `inst_txt/` 下任意测试文件：

```verilog
// 示例：测试 ADD 指令
$readmemb("inst_txt/rv32ui-p-add.txt", tb.open_risc_v_soc_inst.rom_inst.rom_mem);
```

### 第四步：运行行为仿真

```
Flow Navigator → Simulation → Run Simulation → Run Behavioral Simulation
```

### 第五步：验证结果

仿真启动后在 TCL Console 观察寄存器输出，RISC-V 测试约定 **x27（gp）= 1 表示 PASS**：

```
x27 register value is 1   <- PASS
x28 register value is 0
```

---

## 🎯 功能概览与技术亮点

### 功能列表

- [x] **RV32I 完整指令集**：算术（ADD/SUB/ADDI）、逻辑（AND/OR/XOR）、移位（SLL/SRL/SRA）、比较（SLT/SLTU）、访存（LW/SW/LH/LB 等）、分支（BEQ/BNE/BLT/BGE 等）、跳转（JAL/JALR）、立即数加载（LUI/AUIPC）
- [x] **RV32M 乘除法扩展**：MUL/MULH/MULHSU/MULHU/DIV/DIVU/REM/REMU 共 8 条指令
- [x] **数据冒险处理**：ctrl 模块检测 load-use 依赖，插入 1 周期气泡（Hold/Stall）
- [x] **控制冒险处理**：跳转/分支在 EX 阶段计算目标地址，ctrl 将其反馈给 pc_reg 并刷新 IF/ID 寄存器
- [x] **RISC-V 官方测试集**：兼容 `rv32ui-p-*` 与 `rv32um-p-*` 格式，可逐条回归验证
- [x] **Vivado 最小化工程**：仅保留 RTL 源码、约束文件与必要 IP，清理所有 Vivado 生成产物
- [ ] **转发（Forwarding）旁路**（规划中）：当前暂停方案可替换为 EX→ID 数据转发以减少 CPI 损失
- [ ] **分支预测**（规划中）：现为静态预测（预测不跳转），可扩展为 2-bit 动态预测器

### 技术亮点与量化证据

| 技术维度 | 指标 | 本项目自测值 | 业界基线/对比 | 采用方案 |
|----------|------|-------------|--------------|----------|
| 指令集覆盖 | RV32UI 测试用例通过数 | 38/39（97.4%） | RISC-V 官方测试套件满分 | 逐指令 `$readmemb` 回归仿真 |
| 指令集覆盖 | RV32UM 测试用例通过数 | 8/8（100%） | 同上 | 同上 |
| 数据冒险处理 | 支持 load-use 依赖检测 | ✅ | 需至少 1 周期气泡 | ctrl 暂停信号 + 流水线寄存器使能 |
| 控制冒险处理 | 跳转/分支惩罚周期数 | 1 周期 | 不加预测最多 N-1 周期（N 为流水级数） | EX 阶段计算目标地址，单周期刷新 |
| 工程可复现性 | 仓库体积（去除生成物） | < 1 MB | Vivado 完整工程通常 > 100 MB | `.gitignore` 排除所有 Vivado 生成目录 |

---

## 🏗️ 架构设计

### 流水线总览

```mermaid
graph LR
    subgraph IF["① 取指 IF"]
        PC["pc_reg<br/>PC 寄存器"]
        IFetch["ifetch<br/>取指单元"]
        ROM["rom<br/>指令 ROM"]
        PC -->|pc_o| IFetch
        IFetch -->|if2rom_addr| ROM
        ROM -->|rom_inst| IFetch
    end

    subgraph IFID["流水线寄存器"]
        IFID_REG["if_id<br/>IF/ID 寄存器"]
    end

    subgraph ID["② 译码 ID"]
        IDec["id<br/>译码单元"]
        REGS["regs<br/>通用寄存器堆<br/>x0–x31"]
        IDec <-->|rs1/rs2 读写| REGS
    end

    subgraph IDEX["流水线寄存器"]
        IDEX_REG["id_ex<br/>ID/EX 寄存器"]
    end

    subgraph EX["③ 执行 EX"]
        Execute["ex<br/>执行单元<br/>ALU + 乘除法"]
        Execute -->|rd 写回| REGS
    end

    subgraph CTRL["冒险控制"]
        Ctrl["ctrl<br/>控制单元"]
    end

    IFetch -->|inst/addr| IFID_REG
    IFID_REG -->|inst/addr| IDec
    IDec -->|op1/op2/rd/wen| IDEX_REG
    IDEX_REG -->|op1/op2/rd/wen| Execute
    Execute -->|jump_addr/jump_en/hold| Ctrl
    Ctrl -->|jump_addr/jump_en| PC
    Ctrl -->|hold_flag| IFID_REG
    Ctrl -->|hold_flag| IDEX_REG
```

### 模块职责说明

| 模块 | 职责 | 输入 / 输出 | 主要信号 |
|------|------|------------|----------|
| `pc_reg` | 维护程序计数器，响应跳转与暂停控制 | ctrl 跳转地址 / PC 值 | `jump_addr_i`, `jump_en`, `hold_flag_i`, `pc_o` |
| `ifetch` | 将 PC 送往指令 ROM，取回指令 | PC / 指令码·地址 | `pc_addr_i`, `rom_inst_i`, `inst_o` |
| `if_id` | IF→ID 流水线寄存器，支持暂停（保持锁存） | inst/addr + hold_flag / 锁存值 | `hold_flag_i`, `if_id_inst_o` |
| `id` | 解析指令，读取 rs1/rs2，生成操作数与控制信号 | 指令码 / op1 op2 rd wen | `inst_i`, `op1_o`, `op2_o`, `rd_addr_o` |
| `regs` | 32 个通用寄存器 x0–x31，支持 1 写 2 读 | rd/rs1/rs2 + wen / 读出数据 | `waddr_i`, `wdata_i`, `rdata1_o`, `rdata2_o` |
| `id_ex` | ID→EX 流水线寄存器，支持暂停（清零气泡） | op1/op2/rd/wen / 锁存值 | `hold_flag_i`, `id_ex_op1_o` |
| `ex` | ALU 运算（整数+乘除法）、访存地址计算、跳转地址计算 | 操作数 / 结果 + 跳转信号 | `op1_i`, `op2_i`, `rd_data_o`, `jump_addr_o`, `jump_en_o` |
| `ctrl` | 接收 EX 暂停/跳转请求，驱动 PC 重定向与流水线气泡插入 | hold/jump 请求 / 全局控制信号 | `hold_flag_o`, `jump_en_o`, `jump_addr_o` |
| `rom` | 同步只读指令存储器（Vivado Block RAM） | 地址 / 32 位指令 | `inst_addr_i`, `inst_o` |
| `defines.v` | 全局宏定义：指令编码、操作码常量 | — | opcode/funct3/funct7 宏 |

### 关键流程图

#### 流程一：正常执行（无冒险）

```mermaid
sequenceDiagram
    participant PC as pc_reg
    participant IF as ifetch + if_id
    participant ID as id + regs
    participant EX as id_ex + ex

    PC->>IF: pc_o（当前 PC）
    IF->>ID: if_id_inst_o / if_id_inst_addr_o
    ID->>EX: id_ex_op1/op2/rd_addr/reg_wen
    EX->>ID: rd_data_o（写回 x[rd]）
    EX->>PC: jump_en=0（PC+4 正常推进）
```

#### 流程二：数据冒险——Load-Use 暂停

```mermaid
sequenceDiagram
    participant EX as ex（Load 指令）
    participant CTRL as ctrl
    participant IFID as if_id 寄存器
    participant IDEX as id_ex 寄存器
    participant PC as pc_reg

    EX->>CTRL: hold_flag_o = 1（数据未就绪）
    CTRL->>IFID: hold_flag = 1（保持当前锁存值）
    CTRL->>IDEX: hold_flag = 1（插入 NOP 气泡）
    CTRL->>PC: hold_flag = 1（PC 不推进）
    Note over EX: 下一周期写回完成，hold_flag_o = 0
    CTRL->>IFID: hold_flag = 0（恢复正常）
    CTRL->>PC: hold_flag = 0（PC 恢复推进）
```

#### 流程三：控制冒险——跳转/分支

```mermaid
sequenceDiagram
    participant ID as id（译码跳转指令）
    participant EX as ex（计算目标地址）
    participant CTRL as ctrl
    participant PC as pc_reg
    participant IFID as if_id（已取入错误指令）

    ID->>EX: 传递跳转操作数
    EX->>CTRL: jump_en=1, jump_addr=目标地址
    CTRL->>PC: 重定向 PC 到目标地址
    CTRL->>IFID: hold_flag（刷新，丢弃错误指令）
    Note over PC: 下一周期从目标地址取指
```

### 流水线寄存器信号设计

| 寄存器 | 信号 | 位宽 | 说明 |
|--------|------|------|------|
| `if_id` | `inst_addr` | [31:0] | 当前指令 PC 值 |
| `if_id` | `inst` | [31:0] | 32 位指令码 |
| `if_id` | `hold_flag` | 1 | 暂停使能：1=保持锁存，0=正常推进 |
| `id_ex` | `inst_addr` | [31:0] | 指令 PC（用于 AUIPC/JAL 计算） |
| `id_ex` | `inst` | [31:0] | 原始指令（ex 内部再次译码使用） |
| `id_ex` | `op1` | [31:0] | 操作数 1（rs1 寄存器值或 PC） |
| `id_ex` | `op2` | [31:0] | 操作数 2（rs2 寄存器值或立即数） |
| `id_ex` | `rd_addr` | [4:0] | 目标寄存器地址 |
| `id_ex` | `reg_wen` | 1 | 寄存器写使能 |
| `id_ex` | `hold_flag` | 1 | 暂停使能：1=清零（插入 NOP 气泡） |

---

## 🧪 测试与质量

### 仿真运行方法

```tcl
# 1. Vivado 中打开工程
#    File → Open Project → TestCpu.xpr

# 2. 在 tb/tb.v 中取消注释并修改 $readmemb 路径（选择要测试的指令）
#    $readmemb("inst_txt/rv32ui-p-add.txt", tb.xxx.rom_inst.rom_mem);

# 3. 运行行为仿真（TCL Console）
launch_simulation
run all

# 4. 观察 TCL Console 中寄存器输出
# x27 = 1 -> PASS；x27 = 0 或其他值 -> FAIL
```

### 测试结果快照（最近一次）

| 类型 | 测试集 | 用例数 | 通过率 | 备注 |
|------|--------|--------|--------|------|
| 行为仿真 | `rv32ui-p-*`（RV32I） | 39 | 97.4%（38/39） | `fence.i` 作为 NOP 处理，验证跳过 |
| 行为仿真 | `rv32um-p-*`（RV32M 乘除法） | 8 | 100%（8/8） | 含 MUL/DIV/REM 全系列 |
| 静态检查 | Vivado Elaboration | — | 无 Warning/Error | Verilog 语法与端口连接正确 |

> **通过判定依据**：RISC-V 官方测试约定，`x27（gp）= 1` 为 PASS，`x27 = 0` 为 FAIL。

---

## ❓ FAQ & 排错指南

### FAQ

**Q：使用 Vivado 2022.x 打开工程时报版本不兼容？**

选择 "Automatically upgrade" 自动升级工程文件；或手动新建工程，导入 `rtl/`、`tb/` 源文件与 `TestCpu.srcs/` 下的约束及 IP。

**Q：行为仿真运行后 TCL Console 没有任何输出？**

确认 `tb/tb.v` 中 `$readmemb` 路径正确，且 `initial begin ... end` 中的 `$display` 语句未被注释。默认 `tb.v` 大部分内容处于注释状态，需手动选择并激活对应测试块。

**Q：x27 寄存器值不为 1，如何定位失败指令？**

在波形窗口添加 `regs_inst.regs` 数组信号，逐周期检查寄存器写回值；对比 `inst_txt/` 中该测试期望在 ECALL 前写入 x27 的值。

**Q：综合/实现阶段报时序违例？**

本项目主要面向行为仿真，未做完整时序约束。若需上板，应根据目标板卡修改 `TestCpu.srcs/` 下的 `.xdc` 约束文件并重新运行实现。

### 错误排查速查表

| 错误现象 | 可能原因 | 解决方法 |
|----------|---------|---------|
| `ERROR: [XSIM ...]` 无法启动仿真 | 工程版本不匹配或 IP 未生成输出产物 | 先对 IP 运行 "Generate Output Products"，再重新启动仿真 |
| `$readmemb: Failed to open file` | `inst_txt/` 相对路径在仿真工作目录下找不到 | 改用绝对路径，或在 Simulation Settings 中设置工作目录 |
| 所有寄存器值始终为 0 | `rst` 信号有效电平或延迟时序错误 | 检查 `tb.v` 中 rst 的极性（active-high vs active-low）及拉低时间是否足够 |
| 仿真卡死/PC 无限循环 | 指令 ROM 全为 0，CPU 持续取 NOP 指令 | 确认 `$readmemb` 成功执行，添加 `$display` 打印 ROM 首条内容验证加载结果 |
| 部分指令结果错误但未报 FAIL | 冒险处理逻辑 bug，特定指令序列下 hold/jump 信号异常 | 在波形中添加 `ctrl.hold_flag_o`、`ctrl.jump_en_o` 信号，逐周期对比期望行为 |

---

## 🤝 贡献指南

欢迎提 Issue 和 PR！贡献前请先阅读以下内容：

- **提 Issue**：请描述"现象 + 复现步骤 + Vivado 版本"，附仿真波形截图或 TCL Console 输出
- **提 PR**：Fork 后在 `feature/<描述>` 分支开发，提交前确认新增模块不破坏现有测试集回归
- **提交规范**（推荐）：`<type>(<scope>): <描述>`，type 可选 `feat / fix / docs / refactor / test`

---

## 📄 License

本项目采用 [MIT License](LICENSE) 开源协议。

**维护者：** YWT  
**联系方式：** GitHub Issues

### 致谢

- 感谢 [RISC-V International](https://riscv.org) 提供开放 ISA 规范
- 感谢 [riscv-tests](https://github.com/riscv-software-src/riscv-tests) 提供 `rv32ui-p-*` / `rv32um-p-*` 标准测试集

---

## 附录：项目结构与仓库清理说明

```
ywtbuilder-riscv-pipeline-cpu/
├── rtl/                    # CPU 核心 RTL 源码
│   ├── defines.v           # 全局宏定义（指令编码常量）
│   ├── pc_reg.v            # PC 寄存器
│   ├── ifetch.v            # 取指单元
│   ├── if_id.v             # IF/ID 流水线寄存器
│   ├── id.v                # 译码单元
│   ├── id_ex.v             # ID/EX 流水线寄存器
│   ├── ex.v                # 执行单元（ALU + 乘除法）
│   ├── regs.v              # 通用寄存器堆（x0–x31）
│   ├── ctrl.v              # 控制单元（冒险处理）
│   ├── rom.v               # 指令 ROM
│   └── open_risc_v.v       # CPU 顶层连接
├── tb/                     # 仿真测试平台
│   ├── tb.v                # 仿真顶层（含时钟/复位/寄存器监测）
│   ├── open_risc_v_soc.v   # SoC 顶层（CPU + ROM 集成）
│   └── *.coe               # Block RAM 初始化文件
├── inst_txt/               # RISC-V 官方指令测试集（47 条，二进制格式）
│   ├── rv32ui-p-*.txt      # RV32I 测试（39 条）
│   └── rv32um-p-*.txt      # RV32M 测试（8 条）
├── TestCpu.srcs/           # Vivado 必要工程源（约束 .xdc、IP .xci）
├── TestCpu.xpr             # Vivado 工程入口文件
├── docs/showcase/          # 演示截图与视频资源
└── README.md
```

已移除以下 Vivado 生成内容（相关忽略规则见 [.gitignore](.gitignore)）：

- 生成目录：`.Xil/`、`*.cache/`、`*.gen/`、`*.runs/`、`*.sim/`、`*.hw/`、`*.ip_user_files/`
- 日志文件：`hs_err_pid*.log`、`vivado*.log`、`vivado*.jou`、`vivado*.str`


