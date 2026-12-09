# SOC Lab Network Map & Asset Inventory

This document serves as a reference for the lab's network layout, asset addressing, firewall policy and telemetry flows. It is meant to be read alongside the modules in this directory.

---

## 1. Logical Topology

OPNsense is the inline Layer 3 gateway and stateful firewall for every zone, and Suricata inspects traffic on its interfaces. Segmentation is done with separate virtual networks (one per zone), not 802.1Q VLAN tags.

```mermaid
flowchart TB
  NET["Internet / Host WAN"] -- "vtnet0 (WAN, DHCP)" --> FW
  FW["OPNsense + Suricata IDS<br/>LAN 10.0.100.1 (vtnet2)<br/>DMZ 10.0.50.1 (vtnet1)<br/>ATTACKER 10.0.200.1 (vtnet3)"]
  FW --- CORE
  FW --- DMZ
  FW --- ATK

  subgraph CORE["Core Management 10.0.100.0/24"]
    SPL["Ubuntu server 10.0.100.10<br/>Splunk Enterprise + Wazuh manager"]
  end

  subgraph DMZ["DMZ 10.0.50.0/24"]
    WIN["Windows 11 10.0.50.100<br/>Sysmon, Splunk UF, Wazuh agent, Atomic Red Team"]
    MSF["Metasploitable 10.0.50.200"]
  end

  subgraph ATK["Attacker 10.0.200.0/24"]
    KALI["Kali Linux 10.0.200.50"]
  end

  FW -. "syslog UDP 5140: filterlog + Suricata EVE JSON" .-> SPL
  WIN -. "TCP 9997: Splunk Universal Forwarder" .-> SPL
  WIN -. "TCP 1514/1515: Wazuh agent" .-> SPL
```

---

## 2. Interfaces & Subnets

| Zone | OPNsense name | Interface | Gateway / subnet | Virtual network | Purpose |
| :--- | :--- | :--- | :--- | :--- | :--- |
| WAN | WAN | `vtnet0` | DHCP from host | NAT / bridged | Internet access, simulated external boundary |
| Core Management | LAN | `vtnet2` | `10.0.100.1` / `10.0.100.0/24` | `vbr2` | SIEM, Wazuh manager and firewall management |
| DMZ | DMZ (OPT1) | `vtnet1` | `10.0.50.1` / `10.0.50.0/24` | `vbr1` | Target endpoints |
| Attacker | ATTACKER (OPT2) | `vtnet3` | `10.0.200.1` / `10.0.200.0/24` | `vbr3` | Adversary emulation |

---

## 3. Asset Inventory

| Asset | Zone | IP address | Role | Software |
| :--- | :--- | :--- | :--- | :--- |
| OPNsense firewall | All | `10.0.100.1` / `10.0.50.1` / `10.0.200.1` | Gateway, firewall and IDS | OPNsense, Suricata (`ET open` rulesets) |
| Ubuntu server (`vm2splunk`) | Core | `10.0.100.10` | SIEM and host detection | Splunk Enterprise, Wazuh manager, indexer and dashboard |
| Windows 11 Enterprise endpoint | DMZ | `10.0.50.100` | Monitored workstation | Sysmon (SwiftOnSecurity config), Splunk Universal Forwarder, Wazuh agent and Atomic Red Team |
| Metasploitable | DMZ | `10.0.50.200` | Intentionally vulnerable target | **Not Yet Provisioned** |
| Kali Linux | Attacker | `10.0.200.50` | Adversary simulation | **Not Yet Provisioned** |

---

## 4. Firewall Policy Summary

Rules are evaluated per interface, from the top. This table summarizes the intent. The full rule tables are in **Module 1**.

| Source zone | Destination | Policy |
| :--- | :--- | :--- |
| Attacker | Core Management | **Block** |
| Attacker | DMZ | Pass (all) |
| Attacker | Internet | Default deny |
| DMZ | Core Management | **Block**, except TCP `9997` (Splunk) and TCP `1514-1515` (Wazuh) to the server |
| DMZ | Internet | Pass DNS (`53`), HTTP (`80`) and HTTPS (`443`) |
| DMZ | DMZ gateway | Pass ICMP |
| DMZ | Everything else | Block (catch-all) |
| Core Management | Attacker | **Block** |
| Core Management | Everything else | Pass (default LAN rules) |
| WAN | Internal zones | Default deny, no inbound rules |

---

## 5. Telemetry Flows

| Source | Destination | Protocol and port | Data | Splunk index |
| :--- | :--- | :--- | :--- | :--- |
| OPNsense firewall | Splunk `10.0.100.10` | UDP `5140` | `filterlog` events | `opnsense` |
| OPNsense Suricata | Splunk `10.0.100.10` | UDP `5140` | EVE JSON alerts | `opnsense` |
| Windows endpoint (Universal Forwarder) | Splunk `10.0.100.10` | TCP `9997` | Windows Security and Sysmon events | `win_logs`, `sysmon` |
| Windows endpoint (Wazuh agent) | Wazuh manager `10.0.100.10` | TCP `1514` (events), `1515` (enrollment) | Windows event channels, agent status | Wazuh indexer |
| Wazuh manager | Splunk (same server) | Local file monitor on `alerts.json` | Wazuh alerts | `wazuh` |

---

## 6. Management Access

| Service | Address | Reachable from |
| :--- | :--- | :--- |
| OPNsense Web GUI | `https://10.0.100.1` | Core Management / Host Machine |
| Splunk Web | `https://10.0.100.10:8000` | Core Management / Host Machine |
| Wazuh Dashboard | `https://10.0.100.10` | Core Management / Host Machine |
| SSH to the Ubuntu Server | `10.0.100.10:22` | Core Management / Host Machine |

> **Note:** Virtual machines were configured with a Host-Only adapter through the hypervisor to simulate dedicated management consoles.

---

## 7. Known Limitations

* All systems run on one hypervisor, so isolation is enforced by virtual networks and firewall rules, not by physical separation.
* Suricata sees only traffic that crosses the firewall. Traffic between hosts on the same DMZ segment (for example, the Windows endpoint and Metasploitable) does not pass through the firewall and is not inspected.
* Splunk and the Wazuh stack share one virtual machine, which is a lab shortcut.