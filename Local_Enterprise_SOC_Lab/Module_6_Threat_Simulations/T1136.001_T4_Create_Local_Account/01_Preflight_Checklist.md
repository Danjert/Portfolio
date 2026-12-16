# Pre-flight Checklist: T1136.001 - Create Local Account

| Field | Entry |
| :--- | :--- |
| Technique | T1136.001 (Create Local Account) |
| Atomic test | Test #4 |
| Tier | A |
| Date | 2026-12-10 |
| Hat worn | SOC Analyst |
| Overall result | Pass |

## Checks

| # | Check | How | Result | Pass / Fail |
| :--- | :--- | :--- | :--- | :--- |
| 1 | Log sources are recent | Saved health search (tstats by index) | All systems healthy | Pass |
| 2 | Services running | `Get-Service SplunkForwarder, WazuhSvc, Sysmon64` | All three services running | Pass |
| 3 | Wazuh agent Active | Wazuh dashboard, Agents | Wazuh working as intended | Pass |
| 4 | Time zone and clocks agree | `w32tm /query /status` (endpoint), `timedatectl` (server) | All systems' times are in sync | Pass |
| 5 | Audit policy covers the test | `auditpol /get /category:*` | Logon/Logoff, Detailed Tracking, Account Management are active | Pass |
| 6 | Sysmon config as intended | `sysmon64 -c` (shows configuration) | Sysmon is working as intended | Pass |
| 7 | OPNsense logs and Suricata reaching Splunk | `index=opnsense` recent events | Recent events are reaching Splunk | Pass |
| 8 | Disk space healthy on the Splunk server | `df -h` | Server is healthy | Pass |
| 9 | Baseline noise recorded | Event counts for the last 15 minutes | opnsense: 525<br>win_logs: 55<br>Sysmon: 22<br>Wazuh: 1 | Pass |
| 10 | Exclusions recorded | Defender or other, with removal plan | No exclusions needed for this test | Pass |
| 11 | VM snapshot taken | VirtualBox | `pre_T1136.001_T4_2026-12-10` | Pass |

## Issues Found and Fixes
| Issue | Fix | Change record entry |
| :--- | :--- | :--- |
| N/A | N/A | N/A |

## Decision
Proceed; no issues detected.