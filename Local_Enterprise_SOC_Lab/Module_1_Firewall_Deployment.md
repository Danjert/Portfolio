# Enterprise SOC Lab - Module 1: OPNsense & Network Segmentation Architecture

## 1. Executive Summary & Design Rationale

In an enterprise production environment, perimeter protection, granular network segmentation, and centralized logging form the foundation of a defense-in-depth, least-privilege architecture. Flat networks are inherently dangerous, meaning that a single compromised endpoint or vulnerable server allows adversaries to easily move laterally or escalate privileges across systems.

This document serves as the primary architectural blueprint and implementation guide for **Module 1** of my Enterprise Security Operations Center (SOC) Lab: **Perimeter Defense and Multi-Zone Network Segmentation via OPNsense**.

```
                                  +------------------------+
                                  |  External / Internet   |
                                  +-----------+------------+
                                              |
                                           [ WAN ]
                                              |
                    +-------------------------+--------------------------+
                    |        OPNsense Core Firewall / Router             |
                    |       (Perimeter Gateway & Routing Engine)         |
                    |   Core Mgmt GW: 10.0.100.1 | DMZ GW: 10.0.50.1     |
                    |   Attacker GW:  10.0.200.1                         |
                    +-------------------------+--------------------------+
                                              |
            +---------------------------------+---------------------------------+
            |                                 |                                 |
 [ Security Mgmt / Core Segment ]     [ DMZ Target Segment ]       [ Red Team / Attack Subnet ]
  vtnet2 / vbr2                        vtnet1 / vbr1                vtnet3 / vbr3    
  Subnet: 10.0.100.0/24                Subnet: 10.0.50.0/24         Subnet: 10.0.200.0/24
  Gateway: 10.0.100.1                  Gateway: 10.0.50.1           Gateway: 10.0.200.1
            |                                 |                                 |
   +--------+-----------+            +--------+--------+               +--------+--------+
   |  Ubuntu Server     |            | Windows 11 VM   |               |  Kali Linux VM  |
   | (Splunk Enterprise)|            | 10.0.50.100/24  |               | 10.0.200.50/24  |
   | (Wazuh Manager)    |            +-----------------+               +-----------------+
   +--------------------+                     |
                                     +--------+--------+
                                     | Metasploitable  |
                                     | 10.0.50.200/24  |
                                     +-----------------+
                                     
  Telemetry Pipeline: 
  OPNsense Syslog (UDP 5140) -----------> Splunk Core (10.0.100.10)
  Windows Forwarder (TCP 9997) ----------> Splunk Core (10.0.100.10)
  Wazuh Agent (TCP 1514/1515) -----------> Wazuh Manager (10.0.100.10, see Module 5)
```

> A maintained version of this diagram (Mermaid), the asset inventory and the telemetry flows are in [Network_Map.md](./Network_Map.md).

### Logical Architecture vs. Physical Hypervisor Implementation

A common point of confusion in virtualized environments is the distinction between **logical network topology** and **physical virtual machine co-location**:

* **Logical Topology (Diagrammed Above):** OPNsense operates at the perimeter as an inline layer-3 router and stateful firewall. It maps virtual interface gateways (`.1`) into each isolated network segment, controlling all packet flows between boundaries.
* **Physical Hypervisor Co-location:** For this environment, all of the lab infrastructure, including the OPNsense Firewall VM, Ubuntu VM, Windows 11 VM, Metasploitable VM, and Kali VM, resides on the same underlying hypervisor. Isolation is enforced at the hypervisor switch level via separate virtual bridges (no 802.1Q VLAN tagging is used) attached to discrete OPNsense virtual network interfaces (`vtnet0` - `vtnet3`), alongside a Host-Only adapter simulating dedicated management access.

### Why OPNsense?

OPNsense was selected as the central routing engine and stateful firewall due to its robust feature set:

* **Hardened FreeBSD Base:** Provides high-throughput packet processing, deterministic kernel routing, and robust stateful packet filtering (`pf`).
* **Multi-Zone Stateful Rules:** Facilitates strict rule definitions per interface, stateful inspection, and granular logging.
* **Structured Remote Syslog (`filterlog`):** Emits detailed connection state changes, block decisions, and pass events over standardized BSD syslog (UDP/TCP), enabling detailed ingestion into Splunk CIM (Common Information Model).
* **Enterprise Relevance:** Uses the same core concepts as commercial firewalls (zones, stateful rules, per-rule logging). It does not replicate the full feature sets of NGFWs such as Palo Alto Networks or Fortinet.


## 2. OPNsense VM Provisioning & Installation

### 2.1 Virtual Machine Configuration
To deploy OPNsense as a perimeter gateway on the hypervisor, an isolated Virtual Machine (VM) was provisioned with dedicated resource allocations and four distinct virtual network interfaces mapped to separate host bridges/vSwitches:

* **CPU & Memory Allocation:** 2 vCPUs | 4 GB RAM (Ensures sufficient throughput for stateful firewall inspection and log processing).
* **Storage Allocation:** 32 GB Virtual Disk (Configured with ZFS filesystem for reliability and crash resilience).
* **Network Interfaces (vNICs):**
  * `vtnet0` (em0) → **WAN Bridge:** Set to NAT/Bridged mode for upstream Internet connectivity.
  * `vtnet1` (em1) → **DMZ Network (`10.0.50.0/24`):** Mapped to custom internal network bridge `vbr1`.
  * `vtnet2` (em2) → **Core Management Network (`10.0.100.0/24`):** Mapped to internal management bridge `vbr2`.
  * `vtnet3` (em3) → **Attacker Network (`10.0.200.0/24`):** Mapped to isolated attack lab bridge `vbr3`.

---

### 2.2 Operating System Installation & Console Setup

1. **ISO Boot & Live Installer Execution:**
   * Attached the official OPNsense ISO (`OPNsense-installer-amd64.iso`) to the VM and booted the system.
   * Logged in using the default live environment credentials (`installer` / `opnsense`) to launch the automated guided setup wizard.

2. **Disk Partitioning & System Installation:**
   * Selected **Guided Installation** using the **ZFS** file system scheme for robust disk integrity and efficient logging I/O.
   * Target disk selected: 32 GB primary virtual drive.
   * Set root password and selected standard system locale (`America/New_York`).
   * Completed installation and rebooted the virtual machine, removing the ISO media.

3. **Interface Assignment & IP Configuration (Console Menu):**
   Upon system reboot, accessed the OPNsense boot console menu to assign interface bindings and set static gateway IP addresses:
   * **Interface Binding Setup:**
     * `WAN` → Mapped to `vtnet0`
     * `LAN` (Core Mgmt) → Mapped to `vtnet2`
     * `OPT1` (DMZ) → Mapped to `vtnet1`
     * `OPT2` (Attacker) → Mapped to `vtnet3`
   * **IP Address Assignment:**
     * **Core Management (`LAN`):** Configured static IP `10.0.100.1/24`. Disabled DHCP server to enforce static addressing on core security assets.
     * **DMZ (`OPT1`):** Renamed to `DMZ` and assigned static IP `10.0.50.1/24`. Disabled DHCP server.
     * **Attacker (`OPT2`):** Renamed to `ATTACKER` and assigned static IP `10.0.200.1/24`. Disabled DHCP server.

---

### 2.3 Initial Web GUI Setup & Hardening

1. **Web Administrative Access:**
   * Connected to the OPNsense Web GUI from an authorized management host on the Core Management network via `https://10.0.100.1`.
   * Completed the OPNsense Setup Wizard: set Hostname (`OPNsense`), Domain (`homelab.local`), and DNS servers.

2. **Gateway & Syslog Export Configuration:**
   * Verified WAN outbound NAT rules were automatically generated to allow internet access for internal subnets.
   * Navigated to **System > Settings > Logging / Targets** and added a custom UDP target:
     * **Target Address:** `10.0.100.10` (Ubuntu Splunk Server)
     * **Target Port:** `5140`
     * **Applications:** `Select All`

### 2.4 Time Synchronization

Accurate, consistent timestamps are essential for correlating events across the firewall, the SIEM and the endpoints. The OPNsense installation used the `America/New_York` locale (section 2.2), and the Ubuntu server uses the same time zone (Module 2). All lab VMs share one time zone.

## 3. Network Topology & Subnetting Architecture

To mirror a corporate infrastructure, the lab is partitioned into four functional zones: WAN, DMZ, Security Management Core, and an isolated Red Team subnet.

### Subnet Allocations & Host Directory

| Segment / Zone | Interface |Subnet| Gateway IP | Hosted Assets & Roles | Rationale & Security Objectives |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **WAN** | `vtnet0` | Dynamic (DHCP) | Upstream ISP | Outbound Gateway / NAT | Provides Internet reachability for updates while simulating external threat ingress. |
| **Security Mgmt / Core** | `vtnet2` | `10.0.100.0/24` | `10.0.100.1` | • **Ubuntu Server (`10.0.100.10`)**: Hosts Splunk Enterprise SIEM • **OPNsense Mgmt Interface (`10.0.100.1`)**: Firewall WebGUI & Syslog source. | Secure zone housing centralized SIEM and security tools. Isolated from other networks to prevent tampering or unauthorized access. |
| **DMZ Target** | `vtnet1` | `10.0.50.0/24` | `10.0.50.1` | • **Windows 11 VM (`10.0.50.100`)**: Enterprise Workstation Endpoint.<br> • **Metasploitable VM (`10.0.50.200`)**: Vulnerable target host. | Simulates internal enterprise user workstation and vulnerable server environment. Primary target zone for attack telemetry generation. |
| **Red Team / Attack** | `vtnet3` | `10.0.200.0/24` | `10.0.200.1` | • **Kali Linux VM (`10.0.200.50`)**: Threat Actor / Adversary Box. | Dedicated offensive zone to execute adversary emulation (Nmap, Metasploit, etc.). Allowed to scan/attack DMZ, but explicitly blocked from Core Management. |

---

## 4. Firewall Rule Implementation & Policy Matrix

To enforce strict default-deny segmentation between the core infrastructure, the vulnerable DMZ endpoints, and the isolated attacker segment, explicit stateful firewall rules were configured on each OPNsense interface.

**How to read these tables.** OPNsense evaluates the rules of an interface from top to bottom. The tables list the rules in the order they appear in the GUI for each interface. The **Quick** column shows whether *first match* is enabled for the rule (the orange lightning icon in the rule list). When it is enabled, evaluation stops at that rule. When it is not, a later matching rule can override the decision. Each rule has a policy ID (`POL-xx`) so it can be referenced elsewhere in this repository.

### 4.1 Attacker Interface Rules (`ATTACKER` / `10.0.200.0/24`)
The attacker network is constrained so that simulated threats can target vulnerable services within the DMZ while remaining isolated from the core SIEM management plane.

| Policy ID | Action | Quick | Source | Destination | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **POL-04** | **Block** | Yes | Attacker network (`10.0.200.0/24`) | LAN network (`10.0.100.0/24`) | Block Attacker from LAN/Core Management |
| **POL-05** | **Pass** | Yes | Attacker network (`10.0.200.0/24`) | DMZ network (`10.0.50.0/24`) | Allow Attacker to Target DMZ |

---

### 4.2 DMZ Interface Rules (`DMZ` / `10.0.50.0/24`)
The DMZ hosts high-risk endpoints (Windows 11 and Metasploitable). Traffic from the DMZ is restricted to prevent lateral movement toward the core network, while allowing DNS, web access, gateway ping and telemetry forwarding.

| Policy ID                                          | Action | Quick | Protocol | Source | Destination | Port | Description |
| :---     | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **POL-06** | **Pass** | Yes | TCP | DMZ network | `10.0.100.10` (Splunk) | `9997` | Allow Forward Logging to Splunk |
| **POL-07** | **Pass** | Yes | TCP | DMZ network | LAN network | `1514-1515` | Allow Wazuh Agent to reach the server |
| **POL-08** | **Block** | Yes | * | DMZ address, DMZ network | LAN address, LAN network (`10.0.100.0/24`) | * | Block DMZ from LAN |
| **POL-09** | **Pass** | Yes | TCP/UDP | DMZ address, DMZ network | * | `53` (domain) | Allow Essential Services (DNS) |
| **POL-10** | **Pass** | Yes | TCP/UDP | DMZ address, DMZ network | * | `80` (http) | Allow Essential Services (HTTP) |
| **POL-11** | **Pass** | Yes | TCP/UDP | DMZ address, DMZ network | * | `443` (https) | Allow Essential Services (HTTPS) |
| **POL-12** | **Pass** | Yes | ICMP | DMZ address, DMZ network | DMZ address (`10.0.50.1`) | * | Allow ICMP Echo Request / Gateway Reachability from DMZ Endpoint |
| **POL-13** | **Block** | Yes | * | DMZ address, DMZ network | * | * | Catch all - Block all |

---

### 4.3 LAN / Core Management Interface Rules (`LAN` / `10.0.100.0/24`)
The core management network houses the Ubuntu server running Splunk Enterprise (`10.0.100.10`). It keeps administrative access to every zone except the attacker network.

| Policy ID | Action | Quick | Source | Destination | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **POL-03** | **Block** | Yes | LAN network (`10.0.100.0/24`) | Attacker network (`10.0.200.0/24`) | Block LAN from Attacker |
| **POL-01** | **Pass** | Yes | LAN network (`10.0.100.0/24`) | * | Default allow LAN to any rule (IPv4) |
| **POL-02** | **Pass** | Yes | LAN network (`10.0.100.0/24`) | * | Default allow LAN IPv6 to any rule |

The block rule is placed above the default allow rules on purpose. If it were below them, it would never be reached. A side effect is that the Splunk server cannot reach the Attacker network, so files from the Kali machine have to be pulled from the attacker side.

---

### 4.4 WAN Interface Rules (`WAN`)
- **Default Policy:** Implicit deny. No custom inbound rules are defined, so all unsolicited external traffic is dropped. Outbound NAT is enabled to give the internal segments internet access.


---

## 5. OPNsense Logging & Telemetry Configuration

Centralized visibility requires forwarding firewall state decisions directly to Splunk in near real-time.

### Step 1: Remote Syslog Target
Remote syslog is configured once, under **System > Settings > Logging / Targets** (see section 2.3). The final configuration is:

| Parameter | Value |
| :--- | :--- |
| Transport | UDP |
| Hostname | `10.0.100.10` |
| Port | `5140` |
| Applications | Select All |

UDP is connectionless, so events can be lost under load. This configuration is used for simplicity in the lab environment; production deployments typically use TCP or a dedicated syslog collector.

### Step 2: Log Format Standard (`filterlog`)
OPNsense emits comma-separated values (CSV) within standard BSD syslog headers. The output fields follow this structure:
```text
rule_number,sub_rule_number,anchor,tracker,interface,reason,action,direction,ip_version,tos,ecn,ttl,id,offset,flags,protocol_id,protocol,length,src_ip,dest_ip,src_port,dest_port
```

---

## 6. Architectural Verification & Security Validation

To ensure the firewall configuration fulfills its design goals prior to any simulation, baseline validation checks were performed across the active infrastructure components:

1. **Active Inter-Subnet Isolation & Reachability Verification:**
   * **Core Management to DMZ Gateway Reachability:** Ping from Splunk Server (`10.0.100.10`) to DMZ Gateway (`10.0.50.1`): **SUCCESS** (Verified fundamental Layer 3 routing across OPNsense interfaces).
   * **Core Management to DMZ Endpoint Verification:** Ping from Splunk Server (`10.0.100.10`) to Windows 11 DMZ Endpoint (`10.0.50.100`): **SUCCESS** (Verified cross-zone policy rule **POL-01** allowing authorized management traffic into the DMZ).
   * **Unsolicited Cross-Zone Boundary Check:** Verified default-deny inbound rules blocking non-explicitly permitted connections between non-management zones.

2. **Telemetry Transmission & SIEM Ingestion Check:**
   * Queried the Splunk Enterprise Web UI (`Search & Reporting`) to confirm active log parsing and data ingestion:
     ```spl
     index=* sourcetype="opnsense:filterlog"
     ```
   * **Result:** Confirmed real-time ingestion of raw syslog UDP packets originating from the OPNsense gateway (`10.0.100.1`).
   * **Field Extraction & CIM Compliance:** Verified that incoming data streams automatically parse into Common Information Model (CIM) compliant fields (`action`, `src_ip`, `dest_ip`, `dest_port`) via the `TA-opnsense` add-on.

3. **Pending Validation (Attacker Segment):**
   * *Note:* Validation of Kali Linux routing (rules **POL-04** and **POL-05**) will be performed during the upcoming Threat Simulation phase once the Kali guest instance is fully provisioned into this environment.

---

## 7. Summary

Module 1 establishes a segmented network infrastructure with default-deny policies and firewall logging forwarded to the SIEM. The network map, asset inventory and telemetry flows are summarized in [Network_Map.md](./Network_Map.md).

![OPNsense Dashboard](./Assets/OPNsense1.png)
