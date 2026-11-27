#!/bin/bash

# Linux Administration Toolkit - Automated Maintenance

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

TEMP_DIR="$PROJECT_DIR/maintenance_demo/temp_files"
REVIEW_DIR="$PROJECT_DIR/maintenance_demo/review"
LOG_DIR="$PROJECT_DIR/logs"
BACKUP_DIR="$PROJECT_DIR/backups"
REPORT_DIR="$PROJECT_DIR/reports"

TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
REPORT_FILE="$REPORT_DIR/maintenance_${TIMESTAMP}.txt"

mkdir -p "$REPORT_DIR" "$REVIEW_DIR" "$BACKUP_DIR"

echo "========================================" 
echo "       AUTOMATED MAINTENANCE TOOL"
echo "========================================"
echo "Date: $(date)"
echo "Report: $REPORT_FILE"
echo "----------------------------------------"

{
    echo "LINUX ADMIN TOOLKIT - MAINTENANCE REPORT"
    echo "Date: $(date)"
    echo "========================================"
} > "$REPORT_FILE"

record() {
    echo "$1"
    echo "$1" >> "$REPORT_FILE"
}

scan_demo() {
    record ""
    record "TASK 1: DEMO TEMPORARY FILE SCAN"

    if [[ ! -d "$TEMP_DIR" ]]; then
        record "FAILED: Demo temporary directory not found."
        return 1
    fi

    local count=0

    while IFS= read -r -d '' file; do
        record "Eligible file: ${file#"$PROJECT_DIR"/}"
        ((count++))
    done < <(find "$TEMP_DIR" -maxdepth 1 -type f -name '*.tmp' -print0)

    record "Total eligible files: $count"
    record "Status: SCAN COMPLETED"
}

cleanup_demo() {
    record ""
    record "TASK 2: DEMO FILE CLEANUP"

    if [[ ! -d "$TEMP_DIR" || ! -d "$REVIEW_DIR" ]]; then
        record "FAILED: Demo or review directory is missing."
        return 1
    fi

    local files=()
    mapfile -d '' files < <(
        find "$TEMP_DIR" -maxdepth 1 -type f -name '*.tmp' -print0
    )

    if [[ ${#files[@]} -eq 0 ]]; then
        record "No eligible files found."
        return 0
    fi

    echo ""
    echo "The following files will be moved to the review folder:"
    printf '%s\n' "${files[@]##*/}"

    read -r -p "Do you want to move these files? (yes/no): " answer

    if [[ "$answer" != "yes" ]]; then
        record "Cleanup cancelled by user."
        return 0
    fi

    local file
    for file in "${files[@]}"; do
        if mv -- "$file" "$REVIEW_DIR/"; then
            record "MOVED: $(basename "$file")"
        else
            record "FAILED to move: $(basename "$file")"
        fi
    done

    record "Status: CLEANUP TASK FINISHED"
}

archive_old_logs() {
    record ""
    record "TASK 3: OLD PROJECT LOG ARCHIVING"

    if [[ ! -d "$LOG_DIR" ]]; then
        record "FAILED: Log directory not found."
        return 1
    fi

    local old_logs=()
    mapfile -d '' old_logs < <(
        find "$LOG_DIR" -maxdepth 1 -type f -name '*.log' -mtime +7 -print0
    )

    if [[ ${#old_logs[@]} -eq 0 ]]; then
        record "No log files older than 7 days found."
        record "Status: NOTHING TO ARCHIVE"
        return 0
    fi

    local archive="$BACKUP_DIR/maintenance_logs_${TIMESTAMP}.tar.gz"

    if tar -czf "$archive" -C "$LOG_DIR" \
        -- "${old_logs[@]##*/}"; then
        record "Archive created: ${archive#"$PROJECT_DIR"/}"
        record "Archived files:"
        printf '%s\n' "${old_logs[@]##*/}" | tee -a "$REPORT_FILE"
        record "Status: ARCHIVE COMPLETED"
    else
        record "FAILED: Could not create log archive."
        return 1
    fi
}

scheduled_run() {
    record ""
    record "AUTOMATED / SCHEDULED MAINTENANCE RUN"
    scan_demo
    archive_old_logs
    record "Scheduled tasks completed."
}

show_menu() {
    echo ""
    echo "============= MAINTENANCE MENU ============="
    echo "1. Scan demo temporary folder (dry run)"
    echo "2. Cleanup demo files (confirmation required)"
    echo "3. Archive logs older than 7 days"
    echo "4. Run all maintenance tasks"
    echo "5. Exit"
    echo "============================================"
}

if [[ "$1" == "--scheduled" ]]; then
    scheduled_run
    echo ""
    echo "Scheduled maintenance completed."
    echo "Report saved: $REPORT_FILE"
    exit 0
fi

while true; do
    show_menu
    read -r -p "Enter your choice (1-5): " choice

    case "$choice" in
        1) scan_demo ;;
        2) cleanup_demo ;;
        3) archive_old_logs ;;
        4)
            scan_demo
            cleanup_demo
            archive_old_logs
            ;;
        5)
            record "Maintenance menu closed."
            echo "Report saved: $REPORT_FILE"
            exit 0
            ;;
        *)
            echo "ERROR: Invalid choice. Please enter a number from 1 to 5."
            record "Invalid menu choice entered: $choice"
            ;;
    esac
done
