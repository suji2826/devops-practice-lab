#!/usr/bin/env bash
set -euo pipefail

greet() {
  local name=$1
  local role=${2:-"DevOps learner"}
  echo "Hi $name, you are a $role"
}

add() { echo $(( $1 + $2 )); }

is_even() { (( $1 % 2 == 0 )); }

echo "Script name : $0"
echo "Arg count   : $#"
echo "All args    : $*"
echo "First arg   : ${1:-none}"

greet "${1:-Sujitha}" "${2:-}"

total=$(add 10 20)
echo "10 + 20 = $total"

if is_even 7; then
  echo "7 is even"
else
  echo "7 is odd (function returned $?)"
fi
