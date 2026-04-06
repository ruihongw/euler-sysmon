#!/bin/bash
##
# @brief  Disk information module
# @description Collects and displays disk usage information for real
#              filesystems. Excludes virtual filesystems (tmpfs, devtmpfs, etc).
#              Data sources defined in functional-spec.md section 2.4.
##

# ============================================================================
# Data Collection Functions
# ============================================================================

##
# @brief  Get filtered disk usage data
# @return Prints df output for real filesystems only
##
disk_get_data() {
    # Get df output, excluding virtual filesystems
    # -P ensures POSIX output format (no line wrapping)
    df -hP 2>/dev/null | awk 'NR>1 {
        # Filter out virtual filesystems
        fs = $1
        mount = $NF

        # Skip virtual filesystems
        if (fs ~ /^(tmpfs|devtmpfs|overlay|shm|none|udev|cgroup|proc|sysfs)$/) next
        if (fs ~ /^\/dev\/loop/) next
        if (mount ~ /^\/snap\//) next
        if (mount ~ /^\/sys\//) next
        if (mount ~ /^\/proc\//) next
        if (mount ~ /^\/run\//) next

        print $0
    }' | sort -k6
}

##
# @brief  Get filesystem type for a device
# @param  $1 Device path
# @return Prints filesystem type
##
disk_get_fstype() {
    local device="$1"
    if command -v findmnt &>/dev/null; then
        findmnt -n -o FSTYPE "$device" 2>/dev/null | head -1
    elif [[ -f /proc/mounts ]]; then
        grep "^${device} " /proc/mounts 2>/dev/null | awk '{print $3}' | head -1
    else
        echo "unknown"
    fi
}

# ============================================================================
# Display Functions
# ============================================================================

##
# @brief  Display disk information in text format
# @return Prints formatted disk info table to stdout
##
disk_display_text() {
    local disk_data
    disk_data="$(disk_get_data)"

    if [[ -z "$disk_data" ]]; then
        local width=42
        print_box_header "💿 Disk Information" "$width"
        print_box_row "" "No physical filesystems detected" "$width"
        print_box_footer "$width"
        return
    fi

    # Calculate column widths for alignment
    local width=60

    print_box_header "💿 Disk Information" "$width"

    # Print table header
    printf "${COLOR_DIM}║${COLOR_RESET} ${COLOR_LABEL}%-12s %-6s %-6s %-6s %-7s %-12s${COLOR_RESET} ${COLOR_DIM}║${COLOR_RESET}\n" \
        "Filesystem" "Size" "Used" "Avail" "Use%" "Mounted on"

    # Print separator
    local sep=""
    local i
    for ((i = 0; i < width - 2; i++)); do
        sep+="─"
    done
    echo "${COLOR_DIM}║${sep}║${COLOR_RESET}"

    # Print each filesystem
    while IFS= read -r line; do
        local fs size used avail pct mount
        fs=$(echo "$line" | awk '{print $1}')
        size=$(echo "$line" | awk '{print $2}')
        used=$(echo "$line" | awk '{print $3}')
        avail=$(echo "$line" | awk '{print $4}')
        pct=$(echo "$line" | awk '{print $5}' | tr -d '%')
        mount=$(echo "$line" | awk '{print $6}')

        # Truncate filesystem name if too long
        if [[ ${#fs} -gt 12 ]]; then
            fs="${fs:0:11}…"
        fi

        # Truncate mount point if too long
        if [[ ${#mount} -gt 12 ]]; then
            mount="${mount:0:11}…"
        fi

        # Get color based on usage
        local color
        color=$(get_usage_color "$pct")

        # Mini progress bar
        local mini_bar
        mini_bar=$(make_mini_bar "$pct")

        printf "${COLOR_DIM}║${COLOR_RESET} %-12s %6s %6s %6s ${color}%s %3s%%${COLOR_RESET} %-12s ${COLOR_DIM}║${COLOR_RESET}\n" \
            "$fs" "$size" "$used" "$avail" "$mini_bar" "$pct" "$mount"

    done <<< "$disk_data"

    print_box_footer "$width"
}

##
# @brief  Collect disk information as JSON
# @return Prints JSON object for disk data
##
disk_collect_json() {
    local disk_data
    disk_data="$(disk_get_data)"

    local fs_json=""
    local count=0
    local first=true

    if [[ -n "$disk_data" ]]; then
        while IFS= read -r line; do
            local fs size_raw used_raw avail_raw pct mount fs_type
            fs=$(echo "$line" | awk '{print $1}')
            mount=$(echo "$line" | awk '{print $6}')
            pct=$(echo "$line" | awk '{print $5}' | tr -d '%')

            # Get raw byte values using df -B1
            local raw_data
            raw_data=$(df -B1 "$mount" 2>/dev/null | awk 'NR==2 {print $2, $3, $4}')
            local total_bytes used_bytes avail_bytes
            total_bytes=$(echo "$raw_data" | awk '{print $1}')
            used_bytes=$(echo "$raw_data" | awk '{print $2}')
            avail_bytes=$(echo "$raw_data" | awk '{print $3}')

            # Get filesystem type
            fs_type=$(disk_get_fstype "$fs")

            # Handle defaults
            total_bytes="${total_bytes:-0}"
            used_bytes="${used_bytes:-0}"
            avail_bytes="${avail_bytes:-0}"
            fs_type="${fs_type:-unknown}"

            if [[ "$first" == true ]]; then
                first=false
            else
                fs_json+=","
            fi

            fs_json+="
          {
            \"device\": \"$(json_escape "$fs")\",
            \"mount_point\": \"$(json_escape "$mount")\",
            \"fs_type\": \"$(json_escape "$fs_type")\",
            \"total_bytes\": ${total_bytes},
            \"used_bytes\": ${used_bytes},
            \"available_bytes\": ${avail_bytes},
            \"usage_percent\": ${pct}
          }"
            count=$((count + 1))
        done <<< "$disk_data"
    fi

    cat << EOF
{
        "filesystems": [${fs_json}
        ],
        "count": ${count}
      }
EOF
}

##
# @brief  Initialize disk module
# @return 0 on success, warns if df unavailable
##
disk_init() {
    if ! command -v df &>/dev/null; then
        log_error "disk" "Command 'df' not found."
        return 4
    fi
    return 0
}
