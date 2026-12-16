# Incident Summary: T1136.001 - Create Local Account

> **Note:** Controlled adversary simulation documented as a SOC incident summary for reporting.

| Field | Entry |
| :--- | :--- |
| Incident ID | `SIM-T1136.001-T4-2026-12-16` |
| Technique | T1136.001 (Create Local Account) |
| Atomic test | Test #4 |
| Tier | A |
| Status | Closed |
| Severity | **Medium** - Scheduled Splunk alert severity is `Medium` and Wazuh custom rule `100200` is `level="8"` (`T1136.001`); unauthorized local account creation establishes persistence, though no privilege escalation (`Event ID 4732`) or lateral movement occurred. |
| Detected by | Splunk scheduled alert `Windows Local User Account Created - T1136.001` (`index=win_logs EventCode=4720`) and Wazuh HIDS custom rule `100200` (`Windows local user account created`) |
| Detection time | `2026-12-16 10:52:55 EST` (`15:52:55 UTC`) |
| Systems affected | Host: `WIN11ENDPOINT` (`10.0.50.100`) / Account created: `T1136.001_CMD` (under initiating session `WIN11ENDPOINT\endpoint`) |

## Summary
On December 16, 2026 at `10:52:55`, the scheduled Splunk alert `Windows Local User Account Created - T1136.001` and Wazuh HIDS custom rule `100200` fired on `WIN11ENDPOINT` after detecting the creation of local user account `T1136.001_CMD` (`EventCode=4720`). Triage across Windows Security logs (`win_logs`), Sysmon, and Wazuh HIDS confirmed the account was created via command-line execution (`cmd.exe` -> `net.exe` -> `net1.exe user /add "T1136.001_CMD"`) as part of an authorized Atomic Red Team `T1136.001` (Test #4) detection validation exercise. The test cleanup command (`net1.exe user /del`) removed the temporary account (`EventCode=4726`), leaving no residual persistence or unauthorized access.

## Timeline

| Time (EST) | Event |
| :--- | :--- |
| `2026-12-16 10:52:54` | Authorized Atomic Red Team `T1136.001` Test #4 executes on `WIN11ENDPOINT` under `WIN11ENDPOINT\endpoint`, spawning `cmd.exe` -> `net.exe` -> `net1.exe user /add "T1136.001_CMD"` and generating Windows Security `EventCode=4720`. |
| `2026-12-16 10:52:55` | Wazuh HIDS custom rule `100200` (`level="8"`, `T1136.001`) triggers on `WIN11ENDPOINT`, and the scheduled Splunk alert `Windows Local User Account Created - T1136.001` (`index=win_logs EventCode=4720`) fires with matching `EventCode=4720` event details. |
| `2026-12-16 10:53:00` | SOC analyst begins alert triage, reviewing the triggered Splunk alert (`host`, `target_user=T1136.001_CMD`, `EventCode=4720`) and confirming the initial account creation event details. |
| `2026-12-16 10:54:15` | Going beyond the pre-configured alert, the analyst pivots across Splunk indexes (`index=sysmon` and `index=win_logs`) and Wazuh HIDS alerts (`rule.id=100200` and companion rules) to reconstruct the full process lineage (`cmd.exe` -> `net.exe` -> `net1.exe`, `EventCode=1`), inspect surrounding Windows Security lifecycle events (`4688`, `4722`, `4724`, `4738`, `4798`), verify no local `Administrators` group additions (`EventCode=4732`), and confirm automated cleanup removed `T1136.001_CMD` (`EventCode=4726`) within the authorized `T1136.001` Test #4 window. |
| `2026-12-16 10:58:00` | Alert evidence screenshots captured ([Splunk Triggered Alert Screenshot](./Evidence/Screenshots/Splunk_Triggered-Alert_20261216-105256.png), [Splunk Triggered Alert Event Screenshot](./Evidence/Screenshots/Splunk_Triggered-Alert-Events_20261216-105256.png), [Wazuh Account Creation Rule](./Evidence/Screenshots/Wazuh_100200-Rule_20261216-105256.png)) and incident closed as a verified simulation. |

## Indicators of Compromise (IOCs)

| Type | Indicator | Context | Disposition |
| :--- | :--- | :--- | :--- |
| Host / Endpoint | `WIN11ENDPOINT` (`10.0.50.100`) | Affected endpoint where local account creation executed | Lab Asset |
| Local Account | `T1136.001_CMD` | Unauthorized/test local user created (`EventCode=4720`) and removed (`EventCode=4726`) | Simulated Artifact |
| User Session | `WIN11ENDPOINT\endpoint` | Initiating user context executing the Atomic Red Team test | Authorized Operator |
| Process Chain | `cmd.exe` -> `net.exe` -> `net1.exe` | Parent-child execution lineage captured in Sysmon `EventCode=1` | Behavioral Observable |
| Command Line | `net user /add "T1136.001_CMD"` / `net1 user /add "T1136.001_CMD"` | Account creation CLI arguments | Behavioral Observable |
| Command Line | `net user /del "T1136.001_CMD"` / `net1 user /del "T1136.001_CMD"` | Account cleanup CLI arguments | Behavioral Observable |

## Impact
* **Actual impact:** Limited to a single lab workstation (`WIN11ENDPOINT`) and one temporary local user account (`T1136.001_CMD`), which was immediately removed during test cleanup (`EventCode=4726`). No production accounts, domain identities, or sensitive data were exposed or modified.
* **Potential impact (hypothetical, if uncontained in production):** If an attacker executed `T1136.001` outside a simulation, the rogue local account could provide persistent backdoor access, enable follow-on privilege escalation into local `Administrators` (`EventCode=4732`), or facilitate lateral movement across internal network segments.

## Response Actions
1. **Triage:** Reviewed the triggered Splunk alert (`Windows Local User Account Created - T1136.001`) and Wazuh rule `100200` on `WIN11ENDPOINT`, confirming `target_user=T1136.001_CMD` (`EventCode=4720`), tracing process execution (`cmd.exe` -> `net.exe` -> `net1.exe`) in `index=sysmon`, and verifying the activity against the authorized `T1136.001` Test #4 simulation window.
2. **Containment:** Verified that the test account `T1136.001_CMD` was disabled/deleted and did not remain active on `WIN11ENDPOINT`. (In a live unauthorized incident, the analyst would immediately disable or remove the rogue account via `net user <target_user> /active:no` or `/del`, isolate the host, and reset credentials for the initiating session user.)
3. **Eradication and recovery:** Confirmed Windows Security `EventCode=4726` (user account deleted) and Wazuh rule `60111` fired following `Invoke-AtomicTest T1136.001 -TestNumbers 4 -Cleanup`, restoring `WIN11ENDPOINT` to its clean pre-test baseline with no residual local user accounts.
4. **Follow-up and tuning:** Archived the triggered alert screenshots in [Evidence](./Evidence) and confirmed that scoping rules strictly to `EventCode=4720` with a `10-minute` throttle by `host, target_user` prevented alert noise from companion lifecycle events (`4722`, `4724`, `4738`, `4726`).

## Recommendations
* **Detection Engineering:** Expand `T1136.001` detection coverage beyond CLI `net.exe`/`net1.exe` execution to monitor PowerShell `New-LocalUser` cmdlets, WMI/ADS account creation, and local privileged group additions (`EventCode=4732`, e.g., `Administrators` and `Remote Desktop Users`) (Tracked under `R-11`).
* **SOC Operations / Detection Engineering:** Test rapid repeat local account creation bursts on the same host and username to confirm the `10-minute` Splunk alert throttle (`host, target_user`) does not over-suppress multi-account activity (Tracked under `R-20` / `C-20`).
* **Endpoint Engineering:** Continue validating Sysmon configuration changes with `Sysmon64 -c` and monitoring `Microsoft-Windows-Sysmon/Operational` for `Event ID 255` queue drops so process creation telemetry (`EventCode=1`) remains intact during simulations (Tracked under `R-09` / `R-19`).