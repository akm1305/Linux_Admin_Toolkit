
#!/bin/bash

# Linux System Monitoring Dashboard

# Function to calculate actual CPU utilization
get_cpu_usage() {
    read -r cpu user nice system idle iowait irq softirq steal rest < /proc/stat

    idle_before=$((idle + iowait))
    total_before=$((user + nice + system + idle + iowait + irq + softirq + steal))

    sleep 1

    read -r cpu user nice system idle iowait irq softirq steal rest < /proc/stat

    idle_after=$((idle + iowait))
    total_after=$((user + nice + system + idle + iowait + irq + softirq + steal))

    total_diff=$((total_after - total_before))
    idle_diff=$((idle_after - idle_before))

    if [ "$total_diff" -gt 0 ]; then
        awk -v total="$total_diff" -v idle="$idle_diff" \
            'BEGIN { printf "%.2f", (total-idle)*100/total }'
    else
        echo "0.00"
    fi
}

# Function to display memory information
get_memory_info() {
    free -b | awk '/^Mem:/ {
        printf "%.2f %.2f %.2f %.2f", $2/1073741824, $3/1073741824, $7/1073741824, $3*100/$2
    }'
}

# Function to display disk information
get_disk_info() {
    df -B1 / | awk 'NR==2 {
        printf "%.2f %.2f %.2f %s", $2/1073741824, $3/1073741824, $4/1073741824, $5
    }'
}

echo
echo "======================================"
echo "       LINUX SYSTEM MONITOR"
echo "======================================"

# System information
echo "Hostname          : $(hostname)"
echo "Kernel            : $(uname -r)"
echo "Uptime            : $(uptime -p)"

# CPU utilization
CPU_USAGE=$(get_cpu_usage)
echo "CPU Usage         : ${CPU_USAGE}%"

# Memory information
read -r MEM_TOTAL MEM_USED MEM_AVAILABLE MEM_PERCENT <<< "$(get_memory_info)"

echo "Memory Total      : ${MEM_TOTAL} GB"
echo "Memory Used       : ${MEM_USED} GB"
echo "Memory Available  : ${MEM_AVAILABLE} GB"
echo "Memory Usage      : ${MEM_PERCENT}%"

# Disk information
read -r DISK_TOTAL DISK_USED DISK_AVAILABLE DISK_PERCENT <<< "$(get_disk_info)"

echo "Disk Total        : ${DISK_TOTAL} GB"
echo "Disk Used         : ${DISK_USED} GB"
echo "Disk Available    : ${DISK_AVAILABLE} GB"
echo "Disk Usage        : ${DISK_PERCENT}"

# Threshold warning
echo
echo "========== THRESHOLD STATUS =========="

if awk -v value="$CPU_USAGE" 'BEGIN { exit !(value >= 80) }'; then
    echo "WARNING: CPU usage is above 80%"
fi

if awk -v value="$MEM_PERCENT" 'BEGIN { exit !(value >= 80) }'; then
    echo "WARNING: Memory usage is above 80%"
fi

DISK_NUMBER=${DISK_PERCENT%\%}

if [ "$DISK_NUMBER" -ge 80 ]; then
    echo "WARNING: Disk usage is 80% or above"
fi

echo "======================================"
echo "Monitoring completed."
