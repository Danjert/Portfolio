# Test Plan: T1136.001 - Create Local Account

| Field | Entry |
| :--- | :--- |
| Technique | T1136.001 Create Local Account |
| Atomic test | Test #4 |
| Tier | A |
| Date planned | 2026-12-10 |
| Hat worn for this stage | Operator |

## 1. Objective and Hypothesis

* **Objective:** Observe how local account creation (`T1136.001`, Atomic Test #4) behaves across native Windows Security auditing, Sysmon telemetry and Wazuh HIDS monitoring, compare how each tool surfaces the underlying raw events, examine how raw event analysis guides SOC engineers and managers in designing high-signal alerts, and build repeatable Splunk and Wazuh alerts so future executions of this technique generate reliable detections.
* **Hypothesis:** Executing Atomic Test #4 for `T1136.001` on `WIN11ENDPOINT` will generate local account creation events in Windows Security logs and process creation events in Sysmon, which will be forwarded to Splunk and Wazuh to support rule design and alert verification.

## 2. Priority Score

| Criterion | Score (1 to 3) | Reason |
| :--- | :--- | :--- |
| Relevance (how common in real intrusions) | 3 | Local account creation is a common persistence technique used after initial compromise. |
| Visibility (does the lab collect matching data) | 3 | `WIN11ENDPOINT` is configured with Advanced Audit Policies, Sysmon and Wazuh, which should generate reliable telemetry to identify these processes. |
| Safety (reversible, simple cleanup) | 3 | Test creates a temporary local account via `net user /add` and provides a `net user /del` cleanup command. |
| Learning value (new data source, rule or gap) | 3 | Helps validate log collection, understand raw event structure and support the design of Splunk and Wazuh detection rules. |
| **Total** | 12 / 12 | Run first if 10 or more |

## 3. Test Details

**Technique:** 
Create Account: Local Account T1136.001

**Atomic Test Name:** 
Create a new user in a command prompt

**Atomic Test Number:**
4

**Atomic Test GUID:** 
6657864e-0323-4206-9344-ac9cd7265a4f

**Description:** 
Creates a new user in a command prompt. Upon execution, "The command completed successfully." will be displayed. To verify the new account, run `net user` in PowerShell or CMD and observe that there is a new user named `"T1136.001_CMD"`.

| Field | Entry |
| :--- | :--- |
| Executor | Command_prompt |
| Elevation required | Yes |
| Prerequisites | Prerequisites check met |
| Needs internet access | No |

```powershell
Invoke-AtomicTest T1136.001 -TestNumbers 4 -PathToAtomicsFolder "C:\AtomicRedTeam\atomics" -CheckPrereqs #Check Prerequisites
net user /add "T1136.001_CMD" "T1136.001_CMD!" #Create User
net user /del "T1136.001_CMD" >nul 2>&1 #Remove user
```

## 4. Scope and Rules of Engagement

| Field | Entry |
| :--- | :--- |
| Technique and test | T1136.001 Create Local Account, Test #4 |
| Objective | Observe how the creation of a new user is captured by the different tools deployed in the lab |
| Target | WIN11ENDPOINT / 10.0.50.100 |
| Allowed actions | Atomic test only |
| Out of bounds | Other hosts, destructive actions, data deletion |
| Expected system changes | New user |
| Cleanup | `net user /del` |
| Abort criteria | Prerequisites not met |
| Rollback | `pre_T1136.001_T4_2026-12-10` |

## 5. Expected System Changes (Artifacts)
* New user. Run `net user` in PowerShell or CMD and observe that there is a new user named `"T1136.001_CMD"`.

## 6. Cleanup and Verification

```powershell
Invoke-AtomicTest T1136.001 -TestNumbers 4 -PathToAtomicsFolder "C:\AtomicRedTeam\atomics" -Cleanup
```
* Run `net user` in PowerShell or CMD and observe that the new user named `"T1136.001_CMD"` was removed.

## 7. Safety
* **Snapshot name:** `pre_T1136.001_T4_2026-12-10`
* **Exclusions needed:** None
* **Tool or log changes the test makes:** None

## 8. Abort Criteria
* Prerequisites not met

## 9. Links

* **Linked risks:** R-01, R-09, R-11, R-15
* **Linked controls:** C-03, C-06, C-07, C-11
* **Related coverage tracker row:** T1136.001

## 10. Approval
Plan reviewed on 2026-12-10. Notes: Test was reviewed and is ready to be executed.