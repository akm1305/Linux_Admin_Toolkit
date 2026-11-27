
#!/bin/bash

# Linux Log File Analyzer

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPORT_DIR="$PROJECT_DIR/reports"

mkdir -p "$REPORT_DIR"

echo
echo "===================================="
echo "         LOG FILE ANALYZER"
echo "===================================="

read -r -p "Enter log file path [sample_data/sample_log.txt]: " LOG_FILE

# Use default sample log when input is empty
if [ -z "$LOG_FILE" ]; then
    LOG_FILE="$PROJECT_DIR/sample_data/sample_log.txt"
elif [[ "$LOG_FILE" != /* ]]; then
    LOG_FILE="$PROJECT_DIR/$LOG_FILE"
fi

# Validate log file
if [ ! -f "$LOG_FILE" ] || [ ! -r "$LOG_FILE" ]; then
    echo "ERROR: Log file does not exist or is not readable."
    exit 1
fi

# Count errors and warnings (case-insensitive)
ERROR_COUNT=$(grep -ic "error" "$LOG_FILE" || true)
WARNING_COUNT=$(grep -ic "warning" "$LOG_FILE" || true)

# Handle empty files
if [ ! -s "$LOG_FILE" ]; then
    ERROR_COUNT=0
    WARNING_COUNT=0
fi

# Get recent matching entries
RECENT_ENTRIES=$(grep -iE "error|warning" "$LOG_FILE" | tail -n 5 || true)

# Create timestamped report
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
REPORT_FILE="$REPORT_DIR/log_analysis_$TIMESTAMP.txt"

{
    echo "===================================="
    echo "          LOG ANALYSIS REPORT"
    echo "===================================="
    echo "Date and Time : $(date)"
    echo "Log File      : $LOG_FILE"
    echo
    echo "Total Errors   : $ERROR_COUNT"
    echo "Total Warnings : $WARNING_COUNT"
    echo
    echo "Recent Error/Warning Entries:"
    echo "------------------------------------"

    if [ -n "$RECENT_ENTRIES" ]; then
        echo "$RECENT_ENTRIES"
    else
        echo "No error or warning entries found."
    fi

    echo "===================================="
} > "$REPORT_FILE"

# Display results
echo
echo "========== ANALYSIS SUMMARY =========="
echo "Log File       : $LOG_FILE"
echo "Total Errors   : $ERROR_COUNT"
echo "Total Warnings : $WARNING_COUNT"

echo
echo "Recent matching entries:"
if [ -n "$RECENT_ENTRIES" ]; then
    echo "$RECENT_ENTRIES"
else
    echo "No error or warning entries found."
fi

echo
echo "Report saved successfully:"
echo "$REPORT_FILE"
echo "===================================="
