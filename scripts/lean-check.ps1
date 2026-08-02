param(
    [Parameter(Mandatory)][string]$ProjectRoot,
    [Parameter(Mandatory)][ValidateSet('L0', 'L1', 'L2', 'L3')][string]$RiskLevel,
    [Parameter(Mandatory)][ValidateSet('NORMAL', 'PREPARE', 'HANDOFF_RECOMMENDED', 'HANDOFF_REQUIRED')][string]$ContextHealth
)

$ErrorActionPreference = 'Stop'
Import-Module "$PSScriptRoot\..\src\SmartCodex.Core.psm1" -Force
Import-Module "$PSScriptRoot\..\src\LeanCore.psm1" -Force
Import-Module "$PSScriptRoot\..\src\ToolReadiness.psm1" -Force

$result = Test-SmartProject -ProjectRoot $ProjectRoot
$errors = New-Object System.Collections.Generic.List[string]
if (-not $result.Ok) {
    foreach ($errorMessage in $result.Errors) { $errors.Add($errorMessage) }
}

$state = $null
if ($result.Ok) {
    $state = Get-SmartProjectState -ProjectRoot $ProjectRoot
}

if ($RiskLevel -in @('L2', 'L3') -and ($null -eq $state -or [string]::IsNullOrWhiteSpace([string]$state.active_contract))) {
    $errors.Add("$RiskLevel requires an active execution contract.")
}

if ($RiskLevel -in @('L2', 'L3')) {
    $readinessPath = Join-Path $ProjectRoot '.smart-codex\tool-readiness.json'
    if (-not (Test-Path -LiteralPath $readinessPath)) {
        $errors.Add("$RiskLevel requires .smart-codex\\tool-readiness.json.")
    }
    else {
        $readiness = Test-ProjectStartReadiness -State (Get-ToolReadinessState -ProjectRoot $ProjectRoot) -RiskLevel $RiskLevel
        foreach ($readinessError in $readiness.Errors) { $errors.Add($readinessError) }
        foreach ($readinessWarning in $readiness.Warnings) { Write-Warning $readinessWarning }
    }
}

if ($RiskLevel -eq 'L3' -and $ContextHealth -eq 'HANDOFF_REQUIRED') {
    if (-not (Test-LeanHandoff -ProjectRoot $ProjectRoot)) {
        $errors.Add('L3 with required handoff needs .smart-codex\\handoff\\current.md.')
    }
}

Write-Output "Risk level: $RiskLevel"
Write-Output "Context health: $ContextHealth"
Write-Output 'Required controls:'
switch ($RiskLevel) {
    'L0' { Write-Output '- Read-only validation.' }
    'L1' { Write-Output '- Valid Smart Codex project state.' }
    'L2' { Write-Output '- Active contract and task-appropriate readiness/evidence.' }
    'L3' { Write-Output '- Active contract, approval gate, and delivery evidence.' }
}

if ($errors.Count -gt 0) {
    $errors | ForEach-Object { Write-Error $_ }
    exit 1
}

Write-Output 'PASS: Lean Core controls are satisfied.'
