# euler-sysmon 输出格式规格说明书 (Output Specification)

> **SDD 阶段**: Phase 2 - Specify
> **文档编号**: SPEC-OUT-001
> **版本**: 1.0.0
> **状态**: DRAFT → REVIEWED → APPROVED

---

## 1. Text 格式输出规格

### 1.1 全局格式规则

- 使用 Unicode Box Drawing 字符绘制边框
- 标题使用粗体 ANSI 序列（`\033[1m`）
- 标签右对齐，值左对齐
- 标签和值之间用 `: ` 分隔
- 每个模块有独立的标题行

### 1.2 颜色定义

| 用途 | ANSI 码 | 颜色 |
|------|---------|------|
| 模块标题 | `\033[1;36m` | 粗体青色 |
| 标签名 | `\033[0;37m` | 浅灰色 |
| 正常值 | `\033[0;32m` | 绿色 |
| 警告值 (60-80%) | `\033[0;33m` | 黄色 |
| 危险值 (>80%) | `\033[0;31m` | 红色 |
| 分隔线 | `\033[0;90m` | 暗灰色 |
| 重置 | `\033[0m` | - |

### 1.3 系统信息输出格式

```
╔══════════════════════════════════════╗
║        ⚙ System Information         ║
╠══════════════════════════════════════╣
║  Hostname :  openeuler-server       ║
║        OS :  openEuler 22.03 LTS    ║
║    Kernel :  5.10.0-60.18.0.50      ║
║      Arch :  x86_64                 ║
║   Boot At :  2026-04-01 08:30:00    ║
║    Uptime :  5 days, 1:30           ║
║     Users :  3                      ║
╚══════════════════════════════════════╝
```

### 1.4 CPU 信息输出格式

```
╔══════════════════════════════════════╗
║          🖥 CPU Information          ║
╠══════════════════════════════════════╣
║     Model :  Intel Xeon E5-2680 v4  ║
║     Cores :  14 physical, 28 logical║
║     Usage :  ██████░░░░░░ 23.5%     ║
║      Load :  1.23  0.89  0.67       ║
╚══════════════════════════════════════╝
```

**使用率进度条规格**:
- 总长度: 12 字符
- 填充字符: `█` (U+2588)
- 空白字符: `░` (U+2591)
- 填充数 = round(usage / 100 * 12)

### 1.5 内存信息输出格式

```
╔══════════════════════════════════════╗
║        💾 Memory Information         ║
╠══════════════════════════════════════╣
║   Memory  :  ████████░░░░ 52.6%     ║
║            :  8.2 / 15.6 GiB        ║
║     Swap  :  █░░░░░░░░░░░ 12.5%     ║
║            :  0.5 / 4.0 GiB         ║
╚══════════════════════════════════════╝
```

### 1.6 磁盘信息输出格式

```
╔══════════════════════════════════════════════════════════╗
║                  💿 Disk Information                     ║
╠════════════╦══════╦══════╦══════╦════════╦═══════════════╣
║ Filesystem ║ Size ║ Used ║ Avail║  Use%  ║ Mounted on    ║
╠════════════╬══════╬══════╬══════╬════════╬═══════════════╣
║ /dev/sda1  ║  50G ║  23G ║  27G ║ ██ 46% ║ /             ║
║ /dev/sda2  ║ 200G ║ 180G ║  20G ║ ██ 90% ║ /data         ║
╚════════════╩══════╩══════╩══════╩════════╩═══════════════╝
```

**磁盘使用率的迷你进度条**: 2 个字符宽（`██`, `█░`, `░░`）

---

## 2. JSON 格式输出规格

### 2.1 全局 JSON 结构

```json
{
  "euler_sysmon": {
    "version": "1.0.0",
    "timestamp": "2026-04-06T10:00:00+08:00",
    "hostname": "openeuler-server",
    "data": {
      // 根据命令不同，包含不同的子对象
    }
  }
}
```

### 2.2 系统信息 JSON

```json
{
  "euler_sysmon": {
    "version": "1.0.0",
    "timestamp": "2026-04-06T10:00:00+08:00",
    "hostname": "openeuler-server",
    "data": {
      "sysinfo": {
        "hostname": "openeuler-server",
        "os": "openEuler 22.03 LTS",
        "kernel": "5.10.0-60.18.0.50.oe2203.x86_64",
        "arch": "x86_64",
        "boot_time": "2026-04-01T08:30:00",
        "uptime_seconds": 439800,
        "uptime_human": "5 days, 1 hour, 30 minutes",
        "logged_users": 3
      }
    }
  }
}
```

### 2.3 CPU 信息 JSON

```json
{
  "euler_sysmon": {
    "version": "1.0.0",
    "timestamp": "2026-04-06T10:00:00+08:00",
    "hostname": "openeuler-server",
    "data": {
      "cpu": {
        "model": "Intel(R) Xeon(R) CPU E5-2680 v4 @ 2.40GHz",
        "physical_cores": 14,
        "logical_cores": 28,
        "usage_percent": 23.5,
        "load_average": {
          "1min": 1.23,
          "5min": 0.89,
          "15min": 0.67
        }
      }
    }
  }
}
```

### 2.4 内存信息 JSON

```json
{
  "euler_sysmon": {
    "version": "1.0.0",
    "timestamp": "2026-04-06T10:00:00+08:00",
    "hostname": "openeuler-server",
    "data": {
      "memory": {
        "ram": {
          "total_bytes": 16742244352,
          "used_bytes": 8804682547,
          "available_bytes": 7937561805,
          "usage_percent": 52.6
        },
        "swap": {
          "total_bytes": 4294967296,
          "used_bytes": 536870912,
          "free_bytes": 3758096384,
          "usage_percent": 12.5,
          "enabled": true
        }
      }
    }
  }
}
```

### 2.5 磁盘信息 JSON

```json
{
  "euler_sysmon": {
    "version": "1.0.0",
    "timestamp": "2026-04-06T10:00:00+08:00",
    "hostname": "openeuler-server",
    "data": {
      "disk": {
        "filesystems": [
          {
            "device": "/dev/sda1",
            "mount_point": "/",
            "fs_type": "ext4",
            "total_bytes": 53687091200,
            "used_bytes": 24696061952,
            "available_bytes": 28991029248,
            "usage_percent": 46
          }
        ],
        "count": 1
      }
    }
  }
}
```

### 2.6 All 命令 JSON

当使用 `all` 命令时，`data` 对象包含所有四个子对象：
```json
{
  "euler_sysmon": {
    "version": "1.0.0",
    "timestamp": "...",
    "hostname": "...",
    "data": {
      "sysinfo": { ... },
      "cpu": { ... },
      "memory": { ... },
      "disk": { ... }
    }
  }
}
```

---

## 3. 输出规则汇总

| 规则 | Text 模式 | JSON 模式 |
|------|-----------|-----------|
| 颜色 | 支持（tty 下默认开启） | 不使用 |
| 编码 | UTF-8 | UTF-8 |
| 换行符 | `\n` (LF) | `\n` (LF) |
| 数字精度 | 1 位小数 | 原始精度或 1 位小数 |
| 空值处理 | 显示 `N/A` | 使用 `null` |
| 时间格式 | 人类可读 | ISO 8601 |
| 字节值 | 人类可读 (GiB) | 原始字节数 |
