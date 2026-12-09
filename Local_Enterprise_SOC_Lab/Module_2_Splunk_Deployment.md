# Module 2: Splunk Enterprise SIEM Deployment & Core Configuration

## 1. Executive Summary & Core Objectives

This module focuses on provisioning, configuring and hardening the Ubuntu server hosting the Security Information and Event Management (SIEM) Splunk Enterprise within the SOC lab environment.

Building upon the network segmentation established in Module 1, this phase involved:
* Provisioning an Ubuntu Server virtual machine with a dual-NIC network topology in VirtualBox
* Applying system-level performance tuning and security hardening (creating a dedicated non-root user, allocating swap space, tuning kernel sysctl parameters and raising file descriptor limits)
* Installing Splunk Enterprise and establishing systemd service persistence under an unprivileged user
* Configuring network ingestion listeners (UDP `5140` for OPNsense remote syslog and TCP `9997` receiving port for future forwarders)
* Installing and configuring the Splunk Add-on for OPNsense (`TA-opnsense`) to extract, normalize and parse raw firewall telemetry into Common Information Model (CIM) compliant fields
* Validating end-to-end log data pipelines from the OPNsense border firewall into Splunk

---

## 2. Ubuntu Server Provisioning & System Hardening

### 2.1 VirtualBox Hardware & Network Architecture
The Splunk Indexer and Search Head were deployed onto a single dedicated Ubuntu Server virtual machine (VirtualBox VM `Splunk-Indexer`, hostname `vm2splunk`, OS version Ubuntu 26.04.1 LTS).

* **Resource Allocation**: 6 vCPUs, 10 GB RAM, 100 GB Virtual Disk (Dynamic Allocation). This configuration is used because the Wazuh stack added in Module 5 shares this VM with Splunk.
* **Dual-NIC Network Topology**:
  * **Adapter 1 (`enp0s3`)**: NAT (Temporary internet access for system updates and package installation).
  * **Adapter 2 (`enp0s8`)**: Internal Network / Host-Only Adapter (`10.0.100.0/24` Management Subnet).

### 2.2 Netplan Static IP & Interface Binding
To prevent dynamic IP shifts from disrupting connections and to ensure reliable management access, a static IP address (`10.0.100.10/24`) was assigned to `enp0s8`.

**File Configuration (`/etc/netplan/00-installer-config.yaml`)**:
```yaml
network:
  version: 2
  ethernets:
    enp0s3:
      dhcp4: false
    enp0s8:
      match:
        macaddress: 08:00:27:1a:c8:99
      set-name: enp0s8
      addresses:
        - 10.0.100.10/24
      routes:
        - to: default
          via: 10.0.100.1
      nameservers:
        addresses:
          - 1.1.1.1
          - 8.8.8.8
```

Netplan settings were applied using:
```bash
sudo netplan apply
ip a
```

### 2.3 Timezone & Clock Synchronization
To ensure log correlation and prevent timestamp misalignments when analyzing security events alongside perimeter firewall logs, the system clock was synchronized to Eastern Time:
```bash
sudo timedatectl set-timezone America/New_York
timedatectl status
```

### 2.4 Swap Space Allocation (4GB)
To guard against Out-Of-Memory (OOM) kernel panics during memory-intensive log parsing or heavy SPL search execution, a 4GB swap file was allocated:
```bash
sudo fallocate -l 4G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile

# Make swap persistent across reboots
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
```

### 2.5 Kernel Tuning & File Limits Configuration
Because Splunk Enterprise can be very resource intensive under specific circumstances, system limits were increased and kernel parameters were tuned to prevent resource exhaustion.

1. **Increased File Descriptors & Process Limits (`/etc/security/limits.conf`)**:
   ```ini
   splunk           hard    nofile          64000
   splunk           soft    nofile          64000
   splunk           hard    nproc           20480
   splunk           soft    nproc           20480
   splunk           hard    fsize           unlimited
   splunk           soft    fsize           unlimited
   ```

2. **Kernel Parameters (`/etc/sysctl.conf`)**:
   ```ini
   vm.max_map_count = 262144
   net.core.somaxconn = 1024
   ```
   The sysctl configuration was reloaded using:
   ```bash
   sudo sysctl -p
   ```

### 2.6 Uncomplicated Firewall (UFW) Hardening
Host-based firewall rules were configured to add another layer of security, strictly allowing only the traffic necessary for the server to perform its work:
```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp          # SSH Access
sudo ufw allow 8000/tcp        # Splunk Web UI
sudo ufw allow 5140/udp        # OPNsense Remote Syslog Ingestion
sudo ufw allow 9997/tcp        # Universal Forwarder Receiving Port
sudo ufw enable
sudo ufw status verbose        # Check
```

---

## 3. Dedicated Service User & Splunk Enterprise Installation

### 3.1 Downloading the Splunk Enterprise Package
The Splunk Enterprise Linux installer archive (`.tgz`) was downloaded from the official Splunk Portal directly into the `/tmp` directory:
```bash
# This URL will change depending on the version details
cd /tmp
wget -O splunk-10.4.0-linux-x86_64.tgz "https://download.splunk.com/products/splunk/releases/10.4.0/linux/splunk-10.4.0-linux-x86_64.tgz"
```

### 3.2 Non-Root Service Account & Extraction
To keep the infrastructure aligned with least-privilege security principles, a dedicated system user (`splunk`) was created to run Splunk Enterprise without superuser privileges:
```bash
# Create dedicated splunk system group and user
sudo addgroup --system splunk
sudo adduser --system --ingroup splunk --disabled-password splunk

# Extract installer archive to /opt
sudo tar -xvzf /tmp/splunk-10.4.0-linux-x86_64.tgz -C /opt

# Transfer directory ownership to splunk user
sudo chown -R splunk:splunk /opt/splunk
```

### 3.3 Systemd Integration & Boot Persistence
Systemd unit file generation was enabled under the unprivileged service user to ensure Splunk initializes automatically upon server boot:
```bash
sudo /opt/splunk/bin/splunk enable boot-start -user splunk --accept-license
sudo systemctl status splunk
```

---

## 4. Index Design & Data Input Configuration

### 4.1 Dedicated Index Creation (`opnsense`)
A dedicated `opnsense` index was created to optimize search performance and isolate network perimeter telemetry for a cleaner work environment.
1. In Splunk Web (`https://10.0.100.10:8000`), administrators navigated to **Settings** > **Indexes**.
2. A new event index named `opnsense` was created and saved.

> Note: Splunk Web uses HTTP by default. Enabling HTTPS (**Settings > Server settings > General settings > Enable SSL**) is recommended.

### 4.2 UDP Syslog Listener (`5140`) for OPNsense
To capture syslog streams emitted by the OPNsense firewall, a UDP data input was configured via the Splunk Web interface.
1. Navigated to **Settings** > **Data Inputs** > **UDP**.
2. Created a new UDP input with the following specifications:
   * **Port:** `5140`
   * **Source type:** `opnsense`
   * **Host:** `IP`
   * **Index:** `opnsense`

The input uses the add-on's base sourcetype `opnsense`. `TA-opnsense` then inspects each event and re-tags it (for example `opnsense:filterlog` or `opnsense:suricata:json`).

### 4.3 TCP Receiver Port (`9997`) Groundwork
To prepare the SIEM for endpoint telemetry onboarding via the Splunk Universal Forwarder, receiving port `9997` was enabled.
1. Navigated to **Settings** > **Forwarding and receiving**.
2. Under **Receive data**, clicked **Add new**.
3. Set the receiving port to `9997` and verified that its status showed as **Enabled**.

### 4.4 Endpoint Indexes (`win_logs`, `sysmon`)
For the Windows endpoint onboarded in Module 3, two more event indexes were created under **Settings** > **Indexes**:
* `win_logs`: Windows Security events
* `sysmon`: Sysmon operational events

Separate indexes allow different access control and retention for each data source and keep searches fast. Module 5 adds a `wazuh` index.

---

## 5. Splunk Add-on for OPNsense (`TA-opnsense`) Installation & Parsing Rationale

### 5.1 Architecture & Design Rationale
Raw OPNsense logs arrive over UDP as comma-separated BSD syslog strings. Without specialized parsing, Splunk treats these logs as unformatted text blocks, which could make analysis difficult without writing complex search-time regex extractions.

To solve this, the **Splunk Add-on for OPNsense** (`TA-opnsense`) was installed. Installing this Add-on provides the following benefits:
* **Automatic Field Extraction:** Automatically parses raw comma-separated `filterlog` entries into key-value pairs (such as `action`, `src_ip`, `dest_ip`, `src_port`, `dest_port`, `protocol` and `interface`)
* **CIM Compliance:** Normalizes extractions into the Splunk Common Information Model (CIM) Network Traffic datamodel, enabling integration with pre-built dashboards, correlation searches and Enterprise Security
* **Sourcetype Management:** Maps firewall events cleanly to the `opnsense:filterlog` sourcetype

### 5.2 Add-on Installation & Configuration Process
1. **Downloading / Installing the TA:**
   * The add-on package (`.tgz`) was downloaded and installed in Splunk Web via **Apps** > **Manage Apps**.
   * The add-on's sharing was set to **Global** (**Apps** > **Manage Apps** > **Permissions**) so its extractions apply in every app.
   * The **OPNsense App for Splunk**, which provides the dashboards, was also installed. The add-on provides only parsing and normalization.
2. **Restarting `splunkd`:**
   * To ensure the new field extractions, `props.conf` and `transforms.conf` took effect across the parsing pipeline, the Splunk daemon was restarted:
     ```bash
     sudo /opt/splunk/bin/splunk restart
     ```

---

## 6. OPNsense Remote Syslog Forwarding Integration

### 6.1 Remote Logging Setup in OPNsense Web GUI
With Splunk listening on UDP 5140 and parsing incoming events via the OPNsense TA, the firewall was configured to stream its logs.
1. Logged into the OPNsense Web GUI (`https://10.0.100.1`).
2. Navigated to **System** > **Settings** > **Logging / Targets**.
3. Created a new target entry with the following parameters:
   * **Transport**: `UDP(4)`
   * **Applications**: `Select All`
   * **Hostname**: `10.0.100.10`
   * **Port**: `5140`
4. Saved and applied the configuration.

---

## 7. Verification & Pipeline Testing

To ensure end-to-end data flow and verify that incoming telemetry was properly parsed, standard diagnostic and verification steps were performed.

### 7.1 UDP Port Connectivity & Packet Capture
1. **Socket Binding Verification:**
   Confirmed `splunkd` was actively listening on UDP port 5140:
   ```bash
   sudo ss -ulnp | grep 5140
   ```
2. **Zero-I/O Connectivity Check:**
   Checked remote port reachability using netcat:
   ```bash
   nc -zv -u 10.0.100.10 5140
   ```
3. **Live Packet Capture:**
   Ran `tcpdump` on the Ubuntu server to confirm raw UDP packets were arriving from OPNsense (`10.0.100.1`):
   ```bash
   sudo tcpdump -i any udp port 5140 -nn -c 5
   ```

### 7.2 Generating Real Firewall Traffic
Traffic was generated across the firewall (such as pinging an external address and browsing from a lab host) and checked in Splunk.

### 7.3 Splunk Search & Parsing Verification
Opened Splunk Web (`https://10.0.100.10:8000`) and ran the following query in Search & Reporting:
```spl
index=opnsense
```
**Results:** Confirmed that live firewall events were populating the `opnsense` index with fields extracted by `TA-opnsense` (`action`, `src_ip`, `dest_ip`, `dest_port`).

---

## 8. Summary

| Component | Configuration Parameter | Operational Status |
| :--- | :--- | :--- |
| **Splunk IP** | `10.0.100.10` (Static) | Active & Bound |
| **VirtualBox NICs** | `enp0s3` (NAT), `enp0s8` (`10.0.100.0/24`) | Active |
| **System Tuning** | 4GB Swap, `limits.conf` (64k nofile), `sysctl` | Applied |
| **Service Account** | `splunk` user (Non-root) | Systemd Boot-Start Enabled |
| **Index & Technology Add-on** | `opnsense` index, `TA-opnsense` installed | Active & Extracting CIM Fields |
| **Endpoint Indexes** | `win_logs`, `sysmon` | Created (used in Module 3) |
| **Syslog Listener** | `UDP:5140` (`sourcetype=opnsense`, re-tagged by `TA-opnsense`) | Receiving & Parsing Firewall Logs |
| **Forwarder Listener** | `TCP:9997` | Active (Prepped for Future Sources) |
| **UFW Rules** | Ports `22`, `8000`, `5140`, `9997` allowed | Active |

![Splunk Test Log](./Assets/Splunk1.png)