param([Parameter(Mandatory)][string]$ProjectRoot)

Import-Module "$PSScriptRoot\..\src\SmartCodex.Core.psm1" -Force
$state = Get-SmartProjectState -ProjectRoot $ProjectRoot

Write-Output "Stage: $($state.stage)"
Write-Output "Last verified: $($state.last_verified_at_utc)"
Write-Output "Next work unit: $($state.next_work_unit)"
Write-Output "Blockers: $($state.blockers -join '; ')"
