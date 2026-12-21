# Day 3 – Service Management Using `systemctl`

- **Author:** RISHIKESH
- **Register Number:** `7376241EC274`
- **Practical Lab | Total Marks:** 100

> **Safety Notice:** Do not blindly disable essential services such as networking (`NetworkManager`, `systemd-networkd`), SSH (`sshd`), login (`systemd-logind`), storage, or `cron` (when scheduled tasks are needed). Check service purpose and reverse dependencies before disabling or stopping any service. Run changes only on a designated Ubuntu VM or lab system.

---

## 1. Objective
To audit, manage, and optimize user-level and system-level Linux services using `systemctl`, inspect network listening sockets using `ss`/`nmap`, review `cups.service`, `cron.service`, and `atd.service`, and collect final verification reports.

## 2. Introduction
Modern Ubuntu Linux uses `systemd` as its init system and service manager. The `systemctl` utility controls both **system-level services** (managed as root for the whole machine) and **user-level services** (managed per logged-in user session with `--user`). Auditing running services and listening sockets reduces attack surface and saves system resources.

---

## 3. Task-Wise Explanation & Implementation

### Task 1 – Enable Required User Services (20 Marks)
Commands:
```bash
systemctl --user list-unit-files --type=service
systemctl --user list-unit-files --type=service --state=enabled
systemctl --user list-units --type=service --state=running

# Enable and start required user services (example: PipeWire audio on desktop Ubuntu)
systemctl --user enable --now pipewire.service pipewire-pulse.service

# Verify status
systemctl --user is-enabled pipewire.service pipewire-pulse.service
systemctl --user is-active pipewire.service pipewire-pulse.service
```

### Task 2 – Disable Unnecessary System Services (25 Marks)
Commands:
```bash
systemctl list-unit-files --type=service
systemctl list-units --type=service --state=running
systemctl list-unit-files --type=service --state=enabled

# Inspect status and reverse dependencies before disabling anything
systemctl status <service-name>
systemctl list-dependencies --reverse <service-name>

# Disable and stop ONLY confirmed unnecessary services
sudo systemctl disable --now <service-name>

# Verify final state
systemctl is-enabled <service-name>
systemctl is-active <service-name>
```

### Task 3 – Identify Running and Listening Services (25 Marks)
Use `ss` (or `nmap`) to inspect listening TCP/UDP ports:
```bash
sudo ss -tulnp
```
Record every observed listening socket from your Ubuntu machine in the table below:

| Port Number | Protocol (TCP/UDP) | Service Name | Process / Application | Required? (Yes/No) |
|---|---|---|---|---|
| *Pending Ubuntu output* | *TCP/UDP* | *e.g., ssh / systemd-resolved* | *e.g., sshd / systemd-resolve* | *Review per lab needs* |

*(Replace this placeholder row with real entries from `sudo ss -tulnp` on your Ubuntu VM.)*

### Task 4 – Optimize the System (20 Marks)
Review the following three services:

| Service | Purpose | Assessment Consideration | Command to Check | Action / Decision |
|---|---|---|---|---|
| `cups.service` | Printer management (Common Unix Printing System) | Disable if printing is not required | `systemctl status cups.service` | Record status on Ubuntu; disable with `sudo systemctl disable --now cups.service` only if printing is not needed |
| `cron.service` | Recurring scheduled tasks | Keep if scheduled jobs are required | `systemctl status cron.service` | Typically **keep enabled** unless confirmed unnecessary |
| `atd.service` | One-time scheduled tasks (`at` jobs) | Disable if not required | `systemctl status atd.service` | Record status on Ubuntu; disable only if one-time scheduled jobs are not needed |

Verification commands:
```bash
systemctl list-unit-files cups.service cron.service atd.service
systemctl is-enabled cups.service cron.service atd.service
systemctl is-active cups.service cron.service atd.service
```

### Task 5 – Final Verification (10 Marks)
Run the included read-only audit script [`service_audit.sh`](./service_audit.sh) on Ubuntu to save all required outputs to [`output/final_verification.txt`](./output/final_verification.txt):
```bash
chmod +x service_audit.sh
./service_audit.sh
```
Covers:
- Failed services (`systemctl --failed`)
- Currently running system services
- Installed system service unit files
- User-level services
- Listening network sockets and associated processes (`ss -tulnp`)

---

## 4. Output (Expected / Pending Execution on Ubuntu)

> **Important:** No service-management commands were executed on this Windows host. Capture actual outputs on your Ubuntu VM/lab system using `./service_audit.sh` and store screenshots in `output/screenshots/`.

### Screenshots Checklist (`output/screenshots/`)
- [ ] `01_user_services.png` – Output of `systemctl --user` listing and verification.
- [ ] `02_system_services.png` – Output of installed and running system services.
- [ ] `03_ss_tulnp.png` – Output of `sudo ss -tulnp`.
- [ ] `04_cups_cron_atd.png` – Status check and decision for `cups.service`, `cron.service`, `atd.service`.
- [ ] `05_final_verification.png` – Output of `systemctl --failed` and final summary.

---

## 5. Observations
- Checking reverse dependencies before disabling a service prevents breaking dependent components.
- `systemctl disable --now` ensures a service is both stopped immediately and prevented from starting on future boots.
- `ss -tulnp` is fast and local for inspecting listening ports and their owning PIDs/processes.
- `cron.service` is commonly kept active for system maintenance tasks, whereas `cups.service` and `atd.service` may be disabled on headless servers that do not print or use `at`.

---

## 6. Viva / Instructor Evaluation Questions and Answers

1. **What is the difference between `systemctl start` and `systemctl enable`?**
   `systemctl start` launches a service immediately for the current session only (it will not auto-start after a reboot). `systemctl enable` configures the service to start automatically at boot (by creating symlinks in target `.wants/` directories) without starting it immediately.

2. **What is the difference between `disable` and `disable --now`?**
   `systemctl disable` removes the boot-time symlinks so the service will not start on future boots, but leaves a currently running service active. `systemctl disable --now` both disables it for future boots **and** stops it immediately.

3. **What is the difference between `systemctl` and `systemctl --user`?**
   `systemctl` manages system-wide services owned by the system manager (typically requiring `sudo`). `systemctl --user` manages per-user session services running under the logged-in user's own `systemd --user` instance.

4. **How do you list all running services?**
   `systemctl list-units --type=service --state=running`

5. **How do you list failed services?**
   `systemctl --failed` (or `systemctl list-units --type=service --state=failed`).

6. **What is the difference between `ss` and `nmap`?**
   `ss` inspects the local Linux kernel's socket table directly (very fast, shows PIDs and process names with `-p`). `nmap` is a network scanner that probes ports over the network (useful for verifying what is externally reachable).

7. **What is a listening port?**
   A TCP or UDP port on which a process is actively waiting to accept incoming network connections or datagrams.

8. **What is the purpose of CUPS?**
   CUPS (Common Unix Printing System) manages printers, print queues, and print jobs on Linux systems.

9. **What is the difference between `cron` and `atd`?**
   `cron` runs **recurring** scheduled jobs defined in crontabs (e.g., hourly, daily, weekly). `atd` executes **one-time** scheduled jobs queued via the `at` command.

10. **How do you check whether a service is enabled?**
    `systemctl is-enabled <service-name>`

11. **How do you identify which process is using a port?**
    `sudo ss -tulnp | grep :<port-number>` (shows the PID and program name in the `users:(...)` column).

12. **Why should you check dependencies before disabling a service?**
    Disabling a service that other critical services rely on can cause cascading failures, loss of connectivity, broken login sessions, or system instability.

---

## 7. Conclusion
The Day 3 service management documentation, read-only audit script, command reference, and viva guide cover all five assessment tasks safely without modifying essential system services. Run `service_audit.sh` on an Ubuntu Linux VM to capture final verification output and screenshots.
