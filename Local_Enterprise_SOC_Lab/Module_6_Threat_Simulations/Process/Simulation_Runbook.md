# Simulation Runbook: Execution, Tiering and Operations

This runbook defines the operational execution layer for Atomic Red Team testing in the lab. While [Atomic_Simulation_Workflow.md](./Atomic_Simulation_Workflow.md) governs the multistage lifecycle, roles and required deliverables, this document specifies how tests are prioritized, scaled across effort tiers, executed with automation and troubleshot.

> Run simulations only in the isolated lab, on systems owned within the lab environment. See the repository's `DISCLAIMER.md`.

---

## 1. Testing Strategy: Depth Over Exhaustiveness

Atomic Red Team contains hundreds of techniques and over a thousand individual tests (`C:\AtomicRedTeam\atomics`). Executing every test is counterproductive for four reasons:

* **Safety.** Destructive tests can wipe or encrypt data, disable endpoint controls, clear event logs (destroying forensic evidence), dump credentials or pull unverified payloads from external sources.
* **Environmental Fit.** Many tests depend on Active Directory domain controllers, enterprise SaaS or cloud tenants outside the lab's scope and telemetry stack.
* **Portfolio Signal.** A few deeply analyzed detections with documented tuning demonstrate stronger analytical depth than hundreds of shallow test logs.
* **Time Efficiency.** Full detection engineering loops require several hours per technique, making indiscriminate testing unsustainable.

Instead, the lab applies **technique-driven, tiered testing**, selecting high-value techniques and executing one to three atomic tests per technique to cover distinct execution variants.

---

## 2. Execution Tiers

| Tier | Objective | Deliverables Produced | Target Effort |
| :--- | :--- | :--- | :--- |
| **A: Deep** | Execute the full 10-stage detection engineering and GRC loop | Full simulation folder (`00_Test_Plan.md` through `07_Incident_Summary.md`), custom rules and GRC updates | 2 to 4 hours |
| **B: Standard** | Expand detection coverage with verified telemetry | One-page `Result_Card.md`, raw evidence package and detection rule if a gap is found | About 45 minutes |
| **C: Batch** | Baseline telemetry across low-risk discovery and enumeration tests | Coverage Tracker rows and a consolidated batch evidence note | About 10 minutes per test |

Tier A establishes deep detection coverage on priority techniques first; Tiers B and C then widen the coverage map, with any notable Tier B/C gaps promoted to Tier A.

---

## 3. Candidate Selection and Safety Guardrails

### Prioritization Rubric
Techniques are scored from 1 to 3 across four criteria. Techniques scoring **10 or higher** are prioritized first.

| Criteria | Score 1 | Score 2 | Score 3 |
| :--- | :--- | :--- | :--- |
| **Threat Relevance** | Rare or legacy tradecraft | Observed occasionally | Frequently observed in real intrusions |
| **Lab Visibility** | No matching telemetry collected | Partial telemetry | Expected across Sysmon, Security, Wazuh or Suricata |
| **Operational Safety** | Destructive or difficult to revert | Reversible with manual cleanup | Low risk with automated cleanup |
| **Engineering Value** | Duplicates existing rule logic | Introduces minor rule refinement | Exercises a new log source, rule type or blind spot |

### Tests to Avoid (Unless Isolated and Explicitly Approved)
* Tests that wipe disks, encrypt files or alter boot configurations.
* Tests that clear Windows event logs or stop logging services.
* Tests that disable Microsoft Defender or tamper with security agents.
* Credential access tests (such as LSASS memory dumping), unless run last under a dedicated snapshot and isolation plan.
* Tests that scan or transmit traffic outside the isolated lab network.
* Tests that download and execute external binaries without prior source review.
* Bulk execution flags (`Invoke-AtomicTest All`) in any form.

---

## 4. Environment Setup and Saved Splunk Search

### Tooling Prerequisites
1. **Automation Scripts:** Store `New-Simulation.sh` in the repository to scaffold simulation directories and `Invoke-Simulation.ps1` on the Windows endpoint (`C:\SimTools\`) to wrap execution, transcript capture and UTC timestamping.
2. **Tracking, Lookup and Templates:** Maintain `Coverage_Tracker.md` in `Simulations/`, keep base templates in `Templates/` and prepare the `sim_windows.csv` lookup (`technique,test,start_epoch,end_epoch,start_utc,end_utc,host`) for batch runs.

### Saved Health Query
* **Pipeline Health Check** (verifies active ingestion across all lab indexes):
  ```spl
  | tstats latest(_time) as last_event where (index=sysmon OR index=win_logs OR index=wazuh OR index=opnsense) by index
  | eval minutes_ago=round((now()-last_event)/60,1)
  ```

---

## 5. Execution Commands by Tier

### Tier A: Full Detection Engineering Run
1. **Scaffold Directory:**
   ```bash
   ./New-Simulation.sh T1136.001 Create_Local_Account A
   ```
2. **Inspect Atomic Test:**
   ```powershell
   Import-Module "C:\AtomicRedTeam\invoke-atomicredteam\Invoke-AtomicRedTeam.psd1"
   Invoke-AtomicTest T1136.001 -TestNumbers 4 -ShowDetails
   ```
3. **Verify Endpoint Services and Audit Policy:**
   ```powershell
   Get-Service SplunkForwarder, WazuhSvc, Sysmon64 | Format-Table Name, Status
   auditpol /get /category:*
   ```
4. **Capture Baseline Snapshot:**
   ```powershell
   VBoxManage snapshot "<vm-name>" take "pre_T1136.001_4_<date>"
   ```
   *(Can also be taken through the VirtualBox GUI.)*
5. **Execute Simulation Wrapper:**
   ```powershell
   .\Invoke-Simulation.ps1 -Technique T1136.001 -TestNumber 4
   ```
   The wrapper records test metadata, starts a PowerShell transcript, verifies prerequisites, logs UTC start and end timestamps, executes the test and cleanup and appends the run window to `sim_windows.csv`.
6. **Collect Evidence Queries** (fill the fields with the data from `summary.json`):
   * **Local Windows Event Verification:**
     ```powershell
     Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4720} -MaxEvents 5 | Format-List TimeCreated, Message
     ```
   * **Sysmon Telemetry (Splunk):**
     ```spl
     index=sysmon host=Win11-Endpoint earliest=<start_epoch> latest=<end_epoch>
     | table _time EventCode Image CommandLine ParentImage User
     ```
   * **Windows Security Telemetry (Splunk):**
     ```spl
     index=win_logs host=Win11-Endpoint earliest=<start_epoch> latest=<end_epoch>
     | table _time EventCode SubjectUserName TargetUserName
     ```
   * **Wazuh Alerts (Splunk):**
     ```spl
     index=wazuh agent.name=Win11Endpoint earliest=<start_epoch> latest=<end_epoch>
     | table _time rule.id rule.level rule.description
     ```
   * **OPNsense and Suricata Network Telemetry (Splunk):**
     ```spl
     index=opnsense src_ip=10.0.50.100 earliest=<start_epoch> latest=<end_epoch>
     ```

### Tier B: Standard Coverage Run
1. Scaffold with tier `B` (`./New-Simulation.sh <TID> <Name> B`) to generate a single-page `Result_Card.md`.
2. Record a three-line expectation (expected events, rules and alert), verify pipeline health, snapshot the VM and execute `Invoke-Simulation.ps1`.
3. Query Sysmon, Security and Wazuh in Splunk, classify the outcome and engineer a detection rule only if the result is **Telemetry only**, **Partial** or **Missed**.

### Tier C: Batch Telemetry Sweep
1. Compile a list of low-risk discovery tests and verify safety via `-ShowDetails`.
2. Take a single pre-batch VM snapshot, then run each test sequentially via `Invoke-Simulation.ps1` with a 2-to-3-minute buffer between runs so time windows do not overlap.
3. Upload `sim_windows.csv` to Splunk and evaluate all runs in one correlation search:
   ```spl
   | inputlookup sim_windows.csv
   | map maxsearches=100 search="search index=wazuh agent.name=Win11Endpoint earliest=$start_epoch$ latest=$end_epoch$ | stats count as wazuh_alerts values(rule.id) as wazuh_rules | eval technique=\"$technique$\", test=\"$test$\""
   ```
4. Log each outcome in `Coverage_Tracker.md`, save a consolidated batch evidence note and revert the VM snapshot.

---

## 6. Troubleshooting Guide

| Symptom | Root Cause | Resolution |
| :--- | :--- | :--- |
| **No telemetry in any tool** | Windows audit subcategory disabled, Sysmon config gap or stopped collection services | Inspect `auditpol /get /category:*`, verify Sysmon configuration and check service status |
| **Events appear locally but not in Splunk** | Universal Forwarder stopped, incorrect `inputs.conf` stanza or wrong target index | Run the Pipeline Health Check search and inspect `inputs.conf` on the endpoint |
| **Events indexed in Splunk but no Wazuh alert** | Missing decoder/rule match or Windows event channel filtered in `ossec.conf` | Check agent `<localfile>` queries and validate sample logs with `wazuh-logtest` |
| **Test blocked by Microsoft Defender** | Real-time protection intercepted the payload or command | Document the native prevention control as a valid result, or apply a temporary, logged exclusion |
| **Inaccurate event counts across batch runs** | Overlapping execution windows in `sim_windows.csv` | Enforce a multi-minute cooldown between runs and filter by exact UTC epoch bounds |