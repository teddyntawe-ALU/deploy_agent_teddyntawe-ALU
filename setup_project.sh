
#!/usr/bin/env bash
# This script automates the setup of the Student Attendance Tracker project

# Trap function to handle SIGINT (Ctrl+C)
cleanup_on_interrupt() {
    echo ""
    echo "⚠️  Script interrupted! Archiving current state..."
    
    if [ -d "$PROJECT_DIR" ]; then
        # Create archive name
        ARCHIVE_NAME="${PROJECT_DIR}_archive"
        
        # Create tar archive
        tar -czf "${ARCHIVE_NAME}.tar.gz" "$PROJECT_DIR"
        echo "✅ Archive created: ${ARCHIVE_NAME}.tar.gz"
        
        # Remove incomplete directory
        rm -rf "$PROJECT_DIR"
        echo "🗑️  Incomplete directory removed"
    fi
    
    echo "👋 Exiting..."
    exit 1
}

# Set up the trap for SIGINT
trap cleanup_on_interrupt SIGINT

# Welcome message
echo "=========================================="
echo "  Attendance Tracker Project Setup"
echo "=========================================="
echo ""

# Step 1: Get project name from user
read -p "Enter project identifier (e.g., 'fall2024'): " PROJECT_INPUT

if [ -z "$PROJECT_INPUT" ]; then
    echo "❌ Error: Project identifier cannot be empty!"
    exit 1
fi

PROJECT_DIR="attendance_tracker_${PROJECT_INPUT}"

# Check if directory already exists
if [ -d "$PROJECT_DIR" ]; then
    echo "❌ Error: Directory '$PROJECT_DIR' already exists!"
    exit 1
fi

echo ""
echo "📁 Creating project directory: $PROJECT_DIR"

# Step 2: Create directory structure
mkdir -p "$PROJECT_DIR/Helpers"
mkdir -p "$PROJECT_DIR/reports"

echo "✅ Directory structure created"

# Step 3: Create attendance_checker.py
echo "📝 Creating attendance_checker.py..."
cat > "$PROJECT_DIR/attendance_checker.py" << 'PYTHON_EOF'
import csv
import json
import os
from datetime import datetime

def run_attendance_check():
    # 1. Load Config
    with open('Helpers/config.json', 'r') as f:
        config = json.load(f)
    
    # 2. Archive old reports.log if it exists
    if os.path.exists('reports/reports.log'):
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        os.rename('reports/reports.log', f'reports/reports_{timestamp}.log.archive')

    # 3. Process Data
    with open('Helpers/assets.csv', mode='r') as f, open('reports/reports.log', 'w') as log:
        reader = csv.DictReader(f)
        total_sessions = config['total_sessions']
        
        log.write(f"--- Attendance Report Run: {datetime.now()} ---\n")
        
        for row in reader:
            name = row['Names']
            email = row['Email']
            attended = int(row['Attendance Count'])
            
            # Simple Math: (Attended / Total) * 100
            attendance_pct = (attended / total_sessions) * 100
            
            message = ""
            if attendance_pct < config['thresholds']['failure']:
                message = f"URGENT: {name}, your attendance is {attendance_pct:.1f}%. You will fail this class."
            elif attendance_pct < config['thresholds']['warning']:
                message = f"WARNING: {name}, your attendance is {attendance_pct:.1f}%. Please be careful."
            
            if message:
                if config['run_mode'] == "live":
                    log.write(f"[{datetime.now()}] ALERT SENT TO {email}: {message}\n")
                    print(f"Logged alert for {name}")
                else:
                    print(f"[DRY RUN] Email to {email}: {message}")

if __name__ == "__main__":
    run_attendance_check()
PYTHON_EOF

echo "✅ attendance_checker.py created"

# Step 4: Create assets.csv
echo "📝 Creating Helpers/assets.csv..."
cat > "$PROJECT_DIR/Helpers/assets.csv" << 'CSV_EOF'
Email,Names,Attendance Count,Absence Count
alice@example.com,Alice Johnson,14,1
bob@example.com,Bob Smith,7,8
charlie@example.com,Charlie Davis,4,11
diana@example.com,Diana Prince,15,0
CSV_EOF

echo "✅ assets.csv created"

# Step 5: Create config.json with default values
echo "📝 Creating Helpers/config.json..."
cat > "$PROJECT_DIR/Helpers/config.json" << 'JSON_EOF'
{
    "thresholds": {
        "warning": 75,
        "failure": 50
    },
    "run_mode": "live",
    "total_sessions": 15
}
JSON_EOF

echo "✅ config.json created"

# Step 6: Create reports.log
echo "📝 Creating reports/reports.log..."
cat > "$PROJECT_DIR/reports/reports.log" << 'LOG_EOF'
--- Attendance Report Run: 2026-02-06 18:10:01.468726 ---
[2026-02-06 18:10:01.469363] ALERT SENT TO bob@example.com: URGENT: Bob Smith, your attendance is 46.7%. You will fail this class.
[2026-02-06 18:10:01.469424] ALERT SENT TO charlie@example.com: URGENT: Charlie Davis, your attendance is 26.7%. You will fail this class.
LOG_EOF

echo "✅ reports.log created"

# Step 7: Dynamic Configuration - Prompt for threshold updates
echo ""
echo "=========================================="
echo "  Configuration Settings"
echo "=========================================="
read -p "Would you like to update attendance thresholds? (y/n): " UPDATE_THRESHOLDS

if [[ "$UPDATE_THRESHOLDS" == "y" || "$UPDATE_THRESHOLDS" == "Y" ]]; then
    echo ""
    echo "Current thresholds:"
    echo "  - Warning: 75%"
    echo "  - Failure: 50%"
    echo ""
    
    read -p "Enter new WARNING threshold (default 75): " WARNING_THRESHOLD
    read -p "Enter new FAILURE threshold (default 50): " FAILURE_THRESHOLD
    
    # Use defaults if user just presses enter
    WARNING_THRESHOLD=${WARNING_THRESHOLD:-75}
    FAILURE_THRESHOLD=${FAILURE_THRESHOLD:-50}
    
    # Validate inputs are numbers
    if ! [[ "$WARNING_THRESHOLD" =~ ^[0-9]+$ ]] || ! [[ "$FAILURE_THRESHOLD" =~ ^[0-9]+$ ]]; then
        echo "❌ Error: Thresholds must be numeric values!"
        exit 1
    fi
    
    # Use sed to update config.json
    CONFIG_FILE="$PROJECT_DIR/Helpers/config.json"
    sed -i "s/\"warning\": [0-9]*/\"warning\": $WARNING_THRESHOLD/" "$CONFIG_FILE"
    sed -i "s/\"failure\": [0-9]*/\"failure\": $FAILURE_THRESHOLD/" "$CONFIG_FILE"
    
    echo "✅ Thresholds updated to Warning: ${WARNING_THRESHOLD}%, Failure: ${FAILURE_THRESHOLD}%"
else
    echo "ℹ️  Using default thresholds (Warning: 75%, Failure: 50%)"
fi

# Step 8: Environment Validation - Check for Python3
echo ""
echo "=========================================="
echo "  Environment Health Check"
echo "=========================================="
echo "🔍 Checking for Python 3..."

if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version)
    echo "✅ $PYTHON_VERSION found"
else
    echo "⚠️  WARNING: Python 3 is not installed on this system!"
    echo "   Please install Python 3 to run the attendance checker."
fi

# Step 9: Verify directory structure
echo ""
echo "🔍 Verifying directory structure..."
STRUCTURE_VALID=true

if [ ! -f "$PROJECT_DIR/attendance_checker.py" ]; then
    echo "❌ Missing: attendance_checker.py"
    STRUCTURE_VALID=false
fi

if [ ! -f "$PROJECT_DIR/Helpers/assets.csv" ]; then
    echo "❌ Missing: Helpers/assets.csv"
    STRUCTURE_VALID=false
fi

if [ ! -f "$PROJECT_DIR/Helpers/config.json" ]; then
    echo "❌ Missing: Helpers/config.json"
    STRUCTURE_VALID=false
fi

if [ ! -f "$PROJECT_DIR/reports/reports.log" ]; then
    echo "❌ Missing: reports/reports.log"
    STRUCTURE_VALID=false
fi

if [ "$STRUCTURE_VALID" = true ]; then
    echo "✅ All required files are present"
else
    echo "❌ Directory structure validation failed!"
    exit 1
fi

# Step 10: Success message
echo ""
echo "=========================================="
echo "  ✅ Setup Complete!"
echo "=========================================="
echo ""
echo "Project directory: $PROJECT_DIR"
echo ""
echo "Directory structure:"
echo "  $PROJECT_DIR/"
echo "  ├── attendance_checker.py"
echo "  ├── Helpers/"
echo "  │   ├── assets.csv"
echo "  │   └── config.json"
echo "  └── reports/"
echo "      └── reports.log"
echo ""
echo "To run the attendance checker:"
echo "  cd $PROJECT_DIR"
echo "  python3 attendance_checker.py"
echo ""
echo "=========================================="
