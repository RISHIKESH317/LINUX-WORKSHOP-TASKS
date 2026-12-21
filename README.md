# Five-Day Embedded Linux Workshop Assessment

## Overview
This repository contains the practical assessment documentation, Bash automation scripts, command references, and verification guides prepared by **RISHIKESH** (**Register Number: `7376241EC274`**) for the **Five-Day Embedded Linux Workshop Assessment**.

The scope of this repository covers **Day 1, Day 2, and Day 3** of the official assessment document, focusing on Linux user and group management automation, APT/DPKG package management, and service management using `systemctl`.

> **Note on Output Authenticity:** Scripts, commands, and expected outputs are documented here. Actual terminal execution outputs and screenshots must be captured on an Ubuntu Linux machine/VM and placed in each day's `output/screenshots/` directory. No fabricated terminal outputs or screenshots are included.

## Author Details
- **Name:** RISHIKESH
- **Register Number:** `7376241EC274`
- **Repository:** [https://github.com/RISHIKESH317/LINUX-WORKSHOP-TASKS](https://github.com/RISHIKESH317/LINUX-WORKSHOP-TASKS)

---

## Completed Practical Modules

### [Day 1 – User and Group Management Automation](./Day-1_User-Group-Management/README.md)
- Creates 10 department groups (`developers`, `testers`, `devops`, `support`, `hr`, `finance`, `sales`, `marketing`, `designers`, `analysts`).
- Creates 100 user accounts (10 per department) with dedicated home directories, `/bin/bash` login shell, correct primary groups, and unique UIDs.
- Generates unique random passwords using OpenSSL (`openssl rand`), stores initial credentials securely in a root-only file (`/root/day1_account_backup/initial_credentials.csv`), and enforces first-login password change (`chage -d 0`) and ageing policies.
- Detects existing groups/users to prevent duplicate creation and avoids resetting existing users' passwords on rerun.
- Includes verification script, username/department reporting, summary counts, and all 10 Viva Q&As.

**Tools Used:** `bash`, `groupadd`, `useradd`, `usermod`, `openssl`, `chpasswd`, `passwd`, `chage`, `id`, `getent`.

### [Day 2 – APT Package Management](./Day-2_APT-Package-Management/README.md)
- Checks installation status of the `tree` package without auto-installing.
- Prompts administrator confirmation with `yes`/`no`/invalid input handling, installs only on confirmation, and verifies installation.
- Inspects package metadata (`apt show tree`), repository/version policy (`apt policy tree`), installed file list (`dpkg -L tree`), and executable ownership (`dpkg -S /usr/bin/tree`).
- Checks for available updates, removes the package (`sudo apt remove tree`), and verifies removal.
- Includes an enhanced script supporting CLI arguments, multiple packages, report generation, executable filtering, and purge/remove options, plus all 12 Viva Q&As.

**Tools Used:** `apt`, `apt show`, `apt policy`, `apt list`, `dpkg`, `dpkg -s`, `dpkg -L`, `dpkg -S`, `dpkg-query`.

### [Day 3 – Service Management Using systemctl](./Day-3_Service-Management/README.md)
- Lists, identifies, enables, starts, and verifies user-level services (`systemctl --user`).
- Lists installed system service unit files and explains safe identification, disabling, and stopping of unnecessary services.
- Documents listening TCP/UDP sockets and associated processes using `ss -tulnp` (or `nmap`).
- Reviews `cups.service`, `cron.service`, and `atd.service` for installation status, active state, purpose, and optimization decision.
- Includes a safe read-only audit script (`service_audit.sh`), final verification checklist, and all 12 Viva Q&As.

**Tools Used:** `systemctl`, `systemctl --user`, `ss`, `nmap` (optional).

---

## Repository Structure

```text
LINUX-WORKSHOP-TASKS/
│
├── Day-1_User-Group-Management/
│   ├── README.md
│   ├── commands.txt
│   ├── user_management.sh
│   ├── password_management.sh
│   ├── verify_accounts.sh
│   └── output/
│       └── screenshots/
│           └── .gitkeep
│
├── Day-2_APT-Package-Management/
│   ├── README.md
│   ├── commands.txt
│   ├── package_manager.sh
│   └── output/
│       └── screenshots/
│           └── .gitkeep
│
├── Day-3_Service-Management/
│   ├── README.md
│   ├── commands.txt
│   ├── service_audit.sh
│   └── output/
│       ├── final_verification.txt
│       └── screenshots/
│           └── .gitkeep
│
└── README.md
```

---

## Environment
- **Operating System:** Ubuntu Linux (Virtual Machine / Lab Environment)
- **Shell:** Bash
- **Version Control:** Git
- **Repository Hosting:** GitHub

## Learning Outcomes
- Automated bulk Linux user, group, password, and ageing administration using idempotent Bash scripts.
- Applied secure credential handling practices with OpenSSL and root-only file permissions.
- Mastered package lifecycle management, inspection, ownership lookup, and removal using APT and DPKG.
- Learned safe system and user service auditing, optimization, and verification using `systemctl`.
- Gained practical experience identifying listening network ports and owning processes with `ss`.

## Pending Practical Evidence
To finalize submission, execute the scripts and commands on an Ubuntu Linux VM/lab system and add real screenshots/logs into:
- `Day-1_User-Group-Management/output/screenshots/`
- `Day-2_APT-Package-Management/output/screenshots/`
- `Day-3_Service-Management/output/screenshots/` and `Day-3_Service-Management/output/final_verification.txt`
