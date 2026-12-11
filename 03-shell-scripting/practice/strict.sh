#!/usr/bin/env bash
set -euo pipefail
echo "Step 1: copying config"
cp /no/such/file /tmp/
echo "Step 2: deploying app... (should NOT run!)"
