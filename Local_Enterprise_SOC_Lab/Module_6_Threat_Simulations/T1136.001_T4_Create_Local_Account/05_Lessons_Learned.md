# Lessons Learned: T1136.001 - Create Local Account

| Field | Entry |
| :--- | :--- |
| Technique | T1136.001 (Create Local Account) |
| Atomic test | Test #4 |
| Tier | A |
| Date | 2026-12-10 |

* **What worked:**
  * Windows Security logging (`EventCode=4720` plus companion events `4688`, `4722`, `4724`, `4738`, `4798`, and `4726`) and Wazuh HIDS alerting (`rule.id=100200` at `level="8"` with MITRE `T1136.001` mapping) captured local account creation and cleanup on `WIN11ENDPOINT` within ~1-2 seconds of execution.
  * Isolating `EventCode=4720` and throttling by `host, target_user` reduced noisy lifecycle events (`21` `win_logs` events and `9` Wazuh rule matches across creation and cleanup) into focused triage alerts.
  * Taking a VM snapshot beforehand and running `Invoke-AtomicTest T1136.001 -TestNumbers 4 -Cleanup` restored a clean baseline on `WIN11ENDPOINT` without residual test artifacts.

* **What did not:**
  * On the initial simulation run, an overly broad noise-reduction exclusion in `sysmonconfig-export.xml` suppressed Sysmon `EventCode=1` process creation telemetry on `WIN11ENDPOINT`, removing visibility into `cmd.exe`, `net.exe`, and `net1.exe` execution until fixed and re-tested.
  * Wazuh's built-in rule `60109` alone grouped account creation (`4720`) and account enablement (`4722`) without a dedicated `T1136.001` rule until custom rule `100200` was added.

* **Interesting:**
  * Creating a single local user via `net user` / `net1 user` generates a multi-event chain (`4688`, `4720`, `4722`, `4724`, `4738`, `4798`, and `4726` on cleanup) and triggers multiple Wazuh rules (`60109`, `60110`, `92052`, `92036`, `92040`, `92039`, and `60111`). While event scoping and correlation are essential for fast triage, this granular segmentation gives analysts and detection engineers a clear step-by-step picture of the activity during an incident.

## Changes to Make

| Area | Change | Owner | Status |
| :--- | :--- | :--- | :--- |
| Lab | Refine and verify `sysmonconfig-export.xml` exclusions so noise reduction never suppresses `EventCode=1` process creation on endpoints | Detection Engineer | Done |
| Process | Standardize pre-test VM snapshots, post-test cleanup verification, and cross-index triage pivots (`win_logs` -> `sysmon` -> `wazuh`) in runbooks | SOC Analyst | Done |
| Detection content | Deploy Wazuh custom rule `100200` (`T1136.001`) and configure the scheduled Splunk alert (`*/5 * * * *`, `10-minute` throttle) | Detection Engineer | Done |