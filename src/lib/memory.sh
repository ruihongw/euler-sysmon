#!/bin/bash
##
# @brief  Memory information module
# @description Collects and displays memory and swap usage information.
#              Data sources defined in functional-spec.md section 2.3.
##

# ============================================================================
# Data Collection Functions
# ============================================================================

##
# @brief  Read a value from /proc/meminfo
# @param  $1 Field name (e.g., "MemTotal")
# @return Prints value in KiB
##
memory_read_field() {
    local field="$1"
    if [[ -f /proc/meminfo ]]; then
        grep "^${field}:" /proc/meminfo 2>/dev/null | awk '{print $2}'
    else
        echo "0"
    fi
}

##
# @brief  Get total RAM in KiB
# @return Prints total RAM value
##
memory_get_total() {
    memory_read_field "MemTotal"
}

##
# @brief  Get available RAM in KiB
# @return Prints available RAM value, with fallback for old kernels
##
memory_get_available() {
    local available
    available=$(memory_read_field "MemAvailable")

    if [[ -z "$available" || "$available" == "0" ]]; then
        # Fallback for old kernels: MemFree + Buffers + Cached
        local mem_free buffers cached
        mem_free=$(memory_read_field "MemFree")
        buffers=$(memory_read_field "Buffers")
        cached=$(memory_read_field "Cached")
        available=$(( mem_free + buffers + cached ))
    fi

    echo "$available"
}

##
# @brief  Get swap total in KiB
# @return Prints swap total value
##
memory_get_swap_total() {
    memory_read_field "SwapTotal"
}

##
# @brief  Get swap free in KiB
# @return Prints swap free value
##
memory_get_swap_free() {
    memory_read_field "SwapFree"
}

# ============================================================================
# Display Functions
# ============================================================================

##
# @brief  Display memory information in text format
# @return Prints formatted memory info to stdout
##
memory_display_text() {
    local total available swap_total swap_free
    total=$(memory_get_total)
    available=$(memory_get_available)
    swap_total=$(memory_get_swap_total)
    swap_free=$(memory_get_swap_free)

    # Validate data
    if [[ -z "$total" || "$total" -le 0 ]] 2>/dev/null; then
        log_error "memory" "Failed to read memory information."
        return 5
    fi

    local used=$(( total - available ))
    local usage_pct
    usage_pct=$(calc_percentage "$used" "$total")

    local total_human used_human
    total_human=$(format_bytes_from_kib "$total")
    used_human=$(format_bytes_from_kib "$used")

    local width=42

    print_box_header "💾 Memory Information" "$width"

    # Memory progress bar
    local mem_bar mem_color
    mem_bar=$(make_progress_bar "$usage_pct" 12)
    mem_color=$(get_usage_color "$usage_pct")
    print_progress_row "Memory" "$mem_bar" "${usage_pct}%" "$width" "$mem_color"
    print_detail_row "${used_human} / ${total_human}" "$width"

    # Swap information
    if [[ -n "$swap_total" && "$swap_total" -gt 0 ]] 2>/dev/null; then
        local swap_used=$(( swap_total - swap_free ))
        local swap_pct
        swap_pct=$(calc_percentage "$swap_used" "$swap_total")

        local swap_total_human swap_used_human
        swap_total_human=$(format_bytes_from_kib "$swap_total")
        swap_used_human=$(format_bytes_from_kib "$swap_used")

        local swap_bar swap_color
        swap_bar=$(make_progress_bar "$swap_pct" 12)
        swap_color=$(get_usage_color "$swap_pct")
        print_progress_row "Swap" "$swap_bar" "${swap_pct}%" "$width" "$swap_color"
        print_detail_row "${swap_used_human} / ${swap_total_human}" "$width"
    else
        print_box_row "Swap" "disabled" "$width"
    fi

    print_box_footer "$width"
}

##
# @brief  Collect memory information as JSON
# @return Prints JSON object for memory data
##
memory_collect_json() {
    local total available swap_total swap_free
    total=$(memory_get_total)
    available=$(memory_get_available)
    swap_total=$(memory_get_swap_total)
    swap_free=$(memory_get_swap_free)

    # Calculate derived values
    local used=0 usage_pct="0.0"
    if [[ -n "$total" && "$total" -gt 0 ]] 2>/dev/null; then
        used=$(( total - available ))
        usage_pct=$(calc_percentage "$used" "$total")
    fi

    # Convert to bytes
    local total_bytes used_bytes available_bytes
    total_bytes=$(kib_to_bytes "$total")
    used_bytes=$(kib_to_bytes "$used")
    available_bytes=$(kib_to_bytes "$available")

    # Swap calculations
    local swap_used=0 swap_pct="0.0" swap_enabled="false"
    local swap_total_bytes="0" swap_used_bytes="0" swap_free_bytes="0"

    if [[ -n "$swap_total" && "$swap_total" -gt 0 ]] 2>/dev/null; then
        swap_enabled="true"
        swap_used=$(( swap_total - swap_free ))
        swap_pct=$(calc_percentage "$swap_used" "$swap_total")
        swap_total_bytes=$(kib_to_bytes "$swap_total")
        swap_used_bytes=$(kib_to_bytes "$swap_used")
        swap_free_bytes=$(kib_to_bytes "$swap_free")
    fi

    cat << EOF
{
        "ram": {
          "total_bytes": ${total_bytes},
          "used_bytes": ${used_bytes},
          "available_bytes": ${available_bytes},
          "usage_percent": ${usage_pct}
        },
        "swap": {
          "total_bytes": ${swap_total_bytes},
          "used_bytes": ${swap_used_bytes},
          "free_bytes": ${swap_free_bytes},
          "usage_percent": ${swap_pct},
          "enabled": ${swap_enabled}
        }
      }
EOF
}

##
# @brief  Initialize memory module
# @return 0 on success
##
memory_init() {
    if [[ ! -f /proc/meminfo ]]; then
        log_warn "memory" "/proc/meminfo not found. Memory data may be unavailable."
    fi
    return 0
}
