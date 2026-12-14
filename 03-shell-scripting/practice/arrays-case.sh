#!/usr/bin/env bash
set -euo pipefail

# 1. Indexed array
servers=("web-01" "web-02" "db-01")
echo "Servers      : ${servers[*]}"
echo "Count        : ${#servers[@]}"
echo "First server : ${servers[0]}"
servers+=("cache-01")
echo "After add    : ${servers[*]}"

for i in "${!servers[@]}"; do
  echo "  [$i] ${servers[$i]}"
done

# 2. Associative array (key -> value)
declare -A ports=([ssh]=22 [http]=80 [https]=443 [mysql]=3306)
echo "Ports:"
for service in "${!ports[@]}"; do
  printf "  %-6s -> %s\n" "$service" "${ports[$service]}"
done

# 3. case statement
env=${1:-dev}
case $env in
  dev)          echo "Deploying to DEV: 1 replica, debug ON" ;;
  staging|qa)   echo "Deploying to STAGING: 2 replicas" ;;
  prod)         echo "Deploying to PRODUCTION: 3 replicas, needs approval" ;;
  *)            echo "Unknown environment '$env' (use dev|staging|prod)"; exit 2 ;;
esac
