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

Complete-TestRun
