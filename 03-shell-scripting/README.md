<div align="center">

# 🐚 03 · Shell Scripting for DevOps

**Production-style Bash automation: strict mode, input validation, logging and meaningful exit codes.**

![Bash](https://img.shields.io/badge/Bash-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)
![Ubuntu](https://img.shields.io/badge/Ubuntu%20(WSL)-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)
![Status](https://img.shields.io/badge/Status-In%20Progress-yellow?style=for-the-badge)

</div>

---

## 📖 About

Shell scripts are the glue of DevOps: health checks, backups, deployments, log analysis and CI/CD steps all start as Bash. Every script here follows the same rules:

- ✅ `set -euo pipefail` — fail fast, never continue silently
- ✅ `--help` and input validation
- ✅ Functions instead of copy-pasted blocks
- ✅ Clear exit codes (`0` success, `1` problem found, `2` bad input)
- ✅ Tested with real runs — screenshots below

---

## 📁 Structure

```
03-shell-scripting/
├── scripts/
│   ├── health-check.sh   # CPU / memory / disk monitor with alerts
│   ├── backup.sh         # timestamped, verified backups with retention
│   ├── log-analyzer.sh   # access-log report: error rate, top IPs, 5xx errors
│   └── user-setup.sh     # bulk user & group creation from CSV (dry-run, idempotent)
├── practice/
│   ├── args-demo.sh      # functions, arguments, defaults
│   ├── no-strict.sh      # what happens without strict mode
│   ├── strict.sh         # same script with set -euo pipefail
│   ├── arrays-case.sh    # indexed & associative arrays, case
│   ├── sample-access.log # Nginx-style access log for practice
│   └── users.csv         # sample input for user-setup.sh
└── screenshots/
```

---

## 🛠️ Scripts

| Script | What it does | Concepts used |
|---|---|---|
| [`health-check.sh`](scripts/health-check.sh) | Checks CPU, memory and disk usage against limits, logs results, exits `1` on alerts | functions, default args, regex validation, `vmstat`/`free`/`df` + `awk`, arithmetic, `tee` logging, exit codes |
| [`backup.sh`](scripts/backup.sh) | Creates a timestamped `.tar.gz`, verifies it, deletes backups older than N days | argument validation, parameter expansion, `trap ... ERR` cleanup, `tar`, `find -mtime -delete` |
| [`log-analyzer.sh`](scripts/log-analyzer.sh) | Turns an access log into a report: totals, unique IPs, error rate, status codes, top IPs/paths, 5xx errors | `while read`, `case` patterns, associative arrays, `awk`, `sort \| uniq -c`, `printf` |
| [`user-setup.sh`](scripts/user-setup.sh) | Creates users and groups in bulk from a CSV, with `--dry-run` preview; safe to re-run | `IFS=, read`, regex validation, `getent` / `id` checks, arrays, `$EUID` sudo check, idempotency |

### Usage

```bash
./scripts/health-check.sh                 # default limits 80 80 80
./scripts/health-check.sh 70 75 90        # custom CPU / memory / disk limits
./scripts/health-check.sh --help

./scripts/backup.sh ~/demo-app             # backup to ~/backups, keep 7 days
./scripts/backup.sh ~/demo-app ~/backups 3

./scripts/log-analyzer.sh practice/sample-access.log 3

./scripts/user-setup.sh practice/users.csv --dry-run   # preview, no changes
sudo ./scripts/user-setup.sh practice/users.csv        # apply
```

---

## 📘 Day 1 — Functions, Arguments & Strict Mode

### Key concepts

| Syntax | Meaning |
|---|---|
| `$0`, `$1`, `$2` | Script name, first and second argument |
| `$#` | Number of arguments |
| `$@` / `$*` | All arguments |
| `${1:-default}` | Use a default when `$1` is empty |
| `${1%/}` | Remove a trailing `/` from `$1` |
| `local var` | Variable visible only inside a function |
| `result=$(func)` | Capture a function's output |
| `[[ $x =~ ^[0-9]+$ ]]` | Regex check (is it a number?) |
| `(( a >= b ))` | Arithmetic comparison |
| `trap 'cmd' ERR` | Run cleanup when a command fails |

### `set -euo pipefail`

| Flag | Effect |
|---|---|
| `-e` | Exit immediately when a command fails |
| `-u` | Treat unset variables as an error |
| `-o pipefail` | A pipeline fails if **any** command in it fails |

> 💡 Without strict mode a failed `cp` is ignored and the script keeps "deploying" with missing files. With it, the script stops at the first error — exactly what you want in CI/CD.

---

## 📘 Day 2 — Text Processing, Arrays, `case` & `while read`

### Text processing toolkit

| Tool | Used for | Example |
|---|---|---|
| `grep` / `grep -E` | Find matching lines (regex) | `grep -E '" (4\|5)[0-9]{2} ' access.log` |
| `awk` | Pick columns, filter, calculate | `awk '{ sum += $10 } END { print sum }'` |
| `sed` | Replace text / print line ranges | `sed 's/old/new/g'` |
| `cut` | Split by a delimiter | `cut -d' ' -f1,9` |
| `sort \| uniq -c \| sort -rn` | **Top-N pattern** — count and rank | most frequent IPs |

**Nginx access-log fields used by `awk`:**

```
192.168.1.10 - - [12/Dec/2026:10:00:01 +0530] "GET /index.html HTTP/1.1" 200 512
     $1                    $4                  $6      $7                 $9  $10
     IP                   date               method   path             status bytes
```

### Arrays & `case`

| Syntax | Meaning |
|---|---|
| `arr=("a" "b")`, `arr+=("c")` | Indexed array, append |
| `${arr[0]}`, `${arr[@]}`, `${#arr[@]}`, `${!arr[@]}` | Element, all, count, indexes |
| `declare -A map=([ssh]=22)` | Associative array (key → value) |
| `case $x in 2??) ;; a\|b) ;; *) ;; esac` | Pattern matching instead of long `if/elif` chains |

### DevOps concepts

- **Dry run** — show exactly what would change before changing anything (`--dry-run`).
- **Idempotency** — running a script again gives the same result; existing users and groups are detected and skipped, so it is safe to re-run.
- **Fail safely** — reject invalid input (`Bad User`), refuse to modify the system without `sudo`, use exit code `2` for misuse.

> 💡 With `set -o pipefail`, `... | head -n 5` can fail with SIGPIPE on large inputs, so the scripts use `awk 'NR <= n'` for top-N output instead.

---

## 📸 Screenshots

### 1. Functions & Arguments
Same script run with two arguments and with none — defaults (`${1:-...}`) take over, functions return values and exit codes.

![Functions and arguments](screenshots/01-functions-args.png)

### 2. Strict Mode
Without strict mode the script continues after a failed `cp` (exit `0` ❌). With `set -euo pipefail` it stops immediately (exit `1` ✅).

![Strict mode comparison](screenshots/02-strict-mode.png)

### 3. Health Check — All Healthy
`--help` output, then a normal run: every metric under its limit, logged with timestamps, exit code `0`.

![Health check all OK](screenshots/03-health-check-ok.png)

### 4. Health Check — Alerts & Validation
Limits set to 1% force alerts (exit `1`); invalid input like `150 abc` is rejected (exit `2`); results are appended to the log file.

![Health check alerts and validation](screenshots/04-health-check-alert.png)

### 5. Backup with Retention
Backup created and verified; a fake 10-day-old backup is removed automatically by the 7-day retention rule.

![Backup with retention](screenshots/05-backup.png)

### 6. Backup Validation
Missing arguments show usage, a non-existent folder is rejected with exit `2`, and the archive contents are listed to prove the backup is complete.

![Backup validation](screenshots/06-backup-validation.png)


### 7. Text Processing
`grep -E` finds 4xx/5xx lines, `awk` + `sort | uniq -c | sort -rn` ranks IPs, `awk` sums bytes, `sed` masks an IP, `cut` extracts fields.

![Text processing](screenshots/07-text-processing.png)

### 8. Arrays & `case`
Indexed array (add, count, loop with indexes), associative array of service ports, and a `case`-based deploy switch that rejects unknown environments with exit `2`.

![Arrays and case](screenshots/08-arrays-case.png)

### 9. Log Analyzer Report
20 requests analysed: 35% error rate, status-code breakdown, top 3 IPs and paths, and every 5xx error with timestamp.

![Log analyzer report](screenshots/09-log-analyzer.png)

Input validation — missing arguments, a missing file and a non-numeric `top_n` are all rejected with exit `2`:

![Log analyzer validation](screenshots/09b-log-analyzer-validation.png)

### 10. User Setup — Dry Run
Shows every `groupadd` / `useradd` it would run, flags the invalid name, skips existing users and duplicates — and refuses to apply without `sudo`.

![User setup dry run](screenshots/10-user-setup-dry-run.png)

### 11. User Setup — Apply
Users and groups created for real; `id` and `getent` confirm membership.

![User setup apply](screenshots/11-user-setup-apply.png)

### 12. User Setup — Idempotent Re-run
Running the same CSV again changes nothing: `Created : 0`, everything skipped.

![User setup idempotent](screenshots/12-user-setup-idempotent.png)

---

## 🎤 Interview Questions

<details>
<summary><b>Click to expand</b></summary>

1. **Why use `set -euo pipefail`?** So the script fails fast on errors, unset variables and broken pipes instead of silently continuing.
2. **Difference between `$@` and `$*`?** Quoted, `"$@"` keeps each argument separate; `"$*"` joins them into one string.
3. **How do you return a value from a function?** `echo` it and capture with `$(func)`; `return` only sets the exit status (0–255).
4. **How do you check if an argument is a number?** `[[ $x =~ ^[0-9]+$ ]]`.
5. **What does `trap` do?** Runs a command when the script receives a signal or hits an error/exit — used for cleanup.
6. **Why return different exit codes?** So monitoring tools and CI pipelines can tell "problem found" (1) from "used wrongly" (2).
7. **How do you delete files older than 7 days?** `find /path -mtime +7 -delete`.
8. **How do you find the top 5 IPs in an access log?** `awk '{print $1}' access.log | sort | uniq -c | sort -rn | head -5`.
9. **Indexed vs associative arrays?** Indexed arrays use numbers (`arr[0]`); associative arrays (`declare -A`) use string keys like a dictionary.
10. **What does idempotent mean?** Running a script many times gives the same result as running it once — it checks the current state before changing anything.
11. **Why add a `--dry-run` mode?** To preview changes safely before touching real systems, especially in production.
12. **`sed` vs `sed -i`?** Without `-i` the change is only printed; with `-i` the file itself is edited.

</details>

---

## 🗓️ Progress

- [x] **Day 1** — Functions, arguments, strict mode, validation · `health-check.sh`, `backup.sh`
- [x] **Day 2** — `grep` / `awk` / `sed`, arrays, `case`, `while read` · `log-analyzer.sh`, `user-setup.sh`
- [ ] **Day 3** — `trap`, cron, `getopts`, `curl` + `jq`, ShellCheck · service monitor

---

<div align="center">

⬅️ [Back: Git & GitHub](../02-git-github/README.md) · 🏠 [DevOps Practice Lab](../README.md)

</div>
