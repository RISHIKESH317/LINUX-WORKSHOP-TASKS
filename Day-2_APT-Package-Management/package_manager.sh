#!/bin/bash

set -u
set -o pipefail

# Author: RISHIKESH
# Register Number: 7376241EC274
# Day 2: Interactive APT/DPKG Package Manager (Tasks 1-7 + Advanced Challenges)
# Usage: ./package_manager.sh [package1 package2 ...]   (defaults to: tree)

PACKAGES=("$@")
if [[ ${#PACKAGES[@]} -eq 0 ]]; then
    PACKAGES=("tree")
fi

REPORT_FILE="package_report.txt"

echo "============================================================"
echo " Day 2 - APT & DPKG Package Management Tool"
echo " Author: RISHIKESH | Register Number: 7376241EC274"
echo "============================================================"
echo "Generated on: $(date)" > "$REPORT_FILE"
echo "Author: RISHIKESH | Register Number: 7376241EC274" >> "$REPORT_FILE"
echo "========================================" >> "$REPORT_FILE"

process_package() {
    local pkg="$1"
    echo
    echo "------------------------------------------------------------"
    echo " Processing package: $pkg"
    echo "------------------------------------------------------------"

    # Task 1: Check whether the package is installed (do not auto-install)
    local is_installed="no"
    if dpkg -s "$pkg" >/dev/null 2>&1; then
        local status
        status=$(dpkg -s "$pkg" | awk -F': ' '/^Status:/ {print $2}')
        if [[ "$status" == "install ok installed" ]]; then
            is_installed="yes"
            echo "[STATUS] Package '$pkg' IS installed ($status)."
        else
            echo "[STATUS] Package '$pkg' has partial status: $status"
        fi
    else
        echo "[STATUS] Package '$pkg' is NOT currently installed."
    fi

    # Task 2: Check availability and ask administrator confirmation before installing
    if [[ "$is_installed" == "no" ]]; then
        if ! apt-cache show "$pkg" >/dev/null 2>&1; then
            echo "[ERROR] Package '$pkg' is unavailable or invalid in configured repositories."
            echo "[$pkg] UNAVAILABLE / INVALID PACKAGE" >> "$REPORT_FILE"
            return 1
        fi

        while true; do
            read -r -p "Do you want to install '$pkg'? (yes/no): " choice
            case "${choice,,}" in
                y|yes)
                    echo "[ACTION] Installing '$pkg'..."
                    if sudo apt update && sudo apt install -y "$pkg"; then
                        if dpkg -s "$pkg" >/dev/null 2>&1; then
                            echo "[SUCCESS] '$pkg' installed and verified."
                            is_installed="yes"
                        else
                            echo "[ERROR] Verification failed after installing '$pkg'."
                            return 1
                        fi
                    else
                        echo "[ERROR] Failed to install '$pkg'."
                        return 1
                    fi
                    break
                    ;;
                n|no)
                    echo "[CANCELLED] Installation of '$pkg' declined by administrator."
                    echo "[$pkg] INSTALLATION CANCELLED BY ADMIN" >> "$REPORT_FILE"
                    return 0
                    ;;
                *)
                    echo "[INVALID] Please enter 'yes' or 'no'."
                    ;;
            esac
        done
    fi

    # Task 3: Display package information using apt show
    echo
    echo "[INFO] Package details (apt show $pkg):"
    apt show "$pkg" 2>/dev/null | tee -a "$REPORT_FILE" | grep -E '^(Package|Version|Architecture|Maintainer|Installed-Size|Download-Size|Depends|Description):'

    # Task 4: Repository policy information
    echo
    echo "[POLICY] Repository info (apt policy $pkg):"
    apt policy "$pkg" 2>/dev/null | tee -a "$REPORT_FILE"

    # Check if update is available (Task 7)
    echo
    echo "[UPDATES] Checking upgradable status:"
    if apt list --upgradable 2>/dev/null | grep -q "^${pkg}/"; then
        apt list --upgradable 2>/dev/null | grep "^${pkg}/" | tee -a "$REPORT_FILE"
    else
        echo "No newer update available (or already at candidate version)."
    fi

    # Task 5: List package contents and filter executables / docs / man pages
    echo
    echo "[FILES] Installed files (dpkg -L $pkg):"
    dpkg -L "$pkg" | head -n 40
    echo
    echo "[EXECUTABLES] Executable files provided by '$pkg':"
    dpkg -L "$pkg" | while IFS= read -r filepath; do
        if [[ -f "$filepath" && -x "$filepath" ]]; then
            echo "  $filepath"
        fi
    done

    echo
    echo "[DOCS & MAN] Documentation and manual pages:"
    dpkg -L "$pkg" | grep -E '/(doc|man)/' | head -n 20 || true

    # Task 6: Package ownership lookup for executable
    local exe_path
    exe_path=$(command -v "$pkg" 2>/dev/null || true)
    if [[ -n "$exe_path" && -e "$exe_path" ]]; then
        echo
        echo "[OWNERSHIP] Checking owner of '$exe_path':"
        dpkg -S "$exe_path" | tee -a "$REPORT_FILE"
        ls -l "$exe_path"
    fi

    # Task 7 / Advanced Challenge: Optional remove or purge
    echo
    while true; do
        read -r -p "Action for '$pkg' after inspection? (keep/remove/purge): " act
        case "${act,,}" in
            keep)
                echo "[DONE] Keeping '$pkg' installed."
                break
                ;;
            remove)
                if sudo apt remove -y "$pkg"; then
                    echo "[REMOVED] Checking removal status..."
                    dpkg -s "$pkg" 2>&1 | head -n 5 || true
                else
                    echo "[ERROR] Failed to remove '$pkg'."
                fi
                break
                ;;
            purge)
                if sudo apt purge -y "$pkg"; then
                    echo "[PURGED] Checking purge status..."
                    dpkg -s "$pkg" 2>&1 | head -n 5 || true
                else
                    echo "[ERROR] Failed to purge '$pkg'."
                fi
                break
                ;;
            *)
                echo "[INVALID] Please enter 'keep', 'remove', or 'purge'."
                ;;
        esac
    done

    echo "----------------------------------------" >> "$REPORT_FILE"
}

for pkg in "${PACKAGES[@]}"; do
    process_package "$pkg"
done

echo
echo "Report saved to: $REPORT_FILE"
