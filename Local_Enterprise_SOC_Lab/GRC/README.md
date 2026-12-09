# GRC Program for the SOC Lab

## Overview
This folder treats the SOC lab as a small organization with its own governance, risk and compliance (GRC) program. The technical work in Modules 1 to 5 (and the detection reports) provides the evidence. The goal is to practice and show how risks are identified and scored, how controls are mapped to frameworks and how control effectiveness is tested and reported.

> This is a lab simulation. Policies, owners and some evidence are simulated and are marked as such. A SOC 2 report is an attestation issued by an independent auditor, so this folder is a **readiness-style self-assessment** and does not claim any certification or attestation.

## Contents

| Document | Purpose |
| :--- | :--- |
| [Risk_Register.md](./Risk_Register.md) | Scored risks with treatment plans, linked to controls and evidence |
| [Control_Matrix.md](./Control_Matrix.md) | Lab controls mapped to NIST CSF 2.0, NIST SP 800-53 Rev. 5, CIS Controls v8, SOC 2 Trust Services Criteria and ISO/IEC 27001:2022, with test of design and operating effectiveness |

---

## Scope & System Boundary

**In scope:** the lab systems described in [Network_Map.md](../Network_Map.md): the OPNsense firewall with Suricata, the Ubuntu server running Splunk Enterprise and the Wazuh stack, the Windows 11 endpoint and the logging, detection and alerting processes around them.

**Out of scope:** the host machine and hypervisor, upstream internet providers and the intentionally vulnerable and attacker machines (Metasploitable and Kali), except where they affect the risk to in-scope assets.

## Asset Inventory & Classification

| Asset | IP | Network Segment | Owner | Data handled | Classification | Criticality |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| OPNsense firewall | `10.0.100.1` | Management / Core (`10.0.100.0/24`) | Network Manager | Network flow logs, firewall configuration | Internal | High |
| Suricata IDS | `10.0.100.1` | Management / Core (`10.0.100.0/24`) | Network Manager | IDS alerts, network flow telemetry | Internal | High |
| Ubuntu server: Splunk Enterprise | `10.0.100.10` | Management / Core (`10.0.100.0/24`) | SOC Manager | Aggregated security logs, detection content, admin credentials | Internal / Confidential | High |
| Ubuntu server: Wazuh manager, indexer, dashboard | `10.0.100.10` | Management / Core (`10.0.100.0/24`) | SOC Manager | Host alerts, agent keys, rules | Internal / Confidential | High |
| Windows 11 endpoint | `10.0.50.100` | Endpoint / Target (`10.0.50.0/24`) | IT Manager | Windows Security and Sysmon logs | Internal | Medium |
| Metasploitable | `10.0.50.200` | Endpoint / Target (`10.0.50.0/24`) | IT Manager | None (intentionally vulnerable) | Public | Low |
| Kali Linux | `10.0.200.50` | Attack / Sim (`10.0.200.0/24`) | SOC Manager | Attack tooling | Internal | Low |

> **Classification scheme used in this lab:** Public, Internal, Confidential. Criticality reflects the impact on the lab's detection capability if the asset were lost or tampered with.

## Method Summary

1. Define scope and assets.
2. Identify and score risks on a 5x5 likelihood and impact scale, following the approach of NIST SP 800-30 and ISO/IEC 27005.
3. Define the lab's controls and map them to frameworks.
4. Test the design and the operating effectiveness of each control, using the lab's own tests (for example the Atomic Red Team runs) as evidence.
5. Record findings, treat risks and re-test.

## Evidence Labels
* **Observed:** confirmed in the lab, with evidence in a linked module or report.
* **Simulated:** written for the exercise (policies, owners, review dates) and not tied to a real organization.