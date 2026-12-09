# Module 3: Windows Endpoint Provisioning, Sysmon & Universal Forwarder Configuration

## 1. Executive Summary & Core Objectives

This module focuses on provisioning and onboarding a Windows 11 Enterprise endpoint (`10.0.50.100`) within the DMZ network segment of the SOC lab environment.

To achieve enterprise-grade visibility and detect advanced adversary techniques, default Windows logging would be insufficient. This phase involved:
* Provisioning a Windows 11 Enterprise virtual machine in VirtualBox within the DMZ subnet (`10.0.50.0/24`)
* Configuring advanced local Windows audit policies to capture critical security events, including command-line execution and PowerShell script block logging
* Deploying Sysmon (System Monitor) configured with the industry-standard **SwiftOnSecurity** XML template to capture richer host telemetry
* Installing and configuring the **Splunk Universal Forwarder (UF)** to stream structured event logs and Sysmon telemetry over TCP `9997` to the central Splunk SIEM indexer (`10.0.100.10`)
* Validating end-to-end endpoint telemetry ingestion and searchability within Splunk Enterprise

---

## 2. Windows 11 Enterprise Provisioning & Network Configuration

### 2.1 VirtualBox Hardware & Network Architecture
The Windows endpoint was deployed onto an isolated virtual machine (`Windows-Endpoint`) configured to simulate a corporate user workstation situated inside the DMZ perimeter zone.

* **Resource Allocation**: 4 vCPUs, 6 GB RAM, 60 GB Virtual Disk (Dynamic Allocation)
* **Network Topology**:
  * **Adapter 1**: Internal Network / DMZ Bridge (`vbr1` / `10.0.50.0/24`)

### 2.2 Static IP & Gateway Configuration
To ensure reliable telemetry forwarding and prevent IP disruptions across network state changes, a static IPv4 configuration was assigned:
* **IP Address**: `10.0.50.100`
* **Subnet Mask**: `255.255.255.0` (`/24`)
* **Default Gateway**: `10.0.50.1` (OPNsense DMZ Interface)
* **DNS Servers**: `1.1.1.1`, `8.8.8.8`

---

## 3. Advanced Windows Audit Policy Configuration

Default Windows Security Event Log policies omit critical forensic data such as process command-line arguments and script execution blocks. To capture high-fidelity adversary indicators, advanced audit policies were configured via Local Group Policy (`secpol.msc`).

### 3.1 Targeted Audit Categories
1. **Detailed Tracking > Audit Process Creation (Event ID 4688):** Enabled inclusion of command-line arguments in process creation events to detect hidden execution or payload staging. (Command-line capture also requires **Administrative Templates > System > Audit Process Creation > Include command line in process creation events**.)
2. **Account Logon / Logon (Event IDs 4624, 4625, 4634):** Enabled success and failure auditing for logon sessions.
3. **DS Access / Object Access / Policy Change:** Configured baseline tracking for privilege usage and security policy modifications.
4. **PowerShell Script Block Logging (Event ID 4104):** Enabled via Group Policy (`Administrative Templates > Windows Components > Windows PowerShell`) to capture full script blocks executed in memory, mitigating fileless PowerShell attacks.
5. **Account Management > User Account Management (Event IDs 4720, 4726, 4738 and related):** Enabled success and failure auditing so that account creation, deletion and changes are logged.

The effective policy was verified with:
```powershell
auditpol /get /category:*
auditpol /get /subcategory:"User Account Management"
```

---

## 4. Sysmon (System Monitor) Installation & SwiftOnSecurity Configuration

### 4.1 Architecture & Design Rationale
While native Windows event logs track high-level administrative and logon states, they lack deep kernel-level visibility into process injection, network connections, raw disk reads and driver loads.

To bridge this gap, **Microsoft Sysmon (System Monitor)** was deployed. Rather than using default logging, which generates massive noise and resource consumption, the hardened **SwiftOnSecurity** configuration template was integrated. This ruleset cleans the data streams while prioritizing high-value adversary indicators (such as PsExec execution, reflective DLL injection and unexpected network connections from unsigned binaries), which are helpful details when mapping to MITRE ATT&CK.

### 4.2 Deployment Procedure
To deploy and register Sysmon with the hardened ruleset, the following steps were performed:
* Placed the Sysinternals Sysmon binaries into `C:\Program Files\Sysmon`
* Placed the SwiftOnSecurity configuration file (`sysmonconfig-export.xml`) in the working directory
* Installed and registered Sysmon from an elevated PowerShell prompt using the command below:
```powershell
.\Sysmon64.exe -i sysmonconfig-export.xml -accepteula
```
* Verified successful service startup and operational status using `Get-Service Sysmon64`

---

## 5. Splunk Universal Forwarder (UF) Deployment & Telemetry Routing

### 5.1 Universal Forwarder Installation
The **Splunk Universal Forwarder** MSI package was installed onto the Windows 11 endpoint, specifying the central indexer address during setup:
* **Deployment Server:** None (Standalone lab configuration)
* **Receiving Indexer:** `10.0.100.10:9997`

### 5.2 Configuring `outputs.conf`
To ensure reliable TCP forwarding over port `9997` to the Ubuntu Splunk indexer (the traffic is not encrypted in this lab, and TLS can be enabled for production), `C:\Program Files\SplunkUniversalForwarder\etc\system\local\outputs.conf` was configured:
```ini
[tcpout]
defaultGroup = primary_indexers

[tcpout:primary_indexers]
server = 10.0.100.10:9997
```

### 5.3 Configuring `inputs.conf` for Log Collection
`C:\Program Files\SplunkUniversalForwarder\etc\system\local\inputs.conf` was configured to target key Windows channels and Sysmon operational logs:
```ini
[default]
host = Win11-Endpoint

[WinEventLog://Security]
disabled = 0
renderXml = true
source = XmlWinEventLog:Security
index = win_logs

[WinEventLog://Microsoft-Windows-Sysmon/Operational]
disabled = 0
renderXml = true
source = XmlWinEventLog:Microsoft-Windows-Sysmon/Operational
index = sysmon
```

**Note:** Two add-ons were installed on the Splunk instance, the **Splunk Add-on for Sysmon** and the **Splunk Add-on for Microsoft Windows**, with sharing set to **Global**. They parse the XML events and extract fields such as `Image`, `CommandLine`, `ParentImage` and `User`. The add-ons key their extractions on the event **source**, so the `source` lines above must match exactly, including capitalization (`XmlWinEventLog:...`). With a different `source`, the events are indexed but no fields are extracted.

After finalizing configuration changes, the forwarder service was restarted to apply the pipeline:
```powershell
& "C:\Program Files\SplunkUniversalForwarder\bin\splunk.exe" restart
```

---

## 6. End-to-End Pipeline & Telemetry Verification

To ensure the data was successfully flowing through the network and indexing on the central SIEM, end-to-end checks were performed:

### 6.1 Forwarder Service & Network Check
1. Verified running forwarder service state:
   ```powershell
   Get-Service SplunkForwarder
   ```
2. Verified active TCP connection from the Windows endpoint (`10.0.50.100`) to the Splunk Indexer (`10.0.100.10:9997`):
   ```powershell
   Test-NetConnection -ComputerName 10.0.100.10 -Port 9997
   ```

### 6.2 Splunk Search & Ingestion Validation
The pipeline was validated by generating an event through the Windows endpoint PowerShell terminal:

```powershell
powershell.exe -Command "Write-Host 'THIS IS A TEST FOR SPLUNK'; Start-Sleep -s 1"
```

1. Opened Splunk Web (`https://10.0.100.10:8000`), navigated to **Search & Reporting**, and executed a query to find the event in the `win_logs` index, which is the one coming from Windows logs:
   ```spl
   index=win_logs CommandLine="*THIS IS A TEST FOR SPLUNK*"
   ```

   ![win_logs query](./Assets/win2.png)

2. To confirm the `sysmon` pipeline, a similar query was executed pointed toward its index:
   ```spl
   index=sysmon CommandLine="*THIS IS A TEST FOR SPLUNK*"
   ```

   ![sysmon query](./Assets/win1.png)

**Results:** Confirmed real-time ingestion, parsing and field extraction of Windows Security and Sysmon event logs.

### 6.3 Noise Reduction (Splunk's Own Processes)

After onboarding, a large share of the process-creation telemetry came from the Splunk Universal Forwarder itself (for example, `splunk-powershell.exe` and `splunk-regmon.exe` spawned by `splunkd.exe`). To prevent these benign helper processes from flooding Sysmon Event ID 1 (`ProcessCreate`) logs, an exclusion rule was added inside the `<EventFiltering>` section of the Sysmon configuration:

```xml
<RuleGroup groupRelation="or" name="Splunk noise">
  <ProcessCreate onmatch="exclude">
    <ParentImage condition="begin with">C:\Program Files\SplunkUniversalForwarder\bin\</ParentImage>
  </ProcessCreate>
</RuleGroup>
```

The updated configuration is applied with `sysmon64.exe -c <config-file>`. Excluding by the full installation path, rather than the executable name alone, prevents a malicious binary from masquerading under a Splunk filename to evade logging. In a production environment where raw telemetry must be preserved for forensic completeness, this noise can be filtered at search time instead (such as `NOT ParentImage="C:\Program Files\SplunkUniversalForwarder\bin\*"`), whereas endpoint-level filtering was used here to conserve lab storage and indexing volume.

---

## 7. Summary

| Component | Configuration Parameter | Operational Status |
| :--- | :--- | :--- |
| **Endpoint Host IP** | `10.0.50.100` (Static DMZ) | Active |
| **Advanced Auditing** | Process Creation (4688 w/ CLI), PowerShell (4104), Account Management (4720/4726) | Enabled |
| **Sysmon** | Sysmon v15+ w/ SwiftOnSecurity XML (endpoint telemetry) | Active & Monitoring |
| **Forwarder Agent** | Splunk Universal Forwarder (plain TCP) | Forwarding via TCP `9997` |
| **Target Indexes** | `win_logs` (Security) and `sysmon` on `10.0.100.10` | Receiving & Indexing Telemetry |
| **Splunk Add-ons** | Add-on for Sysmon, Add-on for Microsoft Windows (Global) | Extracting fields |