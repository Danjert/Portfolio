# Cybersecurity Portfolio

This repository showcases practical cybersecurity projects, lab engineering, and technical assessments.

The purpose of this repository is to demonstrate hands-on security capabilities across detection engineering, infrastructure hardening, and governance documentation. Included materials highlight:

- **Technical Tool Proficiency:** Practical applications of security tools, SIEM/HIDS platforms, and command-line utilities.
- **Methodical Problem-Solving:** Step-by-step configuration, validation, and troubleshooting documentation.
- **Communication & Reporting:** Clear, structured Markdown write-ups translating technical findings into actionable insights.

---

## Featured Walkthroughs & Projects

### Local Enterprise SOC Environment
* **[Local Enterprise SOC Lab Overview](./Local_Enterprise_SOC_Lab/README.md)**
  * **Overview:** Houses the architecture specifications, network topology [Network Map](./Local_Enterprise_SOC_Lab/Network_Map.md), governance artifacts ([GRC folder](./Local_Enterprise_SOC_Lab/GRC/)), deployment modules (Modules 1 through 5), threat simulations ([Module 6 Threat Simulations](./Local_Enterprise_SOC_Lab/Module_6_Threat_Simulations/)), and lab evidence for an isolated four-zone enterprise SOC environment in Oracle VirtualBox.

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
<<<<<<< HEAD

* **[Module 6 - Threat Simulations](./Local_Enterprise_SOC_Lab/Module_6_Threat_Simulations/)**
  * **Overview:** (Under Construction) Adversary simulations from the Kali node against the DMZ and Atomic Red Team exercises, tracked via [Coverage Tracker](./Local_Enterprise_SOC_Lab/Module_6_Threat_Simulations/Coverage_Tracker.md), the [Process Folder](./Local_Enterprise_SOC_Lab/Module_6_Threat_Simulations/Process/) (runbooks, workflows, and scripts across Bash, PowerShell, and Python), and planned per-technique folders (such as MITRE `T1136.001 Create Account: Local Account`) covering simulation execution, detection findings, gaps, and lab documentation.

* **[GRC Governance & Risk Artifacts](./Local_Enterprise_SOC_Lab/GRC/)**
  * **Overview:** Contains governance, risk, and compliance documentation for the SOC lab, including [Control Matrix](./Local_Enterprise_SOC_Lab/GRC/Control_Matrix.md) (technical controls mapped to compliance frameworks) and [Risk Register](./Local_Enterprise_SOC_Lab/GRC/Risk_Register.md) (lab risk assessment, likelihood, and mitigation tracking).
=======
>>>>>>> b5dc59432ba8695bd181cb22d8a0e4110ce7931b

### TryHackMe
* **[Corridor - IDOR Vulnerability Assessment](./TryHackMe/Corridor/)**
  * **Overview:** Contains the security documentation for the Corridor assessment across two deliverables: a technical walkthrough covering endpoint enumeration, hash reversal, and access-control boundary traversal, and an executive report presenting a risk assessment mapped to NIST, MITRE ATT&CK, and OWASP Top 10:2025.

* **[TakeOver - Subdomain Takeover Assessment](./TryHackMe/TakeOver/)**
<<<<<<< HEAD
  * **Overview:** Contains the security documentation for the TakeOver assessment across two deliverables: a technical walkthrough covering subdomain enumeration via Gobuster, TLS certificate inspection, and dangling DNS CNAME record verification, and an executive report presenting a risk assessment mapped to NIST, MITRE ATT&CK, and the Cyber Kill Chain.
=======
  * **Overview:** Contains the security documentation for the Takeover assessment across two deliverables: a technical walkthrough covering subdomain enumeration via Gobuster, TLS certificate inspection, and dangling DNS CNAME record verification, and an executive report presenting a risk assessment mapped to NIST, MITRE ATT&CK, and the Cyber Kill Chain.
>>>>>>> b5dc59432ba8695bd181cb22d8a0e4110ce7931b

---

## Connect

[LinkedIn](https://www.linkedin.com/in/daniel-alejandro-jerez-torres/)

[GitHub](https://github.com/Danjert)