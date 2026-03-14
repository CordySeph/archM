#!/bin/bash

# ArchM Test Suite

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Test results
TESTS_PASSED=0
TESTS_FAILED=0
TESTS_TOTAL=0

log() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

info() {
    echo -e "${BLUE}[TEST]${NC} $1"
}

# Test framework functions
test_start() {
    local test_name="$1"
    TESTS_TOTAL=$((TESTS_TOTAL + 1))
    info "Starting test: $test_name"
}

test_pass() {
    local test_name="$1"
    TESTS_PASSED=$((TESTS_PASSED + 1))
    echo -e "${GREEN}[PASS]${NC} $test_name"
}

test_fail() {
    local test_name="$1"
    local reason="$2"
    TESTS_FAILED=$((TESTS_FAILED + 1))
    echo -e "${RED}[FAIL]${NC} $test_name: $reason"
}

# System tests
test_system_boot() {
    test_start "System Boot"
    
    if [ -f /proc/uptime ]; then
        local uptime=$(cat /proc/uptime | cut -d' ' -f1)
        if [ "$uptime" -gt 0 ]; then
            test_pass "System Boot"
        else
            test_fail "System Boot" "System uptime is 0"
        fi
    else
        test_fail "System Boot" "Cannot read uptime"
    fi
}

test_kernel_modules() {
    test_start "Kernel Modules"
    
    local required_modules=("qcom_q6v5" "qcom_wdt" "qcom_smd" "qcom_glink_smem")
    local missing_modules=()
    
    for module in "${required_modules[@]}"; do
        if ! lsmod | grep -q "$module"; then
            missing_modules+=("$module")
        fi
    done
    
    if [ ${#missing_modules[@]} -eq 0 ]; then
        test_pass "Kernel Modules"
    else
        test_fail "Kernel Modules" "Missing modules: ${missing_modules[*]}"
    fi
}

test_device_tree() {
    test_start "Device Tree"
    
    if [ -d /sys/firmware/devicetree/base ]; then
        local model=$(cat /sys/firmware/devicetree/base/model 2>/dev/null || echo "Unknown")
        if [ "$model" != "Unknown" ]; then
            test_pass "Device Tree"
        else
            test_fail "Device Tree" "Cannot read device tree model"
        fi
    else
        test_fail "Device Tree" "Device tree not available"
    fi
}

# Hardware tests
test_cpu() {
    test_start "CPU"
    
    if [ -f /proc/cpuinfo ]; then
        local cpu_count=$(grep -c "^processor" /proc/cpuinfo)
        if [ "$cpu_count" -gt 0 ]; then
            test_pass "CPU ($cpu_count cores)"
        else
            test_fail "CPU" "No CPU cores detected"
        fi
    else
        test_fail "CPU" "Cannot read CPU info"
    fi
}

test_memory() {
    test_start "Memory"
    
    if [ -f /proc/meminfo ]; then
        local total_memory=$(grep "^MemTotal:" /proc/meminfo | awk '{print $2}')
        if [ "$total_memory" -gt 0 ]; then
            local memory_mb=$((total_memory / 1024))
            test_pass "Memory (${memory_mb}MB)"
        else
            test_fail "Memory" "No memory detected"
        fi
    else
        test_fail "Memory" "Cannot read memory info"
    fi
}

test_storage() {
    test_start "Storage"
    
    if [ -b /dev/mmcblk0 ] || [ -b /dev/sda ] || [ -b /dev/nvme0n1 ]; then
        test_pass "Storage"
    else
        test_fail "Storage" "No storage devices found"
    fi
}

# Display tests
test_display() {
    test_start "Display"
    
    if [ -n "$DISPLAY" ] || [ -n "$WAYLAND_DISPLAY" ]; then
        test_pass "Display"
    else
        test_fail "Display" "No display server running"
    fi
}

test_touchscreen() {
    test_start "Touchscreen"
    
    if command -v libinput-list-devices &> /dev/null; then
        local touch_devices=$(libinput-list-devices | grep -c "Touch" || echo "0")
        if [ "$touch_devices" -gt 0 ]; then
            test_pass "Touchscreen ($touch_devices devices)"
        else
            test_fail "Touchscreen" "No touchscreen devices found"
        fi
    else
        test_fail "Touchscreen" "libinput not available"
    fi
}

# Network tests
test_network_interfaces() {
    test_start "Network Interfaces"
    
    local interfaces=$(ip link show | grep -c "^[0-9]")
    if [ "$interfaces" -gt 1 ]; then
        test_pass "Network Interfaces ($interfaces)"
    else
        test_fail "Network Interfaces" "Insufficient network interfaces"
    fi
}

test_wifi() {
    test_start "WiFi"
    
    if command -v nmcli &> /dev/null; then
        local wifi_devices=$(nmcli device status | grep -c "wifi" || echo "0")
        if [ "$wifi_devices" -gt 0 ]; then
            test_pass "WiFi ($wifi_devices devices)"
        else
            test_fail "WiFi" "No WiFi devices found"
        fi
    else
        test_fail "WiFi" "NetworkManager not available"
    fi
}

test_mobile_network() {
    test_start "Mobile Network"
    
    if command -v mmcli &> /dev/null; then
        local modems=$(mmcli -L 2>/dev/null | grep -c "/org/freedesktop/ModemManager" || echo "0")
        if [ "$modems" -gt 0 ]; then
            test_pass "Mobile Network ($modems modems)"
        else
            test_fail "Mobile Network" "No modems found"
        fi
    else
        test_fail "Mobile Network" "ModemManager not available"
    fi
}

# Audio tests
test_audio_devices() {
    test_start "Audio Devices"
    
    if command -v pactl &> /dev/null; then
        local sinks=$(pactl list sinks short | wc -l)
        local sources=$(pactl list sources short | wc -l)
        if [ "$sinks" -gt 0 ] && [ "$sources" -gt 0 ]; then
            test_pass "Audio Devices ($sinks sinks, $sources sources)"
        else
            test_fail "Audio Devices" "Insufficient audio devices"
        fi
    else
        test_fail "Audio Devices" "PulseAudio not available"
    fi
}

# Telephony tests
test_modem_status() {
    test_start "Modem Status"
    
    if command -v mmcli &> /dev/null; then
        local modem_count=$(mmcli -L 2>/dev/null | grep -c "Modem" || echo "0")
        if [ "$modem_count" -gt 0 ]; then
            test_pass "Modem Status ($modem_count modems)"
        else
            test_fail "Modem Status" "No modems available"
        fi
    else
        test_fail "Modem Status" "ModemManager not available"
    fi
}

test_call_functionality() {
    test_start "Call Functionality"
    
    if command -v calls &> /dev/null; then
        test_pass "Call Functionality"
    else
        test_fail "Call Functionality" "Calls app not available"
    fi
}

# Application tests
test_core_apps() {
    test_start "Core Applications"
    
    local core_apps=("calls" "chats" "gnome-contacts" "epiphany" "gnome-settings")
    local missing_apps=()
    
    for app in "${core_apps[@]}"; do
        if ! command -v "$app" &> /dev/null; then
            missing_apps+=("$app")
        fi
    done
    
    if [ ${#missing_apps[@]} -eq 0 ]; then
        test_pass "Core Applications"
    else
        test_fail "Core Applications" "Missing apps: ${missing_apps[*]}"
    fi
}

test_ui_environment() {
    test_start "UI Environment"
    
    if [ -n "$WAYLAND_DISPLAY" ]; then
        test_pass "UI Environment (Wayland)"
    elif [ -n "$DISPLAY" ]; then
        test_pass "UI Environment (X11)"
    else
        test_fail "UI Environment" "No display server detected"
    fi
}

# Security tests
test_apparmor_status() {
    test_start "AppArmor Status"
    
    if command -v aa-status &> /dev/null; then
        local profiles=$(aa-status | grep "profiles are loaded" | awk '{print $1}' || echo "0")
        if [ "$profiles" -gt 0 ]; then
            test_pass "AppArmor Status ($profiles profiles)"
        else
            test_fail "AppArmor Status" "No AppArmor profiles loaded"
        fi
    else
        test_fail "AppArmor Status" "AppArmor not available"
    fi
}

test_firewall_status() {
    test_start "Firewall Status"
    
    if command -v ufw &> /dev/null; then
        if ufw status | grep -q "Status: active"; then
            test_pass "Firewall Status"
        else
            test_fail "Firewall Status" "Firewall not active"
        fi
    else
        test_fail "Firewall Status" "UFW not available"
    fi
}

# Performance tests
test_cpu_performance() {
    test_start "CPU Performance"
    
    if command -v sysbench &> /dev/null; then
        local score=$(sysbench cpu --cpu-max-prime=1000 run | grep "events per second" | awk '{print $4}' || echo "0")
        if [ "$score" -gt 100 ]; then
            test_pass "CPU Performance ($score events/sec)"
        else
            test_fail "CPU Performance" "Low CPU performance"
        fi
    else
        warn "CPU Performance" - "sysbench not available, skipping test"
    fi
}

test_memory_performance() {
    test_start "Memory Performance"
    
    if command -v sysbench &> /dev/null; then
        local score=$(sysbench memory --memory-block-size=1K --memory-total-size=1G run | grep "MiB/sec" | awk '{print $2}' || echo "0")
        if [ "$score" -gt 100 ]; then
            test_pass "Memory Performance ($score MiB/sec)"
        else
            test_fail "Memory Performance" "Low memory performance"
        fi
    else
        warn "Memory Performance" - "sysbench not available, skipping test"
    fi
}

# Battery tests
test_battery_status() {
    test_start "Battery Status"
    
    if [ -d /sys/class/power_supply/BAT0 ]; then
        local capacity=$(cat /sys/class/power_supply/BAT0/capacity 2>/dev/null || echo "0")
        if [ "$capacity" -gt 0 ]; then
            test_pass "Battery Status (${capacity}%)"
        else
            test_fail "Battery Status" "Cannot read battery capacity"
        fi
    else
        test_fail "Battery Status" "No battery detected"
    fi
}

test_power_management() {
    test_start "Power Management"
    
    if command -v tlp-stat &> /dev/null; then
        test_pass "Power Management"
    elif [ -f /sys/power/state ]; then
        test_pass "Power Management (basic)"
    else
        test_fail "Power Management" "No power management available"
    fi
}

# Sensor tests
test_sensors() {
    test_start "Sensors"
    
    if command -v sensors &> /dev/null; then
        local sensor_count=$(sensors 2>/dev/null | grep -c "Adapter" || echo "0")
        if [ "$sensor_count" -gt 0 ]; then
            test_pass "Sensors ($sensor_count adapters)"
        else
            test_fail "Sensors" "No sensors detected"
        fi
    else
        test_fail "Sensors" "lm_sensors not available"
    fi
}

test_gps() {
    test_start "GPS"
    
    if command -v gpspipe &> /dev/null; then
        if timeout 5s gpspipe -r > /dev/null 2>&1; then
            test_pass "GPS"
        else
            test_fail "GPS" "GPS not receiving data"
        fi
    else
        test_fail "GPS" "gpsd not available"
    fi
}

# Run all tests
run_all_tests() {
    log "Starting ArchM test suite..."
    
    # System tests
    test_system_boot
    test_kernel_modules
    test_device_tree
    
    # Hardware tests
    test_cpu
    test_memory
    test_storage
    
    # Display tests
    test_display
    test_touchscreen
    
    # Network tests
    test_network_interfaces
    test_wifi
    test_mobile_network
    
    # Audio tests
    test_audio_devices
    
    # Telephony tests
    test_modem_status
    test_call_functionality
    
    # Application tests
    test_core_apps
    test_ui_environment
    
    # Security tests
    test_apparmor_status
    test_firewall_status
    
    # Performance tests
    test_cpu_performance
    test_memory_performance
    
    # Battery tests
    test_battery_status
    test_power_management
    
    # Sensor tests
    test_sensors
    test_gps
    
    # Print results
    echo ""
    echo "=================================="
    echo "Test Results Summary"
    echo "=================================="
    echo "Total tests: $TESTS_TOTAL"
    echo -e "Passed: ${GREEN}$TESTS_PASSED${NC}"
    echo -e "Failed: ${RED}$TESTS_FAILED${NC}"
    echo "=================================="
    
    if [ "$TESTS_FAILED" -eq 0 ]; then
        echo -e "${GREEN}All tests passed!${NC}"
        return 0
    else
        echo -e "${RED}Some tests failed. Please check the output above.${NC}"
        return 1
    fi
}

# Generate test report
generate_report() {
    local report_file="/tmp/archm-test-report.txt"
    
    {
        echo "ArchM Test Report"
        echo "=================="
        echo "Date: $(date)"
        echo "Kernel: $(uname -r)"
        echo "System: $(uname -a)"
        echo ""
        echo "Test Results:"
        echo "Total tests: $TESTS_TOTAL"
        echo "Passed: $TESTS_PASSED"
        echo "Failed: $TESTS_FAILED"
        echo ""
        echo "System Information:"
        echo "Uptime: $(uptime)"
        echo "Memory: $(free -h)"
        echo "Disk: $(df -h)"
        echo ""
        echo "Hardware Information:"
        lspci 2>/dev/null || echo "PCI devices not available"
        lsusb 2>/dev/null || echo "USB devices not available"
        echo ""
        echo "Network Information:"
        ip addr show
        echo ""
        echo "Process Information:"
        ps aux | head -20
    } > "$report_file"
    
    log "Test report generated: $report_file"
}

# Main function
main() {
    case "$1" in
        all)
            run_all_tests
            generate_report
            ;;
        system)
            test_system_boot
            test_kernel_modules
            test_device_tree
            ;;
        hardware)
            test_cpu
            test_memory
            test_storage
            test_display
            test_touchscreen
            ;;
        network)
            test_network_interfaces
            test_wifi
            test_mobile_network
            ;;
        telephony)
            test_modem_status
            test_call_functionality
            ;;
        apps)
            test_core_apps
            test_ui_environment
            ;;
        security)
            test_apparmor_status
            test_firewall_status
            ;;
        performance)
            test_cpu_performance
            test_memory_performance
            ;;
        power)
            test_battery_status
            test_power_management
            ;;
        sensors)
            test_sensors
            test_gps
            ;;
        report)
            generate_report
            ;;
        *)
            echo "Usage: $0 {all|system|hardware|network|telephony|apps|security|performance|power|sensors|report}"
            echo ""
            echo "Test categories:"
            echo "  all         - Run all tests"
            echo "  system      - System tests"
            echo "  hardware    - Hardware tests"
            echo "  network     - Network tests"
            echo "  telephony   - Telephony tests"
            echo "  apps        - Application tests"
            echo "  security    - Security tests"
            echo "  performance - Performance tests"
            echo "  power       - Power and battery tests"
            echo "  sensors     - Sensor tests"
            echo "  report      - Generate test report"
            exit 1
            ;;
    esac
}

# Run main function
main "$@"
