# Local Enterprise SOC Simulation Lab

## Overview
This directory houses the professional documentation, architecture specifications, configuration guides and adversary simulations for a local enterprise-style Security Operations Center (SOC) laboratory. Built within Oracle VirtualBox using an **OPNsense** core perimeter firewall with the **Suricata** IDS, an Ubuntu server running the **Splunk Enterprise** SIEM and the **Wazuh** host-based detection stack and a monitored Windows 11 endpoint, this environment provides a controlled, default-deny landscape designed to practice network telemetry collection, log parsing, threat detection and incident response.

> This is an isolated home lab. Nothing in this repository should be applied to production systems, and the attack simulations must only be run inside the lab. Review the [DISCLAIMER](../DISCLAIMER.md) before using anything here. The original content is released under the [MIT License](../LICENSE).

---

## What This Lab Demonstrates

* **Log onboarding and parsing:** Collecting firewall, IDS, endpoint and host-detection data in Splunk and making it searchable (indexes, sourcetypes, add-ons, `props.conf` and `transforms.conf` troubleshooting).
* **Network segmentation and firewall policy:** A default-deny, four-zone design with documented rules and a planned hardening step.
* **Network and host detection:** Suricata signatures on the perimeter and Wazuh rules on the endpoint, with noise reduction in each.
* **SIEM integration across tools:** One search surface for firewall, IDS, Sysmon, Windows and Wazuh data.
* **Detection engineering:** Atomic Red Team tests, MITRE ATT&CK and D3FEND mapping, custom rules, alert throttling and measured results, including `T1136.001` (Create Local Account) Test #4 on `WIN11ENDPOINT`.
* **Troubleshooting and documentation:** Each module and simulation records the real problems found, configuration changes applied and how they were verified.

---

## Lab Architecture & Network Topology

The laboratory enforces strict Layer 3 isolation across four dedicated virtual networks, using static IP assignments on the internal segments to ensure telemetry consistency:

* **WAN Boundary (`DHCP`):** Upstream internet connection (NAT/Bridged).
* **DMZ Network (`10.0.50.0/24`):** High-risk service zone hosting target endpoints (`WIN11ENDPOINT` at `10.0.50.100` and Metasploitable). Outbound traffic is heavily restricted.
* **Core Management / LAN (`10.0.100.0/24`):** Secure management plane housing the central Splunk Enterprise server, the Wazuh manager and the firewall WebGUI.
* **Attacker Network (`10.0.200.0/24`):** Isolated attacker zone hosting Kali Linux, permitted to route into the DMZ while strictly blocked from the core management plane.

The full diagram, asset inventory, firewall policy summary and telemetry flows are in [Network_Map.md](./Network_Map.md).

---

## Detection Pipeline at a Glance

| Layer | Tool | Where it runs | Data in Splunk |
| :--- | :--- | :--- | :--- |
| Firewall | OPNsense (`filterlog`) | Gateway | `index=opnsense` |
| Network IDS | Suricata (EVE JSON) | OPNsense | `index=opnsense` |
| Endpoint telemetry | Sysmon + Windows Security | Windows 11 (`WIN11ENDPOINT`) | `index=sysmon`, `index=win_logs` |
| Host detection | Wazuh | Ubuntu server + Windows agent | `index=wazuh` |
| SIEM | Splunk Enterprise | Ubuntu server | All of the above |

**Design principle:** Each tool detects within its own domain, and the SIEM aggregates, normalizes and correlates the results.

---

## Lab Components & Versions

| Component | Version |
| :--- | :--- |
| Hypervisor | Oracle VirtualBox 7.2.20 |
| OPNsense | OPNsense 26.7-amd64<br>FreeBSD 15.1-RELEASE-p1<br>OpenSSL 3.5.7 |
| Suricata (plugin in OPNsense) | Suricata 8.0.6 |
| Ubuntu Server | Ubuntu 26.04.1 LTS |
| Splunk Enterprise | Splunk 10.4.0 |
| Splunk Universal Forwarder (Windows) | Splunk Universal Forwarder 10.6.1.1 |
| Splunk Add-ons / App | OPNsense App for Splunk 1.1.5<br>OPNsense Add-on for Splunk 1.5.7<br>Splunk Add-on for Sysmon 5.0.1<br>Splunk Add-on for Microsoft Windows 12.0.0<br>Wazuh SOC Investigation 1.2.3 |
| Wazuh | Wazuh 4.14.10 |
| Windows 11 Enterprise | Windows 11 Enterprise Evaluation 26H2 |
| Sysmon + SwiftOnSecurity config | System Monitor V15.22<br>schemaversion = 4.50 |

---

## Directory Structure & File Descriptions

```text
Local_Enterprise_SOC_Lab/
├── README.md                                 # Repository overview & file index
├── GRC/                                      # Governance, risk & compliance artifacts
│   ├── README.md                             # GRC framework overview & methodology
│   ├── Control_Matrix.md                     # Technical controls mapped to compliance frameworks
│   └── Risk_Register.md                      # Lab risk assessment, likelihood & mitigation tracking
├── Network_Map.md                            # Topology, asset inventory & telemetry flows
├── Module_1_Firewall_Deployment.md           # Perimeter provisioning & ACLs
├── Module_2_Splunk_Deployment.md             # SIEM setup, indexing & OPNsense TA
├── Module_3_WindowsEndpoint_Deployment.md    # Windows logs & Sysmon
├── Module_4_IDS_Deployment.md                # Suricata IDS Deployment
├── Module_5_Wazuh_HIDS_Deployment.md         # Wazuh deployment & Splunk integration
├── Module_6_Threat_Simulations/              # Adversary simulations & detection validation
│   ├── README.md                             # Threat simulation methodology & lab execution guide
│   ├── Coverage_Tracker.md                   # MITRE ATT&CK technique validation & detection status
│   ├── Process/                              # Working notes & simulation execution artifacts
│   └── T1136.001_T4_Create_Local_Account/    # Atomic Red Team Test #4 simulation & artifacts
└── Assets/                                   # Screenshots referenced by the modules
```

**Suggested reading order:** Network Map, then Modules 1 to 5 in sequence. Each module builds on the previous one.

---

### File Breakdown

* **[Network Map](./Network_Map.md)**
  * **Contents:** The logical topology (Mermaid diagram), interface and subnet table, asset inventory, a summary of the firewall policy between zones and every telemetry flow with its protocol, port and Splunk index.

* **[Module 1 - Firewall Deployment](./Module_1_Firewall_Deployment.md)**
  * **Contents:** Details the complete deployment of the OPNsense firewall virtual machine. It outlines virtual network interface card (vNIC) mapping, static IP addressing schemas across all four zones and the stateful firewall rule matrix (with policy IDs and rule order) enforcing network segmentation. It also documents the initial syslog export validation, time synchronization and a planned hardening change for the DMZ rules.

* **[Module 2 - Splunk Deployment](./Module_2_Splunk_Deployment.md)**
  * **Contents:** Documents the provisioning and hardening of the central Ubuntu Server running Splunk Enterprise (`10.0.100.10`). Covers OS performance tuning (4GB swap, limits.conf, sysctl), unprivileged service account management, UFW firewall rules, the dedicated `opnsense`, `win_logs` and `sysmon` indexes, the UDP syslog listener (`5140`) and the installation of the Splunk Add-on for OPNsense (`TA-opnsense`) for CIM-compliant field normalization.

* **[Module 3 - Windows Endpoint Deployment](./Module_3_WindowsEndpoint_Deployment.md)**
  * **Contents:** Details the provisioning and onboarding of the Windows 11 Enterprise endpoint within the DMZ network segment (`10.0.50.100`). It covers advanced Windows audit policy configuration (Event IDs 4688 with command-line auditing, PowerShell script block logging 4104 and account management), Microsoft Sysmon deployment using the SwiftOnSecurity configuration, noise reduction and the Splunk Universal Forwarder that streams structured XML logs and Sysmon telemetry over TCP 9997 to the central Splunk indexer.

* **[Module 4 - Suricata IDS Deployment](./Module_4_IDS_Deployment.md)**
  * **Contents:** Details the deployment and configuration of the Suricata Intrusion Detection System directly onto the OPNsense perimeter firewall (`10.0.100.1`). Covers PCAP live mode configuration, interface scope and its visibility limits, Hyperscan pattern matching, Emerging Threats ruleset provisioning and EVE JSON syslog streaming routed to Splunk (`10.0.100.10`), including troubleshooting the syslog header that prevented JSON field extraction.

* **[Module 5 - Wazuh HIDS Deployment](./Module_5_Wazuh_HIDS_Deployment.md)**
  * **Contents:** Deployment of the Wazuh server stack on the Splunk server, enrollment and tuning of the Windows agent, ingestion of Wazuh alerts into Splunk (`index=wazuh`) with the Wazuh SOC Investigation app, validation with an Atomic Red Team test (MITRE ATT&CK T1136.001) and a custom detection rule.

* **[Module 6 - Threat Simulations](./Module_6_Threat_Simulations/)**
  * **Contents:** Adversary simulations from the Kali node against the DMZ and Atomic Red Team exercises, tracked via [Coverage Tracker](./Module_6_Threat_Simulations/Coverage_Tracker.md), the [Process folder](./Module_6_Threat_Simulations/Process/) (runbooks, workflows and Scripts across Bash, PowerShell and Python) and planned per-technique folders (such as MITRE [T1136.001](./Module_6_Threat_Simulations/T1136.001_T4_Create_Local_Account/) for Create Account: Local Account) covering simulation execution, detection findings, gaps and lab documentation.

---

## License & Disclaimer

* **License:** The original documentation, notes and configuration text in this repository are licensed under the [MIT License](../LICENSE). Third-party software, rulesets and trademarks remain under their own licenses and terms.
* **Disclaimer:** This material is for educational use in an isolated lab, comes with no warranty and must not be used against systems you do not own or are not authorized to test. See [DISCLAIMER.md](../DISCLAIMER.md).