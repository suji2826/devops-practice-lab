#!/usr/bin/env bash
# health-check.sh - checks CPU, memory and disk usage against thresholds
# Usage: ./health-check.sh [cpu_limit] [mem_limit] [disk_limit]
set -euo pipefail

usage() {
  echo "Usage: $0 [cpu_limit] [mem_limit] [disk_limit]"
  echo "Example: $0 70 75 90   (defaults: 80 80 80)"
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

CPU_LIMIT=${1:-80}
MEM_LIMIT=${2:-80}
DISK_LIMIT=${3:-80}
LOG_FILE="${LOG_FILE:-$HOME/health-check.log}"
alerts=0

for limit in "$CPU_LIMIT" "$MEM_LIMIT" "$DISK_LIMIT"; do
  if ! [[ "$limit" =~ ^[0-9]+$ ]] || (( limit > 100 )); then
    echo "Error: limits must be whole numbers between 0 and 100" >&2
    usage
    exit 2
  fi
done

log() {
  echo "$(date '+%F %T') $1" | tee -a "$LOG_FILE"
}

check() {
  local name=$1 value=$2 limit=$3
  if (( value >= limit )); then
    log "ALERT  $name ${value}% (limit ${limit}%)"
    alerts=$((alerts + 1))
  else
    log "OK     $name ${value}% (limit ${limit}%)"
  fi
}

cpu_idle=$(vmstat 1 2 | tail -1 | awk '{print $15}')
cpu=$((100 - cpu_idle))
mem=$(free | awk '/^Mem:/ {printf "%d", $3 * 100 / $2}')
disk=$(df / --output=pcent | tail -1 | tr -dc '0-9')

log "===== Health check on $(hostname) ====="
check "CPU   " "$cpu"  "$CPU_LIMIT"
check "Memory" "$mem"  "$MEM_LIMIT"
check "Disk  " "$disk" "$DISK_LIMIT"

if (( alerts > 0 )); then
  log "Result: $alerts alert(s) found"
  exit 1
fi
log "Result: all systems healthy"
