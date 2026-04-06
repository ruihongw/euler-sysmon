# euler-sysmon 功能规格说明书 (Functional Specification)

> **SDD 阶段**: Phase 2 - Specify
> **文档编号**: SPEC-FUNC-001
> **版本**: 1.0.0
> **状态**: DRAFT → REVIEWED → APPROVED

---

## 1. 概述

`euler-sysmon` 是一个轻量级系统监控命令行工具，旨在为 openEuler 用户提供快速、直观的系统状态查看能力。

### 1.1 目标用户
- openEuler 系统管理员
- Linux 运维工程师
- 需要快速查看系统状态的开发者

### 1.2 设计原则
- **零依赖**: 仅使用 openEuler 默认安装的工具
- **快速响应**: 单次执行耗时 < 500ms
- **信息密度**: 用最少的输出传达最有用的信息

---

## 2. 功能模块定义

### 2.1 系统信息模块 (`sysinfo`)

**目的**: 显示操作系统和主机的基本信息。

**数据采集项**:

| 字段 | 数据源 | 格式 | 示例值 |
|------|--------|------|--------|
| 主机名 | `hostname` | 字符串 | `openeuler-server` |
| 操作系统 | `/etc/os-release` → `PRETTY_NAME` | 字符串 | `openEuler 22.03 LTS` |
| 内核版本 | `uname -r` | 字符串 | `5.10.0-60.18.0.50.oe2203.x86_64` |
| 系统架构 | `uname -m` | 字符串 | `x86_64` |
| 启动时间 | `uptime -s` | ISO 8601 | `2026-04-01 08:30:00` |
| 运行时长 | `uptime -p` | 人类可读 | `up 5 days, 1 hour, 30 minutes` |
| 当前用户数 | `who \| wc -l` | 整数 | `3` |

**边界情况**:
- 若 `/etc/os-release` 不存在 → 回退到 `uname -o`
- 若 `uptime -s` 不支持 → 从 `/proc/uptime` 计算
- 若 `who` 命令不可用 → 显示 `N/A`

---

### 2.2 CPU 信息模块 (`cpu`)

**目的**: 显示 CPU 硬件信息和实时使用率。

**数据采集项**:

| 字段 | 数据源 | 格式 | 示例值 |
|------|--------|------|--------|
| CPU 型号 | `/proc/cpuinfo` → `model name` | 字符串 | `Intel(R) Xeon(R) CPU E5-2680 v4` |
| 物理核心数 | `/proc/cpuinfo` 去重 | 整数 | `14` |
| 逻辑核心数 | `nproc` | 整数 | `28` |
| CPU 使用率 | `/proc/stat` 两次采样差值 | 百分比(1位小数) | `23.5%` |
| 负载均值 | `/proc/loadavg` | 3个浮点数 | `1.23 0.89 0.67` |

**CPU 使用率计算方法**:
```
采样间隔: 1秒
usage = (active_delta / total_delta) * 100

其中:
  active = user + nice + system + irq + softirq + steal
  idle_all = idle + iowait  
  total = active + idle_all
  delta = 第二次采样值 - 第一次采样值
```

**边界情况**:
- 容器内可能只看到分配的 CPU → 正常显示可见 CPU
- `/proc/cpuinfo` 中无 `model name` → 显示 `Unknown`
- 单核 CPU → 物理核心数 = 逻辑核心数 = 1

---

### 2.3 内存信息模块 (`memory`)

**目的**: 显示系统内存使用情况。

**数据采集项**:

| 字段 | 数据源 | 格式 | 示例值 |
|------|--------|------|--------|
| 总内存 | `/proc/meminfo` → `MemTotal` | 人类可读(自动单位) | `15.6 GiB` |
| 已用内存 | 计算得出 | 人类可读 | `8.2 GiB` |
| 可用内存 | `/proc/meminfo` → `MemAvailable` | 人类可读 | `7.4 GiB` |
| 使用率 | 计算得出 | 百分比(1位小数) | `52.6%` |
| Swap 总量 | `/proc/meminfo` → `SwapTotal` | 人类可读 | `4.0 GiB` |
| Swap 已用 | 计算得出 | 人类可读 | `0.5 GiB` |
| Swap 使用率 | 计算得出 | 百分比(1位小数) | `12.5%` |

**内存计算方法**:
```
已用内存 = MemTotal - MemAvailable
使用率 = (已用内存 / MemTotal) * 100

Swap 已用 = SwapTotal - SwapFree
Swap 使用率 = (Swap 已用 / SwapTotal) * 100
  - 若 SwapTotal = 0，Swap 使用率 = 0%，显示 "No Swap"
```

**单位自动转换规则**:
```
< 1024 KiB      → 显示 KiB
< 1024 MiB      → 显示 MiB  
< 1024 GiB      → 显示 GiB
>= 1024 GiB     → 显示 TiB
精度: 1 位小数
```

**边界情况**:
- `MemAvailable` 不存在（旧内核）→ 使用 `MemFree + Buffers + Cached`
- Swap 未启用 → 显示 `Swap: disabled`
- 内存值异常（0 或负数）→ 显示 `N/A`

---

### 2.4 磁盘信息模块 (`disk`)

**目的**: 显示各挂载点的磁盘使用情况。

**数据采集项**（每个挂载点）:

| 字段 | 数据源 | 格式 | 示例值 |
|------|--------|------|--------|
| 文件系统 | `df -h` 第1列 | 字符串 | `/dev/sda1` |
| 挂载点 | `df -h` 最后一列 | 路径 | `/` |
| 总容量 | `df -h` 第2列 | 人类可读 | `50G` |
| 已用 | `df -h` 第3列 | 人类可读 | `23G` |
| 可用 | `df -h` 第4列 | 人类可读 | `27G` |
| 使用率 | `df -h` 第5列 | 百分比 | `46%` |

**过滤规则**:
- 仅显示真实文件系统（排除 `tmpfs`, `devtmpfs`, `overlay` 等虚拟文件系统）
- 排除 snap 挂载（`/snap/*`）
- 按挂载点字母排序

**使用率颜色编码**（仅 text 模式）:
```
0% - 60%   → 绿色 (正常)
60% - 80%  → 黄色 (警告)
80% - 100% → 红色 (危险)
```

**边界情况**:
- 无真实文件系统（纯容器）→ 显示提示信息 `No physical filesystems detected`
- `df` 命令失败 → 报错并退出码 5

---

### 2.5 综合信息模块 (`all`)

**目的**: 按顺序显示所有模块的信息，是默认命令。

**显示顺序**:
1. 系统信息（sysinfo）
2. CPU 信息（cpu）
3. 内存信息（memory）
4. 磁盘信息（disk）

**分隔规则**: 各模块之间用空行分隔。

---

## 3. 非功能性要求

| 要求 | 标准 |
|------|------|
| 单次执行时间 | < 2秒（CPU 使用率需 1 秒采样） |
| 内存占用 | < 10 MiB |
| 支持终端宽度 | 最小 80 列 |
| 国际化 | 英文输出（v1.0 不支持 i18n） |
| 日志 | 无持久化日志（所有输出即时显示） |
