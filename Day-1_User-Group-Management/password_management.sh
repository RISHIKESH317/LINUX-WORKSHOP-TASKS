#!/bin/bash

set -u
set -o pipefail

# Author: RISHIKESH
# Register Number: 7376241EC274
# Day 1: Automatic Password Generation and First-Login Expiry (Tasks 3, 4, and 6)

if [[ $EUID -ne 0 ]]; then
    echo "ERROR: Please run this script with sudo (e.g., sudo ./password_management.sh)."
    exit 1
fi

if ! command -v openssl >/dev/null 2>&1; then
    echo "ERROR: OpenSSL is not installed. Install it before running this script."
    exit 1
fi

# Root-only protected credential storage (kept outside the Git repository)
CREDENTIAL_DIR="/root/day1_account_backup"
CREDENTIAL_FILE="$CREDENTIAL_DIR/initial_credentials.csv"

install -d -m 700 "$CREDENTIAL_DIR"

if [[ ! -e "$CREDENTIAL_FILE" ]]; then
    printf "username,department_group,initial_password\n" > "$CREDENTIAL_FILE"
    chmod 600 "$CREDENTIAL_FILE"
fi

DEPARTMENTS=(
    "developers:dev"
    "testers:test"
    "devops:ops"
    "support:sup"
    "hr:hr"
    "finance:fin"
    "sales:sales"
    "marketing:mkt"
    "designers:des"
    "analysts:ana"
)

configured=0
skipped=0
failed=0

echo "============================================================"
echo " Day 1 - Password Generation & Expiry Configuration"
echo " Author: RISHIKESH | Register Number: 7376241EC274"
echo "============================================================"
echo

for entry in "${DEPARTMENTS[@]}"; do
    IFS=':' read -r group prefix <<< "$entry"

    for i in $(seq 1 10); do
        username=$(printf "%s%02d" "$prefix" "$i")

        if ! id "$username" >/dev/null 2>&1; then
            echo "ERROR  : User $username does not exist. Skipping."
            ((failed += 1))
            continue
        fi

        # Check existing password status:
        # P = usable password already set (do NOT reset on rerun)
        status=$(passwd -S "$username" 2>/dev/null | awk '{print $2}')

        if [[ "$status" == "P" ]]; then
            echo "SKIPPED: Password already configured for $username. Not resetting."
            ((skipped += 1))
            continue
        fi

        # Generate a unique random password using OpenSSL
        password=$(openssl rand -base64 18 | tr -d '\n')

        if [[ -z "$password" ]]; then
            echo "ERROR  : Failed to generate random password for $username."
            ((failed += 1))
            continue
        fi

        # Assign password via chpasswd without printing it to stdout/logs
        if printf '%s:%s\n' "$username" "$password" | chpasswd; then
            # Task 4: Force password change on first login and set ageing policy
            if chage -d 0 -m 1 -M 90 -W 7 "$username"; then
                # Append credentials securely to root-only CSV file
                printf '%s,%s,%s\n' "$username" "$group" "$password" >> "$CREDENTIAL_FILE"
                echo "CONFIGURED: $username (password set, first-login change enforced)."
                ((configured += 1))
            else
                echo "ERROR  : Password set for $username, but chage expiry configuration failed."
                ((failed += 1))
            fi
        else
            echo "ERROR  : Failed to assign password for $username."
            ((failed += 1))
        fi

        # Clear password variable from memory immediately
        unset password
    done
done

chmod 600 "$CREDENTIAL_FILE"

echo
echo "=========== PASSWORD CONFIGURATION SUMMARY ========="
echo "Passwords configured : $configured"
echo "Existing skipped     : $skipped"
echo "Failures             : $failed"
echo "Total checked        : $((configured + skipped + failed))"
echo "Credential file      : $CREDENTIAL_FILE (mode 600, root-only)"
echo "===================================================="
echo "SECURITY REMINDER: Never commit or display $CREDENTIAL_FILE."

if (( failed > 0 )); then
    exit 1
fi

exit 0
