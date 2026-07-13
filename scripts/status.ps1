param([Parameter(Mandatory)][string]$ProjectRoot)

Import-Module "$PSScriptRoot\..\src\SmartCodex.Core.psm1" -Force
Import-Module "$PSScriptRoot\..\src\ToolReadiness.psm1" -Force
Import-Module "$PSScriptRoot\..\src\LeanCore.psm1" -Force
$state = Get-SmartProjectState -ProjectRoot $ProjectRoot

Write-Output "Stage: $($state.stage)"
Write-Output "Last verified: $($state.last_verified_at_utc)"
Write-Output "Next work unit: $($state.next_work_unit)"
Write-Output "Blockers: $($state.blockers -join '; ')"
Write-Output "Risk level: $($state.risk_level)"
$handoff = Read-LeanHandoff -ProjectRoot $ProjectRoot
if ([string]::IsNullOrWhiteSpace($handoff)) {
    Write-Output 'Handoff: none'
}
else {
    Write-Output 'Handoff: available'
}

$readiness = Get-ToolReadinessState -ProjectRoot $ProjectRoot
$active = @($readiness.entries | Where-Object { $_.status -in @('ACTION_REQUIRED', 'BLOCKED', 'REPAIRING') })
Write-Output "Tool readiness: $($active.Count) active issue(s)"
$active | ForEach-Object { Write-Output "- $($_.tool_id): $($_.status) - $($_.blocker)" }
