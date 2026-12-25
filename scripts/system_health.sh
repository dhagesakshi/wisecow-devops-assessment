#!/usr/bin/env bash

set -Eeuo pipefail

# Configurable alert thresholds
CPU_THRESHOLD="${CPU_THRESHOLD:-80}"
MEMORY_THRESHOLD="${MEMORY_THRESHOLD:-80}"
DISK_THRESHOLD="${DISK_THRESHOLD:-80}"

# Read CPU statistics
read_cpu_stats() {
    read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
    IDLE=$((idle + iowait))
    TOTAL=$((user + nice + system + idle + iowait + irq + softirq + steal))
}

read_cpu_stats
PREV_IDLE=$IDLE
PREV_TOTAL=$TOTAL

sleep 1

read_cpu_stats
CPU_USAGE=$(( (100 * ( (TOTAL - PREV_TOTAL) - (IDLE - PREV_IDLE) )) / (TOTAL - PREV_TOTAL) ))

# Calculate memory usage
read -r MEM_TOTAL MEM_AVAILABLE < <(
    awk '/MemTotal:/ {total=$2} /MemAvailable:/ {available=$2} END {print total, available}' /proc/meminfo
)

MEMORY_USAGE=$(( (100 * (MEM_TOTAL - MEM_AVAILABLE)) / MEM_TOTAL ))

# Calculate root disk usage
DISK_USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')

# Count running processes
PROCESS_COUNT=$(ps -e --no-headers | wc -l | tr -d ' ')

# Print system health report
echo "======================================"
echo "       SYSTEM HEALTH REPORT"
echo "======================================"
echo "CPU Usage       : ${CPU_USAGE}%"
echo "Memory Usage    : ${MEMORY_USAGE}%"
echo "Disk Usage      : ${DISK_USAGE}%"
echo "Running Processes: ${PROCESS_COUNT}"
echo "--------------------------------------"

# Check thresholds and generate alerts
check_threshold() {
    local name="$1"
    local usage="$2"
    local threshold="$3"

    if (( usage >= threshold )); then
        echo "WARNING: ${name} usage is high (${usage}%)"
    else
        echo "OK: ${name} usage is normal (${usage}%)"
    fi
}

check_threshold "CPU" "$CPU_USAGE" "$CPU_THRESHOLD"
check_threshold "Memory" "$MEMORY_USAGE" "$MEMORY_THRESHOLD"
check_threshold "Disk" "$DISK_USAGE" "$DISK_THRESHOLD"

echo "======================================"
