# T1136.001: Create Local Account

Summary card for this simulation.

| Field | Value |
| :--- | :--- |
| Technique | T1136.001 (Create Local Account) - Persistence |
| Atomic test | Atomic Test #4: Create a new user in a command prompt |
| Tier | A |
| Date | 2026-12-10 (alert validation: 2026-12-16) |
| Result | Missed initially / Detected after fix |
| Tools that saw it | Sysmon / Windows Security / Wazuh / Splunk |
| Latency to SIEM / to alert | ~0.6-2.6s to SIEM / ~2-3s (Wazuh rule 100200) or up to 300s (Splunk scheduled alert) |
| Rule(s) created or changed | Sigma (`Local User Account Created`), Splunk SPL (`Windows Local User Account Created - T1136.001`), Wazuh rule `100200` (`level="8"`) |
| Main gap found | Broad Sysmon process-creation exclusion suppressed `EventCode=1` initially, paired with no dedicated `EventCode=4720` Splunk alert or `T1136.001` Wazuh rule |
| Linked risks / controls | `R-01`, `R-09`, `R-11`, `R-15`, `R-19`, `R-20` / `C-03`, `C-04`, `C-06`, `C-07`, `C-20` |

## Summary
Atomic Red Team Test #4 for `T1136.001` (Create Account: Local Account) was executed and cleaned up on `WIN11ENDPOINT` (`net.exe` / `net1.exe user /add` and `/del` for `T1136.001_CMD`), initially requiring ad hoc log hunting because a broad Sysmon exclusion suppressed `EventCode=1` and no dedicated account-creation alert existed. After fixing the Sysmon configuration, adding Wazuh custom rule `100200` and scheduled Splunk alert `Windows Local User Account Created - T1136.001` (`*/5 * * * *`, `10-minute` throttle by `host, target_user`), and re-testing to verify alert-driven triage and cross-index pivoting, detection coverage is validated for CLI `net.exe` - `net1.exe` account creation.

## Files

| File | Contents |
| :--- | :--- |
| [00_Test_Plan.md](./00_Test_Plan.md) | Scope, commands, safety, abort criteria |
| [01_Preflight_Checklist.md](./01_Preflight_Checklist.md) | Proof the lab was ready |
| [02_Execution_Log.md](./02_Execution_Log.md) | Exact commands and UTC times |
| [03_Detection_Report.md](./03_Detection_Report.md) | Results, logic, metrics, mappings |
| [04_Change_Record.md](./04_Change_Record.md) | Changes made and why |
| [05_Lessons_Learned.md](./05_Lessons_Learned.md) | What to improve |
| [06_Control_Test_Workpaper.md](./06_Control_Test_Workpaper.md) | Audit-style test of the linked controls |
| [07_Incident_Summary.md](./07_Incident_Summary.md) | SOC incident summary for reporting (`SIM-T1136.001-T4-2026-12-16`) |
| [Evidence/](./Evidence/) | Screenshots, raw events, queries, evidence index |
| [Detections/](./Detections/) | Portable Sigma, Splunk SPL, Wazuh XML, and Suricata rule files |

## Key Evidence
* [Splunk Triggered Alert Screenshot](./Evidence/Screenshots/Splunk_Triggered-Alert_20261216-105256.png) - Shows the scheduled Splunk alert `Windows Local User Account Created - T1136.001` (`EventCode=4720`) firing during post-tuning validation (`2026-12-16 10:52:55 EST`).
* [Splunk Triggered Alert Event Screenshot](./Evidence/Screenshots/Splunk_Triggered-Alert-Events_20261216-105256.png) - Shows the matched Windows Security `EventCode=4720` event backing the triggered Splunk alert (`10:52:55 EST`).
* [Wazuh Account Creation Rule](./Evidence/Screenshots/Wazuh_100200-Rule_20261216-105256.png) - Shows Wazuh custom rule `100200` (`T1136.001`) firing on local account creation (`10:52:55 EST`).
* [Splunk Sysmon SPL Screenshot](./Evidence/Screenshots/Splunk_Sysmon-SPL-SC_20261210-103125.png) - Confirms `12` restored Sysmon `EventCode=1` process-creation events (`cmd.exe`, `net.exe`, `net1.exe`, `HOSTNAME.EXE`, `whoami.exe`) on `WIN11ENDPOINT`.