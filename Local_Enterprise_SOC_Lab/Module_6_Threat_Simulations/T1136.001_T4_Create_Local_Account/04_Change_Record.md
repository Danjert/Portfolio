# Change Record: T1136.001 - Create Local Account

**Atomic test:** Test #4 | **Tier:** A

Record of every change made to the lab as a result of this simulation.

| ID | Date | Type | What changed | Why (gap closed) | Where | Before / after | Rollback | Linked risk |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **CR-01** | `2026-12-10` | Telemetry fix | Split and relocated an overlapping noise-reduction rule into an existing native `<ProcessCreate>` rule block | Overly broad Sysmon exclusion rule suppressed `EventCode=1` process creation logs on `WIN11ENDPOINT` | `sysmonconfig-export.xml` (`WIN11ENDPOINT` Sysmon configuration) | `0` `EventCode=1` events during initial test -> `12` `EventCode=1` events (`cmd.exe`, `net.exe`, `net1.exe`, etc.) on re-test | Restore previous `sysmonconfig-export.xml` backup/snapshot and reload `Sysmon64` | Evasion / blind spot if `EventCode=1` command-line process is missing |
| **CR-02** | `2026-12-10` | Rule | Added custom child rule `100200` (`level="8"`, `<if_sid>60109</if_sid>`, `<field name="win.system.eventID">^4720$</field>`, `<mitre><id>T1136.001</id></mitre>`) | Base rule `60109` grouped account creation (`4720`) and enablement (`4722`) without explicit `T1136.001` MITRE tagging | Wazuh `local_rules.xml` (`Detections/wazuh.xml`) | Generic rule `60109` match -> dedicated rule `100200` (`T1136.001`) with target username in alert description | Remove rule `100200` from `local_rules.xml` and restart Wazuh Manager | Unflagged `T1136.001` local account creation in HIDS alerts |
| **CR-03** | `2026-12-10` | Configuration | Created scheduled alert `Windows Local User Account Created - T1136.001` in Splunk | Local account creation (`EventCode=4720`) previously required manual ad-hoc Splunk searches rather than automated notifications | Splunk Saved Alerts (`index=win_logs EventCode=4720`; `Detections/splunk.spl`) | No scheduled alert -> automated scheduled alert every 5 minutes | Disable or delete `Windows Local User Account Created - T1136.001` in Splunk Alerts | Delayed detection if analysts rely on ad-hoc searching |
| **CR-04** | `2026-12-10` | Tuning | Scoped primary `4720` detection to account creation and applied `10-minute` throttling by `host, target_user` | Single account lifecycle generates companion events (`4722`, `4724`, `4738`, `4726`) and overlapping 6-minute search windows | Splunk alert throttle & detection logic (`Detections/splunk.spl`, `Detections/sigma.yml`) | `21` raw `win_logs` events / `9` Wazuh matches across lifecycle -> `1` primary `4720` alert per created account | Remove throttle or broaden `EventCode` filter in the Splunk alert settings | Alert fatigue vs. suppressed repeat creations if throttle window is too wide |

## Notes

* **Order of changes:** Applied telemetry visibility (`CR-01`) first, followed by detection rules (`CR-02` - `CR-03`) and noise/lifecycle tuning (`CR-04`).
* **Exclusion and throttling risks:**
  * **Over-broad Sysmon exclusions (`CR-01`):** Excluding broad binaries or parent processes (`cmd.exe`, `powershell.exe`, `net.exe`) can hide `EventCode=1` process used to create or stage persistence accounts.
  * **Over-broad `host, target_user` throttling (`CR-04`):** If an attacker creates a second local account with the same `target_user` name on the same `host` within 10 minutes, throttling suppresses a second notification; pairing with `4732` (privileged group addition) monitoring helps mitigate that risk