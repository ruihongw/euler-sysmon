# euler-sysmon

**A lightweight system monitoring CLI tool for openEuler**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform: openEuler](https://img.shields.io/badge/Platform-openEuler%2022.03+-brightgreen.svg)](https://www.openeuler.org/)
[![Shell: Bash](https://img.shields.io/badge/Shell-Bash%204.0+-yellow.svg)](https://www.gnu.org/software/bash/)

## Overview

`euler-sysmon` is a zero-dependency, lightweight system monitoring command-line tool designed specifically for openEuler. It provides instant access to system, CPU, memory, and disk information with beautiful terminal output and machine-readable JSON support.

### ✨ Features

- **🖥 System Info** — OS, kernel, architecture, uptime, logged users
- **⚡ CPU Monitoring** — Model, core count, real-time usage, load averages  
- **💾 Memory Status** — RAM & Swap with visual progress bars
- **💿 Disk Usage** — Filtered real filesystems with color-coded warnings
- **📊 Dual Format** — Human-readable text and JSON output
- **🔄 Watch Mode** — Real-time monitoring with configurable interval
- **🎨 Color Coded** — Green/Yellow/Red usage indicators
- **📦 Zero Dependencies** — Uses only standard Linux tools

## Quick Start

```bash
# Show all system information
euler-sysmon

# Show specific modules
euler-sysmon cpu
euler-sysmon memory
euler-sysmon disk

# JSON output for scripting
euler-sysmon -f json | jq '.'

# Real-time monitoring
euler-sysmon --watch 5
```

## Installation

### From Source

```bash
git clone https://gitee.com/openeuler/euler-sysmon.git
cd euler-sysmon
sudo make install
```

### RPM Package

```bash
make dist
make rpm
sudo rpm -ivh ~/rpmbuild/RPMS/noarch/euler-sysmon-1.0.0-1.*.noarch.rpm
```

### Uninstall

```bash
sudo make uninstall
# or
sudo rpm -e euler-sysmon
```

## Usage

```
euler-sysmon [COMMAND] [OPTIONS]

Commands:
    all                 Show all system information (default)
    sysinfo (sys,info)  Show basic system information
    cpu                 Show CPU information
    memory (mem)        Show memory information
    disk (df)           Show disk information
    version (ver)       Show version information
    help                Show this help message

Options:
    -f, --format <text|json>    Output format (default: text)
    -w, --watch [seconds]       Watch mode (default: 2s)
    -n, --no-color              Disable colored output
    -h, --help                  Show help message
    -v, --version               Show version info
```

## Output Examples

### Text Mode

```
╔════════════════════════════════════════╗
║        ⚙ System Information           ║
╠════════════════════════════════════════╣
║  Hostname :  openeuler-server         ║
║        OS :  openEuler 22.03 LTS      ║
║    Kernel :  5.10.0-60.18.0.50        ║
║      Arch :  x86_64                   ║
╚════════════════════════════════════════╝

╔════════════════════════════════════════╗
║          🖥 CPU Information            ║
╠════════════════════════════════════════╣
║     Model :  Intel Xeon E5-2680 v4    ║
║     Cores :  14 physical, 28 logical  ║
║     Usage :  ██████░░░░░░ 23.5%       ║
║      Load :  1.23  0.89  0.67         ║
╚════════════════════════════════════════╝
```

### JSON Mode

```bash
euler-sysmon -f json cpu | jq '.'
```

```json
{
  "euler_sysmon": {
    "version": "1.0.0",
    "timestamp": "2026-04-06T10:00:00+08:00",
    "data": {
      "cpu": {
        "model": "Intel(R) Xeon(R) CPU E5-2680 v4",
        "physical_cores": 14,
        "logical_cores": 28,
        "usage_percent": 23.5,
        "load_average": { "1min": 1.23, "5min": 0.89, "15min": 0.67 }
      }
    }
  }
}
```

## Development

### Project Structure

```
euler-sysmon/
├── specs/                    # SDD Specification Documents
│   ├── constitution.md       # Project constitution (coding standards)
│   ├── functional-spec.md    # Functional specification
│   ├── cli-spec.md           # CLI interface specification
│   ├── output-spec.md        # Output format specification
│   └── packaging-spec.md     # RPM packaging specification
├── src/
│   ├── euler-sysmon.sh       # Main entry point
│   ├── lib/
│   │   ├── utils.sh          # Shared utilities
│   │   ├── formatter.sh      # Output formatting
│   │   ├── sysinfo.sh        # System info module
│   │   ├── cpu.sh            # CPU module
│   │   ├── memory.sh         # Memory module
│   │   └── disk.sh           # Disk module
│   └── config/
│       └── default.conf      # Default configuration
├── tests/
│   └── run_all_tests.sh      # Test suite
├── packaging/
│   ├── euler-sysmon.spec     # RPM spec file
│   └── euler-sysmon.1        # Man page
├── Makefile
├── LICENSE
└── README.md
```

### Running Tests

```bash
make test
```

### Linting

```bash
make lint
```

## Built with Spec Driven Development (SDD)

This project was developed using the **Spec Driven Development** methodology, where comprehensive specifications are written *before* any code. All implementation strictly follows the specs in the `specs/` directory.

## License

MIT License - see [LICENSE](LICENSE) for details.

## Contributing

1. Fork the repository
2. Read the specification documents in `specs/`
3. Create a feature branch
4. Ensure all tests pass (`make test`)
5. Ensure ShellCheck passes (`make lint`)
6. Submit a pull request

---

*Built with ❤️ for the openEuler community*
