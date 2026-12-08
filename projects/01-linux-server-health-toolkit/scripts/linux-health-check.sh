#!/usr/bin/env bash
# Linux Server Health & Troubleshooting Toolkit
# Read-only host checks. Does not modify system configuration.
set -uo pipefail

DISK_WARN="${DISK_WARN:-85}"
MEMORY_WARN="${MEMORY_WARN:-85}"
HOST="$(hostname 2>/dev/null || printf 'unknown')"

section() { printf '\n\n=== %s ===\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }

printf '%s\n' "LINUX SERVER HEALTH REPORT"
printf '%s\n' "Generated: $(date -Is 2>/dev/null || date)"
printf '%s\n' "Host: $HOST"

section "SYSTEM"
if have uname; then uname -a; else echo "uname: unavailable"; fi
if have uptime; then uptime; else echo "uptime: unavailable"; fi

section "LOAD AVERAGE"
if [[ -r /proc/loadavg ]]; then
  awk '{printf "1m: %s | 5m: %s | 15m: %s\n", $1, $2, $3}' /proc/loadavg
else echo "Load average: /proc/loadavg unavailable"; fi

section "MEMORY"
if have free; then
  free -h
  MEM_USED="$(free | awk '/^Mem:/ { if ($2 > 0) printf "%.0f", ($3/$2)*100; }')"
  if [[ "$MEM_USED" =~ ^[0-9]+$ ]]; then
    printf 'Memory used: %s%%\n' "$MEM_USED"
    if (( MEM_USED >= MEMORY_WARN )); then printf 'WARNING: memory usage is at or above %s%%\n' "$MEMORY_WARN"; fi
  fi
else echo "free: unavailable; memory summary skipped"; fi

section "FILESYSTEM USAGE"
if have df; then
  df -hP -x tmpfs -x devtmpfs 2>/dev/null | awk -v limit="$DISK_WARN" '
    NR == 1 { print; next }
    { print; value=$5; gsub(/%/, "", value);
      if (value ~ /^[0-9]+$/ && value >= limit)
        printf "WARNING: %s is at %s%% usage (threshold %s%%)\n", $6, value, limit
    }'
else echo "df: unavailable; filesystem summary skipped"; fi

section "TOP PROCESSES BY CPU"
if have ps; then ps -eo pid,comm,%cpu,%mem --sort=-%cpu 2>/dev/null | head -n 11; else echo "ps: unavailable"; fi

section "NETWORK"
if have ip; then
  ip -brief address 2>/dev/null || echo "Unable to read interface addresses"
  printf '\nDefault route:\n'
  ip route show default 2>/dev/null || echo "No default route shown or route command unavailable"
else echo "ip: unavailable; network summary skipped"; fi

section "KEY SYSTEMD SERVICES"
if have systemctl && systemctl is-system-running >/dev/null 2>&1; then
  for service in ssh sshd cron crond; do
    if systemctl list-unit-files "${service}.service" --no-legend 2>/dev/null | grep -q "${service}.service"; then
      state="$(systemctl is-active "$service" 2>/dev/null || true)"
      printf '%-8s %s\n' "$service" "${state:-unknown}"
    fi
  done
else echo "systemd unavailable or not running; service checks skipped"; fi

section "END OF REPORT"
echo "Review warnings in context; thresholds are advisory, not automatic diagnoses."
echo "This report is read-only and does not change the host."
