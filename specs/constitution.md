# euler-sysmon 项目宪法 (Constitution)

> **SDD 阶段**: Phase 1 - Constitution
> **版本**: 1.0.0
> **状态**: RATIFIED (已批准)
> **日期**: 2026-04-06

## 1. 目的

本宪法定义了 `euler-sysmon` 项目的不可变原则和全局约束。
所有参与者（人类开发者和 AI Agent）必须无条件遵守本文档中的所有条款。
任何违反宪法的代码都不应被合并。

---

## 2. 项目身份

| 属性 | 值 |
|------|-----|
| 项目名称 | euler-sysmon |
| 项目类型 | 系统监控 CLI 工具 |
| 目标平台 | openEuler 22.03+ / 兼容 RHEL 系列 |
| 实现语言 | Bash (4.0+) |
| 许可证 | MIT |
| 包格式 | RPM |

---

## 3. 编码标准

### 3.1 Shell 脚本规范

- **Shebang**: 所有脚本必须以 `#!/bin/bash` 开头
- **ShellCheck**: 所有脚本必须通过 ShellCheck 静态分析（零 warning）
- **Strict 模式**: 主入口脚本必须启用 `set -euo pipefail`
- **缩进**: 使用 4 个空格，禁止使用 Tab
- **行宽**: 最大 100 字符
- **注释语言**: 英文

### 3.2 命名规范

| 类型 | 格式 | 示例 |
|------|------|------|
| 函数名 | snake_case | `get_cpu_usage()` |
| 局部变量 | snake_case | `local cpu_count` |
| 全局常量 | UPPER_SNAKE_CASE | `VERSION="1.0.0"` |
| 环境变量 | EULER_SYSMON_ 前缀 | `EULER_SYSMON_CONFIG` |
| 文件名 | kebab-case 或 snake_case | `euler-sysmon.sh`, `cpu.sh` |

### 3.3 函数规范

- 每个函数之前必须有文档注释块，格式如下：
```bash
##
# @brief  简要描述
# @param  $1 参数描述
# @return 返回值描述
# @exit   退出码描述
##
```
- 所有变量必须使用 `local` 声明（全局常量除外）
- 函数体不超过 50 行，超过则拆分

---

## 4. 错误处理规范

- 所有外部命令调用必须检查返回值
- 错误信息必须输出到 stderr（`>&2`）
- 错误信息格式：`[ERROR] 模块名: 错误描述`
- 警告信息格式：`[WARN] 模块名: 警告描述`
- 定义标准退出码：

| 退出码 | 含义 |
|--------|------|
| 0 | 成功 |
| 1 | 一般错误 |
| 2 | 参数错误 / 无效命令 |
| 3 | 权限不足 |
| 4 | 依赖缺失 |
| 5 | 系统信息获取失败 |

---

## 5. 模块化规范

- 每个功能模块是独立的 `.sh` 文件
- 模块通过 `source` 引入，不允许直接执行
- 模块之间禁止循环依赖
- 每个模块必须定义一个 `模块名_init()` 函数用于初始化检查
- 依赖关系：`主入口 → lib/*.sh → utils.sh`

---

## 6. 输出规范

- 默认输出到 stdout
- 错误/调试信息输出到 stderr
- 支持两种格式：`text`（默认）和 `json`
- 彩色输出仅在终端（tty）环境下启用
- JSON 输出必须是合法的 JSON（可通过 `jq` 验证）

---

## 7. 测试规范

- 每个模块必须有对应的测试文件
- 测试函数命名：`test_<模块名>_<测试场景>()`
- 测试必须是幂等的（可重复运行）
- 测试通过条件：退出码为 0 且输出匹配预期

---

## 8. openEuler 兼容性要求

- 不使用任何非 openEuler 默认安装的外部工具
- 允许使用的工具白名单：`bash`, `cat`, `awk`, `sed`, `grep`, `cut`, `tr`, `wc`, `df`, `free`, `uname`, `hostname`, `uptime`, `head`, `tail`, `date`, `printf`
- 文件路径必须使用 Linux 标准路径（FHS 规范）
- RPM 打包必须符合 openEuler 社区标准

---

## 9. 版本管理

- 版本号遵循 SemVer 2.0: `MAJOR.MINOR.PATCH`
- 当前版本: `1.0.0`

---

*本宪法一经批准，非经正式修订流程不得修改。*
