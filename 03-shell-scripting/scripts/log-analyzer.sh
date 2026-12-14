#!/usr/bin/env bash
# log-analyzer.sh - summarise an Nginx/Apache access log
# Usage: ./log-analyzer.sh <access_log> [top_n]
set -euo pipefail

usage() {
  echo "Usage: $0 <access_log> [top_n]"
  echo "Example: $0 practice/sample-access.log 3"
}

if [[ $# -lt 1 || "$1" == "-h" || "$1" == "--help" ]]; then
  usage
  exit 1
fi

LOG=$1
TOP=${2:-5}

if [[ ! -f "$LOG" ]]; then
  echo "Error: log file '$LOG' not found" >&2
  exit 2
fi

if ! [[ "$TOP" =~ ^[1-9][0-9]*$ ]]; then
  echo "Error: top_n must be a positive number" >&2
  exit 2
fi

declare -A classes=([2xx]=0 [3xx]=0 [4xx]=0 [5xx]=0)
total=0

# fields: 1=IP 4=date 6=method 7=path 9=status 10=bytes
while read -r _ _ _ _ _ _ _ _ status _; do
  total=$((total + 1))
  case $status in
    2??) key="2xx" ;;
    3??) key="3xx" ;;
    4??) key="4xx" ;;
    5??) key="5xx" ;;
    *)   continue ;;
  esac
  classes[$key]=$(( ${classes[$key]} + 1 ))
done < "$LOG"

if (( total == 0 )); then
  echo "Log file is empty"
  exit 0
fi

errors=$(( classes[4xx] + classes[5xx] ))
error_rate=$(awk -v e="$errors" -v t="$total" 'BEGIN { printf "%.1f", e * 100 / t }')
unique_ips=$(awk '{print $1}' "$LOG" | sort -u | wc -l)
total_bytes=$(awk '{ sum += $10 } END { print sum }' "$LOG")

line() { printf '%.0s-' {1..44}; echo; }

echo "📊 Access Log Report: $LOG"
line
printf "%-22s %s\n" "Total requests" "$total"
printf "%-22s %s\n" "Unique IPs" "$unique_ips"
printf "%-22s %s bytes\n" "Data served" "$total_bytes"
printf "%-22s %s%%\n" "Error rate (4xx+5xx)" "$error_rate"
line
echo "Status codes:"
for key in 2xx 3xx 4xx 5xx; do
  printf "  %-6s %s\n" "$key" "${classes[$key]}"
done
line
echo "Top $TOP IPs:"
awk '{print $1}' "$LOG" | sort | uniq -c | sort -rn | awk -v n="$TOP" 'NR <= n { printf "  %-16s %s requests\n", $2, $1 }'
line
echo "Top $TOP paths:"
awk '{print $7}' "$LOG" | sort | uniq -c | sort -rn | awk -v n="$TOP" 'NR <= n { printf "  %-16s %s hits\n", $2, $1 }'
line
echo "Server errors (5xx):"
awk '$9 ~ /^5/ { gsub(/[\[\"]/, ""); printf "  %s  %-14s %-6s %-16s %s\n", $4, $1, $6, $7, $9 }' "$LOG"
