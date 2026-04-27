#!/bin/bash
echo "******SOFTWARE AUDIT REPORT******"

echo ""
echo "***OPERATING SYSTEM INFORMATION***"

echo ""
echo "====== Operating System Name ======"
grep '^NAME=' /etc/os-release | cut -d= -f2 # Display only the line that contai>

echo ""
echo "====== Operating System Version ======"
grep '^VERSION=' /etc/os-release | cut -d= -f2 # Exract the value after = by sp>

echo ""
echo "====== Kernel Name ======"
uname -s

echo ""
echo "====== Kernel Version ======"
uname -r

echo ""
echo "====== System Architecture ======"
uname -m  # 32 bit or 64 bit

echo ""
echo "====== Hostname ======"
hostname

echo ""
echo "====== System Uptime ======"
uptime -p  # Display in human readable format

echo ""
echo "***INSTALLED PACKAGES***"

echo ""
echo "====== First 15 Installed Packages ======"
dpkg -l | tail -n +6 | awk '{print $2}' | head -15 # Extract the package names >
                                                   # Tail for skipping header l>

echo ""
echo "***LOGGED IN USERS***"

echo ""
echo "====== Current User ======"
whoami

echo ""
echo "====== Logged-In-Users ======"
who | awk '{print $1, $2, $3}' # Use awk  to extract specific columns from the >
                               # $1 = username , $2 = terminal , $3 = date
echo ""
echo "====== Last Logged Users(last 15) ======"
last | head -15

echo ""
echo "***RUNNING SERVICES***"

echo ""
echo "====== First 15 Running Services ======"
systemctl list-units --type=service --state=running |awk '{print $1}' | head -15
  # List running services , extract the service name and display the first 10

echo ""
echo "====== Failed Services ======"
systemctl --failed |awk '{print $1}' # Sustemctl= manages and checks system ser>

echo ""
echo "====== Active Processes (TOP 15 CPU) ======"
ps aux --sort=-%cpu | head -15

echo ""
echo "====== Top Memory Processes ======"
ps aux --sort=-%mem | head -15

echo ""
echo "====== Open Ports ======"
ss -tuln | grep LISTEN

echo ""
echo "====== Active Network Connection (first 15 ) ======"
netstat -tunap 2>/dev/null |head -15

echo ""
echo "====== Current Directory Path ======"
pwd

echo ""
echo "====== Envirenment Variables ======"
printenv | head -15

echo ""
echo "====== Sudo Users ======"
getent group sudo | cut -d: -f4

echo ""
echo "====== Cron Jobs ======"
crontab -l 2>/dev/null | head -15

echo ""
echo "====== System Log Errors (Last 15) ======"
sudo journalctl -p 3 -xb | tail -15

echo ""
echo "******SOFTWARE AUDIT COMPLETED******"
