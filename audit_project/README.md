# LINUX SYSTEM AUDIT AND MONITORING TOOL

 This project is a Linux-based automated audit system developed using shell scripting.
It collects hardware and software information, generates sructured reports , and supports automation and remote monitoring.
The goal is to  help system administrators and cubersecurity analysts monitor systems efficiently.

## FEATURES

 - Hardware audit (CPU, RAM, Disk, Network, USB,...)
 - Software audit (OS version, Kernel, Packages, Processes,...)
 - Short and full reports
 - Report formats (TXT )
 - Email sending functionality
 - Cron job automation 
 - Remote monitoring using SSH
 - SHA256 hash for each report
 - Log system with rotation
 - Cpu usage alert
 - Report comparision using diff
 - 
## INSTALLATION

Update system:
sudo apt update

Upgrade system:
sudo apt upgrade

Install required tools:
sudo apt install mailutils net-tools

Create required directories:
mkdir -p reports logs

## CONFIGURATION

Open the script file:

nano audit.sh

change email and settings inside the file

## USAGE

Make script executable:
chmod +x audit.sh

Run manually:
./audit.sh 
 
## MODES
- Auto mode:
 . runs all audits
 . generates all reports
 . sends results via email
- Manual mode:
 . select audit type and its type
 . optional email and remote transfer

## AUTOMATION (CRON)

Open cron:
crontab -e

Add this line:
0 16 * * * /home/user/audit.sh

This runs the script every day at 04:00 PM.

## Report comparison

 Allows comparison between two reports in which:
- Input:
reports/file1.txt
reports/file2.txt
- output:
 to see the output we cat in : cat reports/diff_TIMESTAMP.txt


## EMAIL SETUP

This project uses mailutils to send reports.

Example:
mail -s "System Audit Report" user@example.com < report.txt

## PROJECT STRUCTURE

audit_project/
|-----audit.sh
|-----scripts/
             |-----hardware.sh
             |-----software.sh 
|-----reports/
             |-----archive
              compare_two_files_files
|-----logs/
|-----cron.log
|-----README.md

### Structure Details

- audit.sh: Main entry point. Controls execution flow (menu → user choice → audit execution → logging → hashing → optional sending).

- scripts/: Contains detailed audit modules used for full reports.
  - hardware_audit.sh: Collects extended hardware information.
  - software_audit.sh: Collects extended software/system information.

- reports/: Stores all generated outputs.
  - Includes audit reports, diff results, and hash files.
  - archive/: Old reports and hashes are automatically moved here.

- logs/: Stores execution logs.
  - audit.log: Records actions such as execution steps, alerts, hashing, and comparisons.

- README.md: Project documentation.
## EXAMPLE OUTPUT

Reports are saved in:
 /home/vboxuser/my_audit_project_project/reports/

Files:
- short_report.txt
- full_report.txt

All audits completed. Logs saved in logs/audit.log

## AUTHORS

ARAB Houda
KERRAD Marwa
