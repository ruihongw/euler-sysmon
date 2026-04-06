#!/bin/bash
##
# @brief  euler-sysmon - A lightweight system monitoring tool for openEuler
# @description Main entry point script that handles CLI argument parsing
#              and dispatches commands to the appropriate modules.
# @version 1.0.0
# @license MIT
##

set -euo pipefail

# ============================================================================
# Global Constants
# ============================================================================

readonly VERSION="1.0.0"
readonly PROGRAM_NAME="euler-sysmon"

# Determine the library directory
# When installed: /usr/lib/euler-sysmon/
# When running from source: ./src/lib/
if [[ -d "/usr/lib/euler-sysmon" ]]; then
    readonly LIB_DIR="/usr/lib/euler-sysmon"
else
    readonly LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/lib" && pwd)"
fi

# Configuration file path
readonly CONFIG_FILE="${EULER_SYSMON_CONFIG:-/etc/euler-sysmon/config}"

# Default settings
OUTPUT_FORMAT="text"
WATCH_MODE=false
WATCH_INTERVAL=2
USE_COLOR=true
COMMAND="all"

# ============================================================================
# Source library modules
# ============================================================================

source "${LIB_DIR}/utils.sh"
source "${LIB_DIR}/formatter.sh"
source "${LIB_DIR}/sysinfo.sh"
source "${LIB_DIR}/cpu.sh"
source "${LIB_DIR}/memory.sh"
source "${LIB_DIR}/disk.sh"

# ============================================================================
# CLI Functions
# ============================================================================

##
# @brief  Display help message
# @return Prints help text to stdout
##
show_help() {
    cat << 'EOF'
euler-sysmon - A lightweight system monitoring tool for openEuler

USAGE:
    euler-sysmon [COMMAND] [OPTIONS]

COMMANDS:
    all                 Show all system information (default)
    sysinfo (sys,info)  Show basic system information
    cpu                 Show CPU information
    memory (mem)        Show memory information
    disk (df)           Show disk information
    version (ver)       Show version information
    help                Show this help message

OPTIONS:
    -f, --format <text|json>    Output format (default: text)
    -w, --watch [seconds]       Watch mode with refresh interval (default: 2s)
    -n, --no-color              Disable colored output
    -h, --help                  Show this help message
    -v, --version               Show version information

EXAMPLES:
    euler-sysmon                Show all system info
    euler-sysmon cpu            Show CPU info only
    euler-sysmon -f json mem    Show memory info in JSON
    euler-sysmon --watch 5      Watch all info every 5 seconds

ENVIRONMENT:
    NO_COLOR                    Disable colored output when set
    EULER_SYSMON_CONFIG         Path to config file

PROJECT:
    https://gitee.com/openeuler/euler-sysmon
    License: MIT
EOF
}

##
# @brief  Display version information
# @return Prints version to stdout
##
show_version() {
    echo "${PROGRAM_NAME} version ${VERSION}"
    echo "Built for openEuler 22.03+"
}

##
# @brief  Parse command line arguments
# @param  $@ All command line arguments
# @return Sets global variables for configuration
# @exit   2 on invalid arguments
##
parse_args() {
    local found_command=false

    while [[ $# -gt 0 ]]; do
        case "$1" in
            -h|--help|help)
                show_help
                exit 0
                ;;
            -v|--version|version|ver)
                if [[ "$found_command" == false ]]; then
                    show_version
                    exit 0
                fi
                ;;
            -f|--format)
                if [[ -z "${2:-}" ]]; then
                    log_error "cli" "Option '--format' requires an argument."
                    exit 2
                fi
                if [[ "$2" != "text" && "$2" != "json" ]]; then
                    log_error "cli" "Invalid format '$2'. Use 'text' or 'json'."
                    exit 2
                fi
                OUTPUT_FORMAT="$2"
                shift
                ;;
            -w|--watch)
                WATCH_MODE=true
                # Check if next argument is a number (optional interval)
                if [[ -n "${2:-}" && "$2" =~ ^[0-9]+$ ]]; then
                    if [[ "$2" -lt 1 || "$2" -gt 3600 ]]; then
                        log_error "cli" "Watch interval must be between 1 and 3600 seconds."
                        exit 2
                    fi
                    WATCH_INTERVAL="$2"
                    shift
                fi
                ;;
            -n|--no-color)
                USE_COLOR=false
                ;;
            all|sysinfo|sys|info|cpu|memory|mem|disk|df)
                if [[ "$found_command" == false ]]; then
                    # Resolve command aliases
                    case "$1" in
                        sys|info) COMMAND="sysinfo" ;;
                        mem)      COMMAND="memory" ;;
                        df)       COMMAND="disk" ;;
                        *)        COMMAND="$1" ;;
                    esac
                    found_command=true
                fi
                # Ignore additional commands (as per spec)
                ;;
            -*)
                log_error "cli" "Unknown option '$1'."
                exit 2
                ;;
            *)
                log_error "cli" "Unknown command '$1'. Run 'euler-sysmon help' for usage."
                exit 2
                ;;
        esac
        shift
    done
}

##
# @brief  Execute the specified command
# @return Prints output to stdout
# @exit   5 on data collection failure
##
execute_command() {
    # Auto-disable color for non-tty, JSON, or NO_COLOR
    if [[ ! -t 1 ]] || [[ "${NO_COLOR:-}" == "1" ]] || \
       [[ "$OUTPUT_FORMAT" == "json" ]]; then
        USE_COLOR=false
    fi

    # Initialize formatter with current settings
    formatter_init "$USE_COLOR"

    case "$COMMAND" in
        all)
            if [[ "$OUTPUT_FORMAT" == "json" ]]; then
                execute_all_json
            else
                execute_all_text
            fi
            ;;
        sysinfo)
            if [[ "$OUTPUT_FORMAT" == "json" ]]; then
                print_json_wrapper "sysinfo" "$(sysinfo_collect_json)"
            else
                sysinfo_display_text
            fi
            ;;
        cpu)
            if [[ "$OUTPUT_FORMAT" == "json" ]]; then
                print_json_wrapper "cpu" "$(cpu_collect_json)"
            else
                cpu_display_text
            fi
            ;;
        memory)
            if [[ "$OUTPUT_FORMAT" == "json" ]]; then
                print_json_wrapper "memory" "$(memory_collect_json)"
            else
                memory_display_text
            fi
            ;;
        disk)
            if [[ "$OUTPUT_FORMAT" == "json" ]]; then
                print_json_wrapper "disk" "$(disk_collect_json)"
            else
                disk_display_text
            fi
            ;;
    esac
}

##
# @brief  Execute all commands in text mode
# @return Prints all module outputs separated by blank lines
##
execute_all_text() {
    sysinfo_display_text
    echo ""
    cpu_display_text
    echo ""
    memory_display_text
    echo ""
    disk_display_text
}

##
# @brief  Execute all commands in JSON mode
# @return Prints combined JSON output
##
execute_all_json() {
    local sysinfo_json cpu_json memory_json disk_json
    sysinfo_json="$(sysinfo_collect_json)"
    cpu_json="$(cpu_collect_json)"
    memory_json="$(memory_collect_json)"
    disk_json="$(disk_collect_json)"

    local timestamp hostname
    timestamp="$(date -Iseconds 2>/dev/null || date '+%Y-%m-%dT%H:%M:%S')"
    hostname="$(hostname 2>/dev/null || echo 'unknown')"

    cat << EOF
{
  "euler_sysmon": {
    "version": "${VERSION}",
    "timestamp": "${timestamp}",
    "hostname": "${hostname}",
    "data": {
      "sysinfo": ${sysinfo_json},
      "cpu": ${cpu_json},
      "memory": ${memory_json},
      "disk": ${disk_json}
    }
  }
}
EOF
}

##
# @brief  Print JSON wrapper for single command output
# @param  $1 Section name (sysinfo, cpu, memory, disk)
# @param  $2 JSON data for the section
##
print_json_wrapper() {
    local section="$1"
    local data="$2"
    local timestamp hostname
    timestamp="$(date -Iseconds 2>/dev/null || date '+%Y-%m-%dT%H:%M:%S')"
    hostname="$(hostname 2>/dev/null || echo 'unknown')"

    cat << EOF
{
  "euler_sysmon": {
    "version": "${VERSION}",
    "timestamp": "${timestamp}",
    "hostname": "${hostname}",
    "data": {
      "${section}": ${data}
    }
  }
}
EOF
}

##
# @brief  Handle watch mode - repeat execution at intervals
# @return Loops until SIGINT
##
run_watch_mode() {
    # Set up signal handler for graceful exit
    trap 'printf "\n"; exit 0' INT TERM

    while true; do
        # Clear screen
        if command -v clear &>/dev/null; then
            clear
        else
            printf '\033[2J\033[H'
        fi

        execute_command

        sleep "$WATCH_INTERVAL"
    done
}

# ============================================================================
# Main Entry Point
# ============================================================================

##
# @brief  Main function - program entry point
# @param  $@ All command line arguments
##
main() {
    parse_args "$@"

    if [[ "$WATCH_MODE" == true ]]; then
        run_watch_mode
    else
        execute_command
    fi
}

main "$@"
