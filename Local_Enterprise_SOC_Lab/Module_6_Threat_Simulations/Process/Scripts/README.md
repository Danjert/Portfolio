# Scripts

Collection of reusable automation and security utility scripts organized by scripting language. Replace placeholder paths (`<PATH_TO_...>`) with local environment directories before execution.

## Structure

* [PowerShell](./PowerShell/)
  * Houses Windows and PowerShell automation scripts, including threat simulation scaffolding and execution wrappers.
* [Python](./Python/)
  * Planned home for Python utilities covering log parsing, data normalization, detection validation and automation workflows.
* [Bash](./Bash/)
  * Planned home for Bash and shell utilities covering Linux host checks, telemetry collection and repeatable operational tasks.

## Current Simulation Scripts (`PowerShell/`)

* **`New_Simulation_Template.ps1`**
  * Creates a standardized simulation folder (`<Technique>_<Name>`) with `evidence/screenshots`, `evidence/raw_events` and `detections` subdirectories.
  * Copies workflow, evidence and detection template files from a templates directory, supports tier selection (`A`, `B` or `C`) and optional template skipping (`-SkipMissingTemplates`), and replaces `{{TID}}`, `{{NAME}}`, `{{DATE}}` and `{{TIER}}` tokens.
* **`Invoke-Simulation.ps1`**
  * Runs an Atomic Red Team test in an isolated lab after operator confirmation, prerequisite checks and test-detail export.
  * Captures a PowerShell transcript, pauses for artifact inspection before cleanup, waits for telemetry ingestion and records execution metadata and epoch windows (`summary.json` and `sim_windows.csv`).