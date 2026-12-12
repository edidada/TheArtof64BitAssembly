# The Art of 64-Bit Assembly — 示例代码

《64 位汇编语言的编程艺术》配套源码，按书中提供的三个代码分发版分别存放，
每个子目录由一条独立的 GitHub Actions 流水线完成汇编、链接和运行验证。

- 书名：64 位汇编语言的编程艺术
- 作者：[美] 兰德尔·海德（Randall Hyde）
- 译者：江红、余青松、余靖
- 出版社：机械工业出版社，2024-01
- ISBN：9787111741268
- 原作名：*The Art of 64-Bit Assembly: x86-64 Machine Organization and Programming*

## 目录

| 目录 | 内容 | 工具链 | 流水线 |
| --- | --- | --- | --- |
| `AoA1Linux/` | Linux/Gas（AT&T 语法）版示例 | `gcc` + `c.cpp` 驱动 | `.github/workflows/aoa1-linux.yml` |
| `Aoa1WinNASM/` | Windows/NASM 版示例 | `nasm -f win64` + `cl` | `.github/workflows/aoa1-win-nasm.yml` |
| `ArtOfAsmV1/` | Windows/MASM 版示例（含 `aoalib` 库） | `ml64` + `cl` | `.github/workflows/artofasm-v1.yml` |

正文目录、代码分组以及每个示例清单的功能说明见 [`docs/书籍目录与代码功能.md`](docs/书籍目录与代码功能.md)；
本机怎么编译、断点和单步怎么用，见 [`docs/本机调试指南.md`](docs/本机调试指南.md)。

作者发布的 Linux 与 NASM 源码只到第 10 组，第 11–19 组原本只有 MASM 版。本仓库为这两个版本
补写了同样的分组（Gas 版另含第 16 章的独立系统调用程序），三套代码现在覆盖相同的章节，
逐条对应关系见上面的分组文档。

## 构建与测试

三个目录各自独立，互不依赖：

- Linux：`gcc -o <程序> -fno-pie -no-pie c.cpp <程序>.s -lstdc++`，
  纯系统调用示例（`hw.s`、`listing1-1.s`、`listing16-1.s`、`listing16-4.s`）用
  `gcc -nostdlib -no-pie` 单独链接。
- NASM：`nasm -Ov -f win64 <程序>.asm -o <程序>.obj`，再用 `cl` 与 `c.cpp` 链接。
- MASM：单模块程序用 `ml64 /c` + `cl` 与 `c.cpp` 链接；多模块程序按书中
  `.mak` 文件给出的目标文件清单组装（清单见 `ci/masm-programs.json`），
  `listing16-4` 直接链接到 `asmMain` 入口。

所有流水线都只用 GitHub Actions 的托管运行器构建和运行，本地不需要安装任何汇编工具链。
片段型清单（无 `asmMain`/`getTitle`）、保留 MASM 语法的 Linux 文件、章节导语型清单
（`listing3-0`、`listing6-0`、`listing7-0`）以及书中刻意制造故障的示例（如 `listing4-4`）
不参与构建，原因写在 `ci/` 下对应的脚本里。

### 用 CMake 构建（`cmake-build` 分支）

除 `ci/` 下的脚本外，Linux 与 NASM 两个目录也提供了 CMake 工程，根 `CMakeLists.txt` 用
`add_subdirectory()` 按平台选入对应的示例树，每个可执行程序同时注册为一个 CTest 测试：

```bash
cmake -S . -B build          # Linux 上自动选 AoA1Linux，Windows 上自动选 Aoa1WinNASM
cmake --build build --parallel
ctest --test-dir build --output-on-failure
```

也可以用 `-DAOA_TREE=AoA1Linux` / `-DAOA_TREE=Aoa1WinNASM` 显式指定。测试通过
`cmake/RunSample.cmake` 运行程序：检查退出码、`c.cpp` 的 `… terminated` 提示，并按
`ci/inputs/<程序>.txt` 或 `ci/input.txt` 提供标准输入；`ci/known-faults.txt` 与
`ci/benchmarks.txt` 中的程序只编译不运行。对应的流水线是
`.github/workflows/cmake-linux.yml` 与 `.github/workflows/cmake-win-nasm.yml`。

当前 `cmake-build` 分支上的结果：Linux 122 个程序 / 121 个 CTest 测试、NASM 125 个程序 /
96 个 CTest 测试，全部通过。`listing5-11` 在 CMake 的 Release 构建下会因调用 Win32 API 前
RSP 未对齐而崩溃（脚本构建恰好能过），所以只在 CMake 工程里只编译不运行。

运行阶段以 `ci/input.txt` 作为标准输入（个别菜单式示例用 `ci/inputs/<程序>.txt`），
检查程序正常退出并打印驱动程序的 `Calling …` / `… terminated` 提示。当前结果：

| 目录 | 编译 | 运行检查 | 仅编译 |
| --- | --- | --- | --- |
| `AoA1Linux/` | 118 个驱动式示例 + 4 个纯系统调用示例（`hw`、`listing1-1`、`listing16-1`、`listing16-4`）全部通过 | 121 | `listing9-14`（`INT64_MIN` 边界在当前 glibc 上异常退出） |
| `Aoa1WinNASM/` | 125 个全部通过 | 97 | 28 个，见 `ci/known-faults.txt` 与 `ci/benchmarks.txt` |
| `ArtOfAsmV1/` | 111 个全部通过 | 83 | 28 个，见 `ci/benchmarks.txt` 与 `ci/known-faults.txt` |

两份清单说明了不运行的原因：`ci/benchmarks.txt` 是计时基准（如 `listing11-3` 要跑
40 亿 × 15 次循环）；`ci/known-faults.txt` 中列出的示例按书中的方式使 `printf` 调用前的
`RSP` 偏离 16 字节边界 8 字节，当前 MSVC 的 UCRT 会以 `0xC0000005` 访问违例终止，
`listing5-2` 则是书中“没有 RET 的过程”演示，本身就会崩溃。