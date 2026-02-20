# Attendance Tracker Deployment Agent

An automated shell script for bootstrapping the Student Attendance Tracker project with proper directory structure, configuration management, and error handling.

## Overview

This project automates the setup of a Python-based student attendance tracking system. It demonstrates Infrastructure as Code (IaC) principles by creating a reproducible, reliable, and efficient deployment process.

## Features

- **Automated Directory Creation**: Creates a complete project structure with all necessary files
- **Dynamic Configuration**: Allows customization of attendance thresholds via command-line input
- **Signal Handling**: Gracefully handles interruptions (Ctrl+C) by archiving incomplete work
- **Environment Validation**: Checks for Python 3 installation and verifies directory structure
- **Stream Editing**: Uses `sed` for in-place configuration file updates

## Prerequisites

- Bash shell (Linux/macOS/WSL)
- `tar` command (for archive creation)
- Python 3 (optional, for running the attendance checker)

## Installation

1. Clone this repository:
```bash
git clone https://github.com/teddyntawe-ALU/deploy_agent_teddyntawe-ALU.git
cd deploy_agent_teddyntawe-ALU
```

2. Make the script executable:
```bash
chmod +x setup_project.sh
```

## Usage

### Basic Setup

Run the script:
```bash
./setup_project.sh
```

You will be prompted for:
1. **Project identifier**: A unique name for your project (e.g., "fall2024", "spring2026")
2. **Threshold updates**: Option to customize warning and failure attendance percentages

### Example Session
```bash
$ ./setup_project.sh
==========================================
  Attendance Tracker Project Setup
==========================================

Enter project identifier (e.g., 'fall2024'): spring2026

📁 Creating project directory: attendance_tracker_spring2026
✅ Directory structure created
📝 Creating attendance_checker.py...
✅ attendance_checker.py created
[...]

Would you like to update attendance thresholds? (y/n): y

Current thresholds:
  - Warning: 75%
  - Failure: 50%

Enter new WARNING threshold (default 75): 80
Enter new FAILURE threshold (default 50): 60
✅ Thresholds updated to Warning: 80%, Failure: 60%

[...]

✅ Setup Complete!
```

### Running the Attendance Checker

After setup completes:
```bash
cd attendance_tracker_YOUR_IDENTIFIER
python3 attendance_checker.py
```

## Archive Feature (Signal Trap)

If you need to interrupt the script during execution (e.g., to cancel setup), press **Ctrl+C**. The script will:

1. Catch the SIGINT signal
2. Create a tar archive of the incomplete project: `attendance_tracker_YOUR_IDENTIFIER_archive.tar.gz`
3. Delete the incomplete directory
4. Exit gracefully

### Example Interrupt Handling
```bash
$ ./setup_project.sh
[... setup in progress ...]
^C
⚠️  Script interrupted! Archiving current state...
✅ Archive created: attendance_tracker_spring2026_archive.tar.gz
🗑️  Incomplete directory removed
👋 Exiting...
```

To restore from an archive:
```bash
tar -xzf attendance_tracker_YOUR_IDENTIFIER_archive.tar.gz
```

## Project Structure

After successful setup, the directory structure will be:
```
attendance_tracker_YOUR_IDENTIFIER/
├── attendance_checker.py       # Main Python application
├── Helpers/
│   ├── assets.csv             # Student attendance data
│   └── config.json            # Configuration settings
└── reports/
    └── reports.log            # Alert logs
```

## Configuration Files

### config.json
```json
{
    "thresholds": {
        "warning": 75,
        "failure": 50
    },
    "run_mode": "live",
    "total_sessions": 15
}
```

- **warning**: Percentage below which students receive a warning
- **failure**: Percentage below which students are notified of failing status
- **run_mode**: "live" (sends alerts) or "dry_run" (test mode)
- **total_sessions**: Total number of class sessions

### assets.csv

Sample student data:
```csv
Email,Names,Attendance Count,Absence Count
alice@example.com,Alice Johnson,14,1
bob@example.com,Bob Smith,7,8
charlie@example.com,Charlie Davis,4,11
diana@example.com,Diana Prince,15,0
```

## Script Features Explained

### 1. Signal Trapping
```bash
trap cleanup_on_interrupt SIGINT
```
Catches Ctrl+C and executes cleanup function.

### 2. Stream Editing with sed
```bash
sed -i "s/\"warning\": [0-9]*/\"warning\": $WARNING_THRESHOLD/" "$CONFIG_FILE"
```
Updates JSON values in-place without manual editing.

### 3. Environment Validation
```bash
if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version)
    echo "✅ $PYTHON_VERSION found"
fi
```
Checks for Python 3 availability before completing setup.

### 4. Directory Structure Validation
Verifies all required files exist before declaring success.

## Troubleshooting

### Script won't run
```bash
chmod +x setup_project.sh
```

### Directory already exists
Delete or rename the existing directory:
```bash
rm -rf attendance_tracker_YOUR_IDENTIFIER
```

### Python 3 not found
Install Python 3:
- **Ubuntu/Debian**: `sudo apt-get install python3`
- **macOS**: `brew install python3`
- **Windows**: Use WSL or download from python.org

## Learning Objectives Demonstrated

1. **Shell Scripting Mastery**: Directory creation, file manipulation, user input, conditionals
2. **Problem-Solving**: Signal handling, error checking, validation logic
3. **Version Control**: Proper Git repository structure and documentation
4. **Professional Documentation**: Clear README with examples and troubleshooting

## Author

Created as part of ALU Software Engineering coursework.

## License

This project is for educational purposes.
