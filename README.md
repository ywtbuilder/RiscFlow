# pro_流水线cpu

一个基于 Verilog 的 RISC-V 流水线 CPU 课程/实验项目，包含核心 RTL、测试平台与 Vivado 关键配置。

## Showcase

### 一句话价值

通过完整 RTL 设计与仿真验证链路，体现计算机组成原理与硬件工程实践能力。

### 1分钟演示视频

- [demo.mp4](docs/showcase/pro_流水线cpu/demo.mp4)

### 3张关键截图

1. [shot-01.png（流水线结构）](docs/showcase/pro_流水线cpu/shot-01.png)
2. [shot-02.png（仿真波形）](docs/showcase/pro_流水线cpu/shot-02.png)
3. [shot-03.png（测试结果）](docs/showcase/pro_流水线cpu/shot-03.png)

### 一键运行命令（示例）

```powershell
cd pro_流水线cpu
pwsh -NoLogo -NoProfile -ExecutionPolicy Bypass -Command 'Write-Host \"请使用 Vivado 2023.2 打开 TestCpu.xpr\"'
```

### 核心技术决策

1. RTL 模块化拆分，便于逐模块定位问题。
2. 指令测试集与仿真台解耦，方便回归验证。
3. 清理 Vivado 生成产物，仅保留可复现最小工程。

### 性能/稳定性证据

- 证据页：[evidence.md](docs/showcase/pro_流水线cpu/evidence.md)
- 建议展示指标：RV32I/RV32M 用例通过率、连续仿真成功率。

### 面试可提问点

1. 流水线冒险如何检测与处理？
2. 仿真通过但上板失败时如何排查？
3. 下一步如何扩展中断与分支预测能力？

## 项目结构

- `rtl/`: CPU 核心 RTL 源码（取指、译码、执行、寄存器堆、控制等）
- `tb/`: 仿真测试平台与测试初始化文件
- `inst_txt/`: 指令测试数据集（RV32UI / RV32UM）
- `TestCpu.srcs/`: Vivado 必要工程源（约束 `.xdc`、IP 配置 `.xci`、RAM 相关源）
- `TestCpu.xpr`: Vivado 工程入口文件

## 运行方式（Vivado）

1. 使用 Vivado 2023.2 打开 `TestCpu.xpr`
2. 如需综合/实现，直接运行 `synth_1`、`impl_1` 重新生成构建产物
3. 如需行为仿真，使用 `tb/tb.v` 作为测试顶层

## 仓库清理说明

为便于 GitHub 展示，本仓库已移除以下非源码内容：

- Vivado 生成目录：`.Xil/`、`*.cache/`、`*.gen/`、`*.runs/`、`*.sim/`、`*.hw/`、`*.ip_user_files/`
- 崩溃与运行日志：`hs_err_pid*.log`、`vivado*.log`、`vivado*.jou`、`vivado*.str`
- 临时文件与冗余测试目录

相关忽略规则见 `.gitignore`。

