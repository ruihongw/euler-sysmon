#!/bin/bash
##
# @brief  Utility functions shared across all modules
# @description Provides common helper functions for logging, formatting,
#              and data conversion used by all euler-sysmon modules.
##

# ============================================================================
# Logging Functions
# ============================================================================

##
# @brief  Log an error message to stderr
# @param  $1 Module name
# @param  $2 Error message
##
log_error() {
    local module="$1"
    local message="$2"
    echo "[ERROR] ${module}: ${message}" >&2
}

##
# @brief  Log a warning message to stderr
# @param  $1 Module name
# @param  $2 Warning message
##
log_warn() {
    local module="$1"
    local message="$2"
    echo "[WARN] ${module}: ${message}" >&2
}

# ============================================================================
# Data Conversion Functions
# ============================================================================

##
# @brief  Convert kilobytes to human-readable format with auto unit selection
# @param  $1 Value in KiB
# @return Prints formatted string (e.g., "15.6 GiB")
##
format_bytes_from_kib() {
    local kib="$1"

    if [[ -z "$kib" || "$kib" -le 0 ]] 2>/dev/null; then
        echo "N/A"
        return
    fi

    # Use awk for floating point arithmetic
    awk -v kib="$kib" 'BEGIN {
        if (kib < 1024) {
            printf "%.1f KiB\n", kib
        } else if (kib < 1048576) {
            printf "%.1f MiB\n", kib / 1024
        } else if (kib < 1073741824) {
            printf "%.1f GiB\n", kib / 1048576
        } else {
            printf "%.1f TiB\n", kib / 1073741824
        }
    }'
}

##
# @brief  Convert kilobytes to bytes
# @param  $1 Value in KiB
# @return Prints value in bytes
##
kib_to_bytes() {
    local kib="$1"
    awk -v kib="$kib" 'BEGIN { printf "%.0f\n", kib * 1024 }'
}

##
# @brief  Calculate percentage with 1 decimal place
# @param  $1 Numerator
# @param  $2 Denominator
# @return Prints percentage (e.g., "52.6")
##
calc_percentage() {
    local numerator="$1"
    local denominator="$2"

    if [[ "$denominator" -eq 0 ]] 2>/dev/null; then
        echo "0.0"
        return
    fi

    awk -v n="$numerator" -v d="$denominator" 'BEGIN {
        printf "%.1f\n", (n / d) * 100
    }'
}

# ============================================================================
# Progress Bar Functions
# ============================================================================

##
# @brief  Generate a progress bar string
# @param  $1 Percentage (0-100)
# @param  $2 Bar width (number of characters)
# @return Prints progress bar string (e.g., "██████░░░░░░")
##
make_progress_bar() {
    local percent="$1"
    local width="${2:-12}"
    local filled empty fill_count

    # Calculate filled portion
    fill_count=$(awk -v p="$percent" -v w="$width" 'BEGIN {
        fc = int(p / 100 * w + 0.5)
        if (fc > w) fc = w
        if (fc < 0) fc = 0
        print fc
    }')

    filled=""
    empty=""
    local i
    for ((i = 0; i < fill_count; i++)); do
        filled+="█"
    done
    for ((i = fill_count; i < width; i++)); do
        empty+="░"
    done

    echo "${filled}${empty}"
}

##
# @brief  Generate a mini progress bar (2 chars wide) for disk display
# @param  $1 Percentage (0-100)
# @return Prints 2-char progress bar
##
make_mini_bar() {
    local percent="$1"

    if [[ "$percent" -ge 50 ]]; then
        echo "██"
    elif [[ "$percent" -ge 1 ]]; then
        echo "█░"
    else
        echo "░░"
    fi
}

# ============================================================================
# Color Utility Functions
# ============================================================================

##
# @brief  Get color code based on usage percentage
# @param  $1 Percentage value
# @return Prints ANSI color code
##
get_usage_color() {
    local percent="$1"
    local int_percent

    # Convert to integer for comparison
    int_percent=$(awk -v p="$percent" 'BEGIN { printf "%d\n", p }')

    if [[ "$int_percent" -ge 80 ]]; then
        echo "${COLOR_DANGER:-}"
    elif [[ "$int_percent" -ge 60 ]]; then
        echo "${COLOR_WARN:-}"
    else
        echo "${COLOR_NORMAL:-}"
    fi
}

# ============================================================================
# JSON Utility Functions
# ============================================================================

##
# @brief  Escape a string for use in JSON
# @param  $1 String to escape
# @return Prints escaped string (without surrounding quotes)
##
json_escape() {
    local str="$1"
    str="${str//\\/\\\\}"     # Escape backslashes
    str="${str//\"/\\\"}"     # Escape double quotes
    str="${str//$'\n'/\\n}"   # Escape newlines
    str="${str//$'\t'/\\t}"   # Escape tabs
    echo "$str"
}

##
# @brief  Initialize utils module
# @return 0 on success
##
utils_init() {
    return 0
}
