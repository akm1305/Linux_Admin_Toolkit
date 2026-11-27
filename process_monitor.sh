
#!/bin/bash

# Linux Process, Service and Disk Analysis

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPORT_DIR="$PROJECT_DIR/reports"

mkdir -p "$REPORT_DIR"

echo
echo "=========================================="
echo "     PROCESS, SERVICE AND DISK ANALYSIS"
echo "=========================================="

# ------------------------------------------
# PART A: PROCESS MONITORING
# ------------------------------------------

echo
echo "========== RUNNING PROCESSES =========="

PROCESS_LIST=$(ps -eo pid,user,comm,%cpu,%mem --sort=-%cpu | head -n 6)

echo "$PROCESS_LIST"

echo
echo "========== PROCESS SEARCH =========="

read -r -p "Enter process name to search [bash]: " PROCESS_NAME
PROCESS_NAME=${PROCESS_NAME:-bash}

PROCESS_RESULT=$(ps -eo pid,user,comm,%cpu,%mem |
    awk -v name="$PROCESS_NAME" '$3 == name')

if [ -n "$PROCESS_RESULT" ]; then
    PROCESS_STATUS="FOUND"
    echo "Process search: $PROCESS_NAME -> FOUND"
    echo "$PROCESS_RESULT"
else
    PROCESS_STATUS="NOT FOUND"
    echo "Process search: $PROCESS_NAME -> NOT FOUND"
fi

# ------------------------------------------
# PART B: SERVICE MONITORING
# ------------------------------------------

echo
echo "========== SERVICE MONITORING =========="

read -r -p "Enter service name to check [cron]: " SERVICE_NAME
SERVICE_NAME=${SERVICE_NAME:-cron}

if ! command -v systemctl >/dev/null 2>&1; then
    SERVICE_STATUS="NOT AVAILABLE"
else
    SERVICE_INFO=$(systemctl show "$SERVICE_NAME" \
        --property=LoadState \
        --property=ActiveState \
        --property=SubState \
        --no-pager 2>/dev/null)

    LOAD_STATE=$(echo "$SERVICE_INFO" |
        awk -F= '$1=="LoadState" {print $2}')

    ACTIVE_STATE=$(echo "$SERVICE_INFO" |
        awk -F= '$1=="ActiveState" {print $2}')

    SUB_STATE=$(echo "$SERVICE_INFO" |
        awk -F= '$1=="SubState" {print $2}')

    if [ "$LOAD_STATE" = "not-found" ] || [ -z "$LOAD_STATE" ]; then
        SERVICE_STATUS="NOT AVAILABLE"
    elif [ "$ACTIVE_STATE" = "active" ]; then
        SERVICE_STATUS="ACTIVE"
    elif [ "$ACTIVE_STATE" = "inactive" ]; then
        SERVICE_STATUS="INACTIVE"
    elif [ "$ACTIVE_STATE" = "failed" ]; then
        SERVICE_STATUS="FAILED"
    else
        SERVICE_STATUS="NOT AVAILABLE"
    fi
fi

echo "Service check: $SERVICE_NAME -> $SERVICE_STATUS"
echo "Service state: ${ACTIVE_STATE:-unknown}"
echo "Sub-state    : ${SUB_STATE:-unknown}"

# ------------------------------------------
# PART C: DISK UTILIZATION ANALYSIS
# ------------------------------------------

echo
echo "========== DISK UTILIZATION =========="

read -r -p "Enter directory to analyze [$PROJECT_DIR]: " TARGET_DIR
TARGET_DIR=${TARGET_DIR:-$PROJECT_DIR}

if [[ "$TARGET_DIR" != /* ]]; then
    TARGET_DIR="$PROJECT_DIR/$TARGET_DIR"
fi

if [ ! -d "$TARGET_DIR" ] || [ ! -r "$TARGET_DIR" ]; then
    echo "ERROR: Directory does not exist or is not readable."
    exit 1
fi

DISK_INFO=$(df -hP "$TARGET_DIR" | awk 'NR==2 {
    print $1, $2, $3, $4, $5
}')

read -r FILESYSTEM DISK_TOTAL DISK_USED DISK_FREE DISK_PERCENT <<< "$DISK_INFO"

echo "Filesystem     : $FILESYSTEM"
echo "Total space    : $DISK_TOTAL"
echo "Used space     : $DISK_USED"
echo "Free space     : $DISK_FREE"
echo "Usage          : $DISK_PERCENT"

DISK_NUMBER=${DISK_PERCENT%\%}

echo
echo "========== DISK THRESHOLD =========="

if [ "$DISK_NUMBER" -ge 80 ]; then
    DISK_WARNING="WARNING: Disk usage is 80% or above"
    echo "$DISK_WARNING"
else
    DISK_WARNING="Disk usage is below 80%"
    echo "$DISK_WARNING"
fi

echo
echo "========== LARGEST FILES/DIRECTORIES =========="

LARGEST_ITEMS=$(du -ah "$TARGET_DIR" 2>/dev/null |
    sort -hr | head -n 10)

echo "$LARGEST_ITEMS"

# ------------------------------------------
# SAVE SYSTEM ANALYSIS REPORT
# ------------------------------------------

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
REPORT_FILE="$REPORT_DIR/system_analysis_$TIMESTAMP.txt"

{
    echo "=========================================="
    echo "       SYSTEM ANALYSIS REPORT"
    echo "=========================================="
    echo "Date and Time: $(date)"

    echo
    echo "RUNNING PROCESSES"
    echo "$PROCESS_LIST"

    echo
    echo "PROCESS SEARCH"
    echo "Search name: $PROCESS_NAME"
    echo "Result: $PROCESS_STATUS"
    echo "$PROCESS_RESULT"

    echo
    echo "SERVICE MONITORING"
    echo "Service: $SERVICE_NAME"
    echo "Status: $SERVICE_STATUS"
    echo "Active state: ${ACTIVE_STATE:-unknown}"
    echo "Sub-state: ${SUB_STATE:-unknown}"

    echo
    echo "DISK UTILIZATION"
    echo "Directory: $TARGET_DIR"
    echo "Filesystem: $FILESYSTEM"
    echo "Total: $DISK_TOTAL"
    echo "Used: $DISK_USED"
    echo "Free: $DISK_FREE"
    echo "Usage: $DISK_PERCENT"
    echo "$DISK_WARNING"

    echo
    echo "LARGEST FILES/DIRECTORIES"
    echo "$LARGEST_ITEMS"

    echo
    echo "=========================================="
    echo "       END OF SYSTEM ANALYSIS"
    echo "=========================================="
} > "$REPORT_FILE"

echo
echo "=========================================="
echo "Analysis completed successfully."
echo "Report saved to:"
echo "$REPORT_FILE"
echo "=========================================="
