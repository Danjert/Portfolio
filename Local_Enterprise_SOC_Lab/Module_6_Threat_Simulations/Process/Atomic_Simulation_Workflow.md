# Atomic Red Team Simulation Workflow

This workflow covers one simulation from technique selection to published report. It shows the stages, the documents produced at each stage, who does what and a checklist to review for every technique. It reuses the lab's existing templates, the GRC files and the operational guidance in [Simulation_Runbook.md](./Simulation_Runbook.md).

> Run simulations only in the isolated lab, on systems owned within the lab environment. See [DISCLAIMER.md](../DISCLAIMER.md).

---

## 1. End-to-End Process

```mermaid
flowchart TD
  A["1. Select Technique:<br/>Coverage Tracker, Risk Register"] --> B["2. Plan and Approve:<br/>Test Plan"]
  B --> C["3. Pre-Flight Checks:<br/>Snapshot, Time Sync, Pipeline Health, Preflight Checklist"]
  C --> D{"Pre-Flight Passed?"}
  D -- No --> C2["Assess the Conditions and Log It"] --> C
  D -- Yes --> E["4. Define Expected Telemetry:<br/>Detection Report Section 4"]
  E --> F["5. Execute the Atomic Test:<br/>Execution Log"]
  F --> G["6. Collect Evidence:<br/>Endpoint, Wazuh, Suricata, Splunk"]
  G --> H["7. Analyze Results:<br/>Expected vs. Observed"]
  H --> I{"Detected as Intended?"}
  I -- "Missed" --> K["8. Engineer and Tune:<br/>Telemetry, Rules, Noise"]
  K -- "Re-Test" --> F
  I -- Yes --> J["9. Document:<br/>Detection Report, Coverage, Risk, Controls"]
  J --> L["10. Close Out:<br/>Cleanup, Revert Snapshot, Publish"]
```

## 2. What Happens During One Test Run

```mermaid
sequenceDiagram
  participant Op as Operator
  participant EP as Windows endpoint
  participant WZ as Wazuh
  participant SPL as Splunk
  participant FW as OPNsense and Suricata
  Op->>EP: Run atomic test (record start time)
  EP->>EP: Sysmon and Security events written
  EP->>SPL: Forwarder sends events (TCP 9997)
  EP->>WZ: Agent sends events (TCP 1514)
  WZ->>SPL: alerts.json is read by Splunk
  EP->>FW: Network activity, if any
  FW->>SPL: Syslog (UDP 5140)
  SPL->>Op: Search result or alert
  Op->>EP: Run cleanup (record end time)
```

## 3. Documents Across the Workflow

```mermaid
flowchart LR
  CT["Coverage Tracker"] --> TP["Test Plan"]
  RR["Risk Register"] --> TP
  TP --> PF["Pre-Flight Checklist"]
  PF --> EL["Execution Log"]
  EL --> EV["Evidence Package"]
  EV --> DR["Detection Report"]
  DET["Detection Rule Files"] --> DR
  CR["Change Record"] --> DR
  DR --> CT
  DR --> RR
  DR --> CM["Control Matrix and Audit Workpaper"]
  DR --> LL["Lessons Learned"]
```

---

## 4. Stage Details

| # | Stage | Goal | Inputs | Main activities | Documents produced | Exit criteria |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | Select Technique | Choose a technique to address a gap in the lab | Coverage Tracker, Risk Register | Pick by data sources available, risk level and value to the portfolio | Updated **Coverage Tracker** | Technique and atomic test ID chosen |
| 2 | Plan and Approve | State what will be done and what is out of bounds | Atomic Test Details | Read the test (`-ShowDetails`), note commands, prerequisites, artifacts and cleanup. Write scope and abort criteria | **Test Plan** | Plan reviewed, risks noted |
| 3 | Pre-flight | Make sure the lab can produce and keep evidence | Network Map, Module Configs | Snapshot VM, check time sync, agents, forwarders, audit policy, Sysmon, disk and baseline noise | **Updated Pre-Flight Checklist** | All checks pass, or issues fixed and logged |
| 4 | Expected Telemetry | Write predictions before the test | Atomic test, ATT&CK data sources | List events, fields, rules and alerts expected in each tool | Expected Telemetry Table (**Detection Report, Section 4**) | Predictions saved before execution |
| 5 | Execute | Run the test and record it accurately | Test Plan | Record start time (UTC), run test, capture console output, run cleanup and record end time | **Execution Log** | Test ran, cleanup done, times recorded |
| 6 | Collect Evidence | Capture what each tool saw | Execution Log, Tool Consoles | Search endpoint logs, Wazuh, Suricata and Splunk. Screenshot and export raw events | **Evidence Package** (screenshots, raw events, queries) | Evidence for every expected source (or a recorded miss) |
| 7 | Analyze | Compare expected vs observed | Expected Telemetry Table, Evidence Package | Classify the result, identify false positives and gaps | Results Tables (**Detection Report, Sections 5 and 7**) | Result classified, gaps listed |
| 8 | Engineer and Tune | Close the gaps | Gap list | Fix telemetry (audit policy, agent config), write or change rules and tune noise at the source | **Detection Rule Files**, **Change Record** | Change made and recorded, ready to re-test |
| 9 | Document | Turn the work into deliverables | All evidence | Complete the Detection Report, update the Coverage Tracker, Risk Register, Control Matrix and an Incident Summary | **Detection Report**, updated **Coverage Tracker**, **Risk Register**, **Control Matrix** | Report reviewed against the checklist |
| 10 | Close out | Leave the lab clean and publish safely | Detection Report, Repository | Revert snapshot, remove exclusions, sanitize, commit and write Lessons Learned | **Lessons Learned**, published **Simulation Folder** | Lab restored, related assets sanitized |

## 5. Result Classification

| Result | Meaning | Next action |
| :--- | :--- | :--- |
| **Detected** | Expected telemetry and alerts appeared within the target time | Document |
| **Detected, noisy** | Alerts fired but with many false positives | Tune at the source, re-test and record before and after |
| **Telemetry only** | Raw events exist, but no alert | Write or fix a detection rule, re-test |
| **Partial** | Some tools saw it, others did not | Fix the missing source (agent, forwarder, audit policy), re-test |
| **Missed** | No usable telemetry | Fix the log source first, then re-test. Document |

## 6. Roles

| Role | Responsibility | Stages |
| :--- | :--- | :--- |
| **Penetration Tester (red)** | Selects and runs the test safely | 1, 2, 5, 10 |
| **SOC Analyst (blue)** | Monitors, collects evidence and classifies results | 3, 6, 7 |
| **Detection Engineer** | Writes expectations, rules and tuning | 4, 8 |
| **GRC Analyst** | Updates risk register and controls, writes the report | 9, 10 |

Each stage records the role performed.

---

## 7. Folder Structure for Each Simulation

```text
Simulations/
├── Coverage_Tracker.md
└── Technique Folder (e.g. T1136.001_Create_Local_Account)/
    ├── 00_Test_Plan.md
    ├── 01_Preflight_Checklist.md
    ├── 02_Execution_Log.md
    ├── evidence/
    │   ├── screenshots/
    │   ├── raw_events/
    │   └── queries.md
    ├── detections/
    │   ├── sigma.yml
    │   ├── splunk.spl
    │   ├── wazuh_rule.xml
    │   └── suricata.rules
    ├── 03_Detection_Report.md
    ├── 04_Change_Record.md
    ├── 05_Lessons_Learned.md
    ├── 06_Control_Test_Workpaper.md
    └── 07_Incident_Summary.md
```

## 8. Document Catalog

| ID | Document | Purpose | Created at stage |
| :--- | :--- | :--- | :--- |
| D-01 | Rules of engagement (Test Plan section 4) | Scope, allowed actions, abort criteria | 2 |
| D-02 | Test Plan | Technique, atomic test, commands, expected impact and cleanup | 2 |
| D-03 | Pre-flight Checklist | Proof the lab is ready | 3 |
| D-04 | Expected Telemetry (Detection Report Section 4) | Predictions written before the run | 4 |
| D-05 | Execution log | Exact commands and UTC times | 5 |
| D-06 | Evidence package (Evidence Folder) | Screenshots, raw events, queries | 6 |
| D-07 | Detection report | Results, logic, tuning, metrics and mappings | 9 |
| D-08 | Detection rule files (Detections Folder) | Sigma, SPL, Wazuh and Suricata versions of the rule | 8 |
| D-09 | Change record | What was changed in the lab or rules, and why | 8 |
| D-10 | Coverage tracker update | Which techniques are tested, detected or missed | 1, 9 |
| D-11 | Risk register update | New or re-scored risks | 9 |
| D-12 | Control matrix update | Test of operating effectiveness for the linked controls | 9 |
| D-13 | Incident summary | The simulation written as an incident | 9 |
| D-14 | Lessons learned | What to change in the lab and in the process | 10 |

---

## 9. Checklist (Copy for Each Simulation)

Technique: [Txxxx.xxx name] | Atomic test: [ID] | Date: [DATE] | Folder: [path]

### Stage 1: Select technique
- [ ] Technique chosen from the coverage tracker or risk register, with a reason
- [ ] Required data sources exist in the lab (Sysmon, Security, Wazuh, Suricata)
- [ ] Risk level of the test judged (low, medium, high) and accepted
- [ ] Coverage tracker updated

### Stage 2: Plan and approve
- [ ] Test read in full with `Invoke-AtomicTest <ID> -TestNumbers <N> -ShowDetails`
- [ ] Prerequisites checked with `-CheckPrereqs`
- [ ] Artifacts, expected system changes and cleanup commands noted
- [ ] No test that disables security tools, clears logs or dumps credentials, unless this is a planned, isolated exercise
- [ ] Rules of engagement and abort criteria written (D-01, D-02)
- [ ] Internet access needed by the test identified and allowed or blocked on purpose

### Stage 3: Pre-flight
- [ ] VM snapshot taken and named `pre_<technique>_<date>`
- [ ] Time zone and clocks consistent across endpoint, Splunk, Wazuh and OPNsense
- [ ] Splunk forwarder running and `index=sysmon` and `index=win_logs` receiving events in the last 5 minutes
- [ ] Wazuh agent shows Active, and `index=wazuh` receives alerts
- [ ] OPNsense syslog and Suricata events reaching `index=opnsense`
- [ ] Audit policy checked with `auditpol /get /category:*` for the relevant subcategories
- [ ] Sysmon running with the intended configuration
- [ ] Disk space and ingestion volume healthy on the Splunk server
- [ ] Defender or other exclusions needed for the test are recorded, with a plan to remove them
- [ ] Baseline noise noted for the last 15 minutes (counts per tool)
- [ ] Pre-flight checklist reviewed and updated (D-03)

### Stage 4: Expected telemetry
- [ ] Expected events, fields, rules and alerts listed per tool, **before** running
- [ ] Searches prepared (SPL, Wazuh queries) so they can be run immediately

### Stage 5: Execute
- [ ] Start time recorded in UTC (and local time)
- [ ] Test run from an elevated session on the lab endpoint only
- [ ] Console output copied into the execution log
- [ ] Any unexpected behavior written down (errors, Defender blocks, hangs)
- [ ] Cleanup run (`-Cleanup`) and end time recorded
- [ ] Abort criteria not triggered (otherwise revert the snapshot)

### Stage 6: Collect evidence
- [ ] Endpoint events checked locally (`Get-WinEvent`)
- [ ] Splunk searches run for Security, Sysmon and Wazuh data
- [ ] Wazuh dashboard checked for alerts and rule IDs
- [ ] Suricata and firewall events checked if network activity occurred
- [ ] Screenshots captured with timestamps visible
- [ ] Raw events exported and saved in `evidence/raw_events/`
- [ ] Queries saved in `evidence/queries.md`
- [ ] Missing expected events recorded as misses

### Stage 7: Analyze
- [ ] Observed vs expected compared, and result classified (section 5)
- [ ] False positives and unrelated events identified
- [ ] Root cause of each gap written down
- [ ] Linked risks and controls identified

### Stage 8: Engineer and tune
- [ ] Telemetry gaps fixed
- [ ] Rules written or updated in Sigma, SPL, Wazuh and Suricata as applicable, with MITRE tags
- [ ] Exclusions made at the source, with the risks of each exclusion recorded
- [ ] Change recorded (D-09) with date, reason and rollback
- [ ] Re-test run with the same steps, and results compared
- [ ] Before and after metrics saved

### Stage 9: Document
- [ ] Detection report completed (D-07)
- [ ] Framework mappings filled with rationale, and IDs checked against source documents
- [ ] Rule files saved in `detections/`
- [ ] Coverage tracker updated
- [ ] Risk register updated
- [ ] Control matrix updated with test results and evidence links
- [ ] Incident summary written
- [ ] Report reviewed against the evidence checklist

### Stage 10: Close out
- [ ] Atomic cleanup confirmed
- [ ] Snapshot reverted, or the system verified clean
- [ ] Exclusions removed and Tamper Protection re-enabled
- [ ] Temporary rules turned off
- [ ] Screenshots and files sanitized (credentials, tokens, personal data, flags)
- [ ] Links and image paths tested
- [ ] Folder committed with a clear description
- [ ] Lessons learned written (D-14)

---

## 10. Metrics to Capture Every Time

| Metric | How to get it |
| :--- | :--- |
| Alerts per run | Count of alerts for the test window |
| False positives | Alerts in the window not caused by the test |
| Tool coverage | Which tools (Sysmon, Security, Wazuh, Suricata) saw it |
| Noise before and after tuning | Event counts for the same period |

---

## 11. Technique Backlog

These are the planned techniques to be simulated in the lab, starting with low-risk techniques and increasing difficulty.

| Order | Technique | Tactic | Risk | Main data sources |
| :--- | :--- | :--- | :--- | :--- |
| 1 | T1136.001 Create Local Account | Persistence | Low | Endpoint authentication and process telemetry |
| 2 | T1082 System Information Discovery | Discovery | Low | Endpoint process and command telemetry |
| 3 | T1087.001 Local Account Discovery | Discovery | Low | Endpoint process and account telemetry |
| 4 | T1053.005 Scheduled Task | Persistence, Execution | Low to medium | Task scheduling and process telemetry |
| 5 | T1059.001 PowerShell | Execution | Medium | Script execution and process telemetry |
| 6 | T1547.001 Registry Run Keys / Startup Folder | Persistence | Medium | Registry and startup telemetry |
| 7 | T1543.003 Windows Service | Persistence | Medium | Service creation and security telemetry |
| 8 | T1105 Ingress Tool Transfer | Command and Control | Medium | Network traffic and endpoint telemetry |
| 9 | T1070.001 Clear Windows Event Logs | Defense Evasion | High | Log integrity and security telemetry (run last, isolated) |
| 10 | T1562.001 Disable or Modify Tools | Defense Evasion | High | Security control and service telemetry (run last, isolated) |
| 11 | T1003.001 LSASS Memory | Credential Access | High | Process access and memory telemetry (run last, isolated) |

## 12. Common Mistakes to Avoid
* Writing expected results after seeing the output.
* Running a test without a snapshot or a cleanup step.
* Fixing a rule without recording the change, so the report cannot explain the improvement.
* Ignoring a missed detection instead of recording it as a gap.
* Leaving exclusions or temporary logging in place after the test.
* Publishing screenshots with flags, credentials or personal data.