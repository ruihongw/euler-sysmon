# euler-sysmon RPM 打包规格说明书 (Packaging Specification)

> **SDD 阶段**: Phase 2 - Specify
> **文档编号**: SPEC-PKG-001
> **版本**: 1.0.0
> **状态**: DRAFT → REVIEWED → APPROVED

---

## 1. RPM 包元数据

| 字段 | 值 |
|------|-----|
| Name | euler-sysmon |
| Version | 1.0.0 |
| Release | 1 |
| Summary | A lightweight system monitoring CLI tool for openEuler |
| License | MIT |
| Group | Applications/System |
| URL | https://gitee.com/openeuler/euler-sysmon |
| Source0 | %{name}-%{version}.tar.gz |
| BuildArch | noarch |
| Requires | bash >= 4.0 |
| BuildRequires | (无 — 纯 shell 脚本) |

---

## 2. 文件安装路径

| 文件 | 安装路径 | 权限 |
|------|----------|------|
| euler-sysmon.sh (主脚本) | `/usr/bin/euler-sysmon` | 0755 |
| lib/*.sh (模块库) | `/usr/lib/euler-sysmon/` | 0644 |
| default.conf (默认配置) | `/etc/euler-sysmon/config` | 0644 (noreplace) |
| euler-sysmon.1 (man page) | `/usr/share/man/man1/euler-sysmon.1.gz` | 0644 |
| LICENSE | `/usr/share/licenses/euler-sysmon/LICENSE` | 0644 |
| README.md | `/usr/share/doc/euler-sysmon/README.md` | 0644 |

---

## 3. RPM SPEC 文件结构

```spec
Name:           euler-sysmon
Version:        1.0.0
Release:        1%{?dist}
Summary:        A lightweight system monitoring CLI tool for openEuler

License:        MIT
URL:            https://gitee.com/openeuler/euler-sysmon
Source0:        %{name}-%{version}.tar.gz

BuildArch:      noarch
Requires:       bash >= 4.0

%description
euler-sysmon is a lightweight, zero-dependency system monitoring command-line
tool designed for openEuler. It provides quick access to system, CPU, memory,
and disk information in both human-readable and JSON formats.

%prep
%setup -q

%build
# No build step needed for shell scripts

%install
make install DESTDIR=%{buildroot}

%files
%license LICENSE
%doc README.md
%{_bindir}/euler-sysmon
%dir %{_libdir}/euler-sysmon
%{_libdir}/euler-sysmon/*.sh
%config(noreplace) %{_sysconfdir}/euler-sysmon/config
%{_mandir}/man1/euler-sysmon.1*

%changelog
* Sun Apr 06 2026 SDD Demo <sdd@example.com> - 1.0.0-1
- Initial release
- System info, CPU, memory, disk monitoring
- Text and JSON output formats
- Watch mode support
```

---

## 4. Makefile 规格

Makefile 必须支持以下目标：

| 目标 | 描述 |
|------|------|
| `install` | 安装所有文件到 DESTDIR |
| `uninstall` | 卸载所有文件 |
| `test` | 运行测试套件 |
| `lint` | 运行 ShellCheck |
| `dist` | 创建源码 tarball |
| `rpm` | 构建 RPM 包 |
| `clean` | 清理构建产物 |

**install 目标的安装逻辑**:
```makefile
PREFIX ?= /usr
SYSCONFDIR ?= /etc
DESTDIR ?=

install:
	install -Dm755 src/euler-sysmon.sh $(DESTDIR)$(PREFIX)/bin/euler-sysmon
	install -Dm644 src/lib/*.sh -t $(DESTDIR)$(PREFIX)/lib/euler-sysmon/
	install -Dm644 src/config/default.conf $(DESTDIR)$(SYSCONFDIR)/euler-sysmon/config
	install -Dm644 packaging/euler-sysmon.1 $(DESTDIR)$(PREFIX)/share/man/man1/euler-sysmon.1
	install -Dm644 LICENSE $(DESTDIR)$(PREFIX)/share/licenses/euler-sysmon/LICENSE
	install -Dm644 README.md $(DESTDIR)$(PREFIX)/share/doc/euler-sysmon/README.md
```

---

## 5. 源码 Tarball 结构

```
euler-sysmon-1.0.0/
├── src/
│   ├── euler-sysmon.sh
│   ├── lib/
│   │   ├── sysinfo.sh
│   │   ├── cpu.sh
│   │   ├── memory.sh
│   │   ├── disk.sh
│   │   ├── formatter.sh
│   │   └── utils.sh
│   └── config/
│       └── default.conf
├── packaging/
│   └── euler-sysmon.1
├── Makefile
├── LICENSE
└── README.md
```

---

## 6. 验收标准

- [ ] `rpmbuild -ba euler-sysmon.spec` 成功构建
- [ ] 安装后 `euler-sysmon` 可直接执行
- [ ] `euler-sysmon --version` 显示正确版本
- [ ] `rpm -qi euler-sysmon` 显示正确元信息
- [ ] `man euler-sysmon` 显示手册页
- [ ] `rpm -e euler-sysmon` 干净卸载
