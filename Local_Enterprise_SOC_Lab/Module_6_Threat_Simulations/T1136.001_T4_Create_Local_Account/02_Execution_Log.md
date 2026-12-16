# Execution Log: T1136.001 - Create Local Account

| Field | Entry |
| :--- | :--- |
| Technique | T1136.001 (Create Local Account) |
| Atomic test | Test #4 |
| Tier | A |
| Date | 2026-12-10 |
| Hat worn | Operator |
| Host / user | WIN11ENDPOINT/endpoint |
| Elevated session | Yes |
| Run folder from `Invoke_Simulation.ps1` | Generated files copied to [Raw Events Folder](./Evidence/Raw_Events/) |

## Time Window

| Event | UTC | EST | Epoch |
| :--- | :--- | :--- | :--- |
| Start | 2026-12-10T15:31:25.4564528Z | 2026-12-10T10:31:25.4564528-05:00 | 1796916685 |
| Execution end | 2026-12-10T15:31:27.6075091Z | 2026-12-10T10:31:27.6075091-05:00 | 1796916687 |
| Cleanup start | 2026-12-10T15:32:46.7900049Z | 2026-12-10T10:32:46.7900049-05:00 | 1796916766 |
| End | 2026-12-10T15:33:02.5175631Z | 2026-12-10T10:33:02.5175631-05:00 | 1796916782 |

## Steps

| Time (EST) | Action | Command | Output / result |
| :--- | :--- | :--- | :--- |
| 2026-12-10T10:31:25 | Executed the `Invoke_Simulation.ps1` script from an elevated PowerShell session, providing the required parameters for the `T1136.001` Test #4 simulation and following the prompts to complete the run. | `.\Invoke_Simulation.ps1 -Technique 1136.001 -Test 4` | The command completed successfully.<br>Cleanup completed and evidence saved to `Z:\Simulations\T1136.001-4-20261210-103112` |

## Console Output

[PowerShell Transcript](./Evidence/Raw_Events/PowerShell_transcript_20261210-103125.txt)

## Unexpected Behavior
* No errors occurred during execution.

## Cleanup Verification
* Atomic cleanup completed and `T1136.001_CMD` is no longer present in local accounts.