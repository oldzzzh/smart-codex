param(
    [Parameter(Mandatory)][string]$ProjectRoot,
    [Parameter(Mandatory)][ValidateSet('L0', 'L1', 'L2', 'L3')][string]$RiskLevel,
    [switch]$RequiresProductDecision,
    [switch]$IsUiWork,
    [string]$ProductDecisionPath,
    [string]$UiEvidencePath
)

$ErrorActionPreference = 'Stop'
Import-Module "$PSScriptRoot\..\src\SmartCodex.Core.psm1" -Force
Import-Module "$PSScriptRoot\..\src\ProductUiGates.psm1" -Force
$templateRoot = Join-Path (Split-Path -Parent $PSScriptRoot) 'templates\project'

$errors = New-Object System.Collections.Generic.List[string]
$projectCheck = Test-SmartProject -ProjectRoot $ProjectRoot
if (-not $projectCheck.Ok) {
    foreach ($errorMessage in $projectCheck.Errors) { $errors.Add($errorMessage) }
}

if ($RiskLevel -in @('L0', 'L1') -and ($RequiresProductDecision -or $IsUiWork)) {
    $errors.Add("$RiskLevel must not add Product Decision Lens or UI Quality Gate controls.")
}

if ($RequiresProductDecision) {
    if ([string]::IsNullOrWhiteSpace($ProductDecisionPath)) {
        $ProductDecisionPath = Join-Path $ProjectRoot '.smart-codex\decisions\product-decision-record.md'
        if (-not (Test-Path -LiteralPath $ProductDecisionPath)) {
            New-Item -ItemType Directory -Path (Split-Path -Parent $ProductDecisionPath) -Force | Out-Null
            Copy-Item -LiteralPath (Join-Path $templateRoot 'decisions\product-decision-record.md') -Destination $ProductDecisionPath
        }
    }
    $decisionCheck = Test-ProductDecisionRecord -Path $ProductDecisionPath
    foreach ($errorMessage in $decisionCheck.Errors) { $errors.Add($errorMessage) }
}

if ($IsUiWork) {
    if ([string]::IsNullOrWhiteSpace($UiEvidencePath)) {
        $UiEvidencePath = Join-Path $ProjectRoot '.smart-codex\evidence\ui-evidence-record.md'
        if (-not (Test-Path -LiteralPath $UiEvidencePath)) {
            New-Item -ItemType Directory -Path (Split-Path -Parent $UiEvidencePath) -Force | Out-Null
            Copy-Item -LiteralPath (Join-Path $templateRoot 'evidence\ui-evidence-record.md') -Destination $UiEvidencePath
        }
    }
    $uiCheck = Test-UiEvidenceRecord -Path $UiEvidencePath
    foreach ($errorMessage in $uiCheck.Errors) { $errors.Add($errorMessage) }
}

Write-Output "Risk level: $RiskLevel"
if ($RequiresProductDecision) {
    Write-Output 'Product Decision Lens: required'
}
else {
    Write-Output 'Product Decision Lens: not selected'
}
if ($IsUiWork) {
    Write-Output 'UI Quality Gate: required'
}
else {
    Write-Output 'UI Quality Gate: not selected'
}

if ($errors.Count -gt 0) {
    $errors | ForEach-Object { Write-Error $_ }
    exit 1
}

Write-Output 'PASS: selected product and UI controls are satisfied.'
