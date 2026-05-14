[中文版](#chinese-version) | [English Version](#english-version)

<a name="chinese-version"></a>
## 中文版说明
# Scooter-Kunpeng: 针对鲲鹏 920F 的海洋声学软件的迁移优化


## 1. 项目介绍

本项目致力于实现开源水声声学模拟软件 **Scooter** 从鲲鹏 920B 到 **鲲鹏 920F (ARM64)** 处理器的迁移适配与性能优化。

项目的核心目标是在保证程序运行正确性和结果一致性的前提下，提升 Scooter 在国产 ARM 高性能平台上的部署能力与执行效率。通过引入华为 **HPCKit** 工具链，结合毕昇 `flang` 编译器、OpenMP 多线程并行、热点路径内存访问优化和浮点计算逻辑简化，本项目完成了 Scooter 在鲲鹏 920F 平台上的稳定构建与运行，并在核心测试算例中达成预设 **3 倍以上** 的性能提升目标，为波数积分声传播模型在国产算力平台上的应用提供了可复用的迁移优化方案。

## 2. 功能实现

本项目在实现 Scooter 核心功能适配 ARM 架构的基础上，围绕编译构建、线程并行和热点代码逻辑开展优化，实现了以下特性：

### 架构适配与编译优化

* **毕昇编译器适配**：采用 HPCKit 工具链中的 `flang` 编译器替代传统 `gfortran`，并结合鲲鹏 920F 架构特定参数完成重新编译。
* **模块依赖链路适配**：针对 Acoustics Toolbox 中 `misc → tslib → Scooter` 的模块依赖结构，补充跨目录模块搜索路径，保证 `.mod` 文件与静态库能够被正确识别和链接。
* **OpenMP 编译支持**：在编译参数中启用 `-fopenmp`，为 Scooter 主计算流程的多线程并行提供编译支持。

### 主计算路径并行优化

* **核心循环并行化**：针对 `CalculateKernel` 中不同 `k` 点之间相互独立的特点，在外层 `ik` 循环上引入 OpenMP 多线程并行，提升宽带算例中的计算吞吐能力。
* **线程安全性修正**：对 `factor_Mod.f90`、`backsub_Mod.f90` 及 `scooter.f90` 中的共享循环变量和索引变量进行局部化处理，避免多线程环境下的变量竞争。
* **线程数可配置**：通过 `OMP_NUM_THREADS` 控制运行时线程数，支持根据算例规模和平台资源灵活选择并行配置。

### 热点路径内存与计算逻辑优化

* **工作区数组复用**：针对 `Solve` 子程序中自动数组反复创建带来的额外内存开销，将工作区数组外提为线程私有可复用数组，降低热点路径中的内存页分配与首次访问开销。
* **重复计算简化**：对 `BCImpedance` 等边界条件处理路径中的重复开方、除法和公共子表达式进行等效整理，减少不必要的浮点计算。
* **性能目标达成**：在保证运行无误和输出结果一致的前提下，优化版本在核心测试算例中达到预设 3 倍以上性能提升目标。

## 3. 环境部署与使用指南

本项目依赖华为 **HPCKit** 工具链完成编译与性能优化。在编译与运行前，请确保开发环境已正确切换至毕昇编译器，并能够正常调用 `flang`。Scooter 属于 Acoustics Toolbox 的子模块，编译时需要按照 `misc → tslib → Scooter` 的依赖顺序完成构建。

### 环境准备

1. **HPCKit 安装**：请严格按照官方指导文档进行工具链的获取与基础安装：

   * [华为鲲鹏 HPCKit 安装指南](https://www.hikunpeng.com/document/detail/zh/kunpenghpcs/hpckit/instg/KunpengHPCKit_install_024.html)

   * **开发备注**：本项目基于 **HPCKit 25.2.1** 版本完成开发与性能对标，建议使用同版本或更高版本以确保优化参数的一致性。

2. **环境变量配置**：

   在执行环境变量设置脚本时，**请勿使用** `--use-gcc` 参数。默认配置下脚本会自动启用毕昇版本组件（基于 `flang` 编译器）；若附加该参数，系统将使用传统的 `gfortran` 编译器，导致无法利用架构特定的优化指令。

   ```bash
   source /path/to/your/HPCKit/latest/setvars.sh --reset
   source /path/to/your/HPCKit/latest/setvars.sh
   ```

3. **环境验证**：

   配置完成后，请通过以下指令验证编译器路径。若输出指向毕昇路径，则说明环境就绪：

   ```bash
   which flang
   # 预期输出示例：
   /path/to/your/HPCKit/25.2.1/compiler/bisheng/bin/flang
   ```

### 项目编译

在项目根目录 `at_scooter_Kunpeng920F` 下直接执行编译指令。该过程将调用毕昇编译器，并按照 `misc → tslib → Scooter` 的依赖关系完成全量构建。

```bash
# 清理并开始全量编译
make clean && make all
```

本项目在 `Makefile` 中已配置面向鲲鹏 920F 的主要编译参数，包括 `-O3`、`-mcpu=linxicore9100`、`-fopenmp` 以及必要的模块搜索路径。通常无需手动进入各子目录分别编译。

**编译成功标志**：

当终端显示如下信息时，说明针对鲲鹏架构优化的 Scooter 已成功编译完成：

```text
***********************************
***** Sparc and Scooter built *****
***********************************
```

编译完成后，将在 `Scooter/` 目录下生成核心可执行文件：

```text
Scooter/scooter.exe
Scooter/sparc.exe
```


## 4. 运行说明

本项目支持传统的单任务仿真，也支持通过 `OMP_NUM_THREADS` 设置 OpenMP 线程数，以利用鲲鹏 920F 的多核并行能力。Scooter 运行时依赖测试算例中的环境配置文件，但在执行命令时与 Acoustics Toolbox 的使用习惯一致，通常不需要输入 `.env` 后缀。

### 标准单任务执行

在项目根目录下运行位于 `Scooter/` 目录下的执行文件。**特别注意**：Scooter 依赖以 `.env` 为后缀的环境配置文件，但在执行命令时**请勿输入后缀名**。

**命令格式**：

```bash
./Scooter/scooter.exe [path/to/your/case]
```

**运行示例**：

以自带测试算例 `./tests/BroadBand/MunkS.env` 为例，在执行命令时需指向该路径，但**不应添加 `.env` 后缀**。

**执行指令如下**：

```bash
./Scooter/scooter.exe ./tests/BroadBand/MunkS
```

也可以进入 `Scooter/` 目录后使用相对路径运行：

```bash
cd Scooter
time ./scooter.exe ../tests/BroadBand/MunkS
```

**运行结果文件说明**：

当仿真任务执行完成后，系统会在 `.env` 配置文件所在的同级目录下，自动生成与之同名的核心结果文件：

* **`.prt` 文件**：打印输出文件（Print File），包含 Scooter 运行过程中的参数记录、环境读取信息和计算摘要，可用于检查程序是否正常完成。
* **`.grn` 文件**：Green's function 结果文件，存储 Scooter 计算得到的格林函数结果，是后续声场分析和相关处理的重要输出文件。

**示例**：

运行 `BroadBand/MunkS` 后，您将在 `./tests/BroadBand/` 目录下看到如下文件：

```text
MunkS.prt
MunkS.grn
```

### OpenMP 多线程运行

为了充分利用鲲鹏 920F 的多核能力，本项目在 Scooter 主计算路径中引入了 OpenMP 多线程并行。运行时可通过环境变量 `OMP_NUM_THREADS` 控制线程数。

**命令格式**：

```bash
export OMP_NUM_THREADS=[thread_number]
./Scooter/scooter.exe [path/to/your/case]
```

**运行示例**：

以 `BroadBand/MunkS` 算例为例，若希望使用 128 个 OpenMP 线程运行，可执行：

```bash
export OMP_NUM_THREADS=128
./Scooter/scooter.exe ./tests/BroadBand/MunkS
```

或在 `Scooter/` 目录下执行：

```bash
cd Scooter
export OMP_NUM_THREADS=128
time ./scooter.exe ../tests/BroadBand/MunkS
```

其中，`OMP_NUM_THREADS` 表示 OpenMP 运行时使用的线程数。不同算例的最优线程配置并不完全一致，小规模算例可能受线程调度开销影响，宽带大规模算例通常能获得更明显的并行收益。实际部署时可根据任务规模和系统资源选择合适的线程数。

### 典型测试脚本

项目根目录下提供了 `920F_test.sh`，可用于批量测试多个典型算例在当前环境下的运行情况。使用前请确保已完成 HPCKit 环境加载和项目编译。

**执行方式**：

```bash
bash 920F_test.sh
```

该脚本可用于快速验证 Scooter 在多个测试算例上的可运行性和基础性能表现。若需要针对特定线程数进行测试，可在运行前设置 `OMP_NUM_THREADS`：

```bash
export OMP_NUM_THREADS=128
bash 920F_test.sh
```

### 运行结果检查

运行完成后，建议检查以下内容确认程序执行正常：

* 终端无报错或异常退出信息；
* `time` 命令能够正常输出 `real`、`user`、`sys` 三项耗时结果；
* 测试算例目录下生成对应的 `.prt` 与 `.grn` 文件；
* `.prt` 文件中无 fatal error 或文件读取失败等错误信息；
* 输出文件路径、格式和文件大小与基线测试结果保持一致。

以 `BroadBand/MunkS` 为例，可使用以下命令检查输出文件：

```bash
ls -lh ./tests/BroadBand/MunkS.prt ./tests/BroadBand/MunkS.grn
```

## 5. 代码组织架构

项目目录结构清晰，各功能模块分布如下：

```text
at_bellhop_Kunpeng920F/
├── Scooter/                # 核心程序目录（包含执行文件与并行脚本）
│   ├── scooter.exe         # 优化后的高性能二进制执行
文件
│   └── ...                 # 其它相关组件与库文件
├── tests/                  # 测试案例目录
│   ├── BroadBand/       
│   │   └── MunkS.env       # 环境配置文件示例      
│   └── ...                 # 其它测试用例
├── Matlab/                 # 相关数据处理与绘图的 Matlab 工具包
├── doc/                    # 项目相关技术文档
├── misc/                   # 辅助支持文件与杂项
├── tslib/                  # 项目依赖的相关库文件
├── Makefile                
└── LICENSE                 
```
<br><br><br>

<a name="english-version"></a>
## English Version
# Scooter-Kunpeng: Migration and Optimization of Marine Acoustic Software for Kunpeng 920F

## 1. Project Introduction

This project is dedicated to the migration, adaptation, and performance optimization of the open-source underwater acoustic simulation software **Scooter** from the Kunpeng 920B to the **Kunpeng 920F (ARM64)** processor.

The core goal of this project is to improve the deployability and execution efficiency of Scooter on domestic ARM high-performance computing platforms while ensuring correct program execution and consistent output results. By introducing Huawei's **HPCKit** toolchain, together with the Bisheng `flang` compiler, OpenMP multi-threaded parallelism, hot-path memory access optimization, and floating-point computation simplification, this project successfully builds and runs Scooter on the Kunpeng 920F platform and achieves the predefined performance improvement target of **more than 3 times** in the core test case. This provides a reusable migration and optimization solution for deploying wavenumber-integration acoustic propagation models on domestic computing platforms.

## 2. Feature Implementation

On the basis of adapting Scooter's core functionality to the ARM architecture, this project optimizes the build process, thread-level parallelism, and hot-path code logic, implementing the following features:

### Architecture Adaptation and Compilation Optimization

* **Adaptation to the Bisheng Compiler**: The traditional `gfortran` compiler is replaced with the `flang` compiler from the HPCKit toolchain, and the project is recompiled with architecture-specific optimization parameters for Kunpeng 920F.
* **Module Dependency Adaptation**: According to the `misc → tslib → Scooter` module dependency structure in Acoustics Toolbox, cross-directory module search paths are added to ensure that `.mod` files and static libraries can be correctly identified and linked.
* **OpenMP Compilation Support**: The `-fopenmp` option is enabled in the compilation parameters to support multi-threaded parallelism in the main Scooter computation workflow.

### Main Computation Path Parallelization

* **Core Loop Parallelization**: Since different `k` points in `CalculateKernel` are independent of each other, OpenMP multi-threading is introduced at the outer `ik` loop to improve computational throughput in broadband cases.
* **Thread Safety Fixes**: Shared loop variables and index variables in `factor_Mod.f90`, `backsub_Mod.f90`, and `scooter.f90` are localized to avoid variable races in multi-threaded execution.
* **Configurable Thread Count**: The runtime thread count can be controlled through `OMP_NUM_THREADS`, allowing users to select an appropriate parallel configuration according to case size and available platform resources.

### Hot-path Memory and Computation Logic Optimization

* **Reusable Workspace Arrays**: To reduce the extra memory overhead caused by repeated creation of automatic arrays in the `Solve` subroutine, workspace arrays are moved outside the subroutine and reused as thread-private arrays, reducing page allocation and first-touch overhead along the hot path.
* **Simplification of Redundant Computations**: Redundant square-root operations, divisions, and common subexpressions in boundary-condition processing paths such as `BCImpedance` are simplified in a mathematically equivalent way to reduce unnecessary floating-point computations.
* **Performance Target Achieved**: While maintaining correct execution and consistent output results, the optimized version achieves the predefined performance improvement target of more than 3 times in the core test case.

## 3. Environment Deployment and Usage Guide

This project relies on Huawei's **HPCKit** toolchain for compilation and performance optimization. Before compiling and running the project, please ensure that the development environment has been correctly switched to the Bisheng compiler and that `flang` can be called properly. Scooter is a submodule of Acoustics Toolbox, and its build process should follow the dependency order `misc → tslib → Scooter`.

### Environment Preparation

1. **HPCKit Installation**: Please strictly follow the official guide to obtain and install the toolchain:

   * [Huawei Kunpeng HPCKit Installation Guide](https://www.hikunpeng.com/document/detail/zh/kunpenghpcs/hpckit/instg/KunpengHPCKit_install_024.html)

   * **Development Note**: This project was developed and benchmarked based on **HPCKit 25.2.1**. It is recommended to use the same version or a newer version to ensure consistency of optimization parameters.

2. **Environment Variable Configuration**:

   When executing the environment setup script, **DO NOT** use the `--use-gcc` parameter. By default, the script automatically enables the Bisheng components based on the `flang` compiler. If this parameter is added, the system will use the traditional `gfortran` compiler instead, which prevents the use of architecture-specific optimization instructions.

   ```bash
   source /path/to/your/HPCKit/latest/setvars.sh --reset
   source /path/to/your/HPCKit/latest/setvars.sh
   ```

3. **Environment Verification**:

   After configuration, verify the compiler path with the following command. If the output points to the Bisheng path, the environment is ready:

   ```bash
   which flang
   # Expected output example:
   /path/to/your/HPCKit/25.2.1/compiler/bisheng/bin/flang
   ```

### Project Compilation

Run the compilation command directly in the project root directory `at_scooter_Kunpeng920F`. This process invokes the Bisheng compiler and completes the full build according to the dependency relationship `misc → tslib → Scooter`.

```bash
# Clean and start full compilation
make clean && make all
```

The main compilation parameters for Kunpeng 920F have been configured in the `Makefile`, including `-O3`, `-mcpu=linxicore9100`, `-fopenmp`, and the required module search paths. In general, users do not need to manually enter each subdirectory for separate compilation.

**Compilation Success Flag**:

When the terminal displays the following message, it means that the Kunpeng-optimized Scooter has been successfully compiled:

```text
***********************************
***** Sparc and Scooter built *****
***********************************
```

After compilation, the following core executable files will be generated under the `Scooter/` directory:

```text
Scooter/scooter.exe
Scooter/sparc.exe
```

## 4. Running Instructions

This project supports traditional single-task simulation and also allows users to set the OpenMP thread count through `OMP_NUM_THREADS` to utilize the multi-core parallel capability of Kunpeng 920F. Scooter relies on the environment configuration files in the test cases. Following the common usage pattern of Acoustics Toolbox, the `.env` suffix is usually not included when running the executable.

### Standard Single-task Execution

Run the executable located in the `Scooter/` directory from the project root directory. **Important Note**: Scooter relies on environment configuration files with the `.env` suffix, but **DO NOT** include the suffix when executing the command.

**Command Format**:

```bash
./Scooter/scooter.exe [path/to/your/case]
```

**Running Example**:

Take the built-in test case `./tests/BroadBand/MunkS.env` as an example. When executing the command, specify the path to the case but **do not add the `.env` suffix**.

**Execution Command**:

```bash
./Scooter/scooter.exe ./tests/BroadBand/MunkS
```

Alternatively, you can enter the `Scooter/` directory and run the executable with a relative path:

```bash
cd Scooter
time ./scooter.exe ../tests/BroadBand/MunkS
```

**Running Result File Description**:

After the simulation task is completed, the system will automatically generate core result files with the same name in the same directory as the `.env` configuration file:

* **`.prt` file**: Print File, which contains Scooter runtime parameter records, environment-reading information, and a calculation summary. It can be used to check whether the program has completed normally.
* **`.grn` file**: Green's function result file, which stores the Green's function results computed by Scooter and serves as an important output for subsequent acoustic field analysis and related processing.

**Example**:

After running `BroadBand/MunkS`, you will see the following files in the `./tests/BroadBand/` directory:

```text
MunkS.prt
MunkS.grn
```

### OpenMP Multi-threaded Execution

To fully utilize the multi-core capability of Kunpeng 920F, OpenMP multi-threaded parallelism has been introduced into Scooter's main computation path. The runtime thread count can be controlled through the environment variable `OMP_NUM_THREADS`.

**Command Format**:

```bash
export OMP_NUM_THREADS=[thread_number]
./Scooter/scooter.exe [path/to/your/case]
```

**Running Example**:

Taking the `BroadBand/MunkS` case as an example, if you want to run with 128 OpenMP threads, execute:

```bash
export OMP_NUM_THREADS=128
./Scooter/scooter.exe ./tests/BroadBand/MunkS
```

Or run it from the `Scooter/` directory:

```bash
cd Scooter
export OMP_NUM_THREADS=128
time ./scooter.exe ../tests/BroadBand/MunkS
```

Here, `OMP_NUM_THREADS` indicates the number of OpenMP threads used at runtime. The optimal thread configuration may vary across cases. Small-scale cases may be more affected by thread scheduling overhead, while broadband large-scale cases usually benefit more from parallel execution. In actual deployment, users can select an appropriate thread count according to task size and system resources.

### Typical Test Script

The project root directory provides `920F_test.sh`, which can be used to batch-test several representative cases in the current environment. Before using it, please make sure that the HPCKit environment has been loaded and the project has been compiled.

**Execution Method**:

```bash
bash 920F_test.sh
```

This script can be used to quickly verify the runnability and basic performance of Scooter on multiple test cases. If you need to test with a specific thread count, set `OMP_NUM_THREADS` before running the script:

```bash
export OMP_NUM_THREADS=128
bash 920F_test.sh
```

### Output Check

After execution, it is recommended to check the following items to confirm that the program has run successfully:

* No errors or abnormal termination messages appear in the terminal;
* The `time` command correctly outputs `real`, `user`, and `sys` timing results;
* The corresponding `.prt` and `.grn` files are generated in the test case directory;
* The `.prt` file contains no fatal errors or file-reading failures;
* The output file path, format, and file size are consistent with the baseline test results.

Taking `BroadBand/MunkS` as an example, the output files can be checked with the following command:

```bash
ls -lh ./tests/BroadBand/MunkS.prt ./tests/BroadBand/MunkS.grn
```

## 5. Code Organization Structure

The project has a clear directory structure, with each functional module distributed as follows:

```text
at_scooter_Kunpeng920F/
├── Scooter/                # Core program directory
│   ├── scooter.exe         # Optimized high-performance binary executable
│   └── ...                 # Other related components and source files
├── tests/                  # Test case directory
│   ├── BroadBand/
│   │   └── MunkS.env       # Example environment configuration file
│   └── ...                 # Other test cases
├── Matlab/                 # Matlab toolbox for related data processing and plotting
├── doc/                    # Project-related technical documents
├── misc/                   # Auxiliary support files and miscellaneous components
├── tslib/                  # Relevant library files required by the project
├── Makefile
└── LICENSE
```
