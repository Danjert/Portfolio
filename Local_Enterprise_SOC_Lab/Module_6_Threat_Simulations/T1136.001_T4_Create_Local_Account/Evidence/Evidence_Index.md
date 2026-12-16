# Evidence Index: T1136.001 - Create_Local_Account

**Atomic test:** Test #4 | **Tier:** A | **Date:** 2026-12-10

Files are named: `<tool>_<what>_<YYYYMMDD-HHMMSS>.png`.

| File | Source tool | Time (EST) | What it shows | Expected item it supports | Sanitized |
| :--- | :--- | :--- | :--- | :--- | :--- |
| [Sysmon_EventID1_20261210-103125](./Screenshots/Sysmon_EventID1_20261210-103125.png) | Sysmon | 10:31:25 | Captured EventID 1 by Sysmon on the Windows 11 VM during the T1136.001 Test 4 simulation | Sysmon `Event ID 1` process creation for `net user /add` `"T1136.001_CMD"` (`T1136.001 Test 4`; R-01 / R-19) | N/A |
| [Sysmon_EventID255_20261210-103125](./Screenshots/Sysmon_EventID255_20261210-103125.png) | Sysmon | 8:44:10 | Sysmon operational queue drop or driver error events observed during troubleshooting | Risk R-09 / R-19 - Sysmon queue saturation and filter verification evidence | N/A |
| [PowerShell_Summary.json_20261210-103125](./Raw_events/PowerShell_Summary.json_20261210-103125.json) | PowerShell Script(Invoke_Simulation.ps1) | 10:31:25 | Metadata of the simulation in .json format | Execution metadata and exact EST/epoch time window (10:31:25 to 10:33:02 EST) used to scope SIEM log searches for `T1136.001 Test 4` | N/A |
| [PowerShell_test-details_20261210-103125](./Raw_events/PowerShell_test-details_20261210-103125.txt) | PowerShell Script(Invoke_Simulation.ps1) | 10:31:25 | Details of the T1136.001 Test 4 | Atomic Red Team `T1136.001 Test 4` specification, attack command (`net user /add "T1136.001_CMD"`) and cleanup command (`net user /del`) | N/A |
| [PowerShell_transcript_20261210-103125](./Raw_events/PowerShell_transcript_20261210-103125.txt) | PowerShell Script(Invoke_Simulation.ps1) | 10:31:25 | Transcript of the PowerShell console during the simulation | Full operator execution log confirming prerequisite verification, successful command exit (`Exit code: 0`) and account cleanup completion (R-15) | N/A |
| [Splunk Sysmon SPL Export](./Raw_events/Splunk_Sysmon-SPL_20261210-103125.csv) | Splunk | 10:31:25-10:33:02 | Results of the Splunk query for Sysmon events | `12` `EventCode=1` process events (`HOSTNAME.EXE`, `whoami.exe`, `cmd.exe`, `net.exe`, `net1.exe`) across account creation and cleanup on `WIN11ENDPOINT` | N/A |
| [Splunk Sysmon SPL Screenshot](./Screenshots/Splunk_Sysmon-SPL-SC_20261210-103125.png) | Splunk | 10:31:25-10:33:02 | Screenshot of the Splunk query for Sysmon events | `12` `EventCode=1` process events (`HOSTNAME.EXE`, `whoami.exe`, `cmd.exe`, `net.exe`, `net1.exe`) across account creation and cleanup on `WIN11ENDPOINT` | N/A |
| [Splunk Windows Security SPL Export](./Raw_events/Splunk_Windows-SPL_20261210-103125.csv) | Splunk | 10:31:25-10:33:02 | Results of the Splunk query for Windows Security events | `21` events including `4688`, `4720` (account created), `4722`, `4724`, `4738`, `4798` and `4726` (account deleted) for `T1136.001_CMD` | N/A |
| [Splunk Windows Security SPL Screenshot](./Screenshots/Splunk_Windows-SPL-SC_20261210-103125.png) | Splunk | 10:31:25-10:33:02 | Screenshot of the Splunk query for Windows Security events | `21` events including `4688`, `4720` (account created), `4722`, `4724`, `4738`, `4798` and `4726` (account deleted) for `T1136.001_CMD` | N/A |
| [Splunk Wazuh SPL Export](./Raw_events/Splunk_Wazuh-SPL_20261210-103125.csv) | Splunk | 10:31:25-10:33:02 | Results of the Splunk query for Wazuh events | `9` alerts on `Win11Endpoint`, including `60109`/`60110` (lvl 8), `92040` (`net1.exe` user creation, lvl 12) and `60111` (cleanup, lvl 8) | N/A |
| [Splunk Wazuh SPL Screenshot](./Screenshots/Splunk_Wazuh-SPL-SC_20261210-103125.png) | Splunk | 10:31:25-10:33:02 | Screenshot of the Splunk query for Wazuh events | `9` alerts on `Win11Endpoint`, including `60109`/`60110` (lvl 8), `92040` (`net1.exe` user creation, lvl 12) and `60111` (cleanup, lvl 8) | N/A |
| [Splunk Triggered Alert Screenshot](./Screenshots/Splunk_Triggered-Alert_20261216-105256.png) | Splunk | 10:52:55 (2026-12-16) | Screenshot of the Splunk triggered alert `Windows Local User Account Created - T1136.001` | Scheduled Splunk alert execution for `Windows Local User Account Created - T1136.001` (`EventCode=4720`; C-07 / C-20) | N/A |
| [Splunk Triggered Alert Event Screenshot](./Screenshots/Splunk_Triggered-Alert-Events_20261216-105256.png) | Splunk | 10:52:55 (2026-12-16) | Screenshot of the event related to the triggered alert `Windows Local User Account Created - T1136.001` | Matched Windows Security `EventCode=4720` event details backing the triggered Splunk alert (`T1136.001`; C-03 / C-07) | N/A |
| [Wazuh Account Creation Rule](./Screenshots/Wazuh_100200-Rule_20261216-105256.png) | Wazuh |  10:52:55 (2026-12-16)| Screenshot of the Wazuh triggered 100200 Rule for `Windows Local User Account Created - T1136.001` | Wazuh custom rule `100200` firing on `T1136.001` local account creation (C-06 / R-11) | N/A |

## Integrity
Record of SHA-256 hashes of key files.

| File | Hash |
| :--- | :--- |
| sysmonconfig-export.xml | AB9732235CCD1F715F886AA74466A998ACC8A619975D1862865BEE7644DE6D50 |
| PowerShell_Summary.json_20261210-103125.json | 412FEF2DC52EC1084803778C0E00F38576C67870BEB7A2C63D9F0C184C229B03 |
| PowerShell_test-details_20261210-103125.txt | F012A781EB128ED10A95235BE6B3BA52A895D3EC8A77E2544F476D79E9A7F9CA |
| PowerShell_transcript_20261210-103125.txt | F3DF97A0FB93007D53E6091E75199E52F42DA7DA57D74613E779A40468788F4D |
| Splunk_Sysmon-SPL_20261210-103125.csv | BF26E11748E0FAA2CE9DA0B4403820A1DD4783EF7BFC1D67922FBF474AF0139B |
| Splunk_Windows-SPL_20261210-103125.csv | 132575D08B78A5AA3156C693B5346138C4BE19AAB7AB0FC39E3317637F7774FE |
| Splunk_Wazuh-SPL_20261210-103125.csv | 8EDA6E6E6253E3C0EBDD1F165D41F3FE9E3A2BA01F4A01FB1D026A0B54891EA3 |

## Misses
List of expected evidence that was **not** found, and the search used to look for it.

| Expected item | Search used | Result |
| :--- | :--- | :--- |
| Sysmon `Event ID 1` | `PowerShell:` $start = ([datetimeoffset]::Parse("2026-12-10T10:31:25-05:00")).LocalDateTime<br>$end   = ([datetimeoffset]::Parse("2026-12-10T10:33:05-05:00")).LocalDateTime<br><br>Get-WinEvent -FilterHashtable @{LogName="Microsoft-Windows-Sysmon/Operational"; Id=1; StartTime=$start; EndTime=$end} -ErrorAction SilentlyContinue \|<br>  ForEach-Object {<br>    $xml = [xml]$_.ToXml()<br>    $d = @{}<br>    foreach ($item in $xml.Event.EventData.Data) { $d[$item.Name] = $item.'#text' }<br>    [PSCustomObject]@{<br>      TimeCreated = $_.TimeCreated.ToString("yyyy-MM-dd HH:mm:ss")<br>      ProcessId   = $d['ProcessId']<br>      Image       = Split-Path $d['Image'] -Leaf<br>      CommandLine = $d['CommandLine']<br>      User        = $d['User']<br>    }<br>  } \| Format-Table -AutoSize -Wrap | 0 `Event ID 1` before assessing the Sysmon Config Rule Gap |
