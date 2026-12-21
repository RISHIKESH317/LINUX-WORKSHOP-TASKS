# Day 1 – User and Group Management Automation

- **Author:** RISHIKESH
- **Register Number:** `7376241EC274`
- **Assessment Level:** Intermediate–Advanced | **Total Marks:** 100

---

## 1. Objective
To design and automate Linux user and group administration using Bash shell scripting on Ubuntu Linux. The practical covers creating 10 department groups, onboarding 100 user accounts, generating unique OpenSSL random passwords, enforcing first-login password changes and ageing policies, preventing duplicate accounts on rerun, and generating verification reports.

## 2. Introduction
In enterprise Linux environments, manually creating dozens or hundreds of employee accounts is error-prone and insecure. Automating onboarding with idempotent Bash scripts ensures uniform account configuration (home directories, shells, primary groups, unique UIDs), strong randomized initial credentials stored safely for root only, and reliable auditing.

## 3. Environment and Tools

| Component | Details |
|---|---|
| Operating System | Ubuntu Linux (VM / Lab Environment) |
| Shell | Bash |
| Password Generator | `openssl` (`openssl rand -base64 18`) |
| Group Management | `groupadd`, `getent group` |
| User Management | `useradd`, `id`, `getent passwd` |
| Password & Ageing | `chpasswd`, `passwd -S`, `chage` |
| Credential Storage | `/root/day1_account_backup/initial_credentials.csv` (dir `700`, file `600`) |

---

## 4. Task-Wise Explanation & Implementation

### Task 1 – Create Department Groups (10 Marks)
Implemented in [`user_management.sh`](./user_management.sh). Checks whether each of the 10 department groups already exists via `getent group` before calling `groupadd`.

| No. | Group Name | Department |
|---:|---|---|
| 1 | `developers` | Development |
| 2 | `testers` | Testing |
| 3 | `devops` | DevOps |
| 4 | `support` | Technical Support |
| 5 | `hr` | Human Resources |
| 6 | `finance` | Finance |
| 7 | `sales` | Sales |
| 8 | `marketing` | Marketing |
| 9 | `designers` | Design |
| 10 | `analysts` | Analytics |

### Task 2 – Create 100 User Accounts (20 Marks)
Implemented in [`user_management.sh`](./user_management.sh). Creates exactly 10 users per department (`useradd -m -s /bin/bash -g "$group" "$username"`):

| Group | Username Range | Count | Primary Group | Login Shell |
|---|---|---:|---|---|
| `developers` | `dev01`–`dev10` | 10 | `developers` | `/bin/bash` |
| `testers` | `test01`–`test10` | 10 | `testers` | `/bin/bash` |
| `devops` | `ops01`–`ops10` | 10 | `devops` | `/bin/bash` |
| `support` | `sup01`–`sup10` | 10 | `support` | `/bin/bash` |
| `hr` | `hr01`–`hr10` | 10 | `hr` | `/bin/bash` |
| `finance` | `fin01`–`fin10` | 10 | `finance` | `/bin/bash` |
| `sales` | `sales01`–`sales10` | 10 | `sales` | `/bin/bash` |
| `marketing` | `mkt01`–`mkt10` | 10 | `marketing` | `/bin/bash` |
| `designers` | `des01`–`des10` | 10 | `designers` | `/bin/bash` |
| `analysts` | `ana01`–`ana10` | 10 | `analysts` | `/bin/bash` |

Every user receives:
- A dedicated home directory (`/home/<username>`) created via `-m`.
- `/bin/bash` login shell via `-s /bin/bash`.
- Correct department primary group via `-g "$group"`.
- Automatic unique UID assigned by the system.
- Duplicate-account prevention via `id "$username"`.

### Task 3 – Automatic Password Generation (15 Marks)
Implemented in [`password_management.sh`](./password_management.sh):
- Generates a unique random password per user using `openssl rand -base64 18`.
- Never hardcodes passwords or displays them on the terminal.
- Assigns passwords silently via `printf '%s:%s\n' "$username" "$password" | chpasswd`.
- Stores initial credentials outside the Git repository in `/root/day1_account_backup/initial_credentials.csv` (directory `700`, file `600`, root-only).
- Clears the `password` variable immediately using `unset password`.

### Task 4 – Force Password Change During First Login (10 Marks)
Implemented in [`password_management.sh`](./password_management.sh) using:
```bash
chage -d 0 -m 1 -M 90 -W 7 "$username"
```
- `-d 0`: Marks the password as expired so the user **must** change the temporary password on first interactive login.
- `-m 1`: Minimum password age of 1 day.
- `-M 90`: Maximum password age of 90 days.
- `-W 7`: Warns the user 7 days before password expiry.

### Task 5 – Verification and Reporting (10 Marks)
Implemented in [`verify_accounts.sh`](./verify_accounts.sh). Prints a formatted table showing username, primary group, department, UID, home directory, shell, password status (`P`), and first-login expiry enforcement (`YES`/`NO`), followed by group counts and summary totals.

### Task 6 – Additional Challenges (5 Marks)
- Detects existing groups and users before attempting creation.
- Avoids resetting existing users' passwords on rerun by checking `passwd -S "$username"` for status `P`.
- Prints clear counts for created, skipped, and failed groups/users/passwords.
- Generates a CSV report containing usernames and department names (`/root/day1_account_backup/user_department_report.csv`).
- Handles errors explicitly and returns non-zero exit status if any step fails.

---

## 5. Commands Used
All commands are listed in [`commands.txt`](./commands.txt). Key execution sequence:

```bash
# Backup account files first
sudo install -d -m 700 /root/day1_account_backup
sudo cp -a /etc/passwd /etc/group /etc/shadow /etc/gshadow /root/day1_account_backup/

# Make scripts executable and run
chmod +x user_management.sh password_management.sh verify_accounts.sh
sudo ./user_management.sh
sudo ./password_management.sh
sudo ./verify_accounts.sh

# Test idempotency (second run should skip all valid accounts and passwords)
sudo ./user_management.sh
sudo ./password_management.sh
```

---

## 6. Output (Expected Output / Pending Execution on Ubuntu)

> **Important:** The scripts have not yet been executed on an Ubuntu Linux machine. Below is the **expected** output summary for verification once run. Replace this section with actual terminal output and add screenshots to `output/screenshots/`.

| Verification Check | Expected Result | Actual Status |
|---|---|---|
| Department groups created | `10 / 10` | Pending Ubuntu execution |
| User accounts created | `100 / 100` (10 per group) | Pending Ubuntu execution |
| Unique UIDs | `100 / 100` | Pending Ubuntu execution |
| Valid home directories & `/bin/bash` shell | `100 / 100` | Pending Ubuntu execution |
| OpenSSL unique passwords set (`P`) | `100 / 100` | Pending Ubuntu execution |
| First-login password change (`chage -d 0`) | `100 / 100` | Pending Ubuntu execution |
| Re-run idempotency test | `0 created, 100 skipped, 0 failed` | Pending Ubuntu execution |
| Root-only credential file permissions | `-rw------- root root` (`600`) | Pending Ubuntu execution |

### Screenshots Checklist (`output/screenshots/`)
- [ ] `01_environment_and_backup.png` – `openssl version` and `/root/day1_account_backup` backup listing.
- [ ] `02_user_management_run1.png` – First execution summary (10 groups, 100 users created).
- [ ] `03_password_management_run1.png` – Password configuration summary (no passwords exposed).
- [ ] `04_verify_accounts_report.png` – Output of `sudo ./verify_accounts.sh`.
- [ ] `05_chage_and_passwd_check.png` – `sudo passwd -S dev01` and `sudo chage -l dev01`.
- [ ] `06_idempotency_rerun.png` – Re-running both scripts showing accounts/passwords skipped.

---

## 7. Observations
- Using `getent group` and `id` before calling `groupadd`/`useradd` guarantees idempotent script execution.
- Checking `passwd -S` for status `P` prevents accidentally overwriting passwords of already-onboarded users during reruns.
- Storing credentials outside the Git repository with `700`/`600` permissions protects sensitive data from unauthorized local access and accidental version-control exposure.
- Generating passwords with `openssl rand` avoids weak, predictable, or hardcoded credentials.

---

## 8. Viva / Instructor Evaluation Questions and Answers

1. **What is the difference between `useradd` and `usermod`?**
   `useradd` creates a new user account in Linux, whereas `usermod` modifies an existing user account's attributes (such as groups, home directory, shell, or login name).

2. **What is the difference between primary and supplementary groups?**
   Every user has exactly one **primary group** (stored as the GID in `/etc/passwd`) which is assigned by default to new files the user creates. A user can also belong to zero or more **supplementary (secondary) groups** (listed in `/etc/group`) to gain additional access privileges.

3. **Why is the `-m` option used with `useradd`?**
   The `-m` option creates the user's home directory (e.g., `/home/dev01`) if it does not already exist and copies skeleton configuration files from `/etc/skel`.

4. **What is the purpose of `-g` in `useradd`?**
   The `-g` option specifies the user's **primary group** (by name or GID) instead of creating a new default group named after the username.

5. **Why is OpenSSL used in this assessment?**
   OpenSSL (`openssl rand`) provides a cryptographically strong pseudo-random number generator (CSPRNG) to produce unique, unpredictable initial passwords for every user account.

6. **What is the purpose of `chage -d 0`?**
   `chage -d 0` sets the date of the last password change to `0` (January 1, 1970), which forces the user to change their temporary password on the very next interactive login.

7. **Where does Linux store password hashes?**
   Encrypted/hashed passwords and password ageing metadata are stored in `/etc/shadow`, which is readable only by `root` (and the `shadow` group on Debian/Ubuntu).

8. **What happens if `usermod -G` is executed without `-a`?**
   Running `usermod -G groupname username` without `-a` (append) **replaces** all of the user's existing supplementary group memberships with only `groupname`, potentially removing important access such as `sudo`.

9. **How do you check the UID and GID of a user?**
   Using `id <username>` (displays UID, primary GID, and supplementary groups) or `getent passwd <username>` (fields 3 and 4 are UID and GID).

10. **How can you identify users belonging to a particular group?**
    - For supplementary members: `getent group <groupname>`
    - For primary group members: `awk -F: -v gid=$(getent group <groupname> | cut -d: -f3) '$4 == gid {print $1}' /etc/passwd`

---

## 9. Conclusion
The Day 1 automation suite successfully models and prepares complete Linux user and group onboarding for 10 department groups and 100 user accounts with secure OpenSSL password generation, first-login password expiry, idempotency, and verification reporting. Once executed on an Ubuntu Linux environment, final terminal outputs and screenshots will be archived in `output/screenshots/`.
