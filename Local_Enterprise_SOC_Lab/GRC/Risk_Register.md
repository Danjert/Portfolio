# Risk Register: SOC Lab

| Field | Value |
| :--- | :--- |
| **Owner** | SOC Manager |
| **Version** | 1.0.1 |
| **Last reviewed** | 12/10/2026 |
| **Next review** | 03/29/2027 |
| **Scope** | [README.md](./README.md) |

---

## 1. Scoring Method

**Likelihood** (within 12 months): 1 Rare, 2 Unlikely, 3 Possible, 4 Likely, 5 Almost certain.

**Impact** (on detection capability, log integrity and confidentiality of security data): 1 Negligible, 2 Minor, 3 Moderate, 4 Major, 5 Severe.

**Score** = Likelihood x Impact (1 to 25).

| Score | Rating |
| :--- | :--- |
| 1 to 4 | Low |
| 5 to 9 | Medium |
| 10 to 16 | High |
| 17 to 25 | Critical |

**Inherent** risk is scored with no controls.
**Residual** risk is scored after the controls are implemented.
**Treatment options:** Mitigate, Accept, Transfer, Avoid.

## 2. Summary

| Rating | Inherent | Residual |
| :--- | :--- | :--- |
| Critical | 0 | 0 |
| High | 12 | 3 |
| Medium | 8 | 16 |
| Low | 0 | 1 |

---

## 3. Risk Register

| ID | Risk statement | Inherent (L x I) | Residual (L x I) | Treatment | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| R-01 | If Windows audit policy gaps exist, then attacker activity (for example account creation) generates no events and goes undetected, because audit subcategories are not reviewed, creating blindspots. | 4x4 = **16 High** | 2x3 = **6 Medium** | Mitigate | Closed |
| R-02 | If firewall and IDS logs travel over UDP syslog, then events can be lost or spoofed under load, because UDP has no delivery guarantee or integrity. | 3x3 = **9 Medium** | 3x3 = **9 Medium** | Accept | Open |
| R-03 | If forwarder and syslog traffic is unencrypted, then log data can be read or altered in transit, because TLS is not enabled. | 3x4 = **12 High** | 2x4 = **8 Medium** | Mitigate | Open |
| R-04 | If Splunk and the Wazuh stack share one VM, then resource exhaustion or failure stops both detection layers, because there is no redundancy. | 4x3 = **12 High** | 3x3 = **9 Medium** | Accept (lab), monitor | Accepted |
| R-05 | If DMZ firewall rules rely on rule overrides and broad web passes, then the DMZ may reach the Management segment, because the block rule is not first match and the web rules match any destination. | 3x4 = **12 High** | 1x4 = **4 Low** | Mitigate | Accepted |
| R-06 | If SIEM data and configuration are not backed up, then a disk failure or error destroys evidence and detection content, because no backup or restore process exists. | 3x4 = **12 High** | 2x3 = **6 Medium** | Mitigate | Accepted |
| R-07 | If Splunk Web is reachable over HTTP, then administrator credentials can be intercepted, because TLS is not enabled on the web interface. | 3x4 = **12 High** | 2x4 = **8 Medium** | Mitigate | Accepted |
| R-08 | If an unvetted community app runs in the SIEM, then it could contain flaws or write data unexpectedly, because it is not an official product (Splunk Addons). | 2x4 = **8 Medium** | 2x3 = **6 Medium** | Accept with conditions | Accepted |
| R-09 | If noisy sources dominate the data (Splunk's own processes, registry integrity alerts) or Sysmon exclusions are misconfigured, then real detections are missed or suppressed, because analysts cannot separate signal from noise and filters can block critical events. | 4x3 = **12 High** | 3x3 = **9 Medium** | Mitigate | In progress |
| R-10 | If system clocks differ across tools, then events cannot be correlated and evidence timelines are unreliable, because time sync is not standardized. | 3x3 = **9 Medium** | 2x3 = **6 Medium** | Mitigate | Accepted |
| R-11 | If detection coverage is limited to a few tested techniques, then other attacker behavior is missed, because built-in rules aren't enough to safeguard the environment. | 4x4 = **16 High** | 3x3 = **9 Medium** | Mitigate | In progress |
| R-12 | If attacker traffic stays within the DMZ segment, then Suricata does not see it, because that traffic does not cross the firewall. | 3x3 = **9 Medium** | 2x3 = **6 Medium** | Accept, rely on host telemetry | Accepted |
| R-13 | If privileged accounts are shared or weakly protected, then an attacker or error could alter logs and rules, because there is no MFA and administration uses a few broad accounts. | 3x5 = **15 High** | 2x5 = **10 High** | Mitigate | Open |
| R-14 | If the intentionally vulnerable host is compromised, then it can be used to pivot, because it sits in the DMZ. | 3x4 = **12 High** | 2x3 = **6 Medium** | Accept (by design) | Accepted |
| R-15 | If security tools are weakened for testing (for example antivirus exclusions), then the endpoint stays exposed after the test, because exclusions are not removed. | 3x3 = **9 Medium** | 2x3 = **6 Medium** | Mitigate | Open |
| R-16 | If systems are not scanned or patched on a schedule, then known vulnerabilities remain exploitable, because there is no vulnerability management process. | 4x4 = **16 High** | 4x4 = **16 High** | Accept (by design) | Open |
| R-17 | If log retention and storage are not defined, then disks fill and ingestion stops, or evidence is deleted early, because no retention policy exists. | 3x3 = **9 Medium** | 2x3 = **6 Medium** | Mitigate | Open |
| R-18 | If there is no documented incident response process, then response is slow and inconsistent, because roles, runbooks and escalation are undefined. | 4x3 = **12 High** | 4x3 = **12 High** | Mitigate | Open |
| R-19 | If Sysmon configuration rules are misplaced or driver event queues saturate under load (Event ID 255), then critical telemetry (such as ProcessCreate Event ID 1) is dropped or suppressed during endpoint activity, because filter rule ordering and buffer limits are not validated after changes. | 3x4 = **12 High** | 2x3 = **6 Medium** | Mitigate | Closed |
| R-20 | If SIEM or HIDS alert throttling is too aggressive or narrowly keyed (such as a 10-minute throttle per `host, target_user` on `EventCode=4720`), then subsequent or rapid repeat local account creation events on the same host/user are suppressed, because alerts are deduplicated during the suppression window. | 3x3 = **9 Medium** | 2x3 = **6 Medium** | Mitigate | Closed |

## 4. Treatment Plans

| ID | Planned action | Linked controls | Owner | Planned Date | Evidence / KRI | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| R-01 | Enable Account Management auditing, review the full policy with `auditpol /get /category:*` and enable needed subcategories; validate account creation telemetry via Atomic Red Team T1136.001 | C-03 | IT Manager | 11/26/2026 | [Module 3](../Module_3_WindowsEndpoint_Deployment.md) Section 3.1, [T1136.001 Simulation](../Module_6_Threat_Simulations/) | done |
| R-02 | Move syslog to TCP (or a syslog collector) for firewall and IDS logs, or document acceptance | C-02 | SOC Manager | 12/15/2026 | Configuration files, connection test | planned |
| R-03 | Enable TLS between forwarders and Splunk, and for syslog where supported | C-13 | SOC Manager | 12/15/2026 | Configuration files, connection test | planned |
| R-04 | Document sizing and monitor CPU, memory and disk. Separate the VMs if usage requires | C-02, C-06 | SOC Manager | 11/26/2026 | [Resource Monitor](../Assets/Ubuntu_Resource_Monitor.png) | done |
| R-05 | Apply the planned DMZ rule order, make the block quick, narrow pass rules, then run tests | C-01, C-12 | Network Manager | 11/26/2026 | [Module 1](../Module_1_Firewall_Deployment.md), [Network Map](../Network_Map.md) | done |
| R-06 | Back up Splunk configuration and Wazuh rules and agent keys. Test a restore and record the time | C-14 | SOC Manager | 12/15/2026 | Backup, restore test record, **Workaround: Hypervisor Snapshots** | planned |
| R-07 | Enable HTTPS on Splunk Web and verify the connection | C-13 | SOC Manager | 11/26/2026 | [Splunk HTTPS Config](../Assets/Splunk_SSL.png) | done |
| R-08 | Review the app's search, lookup behavior and endpoint monitoring tools configuration | C-11 | SOC Manager | 11/26/2026 | [Module 2](../Module_2_Splunk_Deployment.md), [Module 3](../Module_3_WindowsEndpoint_Deployment.md), [Module 5](../Module_5_Wazuh_HIDS_Deployment.md) | done |
| R-09 | Keep exclusions at the source (Sysmon, Wazuh agent), validate filter rule placement with `Sysmon64 -c` and document each exclusion | C-07, C-11 | SOC Manager | 12/15/2026 | [Module 3](../Module_3_WindowsEndpoint_Deployment.md), [Module 5](../Module_5_Wazuh_HIDS_Deployment.md) | in progress |
| R-10 | Set one time zone and one NTP source for all systems, and verify offsets | C-09 | Network Manager | 11/26/2026 | Configuration Files | done |
| R-11 | Run additional atomic tests, create custom alerts and track coverage | C-06, C-07 | SOC Manager | 12/15/2026 | [Detection Reports](../Module_6_Threat_Simulations/), [Coverage Tracker](../Module_6_Threat_Simulations/Coverage_Tracker.md) | in progress |
| R-12 | Add Sysmon events to Wazuh and document the visibility limit | C-04, C-06 | SOC Manager | 12/15/2026 | [Module 5](../Module_5_Wazuh_HIDS_Deployment.md) section 6.2 | done |
| R-13 | Use named accounts, least privilege, a password manager and consider disabling shared admin use | C-10 | SOC Manager | 12/15/2026 | Account list | planned |
| R-14 | Restrict outbound access and snapshot the server before tests | C-01 | SOC Manager | 12/15/2026 | [Module 1](../Module_1_Firewall_Deployment.md), [Network Map](../Network_Map.md), Snapshot Screenshots | planned |
| R-15 | Remove exclusions and enable Protection after each test session | C-11 | SOC Manager | 12/15/2026 | Configuration Screenshots, [Detection Reports](../Module_6_Threat_Simulations/) | planned |
| R-16 | Design a vulnerability management plan | C-15 | SOC Manager | 12/15/2026 | Scan reports | planned |
| R-17 | Define a retention strategy | C-19 | SOC Manager | 12/15/2026 | Retention strategy document | planned |
| R-18 | Design an incident response plan | C-08 | SOC Manager | 12/15/2026 | Incident response plan document | planned |
| R-19 | Relocate conflicting ProcessCreate exclusion rules in `sysmonconfig-export.xml`, verify active rules with `Sysmon64 -c` and monitor `Microsoft-Windows-Sysmon/Operational` for Event ID 255 queue drops during simulations | C-04, C-07 | SOC Manager | 12/15/2026 | [sysmonconfig-export.xml](../Module_6_Threat_Simulations/T1136.001_T4_Create_Local_Account/Evidence/sysmonconfig-export.xml), [Evidence Index](../Module_6_Threat_Simulations/T1136.001_T4_Create_Local_Account/Evidence/Evidence_Index.md) | done |
| R-20 | Document throttle windows and group-by keys per alert, test rapid repeat `T1136.001` bursts to confirm expected suppression behavior, and tune windows if legitimate or high-volume activity is hidden | C-07, C-20 | SOC Manager | 12/15/2026 | [T1136.001 Report](../Module_6_Threat_Simulations/T1136.001_T4_Create_Local_Account/03_Detection_Report.md), Splunk alert settings | done |

## 5. Review Process
* The register is reviewed after each new module, test or finding, and at least quarterly.
* Risks are updated after its treatment, but the previous score is saved in a change log.
* Evidence is linked to the treatment table when risks are updated.

## 6. Change Log

| Date | Change | Author |
| :--- | :--- | :--- |
| 11/26/2026 | Initial register created | SOC Manager |
| 11/29/2026 | Register was reviewed and updated | SOC Manager |
| 12/10/2026 | Risk register was reviewed following Atomic Red Team T1136.001 (Test 4) simulation; updated R-01, R-09 and R-11 with simulation and Sysmon filter findings, added R-19 for Sysmon filter placement and queue saturation, added R-20 for alert throttling/suppression, and aligned Section 2 summary counts | SOC Manager |