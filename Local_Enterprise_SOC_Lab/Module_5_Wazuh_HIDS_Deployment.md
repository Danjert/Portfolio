# Module 5: Wazuh HIDS Deployment & Splunk Integration

## 1. Executive Summary & Core Objectives

Modules 1 to 4 built the network segmentation, the SIEM, the Windows endpoint telemetry and the network IDS. In this module, a **host-based detection layer** was added with Wazuh, and its alerts were connected to Splunk so that every detection source can be investigated from one place.

This phase involved:

- Deploying the Wazuh server stack (manager, indexer and dashboard) on the existing Ubuntu server (`10.0.100.10`)
- Opening only the ports Wazuh needs, on the host firewall (UFW) and on the OPNsense DMZ interface
- Enrolling the Windows 11 endpoint (`10.0.50.100`) as a Wazuh agent
- Tuning the agent's Windows event collection to remove noisy, low-value events
- Forwarding Wazuh alerts into Splunk (`index=wazuh`) and installing the **Wazuh SOC Investigation** app for dashboards
- Validating the whole chain with a failed-logon test and an Atomic Red Team test (MITRE ATT&CK T1136.001)
- Writing a custom Wazuh rule so the tested technique maps to the correct MITRE ID

---

## 2. Design Rationale

### 2.1 Why Wazuh next to Suricata and Sysmon

Each tool sees a different layer, and none of them is enough alone:

| Layer | Tool | What it detects |
| :-- | :-- | :-- |
| Network | Suricata (Module 4) | Signature matches on traffic crossing the firewall |
| Endpoint telemetry | Sysmon + Windows Security logs (Module 3) | Raw process, network and logon events (no detection logic by itself) |
| Host detection | Wazuh (this module) | Rules and decoders applied to host logs, file and registry integrity, configuration assessment |
| Aggregation | Splunk (Module 2) | Central search, dashboards, correlation and alerting |

Wazuh is used here as the **host-based intrusion detection (HIDS/XDR) layer**. It is not a full commercial EDR, since it has no behavioral prevention engine of its own and only limited active response.

### 2.2 Design principle: tools detect, the SIEM aggregates

Wazuh raises its own alerts using its ruleset. Splunk ingests those alerts as events and adds correlation and its own alerting on top. Tuning of a noisy Wazuh rule is done in Wazuh, not hidden in Splunk. That keeps the pipeline clean from the source while keeping important raw events.

### 2.3 Telemetry pipeline

``` mermaid
flowchart TB
  subgraph WIN["Windows 11 10.0.50.100"]
    WAZ_AGT["Wazuh agent"]
    SPL_UF["Splunk UF"]
  end

  subgraph SRV["Ubuntu server 10.0.100.10"]
    WAZ_MGR["Wazuh manager"]
    ALERTS["Alerts Location:<br/>/var/ossec/logs/alerts/alerts.json"]
    SPL_MON["Via Splunk file monitor"]
    SPL_IDX["Index=<br/> sysmon / win_logs / wazuh"]

    WAZ_MGR --> ALERTS
    ALERTS --> SPL_MON
    SPL_MON --> SPL_IDX
  end

  WAZ_AGT -- "TCP 1514/1515" --> WAZ_MGR
  SPL_UF -- "TCP 9997" --> SPL_IDX
```

---

## 3. Prerequisites & Sizing

| Item | Value |
| :-- | :-- |
| Server | Ubuntu Server VM `10.0.100.10` (shared with Splunk Enterprise) |
| Wazuh version | `4.14.10` |
| RAM | The Wazuh indexer and Splunk both use significant memory. The VM was raised from 8 GB to 10 GB |
| Kernel parameter | `vm.max_map_count = 262144`, already set in Module 2 (section 2.5). This value is also required by the Wazuh indexer |
| Agent | Windows 11 Enterprise endpoint `10.0.50.100` |

Sharing one VM between two heavy applications is a lab shortcut. In production, the SIEM and Wazuh stack run on dedicated servers with their own hardening controls.

---

## 4. Wazuh Server Deployment

### 4.1 Installation (all-in-one)

Wazuh's assisted installer was used, which deploys the manager, indexer and dashboard on a single node:

```bash
curl -sO https://packages.wazuh.com/4.x/wazuh-install.sh
sudo bash ./wazuh-install.sh -a
```

The installer prints the admin credentials at the end.

### 4.2 Verifying the services

```bash
sudo systemctl status wazuh-manager wazuh-indexer wazuh-dashboard
```

The dashboard was then opened at `https://10.0.100.10` from the management network, confirming the login page and the overview loaded.

![Wazuh Dashboard](./Assets/Wazuh1.png)

### 4.3 Host firewall (UFW)

Only the ports required for agents and the dashboard were opened, scoped to the networks that need them:

```bash
sudo ufw allow from 10.0.50.0/24 to any port 1514,1515 proto tcp comment "Agent events and enrollment (DMZ)"
sudo ufw allow from 10.0.100.0/24 to any port 443 proto tcp comment "Wazuh dashboard (management only)"
sudo ufw status verbose
```

The Wazuh API port (`55000`) stays closed to the network, since only the local dashboard needs it.

### 4.4 OPNsense DMZ rule

The DMZ ruleset from Module 1 blocks everything except specific services, so agent traffic needs its own pass rule. It must be placed **before** the DMZ-to-LAN block rule, because OPNsense applies the first matching rule:

| Action | Source | Destination | Port | Description |
| :-- | :-- | :-- | :-- | :-- |
| **Pass** | DMZ network (`10.0.50.0/24`) | `10.0.100.10` | TCP `1514`, `1515` | Allow Wazuh agent to manager |

---

## 5. Windows Agent Deployment

From an elevated PowerShell prompt on the endpoint:

```powershell
Invoke-WebRequest -Uri https://packages.wazuh.com/4.14/windows/wazuh-agent-4.14.10-1.msi -OutFile $env:TEMP\wazuh-agent.msi
msiexec.exe /i $env:TEMP\wazuh-agent.msi /q WAZUH_MANAGER='10.0.100.10' WAZUH_AGENT_NAME='Win11Endpoint'
NET START WazuhSvc
```

The agent enrolled automatically using port `1515`. Confirmation was made in the dashboard under **Agents**, where `Win11Endpoint` showed as **Active**, and on the server with:

```bash
sudo /var/ossec/bin/agent_control -l
```

![Enrolled Agent](./Assets/Wazuh2.png)

---

## 6. Agent Configuration & Noise Reduction

### 6.1 Why filter at the agent

A default Windows agent sends a large number of repetitive events that never become useful alerts (for example the Windows Filtering Platform and Software Protection events). Filtering them at the source reduces network, disk and index load.

`C:\Program Files (x86)\ossec-agent\ossec.conf` was edited using XPath queries inside each `<localfile>` block:

```xml
<localfile>
  <location>Application</location>
  <log_format>eventchannel</log_format>
  <query>Event/System[EventID != 16384 and Provider[@Name != 'Windows Error Reporting']]</query>
</localfile>

<localfile>
  <location>Security</location>
  <log_format>eventchannel</log_format>
  <query>Event/System[EventID != 5145 and EventID != 5156 and EventID != 5447 and EventID != 4656 and EventID != 4658 and EventID != 4663 and EventID != 4660 and EventID != 4670 and EventID != 4690 and EventID != 4703 and EventID != 4907 and EventID != 5152 and EventID != 5157]</query>
</localfile>

<localfile>
  <location>System</location>
  <log_format>eventchannel</log_format>
</localfile>
```

The agent service was restarted to apply the change:

```powershell
Restart-Service -Name WazuhSvc
```

### 6.2 Optional: Sysmon in Wazuh

To send Sysmon events to Wazuh in addition to Splunk, this configuration block was added and the agent was restarted:

```xml
<localfile>
  <location>Microsoft-Windows-Sysmon/Operational</location>
  <log_format>eventchannel</log_format>
</localfile>
```

---

## 7. Wazuh to Splunk Integration

### 7.1 Design choice

Because Wazuh and Splunk run on the **same server**, Splunk Enterprise reads Wazuh's alert file directly. A Universal Forwarder is not needed.

### 7.2 Splunk index and sourcetype

In Splunk Web:

1. **Settings > Indexes > New Index**: name `wazuh`.
2. **Settings > Source types > New Source Type**: name `wazuh:alerts`, with these settings:

| Setting | Value |
| :-- | :-- |
| Event breaks | Every line |
| Timestamp prefix | `"timestamp":"` |
| Timestamp format | `%Y-%m-%dT%H:%M:%S.%3N%z` |
| `KV_MODE` | `json` |
| `TRUNCATE` | `0` |

`KV_MODE = json` matters because the dashboards depend on fields such as `rule.id`, `rule.level` and `agent.name`.

### 7.3 File permissions

`alerts.json` is owned by `wazuh:wazuh` with mode `640`, so the `splunk` service user needs group access:

```bash
sudo usermod -aG wazuh splunk
sudo -u splunk head -c 200 /var/ossec/logs/alerts/alerts.json    # must print JSON
sudo /opt/splunk/bin/splunk restart                              # group membership applies on restart
```

### 7.4 File monitor input

**Settings > Data inputs > Files & directories > New**:

```ini
[monitor:///var/ossec/logs/alerts/alerts.json]
index = wazuh
sourcetype = wazuh:alerts
```

### 7.5 Verification

```spl
index=wazuh earliest=-15m
| eval lag=_indextime-_time
| stats count avg(lag) by rule.id rule.description agent.name
```

Fields were extracted and the event timestamps matched the JSON timestamp.

![Wazuh Alerts](./Assets/Wazuh3.png)

### 7.6 Wazuh SOC Investigation app

The community **Wazuh SOC Investigation** app was installed. It does not collect data, it only provides dashboards (overview, authentication, MITRE ATT&CK mapping, host investigation, incident timeline and alert triage) over `index=wazuh`. It is a small, recently released app, so it was used in the lab only. Its Search Scope dashboard defaults to `index=wazuh`, which matches this setup.

![Wazuh SOC Investigation Dashboard](./Assets/Wazuh4.png)

---

## 8. Validation & Testing

### 8.1 Failed logon test

From an elevated prompt on the endpoint, a failed network logon was generated:

```powershell
net use \\localhost\IPC$ /user:fakeuser wrongpassword
```

Wazuh decoded the Security event 4625 (`targetUserName: fakeuser`, `logonType: 3`, `status: 0xc0000064`), confirming agent, manager and decoder were working.

### 8.2 Atomic Red Team: T1136.001 (Create Account: Local Account)

Test `T1136.001-4` creates a local user from a command prompt. It was run on the lab VM, then the account was removed with the test's cleanup:

```powershell
Invoke-AtomicTest T1136.001 -TestNumbers 4
Invoke-AtomicTest T1136.001 -TestNumbers 4 -Cleanup
```

Result in Wazuh (and in Splunk through `index=wazuh`), for the test account `T1136.001_CMD`:

| Wazuh rule | Level | Description |
| :-- | :-- | :-- |
| 60109 (two alerts) | 8 | User account enabled or created |
| 60110 | 8 | User account changed |
| 60111 | 8 | User account disabled or deleted (cleanup) |

```spl
index=wazuh agent.name=Win11Endpoint rule.id IN (60109,60110,60111)
| table _time rule.id rule.level rule.description data.win.eventdata.targetUserName
```

![T1136.001_CMD Test](./Assets/Wazuh5.png)

### 8.3 MITRE mapping gap

The built-in rules map these events to T1098 (Account Manipulation) and T1531 (Account Access Removal). T1136.001 did not appear on the MITRE dashboard. The next section closes that gap.

---

## 9. Custom Detection Rule

Added under **Server management > Rules > Manage rules files > `local_rules.xml`**:

```xml
<group name="local,windows,attack,">
  <rule id="100200" level="8">
    <if_sid>60109</if_sid>
    <field name="win.system.eventID">^4720$</field>
    <description>Local user account created: $(win.eventdata.targetUserName)</description>
    <mitre>
      <id>T1136.001</id>
    </mitre>
    <group>account_created,persistence,</group>
  </rule>
</group>
```

**How it works:** it is a child of the built-in account-created rule, it matches only event 4720 (so it alerts once per creation), it is set above the built-in level, and it carries the T1136.001 tag so the technique appears on the MITRE dashboard.

**Evaluation**: re-running the atomic test produces rule `100200` in Wazuh and in `index=wazuh`, and T1136.001 appears under Persistence in the Splunk app.

![T1136.001_CMD Wazuh](./Assets/Wazuh6.png)

```spl
index=wazuh agent.name=Win11Endpoint rule.id IN (60109,60110,60111,100200)
| table _time rule.id rule.level rule.description data.win.eventdata.targetUserName
```

![T1136.001_CMD Splunk](./Assets/Wazuh7.png)

---

## 10. Troubleshooting Log

| Problem | Cause | Fix |
| :-- | :-- | :-- |
| Account creation produced no events anywhere | `User Account Management` auditing was disabled | Enabled auditing with `auditpol` |
| A noisy event kept arriving after filtering | Two `<query>` lines in one `<localfile>` | Combined into one query using `and` |
| Universal Forwarder install failed on the server | UF installed on the same host as Splunk Enterprise (port `8089` conflict) | Removed it and used a direct file monitor |
| Splunk could not read `alerts.json` | File restricted to the `wazuh` group | Added the `splunk` user to the `wazuh` group and restarted |
| Dashboards showed no data at first | Sourcetype missing `KV_MODE = json` | Added it to `wazuh:alerts` |
| Test event did not appear in the Wazuh dashboard | Wazuh only shows events that match a rule | Used tests that match built-in rules, and temporarily enabled `logall_json` to inspect raw archives |

---

## 11. Summary

| Component | Configuration Parameter | Operational Status |
| :-- | :-- | :-- |
| **Wazuh Server** | Manager, indexer and dashboard on `10.0.100.10` | Active |
| **Agent** | `Win11Endpoint` (`10.0.50.100`) | Active, enrolled |
| **Agent Ports** | TCP `1514`, `1515` (UFW and OPNsense DMZ rule) | Allowed |
| **Noise Filtering** | XPath queries on Application and Security channels | Applied |
| **Audit Policy** | User Account Management (Success, Failure) | Enabled |
| **Splunk Integration** | File monitor on `alerts.json`, `index=wazuh`, `sourcetype=wazuh:alerts` | Indexing and extracting JSON fields |
| **Dashboards** | Wazuh SOC Investigation app | Populated |
| **Custom Rule** | `100200` (T1136.001) | Active |

---

## 12. Limitations

- The Wazuh stack shares a VM with Splunk, which is acceptable for a lab but not for production
- Wazuh's registry integrity monitoring is noisy by default and dominates the MITRE dashboard counts. Tuning it is a follow-up task