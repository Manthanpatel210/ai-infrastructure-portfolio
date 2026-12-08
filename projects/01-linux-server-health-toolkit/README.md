# Linux Server Health & Troubleshooting Toolkit

**Status: In progress — implementation drafted; runtime validation pending**

A safe Bash toolkit for collecting basic Linux server health signals and producing a readable troubleshooting report.

## Goals
- Collect host, uptime and load information.
- Report memory and filesystem usage.
- Show the busiest processes.
- Summarise network interfaces and basic IP configuration.
- Check selected systemd services when systemd is available.
- Highlight resource thresholds without changing system configuration.

## Repository contents

    projects/01-linux-server-health-toolkit/
    ├── README.md
    └── scripts/
        └── linux-health-check.sh

## Requirements
- Linux host or virtual machine.
- Bash 4+ recommended.
- Standard utilities: date, hostname, uptime, df, ps, free (optional), and ip (optional).
- systemctl is optional; service checks are skipped when unavailable.

No root privileges are required for the default report. Some host details may be restricted by the operating system or container environment.

## Run

    chmod +x scripts/linux-health-check.sh
    ./scripts/linux-health-check.sh

To save a report:

    ./scripts/linux-health-check.sh | tee health-report.txt

## Checks
| Area | Signal | Interpretation |
|---|---|---|
| Host | Hostname and timestamp | Identifies machine and report time |
| Uptime | Uptime and load average | Quick workload snapshot |
| Memory | Used and available memory | Flags high memory utilisation |
| Storage | Filesystem usage | Flags filesystems at or above 85% |
| Processes | Top CPU-consuming processes | Helps identify resource-heavy processes |
| Networking | Interfaces and addresses | Confirms visible network configuration |
| Services | Selected systemd services | Reports active/inactive state when available |

## Safety
- Read-only checks: no service restarts, configuration edits, package installs or file deletion.
- Missing optional utilities are reported as unavailable.
- Thresholds are advisory and can be tuned.
- Review reports for hostnames, IP addresses and other sensitive details before publishing.

## Validation checklist
- [ ] Run on an Ubuntu or Debian virtual machine.
- [ ] Run on a second Linux distribution.
- [ ] Confirm the report completes when optional tools are missing.
- [ ] Compare disk and memory values with native system commands.
- [ ] Test a high-disk warning in a disposable environment.
- [ ] Review output for accidental disclosure.

**Validation status:** Not yet run in a Linux environment during this project build. No test results or performance claims are being made yet.

## Next improvements
1. Add automated shell tests with mocked command output.
2. Add configurable warning thresholds.
3. Export a machine-readable JSON report.
4. Add a GitHub Actions workflow for shell linting and tests.

[Back to AI Infrastructure Portfolio](../../README.md) · [GitHub profile](https://github.com/Manthanpatel210)
