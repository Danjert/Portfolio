<#
.SYNOPSIS
  Prepares a simulation folder and starter files from template files.

.DESCRIPTION
  Creates a standardized simulation directory under
  <SimulationsRoot>\<Technique>_<Name>, copies template files from TemplatesDir,
  replaces {{TID}}, {{NAME}}, {{DATE}}, and {{TIER}} placeholders, and writes
  UTF-8 output files.

.EXAMPLE
  .\New_Simulation_Template.ps1 -Technique T1136.001 -Name Create_Local_Account -TemplatesDir "<PATH_TO_TEMPLATES>" -SimulationsRoot "<PATH_TO_SIMULATIONS_ROOT>"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$Technique,

    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$Name,

    [ValidateSet("A", "B", "C")]
    [string]$Tier = "A",

    [ValidateNotNullOrEmpty()]
    [string]$TemplatesDir = $(if ($env:TEMPLATES_DIR) { $env:TEMPLATES_DIR } else { "<PATH_TO_TEMPLATES>" }),

    [ValidateNotNullOrEmpty()]
    [string]$SimulationsRoot = "<PATH_TO_SIMULATIONS_ROOT>",

    [switch]$SkipMissingTemplates
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -Path $TemplatesDir -PathType Container)) {
    throw "Templates directory not found: $TemplatesDir"
}

$Dir  = Join-Path $SimulationsRoot ("{0}_{1}" -f $Technique, $Name)
$Date = Get-Date -Format "yyyy-MM-dd"

if (Test-Path -Path $Dir) {
    throw "Folder already exists: $Dir"
}

# Create base simulation directory structure
New-Item -ItemType Directory -Path (Join-Path $Dir "evidence\screenshots") -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $Dir "evidence\raw_events") -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $Dir "detections") -Force | Out-Null

function Install-TemplateFile {
    param(
        [Parameter(Mandatory = $true)]
        [string]$SourcePath,

        [Parameter(Mandatory = $true)]
        [string]$DestPath,

        [switch]$Optional
    )

    if (-not (Test-Path -Path $SourcePath -PathType Leaf)) {
        if ($Optional -or $SkipMissingTemplates) {
            return
        }
        throw "Template file not found: $SourcePath"
    }

    $DestParent = Split-Path -Path $DestPath -Parent
    if ($DestParent -and -not (Test-Path -Path $DestParent -PathType Container)) {
        New-Item -ItemType Directory -Path $DestParent -Force | Out-Null
    }

    $RawContent = Get-Content -Path $SourcePath -Raw
    $Updated = $RawContent.
        Replace("{{TID}}", $Technique).
        Replace("{{NAME}}", $Name).
        Replace("{{DATE}}", $Date).
        Replace("{{TIER}}", $Tier)

    Set-Content -Path $DestPath -Value $Updated -Encoding utf8
}

$TemplateMap = @(
    @{ Source = "README.md";                    Dest = "README.md";                    Optional = $true }
    @{ Source = "00_Test_Plan.md";              Dest = "00_Test_Plan.md";              Optional = $false }
    @{ Source = "01_Preflight_Checklist.md";    Dest = "01_Preflight_Checklist.md";    Optional = $false }
    @{ Source = "02_Execution_Log.md";          Dest = "02_Execution_Log.md";          Optional = $false }
    @{ Source = "03_Detection_Report.md";       Dest = "03_Detection_Report.md";       Optional = $false }
    @{ Source = "04_Change_Record.md";          Dest = "04_Change_Record.md";          Optional = $false }
    @{ Source = "05_Lessons_Learned.md";        Dest = "05_Lessons_Learned.md";        Optional = $false }
    @{ Source = "06_Control_Test_Workpaper.md"; Dest = "06_Control_Test_Workpaper.md"; Optional = $false }
    @{ Source = "07_Incident_Summary.md";       Dest = "07_Incident_Summary.md";       Optional = $false }
    @{ Source = "evidence\Evidence_Index.md";   Dest = "evidence\Evidence_Index.md";   Optional = $true }
    @{ Source = "evidence\queries.md";          Dest = "evidence\queries.md";          Optional = $false }
    @{ Source = "detections\sigma.yml";         Dest = "detections\sigma.yml";         Optional = $false }
    @{ Source = "detections\splunk.spl";        Dest = "detections\splunk.spl";        Optional = $false }
    @{ Source = "detections\suricata.rules";    Dest = "detections\suricata.rules";    Optional = $false }
    @{ Source = "detections\wazuh_rule.xml";    Dest = "detections\wazuh_rule.xml";    Optional = $false }
)

foreach ($Item in $TemplateMap) {
    $Src = Join-Path $TemplatesDir $Item.Source
    $Dst = Join-Path $Dir $Item.Dest
    Install-TemplateFile -SourcePath $Src -DestPath $Dst -Optional:$Item.Optional
}

Write-Host "Created $Dir (Tier $Tier) from templates in $TemplatesDir"
Write-Host "Next: complete 00_Test_Plan.md and follow the simulation workflow."