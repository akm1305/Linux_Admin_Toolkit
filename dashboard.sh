#!/bin/bash

# Linux Administration Toolkit - Main Dashboard

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

echo "=========================================="
echo "       LINUX ADMINISTRATION TOOLKIT"
echo "=========================================="
echo "Project Directory: $PROJECT_DIR"
echo "Date: $(date)"

# Display the main dashboard menu
show_menu() {
    echo
    echo "=========================================="
    echo "             MAIN MENU"
    echo "=========================================="
    echo "1. File Backup"
    echo "2. File Restoration"
    echo "3. System Monitoring Dashboard"
    echo "4. Log File Analysis"
    echo "5. Process and Service Monitoring"
    echo "6. Disk Utilization Analysis"
    echo "7. Automated System Maintenance"
    echo "8. Generate Complete System Report"
    echo "9. Exit"
    echo "=========================================="
}
# Pause before returning to the main menu
pause_menu() {
    echo
    read -r -p "Press Enter to return to the main menu..."
}
# Execute the selected dashboard operation
run_option() {
    case "$choice" in

        1)
            echo
            echo "Starting File Backup..."
            bash "$PROJECT_DIR/backup.sh" backup
            ;;

        2)
            echo
            echo "Starting File Restoration..."
            bash "$PROJECT_DIR/backup.sh" restore
            ;;

        3)
            echo
            echo "Starting System Monitoring Dashboard..."
            bash "$PROJECT_DIR/monitor.sh"
            ;;

        4)
            echo
            echo "Starting Log File Analysis..."
            bash "$PROJECT_DIR/log_analyzer.sh"
            ;;

        5)
            echo
            echo "Starting Process and Service Monitoring..."
            bash "$PROJECT_DIR/process_monitor.sh"
            ;;

        6)
            echo
            echo "Starting Disk Utilization Analysis..."
            bash "$PROJECT_DIR/disk_analysis.sh"
            ;;

        7)
            echo
            echo "Starting Automated System Maintenance..."
            bash "$PROJECT_DIR/maintenance.sh"
            ;;

    esac
}
# Generate a complete system report
generate_complete_report() {

    REPORT_DIR="$PROJECT_DIR/reports"
    mkdir -p "$REPORT_DIR"

    TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
    COMPLETE_REPORT="$REPORT_DIR/complete_system_report_${TIMESTAMP}.txt"

    echo
    echo "Generating Complete System Report..."

    {
        echo "=========================================="
        echo "       COMPLETE SYSTEM REPORT"
        echo "=========================================="
        echo "Date and Time: $(date)"
        echo "Hostname: $(hostname)"
        echo "Kernel: $(uname -r)"
        echo

        echo "========== SYSTEM UPTIME =========="
        uptime
        echo

        echo "========== MEMORY UTILIZATION =========="
        free -h
        echo

        echo "========== DISK UTILIZATION =========="
        df -h
        echo

        echo "========== TOP 5 CPU PROCESSES =========="
        ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6
        echo

        echo "========== LATEST MODULE REPORTS =========="
        find "$REPORT_DIR" -maxdepth 1 -type f \
            ! -name "complete_system_report_*" \
            -printf '%TY-%Tm-%Td %TH:%TM  %f\n' |
            sort -r | head -n 15
        echo

        echo "========== PROJECT LOG FILES =========="
        if compgen -G "$PROJECT_DIR/logs/*" > /dev/null; then
            ls -lh "$PROJECT_DIR/logs/"
        else
            echo "No project log files found."
        fi

        echo
        echo "=========================================="
        echo "       END OF SYSTEM REPORT"
        echo "=========================================="

    } > "$COMPLETE_REPORT"

    echo
    echo "Complete System Report generated successfully!"
    echo "Report saved at:"
    echo "$COMPLETE_REPORT"
}
# Main dashboard loop
while true
do
    show_menu

    read -r -p "Enter your choice (1-9): " choice

    case "$choice" in

        1|2|3|4|5|6|7)
            run_option
            pause_menu
            ;;

        8)
            generate_complete_report
            pause_menu
            ;;

        9)
            echo
            echo "Thank you for using Linux Administration Toolkit!"
            echo "Exiting dashboard..."
            exit 0
            ;;

        *)
            echo
            echo "ERROR: Invalid choice!"
            echo "Please enter a number between 1 and 9."
            pause_menu
            ;;

    esac
done
