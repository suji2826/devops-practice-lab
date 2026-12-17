#!/usr/bin/env bash
# linux-demo.sh - runs the Linux module demos one section at a time for screenshots
# Usage: ./linux-demo.sh   (asks for sudo once; press Enter after each screenshot)
set -uo pipefail

section() {
  clear
  echo "==================== $1 ===================="
}

pause() {
  echo
  read -rp "📸 Take screenshot '$1', then press Enter..." _
}

run() {
  echo "\$ $*"
  eval "$@"
}

sudo -v

section "01 · File system"
run "ls /"
run "mkdir -p ~/demo-app/{config,logs,scripts}"
run "tree ~/demo-app 2>/dev/null || find ~/demo-app"
pause "01-filesystem.png"

section "02 · Permissions"
run "touch /tmp/deploy.sh"
run "ls -l /tmp/deploy.sh"
run "chmod 755 /tmp/deploy.sh && ls -l /tmp/deploy.sh"
run "chmod 600 /tmp/deploy.sh && ls -l /tmp/deploy.sh"
rm -f /tmp/deploy.sh
pause "02-permissions.png"

section "03 · Users & groups"
run "sudo useradd -m -s /bin/bash linuxuser"
run "sudo groupadd devteam"
run "sudo usermod -aG devteam linuxuser"
run "id linuxuser"
run "getent group devteam"
pause "03-users-groups.png"
sudo userdel -r linuxuser 2>/dev/null
sudo groupdel devteam 2>/dev/null

section "04 · Processes"
sleep 300 &
bg_pid=$!
run "jobs"
run "pgrep -a sleep"
run "ps aux --sort=-%cpu | head -5"
run "kill $bg_pid"
sleep 1
run "pgrep -a sleep || echo 'sleep process stopped'"
pause "04-processes.png"

section "05 · Disk & memory"
run "df -h /"
run "free -h"
run "uptime"
run "du -sh ~/* 2>/dev/null | sort -rh | head -5"
pause "05-disk-memory.png"

section "06 · Networking"
run "ip -brief address"
run "ping -c 3 google.com"
run "curl -sI https://github.com | head -5"
run "ss -tuln | head -8"
pause "06-networking.png"

section "07 · Packages & services"
run "dpkg -l | grep -E '^ii +nginx ' | cut -c1-80"
run "sudo service nginx start"
run "service nginx status | head -3"
run "curl -s -o /dev/null -w 'nginx HTTP %{http_code}\n' http://localhost"
pause "07-packages-services.png"

section "08 · Text processing & redirection"
run "cut -d: -f1 /etc/passwd | sort | head -5"
run "grep -c bash /etc/passwd"
run "ls /etc /nope > /tmp/out.txt 2> /tmp/err.txt"
run "head -3 /tmp/out.txt"
run "cat /tmp/err.txt"
rm -f /tmp/out.txt /tmp/err.txt
pause "08-grep-pipes.png"

clear
echo "✅ All 8 Linux demos done. Copy the screenshots into 01-linux/screenshots/"
