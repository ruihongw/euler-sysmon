#!/bin/bash
##
# @brief  CPU information module
# @description Collects and displays CPU information including model,
#              core counts, usage percentage, and load averages.
#              Data sources defined in functional-spec.md section 2.2.
##

# ============================================================================
# Data Collection Functions
# ============================================================================

##
# @brief  Get CPU model name
# @return Prints CPU model string
##
cpu_get_model() {
    if [[ -f /proc/cpuinfo ]]; then
        local model
        model=$(grep -m1 'model name' /proc/cpuinfo 2>/dev/null | cut -d: -f2 | sed 's/^ *//')
        echo "${model:-Unknown}"
    else
        echo "Unknown"
    fi
}

##
# @brief  Get physical core count
# @return Prints physical core count
##
cpu_get_physical_cores() {
    if [[ -f /proc/cpuinfo ]]; then
        # Count unique physical core IDs across all sockets
        local cores
        cores=$(grep 'core id' /proc/cpuinfo 2>/dev/null | sort -u | wc -l | tr -d ' ')
        if [[ "$cores" -eq 0 ]]; then
            # Fallback: count processor entries
            cores=$(grep -c '^processor' /proc/cpuinfo 2>/dev/null || echo "1")
        fi
        echo "$cores"
    else
        nproc 2>/dev/null || echo "1"
    fi
}

##
# @brief  Get logical core count
# @return Prints logical core count
##
cpu_get_logical_cores() {
    nproc 2>/dev/null || grep -c '^processor' /proc/cpuinfo 2>/dev/null || echo "1"
}

##
# @brief  Get CPU usage percentage via /proc/stat sampling
# @return Prints CPU usage as percentage with 1 decimal (e.g., "23.5")
##
cpu_get_usage() {
    if [[ ! -f /proc/stat ]]; then
        echo "N/A"
        return
    fi

    # First sample
    local cpu1
    cpu1=$(head -1 /proc/stat | awk '{print $2, $3, $4, $5, $6, $7, $8, $9}')

    # Wait 1 second
    sleep 1

    # Second sample
    local cpu2
    cpu2=$(head -1 /proc/stat | awk '{print $2, $3, $4, $5, $6, $7, $8, $9}')

    # Calculate usage
    echo "$cpu1" "$cpu2" | awk '{
        # First sample: user nice system idle iowait irq softirq steal
        u1=$1; n1=$2; s1=$3; i1=$4; w1=$5; q1=$6; sq1=$7; st1=$8
        # Second sample
        u2=$9; n2=$10; s2=$11; i2=$12; w2=$13; q2=$14; sq2=$15; st2=$16

        active1 = u1 + n1 + s1 + q1 + sq1 + st1
        active2 = u2 + n2 + s2 + q2 + sq2 + st2
        idle1 = i1 + w1
        idle2 = i2 + w2

        total1 = active1 + idle1
        total2 = active2 + idle2

        total_delta = total2 - total1
        active_delta = active2 - active1

        if (total_delta > 0) {
            printf "%.1f\n", (active_delta / total_delta) * 100
        } else {
            printf "0.0\n"
        }
    }'
}

##
# @brief  Get load averages
# @return Prints 3 load average values separated by spaces
##
cpu_get_load() {
    if [[ -f /proc/loadavg ]]; then
        awk '{printf "%s  %s  %s", $1, $2, $3}' /proc/loadavg
    else
        echo "N/A  N/A  N/A"
    fi
}

##
# @brief  Get individual load average values for JSON
# @param  $1 Which value: "1" "5" or "15"
# @return Prints single load average value
##
cpu_get_load_value() {
    local which="$1"
    if [[ -f /proc/loadavg ]]; then
        case "$which" in
            1)  awk '{print $1}' /proc/loadavg ;;
            5)  awk '{print $2}' /proc/loadavg ;;
            15) awk '{print $3}' /proc/loadavg ;;
        esac
    else
        echo "0.0"
    fi
}

# ============================================================================
# Display Functions
# ============================================================================

##
# @brief  Display CPU information in text format
# @return Prints formatted CPU info to stdout
##
cpu_display_text() {
    local model physical_cores logical_cores usage load
    model="$(cpu_get_model)"
    physical_cores="$(cpu_get_physical_cores)"
    logical_cores="$(cpu_get_logical_cores)"
    usage="$(cpu_get_usage)"
    load="$(cpu_get_load)"

    local width=42

    print_box_header "🖥 CPU Information" "$width"
    print_box_row "Model" "$model" "$width"
    print_box_row "Cores" "${physical_cores} physical, ${logical_cores} logical" "$width"

    if [[ "$usage" != "N/A" ]]; then
        local bar color
        bar="$(make_progress_bar "$usage" 12)"
        color="$(get_usage_color "$usage")"
        print_progress_row "Usage" "$bar" "${usage}%" "$width" "$color"
    else
        print_box_row "Usage" "N/A" "$width"
    fi

    print_box_row "Load" "$load" "$width"
    print_box_footer "$width"
}

##
# @brief  Collect CPU information as JSON
# @return Prints JSON object for CPU data
##
cpu_collect_json() {
    local model physical_cores logical_cores usage
    local load1 load5 load15

    model="$(json_escape "$(cpu_get_model)")"
    physical_cores="$(cpu_get_physical_cores)"
    logical_cores="$(cpu_get_logical_cores)"
    usage="$(cpu_get_usage)"
    load1="$(cpu_get_load_value 1)"
    load5="$(cpu_get_load_value 5)"
    load15="$(cpu_get_load_value 15)"

    # Handle N/A for usage
    local usage_json
    if [[ "$usage" == "N/A" ]]; then
        usage_json="null"
    else
        usage_json="$usage"
    fi

    cat << EOF
{
        "model": "${model}",
        "physical_cores": ${physical_cores},
        "logical_cores": ${logical_cores},
        "usage_percent": ${usage_json},
        "load_average": {
          "1min": ${load1},
          "5min": ${load5},
          "15min": ${load15}
        }
      }
EOF
}

##
# @brief  Initialize CPU module
# @return 0 on success
##
cpu_init() {
    return 0
}
