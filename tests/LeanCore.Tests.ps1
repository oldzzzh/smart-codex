$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\TestHarness.ps1"

$modulePath = Join-Path $PSScriptRoot '..\src\LeanCore.psm1'
Import-Module $modulePath -Force
$coreModulePath = Join-Path $PSScriptRoot '..\src\SmartCodex.Core.psm1'
Import-Module $coreModulePath -Force
$readinessModulePath = Join-Path $PSScriptRoot '..\src\ToolReadiness.psm1'
Import-Module $readinessModulePath -Force

Assert-Equal 'L0' (Get-LeanRiskLevel -IsReadOnly $true) 'Read-only work must be L0.'
Assert-Equal 'L1' (Get-LeanRiskLevel) 'Default implementation must be L1.'
Assert-Equal 'L2' (Get-LeanRiskLevel -HasExternalTool $true) 'External tool work must be L2.'
Assert-Equal 'L3' (Get-LeanRiskLevel -HasPublicRelease $true) 'Public release must be L3.'
Assert-Equal 'PREPARE' (Get-ContextHealth -VisibleUsagePercent 70 -RiskLevel 'L2').State 'L2 at 70 percent must prepare.'
Assert-Equal 'HANDOFF_REQUIRED' (Get-ContextHealth -HasCompressionSignal $true -RiskLevel 'L3').State 'Compressed L3 work must hand off.'

$root = Join-Path $env:TEMP ("smart-codex-lean-test-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $root | Out-Null

try {
    Initialize-SmartProject -ProjectRoot $root -ProjectName 'Lean Test' -ProjectType 'tool' | Out-Null
    Assert-True (-not (Test-LeanHandoff -ProjectRoot $root)) 'A template-only handoff must not be treated as a checkpoint.'
    $handoff = Write-LeanHandoff -ProjectRoot $root -RiskLevel 'L2' -GitStatus 'M src/example.ps1' -VerifiedState 'Probe passed. cookie=secret' -EvidencePath 'evidence/probe.md' -AuthorizationBoundary 'Local files only.' -NextWorkUnit 'Run one bounded canary.'
    Assert-True (Test-Path (Join-Path $root '.smart-codex\handoff\current.md')) 'Handoff must exist.'
    Assert-True ($handoff -match 'Run one bounded canary.') 'Handoff must contain one next work unit.'
    Assert-True (-not ($handoff -match 'cookie=secret')) 'Handoff must redact secret text.'
    Assert-Equal $handoff (Read-LeanHandoff -ProjectRoot $root) 'Handoff reader must return the durable current handoff.'
    Assert-True (Test-LeanHandoff -ProjectRoot $root) 'Written handoff must be recognized as a checkpoint.'

    $leanCheck = Join-Path $PSScriptRoot '..\scripts\lean-check.ps1'
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $leanCheck -ProjectRoot $root -RiskLevel L1 -ContextHealth NORMAL
    Assert-Equal 0 $LASTEXITCODE 'L1 must not require a design document.'

    $statePath = Join-Path $root '.smart-codex\state.json'
    $state = Get-Content -LiteralPath $statePath -Raw -Encoding UTF8 | ConvertFrom-Json
    $state.active_contract = 'contracts/execution-contract.md'
    $state | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $statePath -Encoding UTF8

    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $leanCheck -ProjectRoot $root -RiskLevel L2 -ContextHealth NORMAL
    Assert-Equal 1 $LASTEXITCODE 'A new L2 project must declare project-start dependencies.'

    $dependencies = @(
        [pscustomobject]@{
            dependency_id = 'local-renderer'
            purpose = 'Render the approved deliverable'
            requirement = 'REQUIRED_NOW'
            required_by_stage = 'START'
            resolution = 'Project-local pinned renderer'
            fallback = ''
        }
    )
    Set-ProjectStartDependencyPlan -ProjectRoot $root -Scope 'Lean test deliverable' -CurrentStage 'START' -Dependencies $dependencies | Out-Null
    Register-VerifiedToolReadiness -ProjectRoot $root -ToolId 'local-renderer' -TaskNeed 'Render the approved deliverable' -EvidenceSummary 'Bounded render canary completed.' | Out-Null
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $leanCheck -ProjectRoot $root -RiskLevel L2 -ContextHealth NORMAL
    Assert-Equal 0 $LASTEXITCODE 'L2 must pass once current required dependencies have real-task evidence.'

    Remove-Item -LiteralPath (Join-Path $root '.smart-codex\handoff\current.md') -Force
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $leanCheck -ProjectRoot $root -RiskLevel L3 -ContextHealth HANDOFF_REQUIRED
    Assert-Equal 1 $LASTEXITCODE 'L3 must fail without required handoff.'
}
finally {
    Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue
}

$global:LASTEXITCODE = 0
Complete-TestRun
