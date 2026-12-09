# Simulation Process

This folder contains the repeatable operational process, execution guidance and helper scripts for Atomic Red Team threat simulations in the lab environment.

## Purpose

Centralizing workflow rules, runbook procedures and automation scripts in one process folder prevents improvised testing and keeps every simulation consistent across the portfolio:

* **Repeatable execution:** Separates end-to-end simulation stages and governance checkpoints from day-to-day test selection, tiering, command usage and troubleshooting.
* **Consistent deliverables:** Aligns each simulation run with standard templates, evidence folders, detection rules and GRC updates.
* **Safe lab operations:** Enforces pre-flight checks, snapshots, cleanup and sanitization before anything is published or retained.
* **Maintainable tooling:** Keeps workflow logic, runbook procedures and automation scripts together so process updates stay in sync.

## Contents

| Item | Role |
| :--- | :--- |
| [Atomic Simulation Workflow](./Atomic_Simulation_Workflow.md) | Defines the multistage simulation lifecycle, result classifications, roles, folder layout, document catalog, checklist and technique backlog |
| [Simulation Runbook](./Simulation_Runbook.md) | Covers tiered execution (Tiers A, B and C), scoring, safety guardrails, setup, command usage and troubleshooting |
| [Scripts](./Scripts/) | Houses automation scripts and helper utilities used during simulation runs and folder scaffolding |

> Run simulations only in the isolated lab, on systems owned within the lab environment. See [DISCLAIMER.md](../DISCLAIMER.md).