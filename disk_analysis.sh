#!/bin/bash

# Linux Administration Toolkit - Disk Analysis

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPORT_DIR="$PROJECT_DIR/reports"

echo
echo "=========================================="
echo "          DISK UTILIZATION ANALYSIS"
echo "=========================================="

read -r -p "Enter directory to analyze [$PROJECT_DIR]: " TARGET_DIR
TARGET_DIR=${TARGET_DIR:-$PROJECT_DIR}

if [[ "$TARGET_DIR" != /* ]]; then
    TARGET_DIR="$PROJECT_DIR/$TARGET_DIR"
fi

if [[ ! -d "$TARGET_DIR" || ! -r "$TARGET_DIR" ]]; then
    echo "ERROR: Directory does not exist or is not readable."
    exit 1
fi

DISK_INFO=$(df -hP "$TARGET_DIR" | awk 'NR==2 {
    print $1, $2, $3, $4, $5
}')

read -r FILESYSTEM DISK_TOTAL DISK_USED DISK_FREE DISK_PERCENT <<< "$DISK_INFO"

DISK_NUMBER=${DISK_PERCENT%\%}

if [[ "$DISK_NUMBER" -ge 80 ]]; then
    DISK_WARNING="WARNING: Disk usage is 80% or above"
else
    DISK_WARNING="Disk usage is below 80%"
fi

LARGEST_ITEMS=$(du -ah "$TARGET_DIR" 2>/dev/null |
    sort -hr | head -n 10)

echo
echo "Filesystem     : $FILESYSTEM"
echo "Total space    : $DISK_TOTAL"
echo "Used space     : $DISK_USED"
echo "Free space     : $DISK_FREE"
echo "Usage          : $DISK_PERCENT"
echo "$DISK_WARNING"

echo
echo "========== LARGEST FILES/DIRECTORIES =========="
echo "$LARGEST_ITEMS"

mkdir -p "$REPORT_DIR"

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
REPORT_FILE="$REPORT_DIR/disk_analysis_${TIMESTAMP}.txt"

{
    echo "DISK UTILIZATION ANALYSIS REPORT"
    echo "Date: $(date)"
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
} > "$REPORT_FILE"

echo
echo "Disk analysis completed successfully."
echo "Report saved: $REPORT_FILE"
