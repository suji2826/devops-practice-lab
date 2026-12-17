<div align="center">

# 🐧 01 · Linux for DevOps

**The Linux skills every DevOps engineer uses daily — practiced hands-on on Ubuntu (WSL).**

![Linux](https://img.shields.io/badge/Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black)
![Ubuntu](https://img.shields.io/badge/Ubuntu%20(WSL)-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)
![Bash](https://img.shields.io/badge/Bash-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)

</div>

---

## 📖 Why Linux for DevOps?

Most servers, containers and cloud VMs run Linux. Docker images, Kubernetes nodes, CI runners and EC2 instances all expect you to navigate the file system, manage permissions, inspect processes, read logs and debug networking from a terminal — usually over SSH with no GUI.

---

## 🗂️ Table of Contents

1. [Linux File System](#-linux-file-system)
2. [Navigation & Files](#-navigation--files)
3. [Viewing & Searching](#-viewing--searching)
4. [Permissions & Ownership](#-permissions--ownership)
5. [Users & Groups](#-users--groups)
6. [Processes](#️-processes)
7. [Services (systemd)](#-services-systemd)
8. [Disk & Memory](#-disk--memory)
9. [Networking](#-networking)
10. [Package Management](#-package-management)
11. [Archives & Compression](#-archives--compression)
12. [Logs](#-logs)
13. [Redirection & Pipes](#-redirection--pipes)
14. [Real-World Troubleshooting](#-real-world-troubleshooting)
15. [Screenshots](#-screenshots)
16. [Interview Questions](#-interview-questions)
17. [Quick Cheat Sheet](#-quick-cheat-sheet)

---

## 🌳 Linux File System

Everything starts from root `/`. In Linux, **everything is a file** — even devices and processes.

```mermaid
flowchart TD
    R["/"] --> bin["/bin<br/>basic commands"]
    R --> etc["/etc<br/>config files"]
    R --> home["/home<br/>user folders"]
    R --> var["/var<br/>logs, variable data"]
    R --> tmp["/tmp<br/>temporary files"]
    R --> usr["/usr<br/>installed programs"]
    R --> opt["/opt<br/>third-party apps"]
    R --> proc["/proc<br/>process & kernel info"]
    R --> dev["/dev<br/>devices"]
    R --> rootdir["/root<br/>root user's home"]
```

| Directory | Why it matters in DevOps |
|---|---|
| `/etc` | Configs: `/etc/nginx/`, `/etc/ssh/sshd_config`, `/etc/hosts`, `/etc/passwd` |
| `/var/log` | Application and system logs — first place to look when something breaks |
| `/home` | User home directories (`~`) |
| `/tmp` | Temporary files, cleared on reboot |
| `/proc` | Live system info: `/proc/cpuinfo`, `/proc/meminfo` |
| `/opt` | Manually installed software |

**Absolute vs relative paths:** `/home/sujithap/app` (from root) vs `../app` (from where you are).

---

## 📂 Navigation & Files

| Command | What it does |
|---|---|
| `pwd` | Print current directory |
| `ls -lah` | List all files with details, human-readable sizes |
| `cd ~`, `cd -`, `cd ..` | Go home, previous dir, parent dir |
| `mkdir -p a/b/c` | Create nested directories |
| `touch file.txt` | Create an empty file / update timestamp |
| `cp -r src dest` | Copy files or folders |
| `mv old new` | Move or rename |
| `rm -rf dir` | Delete recursively (⚠️ no recycle bin) |
| `ln -s target link` | Create a symbolic link |
| `find / -name "*.log"` | Search for files |
| `tree` | Show folder structure |

```bash
mkdir -p ~/demo-app/{config,logs,scripts}
touch ~/demo-app/config/app.env
find ~/demo-app -type f
```

---

## 🔍 Viewing & Searching

| Command | What it does |
|---|---|
| `cat file` | Print whole file |
| `less file` | Scroll through a large file (`q` to quit) |
| `head -n 20` / `tail -n 20` | First / last lines |
| `tail -f app.log` | **Follow a log live** — used constantly in production |
| `wc -l file` | Count lines |
| `grep -rin "error" /var/log` | Search text recursively, case-insensitive, with line numbers |
| `grep -v` | Lines that do **not** match |
| `awk '{print $1}'` | Print columns |
| `sed 's/old/new/g'` | Find and replace |
| `sort`, `uniq -c`, `cut -d: -f1` | Sort, count duplicates, cut fields |

```bash
grep -i "error" app.log | wc -l
cut -d: -f1 /etc/passwd | sort | head
```

---

## 🔐 Permissions & Ownership

```
-rwxr-xr--  1  sujithap  devops  1024  deploy.sh
│└┬┘└┬┘└┬┘     └──┬───┘  └──┬─┘
│ │  │  └─ others: r--       │   group
│ │  └──── group:  r-x       owner
│ └─────── owner:  rwx
└───────── file type (- file, d directory, l link)
```

| Permission | Number | On a file | On a directory |
|---|---|---|---|
| `r` | 4 | read content | list files |
| `w` | 2 | modify | create/delete files inside |
| `x` | 1 | execute | enter (`cd`) |

| Command | What it does |
|---|---|
| `chmod 755 script.sh` | rwx for owner, r-x for group & others |
| `chmod 600 key.pem` | Only owner can read/write (SSH keys need this) |
| `chmod +x script.sh` | Make executable |
| `chown user:group file` | Change owner and group |
| `chown -R user:group dir` | Recursively |
| `umask` | Default permissions for new files |

> 💡 **Common values:** `755` scripts/dirs · `644` normal files · `600` private keys · `777` ❌ never in production.

---

## 👥 Users & Groups

| Command | What it does |
|---|---|
| `whoami`, `id` | Current user, UID, groups |
| `sudo adduser devuser` | Create a user (interactive) |
| `sudo useradd -m -s /bin/bash devuser` | Create user with home + bash |
| `sudo passwd devuser` | Set password |
| `sudo groupadd devops` | Create group |
| `sudo usermod -aG devops devuser` | Add user to a group (**-a** keeps existing groups) |
| `groups devuser` | Show user's groups |
| `sudo userdel -r devuser` | Delete user and home |
| `su - devuser` | Switch user |
| `sudo -l` | What can I run with sudo? |

Key files: `/etc/passwd` (users), `/etc/group` (groups), `/etc/shadow` (hashed passwords), `/etc/sudoers` (edit with `visudo`).

---

## ⚙️ Processes

| Command | What it does |
|---|---|
| `ps aux` | All running processes |
| `ps aux \| grep nginx` | Find a process |
| `top` / `htop` | Live CPU & memory usage |
| `pgrep -a python` | Find PIDs by name |
| `kill PID` | Graceful stop (SIGTERM 15) |
| `kill -9 PID` | Force kill (SIGKILL) — last resort |
| `pkill name` | Kill by name |
| `command &` | Run in background |
| `jobs`, `fg`, `bg` | Manage background jobs |
| `nohup cmd &` | Keep running after logout |
| `nice` / `renice` | Change priority |

```bash
sleep 300 &
jobs
pgrep -a sleep
kill %1
```

---

## 🔧 Services (systemd)

| Command | What it does |
|---|---|
| `systemctl status nginx` | Is the service running? |
| `sudo systemctl start/stop/restart nginx` | Control a service |
| `sudo systemctl enable nginx` | Start automatically on boot |
| `systemctl list-units --type=service` | All services |
| `journalctl -u nginx -f` | Follow a service's logs |

> ℹ️ On WSL, `systemd` must be enabled in `/etc/wsl.conf` (`[boot] systemd=true`); otherwise use `sudo service nginx start`.

---

## 💾 Disk & Memory

| Command | What it does |
|---|---|
| `df -h` | Disk space per filesystem |
| `du -sh *` | Size of each folder here |
| `du -ah / 2>/dev/null \| sort -rh \| head` | Biggest files/folders |
| `free -h` | RAM and swap usage |
| `lsblk` | Block devices / partitions |
| `mount`, `umount` | Mount / unmount filesystems |
| `uptime` | Load average |
| `vmstat 1 5` | CPU, memory, IO over time |

---

## 🌐 Networking

| Command | What it does |
|---|---|
| `ip a` | IP addresses of interfaces |
| `ping -c 4 google.com` | Is the host reachable? |
| `curl -I https://example.com` | HTTP headers / test an API |
| `wget URL` | Download a file |
| `ss -tulnp` | Open ports and which process listens |
| `nslookup` / `dig google.com` | DNS lookup |
| `traceroute google.com` | Path packets take |
| `ssh user@host` | Remote login |
| `scp file user@host:/path` | Copy over SSH |
| `cat /etc/hosts` | Local DNS overrides |

**Ports to remember:** 22 SSH · 80 HTTP · 443 HTTPS · 3306 MySQL · 5432 PostgreSQL · 6379 Redis · 8080 apps · 27017 MongoDB

```bash
ss -tulnp | grep :22
curl -s -o /dev/null -w "%{http_code}\n" https://github.com
```

---

## 📦 Package Management

| Command (Ubuntu/Debian) | What it does |
|---|---|
| `sudo apt update` | Refresh package list |
| `sudo apt upgrade -y` | Upgrade installed packages |
| `sudo apt install nginx -y` | Install |
| `sudo apt remove nginx` | Remove |
| `apt search htop` | Search |
| `apt list --installed` | Installed packages |
| `dpkg -l \| grep nginx` | Check if installed |

> RHEL / Amazon Linux use `yum` / `dnf` — same idea, different command.

---

## 🗜️ Archives & Compression

| Command | What it does |
|---|---|
| `tar -czvf backup.tar.gz dir/` | Create gzip archive |
| `tar -xzvf backup.tar.gz` | Extract |
| `tar -tzf backup.tar.gz` | List contents |
| `zip -r app.zip app/` / `unzip app.zip` | Zip / unzip |

`c` create · `x` extract · `t` list · `z` gzip · `v` verbose · `f` file

---

## 📜 Logs

| Location / Command | What's inside |
|---|---|
| `/var/log/syslog` | General system log (Ubuntu) |
| `/var/log/auth.log` | Logins, sudo, SSH attempts |
| `/var/log/nginx/` | Web server access & error logs |
| `journalctl -xe` | Recent systemd logs with details |
| `dmesg` | Kernel messages |
| `tail -f /var/log/syslog` | Watch live |

```bash
sudo grep "Failed password" /var/log/auth.log | wc -l   # failed SSH logins
```

---

## 🔀 Redirection & Pipes

| Syntax | Meaning |
|---|---|
| `>` | Write output to file (overwrite) |
| `>>` | Append |
| `2>` | Redirect errors |
| `&>` / `> file 2>&1` | Output + errors to same file |
| `\|` | Send output of one command into another |
| `/dev/null` | Discard output |
| `tee` | Show on screen **and** write to file |

```bash
ls /etc /nope > out.txt 2> err.txt
ps aux | sort -k3 -nr | head -5     # top 5 CPU processes
```

---

## 🧯 Real-World Troubleshooting

<details>
<summary><b>🔴 "Disk is full"</b></summary>

```bash
df -h
sudo du -sh /var/log/* | sort -rh | head
sudo journalctl --vacuum-size=200M
```
</details>

<details>
<summary><b>🔴 "App is not reachable on port 8080"</b></summary>

```bash
ss -tulnp | grep 8080          # is anything listening?
systemctl status myapp         # is the service up?
curl -v localhost:8080         # does it respond locally?
sudo ufw status                # is the firewall blocking it?
```
</details>

<details>
<summary><b>🔴 "Server is slow"</b></summary>

```bash
uptime                          # load average
top                             # which process eats CPU?
free -h                         # out of memory / swapping?
ps aux --sort=-%mem | head -5   # top memory users
```
</details>

<details>
<summary><b>🔴 "Permission denied" running a script or SSH key</b></summary>

```bash
ls -l deploy.sh && chmod +x deploy.sh
chmod 600 ~/.ssh/id_ed25519
```
</details>

---

## 📸 Screenshots

Every screenshot below was captured on Ubuntu (WSL) while practicing this module.

### 1. File System
Created a project folder structure with brace expansion and viewed it with `tree`.

![File system](screenshots/01-filesystem.png)

### 2. Permissions
New file starts as `644` (`-rw-r--r--`), becomes executable with `755`, then private with `600` — the permission used for SSH keys.

![Permissions](screenshots/02-permissions.png)

### 3. Users & Groups
Created a user and a group, added the user with `usermod -aG`, verified with `id` and `getent`, then cleaned up.

![Users and groups](screenshots/03-users-groups.png)

### 4. Processes & Jobs
Started a background job, found its PID with `pgrep`, and stopped it with `kill %1`.

![Processes](screenshots/04-processes.png)

### 5. Disk & Memory
Filesystem usage with `df -h`, RAM and swap with `free -h`, load average with `uptime`, and the biggest folders with `du | sort -rh`.

![Disk and memory](screenshots/05-disk-memory.png)

### 6. Networking — Open Ports
`ss -tuln` shows listening ports: SSH `22`, MySQL `3306`, Redis `6379` and DNS `53`.

![Networking](screenshots/06-networking.png)

### 7. Services — Nginx
Installed Nginx and confirmed the service is `active (running)` with its master and worker processes.

![Nginx service](screenshots/07-packages-services.png)

### 8. Text Processing & Redirection
Nginx answers `HTTP 200` on localhost; `cut | sort | head` lists users, `grep -c` counts bash users, and `>` / `2>` split normal output and errors into separate files.

![Text processing and redirection](screenshots/08-grep-pipes.png)

---

## 🎤 Interview Questions

<details>
<summary><b>Click to expand</b></summary>

1. **What does `chmod 755` mean?** Owner rwx (7), group r-x (5), others r-x (5).
2. **Hard link vs soft link?** A hard link points to the same inode; a soft (symbolic) link points to a path and breaks if the target is deleted.
3. **How do you find which process uses port 80?** `ss -tulnp | grep :80` or `lsof -i :80`.
4. **`kill` vs `kill -9`?** `kill` sends SIGTERM so the process can clean up; `-9` (SIGKILL) force-stops it immediately.
5. **How do you check disk and memory usage?** `df -h`, `du -sh`, `free -h`.
6. **What is `/etc/passwd` vs `/etc/shadow`?** passwd holds user account info; shadow holds hashed passwords readable only by root.
7. **How do you follow a log in real time?** `tail -f file` or `journalctl -u service -f`.
8. **What is a daemon?** A background service process, usually managed by systemd.
9. **What does `2>&1` mean?** Redirect stderr (2) to wherever stdout (1) is going.
10. **How do you make a service start on boot?** `sudo systemctl enable <service>`.
11. **What is load average?** Average number of processes running or waiting for CPU over 1, 5 and 15 minutes.
12. **Why `usermod -aG` and not `-G`?** `-G` alone replaces all the user's groups; `-a` appends.

</details>

---

## ⚡ Quick Cheat Sheet

```bash
# Files
ls -lah | cd | mkdir -p | cp -r | mv | rm -rf | find . -name "*.log"
# View & search
cat | less | head | tail -f | grep -rin | awk | sed | sort | uniq -c
# Permissions & users
chmod 755 | chown user:group | sudo useradd -m | usermod -aG group user
# Processes & services
ps aux | top | kill PID | systemctl status|start|enable svc | journalctl -u svc -f
# System
df -h | du -sh | free -h | uptime | lsblk
# Network
ip a | ping | curl -I | ss -tulnp | dig | ssh | scp
# Packages & archives
sudo apt update && sudo apt install pkg | tar -czvf | tar -xzvf
```

---

<div align="center">

⬅️ [Back to DevOps Practice Lab](../README.md) · ➡️ [Next: Git & GitHub](../02-git-github/README.md)

</div>
