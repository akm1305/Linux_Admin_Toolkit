
#!/bin/bash

# Linux Administration Toolkit
# Module 1: File Backup and Restoration

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$PROJECT_DIR/backups"
RESTORE_DIR="$PROJECT_DIR/restored"
LOG_DIR="$PROJECT_DIR/logs"
ACTIVITY_LOG="$LOG_DIR/backup_restore.log"

# Create required project directories
mkdir -p "$BACKUP_DIR" "$RESTORE_DIR" "$LOG_DIR"

# Record backup and restoration activities
write_log() {
    local operation="$1"
    local status="$2"
    local details="$3"

    echo "$(date '+%Y-%m-%d %H:%M:%S') | $operation | $status | $details" >> "$ACTIVITY_LOG"
}

# Function to create a compressed backup
create_backup() {
    echo
    echo "========== FILE BACKUP =========="

    read -r -p "Enter source directory: " source_input

    if [[ ! -d "$source_input" || ! -r "$source_input" ]]; then
        echo "ERROR: Source directory does not exist or is not readable."
        write_log "BACKUP" "FAILED" "Invalid source: $source_input"
        return 1
    fi

    local source_dir
    source_dir="$(cd -- "$source_input" 2>/dev/null && pwd -P)" || {
        echo "ERROR: Unable to access source directory."
        write_log "BACKUP" "FAILED" "Cannot access: $source_input"
        return 1
    }

    read -r -p "Enter backup destination [backups]: " destination
    destination="${destination:-$BACKUP_DIR}"

    if ! mkdir -p -- "$destination"; then
        echo "ERROR: Unable to create backup destination."
        write_log "BACKUP" "FAILED" "Destination error: $destination"
        return 1
    fi

    if [[ ! -d "$destination" || ! -w "$destination" ]]; then
        echo "ERROR: Backup destination is not writable."
        write_log "BACKUP" "FAILED" "Not writable: $destination"
        return 1
    fi

    local source_parent
    local source_name
    local timestamp
    local archive_path

    source_parent="$(dirname -- "$source_dir")"
    source_name="$(basename -- "$source_dir")"
    timestamp="$(date '+%Y%m%d_%H%M%S')"
    archive_path="$destination/${source_name}_${timestamp}.tar.gz"

    if tar -czf "$archive_path" -C "$source_parent" "$source_name" &&
       gzip -t "$archive_path" &&
       tar -tzf "$archive_path" > /dev/null; then

        echo
        echo "BACKUP SUCCESSFUL"
        echo "Backup filename : $(basename -- "$archive_path")"
        echo "Destination     : $archive_path"
        echo "Creation time   : $(date '+%Y-%m-%d %H:%M:%S')"
        echo "Archive status  : Verified"

        write_log "BACKUP" "SUCCESS" "$archive_path"
        return 0
    else
        echo "ERROR: Backup creation or verification failed."
        rm -f -- "$archive_path"
        write_log "BACKUP" "FAILED" "$archive_path"
        return 1
    fi
}

# Function to restore a selected backup
restore_backup() {
    echo
    echo "========== FILE RESTORATION =========="

    local -a archives
    mapfile -t archives < <(
        find "$BACKUP_DIR" -maxdepth 1 -type f -name '*.tar.gz' | sort
    )

    if [[ ${#archives[@]} -eq 0 ]]; then
        echo "No backup archives are available."
        write_log "RESTORE" "FAILED" "No archives available"
        return 1
    fi

    echo "Available backups:"
    local i
    for i in "${!archives[@]}"; do
        printf "%d. %s\n" "$((i + 1))" "$(basename -- "${archives[$i]}")"
    done

    local choice
    read -r -p "Select backup number: " choice

    if [[ ! "$choice" =~ ^[0-9]+$ ]] ||
       (( choice < 1 || choice > ${#archives[@]} )); then
        echo "ERROR: Invalid backup selection."
        write_log "RESTORE" "FAILED" "Invalid selection: $choice"
        return 1
    fi

    local archive="${archives[$((choice - 1))]}"

    if ! gzip -t "$archive" || ! tar -tzf "$archive" > /dev/null; then
        echo "ERROR: Archive is invalid or corrupted."
        write_log "RESTORE" "FAILED" "Invalid archive: $archive"
        return 1
    fi

    echo "Archive integrity: Verified"

    local destination
    read -r -p "Enter restoration destination [restored]: " destination
    destination="${destination:-$RESTORE_DIR}"

    if ! mkdir -p -- "$destination"; then
        echo "ERROR: Cannot create restoration destination."
        write_log "RESTORE" "FAILED" "Cannot create: $destination"
        return 1
    fi

    if [[ ! -w "$destination" ]]; then
        echo "ERROR: Restoration destination is not writable."
        write_log "RESTORE" "FAILED" "Not writable: $destination"
        return 1
    fi

    if [[ -n "$(find "$destination" -mindepth 1 -print -quit)" ]]; then
        echo "ERROR: Destination is not empty."
        echo "Choose an empty folder to avoid overwriting files."
        write_log "RESTORE" "FAILED" "Destination not empty: $destination"
        return 1
    fi

    if tar -xzf "$archive" -C "$destination"; then
        echo
        echo "RESTORATION SUCCESSFUL"
        echo "Archive       : $(basename -- "$archive")"
        echo "Restored to   : $destination"
        echo "Restored contents:"
        find "$destination" -maxdepth 3 -print

        write_log "RESTORE" "SUCCESS" "$archive -> $destination"
        return 0
    else
        echo "ERROR: Restoration failed."
        write_log "RESTORE" "FAILED" "$archive"
        return 1
    fi
}

# Main menu
show_menu() {
    while true; do
        echo
        echo "===================================="
        echo "       FILE BACKUP AND RESTORE"
        echo "===================================="
        echo "1. Create Backup"
        echo "2. Restore Backup"
        echo "3. Exit"
        echo "===================================="

        read -r -p "Enter your choice: " choice

        case "$choice" in
            1) create_backup ;;
            2) restore_backup ;;
            3)
                echo "Exiting backup utility."
                break
                ;;
            *)
                echo "Invalid choice. Please select 1, 2 or 3."
                ;;
        esac
    done
}

# Support both standalone menu and main dashboard integration
case "${1:-menu}" in
    backup)
        create_backup
        ;;
    restore)
        restore_backup
        ;;
    menu)
        show_menu
        ;;
    *)
        echo "Usage: bash backup.sh [backup|restore|menu]"
        exit 1
        ;;
esac
