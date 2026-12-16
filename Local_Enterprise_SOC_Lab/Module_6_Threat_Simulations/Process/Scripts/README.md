# Scripts

Collection of reusable automation and security utility scripts organized by scripting language. Replace placeholder paths (`<PATH_TO_...>`) with local environment directories before execution.

## Structure

* [PowerShell](./PowerShell/)
  * Houses Windows and PowerShell automation scripts, including threat simulation scaffolding and execution wrappers.
* [Python](./Python/)
  * Houses Python automation utilities for threat simulation scaffolding, log parsing, data normalization, detection validation and workflow automation.
* [Bash](./Bash/)
  * Houses Bash and shell utilities for threat simulation scaffolding, Linux host checks, telemetry collection and repeatable operational tasks.

## Simulation & Automation Scripts

### PowerShell (`PowerShell/`)

* **`New_Simulation_Template.ps1`**
  * Creates a standardized simulation folder (`<Technique>_<Name>`) with `evidence/screenshots`, `evidence/raw_events` and `detections` subdirectories.
  * Copies workflow, evidence and detection template files from a templates directory, supports tier selection (`A`, `B` or `C`) and optional template skipping (`-SkipMissingTemplates`), and replaces `{{TID}}`, `{{NAME}}`, `{{DATE}}` and `{{TIER}}` tokens.
* **`Invoke-Simulation.ps1`**
  * Runs an Atomic Red Team test in an isolated lab after operator confirmation, prerequisite checks and test-detail export.
  * Captures a PowerShell transcript, pauses for artifact inspection before cleanup, waits for telemetry ingestion and records execution metadata and epoch windows (`summary.json` and `sim_windows.csv`).

### Python (`Python/`)

* **`New_Simulation_Template.py`**
  * Mirrors `New_Simulation_Template.ps1` in Python to create `<SimulationsRoot>/<Technique>_<Name>` along with `evidence/screenshots`, `evidence/raw_events` and `detections` directories.
  * Copies optional and required template files from `--templates-dir`, supports `--tier` (`A`, `B` or `C`) and `--skip-missing-templates`, replaces `{{TID}}`, `{{NAME}}`, `{{DATE}}` and `{{TIER}}` tokens and writes UTF-8 output files with LF line endings.

### Bash (`Bash/`)

* **`New_Simulation_Template.sh`**
  * Mirrors `New_Simulation_Template.ps1` in Bash to scaffold `<SimulationsRoot>/<Technique>_<Name>` and its `evidence/screenshots`, `evidence/raw_events` and `detections` subdirectories.
  * Supports `-t`/`--technique`, `-n`/`--name`, `-T`/`--tier` (`A`, `B` or `C`), `-d`/`--templates-dir` (defaulting to `$TEMPLATES_DIR` or `<PATH_TO_TEMPLATES>`), `-r`/`--simulations-root` and `-s`/`--skip-missing-templates`, replacing `{{TID}}`, `{{NAME}}`, `{{DATE}}` and `{{TIER}}` placeholders in UTF-8 output files.