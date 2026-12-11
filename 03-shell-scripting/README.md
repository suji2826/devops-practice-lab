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
│   └── backup.sh         # timestamped, verified backups with retention
├── practice/
│   ├── args-demo.sh      # functions, arguments, defaults
│   ├── no-strict.sh      # what happens without strict mode
│   └── strict.sh         # same script with set -euo pipefail
└── screenshots/
```

---

## 🛠️ Scripts

| Script | What it does | Concepts used |
|---|---|---|
| [`health-check.sh`](scripts/health-check.sh) | Checks CPU, memory and disk usage against limits, logs results, exits `1` on alerts | functions, default args, regex validation, `vmstat`/`free`/`df` + `awk`, arithmetic, `tee` logging, exit codes |
| [`backup.sh`](scripts/backup.sh) | Creates a timestamped `.tar.gz`, verifies it, deletes backups older than N days | argument validation, parameter expansion, `trap ... ERR` cleanup, `tar`, `find -mtime -delete` |

### Usage

```bash
./scripts/health-check.sh                 # default limits 80 80 80
./scripts/health-check.sh 70 75 90        # custom CPU / memory / disk limits
./scripts/health-check.sh --help

./scripts/backup.sh ~/demo-app             # backup to ~/backups, keep 7 days
./scripts/backup.sh ~/demo-app ~/backups 3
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

</details>

---

## 🗓️ Progress

- [x] **Day 1** — Functions, arguments, strict mode, validation · `health-check.sh`, `backup.sh`
- [ ] **Day 2** — `grep` / `awk` / `sed`, arrays, `case`, `while read` · log analyzer, user setup
- [ ] **Day 3** — `trap`, cron, `getopts`, `curl` + `jq`, ShellCheck · service monitor

---

<div align="center">

⬅️ [Back: Git & GitHub](../02-git-github/README.md) · 🏠 [DevOps Practice Lab](../README.md)

</div>
