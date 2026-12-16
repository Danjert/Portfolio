# Cybersecurity Portfolio

This repository showcases practical cybersecurity projects, lab engineering, and technical assessments.

The purpose of this repository is to demonstrate hands-on security capabilities across detection engineering, infrastructure hardening, and governance documentation. Included materials highlight:

- **Technical Tool Proficiency:** Practical applications of security tools, SIEM/HIDS platforms, and command-line utilities.
- **Methodical Problem-Solving:** Step-by-step configuration, validation, and troubleshooting documentation.
- **Communication & Reporting:** Clear, structured Markdown write-ups translating technical findings into actionable insights.

---

## Featured Walkthroughs & Projects

### Spotlight: Adversary Simulation & Detection Engineering
* **[T1136.001 - Create Local Account (Atomic Test #4)](./Local_Enterprise_SOC_Lab/Module_6_Threat_Simulations/T1136.001_T4_Create_Local_Account/)**
  * **Overview:** End-to-end simulation and detection engineering case study executed on `WIN11ENDPOINT` (`10.0.50.100`), covering local user creation and cleanup.
  * **Key Highlights:** Identified and resolved a Sysmon `EventCode=1` process-creation exclusion gap, deployed Wazuh custom rule `100200` (`level="8"`, MITRE `T1136.001`) and scheduled Splunk alert `Windows Local User Account Created - T1136.001`, validated alert-driven triage and cross-index pivoting, and documented full deliverables including [Detection Report](./Local_Enterprise_SOC_Lab/Module_6_Threat_Simulations/T1136.001_T4_Create_Local_Account/03_Detection_Report.md), [Change Record](./Local_Enterprise_SOC_Lab/Module_6_Threat_Simulations/T1136.001_T4_Create_Local_Account/04_Change_Record.md), [Control Test Workpaper](./Local_Enterprise_SOC_Lab/Module_6_Threat_Simulations/T1136.001_T4_Create_Local_Account/06_Control_Test_Workpaper.md), [Incident Summary (SOC Report)](./Local_Enterprise_SOC_Lab/Module_6_Threat_Simulations/T1136.001_T4_Create_Local_Account/07_Incident_Summary.md) and portable detection rules under [Detections](./Local_Enterprise_SOC_Lab/Module_6_Threat_Simulations/T1136.001_T4_Create_Local_Account/Detections/).

### Local Enterprise SOC Environment
* **[Local Enterprise SOC Lab Overview](./Local_Enterprise_SOC_Lab/README.md)**
  * **Overview:** Houses the architecture specifications, network topology [Network Map](./Local_Enterprise_SOC_Lab/Network_Map.md), governance artifacts ([GRC folder](./Local_Enterprise_SOC_Lab/GRC/)), deployment modules (Modules 1 through 5), threat simulations ([Module 6 Threat Simulations](./Local_Enterprise_SOC_Lab/Module_6_Threat_Simulations/)), and lab evidence for an isolated four-zone enterprise SOC environment in Oracle VirtualBox.

* **[Module 6 - Threat Simulations](./Local_Enterprise_SOC_Lab/Module_6_Threat_Simulations/)**
  * **Overview:** Adversary simulations and Atomic Red Team detection validation exercises, tracked via [Coverage Tracker](./Local_Enterprise_SOC_Lab/Module_6_Threat_Simulations/Coverage_Tracker.md), the [Process Folder](./Local_Enterprise_SOC_Lab/Module_6_Threat_Simulations/Process/) (runbooks, workflows, and scripts across Bash, PowerShell, and Python), and per-technique simulation folders led by [T1136.001 - Create Local Account](./Local_Enterprise_SOC_Lab/Module_6_Threat_Simulations/T1136.001_T4_Create_Local_Account/).

* **[Module 1 - Firewall Deployment](./Local_Enterprise_SOC_Lab/Module_1_Firewall_Deployment.md)**
  * **Overview:** Details the design, deployment, and validation of an OPNsense perimeter firewall, featuring multi-zone network segmentation, static IP architecture, stateful filtering rules, and Splunk SIEM syslog telemetry verification.

* **[Module 2 - Splunk SIEM Deployment](./Local_Enterprise_SOC_Lab/Module_2_Splunk_Deployment.md)**
  * **Overview:** Covers the provisioning, configuration, and hardening of an Ubuntu Server running Splunk Enterprise within the SOC lab, including least-privilege service account management, OS performance tuning (swap, `sysctl`, file descriptors, UFW), dedicated index creation (`opnsense`), UDP syslog ingestion (`5140`), and the Splunk Add-on for OPNsense (`TA-opnsense`) for Common Information Model (CIM) field normalization and end-to-end pipeline verification.

* **[Module 3 - Windows Endpoint & Telemetry Onboarding](./Local_Enterprise_SOC_Lab/Module_3_WindowsEndpoint_Deployment.md)**
  * **Overview:** Covers the provisioning, configuration, and hardening of a Windows 11 Enterprise endpoint within the SOC lab's DMZ segment, including advanced local Windows audit policy configuration (Event ID `4688` with command-line arguments and PowerShell script block logging `4104`), Sysmon deployment using the SwiftOnSecurity configuration, Splunk Universal Forwarder configuration for TCP `9997` telemetry routing, and end-to-end event pipeline verification.

* **[Module 4 - Suricata IDS](./Local_Enterprise_SOC_Lab/Module_4_IDS_Deployment.md)**
  * **Overview:** Details the deployment, configuration, and integration of the Suricata Intrusion Detection System on the OPNsense perimeter firewall (`10.0.100.1`), including passive PCAP live mode configuration, interface mapping across segmented zones, Hyperscan pattern matching, Emerging Threats ruleset provisioning, and EVE JSON syslog streaming to Splunk Enterprise (`10.0.100.10`) for field extraction and network threat visibility.

* **[Module 5 - Wazuh HIDS](./Local_Enterprise_SOC_Lab/Module_5_Wazuh_HIDS_Deployment.md)**
  * **Overview:** Covers the deployment, configuration, and integration of the Wazuh host-based intrusion detection (HIDS) stack on the Ubuntu Server (`10.0.100.10`), including scoped UFW and OPNsense firewall rules (TCP `1514`/`1515`), Windows 11 DMZ agent enrollment (`10.0.50.100`), XPath event channel noise filtering, JSON alert ingestion into Splunk (`index=wazuh`), custom detection rule authoring (`100200` mapped to MITRE ATT&CK `T1136.001`), and validation via Atomic Red Team simulation.

* **[GRC Governance & Risk Artifacts](./Local_Enterprise_SOC_Lab/GRC/)**
  * **Overview:** Contains governance, risk, and compliance documentation for the SOC lab, including [Control Matrix](./Local_Enterprise_SOC_Lab/GRC/Control_Matrix.md) (technical controls mapped to compliance frameworks) and [Risk Register](./Local_Enterprise_SOC_Lab/GRC/Risk_Register.md) (lab risk assessment, likelihood, and mitigation tracking).

### TryHackMe
* **[Corridor - IDOR Vulnerability Assessment](./TryHackMe/Corridor/)**
  * **Overview:** Contains the security documentation for the Corridor assessment across two deliverables: a technical walkthrough covering endpoint enumeration, hash reversal, and access-control boundary traversal, and an executive report presenting a risk assessment mapped to NIST, MITRE ATT&CK, and OWASP Top 10:2025.

* **[TakeOver - Subdomain Takeover Assessment](./TryHackMe/TakeOver/)**
  * **Overview:** Contains the security documentation for the TakeOver assessment across two deliverables: a technical walkthrough covering subdomain enumeration via Gobuster, TLS certificate inspection, and dangling DNS CNAME record verification, and an executive report presenting a risk assessment mapped to NIST, MITRE ATT&CK, and the Cyber Kill Chain.

---

## Connect

[LinkedIn](https://www.linkedin.com/in/daniel-alejandro-jerez-torres/)

[GitHub](https://github.com/Danjert)