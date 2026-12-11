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

## 构建与测试

三个目录各自独立，互不依赖：

- Linux：`gcc -o <程序> -fno-pie -no-pie c.cpp <程序>.s -lstdc++`，
  纯系统调用示例（`hw.s`、`listing1-1.s`）用 `gcc -nostdlib -no-pie` 单独链接。
- NASM：`nasm -Ov -f win64 <程序>.asm -o <程序>.obj`，再用 `cl` 与 `c.cpp` 链接。
- MASM：单模块程序用 `ml64 /c` + `cl` 与 `c.cpp` 链接；多模块程序按书中
  `.mak` 文件给出的目标文件清单组装（清单见 `ci/masm-programs.json`），
  `listing16-4` 直接链接到 `asmMain` 入口。

所有流水线都只用 GitHub Actions 的托管运行器构建和运行，本地不需要安装任何汇编工具链。
片段型清单（无 `asmMain`/`getTitle`）、保留 MASM 语法的 Linux 文件、以及书中刻意
制造故障的示例（如 `listing4-4`）不参与构建，原因写在 `ci/` 下对应的脚本里。

运行阶段以 `ci/input.txt` 作为标准输入，检查程序正常退出并打印驱动程序的
`Calling …` / `… terminated` 提示。