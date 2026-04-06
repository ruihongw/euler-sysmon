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
and disk information in both human-readable text and JSON formats.

Features:
- System information (OS, kernel, architecture, uptime)
- CPU monitoring (model, cores, usage percentage, load averages)
- Memory status (RAM and Swap usage with visual progress bars)
- Disk usage (filtered real filesystems with color-coded warnings)
- JSON output for scripting and automation
- Watch mode for real-time monitoring

%prep
%setup -q

%build
# No build step needed for shell scripts

%install
make install DESTDIR=%{buildroot} PREFIX=%{_prefix} LIBDIR=%{_libdir} SYSCONFDIR=%{_sysconfdir}

%files
%license LICENSE
%doc README.md
%{_bindir}/euler-sysmon
%dir %{_libdir}/euler-sysmon
%{_libdir}/euler-sysmon/utils.sh
%{_libdir}/euler-sysmon/formatter.sh
%{_libdir}/euler-sysmon/sysinfo.sh
%{_libdir}/euler-sysmon/cpu.sh
%{_libdir}/euler-sysmon/memory.sh
%{_libdir}/euler-sysmon/disk.sh
%config(noreplace) %{_sysconfdir}/euler-sysmon/config
%{_mandir}/man1/euler-sysmon.1*

%changelog
* Sun Apr 06 2026 SDD Demo <sdd@example.com> - 1.0.0-1
- Initial release
- System info, CPU, memory, disk monitoring modules
- Text and JSON output formats
- Watch mode with configurable interval
- Color-coded usage warnings
- openEuler 22.03+ compatible
