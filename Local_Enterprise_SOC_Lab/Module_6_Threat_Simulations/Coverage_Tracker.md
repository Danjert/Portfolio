# Coverage Tracker

This tracker records planned, executed and skipped Atomic Red Team simulations in the SOC lab. It tracks detection outcomes, telemetry sources, rules triggered, coverage gaps and simulation folder paths alongside summary counts and skipped test reasons.

**Result:** Planned, Detected, Missed, Skipped.
**Tiers:** A (deep), B (standard), C (batch).

| Technique | Atomic test | Tier | Date | Result | Tools that saw it | Rule(s) | Gap / note | Folder |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| T1136.001 Create Local Account | 4 | A | 12/10/2026 | Missed | Windows Security, Wazuh | Wazuh 100200  | Audit policy gap fixed, Sysmon config rule block fixed | [T1136.001_T4_Create_Local_Account](./T1136.001_T4_Create_Local_Account/) |
| T1053.005 Scheduled Task | [n] | [A/B/C] | [DATE] | Planned | | | Check Other Object Access Events audit subcategory for 4698 | `T1053.005_Scheduled_Task/` |
| T1059.001 PowerShell | [n] | [A/B/C] | [DATE] | Planned | | | Expected: Sysmon process creation, PowerShell 4104, Wazuh | `T1059.001_PowerShell/` |
| T1547.001 Registry Run Keys | [n] | [A/B/C] | [DATE] | Planned | | | Compares Sysmon registry events and Wazuh registry alerts; addresses R-09 noise | `T1547.001_Registry_Run_Keys/` |
| T1543.003 Windows Service | [n] | [A/B/C] | [DATE] | Planned | | | Expected: System 7045, Security 4697, Sysmon process creation | `T1543.003_Windows_Service/` |
| T1105 Ingress Tool Transfer | [n] | [A/B/C] | [DATE] | Planned | | | First network and host correlation with Kali HTTP server on allowed DMZ ports | `T1105_Ingress_Tool_Transfer/` |

## Summary

| Measure | Count |
| :--- | :--- |
| Planned | 5 |
| Tested | 1 |
| Detected | 0 |
| Missed | 1 |
| Skipped | 0 |

## Skipped Tests

| Technique | Test | Reason |
| :--- | :--- | :--- |
| * | * | * |
