#!/bin/bash

echo "******HARDWARE AUDIT REPORT******"
echo ""

# CPU details
echo "========== CPU INFORMATION ==========" 
lscpu 

CPU_MODEL=$(lscpu | grep "Model name" | awk -F: '{print $2}' | xargs)
echo "CPU Detected: $CPU_MODEL" 
echo "" 

# =========================================
# MEMORY INFORMATION
# =========================================

echo "========== MEMORY INFORMATION ==========" 
free -h 


TOTAL_MEM=$(free -m | awk '/Mem:/ {print $2}')
AVAILABLE_MEM=$(free -m | awk '/Mem:/ {print $7}')

echo "" 
if [ $AVAILABLE_MEM -gt 1000 ]; then
    echo "Memory status: OK (Available: ${AVAILABLE_MEM}MB)" 
else
    echo "Warning: Low memory available (${AVAILABLE_MEM}MB)" 
fi
echo "" 

# =========================================
# DISK INFORMATION
# =========================================

echo "========== DISK INFORMATION ==========" 
lsblk 
echo "Disk usage:" 
df -h 

# Small report summary
DISK_SUM=$(lsblk -d -o NAME,SIZE | grep -v NAME | awk '{print $1 ": " $2}')
echo "" 
echo "Disk summary:"  
echo "$DISK_SUM" 
echo "" 

# =========================================
# NETWORK INFORMATION
# =========================================

echo "========== NETWORK INTERFACES ==========" 
ip a 

echo "MAC Addresses:" 
ip link 

# Add IP summary
IP_ADDR=$(hostname -I | awk '{print $1}')
echo "" 
echo "Primary IP Address: $IP_ADDR"
echo "" 

# =========================================
# USB DEVICES
# =========================================

echo "========== USB DEVICES ==========" 
lsusb 
echo "" 

# =========================================
# PCI DEVICES
# =========================================

echo "========== PCI DEVICES =========="
lspci
echo "" 

# =========================================
# GPU INFORMATION
# =========================================

echo "========== GPU INFORMATION ==========" 
GPU_INFO=$(lspci | grep -i vga)
echo "$GPU_INFO" 
echo "" 

# =========================================
# MOTHERBOARD INFORMATION
# =========================================

echo "========== MOTHERBOARD INFORMATION ==========" 
sudo dmidecode -t baseboard
echo "" 

# =========================================
# BATTERY INFORMATION (for laptops)
# =========================================

echo "========== BATTERY INFORMATION ==========" 
upower -e | grep battery | while read battery; do
    upower -i $battery
done 
echo "" 

echo "****** HARWDARE AUDIT COMPLETED******"
