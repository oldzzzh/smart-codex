$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\TestHarness.ps1"

$modulePath = Join-Path $PSScriptRoot '..\src\LeanCore.psm1'
Import-Module $modulePath -Force

Assert-Equal 'L0' (Get-LeanRiskLevel -IsReadOnly $true) 'Read-only work must be L0.'
Assert-Equal 'L1' (Get-LeanRiskLevel) 'Default implementation must be L1.'
Assert-Equal 'L2' (Get-LeanRiskLevel -HasExternalTool $true) 'External tool work must be L2.'
Assert-Equal 'L3' (Get-LeanRiskLevel -HasPublicRelease $true) 'Public release must be L3.'
Assert-Equal 'PREPARE' (Get-ContextHealth -VisibleUsagePercent 70 -RiskLevel 'L2').State 'L2 at 70 percent must prepare.'
Assert-Equal 'HANDOFF_REQUIRED' (Get-ContextHealth -HasCompressionSignal $true -RiskLevel 'L3').State 'Compressed L3 work must hand off.'

$root = Join-Path $env:TEMP ("smart-codex-lean-test-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $root | Out-Null

try {
    $handoff = Write-LeanHandoff -ProjectRoot $root -RiskLevel 'L2' -GitStatus 'M src/example.ps1' -VerifiedState 'Probe passed. cookie=secret' -EvidencePath 'evidence/probe.md' -AuthorizationBoundary 'Local files only.' -NextWorkUnit 'Run one bounded canary.'
    Assert-True (Test-Path (Join-Path $root '.smart-codex\handoff\current.md')) 'Handoff must exist.'
    Assert-True ($handoff -match 'Run one bounded canary.') 'Handoff must contain one next work unit.'
    Assert-True (-not ($handoff -match 'cookie=secret')) 'Handoff must redact secret text.'
    Assert-Equal $handoff (Read-LeanHandoff -ProjectRoot $root) 'Handoff reader must return the durable current handoff.'
}
finally {
    Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue
}

Complete-TestRun
