#!/bin/bash


mkdir -p reports/archive
mv reports/*.txt reports/archive/ 2>/dev/null
mv reports/*.hash reports/archive/ 2>/dev/null

# =========================================
# SYSTEM AUDIT TOOL WITH HASHING & LOGGING
# =========================================

# Hostname
HOST=$(hostname)

# Directories for reports and logs
REPORT_DIR="reports"
LOG_DIR="logs"

# Timestamp for filenames
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

# -------------------------
# COLORS 
# -------------------------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_msg() {
    echo -e "${GREEN}$1${NC}"
}

# -------------------------
# LOG ROTATION 
# -------------------------
rotate_logs() {
    local log_file="$LOG_DIR/audit.log"
    local max_size=1000000

    if [ -f "$log_file" ]; then
        size=$(stat -c%s "$log_file")
        if [ "$size" -ge "$max_size" ]; then
            mv "$log_file" "$log_file.1"
            gzip "$log_file.1"
            echo "Log rotated"
        fi
    fi
}

# -------------------------
# LOGGING FUNCTION
# -------------------------
log() {
    rotate_logs
    local message="$1"
    echo "[$(date +"%Y-%m-%d %H:%M:%S")] $message" >> "$LOG_DIR/audit.log"
}

# -------------------------
# HASH FUNCTION
# -------------------------
generate_hash() {
    local file=$1
    sha256sum "$file" > "${file}.hash"
    log "Hash generated for $file -> ${file}.hash"
}

# -------------------------
# CPU ALERT 
# -------------------------
check_cpu() {
    CPU=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}')
    CPU_INT=${CPU%.*}

    if [ "$CPU_INT" -gt 80 ]; then
        log "ALERT: CPU usage is above 80% ($CPU_INT%)"
        echo -e "${RED}WARNING: CPU usage is high ($CPU_INT%)${NC}"
    fi
}

# -------------------------
# COMPARE REPORTS 
# -------------------------
compare_reports() {
    read -p "Enter first report file: " file1
    read -p "Enter second report file: " file2

    if [ -f "$file1" ] && [ -f "$file2" ]; then
        diff "$file1" "$file2" > "$REPORT_DIR/diff_${TIMESTAMP}.txt"
        echo "Comparison saved to $REPORT_DIR/diff_${TIMESTAMP}.txt"
        log "Compared $file1 and $file2"
    else
        echo "One or both files do not exist."
    fi
}

# -------------------------
# HARDWARE AUDIT
# -------------------------
run_hardware_audit() {
    local type=$1
    local report_file="$REPORT_DIR/${HOST}_hardware_${type}_${TIMESTAMP}.txt"

    log "Starting $type hardware audit"

    echo "System Audit Report - Hardware ($type)" > "$report_file"
    echo "Hostname: $HOST" >> "$report_file"
    echo "--------------------------" >> "$report_file"

    if [ "$type" == "short" ]; then
        echo "===== CPU =====" >> "$report_file"
        lscpu | grep "Model name" | awk -F: '{print $2}' | xargs >> "$report_file"
        lscpu | grep '^CPU(s)' | awk '{print "Cores: "$2}' >> "$report_file"

        echo "===== Memory =====" >> "$report_file"
        free -m | awk '/Mem:/ {print "Total: "$2" MB, Available: "$7" MB"}' >> "$report_file"

        echo "===== Disk =====" >> "$report_file"
        lsblk -d -o NAME,SIZE,TYPE | grep disk >> "$report_file"

        echo "===== Network =====" >> "$report_file"
        hostname -I | awk '{print "Primary IP: "$1}' >> "$report_file"

        echo "===== GPU =====" >> "$report_file"
        GPU=$(lspci | grep -i vga 2>/dev/null)
        [ -z "$GPU" ] && echo "N/A" >> "$report_file" || echo "$GPU" >> "$report_file"

        echo "===== Uptime =====" >> "$report_file"
        uptime -p >> "$report_file"

        echo "===== Motherboard =====" >> "$report_file"
        MB=$(sudo dmidecode -t baseboard 2>/dev/null | grep 'Product Name' | awk -F: '{print $2}' | xargs)
        [ -z "$MB" ] && echo "N/A" >> "$report_file" || echo "$MB" >> "$report_file"

        echo "===== Battery =====" >> "$report_file"
        BATTERY=$(upower -e 2>/dev/null | grep battery)
        [ -z "$BATTERY" ] && echo "N/A" >> "$report_file" || upower -i "$BATTERY" >> "$report_file"

    else
        bash scripts/hardware_audit.sh > "$report_file"
    fi

    generate_hash "$report_file"
    log "Hardware $type report saved: $report_file"
    check_cpu
}

# -------------------------
# SOFTWARE AUDIT
# -------------------------
run_software_audit() {
    local type=$1
    local report_file="$REPORT_DIR/${HOST}_software_${type}_${TIMESTAMP}.txt"

    log "Starting $type software audit"

    echo "System Audit Report - Software ($type)" > "$report_file"
    echo "Hostname: $HOST" >> "$report_file"
    echo "--------------------------" >> "$report_file"

    if [ "$type" == "short" ]; then
        echo "===== OPERATING SYSTEM =====" >> "$report_file"
        grep PRETTY_NAME /etc/os-release | cut -d= -f2 >> "$report_file"

        echo "===== Kernel Version =====" >> "$report_file"
        uname -r >> "$report_file"

        echo "===== System Architecture =====" >> "$report_file"
        uname -m >> "$report_file"

        echo "===== Logged-in Users =====" >> "$report_file"
        who >> "$report_file"

        echo "===== First 10 Installed Packages =====" >> "$report_file"
        dpkg -l | tail -n +6 | awk '{print $2}' | head -10 >> "$report_file"

        echo "===== Running Services (first 5) =====" >> "$report_file"
        systemctl list-units --type=service --state=running | head -n 8 >> "$report_file"

        echo "===== Top 5 Processes by CPU =====" >> "$report_file"
        ps -eo pid,comm,%cpu --sort=-%cpu | head -n 8 >> "$report_file"

        echo "===== Open Ports =====" >> "$report_file"
        ss -tuln | head -n 8 >> "$report_file"

        echo "===== Environment Variables (first 5) =====" >> "$report_file"
        printenv | head -5 >> "$report_file"

    else
        bash scripts/software_audit.sh > "$report_file"
    fi

    generate_hash "$report_file"
    log "Software $type report saved: $report_file"
    check_cpu
}

# -------------------------
# SEND EMAIL / SCP
# -------------------------
send_email_scp() {
    local file=$1
    if [ "$send_email" == "y" ] && [ -n "$email" ]; then
        mail -s "System Audit - $HOST" "$email" < "$file"
    fi
    if [ "$send_remote" == "y" ]; then
        scp "$file" "$REMOTE_USER@$REMOTE_HOST:$REMOTE_PATH"
    fi
}

# -------------------------
#  SELECT MENU
# -------------------------
echo "Quick Menu"
select opt in "Run Audit" "Compare Reports" "Exit"; do
    case $opt in
        "Run Audit") break ;;
        "Compare Reports") compare_reports ;;
        "Exit") exit ;;
        *) echo "Invalid option" ;;
    esac
done

# -------------------------
# MAIN MENU 
# -------------------------
echo "==============================="
echo "       SYSTEM AUDIT TOOL       "
echo "==============================="

echo "Select mode:"
echo "1 - Auto (Send all reports)"
echo "2 - Manual (Choose report)"
read -p "Enter your choice: " mode

if [ "$mode" == "1" ]; then
    send_email="y"
    send_remote="n"
    print_msg "Auto mode selected"

    read -p "Enter email address to receive reports: " email

    run_hardware_audit short
    run_hardware_audit full
    run_software_audit short
    run_software_audit full

    for file in "$REPORT_DIR/${HOST}"*".txt"; do
        send_email_scp "$file"
    done

elif [ "$mode" == "2" ]; then
    echo "==============================="
    echo "       SYSTEM AUDIT TOOL       "
    echo "==============================="

    echo "Select audits (separate choices by space):"
    echo "1 - Hardware"
    echo "2 - Software"
    read -p "Enter your choice(s): " audit_choices

    echo "Select report types (separate choices by space):"
    echo "1 - Short"
    echo "2 - Full"
    read -p "Enter your choice(s): " report_choices

    read -p "Send report by email? (y/n): " send_email
    if [ "$send_email" == "y" ]; then
        read -p "Enter email address: " email
    fi

    read -p "Send report to remote server? (y/n): " send_remote
    if [ "$send_remote" == "y" ]; then
        read -p "Remote username: " REMOTE_USER
        read -p "Remote host/IP: " REMOTE_HOST
        read -p "Remote folder path: " REMOTE_PATH
    fi

    for audit in $audit_choices; do
        for report in $report_choices; do

            if [ "$report" == "1" ]; then
                type="short"
            elif [ "$report" == "2" ]; then
                type="full"
            else
                echo "Invalid report type: $report"
                continue
            fi

            if [ "$audit" == "1" ]; then
                run_hardware_audit "$type"
                file="$REPORT_DIR/${HOST}_hardware_${type}_${TIMESTAMP}.txt"

            elif [ "$audit" == "2" ]; then
                run_software_audit "$type"
                file="$REPORT_DIR/${HOST}_software_${type}_${TIMESTAMP}.txt"

            else
                echo "Invalid audit choice: $audit"
                continue
            fi

            send_email_scp "$file"

        done
    done
fi

log "All audits completed."
print_msg "All audits completed. Logs saved in $LOG_DIR/audit.log"


