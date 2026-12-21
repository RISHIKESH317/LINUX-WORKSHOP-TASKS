#!/bin/bash

set -u
set -o pipefail

# Author: RISHIKESH
# Register Number: 7376241EC274
# Day 1: User and Group Management Automation (Tasks 1, 2, and 6)

if [[ $EUID -ne 0 ]]; then
    echo "ERROR: Please run this script with sudo (e.g., sudo ./user_management.sh)."
    exit 1
fi

# Ordered list of departments: "group:prefix:department_label"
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

groups_created=0
groups_existing=0
groups_failed=0

users_created=0
users_skipped=0
users_failed=0

REPORT_FILE="/root/day1_account_backup/user_department_report.csv"
BACKUP_DIR="/root/day1_account_backup"
install -d -m 700 "$BACKUP_DIR"

echo "============================================================"
echo " Day 1 - Linux User and Group Management Automation"
echo " Author: RISHIKESH | Register Number: 7376241EC274"
echo "============================================================"
echo

# Write CSV header for username and department report
printf "username,group,department,uid,gid,home_dir,shell,status\n" > "$REPORT_FILE"
chmod 600 "$REPORT_FILE"

# Task 1: Ensure all 10 department groups exist
echo "--- Step 1: Checking / Creating Department Groups ---"
for entry in "${DEPARTMENTS[@]}"; do
    IFS=':' read -r group prefix dept_label <<< "$entry"

    if getent group "$group" >/dev/null 2>&1; then
        echo "EXISTS : Group '$group' ($dept_label) already exists. Skipping."
        ((groups_existing += 1))
    else
        if groupadd "$group"; then
            echo "CREATED: Group '$group' ($dept_label)."
            ((groups_created += 1))
        else
            echo "ERROR  : Failed to create group '$group' ($dept_label)."
            ((groups_failed += 1))
        fi
    fi
done

echo
echo "--- Step 2: Checking / Creating 100 User Accounts ---"
# Task 2 & Task 6: Create 10 users per department idempotently
for entry in "${DEPARTMENTS[@]}"; do
    IFS=':' read -r group prefix dept_label <<< "$entry"

    if ! getent group "$group" >/dev/null 2>&1; then
        echo "ERROR  : Group '$group' is missing. Cannot create users for $dept_label."
        ((users_failed += 10))
        continue
    fi

    for i in $(seq 1 10); do
        username=$(printf "%s%02d" "$prefix" "$i")

        if id "$username" >/dev/null 2>&1; then
            actual_group=$(id -gn "$username")
            user_info=$(getent passwd "$username")
            uid=$(echo "$user_info" | cut -d: -f3)
            gid=$(echo "$user_info" | cut -d: -f4)
            home_dir=$(echo "$user_info" | cut -d: -f6)
            shell=$(echo "$user_info" | cut -d: -f7)

            if [[ "$actual_group" == "$group" && -d "$home_dir" && "$shell" == "/bin/bash" ]]; then
                echo "SKIPPED: $username already exists and configuration is valid."
                ((users_skipped += 1))
                printf "%s,%s,%s,%s,%s,%s,%s,SKIPPED_VALID\n" \
                    "$username" "$actual_group" "$dept_label" "$uid" "$gid" "$home_dir" "$shell" >> "$REPORT_FILE"
            else
                echo "ERROR  : $username exists with mismatched configuration (group=$actual_group, home=$home_dir, shell=$shell)."
                ((users_failed += 1))
                printf "%s,%s,%s,%s,%s,%s,%s,ERROR_MISCONFIGURED\n" \
                    "$username" "$actual_group" "$dept_label" "$uid" "$gid" "$home_dir" "$shell" >> "$REPORT_FILE"
            fi
        else
            if useradd -m -s /bin/bash -g "$group" "$username"; then
                user_info=$(getent passwd "$username")
                uid=$(echo "$user_info" | cut -d: -f3)
                gid=$(echo "$user_info" | cut -d: -f4)
                home_dir=$(echo "$user_info" | cut -d: -f6)
                shell=$(echo "$user_info" | cut -d: -f7)
                echo "CREATED: $username (group=$group, uid=$uid, home=$home_dir, shell=$shell)"
                ((users_created += 1))
                printf "%s,%s,%s,%s,%s,%s,%s,CREATED\n" \
                    "$username" "$group" "$dept_label" "$uid" "$gid" "$home_dir" "$shell" >> "$REPORT_FILE"
            else
                echo "ERROR  : Failed to create user '$username'."
                ((users_failed += 1))
                printf "%s,%s,%s,,,,,ERROR_CREATE_FAILED\n" \
                    "$username" "$group" "$dept_label" >> "$REPORT_FILE"
            fi
        fi
    done
done

echo
echo "============== GROUP CREATION SUMMARY =============="
echo "Groups created  : $groups_created"
echo "Groups existing : $groups_existing"
echo "Groups failed   : $groups_failed"
echo "Total checked   : $((groups_created + groups_existing + groups_failed))"
echo "===================================================="
echo
echo "============== USER CREATION SUMMARY ==============="
echo "Users created   : $users_created"
echo "Users skipped   : $users_skipped"
echo "Users failed    : $users_failed"
echo "Total checked   : $((users_created + users_skipped + users_failed))"
echo "Report saved to : $REPORT_FILE"
echo "===================================================="

if (( groups_failed > 0 || users_failed > 0 )); then
    exit 1
fi

exit 0
