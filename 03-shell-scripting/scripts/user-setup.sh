#!/usr/bin/env bash
# user-setup.sh - create Linux users and groups in bulk from a CSV file
# Usage: sudo ./user-setup.sh <users.csv> [--dry-run]
set -euo pipefail

usage() {
  echo "Usage: sudo $0 <users.csv> [--dry-run]"
  echo "CSV format: username,group   (lines starting with # are ignored)"
}

if [[ $# -lt 1 || "$1" == "-h" || "$1" == "--help" ]]; then
  usage
  exit 1
fi

FILE=$1
MODE=${2:-apply}

case $MODE in
  apply)     DRY_RUN=false ;;
  --dry-run) DRY_RUN=true ;;
  *)         echo "Error: unknown option '$MODE'" >&2; usage; exit 2 ;;
esac

if [[ ! -f "$FILE" ]]; then
  echo "Error: file '$FILE' not found" >&2
  exit 2
fi

if [[ $DRY_RUN == false && $EUID -ne 0 ]]; then
  echo "Error: run with sudo (or use --dry-run to preview)" >&2
  exit 2
fi

created=()
skipped=()
invalid=()
declare -A new_groups=()
declare -A new_users=()

run() {
  if $DRY_RUN; then
    echo "  [dry-run] $*"
  else
    "$@"
  fi
}

while IFS=, read -r user group || [[ -n "$user" ]]; do
  user=$(echo "$user" | xargs)
  group=$(echo "${group:-devops}" | xargs)

  if [[ -z "$user" || "$user" == \#* ]]; then
    continue
  fi

  if ! [[ "$user" =~ ^[a-z_][a-z0-9_-]{0,31}$ ]]; then
    echo "INVALID  '$user' (lowercase letters, digits, - and _ only)"
    invalid+=("$user")
    continue
  fi

  if ! getent group "$group" > /dev/null && [[ -z "${new_groups[$group]:-}" ]]; then
    run groupadd "$group"
    echo "GROUP    created '$group'"
    new_groups[$group]=1
  fi

  if id "$user" &> /dev/null || [[ -n "${new_users[$user]:-}" ]]; then
    echo "SKIP     '$user' already exists"
    skipped+=("$user")
    continue
  fi

  run useradd -m -s /bin/bash -G "$group" "$user"
  echo "CREATED  '$user' (group: $group)"
  created+=("$user")
  new_users[$user]=1
done < "$FILE"

echo "-----------------------------------"
echo "Created : ${#created[@]}  ${created[*]:-}"
echo "Skipped : ${#skipped[@]}  ${skipped[*]:-}"
echo "Invalid : ${#invalid[@]}  ${invalid[*]:-}"
if $DRY_RUN; then
  echo "(dry run - no changes were made)"
fi
