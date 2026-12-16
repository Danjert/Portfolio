# Detection Report: Create Local Account (T1136.001)

| Field | Value |
| :--- | :--- |
| **Author** | SOC Analyst |
| **Date** | 2026-12-10 |
| **Tier** | A |
| **Version** | 1.0 |
| **Lab environment** | [Lab README](../../README.md), [Network Map](../../Network_Map.md) |
| **Technique tested** | T1136.001 (Create Local Account), Test #4 |
| **Tools involved** | Sysmon, Windows Security, Wazuh, Splunk |
| **Status** | Partially detected |

---

## 1. Executive Summary

* **What was tested:** An adversarial simulation of local user account creation via the Windows command line (MITRE ATT&CK T1136.001, Atomic Red Team Test #4) was executed on `WIN11ENDPOINT` to evaluate how Windows Security logs, Sysmon, Wazuh and Splunk capture and alert on account creation persistence activity.
* **Result:** Following remediation of an initial Sysmon process-creation suppression issue, the re-test captured 12 Sysmon process-creation events, 21 Windows Security log events and 9 Wazuh rule matches across the 97-second test window.
* **Gap found:** An overly broad Sysmon process-creation exclusion rule intended to filter Splunk noise initially prevented Sysmon Event ID 1 generation on `WIN11ENDPOINT`.
* **Fix and re-test:** The Sysmon configuration was updated to restore Event ID 1 telemetry, and Splunk and Wazuh detection rules and tuning were established for local account creation.
* **Residual risk:** Detection coverage is validated in a simulated lab environment for command-line `net user` account creation and cleanup, so other account-creation methods (such as GUI, PowerShell local account cmdlets, scheduled tasks or Active Directory/domain accounts) might remain outside the scope of the rules.

## 2. Control View

This table frames the detection as a control. It is the core of the GRC story.

| Field | Entry |
| :--- | :--- |
| **Control objective** | Detect unauthorized or suspicious local user account creation (MITRE ATT&CK T1136.001) on monitored Windows endpoints and support timely investigation and containment |
| **Design: data source required** | Windows Security Event Log (`4688` process creation; `4720` account created; `4722` enabled; `4724` password reset; `4738` account changed; `4798` local group enumeration; `4726` account deleted), Sysmon operational log (`EventCode=1` process creation, `EventCode=11` file create) and Wazuh agent/manager alerts forwarded to Splunk (`index=win_logs`, `index=sysmon`, `index=wazuh`) |
| **Design: prerequisite configuration** | Windows Advanced Audit Policy enabled for Process Creation and User Account Management, `Sysmon64` running with an active XML configuration (`sysmonconfig-export.xml`), Wazuh agent and Splunk Universal Forwarder active on `WIN11ENDPOINT` (`10.0.50.100`), and Splunk/Wazuh detection rules and index parsers configured |
| **Operating effectiveness: result** | Detected across the test window (`2026-12-10 10:31:25` to `10:33:02` EST / epoch `1796916685` to `1796916782`) with ~1 second Wazuh alert latency relative to local endpoint event timestamps (`10:31:26.229` creation vs. `10:31:27.061`–`10:31:27.628` Wazuh alerts). |
| **Gap found** | An overly broad Sysmon process-creation exclusion rule aimed at reducing Splunk noise suppressed Sysmon `EventCode=1` generation prior to remediation. |
| **Remediation** | Relocated and refined the Splunk-related exclusion rule in `sysmonconfig-export.xml`, verified Sysmon64 on `WIN11ENDPOINT`, and identified tuning options (Splunk/Wazuh detection rule refinement). |
| **Re-test result** | **Pass (with noted tuning backlog):** post-remediation run captured 12 Sysmon `EventCode=1` events (`cmd.exe`, `net.exe`, `net1.exe`, `HOSTNAME.EXE`, `whoami.exe`), 21 `win_logs` events (`4688`, `4720`, `4722`, `4724`, `4738`, `4798`, `4726`) and 9 Wazuh rule matches (including rule `92040` level 12 and rules `60109`, `60110`, `60111` level 8) across creation and cleanup of `T1136.001_CMD`. |

## 3. Scenario & ATT&CK Context

* **Tactic and technique:** Persistence, T1136.001 Create Account: Local Account
* **Why attackers use it:** Attackers create local accounts to maintain persistent access to a system while blending in with legitimate user activity. They may keep a low profile to collect information or alter system settings to support ongoing access and follow-on actions.
* **Test performed:** Atomic Red Team Test #4 was executed and cleaned up using the PowerShell commands shown below, creating and removing the local test account `T1136.001_CMD` via the command line.
* **Scope and safety:** Executed in an isolated lab environment with a virtual machine snapshot taken beforehand and a cleanup step run at the end of the simulation.

```powershell
Invoke-AtomicTest T1136.001 -TestNumbers 4
Invoke-AtomicTest T1136.001 -TestNumbers 4 -Cleanup # Can also be removed via net user /del "T1136.001_CMD"
```

## 4. Expected Telemetry

| Source | Expected event | Key fields |
| :--- | :--- | :--- |
| Windows Security | `4720` (user account created), along with related account management events (`4722`, `4724`, `4738`, `4726`) and process creation (`4688`) | `TargetUserName`, `SubjectUserName`, `TaskCategory`, `EventCode` |
| Sysmon | `EventCode=1` (process creation) | `Image`, `CommandLine`, `ParentImage`, `TargetObject`, `Details`, `User` |
| Wazuh | Rules triggered for local account creation/modification/deletion and built in Mitre Att&ck mapping | `agent.name`, `rule.id`, `rule.level`, `rule.description` |
| Suricata | None expected for local account creation  | `signature`, `src_ip`, `dest_ip` |

## 5. Observed Results

| Source | Seen? | Event / rule | Time observed (EST) | Notes |
| :--- | :--- | :--- | :--- | :--- |
| Windows Security | Yes | `4688` (15), `4720` (1), `4722` (1), `4724` (1), `4738` (1), `4798` (1), `4726` (1) | `10:31:25.092` to `10:32:47.359` | Account `T1136.001_CMD` created (`4720`) at `10:31:26.229` and deleted (`4726`) at `10:32:47.359` |
| Sysmon | Yes (after fix) | `EventCode=1` (12) | `10:31:25.093` to `10:32:47.339` | Captured `cmd.exe`, `net.exe`, `net1.exe`, `HOSTNAME.EXE` and `whoami.exe` across creation and cleanup |
| Wazuh | Yes | Rules `60109` (lvl 8), `60110` (lvl 8), `92052` (lvl 4, x2), `92036` (lvl 3, x2), `92040` (lvl 12), `92039` (lvl 3), `60111` (lvl 8) | `10:31:27.061` to `10:32:48.466` | Correlated both account management (`4722`, `4738`, `4726`) and Sysmon `EventCode=1` (`net.exe` / `net1.exe` / `cmd.exe`) events |
| Splunk | Yes | `index=win_logs` (21), `index=sysmon` (12), `index=wazuh` (9) | `10:31:25.092` to `10:32:48.466` | Queried across epoch `1796916685` to `1796916782` on `WIN11ENDPOINT` |

### Timeline

| Time (EST) | Event |
| :--- | :--- |
| `10:31:25.000` | Test window starts (`2026-12-10`, epoch `1796916685`) and Atomic Red Team Test #4 executes (`Invoke-AtomicTest T1136.001 -TestNumbers 4`) |
| `10:31:25.092` | First telemetry recorded on `WIN11ENDPOINT` (`10:31:25.092` in `win_logs` `EventCode=4688`; `10:31:25.093` in `sysmon` `EventCode=1`) |
| `10:31:26.195` | Local account creation runs via `net1.exe` (`EventCode=1`), followed by `T1136.001_CMD` creation (`4720`) at `10:31:26.229` |
| `10:31:27.061` | First Wazuh alert fires (rule `60109`, level 8), followed by rule `92040` (level 12) at `10:31:27.628` |
| `10:32:47.359` | Cleanup removes `T1136.001_CMD` (`4726`), and Wazuh logs the final cleanup alert (`60111`, level 8) at `10:32:48.466` |
| `Post-test` | Splunk alert triggered (was configured as a post-test detection deliverable) |

* **Detection latency:** Telemetry and Wazuh alerts appeared within ~`1s` to `2s` of execution, with no ingestion or alerting delay affecting detection.
* **Evidence:**

  ![Splunk Sysmon SPL Screenshot](./Evidence/Screenshots/Splunk_Sysmon-SPL-SC_20261210-103125.png)

  ![Splunk Windows Security SPL Screenshot](./Evidence/Screenshots/Splunk_Windows-SPL-SC_20261210-103125.png)

  ![Splunk Wazuh SPL Screenshot](./Evidence/Screenshots/Splunk_Wazuh-SPL-SC_20261210-103125.png)

* > The Splunk exports(CSV) showing the results of this searches can be found in the [Evidence Index](./Evidence/Evidence_Index.md)

## 6. Detection Logic

The rules and queries in this section establish detection and alerting on Wazuh and Splunk when a local user account is created on a Windows host, enabling SOC analysts to triage events in a timely manner. Portable detection files are stored in [Detections](./Detections/), and the search queries used during investigation are documented in [Queries.md](./Evidence/Queries.md).

### 6.1 Sigma (portable form)

```yaml
title: Local User Account Created
id: 7a4c6f2e-5b1e-4b3b-9c2a-8d7e6f5a4b3c
status: experimental
description: Detects the creation of a local user account on a Windows host via Windows Security Event ID 4720.
references:
    - https://attack.mitre.org/techniques/T1136/001/
author: Detection Engineer
date: 2026-12-10
logsource:
    product: windows
    service: security
detection:
    selection:
        EventID: 4720
    condition: selection
fields:
    - TargetUserName
    - TargetDomainName
    - SubjectUserName
    - SubjectDomainName
    - ComputerName
falsepositives:
    - Legitimate local account provisioning by system administrators or configuration management scripts
level: medium
tags:
    - attack.persistence
    - attack.t1136.001
```

### 6.2 Splunk (SPL)

```spl
index=win_logs EventCode=4720
| stats count earliest(_time) AS first_seen latest(_time) AS last_seen values(user) AS target_user values(action) AS action values(name) AS event_name BY host
| where count >= 1
| convert ctime(first_seen) ctime(last_seen)
| table host target_user count action event_name first_seen last_seen
```
* **Alert settings:** Scheduled search running every `5 minutes` (`earliest=-6m@m latest=now`), trigger condition `Number of Results > 0` (**For each result**), throttled for `10 minutes` by `host, target_user`, severity `Medium`, action `Add to Triggered Alerts`.
* **Logic explained:**
  * `index=win_logs EventCode=4720` detects local user account creation directly from Windows Security audit logs (`A user account was created`).
  * `stats ... BY host` and `table ...` extract the affected endpoint, created username (`target_user`), and timestamps so the analyst can immediately pivot into `index=sysmon` for process execution flow and `index=wazuh` for HIDS alert correlation during triage.

### 6.3 Wazuh rule

```xml
<group name="local,windows,attack,">
  <rule id="100200" level="8">
    <if_sid>60109</if_sid>
    <field name="win.system.eventID">^4720$</field>
    <description>Windows local user account created: $(win.eventdata.targetUserName)</description>
    <mitre>
      <id>T1136.001</id>
    </mitre>
    <group>account_created,persistence,pci_dss_10.2.5,gdpr_IV_35.7.d,hipaa_164.312.b,nist_800_53_AC.2,</group>
  </rule>
</group>
```

* **Logic explained:**
  * **Parent rule (`<if_sid>60109</if_sid>`):** Chains onto Wazuh's built-in Windows Security rule `60109` (*User account enabled or created*), which normally groups both Event ID `4720` (account creation) and Event ID `4722` (account enabled) under a single generic alert.
  * **Matched fields (`<field name="win.system.eventID">^4720$</field>`):** Isolates Windows Security Event ID `4720` (*A user account was created*) and dynamically extracts `win.eventdata.targetUserName` into the alert description for triage.
  * **Severity level (`level="8"`) and MITRE mapping (`<id>T1136.001</id>`):** Assigned `level="8"` (medium-high severity, matching built-in rule `60109` and above Wazuh's default alert threshold) because local account creation can be legitimate administrative provisioning or unauthorized adversary persistence (`T1136.001` - Create Account: Local Account), requiring analyst verification against change records and process flow.

## 7. False Positives & Tuning

| Source of noise | Cause | Action taken | Result |
| :--- | :--- | :--- | :--- |
| **Wazuh built-in rule `60109`** | Fires on both Windows Event ID `4720` (account created) and `4722` (account enabled), generating redundant/ambiguous alerts during account provisioning | Created custom child rule `100200` (`<if_sid>60109</if_sid>`) matching `^4720$` exclusively and mapped it to `T1136.001` | Isolated account creation (`1` alert) from account enablement (`60109` on `4722`), eliminating ambiguity |
| **Atomic Red Team cleanup (`net1 user /del`) & lifecycle events (`4722`, `4724`, `4738`, `4726`)** | Creating a single Windows user generates multiple companion Security events (`4722`, `4724`, `4738`) and subsequent deletion (`4726`) | Scoped Splunk, Wazuh and Sigma rules strictly to `EventCode=4720` (`A user account was created`) and applied a `10-minute` throttle by `host, target_user` | Reduced `21` raw `win_logs` events and `9` Wazuh alerts per test run down to `1` actionable alert per created account |

* **Known benign triggers:** Authorized IT local account provisioning, RMM/MDM endpoint management scripts (such as Intune, SCCM, or Ansible onboarding tasks), automated software installers that create local service accounts (e.g., SQL Server, IIS, or backup agents), and lab provisioning workflows.
* **Tuning risk:** Suppressing alerts based solely on `SubjectUserName` (such as excluding `Administrator` or `SYSTEM`), `ParentImage` (`powershell.exe` or `cmd.exe`), or predictable naming prefixes (such as `svc_*` or `admin_*`) creates a blind spot that adversaries can abuse by compromising an administrative session or naming rogue persistence accounts after approved service patterns.

## 8. Gaps, Remediation & Re-Test

| Gap | Impact | Fix | Re-test result |
| :--- | :--- | :--- | :--- |
| **No Sysmon `Event ID 1` generated during test execution** | Sysmon did not log process creation (`Event ID 1`) when the Atomic Red Team test ran on `WIN11ENDPOINT` | Identified an overlapping custom noise-reduction rule in the Sysmon configuration file that was suppressing `Event ID 1`; separated the exclusion logic into an existing native `<ProcessCreate>` rule block to restore expected filtering | **Pass** - Process creation (`Event ID 1`) telemetry was restored (`12` events in [Splunk Sysmon SPL Export](./Evidence/Raw_events/Splunk_Sysmon-SPL_20261210-103125.csv)), enabling full process correlation |
| **No default Wazuh rule mapped to `T1136.001` for Windows Event ID `4720`** | Base Wazuh rule `60109` triggered generically on account creation/enablement without explicit MITRE ATT&CK `T1136.001` tagging in `wazuh` alerts | Added custom rule `100200` (`<if_sid>60109</if_sid>`, `<field name="win.system.eventID">^4720$</field>`) with `<mitre><id>T1136.001</id></mitre>` in `local_rules.xml` and restarted Wazuh Manager | **Pass** - Confirmed custom alert (`rule.id=100200`, `level=8`, `T1136.001`) |
| **No saved scheduled Splunk alert for `EventCode=4720`** | Account creation events (`win_logs`) required manual ad-hoc searches rather than generating automatic analyst notifications | Created scheduled alert `Windows Local User Account Created - T1136.001` (`*/5 * * * *`, `earliest=-6m@m`, `latest=now`, `Medium` severity, `Add to Triggered Alerts`) | **Pass** - Alert saved and verified against `index=win_logs EventCode=4720` results |
| **Limited standalone context in `win_logs` index (`user`, `action`, `name`)** | `win_logs` index captures account creation (`4720`) and lifecycle events, while exact process lineage (`Image`, `CommandLine`, `ParentImage`) resides in `sysmon` index | Documented analyst pivot workflow from `EventCode=4720` into `index=sysmon` (`EventCode=1`) and `index=wazuh` (`rule.id=100200`) in [Queries](./Evidence/Queries.md) | **Pass** - Validated cross-index correlation across `12` Sysmon events, `21` `win_logs` events, and `9` Wazuh alerts |

## 9. Metrics

| Metric | Value |
| :--- | :--- |
| **Detection latency (event to SIEM)** | **~0.6–2.6 seconds** (direct Splunk Universal Forwarder ingestion of `win_logs` and `Sysmon`; Wazuh HIDS alert forwarded to `index=wazuh` within ~2–3 seconds) |
| **Detection latency (event to alert)** | **~2–3 seconds** for Wazuh HIDS (`rule.id=100200` on Wazuh Manager/Dashboard); **up to 300 seconds (≤ 5 minutes)** for Splunk scheduled alert (`*/5 * * * *` cron interval) |
| **Alerts generated per test run** | **1 primary Splunk alert** (`Windows Local User Account Created - T1136.001`) and **1 custom Wazuh HIDS alert** (`rule.id=100200`) per local account created |
| **False positives observed** | **0** (all triggered alerts during testing corresponded to the simulated Atomic Red Team `T1136.001` account creation) |
| **Volume before and after tuning** | **42 total raw/baseline events** (`21` `win_logs` + `12` `Sysmon` + `9` `Wazuh` events) reduced to **1 actionable alert per detection layer** (`EventCode=4720` / `rule.id=100200`) |

## 10. Framework Mapping

| Framework | Mapping | Rationale |
| :--- | :--- | :--- |
| **MITRE ATT&CK** | **Persistence**, `T1136.001` (*Create Account: Local Account*) | Simulated local user account creation (`T1136.001` Test #4) on `WIN11ENDPOINT` and validated detection via Windows Event ID `4720`, Sysmon `Event ID 1`, Splunk SPL, and Wazuh rule `100200` |
| **MITRE D3FEND** | **Local Account Monitoring** (`D3-LAM` - *Detect* / *Analyze*) | Monitoring and analyzing local account activity (`EventCode=4720` and process creation context) to identify unauthorized account creation |
| **NIST CSF 2.0** | `DE.CM` (*Continuous Monitoring*), `DE.AE` (*Adverse Event Analysis*) | Implemented continuous endpoint log collection (`win_logs`, `Sysmon`, `Wazuh`), scheduled Splunk alerting, and triage queries |
| **NIST SP 800-53 Rev. 5** | `AC-2` (*Account Management*), `AU-2` (*Event Logging*), `AU-6` (*Audit Log Review, Analysis, and Reporting*), `SI-4` (*System Monitoring*) | Account creation audit records (`4720`) are logged, forwarded to Splunk/Wazuh, analyzed via SPL and triage pivots, and monitored via scheduled/HIDS rules |
| **CIS Controls v8** | **Control 8** (*Audit Log Management* - `8.2`, `8.5`), **Control 5** (*Account Management* - `5.1`, partial/monitoring alignment) | Covers collecting detailed endpoint audit/process logs (`win_logs` `4720`, Sysmon `Event ID 1`); supports visibility into newly created local accounts rather than full IAM lifecycle governance |
| **ISO/IEC 27001:2022 Annex A** | `A.8.15` (*Logging*), `A.8.16` (*Monitoring activities*), `A.5.16` (*Identity management* - partial/monitoring alignment) | Supports event logging (`win_logs`, `Sysmon`) and security monitoring (`Wazuh` + Splunk alerts) for identity/account creation events |
| **PCI DSS v4.0.1** | **Requirement 10** (`10.2.1.5`, `10.2.2`, `10.4.1` / `10.4.1.1` - logging & automated review alignment) | Supports logging account creation (`4720`) and related audit fields (`win_logs`, `Sysmon`) plus automated rule-based detection/review (`Wazuh` and `Splunk`) for in-scope system components |
| **HIPAA Security Rule** | 45 CFR Section 164.312(b) (*Audit Controls*), Section 164.308(a)(1)(ii)(D) (*Information System Activity Review* - monitoring alignment) | Demonstrates recording and reviewing endpoint account/process activity to detect unauthorized changes on systems that could store or process ePHI |
| **SOC 2 (Trust Services Criteria)** | `CC7.2` (*System Monitoring*), `CC6.1` / `CC6.2` (*Logical Access* - monitoring/change visibility alignment) | Provides continuous log ingestion and automated alerting on local user account creation to support anomaly detection and access oversight |

## 11. Analyst Response Guidance (Runbook)

1. **Triage:** Open the triggered Splunk alert (`Windows Local User Account Created - T1136.001`) or Wazuh rule `100200` and review the affected `host`, newly created account (`target_user` / `data.win.eventdata.targetUserName`), and event timestamps (`first_seen`, `last_seen`). Pivot into `index=sysmon` (`EventCode=1`) around `first_seen` to inspect `ParentImage`, `Image`, `CommandLine`, and `User` (the initiating session), and verify whether corresponding Wazuh HIDS alerts (`rule.id=100200`, `60109`, `60110`) fired on the same endpoint.

2. **Scope:** Query `index=win_logs` and `index=wazuh` across a `±10 minute` window for the same `host` and `target_user` to check for follow-on account modifications, specifically account enablement (`4722`), password resets (`4724`), attribute changes (`4738`), local group additions such as `Administrators` (`4732`), or rapid deletion (`4726` / `net1 user /del`). Expand the search across all endpoints (`host=*`) for the same `target_user` or `CommandLine` pattern to confirm whether the activity is isolated to a single workstation or occurring across multiple hosts.

3. **Decide:**
   * **Benign / Authorized:** An approved IT change ticket, RMM/MDM provisioning task, or known software installer accounts for the new local user, and no privilege escalation (`4732`) or anomalous parent process occurred.
   * **Suspicious:** An administrator or service account created a non-standard local user (`net user /add`, `New-LocalUser`, or GUI) without a documented change record, or the account was quickly created and deleted (`4720` followed closely by `4726`) in a manner consistent with red-team or administrative testing.
   * **Malicious:** The account creation was spawned by an anomalous parent process (e.g., `powershell.exe` with encoded/obfuscated commands, `mshta.exe`, Office macros, or a web shell), targets a disguised/backdoor username, or is immediately followed by addition to privileged local groups (`Administrators` / `Remote Desktop Users` via Event ID `4732`).
    
4. **Contain and escalate:** For **Suspicious** or **Malicious** activity, immediately disable or delete the unauthorized local account on the endpoint (`net user <target_user> /active:no` or `net user <target_user> /del`), isolate the host from the network if active compromise is confirmed, and initiate a credential reset and session revocation for the initiating `User` account. Escalate confirmed unauthorized persistence (`T1136.001`) to Tier 2 Incident Response with the host name, `target_user`, initiating `User`, Sysmon `CommandLine` / `ParentImage`, and full Splunk event timestamps.

5. **Close out:** Record the final disposition (**Benign**, **Suspicious**, or **Malicious**), ticket/incident reference, and timeline summary in the case notes. If legitimate administrative tooling or approved provisioning scripts triggered a false positive, submit a tuning recommendation to Detection Engineering with the verified `ParentImage`, `User`, and business justification.

## 12. Incident Summary

* **Summary:** On December 10, 2026 (`10:31:25 EST`), an adversary emulation test (`Atomic Red Team T1136.001` - *Create Account: Local Account*, Test #4) executed under the `WIN11ENDPOINT\endpoint` session on `WIN11ENDPOINT`, creating the local user account `T1136.001_CMD` via `cmd.exe` -> `net.exe` -> `net1.exe user /add` and subsequently removing it via `net1.exe user /del`. The activity was captured across Windows Security logs (`Event ID 4720`), Sysmon (`Event ID 1`), and Wazuh HIDS (`rule.id=100200`), and validated against the scheduled Splunk alert (`Windows Local User Account Created - T1136.001`).

* **Severity:** **Medium** (Splunk alert severity `Medium`; Wazuh rule `100200` `level="8"`). Local account creation establishes unauthorized persistence (`T1136.001`), though no privilege escalation into local `Administrators` (`Event ID 4732`) or lateral movement occurred during the test.

* **Impact:** Isolated to a single workstation (`WIN11ENDPOINT`) and one temporary local user account (`T1136.001_CMD`); no production accounts, domain identities, or sensitive data were compromised.

* **Actions taken:**
  * Confirmed test cleanup removed the temporary account (`Event ID 4726` / `net1 user /del`) and restored baseline local user state on `WIN11ENDPOINT`.
  * Corrected a Sysmon configuration rule conflict to restore `Event ID 1` process creation visibility during execution.
  * Deployed custom Wazuh rule `100200` (`T1136.001`) and configured the scheduled Splunk alert (`Windows Local User Account Created - T1136.001`, `*/5 * * * *`) for automated analyst notification and index triage.

> **Note:** For a detailed SOC triage version of this section see [07_Incident_Summary.md](./07_Incident_Summary.md)

## 13. Limitations

* **Single-endpoint lab scope:** Validation was performed on a single isolated Windows 11 workstation (`WIN11ENDPOINT`) using a controlled test run (`Atomic Red Team T1136.001` Test #4) rather than across a multi-host enterprise fleet with production background noise.

* **Untested variants and evasion techniques:** Testing covered standard CLI account creation (`net.exe` / `net1.exe user /add`); alternative local account creation methods, such as PowerShell (`New-LocalUser`), WMI/COM objects, SAM registry manipulation, Win32 API calls (`NetUserAdd`), or log-tampering/auditing-disablement evasion, were not executed in this test run.

* **Schedule-dependent alerting latency:** While Wazuh HIDS evaluates Event ID `4720` in near-real time (`~2–3 seconds`), primary Splunk alert notification latency (`≤ 5 minutes`) depends on the `*/5 * * * *` cron interval and forwarder indexing delay (`~0.6–2.6 seconds`).

* **Scoped framework alignment:** The MITRE ATT&CK, D3FEND, NIST, CIS Controls, ISO/IEC 27001, PCI DSS, HIPAA, and SOC 2 mappings in Section 10 reflect only the specific logging, detection, and triage controls validated in this lab.

## Appendix A: Coverage Summary

| Technique | Tested | Detected | Tools | Gap / note |
| :--- | :--- | :--- | :--- | :--- |
| `T1136.001` (*Create Account: Local Account*) | Yes | Yes | Windows Security (`win_logs`), Sysmon, Wazuh HIDS, Splunk | Detected via Event ID `4720`, Sysmon `Event ID 1`, Wazuh custom rule `100200` (`level="8"`), and Splunk scheduled alert; only CLI `net.exe`/`net1.exe` variant tested |

## Appendix B: References

* [**MITRE ATT&CK - T1136.001 (Create Account: Local Account)**](https://attack.mitre.org/techniques/T1136/001/)
* [**Atomic Red Team - T1136.001 Test Definitions**](https://github.com/redcanaryco/atomic-red-team/blob/master/atomics/T1136.001/T1136.001.md)
* [**MITRE D3FEND - Local Account Monitoring (`D3-LAM`)**](https://d3fend.mitre.org/technique/d3f:LocalAccountMonitoring/)
* [**NIST Cybersecurity Framework (CSF) 2.0**](https://www.nist.gov/cyberframework)
* [**NIST SP 800-53 Rev. 5 (Security and Privacy Controls)**](https://csrc.nist.gov/pubs/sp/800/53/r5/upd1/final)
* [**CIS Critical Security Controls v8**](https://www.cisecurity.org/controls/v8)
* [**ISO/IEC 27001:2022 Information Security Management Systems**](https://www.iso.org/standard/27001)
* [**PCI Security Standards Council - Document Library (PCI DSS v4.0.1)**](https://www.pcisecuritystandards.org/document_library/)
* [**HHS.gov - Summary of the HIPAA Security Rule**](https://www.hhs.gov/hipaa/for-professionals/security/laws-regulations/index.html)
* [**AICPA & CIMA - SOC 2 Trust Services Criteria**](https://www.aicpa-cima.com/resources/download/aicpa-exposure-drafts-proposed-2027-soc-2-trust-services-criteria-and-description-criteria)