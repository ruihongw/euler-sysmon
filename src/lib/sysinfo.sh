#!/bin/bash
##
# @brief  System information module
# @description Collects and displays basic system information including
#              hostname, OS, kernel, architecture, uptime, and user count.
#              Data sources defined in functional-spec.md section 2.1.
##

# ============================================================================
# Data Collection Functions
# ============================================================================

##
# @brief  Get the hostname
# @return Prints hostname string
##
sysinfo_get_hostname() {
    hostname 2>/dev/null || echo "unknown"
}

##
# @brief  Get the OS name from /etc/os-release
# @return Prints OS pretty name, falls back to uname -o
##
sysinfo_get_os() {
    if [[ -f /etc/os-release ]]; then
        # shellcheck source=/dev/null
        source /etc/os-release 2>/dev/null
        echo "${PRETTY_NAME:-Unknown OS}"
    elif [[ -f /etc/system-release ]]; then
        cat /etc/system-release
    else
        uname -o 2>/dev/null || echo "Unknown OS"
    fi
}

##
# @brief  Get the kernel version
# @return Prints kernel version string
##
sysinfo_get_kernel() {
    uname -r 2>/dev/null || echo "Unknown"
}

##
# @brief  Get the system architecture
# @return Prints architecture string
##
sysinfo_get_arch() {
    uname -m 2>/dev/null || echo "Unknown"
}

##
# @brief  Get the system boot time
# @return Prints boot time in ISO 8601 format
##
sysinfo_get_boot_time() {
    if uptime -s &>/dev/null; then
        uptime -s 2>/dev/null
    elif [[ -f /proc/uptime ]]; then
        # Calculate from /proc/uptime
        local uptime_secs
        uptime_secs=$(awk '{printf "%d", $1}' /proc/uptime)
        local boot_epoch=$(( $(date +%s) - uptime_secs ))
        date -d "@${boot_epoch}" '+%Y-%m-%d %H:%M:%S' 2>/dev/null || echo "N/A"
    else
        echo "N/A"
    fi
}

##
# @brief  Get human-readable uptime
# @return Prints uptime string
##
sysinfo_get_uptime() {
    if uptime -p &>/dev/null; then
        uptime -p 2>/dev/null
    elif [[ -f /proc/uptime ]]; then
        local total_secs
        total_secs=$(awk '{printf "%d", $1}' /proc/uptime)
        local days=$(( total_secs / 86400 ))
        local hours=$(( (total_secs % 86400) / 3600 ))
        local mins=$(( (total_secs % 3600) / 60 ))

        if [[ "$days" -gt 0 ]]; then
            echo "up ${days} days, ${hours}:$(printf '%02d' "$mins")"
        else
            echo "up ${hours}:$(printf '%02d' "$mins")"
        fi
    else
        echo "N/A"
    fi
}

##
# @brief  Get uptime in seconds
# @return Prints uptime in seconds
##
sysinfo_get_uptime_seconds() {
    if [[ -f /proc/uptime ]]; then
        awk '{printf "%d", $1}' /proc/uptime
    else
        echo "0"
    fi
}

##
# @brief  Get the number of logged-in users
# @return Prints user count
##
sysinfo_get_users() {
    if command -v who &>/dev/null; then
        who 2>/dev/null | wc -l | tr -d ' '
    else
        echo "N/A"
    fi
}

# ============================================================================
# Display Functions
# ============================================================================

##
# @brief  Display system information in text format
# @return Prints formatted system info to stdout
##
sysinfo_display_text() {
    local host os kernel arch boot_time uptime_str users
    host="$(sysinfo_get_hostname)"
    os="$(sysinfo_get_os)"
    kernel="$(sysinfo_get_kernel)"
    arch="$(sysinfo_get_arch)"
    boot_time="$(sysinfo_get_boot_time)"
    uptime_str="$(sysinfo_get_uptime)"
    users="$(sysinfo_get_users)"

    local width=42

    print_box_header "⚙ System Information" "$width"
    print_box_row "Hostname" "$host" "$width"
    print_box_row "OS" "$os" "$width"
    print_box_row "Kernel" "$kernel" "$width"
    print_box_row "Arch" "$arch" "$width"
    print_box_row "Boot At" "$boot_time" "$width"
    print_box_row "Uptime" "$uptime_str" "$width"
    print_box_row "Users" "$users" "$width"
    print_box_footer "$width"
}

##
# @brief  Collect system information as JSON
# @return Prints JSON object for sysinfo data
##
sysinfo_collect_json() {
    local host os kernel arch boot_time uptime_secs uptime_str users

    host="$(json_escape "$(sysinfo_get_hostname)")"
    os="$(json_escape "$(sysinfo_get_os)")"
    kernel="$(json_escape "$(sysinfo_get_kernel)")"
    arch="$(json_escape "$(sysinfo_get_arch)")"
    boot_time="$(sysinfo_get_boot_time)"
    uptime_secs="$(sysinfo_get_uptime_seconds)"
    uptime_str="$(json_escape "$(sysinfo_get_uptime)")"
    users="$(sysinfo_get_users)"

    # Handle N/A for users in JSON -> null
    local users_json
    if [[ "$users" == "N/A" ]]; then
        users_json="null"
    else
        users_json="$users"
    fi

    cat << EOF
{
        "hostname": "${host}",
        "os": "${os}",
        "kernel": "${kernel}",
        "arch": "${arch}",
        "boot_time": "${boot_time}",
        "uptime_seconds": ${uptime_secs},
        "uptime_human": "${uptime_str}",
        "logged_users": ${users_json}
      }
EOF
}

##
# @brief  Initialize sysinfo module
# @return 0 on success
##
sysinfo_init() {
    return 0
}
