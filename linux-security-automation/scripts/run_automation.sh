#!/bin/bash

# 1. Di chuyen ve thu muc goc cua du an truoc
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR" || exit 1

# 2. Tu dong cap quyen sudo NOPASSWD cho user huy tren cac may ao
ansible all -m shell -a "echo 1 | sudo -S sh -c 'echo \"huy ALL=(ALL) NOPASSWD: ALL\" > /etc/sudoers.d/huy && chmod 440 /etc/sudoers.d/huy'" > /dev/null 2>&1

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
REPORT_FILE="reports/security_report_${TIMESTAMP}.txt"

echo "============================================================"
echo " BAT DAU CHAY TU DONG HOA TRIEN KHAI                        "
echo " Thoi gian: $(date)                                         "
echo "============================================================"

# Chay Ansible Playbook va ghi log
ansible-playbook playbooks/site.yml | tee "$REPORT_FILE"

echo "" >> "$REPORT_FILE"
echo "============================================================" >> "$REPORT_FILE"
echo " KIEM TRA TRANG THAI DICH VU                                " >> "$REPORT_FILE"
echo "============================================================" >> "$REPORT_FILE"

echo -e "\n--- 1. Trang thai Nginx (Web Server 192.168.56.10) ---" >> "$REPORT_FILE"
ansible web_servers -m shell -a "systemctl is-active nginx" >> "$REPORT_FILE" 2>&1

echo -e "\n--- 2. Trang thai DHCP (DHCP Server 192.168.56.20) ---" >> "$REPORT_FILE"
ansible dhcp_servers -m shell -a "systemctl is-active isc-dhcp-server" >> "$REPORT_FILE" 2>&1

echo "============================================================"
echo " HOAN TAT! Bao cao da duoc luu tai: $REPORT_FILE            "
echo "============================================================"
