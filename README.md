
# Linux System Administration & Automation Toolkit

## Project Information

| Detail | Description |
|---|---|
| Project Title | Linux System Administration & Automation Toolkit |
| Course Code | SECSE002 |
| Program | MCA |
| Semester | Semester I |
| Academic Year | 2026–2027 |
| Operating System | Ubuntu Linux (WSL2) |
| Scripting Language | Bash Shell Scripting |

---

## 1. Project Overview

The Linux System Administration & Automation Toolkit is a menu-driven Bash scripting project developed to automate common Linux system administration activities.

The project integrates multiple administrative operations into a single dashboard. It provides functionality for file backup and restoration, system monitoring, log file analysis, process and service monitoring, disk utilization analysis, automated maintenance, and complete system report generation.

The main objective is to simplify repetitive Linux administration tasks through shell scripting and automation.

## 2. Project Objectives

The main objectives of this project are:

- To automate common Linux system administration tasks.
- To create and restore compressed file backups.
- To monitor CPU, memory, and disk utilization.
- To analyze system log files and identify errors and warnings.
- To monitor running processes and system services.
- To analyze disk usage and identify large files and directories.
- To automate temporary file cleanup and log archiving.
- To implement scheduled maintenance using cron.
- To generate timestamped reports.
- To integrate all modules into a single menu-driven dashboard.
- To implement input validation and error handling.

## 3. Technologies and Tools Used

| Technology | Purpose |
|---|---|
| Ubuntu Linux | Operating system |
| WSL2 | Linux environment on Windows |
| Bash | Shell scripting |
| Nano | Script and file editing |
| tar | Backup and archive creation |
| gzip | Archive compression and verification |
| cron | Scheduled task automation |
| ps | Process monitoring |
| systemctl | Service status checking |
| df | Disk utilization |
| du | Directory and file size analysis |
| free | Memory utilization |
| grep | Log filtering and searching |
| find | File searching |
| sort | Sorting report data |

## 4. Project Modules

### Module 1: File Backup and Restoration

**Script:** `backup.sh`

This module provides functionality for creating compressed backups and restoring files.

Features:

- Create compressed `.tar.gz` backup archives.
- Select source directories for backup.
- Store backup archives in the backups directory.
- Restore files from existing backup archives.
- Verify archive integrity using gzip.
- Handle invalid source directories.
- Handle missing or invalid backup archives.
- Prevent restoration into an existing non-empty destination.

Commands:

```bash
bash backup.sh backup
bash backup.sh restore
bash backup.sh menu
```

### Module 2: System Monitoring and Log File Analysis

**Scripts:** `monitor.sh` and `log_analyzer.sh`

#### A. System Monitoring

Features:

- Display system hostname.
- Display Linux kernel information.
- Display system uptime.
- Calculate CPU utilization.
- Display total, used, and available memory.
- Display total, used, and available disk space.
- Show resource utilization warnings when configured thresholds are exceeded.

Run:

```bash
bash monitor.sh
```

#### B. Log File Analysis

Features:

- Accept a log file path from the user.
- Validate whether the file exists and is readable.
- Count ERROR entries.
- Count WARNING entries.
- Display recent matching log entries.
- Handle empty log files.
- Generate timestamped analysis reports.

Run:

```bash
bash log_analyzer.sh
```

### Module 3: Process, Service and Disk Analysis

**Scripts:** `process_monitor.sh` and `disk_analysis.sh`

#### A. Process and Service Monitoring

Features:

- Display the top five CPU-consuming processes.
- Search for a specific process by name.
- Display whether the requested process is running.
- Check system service status.
- Identify active, inactive, failed, or unavailable services.
- Display disk utilization.
- Identify the largest files and directories.
- Generate timestamped system analysis reports.

Run:

```bash
bash process_monitor.sh
```

#### B. Disk Utilization Analysis

Features:

- Accept a target directory.
- Validate directory existence and readability.
- Display filesystem disk usage.
- Calculate disk utilization percentage.
- Display a warning when usage reaches the configured threshold.
- Identify the top ten largest files and directories.
- Generate a timestamped disk analysis report.

Run:

```bash
bash disk_analysis.sh
```

### Module 4: Automated System Maintenance

**Script:** `maintenance.sh`

This module automates selected maintenance operations within the project environment.

Features:

- Scan the dedicated temporary files directory.
- Identify eligible temporary files.
- Display files before cleanup.
- Provide a dry-run option.
- Ask for confirmation before moving files.
- Move approved files into the review directory.
- Archive older project-generated log files.
- Generate timestamped maintenance reports.
- Support scheduled execution through cron.
- Handle invalid menu selections.

Run:

```bash
bash maintenance.sh
```

Run scheduled maintenance manually:

```bash
bash maintenance.sh --scheduled
```

### Module 5: Main Dashboard and Integration

**Script:** `dashboard.sh`

The dashboard acts as the central entry point for the entire project.

Features:

- Display a numbered menu.
- Connect all individual project modules.
- Execute operations according to user selection.
- Return to the main menu after completing an operation.
- Handle invalid menu choices without crashing.
- Generate a complete system report.
- Display report locations and confirmation messages.
- Exit the application safely.

Run:

```bash
./dashboard.sh
```

#### Main Dashboard Menu

```text
==========================================
       LINUX ADMINISTRATION TOOLKIT
==========================================

1. File Backup
2. File Restoration
3. System Monitoring Dashboard
4. Log File Analysis
5. Process and Service Monitoring
6. Disk Utilization Analysis
7. Automated System Maintenance
8. Generate Complete System Report
9. Exit

==========================================
```

## 5. Project Directory Structure

```text
Linux_Admin_Toolkit/
│
├── README.md
│
├── dashboard.sh
├── backup.sh
├── monitor.sh
├── log_analyzer.sh
├── process_monitor.sh
├── disk_analysis.sh
├── maintenance.sh
│
├── backups/
│   ├── StudentFiles_*.tar.gz
│   └── maintenance_logs_*.tar.gz
│
├── restored/
│   └── StudentFiles/
│
├── restored_dashboard_test/
│   └── StudentFiles/
│
├── sample_data/
│   ├── StudentFiles/
│   │   ├── student1.txt
│   │   ├── student2.txt
│   │   └── student3.txt
│   │
│   └── sample_log.txt
│
├── reports/
│   ├── complete_system_report_*.txt
│   ├── disk_analysis_*.txt
│   ├── log_analysis_*.txt
│   ├── maintenance_*.txt
│   └── system_analysis_*.txt
│
├── logs/
│   ├── backup_restore.log
│   └── maintenance_demo_old.log
│
├── maintenance_demo/
│   ├── temp_files/
│   └── review/
│
└── screenshots/
```

Note: The asterisk (`*`) represents timestamped filenames generated during execution.

## 6. System Requirements

Hardware and software requirements:

- Windows system capable of running WSL2, or a Linux computer.
- Ubuntu Linux distribution.
- Bash shell.
- Minimum 2 GB RAM recommended.
- Sufficient storage space for backup archives and reports.
- Standard Linux command-line utilities.
- Cron service for scheduled maintenance.

## 7. Installation and Execution Instructions

### Step 1: Open Ubuntu Terminal

Start Ubuntu using Windows Terminal or the Start menu.

### Step 2: Navigate to the Project Directory

```bash
cd ~/Linux_Admin_Toolkit
```

### Step 3: Verify Project Files

```bash
ls -l
```

### Step 4: Give Executable Permissions

```bash
chmod +x *.sh
```

### Step 5: Check Shell Script Syntax

```bash
for script in *.sh; do
    echo "Checking $script ..."
    bash -n "$script" || exit 1
done

echo "SUCCESS: All shell scripts passed syntax checks."
```

### Step 6: Start the Main Dashboard

```bash
./dashboard.sh
```

### Step 7: Select an Operation

Enter a number between 1 and 9 to execute the required operation.

### Step 8: Exit the Application

Select option 9 to exit the dashboard.

## 8. Testing and Validation

The project modules were tested using normal inputs, invalid inputs, and boundary conditions.

| Test Case | Expected Result |
|---|---|
| File backup | Backup archive created successfully |
| Archive integrity | Archive passes gzip verification |
| File restoration | Files restored successfully |
| Existing destination | Restoration prevented when destination is non-empty |
| System monitoring | CPU, memory, and disk information displayed |
| Normal log file | Errors and warnings counted |
| Empty log file | Zero errors and warnings displayed |
| Invalid log path | Appropriate error message displayed |
| Process search | Existing process identified |
| Missing process | Not-found message displayed |
| Service check | Service status identified |
| Invalid service | Unavailable status handled |
| Invalid directory | Appropriate error message displayed |
| Maintenance dry-run | Eligible files listed without modification |
| Cleanup confirmation | Approved files moved to review directory |
| Cleanup cancellation | Files remain unchanged |
| Log archiving | Archive created and verified |
| Scheduled maintenance | Maintenance report generated |
| Complete system report | Report generated successfully |
| Invalid dashboard input | Error displayed and menu shown again |
| Dashboard exit | Application exits cleanly |
| Script syntax validation | All seven scripts pass `bash -n` |

All seven shell scripts passed Bash syntax validation during final testing.

## 9. Output and Report Management

The project stores generated output in separate directories.

| Directory | Purpose |
|---|---|
| `backups/` | Stores compressed backup archives |
| `restored/` | Stores restored backup files |
| `restored_dashboard_test/` | Stores dashboard restoration test files |
| `sample_data/` | Stores sample input files and log data |
| `reports/` | Stores timestamped analysis and system reports |
| `logs/` | Stores project activity logs |
| `maintenance_demo/` | Stores maintenance demonstration files |
| `screenshots/` | Stores project execution screenshots |

## 10. Safety and Error Handling

The toolkit follows basic safety practices:

- Validates file and directory paths before operations.
- Checks whether files are readable.
- Provides meaningful error messages.
- Uses a dedicated demonstration directory for cleanup testing.
- Provides dry-run functionality before cleanup.
- Requires confirmation before moving eligible files.
- Avoids unrestricted destructive file deletion.
- Verifies backup archive integrity.
- Generates reports for tracking operations.
- Handles invalid dashboard input without terminating unexpectedly.

## 11. Learning Outcomes

Through this project, the following concepts were implemented:

- Linux file and directory management.
- Bash variables and functions.
- Conditional statements.
- Loops and case statements.
- User input handling.
- Command-line arguments.
- File redirection and pipelines.
- Process and service management.
- System resource monitoring.
- Log file analysis.
- File compression and archiving.
- Cron scheduling.
- Error handling and validation.
- Report generation.
- Integration of multiple shell scripts.

## 12. Conclusion

The Linux System Administration & Automation Toolkit successfully integrates multiple Linux administration activities into a single menu-driven Bash application.

The project demonstrates practical implementation of Linux commands, shell scripting, file management, backup and restoration, system monitoring, log analysis, process management, disk analysis, scheduled automation, and report generation.

The modular design makes the toolkit easier to execute, maintain, test, and extend.

The project provides practical experience in Linux system administration and Bash automation.

---

**End of Project Documentation**
