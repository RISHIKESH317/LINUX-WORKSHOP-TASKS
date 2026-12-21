# Day 2 – APT Package Management

- **Author:** RISHIKESH
- **Register Number:** `7376241EC274`
- **Assessment Level:** Intermediate–Advanced | **Total Marks:** 100
- **Operating System:** Ubuntu / Debian | **Target Package:** `tree`

---

## 1. Objective
To understand and perform software package lifecycle management on Ubuntu Linux using `apt` and `dpkg`, including status verification, administrator-confirmed installation, metadata and repository inspection, file listing, ownership lookup, update checking, and package removal.

## 2. Introduction
Debian-based Linux distributions use two complementary package tools:
- **DPKG** (`dpkg`): Low-level tool that installs, inspects, lists, and removes local `.deb` packages.
- **APT** (`apt`): High-level frontend that manages remote repositories, downloads packages, resolves dependencies automatically, and invokes `dpkg` underneath.

---

## 3. Task-Wise Explanation & Commands Used

### Task 1 – Check Package Installation Status (15 Marks)
Checks whether `tree` is installed without installing it automatically:
```bash
dpkg -s tree
dpkg -s tree | grep Status
```
- If installed: reports `Status: install ok installed`.
- If not installed: informs the administrator without modifying the system.

### Task 2 – Ask for Installation Confirmation (10 Marks)
Implemented interactively in [`package_manager.sh`](./package_manager.sh):
- Prompts `Do you want to install 'tree'? (yes/no):`.
- Accepts `yes`/`y` → installs with `sudo apt update && sudo apt install -y tree` and verifies with `dpkg -s tree`.
- Accepts `no`/`n` → cancels installation safely.
- Handles any invalid input with a retry message instead of proceeding or crashing.

### Task 3 – Display Package Information Using `apt show` (10 Marks)
```bash
apt show tree
```
Key metadata fields to record from actual execution:

| Field | Description | Actual Value (Record on Ubuntu) |
|---|---|---|
| Package name | Official package identifier | `tree` |
| Version | Package version string | *Pending Ubuntu output* |
| Architecture | Target CPU architecture (e.g., `amd64`) | *Pending Ubuntu output* |
| Maintainer | Maintainer / team contact | *Pending Ubuntu output* |
| Package size (`Download-Size`) | Compressed `.deb` archive size | *Pending Ubuntu output* |
| Installed size (`Installed-Size`) | Disk space occupied after install | *Pending Ubuntu output* |
| Description | Summary and purpose of package | Displays directory tree visually |
| Dependencies (`Depends`) | Required runtime libraries | *Pending Ubuntu output (typically `libc6`)* |

### Task 4 – Check Repository Information Using `apt policy` (10 Marks)
```bash
apt policy tree
```
Identifies:
- **Installed version** (currently installed on the system, or `(none)`).
- **Candidate version** (newest version available from configured repositories).
- **Package repository** (e.g., Ubuntu `universe` archive mirror).
- **Package priority** (APT pin priority, typically `500`).

**Difference between Installed Version and Candidate Version:**
- The **installed version** is the version currently present on the local machine.
- The **candidate version** is the version APT would install or upgrade to from configured repositories based on repository priority. If the candidate version is higher than the installed version, an upgrade is available.

### Task 5 – List Package Contents Using `dpkg -L` (15 Marks)
```bash
dpkg -L tree
dpkg -L tree | grep '/bin/'
dpkg -L tree | grep '/doc/'
dpkg -L tree | grep '/man/'
```
Standard expected locations on Ubuntu:
- **Executable:** `/usr/bin/tree`
- **Documentation directory:** `/usr/share/doc/tree`
- **Manual page:** `/usr/share/man/man1/tree.1.gz`

### Task 6 – Identify Package Ownership Using `dpkg -S` (15 Marks)
```bash
dpkg -S /usr/bin/tree
ls -l /usr/bin/tree
tree --version
```
- **Why package ownership lookup is useful:** It helps system administrators trace any binary, library, or configuration file back to the exact package that installed it—essential for security auditing, troubleshooting broken binaries, checking updates, or removing unused software.

### Task 7 – Additional Package Management Operations (15 Marks)
```bash
dpkg-query -W -f='Installed Version: ${Version}\n' tree
apt list --upgradable 2>/dev/null | grep '^tree/'
dpkg -L tree
dpkg -S "$(command -v tree)"
sudo apt remove tree
dpkg -s tree
hash -r
command -v tree
ls -l /usr/bin/tree
```
Verifies that `tree` is removed and `/usr/bin/tree` no longer exists.

---

## 4. Advanced Challenges Implemented
The script [`package_manager.sh`](./package_manager.sh) implements all advanced challenges from the assessment document:
- Accepts one or more package names as command-line arguments (defaults to `tree`).
- Supports checking multiple packages sequentially (`./package_manager.sh tree htop`).
- Detects unavailable or invalid package names and prints clear errors.
- Saves package details, policy, and ownership information into `package_report.txt`.
- Filters and displays only executable files from `dpkg -L`.
- Automatically looks up the package owner of the package executable using `dpkg -S`.
- Provides interactive `keep` / `remove` / `purge` options.
- Handles installation failures gracefully with error messages.

---

## 5. Output (Expected Output / Pending Execution on Ubuntu)

> **Important:** The commands above have not been executed on an Ubuntu Linux host from this workspace. Record your actual terminal results and screenshots in `output/screenshots/`.

### Screenshots Checklist (`output/screenshots/`)
- [ ] `01_status_check.png` – `dpkg -s tree` before installation.
- [ ] `02_install_confirmation.png` – Interactive confirmation & installation verification.
- [ ] `03_apt_show_tree.png` – Output of `apt show tree`.
- [ ] `04_apt_policy_tree.png` – Output of `apt policy tree`.
- [ ] `05_dpkg_L_tree.png` – Output of `dpkg -L tree`.
- [ ] `06_dpkg_S_tree.png` – Output of `dpkg -S /usr/bin/tree` and `tree --version`.
- [ ] `07_remove_verify.png` – `sudo apt remove tree` and verification that it is gone.

---

## 6. Observations
- Checking package status before installation prevents unintended system changes.
- `apt` handles repository metadata and dependency resolution automatically, while `dpkg` excels at inspecting installed files and ownership.
- Comparing `Installed` vs `Candidate` in `apt policy` immediately shows whether a package is up to date.
- `dpkg -S` makes file-to-package traceability fast and accurate.

---

## 7. Viva / Instructor Evaluation Questions and Answers

1. **What is the difference between `APT` and `DPKG`?**
   `DPKG` is the low-level package manager that works directly on local `.deb` files and does not resolve dependencies or fetch from repositories. `APT` is the high-level tool built on top of `DPKG` that fetches packages from remote repositories, resolves dependencies automatically, and manages upgrades.

2. **What is the difference between `apt update` and `apt upgrade`?**
   `apt update` refreshes the local package index cache from configured repositories without modifying installed software. `apt upgrade` downloads and installs newer versions of already-installed packages based on that updated index.

3. **What is the difference between `apt install` and `apt remove`?**
   `apt install` downloads, configures, and installs a package (and its dependencies). `apt remove` uninstalls the package binaries while retaining its system-wide configuration files.

4. **What is the purpose of `apt show`?**
   Displays detailed metadata about a package, including its name, version, architecture, maintainer, download size, installed size, dependencies, repository section, and full description.

5. **What information does `apt policy` provide?**
   Shows the currently installed version, candidate version, configured repository sources, and APT priority scores for a package.

6. **What is the difference between installed version and candidate version?**
   The installed version is currently on the system; the candidate version is the version APT will install or upgrade to from available repositories according to priority.

7. **What is the purpose of `dpkg -L`?**
   Lists every file and directory installed on the filesystem by a specified installed package.

8. **What is the purpose of `dpkg -S`?**
   Searches the `dpkg` database to identify which installed package owns a given file path.

9. **How can you find which package provides a particular command?**
   Combine `command -v` with `dpkg -S`, for example: `dpkg -S "$(command -v tree)"`.

10. **What is the difference between `apt remove` and `apt purge`?**
    `apt remove` removes the package files but leaves configuration files intact. `apt purge` removes both the package files and its configuration files.

11. **What happens if you try to install an already-installed package?**
    If it is already the newest version, APT reports `<package> is already the newest version` and makes no changes. If a newer version is available, APT upgrades it.

12. **How do you check whether a package is completely installed?**
    Run `dpkg -s <package>` and check that the status line reads `Status: install ok installed`, or use `dpkg-query -W -f='${Status}\n' <package>`.

---

## 8. Conclusion
The Day 2 documentation and interactive automation script cover every required APT/DPKG operation, advanced challenge, and viva topic for managing the `tree` package on Ubuntu Linux. Actual execution logs and screenshots should be added after running the lab on Ubuntu.
