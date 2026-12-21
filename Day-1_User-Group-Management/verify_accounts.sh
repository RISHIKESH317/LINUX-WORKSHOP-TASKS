#!/bin/bash

set -u
set -o pipefail

# Author: RISHIKESH
# Register Number: 7376241EC274
# Day 1: Verification and Reporting Script (Task 5 & Task 6)

if [[ $EUID -ne 0 ]]; then
    echo "NOTE: Running with sudo is recommended so password status and chage details are readable."
fi

DEPARTMENTS=(
    "developers:dev:Development"
    "testers:test:Testing"
    "devops:ops:DevOps"
    "support:sup:Technical Support"
    "hr:hr:Human Resources"
    "finance:fin:Finance"
    "sales:sales:Sales"
    "marketing:mkt:Marketing"
    "designers:des:Design"
    "analysts:ana:Analytics"
)

groups_ok=0
users_ok=0
users_bad=0
pw_ok=0
expiry_ok=0
uids_seen=()

echo "============================================================"
echo " Day 1 - Account Verification Report"
echo " Author: RISHIKESH | Register Number: 7376241EC274"
echo "============================================================"
echo

printf "%-10s %-12s %-20s %-6s %-18s %-10s %-6s %-10s\n" \
    "USERNAME" "GROUP" "DEPARTMENT" "UID" "HOME" "SHELL" "PWD" "EXPIRE_0"
printf "%s\n" "------------------------------------------------------------------------------------------------"

for entry in "${DEPARTMENTS[@]}"; do
    IFS=':' read -r group prefix dept_label <<< "$entry"
    group_member_count=0

    if getent group "$group" >/dev/null 2>&1; then
        ((groups_ok += 1))
    else
        echo "MISSING GROUP: $group"
    fi

    for i in $(seq 1 10); do
        username=$(printf "%s%02d" "$prefix" "$i")

        if ! id "$username" >/dev/null 2>&1; then
            printf "%-10s %-12s %-20s %-6s %-18s %-10s %-6s %-10s\n" \
                "$username" "$group" "$dept_label" "MISS" "MISSING" "MISSING" "MISS" "MISS"
            ((users_bad += 1))
            continue
        fi

        user_info=$(getent passwd "$username")
        uid=$(echo "$user_info" | cut -d: -f3)
        home_dir=$(echo "$user_info" | cut -d: -f6)
        shell=$(echo "$user_info" | cut -d: -f7)
        actual_group=$(id -gn "$username")
        pw_status=$(passwd -S "$username" 2>/dev/null | awk '{print $2}')
        last_change=$(chage -l "$username" 2>/dev/null | awk -F: '/Last password change/ {gsub(/^ +| +$/, "", $2); print $2}')

        uids_seen+=("$uid")
        if [[ "$actual_group" == "$group" ]]; then
            ((group_member_count += 1))
        fi

        if [[ "$actual_group" == "$group" && -d "$home_dir" && "$shell" == "/bin/bash" ]]; then
            ((users_ok += 1))
        else
            ((users_bad += 1))
        fi

        if [[ "$pw_status" == "P" ]]; then
            ((pw_ok += 1))
        fi

        if [[ "$last_change" == "password must be changed" ]]; then
            exp_flag="YES"
            ((expiry_ok += 1))
        else
            exp_flag="NO"
        fi

        printf "%-10s %-12s %-20s %-6s %-18s %-10s %-6s %-10s\n" \
            "$username" "$actual_group" "$dept_label" "$uid" "$home_dir" "$shell" "${pw_status:-N/A}" "$exp_flag"
    done

    echo ">>> Group '$group' matched users: $group_member_count / 10"
done

unique_uids=$(printf "%s\n" "${uids_seen[@]}" | sort -u | grep -c .)

echo
echo "================= FINAL VERIFICATION SUMMARY ================="
echo "Department groups existing       : $groups_ok / 10"
echo "Valid user accounts              : $users_ok / 100"
echo "Users with invalid/missing setup : $users_bad"
echo "Unique UIDs observed             : $unique_uids / 100"
echo "Users with password set (P)      : $pw_ok / 100"
echo "First-login change enforced      : $expiry_ok / 100"
echo "=============================================================="

if (( groups_ok != 10 || users_ok != 100 || unique_uids != 100 || users_bad > 0 )); then
    exit 1
fi

exit 0
