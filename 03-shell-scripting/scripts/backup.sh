#!/usr/bin/env bash
# backup.sh - compress a folder into a timestamped archive and remove old backups
# Usage: ./backup.sh <source_dir> [backup_dir] [keep_days]
set -euo pipefail

usage() {
  echo "Usage: $0 <source_dir> [backup_dir] [keep_days]"
  echo "Example: $0 ~/projects ~/backups 7"
}

if [[ $# -lt 1 || "$1" == "-h" || "$1" == "--help" ]]; then
  usage
  exit 1
fi

SRC=${1%/}
DEST=${2:-$HOME/backups}
KEEP_DAYS=${3:-7}

if [[ ! -d "$SRC" ]]; then
  echo "Error: source directory '$SRC' does not exist" >&2
  exit 2
fi

if ! [[ "$KEEP_DAYS" =~ ^[0-9]+$ ]]; then
  echo "Error: keep_days must be a number" >&2
  exit 2
fi

mkdir -p "$DEST"
name=$(basename "$SRC")
timestamp=$(date +%Y%m%d-%H%M%S)
archive="$DEST/${name}-${timestamp}.tar.gz"

trap 'echo "Backup failed, removing partial file" >&2; rm -f "$archive"' ERR

echo "Backing up $SRC ..."
tar -czf "$archive" -C "$(dirname "$SRC")" "$name"
tar -tzf "$archive" > /dev/null
size=$(du -h "$archive" | cut -f1)
echo "Backup created and verified: $archive ($size)"

deleted=$(find "$DEST" -name "${name}-*.tar.gz" -mtime +"$KEEP_DAYS" -print -delete | wc -l)
echo "Old backups removed (older than $KEEP_DAYS days): $deleted"

echo "Current backups:"
ls -lh "$DEST"
