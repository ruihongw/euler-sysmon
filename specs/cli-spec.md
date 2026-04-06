# euler-sysmon CLI 接口规格说明书 (CLI Specification)

> **SDD 阶段**: Phase 2 - Specify
> **文档编号**: SPEC-CLI-001
> **版本**: 1.0.0
> **状态**: DRAFT → REVIEWED → APPROVED

---

## 1. 命令语法

```
euler-sysmon [COMMAND] [OPTIONS]
```

当不提供任何参数时，等价于 `euler-sysmon all`。

---

## 2. 命令定义

### 2.1 命令列表

| 命令 | 别名 | 描述 | 退出码 |
|------|------|------|--------|
| `all` | (无) | 显示所有系统信息（默认） | 0=成功, 5=采集失败 |
| `sysinfo` | `sys`, `info` | 显示系统基本信息 | 0=成功, 5=采集失败 |
| `cpu` | (无) | 显示 CPU 信息 | 0=成功, 5=采集失败 |
| `memory` | `mem` | 显示内存信息 | 0=成功, 5=采集失败 |
| `disk` | `df` | 显示磁盘信息 | 0=成功, 5=采集失败 |
| `version` | `ver` | 显示版本信息 | 0 |
| `help` | (无) | 显示帮助信息 | 0 |

### 2.2 命令行为矩阵

| 输入 | 行为 | 退出码 |
|------|------|--------|
| `euler-sysmon` | 执行 `all` 命令 | 0 |
| `euler-sysmon all` | 显示所有信息 | 0 |
| `euler-sysmon cpu` | 仅显示 CPU 信息 | 0 |
| `euler-sysmon mem` | 仅显示内存信息（别名） | 0 |
| `euler-sysmon unknown` | 显示错误 + 帮助提示 | 2 |
| `euler-sysmon --help` | 显示帮助信息 | 0 |
| `euler-sysmon cpu --help` | 显示帮助信息 | 0 |
| `euler-sysmon --format json cpu` | 显示 CPU 信息（JSON） | 0 |
| `euler-sysmon cpu --format json` | 显示 CPU 信息（JSON） | 0 |

---

## 3. 选项定义

### 3.1 选项列表

| 短选项 | 长选项 | 参数 | 默认值 | 描述 |
|--------|--------|------|--------|------|
| `-f` | `--format` | `text\|json` | `text` | 输出格式 |
| `-w` | `--watch` | `[秒数]` | `2` | 实时刷新模式 |
| `-n` | `--no-color` | (无) | (启用颜色) | 禁用彩色输出 |
| `-h` | `--help` | (无) | - | 显示帮助信息 |
| `-v` | `--version` | (无) | - | 显示版本信息 |

### 3.2 选项详细行为

#### `--format <text|json>`

- `text`: 人类可读的表格格式（默认）
- `json`: 机器可读的 JSON 格式
- 无效值: 输出错误 `[ERROR] cli: Invalid format 'xxx'. Use 'text' or 'json'.` → 退出码 2

#### `--watch [interval]`

- 默认间隔: 2 秒
- 最小间隔: 1 秒
- 最大间隔: 3600 秒
- 无效值（非数字/范围外）: 输出错误 → 退出码 2
- 退出方式: 用户按 `Ctrl+C`（捕获 SIGINT 信号，优雅退出）
- Watch 模式下清屏后重绘（使用 `clear` 或 ANSI 转义序列）

#### `--no-color`

- 禁用所有 ANSI 颜色码
- 当 stdout 不是 tty 时自动启用（管道场景）
- 环境变量 `NO_COLOR=1` 也可触发（遵循 https://no-color.org/）
- `--format json` 时自动禁用颜色

---

## 4. 参数解析规则

### 4.1 解析优先级
1. `--help` 和 `--version` 优先级最高，出现即执行并退出
2. 选项可以出现在命令之前或之后
3. 未知选项: 输出错误 `[ERROR] cli: Unknown option 'xxx'.` → 退出码 2

### 4.2 参数冲突处理
| 冲突场景 | 处理方式 |
|----------|----------|
| `--help` + `--version` | 显示帮助（`--help` 优先） |
| `--format json` + `--watch` | 允许（JSON 实时刷新） |
| `--format json` + `--no-color` | `--no-color` 冗余但不报错 |
| 多个命令 `cpu memory` | 仅执行第一个，忽略后续 |

---

## 5. 帮助信息格式

```
euler-sysmon - A lightweight system monitoring tool for openEuler

USAGE:
    euler-sysmon [COMMAND] [OPTIONS]

COMMANDS:
    all                 Show all system information (default)
    sysinfo (sys,info)  Show basic system information
    cpu                 Show CPU information
    memory (mem)        Show memory information
    disk (df)           Show disk information
    version (ver)       Show version information
    help                Show this help message

OPTIONS:
    -f, --format <text|json>    Output format (default: text)
    -w, --watch [seconds]       Watch mode with refresh interval (default: 2s)
    -n, --no-color              Disable colored output
    -h, --help                  Show this help message
    -v, --version               Show version information

EXAMPLES:
    euler-sysmon                Show all system info
    euler-sysmon cpu            Show CPU info only
    euler-sysmon -f json mem    Show memory info in JSON
    euler-sysmon --watch 5      Watch all info every 5 seconds

ENVIRONMENT:
    NO_COLOR                    Disable colored output when set
    EULER_SYSMON_CONFIG         Path to config file

PROJECT:
    https://gitee.com/openeuler/euler-sysmon
    License: MIT
```

---

## 6. 版本信息格式

```
euler-sysmon version 1.0.0
Built for openEuler 22.03+
```

---

## 7. 错误信息格式

所有错误信息输出到 stderr，格式统一：

```
[ERROR] <module>: <message>
```

**示例**:
```
[ERROR] cli: Unknown command 'foo'. Run 'euler-sysmon help' for usage.
[ERROR] cli: Invalid format 'xml'. Use 'text' or 'json'.
[ERROR] cli: Watch interval must be between 1 and 3600 seconds.
[ERROR] cpu: Failed to read /proc/cpuinfo: Permission denied.
```
