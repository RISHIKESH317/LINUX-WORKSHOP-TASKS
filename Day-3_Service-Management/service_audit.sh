#!/bin/bash

set -u
set -o pipefail

# Author: RISHIKESH
# Register Number: 7376241EC274
# Day 3: SAFE READ-ONLY Service Management Audit Script (Tasks 1-5)
# NOTE: This script ONLY inspects services and sockets. It does NOT stop or disable anything.

OUTPUT_FILE="output/final_verification.txt"
mkdir -p output

{
    echo "============================================================"
    echo " Day 3 - Service Management Audit (Read-Only)"
    echo " Author: RISHIKESH | Register Number: 7376241EC274"
    echo " Generated on: $(date)"
    echo "============================================================"

    echo
    echo "=== 1. FAILED SYSTEM SERVICES (systemctl --failed) ==="
    systemctl --failed --no-pager 2>&1 || true

    echo
    echo "=== 2. RUNNING SYSTEM SERVICES ==="
    systemctl list-units --type=service --state=running --no-pager 2>&1 || true

    echo
    echo "=== 3. INSTALLED SYSTEM SERVICE UNIT FILES ==="
    systemctl list-unit-files --type=service --no-pager 2>&1 || true

    echo
    echo "=== 4. USER-LEVEL SERVICES (systemctl --user) ==="
    systemctl --user list-unit-files --type=service --no-pager 2>&1 || true
    echo "--- Running User Services ---"
    systemctl --user list-units --type=service --state=running --no-pager 2>&1 || true

    echo
    echo "=== 5. SPECIFIC SERVICE REVIEW (cups, cron, atd) ==="
    for svc in cups.service cron.service atd.service; do
        echo "--- $svc ---"
        systemctl list-unit-files "$svc" --no-pager 2>&1 || true
        echo "Enabled : $(systemctl is-enabled "$svc" 2>&1 || true)"
        echo "Active  : $(systemctl is-active "$svc" 2>&1 || true)"
    done

    echo
    echo "=== 6. LISTENING NETWORK SOCKETS (ss -tulnp) ==="
    if command -v ss >/dev/null 2>&1; then
        ss -tulnp 2>&1 || true
    else
        echo "ss command not available."
    fi
} | tee "$OUTPUT_FILE"

echo
echo "Audit saved to: $OUTPUT_FILE"
