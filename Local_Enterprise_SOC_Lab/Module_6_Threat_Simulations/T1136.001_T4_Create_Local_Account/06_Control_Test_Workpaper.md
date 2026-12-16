# Control Test Workpaper: T1136.001 - Create Local Account

Audit-style record of the test of the controls linked to this simulation. Create one section per control tested.

| Field | Entry |
| :--- | :--- |
| Technique | T1136.001 (Create Local Account) |
| Atomic test | Test #4 |
| Tier | A |
| Date | 2026-12-10 |
| Hat worn | GRC Analyst |
| Control matrix reference | [Control Matrix](../../GRC/Control_Matrix.md) |

## Control: C-03 - Advanced audit policy and PowerShell logging

| Field | Entry |
| :--- | :--- |
| Control objective | Generate Windows Security audit events (including Event ID 4720 and companion account/process events) when local accounts are created, modified, or removed. |
| Framework references | NIST CSF 2.0: PR.PS-04; NIST SP 800-53 Rev. 5: AU-2, AU-12; CIS Controls v8: 8.2; SOC 2 (TSC): CC7.2; ISO/IEC 27001:2022: 8.15; PCI DSS v4.0.1: 10.2.1, 10.3; HIPAA Security Rule: 164.312(b), 164.308(a)(1)(ii)(D) |
| Test of design | Account Management auditing is enabled via Windows audit policy so local user creation and lifecycle actions emit security log records; conclusion: Partially Effective (prior to simulation, account creation generated no events until auditing was enabled). |
| Test procedure (operating effectiveness) | Execute Atomic Red Team `T1136.001` Test #4 (`net user` / `net1 user` local account creation and cleanup) on `WIN11ENDPOINT` and verify event generation in `win_logs`. |
| Expected result | Windows Security logs record `EventCode=4720` on account creation along with supporting process/account lifecycle events and cleanup (`EventCode=4726`). |
| Actual result | Observed `EventCode=4720` along with companion events (`4688`, `4722`, `4724`, `4738`, `4798`, and `4726` on cleanup) across `21` `win_logs` events during the test cycle. |
| Evidence | [Evidence Index](Evidence/Evidence_Index.md), [Detection Report](03_Detection_Report.md) |
| Conclusion | Effective after fix |

### Finding

| Element | Entry |
| :--- | :--- |
| Condition (what was found) | Prior to enabling Account Management auditing, local account creation did not generate `4720` security events. |
| Criteria (what should be true) | Account creation and deletion events must be generated and forwarded when local accounts are created or removed. |
| Cause | Account Management audit policy was not enabled after initial Windows installation. |
| Effect | Local account creation activity lacked native Windows Security `4720` audit events until auditing was configured. |
| Recommendation | Maintain Success and Failure auditing on Account Management subcategories and validate with atomic simulations. |
| Management response and date | Account Management auditing was enabled and verified during `T1136.001` Test #4; IT Manager / SOC Manager; 2026-12-10. |
| Risk register link | R-01 |
| Re-test result | Passed - `4720` and companion lifecycle events recorded cleanly during `T1136.001` Test #4. |

## Control: C-04 - Endpoint telemetry (Sysmon)

| Field | Entry |
| :--- | :--- |
| Control objective | Capture detailed endpoint process creation (`EventCode=1`) and host telemetry on `WIN11ENDPOINT` for investigation and correlation. |
| Framework references | NIST CSF 2.0: DE.CM-09; NIST SP 800-53 Rev. 5: SI-4, AU-12; CIS Controls v8: 8; SOC 2 (TSC): CC7.2; ISO/IEC 27001:2022: 8.16; PCI DSS v4.0.1: 10.2, 11.5; HIPAA Security Rule: 164.312(b), 164.308(a)(1)(ii)(D) |
| Test of design | Sysmon is deployed with `sysmonconfig-export.xml` to log process creation (`EventCode=1`) and forward events to the SIEM/lab telemetry pipeline; conclusion: Effective (subject to rule ordering and noise exclusions). |
| Test procedure (operating effectiveness) | Run Atomic Red Team `T1136.001` Test #4 on `WIN11ENDPOINT` and check Sysmon `EventCode=1` telemetry for `cmd.exe`, `net.exe`, and `net1.exe` execution. |
| Expected result | Sysmon `EventCode=1` process creation events are recorded and indexed without suppression from overly broad exclusions. |
| Actual result | On the initial run, a conflicting exclusion in `sysmonconfig-export.xml` suppressed `EventCode=1`; after fixing the rule placement and re-testing, `12` Sysmon `EventCode=1` events were captured. |
| Evidence | [sysmonconfig-export.xml](Evidence/sysmonconfig-export.xml), [Evidence Index](Evidence/Evidence_Index.md), [Detection Report](03_Detection_Report.md) |
| Conclusion | Effective |

### Exception or Finding (if any)

| Element | Entry |
| :--- | :--- |
| Condition (what was found) | An overly broad noise-reduction exclusion in `sysmonconfig-export.xml` suppressed Sysmon `EventCode=1` process creation events during the initial `T1136.001` Test #4 run. |
| Criteria (what should be true) | Process creation telemetry (`EventCode=1`) for account-creation commands (`net.exe`, `net1.exe`, `cmd.exe`) should not be suppressed by misordered or overbroad exclusions. |
| Cause | Conflicting exclusion placement in `sysmonconfig-export.xml` filtered out desired `EventCode=1` telemetry. |
| Effect | Process creation visibility in Sysmon was temporarily lost on the initial run until the configuration was corrected. |
| Recommendation | Relocate conflicting exclusion rules, validate active configuration with `Sysmon64 -c`, and monitor `Microsoft-Windows-Sysmon/Operational` for `Event ID 255` queue drops. |
| Management response and date | Exclusion rule placement in `sysmonconfig-export.xml` was corrected and re-tested; SOC Manager; 2026-12-10. |
| Risk register link | R-09, R-19 |
| Re-test result | Passed - re-running `T1136.001` Test #4 captured `12` Sysmon `EventCode=1` events. |

## Control: C-06 - Host-based detection (Wazuh)

| Field | Entry |
| :--- | :--- |
| Control objective | Detect local account creation and lifecycle activity on `WIN11ENDPOINT` using Wazuh rules mapped to MITRE ATT&CK `T1136.001`. |
| Framework references | NIST CSF 2.0: DE.CM-09, DE.AE-02; NIST SP 800-53 Rev. 5: SI-4, SI-7; CIS Controls v8: 13; SOC 2 (TSC): CC7.2; ISO/IEC 27001:2022: 8.16; PCI DSS v4.0.1: 10.4, 11.5; HIPAA Security Rule: 164.312(b), 164.308(a)(1)(ii)(D) |
| Test of design | Wazuh agent forwards endpoint security/telemetry events to the Wazuh manager where built-in and custom rules (`100200`) evaluate local account creation; conclusion: Effective. |
| Test procedure (operating effectiveness) | Execute `T1136.001` Test #4 on `WIN11ENDPOINT` and inspect Wazuh rule matches across account creation and cleanup. |
| Expected result | Wazuh triggers custom rule `100200` (`level="8"`, MITRE `T1136.001`) alongside relevant built-in lifecycle rules (`60109`, `60110`, `92052`, `92036`, `92040`, `92039`, `60111`). |
| Actual result | Custom rule `100200` fired cleanly with MITRE `T1136.001` mapping alongside the companion lifecycle rule matches (`9` Wazuh rule matches across creation and cleanup). |
| Evidence | [Detection Report](03_Detection_Report.md), [Evidence Index](Evidence/Evidence_Index.md) |
| Conclusion | Effective |

### Exception or Finding (if any)

| Element | Entry |
| :--- | :--- |
| Condition (what was found) | Built-in Wazuh rules alone grouped account creation (`4720`) and enablement (`4722`) without a dedicated custom rule explicitly flagging `T1136.001` local account creation. |
| Criteria (what should be true) | Local account creation (`EventCode=4720`) should generate a distinct, high-signal alert mapped to `T1136.001`. |
| Cause | Custom rule `100200` had not yet been deployed prior to this simulation update. |
| Effect | Analysts had to rely on broader built-in rules rather than a dedicated `T1136.001` rule match. |
| Recommendation | Keep custom rule `100200` active and expand coverage for additional account creation / local group membership variants (`4732`, PowerShell `New-LocalUser`). |
| Management response and date | Custom rule `100200` deployed and validated during `T1136.001` Test #4; SOC Manager; 2026-12-10. |
| Risk register link | R-11 |
| Re-test result | Passed - rule `100200` triggered as expected during simulation testing. |

## Control: C-07 - Alerting and correlation in the SIEM

| Field | Entry |
| :--- | :--- |
| Control objective | Detect local user account creation in Splunk (`index=win_logs EventCode=4720`) on a regular schedule to support timely SOC triage. |
| Framework references | NIST CSF 2.0: DE.AE-02, DE.AE-03; NIST SP 800-53 Rev. 5: AU-6, SI-4, IR-5; CIS Controls v8: 8, 13; SOC 2 (TSC): CC7.2, CC7.3; ISO/IEC 27001:2022: 8.16; PCI DSS v4.0.1: 10.4, 10.7; HIPAA Security Rule: 164.308(a)(1)(ii)(D), 164.308(a)(6) |
| Test of design | Scheduled Splunk alert (`*/5 * * * *`) queries `win_logs` for `EventCode=4720` to surface local account creation events; conclusion: Effective. |
| Test procedure (operating effectiveness) | Run `T1136.001` Test #4 on `WIN11ENDPOINT` and verify that `EventCode=4720` is returned by the Splunk detection search and scheduled alert configuration. |
| Expected result | Splunk surfaces `EventCode=4720` for the created test account on `WIN11ENDPOINT` within the scheduled search cycle. |
| Actual result | `EventCode=4720` events were indexed in `win_logs` and matched by the scheduled alert logic (`*/5 * * * *`) without missing the simulated account creation. |
| Evidence | [Detection Report](03_Detection_Report.md), [Evidence Index](Evidence/Evidence_Index.md) |
| Conclusion | Effective |

### Exception or Finding (if any)

| Element | Entry |
| :--- | :--- |
| Condition (what was found) | None during the `T1136.001` Test #4 validation run for `EventCode=4720` detection. |
| Criteria (what should be true) | Scheduled SIEM alerting should reliably detect `EventCode=4720` local account creation events. |
| Cause | N/A |
| Effect | N/A |
| Recommendation | Continue validating scheduled alert execution alongside multi-event correlation and additional account creation techniques. |
| Management response and date | Scheduled alert configured and verified; SOC Manager; 2026-12-10. |
| Risk register link | R-09, R-11 |
| Re-test result | Passed - `EventCode=4720` detected cleanly in Splunk search/alert evaluation. |

## Control: C-20 - Detection rule throttling and suppression governance

| Field | Entry |
| :--- | :--- |
| Control objective | Prevent alert fatigue from duplicate/noisy lifecycle events while ensuring alert throttling does not over-suppress legitimate or rapid account creation activity. |
| Framework references | NIST CSF 2.0: DE.AE-03, DE.CM-09; NIST SP 800-53 Rev. 5: AU-6, SI-4; CIS Controls v8: 8, 13; SOC 2 (TSC): CC7.2, CC7.3; ISO/IEC 27001:2022: 8.16; PCI DSS v4.0.1: 10.4, 10.7; HIPAA Security Rule: 164.308(a)(1)(ii)(D) |
| Test of design | Splunk alert throttling (`10-minute` window keyed by `host, target_user`) deduplicates repeated alerts for the same host and target user; conclusion: Partially Effective (effective for deduplication, requires periodic tuning review for bursts/different usernames). |
| Test procedure (operating effectiveness) | Review the `10-minute` throttle configuration keyed by `host, target_user` on `T1136.001` (`EventCode=4720`) against the multi-event lifecycle generated during Test #4. |
| Expected result | Duplicate lifecycle/noise events for the same `host, target_user` within `10` minutes are suppressed while distinct `target_user` creations still generate alerts. |
| Actual result | Throttling (`10-minute` window by `host, target_user`) is configured and scoped to `EventCode=4720`; rapid repeat creation under the same `host, target_user` within the window would be suppressed. |
| Evidence | [Detection Report](03_Detection_Report.md), [Evidence Index](Evidence/Evidence_Index.md) |
| Conclusion | Effective |

### Exception or Finding (if any)

| Element | Entry |
| :--- | :--- |
| Condition (what was found) | A `10-minute` throttle keyed by `host, target_user` on `EventCode=4720` deduplicates alerts within the window, which can suppress rapid repeat account creation under the same host and target username. |
| Criteria (what should be true) | Alert throttling should reduce duplicate noise without hiding rapid or repeated unauthorized account creation activity. |
| Cause | Deduplication window (`10 minutes`) and group-by keys (`host, target_user`) were set to control alert volume. |
| Effect | Subsequent `EventCode=4720` events matching the same `host` and `target_user` within `10 minutes` will not generate additional alerts. |
| Recommendation | Document throttle windows and group-by keys per alert, test rapid repeat `T1136.001` bursts, and adjust window durations or keys if needed. |
| Management response and date | Throttle configuration documented and tracked under R-20; SOC Manager; 2026-12-10. |
| Risk register link | R-20 |
| Re-test result | Pending dedicated rapid-burst test; baseline `T1136.001` Test #4 behavior verified. |

## Updates Made to Program Files
* [x] Control matrix updated with the result and evidence link
* [x] Risk register updated (new, re-scored or closed)
* [x] Coverage tracker updated

## Review
Reviewed by GRC Analyst on 2026-12-10. Notes: Completed workpaper for C-03, C-04, C-06, C-07, and C-20 following T1136.001 Test #4 on WIN11ENDPOINT; remaining follow-ups tracked in [Risk Register](../../GRC/Risk_Register.md).