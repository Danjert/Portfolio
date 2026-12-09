<#
.SYNOPSIS
  Runs one Atomic Red Team test with logging for a lab simulation workflow.

.DESCRIPTION
  Saves test details, asks for operator confirmation, checks prerequisites,
  records local timestamps, executes the test, pauses for inspection, runs
  cleanup, and records execution time windows.
  For isolated lab use only, in an elevated PowerShell session.

.EXAMPLE
  .\Invoke-Simulation.ps1 -Technique T1136.001 -TestNumber 4 -LogRoot "<PATH_TO_SIMULATION_LOGS>" -ModulePath "<PATH_TO_INVOKE_ATOMIC_RED_TEAM_PSD1>"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$Technique,

    [Parameter(Mandatory = $true)]
    [ValidateRange(1, [int]::MaxValue)]
    [int]$TestNumber,

    [ValidateSet("A", "B", "C")]
    [string]$Tier = "A",

    [ValidateNotNullOrEmpty()]
    [string]$LogRoot = "<PATH_TO_SIMULATION_LOGS>",

    [ValidateNotNullOrEmpty()]
    [string]$ModulePath = "<PATH_TO_INVOKE_ATOMIC_RED_TEAM_PSD1>",

    [ValidateRange(0, 3600)]
    [int]$WaitSeconds = 60
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -Path $ModulePath -PathType Leaf)) {
    throw "Invoke-AtomicRedTeam module not found: $ModulePath"
}

if (-not (Test-Path -Path $LogRoot -PathType Container)) {
    New-Item -ItemType Directory -Path $LogRoot -Force | Out-Null
}

Import-Module $ModulePath -Force

$stamp  = (Get-Date).ToString("yyyyMMdd-HHmmss")
$RunDir = Join-Path $LogRoot ("{0}-{1}-{2}" -f $Technique, $TestNumber, $stamp)
New-Item -ItemType Directory -Path $RunDir -Force | Out-Null

Start-Transcript -Path (Join-Path $RunDir "transcript.txt") | Out-Null

try {
    Write-Host "Run folder: $RunDir"

    # 1. Save test details for the evidence folder
    Invoke-AtomicTest $Technique -TestNumbers $TestNumber -ShowDetails *>&1 |
        Out-File (Join-Path $RunDir "test_details.txt") -Encoding utf8
    Write-Host "Review test_details.txt before continuing."

    # 2. Operator confirmation
    $ok = Read-Host "Snapshot taken, plan approved and expected telemetry recorded? Type YES to continue"
    if ($ok -ne "YES") {
        Write-Host "Aborted by operator."
        return
    }

    # 3. Check prerequisites without installing dependencies automatically
    Write-Host "Checking prerequisites..."
    Invoke-AtomicTest $Technique -TestNumbers $TestNumber -CheckPrereqs

    # 4. Execute test
    $start = Get-Date
    Write-Host ("START: {0:o}" -f $start)
    Invoke-AtomicTest $Technique -TestNumbers $TestNumber
    $execEnd = Get-Date
    Write-Host ("EXECUTION END: {0:o}" -f $execEnd)

    Write-Host "Waiting $WaitSeconds seconds for telemetry collection..."
    Start-Sleep -Seconds $WaitSeconds

    # 5. Pause for artifact inspection before cleanup
    Read-Host "Inspect artifacts if needed, then press Enter to run cleanup"
    $cleanupStart = Get-Date
    Invoke-AtomicTest $Technique -TestNumbers $TestNumber -Cleanup
    Write-Host "Waiting $WaitSeconds seconds for cleanup telemetry..."
    Start-Sleep -Seconds $WaitSeconds
    $end = Get-Date
    Write-Host ("END: {0:o}" -f $end)

    # 6. Record time window metadata
    $startEpoch = ([DateTimeOffset]$start).ToUnixTimeSeconds()
    $endEpoch   = ([DateTimeOffset]$end).ToUnixTimeSeconds()

    $Summary = [pscustomobject]@{
        technique     = $Technique
        test          = $TestNumber
        tier          = $Tier
        host          = $env:COMPUTERNAME
        user          = $env:USERNAME
        start_local   = $start.ToString("o")
        execution_end = $execEnd.ToString("o")
        cleanup_start = $cleanupStart.ToString("o")
        end_local     = $end.ToString("o")
        start_epoch   = $startEpoch
        end_epoch     = $endEpoch
    }
    $Summary | ConvertTo-Json | Out-File (Join-Path $RunDir "summary.json") -Encoding utf8

    $csv = Join-Path $LogRoot "sim_windows.csv"
    if (-not (Test-Path $csv)) {
        "technique,test,tier,start_epoch,end_epoch,start_local,end_local,host" | Out-File $csv -Encoding utf8
    }
    ("{0},{1},{2},{3},{4},{5},{6},{7}" -f $Technique, $TestNumber, $Tier, $startEpoch, $endEpoch,
        $start.ToString("o"), $end.ToString("o"), $env:COMPUTERNAME) |
        Out-File $csv -Append -Encoding utf8

    Write-Host "Done. Copy the run folder into the simulation evidence directory."
}
finally {
    Stop-Transcript | Out-Null
}