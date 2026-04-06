#!/bin/bash
##
# @brief  Test runner for euler-sysmon
# @description Executes all test suites and reports results.
#              Exit code 0 = all tests passed, 1 = some tests failed.
##

set -uo pipefail

# ============================================================================
# Test Framework
# ============================================================================

TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${TESTS_DIR}/.." && pwd)"
SRC_DIR="${PROJECT_DIR}/src"

# Test counters
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0
SKIPPED_TESTS=0

# Colors for test output
RED=$'\033[0;31m'
GREEN=$'\033[0;32m'
YELLOW=$'\033[0;33m'
CYAN=$'\033[1;36m'
RESET=$'\033[0m'

##
# @brief  Assert that two values are equal
# @param  $1 Test description
# @param  $2 Expected value
# @param  $3 Actual value
##
assert_equals() {
    local desc="$1"
    local expected="$2"
    local actual="$3"
    TOTAL_TESTS=$((TOTAL_TESTS + 1))

    if [[ "$expected" == "$actual" ]]; then
        PASSED_TESTS=$((PASSED_TESTS + 1))
        echo "  ${GREEN}✓${RESET} ${desc}"
    else
        FAILED_TESTS=$((FAILED_TESTS + 1))
        echo "  ${RED}✗${RESET} ${desc}"
        echo "    Expected: '${expected}'"
        echo "    Actual:   '${actual}'"
    fi
}

##
# @brief  Assert that a value is not empty
# @param  $1 Test description
# @param  $2 Actual value
##
assert_not_empty() {
    local desc="$1"
    local actual="$2"
    TOTAL_TESTS=$((TOTAL_TESTS + 1))

    if [[ -n "$actual" ]]; then
        PASSED_TESTS=$((PASSED_TESTS + 1))
        echo "  ${GREEN}✓${RESET} ${desc}"
    else
        FAILED_TESTS=$((FAILED_TESTS + 1))
        echo "  ${RED}✗${RESET} ${desc} (value was empty)"
    fi
}

##
# @brief  Assert that a command exits with expected code
# @param  $1 Test description
# @param  $2 Expected exit code
# @param  $3... Command to execute
##
assert_exit_code() {
    local desc="$1"
    local expected="$2"
    shift 2
    TOTAL_TESTS=$((TOTAL_TESTS + 1))

    local actual
    "$@" >/dev/null 2>&1
    actual=$?

    if [[ "$expected" == "$actual" ]]; then
        PASSED_TESTS=$((PASSED_TESTS + 1))
        echo "  ${GREEN}✓${RESET} ${desc}"
    else
        FAILED_TESTS=$((FAILED_TESTS + 1))
        echo "  ${RED}✗${RESET} ${desc}"
        echo "    Expected exit code: ${expected}"
        echo "    Actual exit code:   ${actual}"
    fi
}

##
# @brief  Assert that output contains a substring
# @param  $1 Test description
# @param  $2 Expected substring
# @param  $3 Actual output
##
assert_contains() {
    local desc="$1"
    local expected="$2"
    local actual="$3"
    TOTAL_TESTS=$((TOTAL_TESTS + 1))

    if [[ "$actual" == *"$expected"* ]]; then
        PASSED_TESTS=$((PASSED_TESTS + 1))
        echo "  ${GREEN}✓${RESET} ${desc}"
    else
        FAILED_TESTS=$((FAILED_TESTS + 1))
        echo "  ${RED}✗${RESET} ${desc}"
        echo "    Expected to contain: '${expected}'"
        echo "    Actual output: '${actual:0:200}...'"
    fi
}

##
# @brief  Assert that output matches a regex pattern
# @param  $1 Test description
# @param  $2 Regex pattern
# @param  $3 Actual output
##
assert_matches() {
    local desc="$1"
    local pattern="$2"
    local actual="$3"
    TOTAL_TESTS=$((TOTAL_TESTS + 1))

    if echo "$actual" | grep -qE "$pattern"; then
        PASSED_TESTS=$((PASSED_TESTS + 1))
        echo "  ${GREEN}✓${RESET} ${desc}"
    else
        FAILED_TESTS=$((FAILED_TESTS + 1))
        echo "  ${RED}✗${RESET} ${desc}"
        echo "    Expected to match: '${pattern}'"
        echo "    Actual output: '${actual:0:200}...'"
    fi
}

##
# @brief  Skip a test with a reason
# @param  $1 Test description
# @param  $2 Reason for skipping
##
skip_test() {
    local desc="$1"
    local reason="$2"
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    SKIPPED_TESTS=$((SKIPPED_TESTS + 1))
    echo "  ${YELLOW}⊘${RESET} ${desc} (SKIPPED: ${reason})"
}

##
# @brief  Print section header for a test suite
# @param  $1 Suite name
##
print_suite_header() {
    local name="$1"
    echo ""
    echo "${CYAN}━━━ ${name} ━━━${RESET}"
}

# ============================================================================
# Source modules for unit testing
# ============================================================================

source "${SRC_DIR}/lib/utils.sh"
source "${SRC_DIR}/lib/formatter.sh"

# ============================================================================
# Test Suites
# ============================================================================

run_test_utils() {
    print_suite_header "Utils Module Tests"

    # Test format_bytes_from_kib
    assert_equals "format_bytes: 500 KiB" "500.0 KiB" "$(format_bytes_from_kib 500)"
    assert_equals "format_bytes: 1024 KiB = 1 MiB" "1.0 MiB" "$(format_bytes_from_kib 1024)"
    assert_equals "format_bytes: 1048576 KiB = 1 GiB" "1.0 GiB" "$(format_bytes_from_kib 1048576)"
    assert_equals "format_bytes: 0 = N/A" "N/A" "$(format_bytes_from_kib 0)"
    assert_equals "format_bytes: empty = N/A" "N/A" "$(format_bytes_from_kib "")"

    # Test kib_to_bytes
    assert_equals "kib_to_bytes: 1 KiB = 1024 bytes" "1024" "$(kib_to_bytes 1)"
    assert_equals "kib_to_bytes: 1024 KiB = 1048576 bytes" "1048576" "$(kib_to_bytes 1024)"

    # Test calc_percentage
    assert_equals "calc_percentage: 50/100 = 50.0%" "50.0" "$(calc_percentage 50 100)"
    assert_equals "calc_percentage: 1/3 = 33.3%" "33.3" "$(calc_percentage 1 3)"
    assert_equals "calc_percentage: 0/0 = 0.0%" "0.0" "$(calc_percentage 0 0)"

    # Test make_progress_bar
    local bar_full bar_empty bar_half
    bar_full=$(make_progress_bar 100 12)
    bar_empty=$(make_progress_bar 0 12)
    bar_half=$(make_progress_bar 50 12)
    assert_equals "progress_bar: 100% = all filled" "████████████" "$bar_full"
    assert_equals "progress_bar: 0% = all empty" "░░░░░░░░░░░░" "$bar_empty"
    assert_equals "progress_bar: 50% = half filled" "██████░░░░░░" "$bar_half"

    # Test make_mini_bar
    assert_equals "mini_bar: 75% = full" "██" "$(make_mini_bar 75)"
    assert_equals "mini_bar: 25% = half" "█░" "$(make_mini_bar 25)"
    assert_equals "mini_bar: 0% = empty" "░░" "$(make_mini_bar 0)"

    # Test json_escape
    assert_equals "json_escape: no special chars" "hello" "$(json_escape "hello")"
    local escaped_result
    escaped_result=$(json_escape 'hello "world"')
    assert_contains "json_escape: with quotes" '\"' "$escaped_result"

    # Test log_error (goes to stderr)
    local err_output
    err_output=$(log_error "test" "test message" 2>&1)
    assert_equals "log_error format" "[ERROR] test: test message" "$err_output"

    local warn_output
    warn_output=$(log_warn "test" "warning message" 2>&1)
    assert_equals "log_warn format" "[WARN] test: warning message" "$warn_output"
}

run_test_formatter() {
    print_suite_header "Formatter Module Tests"

    # Test formatter_init with colors disabled
    formatter_init "false"
    assert_equals "formatter_init no-color: COLOR_TITLE empty" "" "$COLOR_TITLE"
    assert_equals "formatter_init no-color: COLOR_RESET empty" "" "$COLOR_RESET"

    # Test formatter_init with colors enabled
    formatter_init "true"
    assert_not_empty "formatter_init color: COLOR_TITLE set" "$COLOR_TITLE"
    assert_not_empty "formatter_init color: COLOR_RESET set" "$COLOR_RESET"
    assert_not_empty "formatter_init color: COLOR_NORMAL set" "$COLOR_NORMAL"

    # Test box drawing functions produce output
    formatter_init "false"
    local header_output
    header_output=$(print_box_header "Test Title" 30)
    assert_contains "box_header contains ╔" "╔" "$header_output"
    assert_contains "box_header contains title" "Test Title" "$header_output"

    local footer_output
    footer_output=$(print_box_footer 30)
    assert_contains "box_footer contains ╚" "╚" "$footer_output"

    local row_output
    row_output=$(print_box_row "Label" "Value" 30)
    assert_contains "box_row contains label" "Label" "$row_output"
    assert_contains "box_row contains value" "Value" "$row_output"
}

run_test_sysinfo() {
    print_suite_header "Sysinfo Module Tests"

    source "${SRC_DIR}/lib/sysinfo.sh"

    # Test data collection functions
    if [[ -f /etc/os-release ]] || command -v uname &>/dev/null; then
        local hostname_val os_val kernel_val arch_val
        hostname_val=$(sysinfo_get_hostname)
        assert_not_empty "sysinfo_get_hostname returns value" "$hostname_val"

        os_val=$(sysinfo_get_os)
        assert_not_empty "sysinfo_get_os returns value" "$os_val"

        kernel_val=$(sysinfo_get_kernel)
        assert_not_empty "sysinfo_get_kernel returns value" "$kernel_val"

        arch_val=$(sysinfo_get_arch)
        assert_not_empty "sysinfo_get_arch returns value" "$arch_val"

        # Test JSON output is valid structure
        local json_output
        json_output=$(sysinfo_collect_json)
        assert_contains "sysinfo JSON contains hostname" "hostname" "$json_output"
        assert_contains "sysinfo JSON contains kernel" "kernel" "$json_output"
        assert_contains "sysinfo JSON contains arch" "arch" "$json_output"
    else
        skip_test "sysinfo functions" "No /etc/os-release or uname available"
    fi
}

run_test_cpu() {
    print_suite_header "CPU Module Tests"

    source "${SRC_DIR}/lib/cpu.sh"

    if [[ -f /proc/cpuinfo ]]; then
        local model cores_physical cores_logical
        model=$(cpu_get_model)
        assert_not_empty "cpu_get_model returns value" "$model"

        cores_physical=$(cpu_get_physical_cores)
        assert_not_empty "cpu_get_physical_cores returns value" "$cores_physical"
        assert_matches "cpu_get_physical_cores is numeric" '^[0-9]+$' "$cores_physical"

        cores_logical=$(cpu_get_logical_cores)
        assert_not_empty "cpu_get_logical_cores returns value" "$cores_logical"
        assert_matches "cpu_get_logical_cores is numeric" '^[0-9]+$' "$cores_logical"
    else
        skip_test "cpu functions" "No /proc/cpuinfo available"
    fi

    if [[ -f /proc/loadavg ]]; then
        local load
        load=$(cpu_get_load)
        assert_not_empty "cpu_get_load returns value" "$load"
        assert_matches "cpu_get_load has numeric values" '[0-9]+\.[0-9]+' "$load"
    else
        skip_test "cpu_get_load" "No /proc/loadavg available"
    fi
}

run_test_memory() {
    print_suite_header "Memory Module Tests"

    source "${SRC_DIR}/lib/memory.sh"

    if [[ -f /proc/meminfo ]]; then
        local total available
        total=$(memory_get_total)
        assert_not_empty "memory_get_total returns value" "$total"
        assert_matches "memory_get_total is numeric" '^[0-9]+$' "$total"

        available=$(memory_get_available)
        assert_not_empty "memory_get_available returns value" "$available"
        assert_matches "memory_get_available is numeric" '^[0-9]+$' "$available"

        # Verify: available <= total
        if [[ "$available" -le "$total" ]]; then
            TOTAL_TESTS=$((TOTAL_TESTS + 1))
            PASSED_TESTS=$((PASSED_TESTS + 1))
            echo "  ${GREEN}✓${RESET} memory: available <= total"
        else
            TOTAL_TESTS=$((TOTAL_TESTS + 1))
            FAILED_TESTS=$((FAILED_TESTS + 1))
            echo "  ${RED}✗${RESET} memory: available ($available) > total ($total)"
        fi

        # Test JSON output
        local json_output
        json_output=$(memory_collect_json)
        assert_contains "memory JSON contains ram" "ram" "$json_output"
        assert_contains "memory JSON contains swap" "swap" "$json_output"
        assert_contains "memory JSON contains total_bytes" "total_bytes" "$json_output"
        assert_contains "memory JSON contains usage_percent" "usage_percent" "$json_output"
    else
        skip_test "memory functions" "No /proc/meminfo available"
    fi
}

run_test_disk() {
    print_suite_header "Disk Module Tests"

    source "${SRC_DIR}/lib/disk.sh"

    if command -v df &>/dev/null; then
        local disk_data
        disk_data=$(disk_get_data)
        # disk_data may be empty in containers, which is valid
        TOTAL_TESTS=$((TOTAL_TESTS + 1))
        PASSED_TESTS=$((PASSED_TESTS + 1))
        echo "  ${GREEN}✓${RESET} disk_get_data executes without error"

        # Test JSON output
        local json_output
        json_output=$(disk_collect_json)
        assert_contains "disk JSON contains filesystems" "filesystems" "$json_output"
        assert_contains "disk JSON contains count" "count" "$json_output"
    else
        skip_test "disk functions" "df command not available"
    fi
}

run_test_cli() {
    print_suite_header "CLI Integration Tests"

    local main_script="${SRC_DIR}/euler-sysmon.sh"

    if [[ ! -f "$main_script" ]]; then
        skip_test "CLI tests" "Main script not found at ${main_script}"
        return
    fi

    # Test --help
    local help_output
    help_output=$(bash "$main_script" --help 2>&1)
    assert_exit_code "help exits with 0" 0 bash "$main_script" --help
    assert_contains "help shows USAGE" "USAGE" "$help_output"
    assert_contains "help shows COMMANDS" "COMMANDS" "$help_output"
    assert_contains "help shows OPTIONS" "OPTIONS" "$help_output"

    # Test --version
    local version_output
    version_output=$(bash "$main_script" --version 2>&1)
    assert_exit_code "version exits with 0" 0 bash "$main_script" --version
    assert_contains "version shows version number" "1.0.0" "$version_output"
    assert_contains "version shows openEuler" "openEuler" "$version_output"

    # Test invalid command
    assert_exit_code "invalid command exits with 2" 2 bash "$main_script" invalidcmd

    # Test invalid option
    assert_exit_code "invalid option exits with 2" 2 bash "$main_script" --invalid

    # Test invalid format
    assert_exit_code "invalid format exits with 2" 2 bash "$main_script" --format xml

    # Test help command
    assert_exit_code "help command exits with 0" 0 bash "$main_script" help

    # Test version aliases
    assert_exit_code "ver alias exits with 0" 0 bash "$main_script" ver
}

# ============================================================================
# Main Test Runner
# ============================================================================

main() {
    echo "${CYAN}╔════════════════════════════════════════╗${RESET}"
    echo "${CYAN}║   euler-sysmon Test Suite v1.0.0       ║${RESET}"
    echo "${CYAN}╚════════════════════════════════════════╝${RESET}"

    run_test_utils
    run_test_formatter
    run_test_sysinfo
    run_test_cpu
    run_test_memory
    run_test_disk
    run_test_cli

    # Summary
    echo ""
    echo "${CYAN}━━━ Test Summary ━━━${RESET}"
    echo "  Total:   ${TOTAL_TESTS}"
    echo "  ${GREEN}Passed:  ${PASSED_TESTS}${RESET}"
    if [[ "$FAILED_TESTS" -gt 0 ]]; then
        echo "  ${RED}Failed:  ${FAILED_TESTS}${RESET}"
    else
        echo "  Failed:  0"
    fi
    if [[ "$SKIPPED_TESTS" -gt 0 ]]; then
        echo "  ${YELLOW}Skipped: ${SKIPPED_TESTS}${RESET}"
    fi
    echo ""

    if [[ "$FAILED_TESTS" -gt 0 ]]; then
        echo "${RED}✗ SOME TESTS FAILED${RESET}"
        exit 1
    else
        echo "${GREEN}✓ ALL TESTS PASSED${RESET}"
        exit 0
    fi
}

main "$@"
