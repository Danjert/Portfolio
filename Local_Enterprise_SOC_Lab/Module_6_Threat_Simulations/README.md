# Module 6: Threat Simulations

Index of all simulations. Each technique has its own folder with the plan, evidence, rules and report. Process documents are in the [Process](./Process/) folder.

> Performed only in the isolated lab. See the repository [DISCLAIMER](../../DISCLAIMER.md).

## Summary

| Measure | Count |
| :--- | :--- |
| Techniques tested | 1 |
| Detected | 0 |
| Missed | 1 |
| Rules created | 1 |
| Skipped | 0 |

## Simulations

| Technique | Tier | Date | Result | Folder |
| :--- | :--- | :--- | :--- | :--- |
| T1136.001 | A | 12/7/2026 | Missed (Account Auditing wasn't Active) | [T1136.001_T4_Create_Local_Account](./T1136.001_T4_Create_Local_Account/) |

## Coverage
See [Coverage_Tracker.md](./Coverage_Tracker.md) for more details about the tests.

## Key Findings
1. On December 10, 2026 the test associated with the 1136.001 MITRE ATT&CK technique (Create Account: Local Account on windows) was run on the Windows 11 endpoint, the results showed a gap in the system where some events such as account creation where not being logged, this gap will be described and assessed on this simulation's folder.

## Process
* [Workflow](./Process/Atomic_Simulation_Workflow.md)
* [Runbook](./Process/Simulation_Runbook.md)
