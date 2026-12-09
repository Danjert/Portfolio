# Control Matrix: SOC Lab

| Field | Value |
| :--- | :--- |
| **Owner** | SOC Manager |
| **Version** | 1.0 |
| **Last reviewed** | 11/29/2026 |

---

## 1. Control Mapping

| ID | Control | NIST CSF 2.0 | NIST SP 800-53 Rev. 5 | CIS Controls v8 | SOC 2 (TSC) | ISO/IEC 27001:2022 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| C-01 | Network segmentation and default-deny firewall rules | PR.IR-01 | SC-7, AC-4 | 12 | CC6.6 | 8.20, 8.22 |
| C-02 | Centralized log collection (forwarders, syslog, file monitors) | PR.PS-04, DE.CM-09 | AU-2, AU-12 | 8.2, 8.9 | CC7.2 | 8.15 |
| C-03 | Advanced audit policy and PowerShell logging | PR.PS-04 | AU-2, AU-12 | 8.2 | CC7.2 | 8.15 |
| C-04 | Endpoint telemetry (Sysmon) | DE.CM-09 | SI-4, AU-12 | 8 | CC7.2 | 8.16 |
| C-05 | Network intrusion detection (Suricata) | DE.CM-01 | SI-4 | 13 | CC7.2 | 8.16 |
| C-06 | Host-based detection (Wazuh) | DE.CM-09, DE.AE-02 | SI-4, SI-7 | 13 | CC7.2 | 8.16 |
| C-07 | Alerting and correlation in the SIEM | DE.AE-02, DE.AE-03 | AU-6, SI-4, IR-5 | 8, 13 | CC7.2, CC7.3 | 8.16 |
| C-08 | Incident response process and runbooks | RS.MA-01 | IR-4, IR-8 | 17 | CC7.4 | 5.24 to 5.28 |
| C-09 | Time synchronization | PR.PS-04 | AU-8 | 8.4 | CC7.2 | 8.17 |
| C-10 | Account management and privileged access | PR.AA-05 | AC-2, AC-6, IA-5 | 5, 6 | CC6.1 | 5.15, 8.2 |
| C-11 | Secure configuration baselines (Sysmon config, hardening, tuning, etc.) | PR.PS-01 | CM-2, CM-6 | 4 | CC7.1 | 8.9 |
| C-12 | Host firewall and management access restriction (UFW) | PR.IR-01 | SC-7 | 4 | CC6.6 | 8.20 |
| C-13 | Encryption in transit | PR.DS-02 | SC-8, SC-13 | 3 | CC6.7 | 8.24 |
| C-14 | Backup and recovery | PR.DS-11 | CP-9, CP-10 | 11 | A1.2, A1.3 | 8.13 |
| C-15 | Vulnerability management | ID.RA-01 | RA-5, SI-2 | 7 | CC7.1 | 8.8 |
| C-16 | Asset inventory | ID.AM-01, ID.AM-02 | CM-8 | 1, 2 | CC6.1 | 5.9 |
| C-17 | Change management for configuration | PR.PS-01 | CM-3 | 4 | CC8.1 | 8.32 |
| C-18 | Risk assessment | ID.RA-05 | RA-3 | n/a | CC3.2 | 6.1.2 |
| C-19 | Log protection and retention | PR.PS-04 | AU-9, AU-11 | 8.3 | CC7.2 | 8.15 |

---

## 2. Control Testing

**Design:** is the control defined and capable of meeting its objective?
**Operating effectiveness:** did it work when tested?
**Results:** Effective, Partially Effective, Not Effective, Not designed or Not tested.

| ID | Type | Design | Operating | Evidence | Linked risks | Notes |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| C-01 | Preventive | Partially Effective | Effective after fix | [Module 1](../Module_1_Firewall_Deployment.md) | R-05, R-14 | Rules work but rely on rule overrides. Hardening is planned. |
| C-02 | Detective | Effective | Effective | [Module 2](../Module_2_Splunk_Deployment.md), [Module 3](../Module_3_WindowsEndpoint_Deployment.md) | R-02, R-04 | Data is indexed and searchable. |
| C-03 | Detective | Partially Effective | Effective after fix | [Module 3](../Module_3_WindowsEndpoint_Deployment.md), [Module 5](../Module_5_Wazuh_HIDS_Deployment.md) | R-01 | Account Management auditing was off, so no 4720 event existed until it was enabled. |
| C-04 | Detective | Effective | Effective | [Module 3](../Module_3_WindowsEndpoint_Deployment.md) | R-09 | Process events seen. Needs noise exclusions by alert tuning. |
| C-05 | Detective | Effective | Effective | [Module 4](../Module_4_IDS_Deployment.md) | R-12 | Streaming-media rule alerted on demand. Traffic between segments is not visible. |
| C-06 | Detective | Effective | Effective after fix | [Module 5](../Module_5_Wazuh_HIDS_Deployment.md) | R-11 | Alerts raised, but built-in rules map the test to other techniques. Custom rule drafted. |
| C-07 | Detective | Effective | Effective | Splunk alerts | R-09, R-11 | Alert for the streaming rule is configured. |
| C-08 | Corrective | Not designed | Not tested | None | R-18 | No plan yet. |
| C-09 | Preventive | Effective | Effective | Common time zone set in all tools | R-10 | Common time zone set. |
| C-10 | Preventive | Partially Effective | Effective | Non-root service account ([Module 2](../Module_2_Splunk_Deployment.md)) | R-13 | Service accounts are least-privilege. Administrative accounts are broad. |
| C-11 | Preventive | Partially Effective | Partially Effective | Sysmon config, agent queries | R-08, R-09, R-15 | Baselines exist. Hardening and tuning is part of the portfolio ongoing process. |
| C-12 | Preventive | Effective | Effective | UFW rules ([Module 2](../Module_2_Splunk_Deployment.md)) | R-05 | Ports restricted by rule. |
| C-13 | Preventive | Not designed | Partially Effective | [Module 2](../Module_2_Splunk_Deployment.md) | R-03, R-07 | TLS not yet enabled for forwarding. |
| C-14 | Corrective | Partially Effective | Partially Effective | Hypervisor snapshots | R-06 | Snapshots were created in the hypervisor after each deployment. |
| C-15 | Detective | Partially Effective | Partially Effective | [Module 5](../Module_5_Wazuh_HIDS_Deployment.md) | R-16 | Wazuh vulnerability detection is running but the assessment and management are part of the portfolio ongoing process (Vulnerable by design). |
| C-16 | Preventive | Effective | Effective after fix | [Network_Map.md](../Network_Map.md) | none | Host names were updated to be consistent across tools. |
| C-17 | Preventive | Partially Effective | Partially Effective | Repository documentation | none | Changes are documented, but there is no formal approval step. |
| C-18 | Detective | Partially Effective | Not tested | [Risk_Register.md](./Risk_Register.md) | all | Register created. Needs review and update cycles. |
| C-19 | Preventive | Not designed | Not tested | None | R-17 | Retention per index is not defined. |

---

## 3. Findings Format

Findings are recorded with these six elements (Condition, Criteria, Cause, Effect, Recommendation and Management response and date), so the reader can easily follow the logic.

| Element | C-03 |
| :--- | :--- |
| **Condition** (what was found) | User Account Management auditing was set to No Auditing. |
| **Criteria** (what should be true) | Account creation and deletion events must be generated. |
| **Cause** | The audit policy had not been configured after installing Windows. |
| **Effect** | The atomic test created an account and no tool could detect it. |
| **Recommendation** | Enable Success and Failure auditing, then review all subcategories. |
| **Management response and date** | Success and Failure auditing was enabled through Account Management. IT Manager. 11/26/2026. |

---

## 4. Coverage Summary

| Result | Design (19 controls) | Operating (19 controls) |
| :--- | :--- | :--- |
| Effective | 8 | 11 |
| Partially Effective | 8 | 5 |
| Not designed | 3 | n/a |
| Not tested | n/a | 3 |
| **Total** | **19** | **19** |