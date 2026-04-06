#!/bin/bash
##
# @brief  Output formatter module
# @description Handles text formatting, color management, and box drawing
#              for the text output mode. Respects --no-color and NO_COLOR settings.
##

# ============================================================================
# Color Constants (set during init)
# ============================================================================

COLOR_TITLE=""
COLOR_LABEL=""
COLOR_NORMAL=""
COLOR_WARN=""
COLOR_DANGER=""
COLOR_DIM=""
COLOR_RESET=""

# ============================================================================
# Formatter Functions
# ============================================================================

##
# @brief  Initialize the formatter with color settings
# @param  $1 "true" to enable colors, "false" to disable
##
formatter_init() {
    local use_color="${1:-true}"

    if [[ "$use_color" == "true" ]]; then
        COLOR_TITLE=$'\033[1;36m'    # Bold Cyan
        COLOR_LABEL=$'\033[0;37m'    # Light Gray
        COLOR_NORMAL=$'\033[0;32m'   # Green
        COLOR_WARN=$'\033[0;33m'     # Yellow
        COLOR_DANGER=$'\033[0;31m'   # Red
        COLOR_DIM=$'\033[0;90m'      # Dark Gray
        COLOR_RESET=$'\033[0m'       # Reset
    else
        COLOR_TITLE=""
        COLOR_LABEL=""
        COLOR_NORMAL=""
        COLOR_WARN=""
        COLOR_DANGER=""
        COLOR_DIM=""
        COLOR_RESET=""
    fi
}

##
# @brief  Print a box header with title
# @param  $1 Title text (including emoji)
# @param  $2 Box width (default: 40)
##
print_box_header() {
    local title="$1"
    local width="${2:-40}"
    local border_char="═"
    local border=""
    local i

    for ((i = 0; i < width - 2; i++)); do
        border+="${border_char}"
    done

    # Calculate padding for centered title
    local title_len=${#title}
    local padding=$(( (width - 2 - title_len) / 2 ))
    local pad_left=""
    local pad_right=""

    for ((i = 0; i < padding; i++)); do
        pad_left+=" "
    done

    # Right padding to fill remaining space
    local right_pad=$(( width - 2 - padding - title_len ))
    for ((i = 0; i < right_pad; i++)); do
        pad_right+=" "
    done

    echo "${COLOR_DIM}╔${border}╗${COLOR_RESET}"
    echo "${COLOR_DIM}║${COLOR_RESET}${COLOR_TITLE}${pad_left}${title}${pad_right}${COLOR_RESET}${COLOR_DIM}║${COLOR_RESET}"
    echo "${COLOR_DIM}╠${border}╣${COLOR_RESET}"
}

##
# @brief  Print a box row with label and value
# @param  $1 Label text (right-aligned)
# @param  $2 Value text
# @param  $3 Box width (default: 40)
# @param  $4 Optional color override for value
##
print_box_row() {
    local label="$1"
    local value="$2"
    local width="${3:-40}"
    local value_color="${4:-${COLOR_NORMAL}}"

    # Label width: 10 chars, right-aligned
    local label_width=10
    local formatted_label
    formatted_label=$(printf "%${label_width}s" "$label")

    # Calculate content and padding
    local content="${formatted_label} :  ${value}"
    local content_len=${#content}
    local padding=$(( width - 2 - content_len ))

    # Ensure minimum padding
    if [[ "$padding" -lt 0 ]]; then
        padding=0
    fi

    local pad=""
    local i
    for ((i = 0; i < padding; i++)); do
        pad+=" "
    done

    echo "${COLOR_DIM}║${COLOR_RESET}  ${COLOR_LABEL}${formatted_label}${COLOR_RESET} :  ${value_color}${value}${COLOR_RESET}${pad}${COLOR_DIM}║${COLOR_RESET}"
}

##
# @brief  Print a box footer
# @param  $1 Box width (default: 40)
##
print_box_footer() {
    local width="${1:-40}"
    local border=""
    local i

    for ((i = 0; i < width - 2; i++)); do
        border+="═"
    done

    echo "${COLOR_DIM}╚${border}╝${COLOR_RESET}"
}

##
# @brief  Print a box row with a progress bar
# @param  $1 Label text
# @param  $2 Progress bar string
# @param  $3 Percentage text
# @param  $4 Box width
# @param  $5 Color for the progress bar
##
print_progress_row() {
    local label="$1"
    local bar="$2"
    local pct_text="$3"
    local width="${4:-40}"
    local color="${5:-${COLOR_NORMAL}}"

    local label_width=10
    local formatted_label
    formatted_label=$(printf "%${label_width}s" "$label")

    local content="${formatted_label} :  ${bar} ${pct_text}"
    local content_len=${#content}
    local padding=$(( width - 2 - content_len ))

    if [[ "$padding" -lt 0 ]]; then
        padding=0
    fi

    local pad=""
    local i
    for ((i = 0; i < padding; i++)); do
        pad+=" "
    done

    echo "${COLOR_DIM}║${COLOR_RESET}  ${COLOR_LABEL}${formatted_label}${COLOR_RESET} :  ${color}${bar}${COLOR_RESET} ${color}${pct_text}${COLOR_RESET}${pad}${COLOR_DIM}║${COLOR_RESET}"
}

##
# @brief  Print a detail row (indented, no label)
# @param  $1 Detail text
# @param  $2 Box width
##
print_detail_row() {
    local detail="$1"
    local width="${2:-40}"

    local label_width=10
    local padding_left=""
    local i
    for ((i = 0; i < label_width; i++)); do
        padding_left+=" "
    done

    local content="${padding_left} :  ${detail}"
    local content_len=${#content}
    local padding=$(( width - 2 - content_len ))

    if [[ "$padding" -lt 0 ]]; then
        padding=0
    fi

    local pad=""
    for ((i = 0; i < padding; i++)); do
        pad+=" "
    done

    echo "${COLOR_DIM}║${COLOR_RESET}  ${padding_left} :  ${COLOR_NORMAL}${detail}${COLOR_RESET}${pad}${COLOR_DIM}║${COLOR_RESET}"
}
