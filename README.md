# ywtbuilder-riscv-pipeline-cpu

> 面向计算机体系结构课程与实验的 Verilog 三级流水线 CPU，支持 RV32I 常用整数指令和 RV32M 乘除法扩展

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
<p align="center"><i>↑ inst_txt 提供 39 个 RV32UI 和 8 个 RV32UM 测试镜像，仿真通过 x26、x27 判断结果，并用 x3 定位失败用例。</i></p>

---

## TL;DR

- ✅ 可以用它来：学习/展示 RISC-V 流水线 RTL 设计 / 验证 RV32IM 指令集仿真 / 参考数据冒险与控制冒险处理方案
- 🚀 在仓库根目录运行 `python3 tb/run_tests.py`，工具依赖见[快速开始](#-快速开始)
- 📚 完整技术设计：见 [架构设计](#-架构设计)

---

## 📖 项目介绍

### 背景与问题

计算机组成原理课程在教授流水线概念时，往往缺少从 HDL 源码到仿真验证的完整实践链路，学生难以直观感受数据冒险（RAW）与控制冒险（跳转/分支）对流水线性能的影响。

项目使用 Verilog 搭建三级流水线（IF → ID → EX），通过寄存器堆旁路处理数据依赖，通过 PC 重定向和流水线刷新处理跳转。随仓库提供 47 个测试镜像，当前回归通过 46 个，跳过需要自修改代码的 `fence_i`。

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
| RV32I | RISC-V 32 位整数基础指令集 | 包含算术、逻辑、访存、分支、跳转等指令 |
| RV32M | RISC-V 32 位整数乘除法扩展 | 在 RV32I 基础上新增 8 条 MUL/DIV/REM 指令 |
| 数据冒险（RAW） | 后续指令依赖尚未写回的结果 | 寄存器堆将 EX 数据直接转发给 ID |
| 控制冒险 | 跳转或分支改变 PC，使已取指令失效 | 刷新 IF/ID 和 ID/EX 并重定向 PC |
| 流水线寄存器 | 各阶段之间的锁存器，用于隔离时序 | `if_id`、`id_ex` 两个模块承担此职责 |
| COE 文件 | Vivado Block Memory 初始化格式 | `inst_txt/` 另存十六进制镜像，每行一个 32 位字 |

---

## 🚀 快速开始

### 命令行回归

准备 Python 3 和 Icarus Verilog，确认 `iverilog`、`vvp` 在 PATH 中。在仓库根目录运行以下命令，Windows 上可将 `python3` 换成 `python`。

```bash
python3 tb/run_tests.py
```

脚本在临时目录编译仿真程序，先检查内置 ROM 和定向流水线用例，再逐一运行测试镜像。预期汇总为 `46/47 images passed, 1 skipped`。详见[测试与质量](#-测试与质量)。

### 使用 Vivado 工程

用 Vivado 2023.2 打开 `TestCpu.xpr`，选择 `Simulation → Run Simulation → Run Behavioral Simulation`。仿真顶层为 `tb`。不传参数时执行内置 ROM 的写入和读回程序，预期输出 `PASS built-in ROM: x27=127`。工程目标器件为 `xc7a35tcsg324-1`，行为仿真无需 FPGA 硬件。

---

## 🎯 功能概览与技术亮点

### 功能列表

- [x] **RV32I 常用整数指令**：算术（ADD/SUB/ADDI）、逻辑（AND/OR/XOR）、移位（SLL/SRL/SRA）、比较（SLT/SLTU）、访存（LW/SW/LH/LB 等）、分支（BEQ/BNE/BLT/BGE 等）、跳转（JAL/JALR）、立即数加载（LUI/AUIPC）
- [x] **RV32M 乘除法扩展**：MUL/MULH/MULHSU/MULHU/DIV/DIVU/REM/REMU 共 8 条指令
- [x] **数据冒险处理**，寄存器堆将 EX 写回值转发到 ID，支持紧邻的 Load 和使用者
- [x] **控制冒险处理**，EX 决定跳转后刷新 IF/ID 和 ID/EX，并取消错误路径上的读请求
- [x] **RISC-V 官方测试集**：兼容 `rv32ui-p-*` 与 `rv32um-p-*` 格式，可逐条回归验证
- [x] **Vivado 最小化工程**：仅保留 RTL 源码、约束文件与必要 IP，清理所有 Vivado 生成产物
- [ ] **分支预测**（规划中）：现为静态预测（预测不跳转），可扩展为 2-bit 动态预测器

### 技术亮点与量化证据

| 技术维度 | 指标 | 本项目自测值 | 测试条件 | 采用方案 |
|----------|------|-------------|--------------|----------|
| 指令集覆盖 | RV32UI 测试用例通过数 | 38/39（97.4%） | 跳过 `fence_i` | 十六进制镜像回归 |
| 指令集覆盖 | RV32UM 测试用例通过数 | 8/8（100%） | 8 个镜像 | 乘除法指令仿真 |
| 数据冒险处理 | 相邻 Load 和使用者 | 无额外暂停 | 单周期同步 RAM | EX 结果经寄存器堆转发到 ID |
| 控制冒险处理 | 跳转成立时丢弃的指令 | 2 条 | IF 和 ID 各一条 | EX 决定目标，刷新 IF/ID 和 ID/EX |
| 工程可复现性 | 仓库体积（去除生成物） | < 1 MB | Vivado 完整工程通常 > 100 MB | `.gitignore` 排除所有 Vivado 生成目录 |

---

## 🏗️ 架构设计

### 流水线总览

```mermaid
graph LR
    subgraph IF["① 取指 IF"]
        PC["pc_reg<br/>PC 寄存器"]
        ROM["rom<br/>指令 ROM"]
        PC -->|pc_o| ROM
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

    PC -->|addr| IFID_REG
    ROM -->|inst| IFID_REG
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
| `pc_reg` | 顺序取指每拍加 4，跳转时装入目标字节地址 | ctrl 跳转地址 / PC 值 | `jump_addr_i`, `jump_en`, `pc_o` |
| `if_id` | 同拍锁存 ROM 指令及 PC，刷新时插入 NOP | inst/addr + hold_flag / 锁存值 | `hold_flag_i`, `inst_o`, `inst_addr_o` |
| `id` | 解析指令，读取 rs1/rs2，生成操作数与控制信号 | 指令码 / op1 op2 rd wen | `inst_i`, `op1_o`, `op2_o`, `rd_addr_o` |
| `regs` | 32 个通用寄存器 x0–x31，支持 1 写 2 读 | rd/rs1/rs2 + wen / 读出数据 | `waddr_i`, `wdata_i`, `rdata1_o`, `rdata2_o` |
| `id_ex` | ID→EX 流水线寄存器，刷新时插入 NOP | op1/op2/rd/wen / 锁存值 | `hold_flag_i`, `op1_o` |
| `ex` | ALU 运算（整数+乘除法）、访存地址计算、跳转地址计算 | 操作数 / 结果 + 跳转信号 | `op1_i`, `op2_i`, `rd_data_o`, `jump_addr_o`, `jump_en_o` |
| `ctrl` | 接收 EX 暂停/跳转请求，驱动 PC 重定向与流水线气泡插入 | hold/jump 请求 / 全局控制信号 | `hold_flag_o`, `jump_en_o`, `jump_addr_o` |
| `rom` | 异步只读指令存储器，以字节地址右移两位索引 | 地址 / 32 位指令 | `inst_addr_i`, `inst_o` |
| `defines.v` | 全局宏定义：指令编码、操作码常量 | — | opcode/funct3/funct7 宏 |

### 关键流程图

#### 流程一：正常执行（无冒险）

```mermaid
sequenceDiagram
    participant PC as pc_reg
    participant IF as rom + if_id
    participant ID as id + regs
    participant EX as id_ex + ex

    PC->>IF: pc_o（当前 PC）
    IF->>ID: if_id_inst_o / if_id_inst_addr_o
    ID->>EX: id_ex_op1/op2/rd_addr/reg_wen
    EX->>ID: rd_data_o（写回 x[rd]）
    EX->>PC: jump_en=0（PC+4 正常推进）
```

#### 流程二：相邻指令使用加载结果

```mermaid
sequenceDiagram
    participant ID as id
    participant RAM as ram
    participant EX as ex
    participant REGS as regs

    ID->>RAM: 发送 Load 的读地址和读使能
    Note over RAM,EX: 上升沿后，Load 进入 EX，RAM 提供数据
    RAM->>EX: 返回 32 位数据
    EX->>REGS: 提取并扩展加载值
    REGS->>ID: 将结果转发给读取同一非零寄存器的下一条指令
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
    CTRL->>IFID: 刷新 IF/ID 和 ID/EX，丢弃后续两条指令
    Note over PC: 下一周期从目标地址取指
```

### 流水线寄存器信号设计

| 寄存器 | 信号 | 位宽 | 说明 |
|--------|------|------|------|
| `if_id` | `inst_addr` | [31:0] | 当前指令 PC 值 |
| `if_id` | `inst` | [31:0] | 32 位指令码 |
| `if_id` | `hold_flag` | 1 | 1 时插入 NOP 气泡，0 时正常推进 |
| `id_ex` | `inst_addr` | [31:0] | 指令 PC（用于 AUIPC/JAL 计算） |
| `id_ex` | `inst` | [31:0] | 原始指令（ex 内部再次译码使用） |
| `id_ex` | `op1` | [31:0] | 操作数 1（rs1 寄存器值或 PC） |
| `id_ex` | `op2` | [31:0] | 操作数 2（rs2 寄存器值或立即数） |
| `id_ex` | `rd_addr` | [4:0] | 目标寄存器地址 |
| `id_ex` | `reg_wen` | 1 | 寄存器写使能 |
| `id_ex` | `hold_flag` | 1 | 1 时插入 NOP 气泡，0 时正常推进 |

---

## 🧪 测试与质量

### 单独运行一个镜像

在仓库根目录的 Bash 中执行以下命令。省略 `+vcd` 可关闭波形输出。

```bash
iverilog -g2012 -Irtl -s tb -o /tmp/riscflow.vvp rtl/*.v TestCpu.srcs/sources_1/new/*.v tb/open_risc_v_soc2.v tb/tb.v
vvp /tmp/riscflow.vvp +image=inst_txt/rv32ui-p-add.txt +vcd
```

`tb/tb.v` 在复位期间读取十六进制镜像，把每个 32 位字写入指令 ROM，并按小端序拆到四个 RAM 字节通道。访存测试的数据从字节地址 `0x1000` 开始。

仓库中的镜像依次写入 x26、x27，最后执行 `jal x0,0`。自检等待该指令进入 EX 且 x26 为 1，再判断 x27 是否为 1。失败时打印 x3 子用例编号和 PC。超过 2,000 个周期未完成会报超时，脚本以非零状态退出。

### Icarus Verilog 12.0 行为仿真结果

| 测试 | 通过 | 跳过 | 检查内容 |
|------|------|------|----------|
| 内置 ROM | 1 | 0 | 连续 SW 和 LW，x27 为 127 |
| `+directed` | 1 | 0 | x31 复位、JALR 低位与返回地址、错误路径访存、高半字 SH 和加载结果转发 |
| `rv32ui-p-*` | 38 | 1 | 基础整数指令镜像 |
| `rv32um-p-*` | 8 | 0 | 乘除法及余数，包括除零和有符号除法溢出 |

`rv32ui-p-fence_i.txt` 需要写入代码后重新取指。当前 SoC 的数据写入只更新 RAM，取指使用独立的只读 ROM。单独运行该镜像会在 x3 为 2 时失败，批量回归明确跳过此项。

以上结果来自 RTL 行为仿真。乘除法在 EX 中组合实现，尚未验证 FPGA 综合、时序收敛或上板运行。

---

## ❓ FAQ & 排错指南

### FAQ

**Q：使用 Vivado 2022.x 打开工程时报版本不兼容？**

选择 "Automatically upgrade" 自动升级工程文件；或手动新建工程，导入 `rtl/`、`tb/` 源文件与 `TestCpu.srcs/` 下的约束及 IP。

**Q：行为仿真运行后 TCL Console 没有任何输出？**

确认仿真顶层为 `tb`，执行 `run all` 直至看到 `PASS`、失败或超时信息。选择镜像时请核对仿真工作目录。

**Q：x27 寄存器值不为 1，如何定位失败指令？**

内置程序预期 x27 为 127。运行测试镜像时，先查看失败信息中的 x3 子用例编号，再从波形中的 `uut.open_risc_v_inst.id_ex_inst_addr_o` 和寄存器写回数据定位分支。

**Q：综合/实现阶段报时序违例？**

本项目主要面向行为仿真，未做完整时序约束。若需上板，应根据目标板卡修改 `TestCpu.srcs/` 下的 `.xdc` 约束文件并重新运行实现。

### 错误排查速查表

| 错误现象 | 可能原因 | 解决方法 |
|----------|---------|---------|
| `ERROR: [XSIM ...]` 无法启动仿真 | 工程版本不匹配或 IP 未生成输出产物 | 先对 IP 运行 "Generate Output Products"，再重新启动仿真 |
| `Cannot open` | 相对路径在当前仿真目录中找不到 | 从仓库根目录运行或给 `+image=` 传入绝对路径 |
| 所有寄存器值始终为 0 | 复位极性或时序错误 | SoC 的 `rst` 高电平有效，CPU 内部低电平有效。至少复位一个上升沿 |
| `TIMEOUT` | 2,000 个周期内未到达结束标记 | 检查镜像格式、EX 阶段 PC 和最后写入的 x3 |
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
│   ├── tb.v                # 自检仿真顶层
│   ├── run_tests.py        # Icarus Verilog 命令行回归
│   ├── open_risc_v_soc2.v  # SoC 顶层（CPU + ROM + RAM）
│   └── *.coe               # Block RAM 初始化文件
├── inst_txt/               # RISC-V 测试镜像（47 个，十六进制格式）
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


