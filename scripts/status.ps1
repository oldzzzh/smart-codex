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
$activeEntrypoint = 'unbound'
$activeArtifacts = @()
if ($state.PSObject.Properties.Name -contains 'current_authority' -and $null -ne $state.current_authority) {
    if (-not [string]::IsNullOrWhiteSpace([string]$state.current_authority.entrypoint)) {
        $activeEntrypoint = [string]$state.current_authority.entrypoint
    }
    $activeArtifacts = @($state.current_authority.artifacts)
}
Write-Output "Active entrypoint: $activeEntrypoint"
Write-Output "Active artifacts: $($activeArtifacts.Count)"
$authorityCheck = Test-SmartCurrentAuthority -ProjectRoot $ProjectRoot -State $state
$authorityStatus = if (-not $authorityCheck.Bound) { 'UNBOUND' } elseif ($authorityCheck.Ok) { 'VALID' } else { 'INVALID' }
Write-Output "Current authority: $authorityStatus"
$authorityCheck.Errors | ForEach-Object { Write-Output "- authority error: $_" }
$authorityCheck.Warnings | ForEach-Object { Write-Output "- authority warning: $_" }

try {
    $gitHead = (& git -C $ProjectRoot rev-parse --short HEAD 2>$null | Select-Object -First 1)
    if ($LASTEXITCODE -eq 0) {
        $gitChanges = @(& git -C $ProjectRoot status --porcelain=v1 --untracked-files=normal 2>$null)
        Write-Output "Git: HEAD $gitHead; $($gitChanges.Count) changed path(s)"
    }
    else { Write-Output 'Git: not a repository' }
}
catch { Write-Output 'Git: unavailable' }
if (-not (Test-LeanHandoff -ProjectRoot $ProjectRoot)) {
    Write-Output 'Handoff: none'
}
else {
    Write-Output 'Handoff: available'
}

$readiness = Get-ToolReadinessState -ProjectRoot $ProjectRoot
$active = @($readiness.entries | Where-Object { $_.status -in @('ACTION_REQUIRED', 'BLOCKED', 'REPAIRING') })
Write-Output "Tool readiness: $($active.Count) active issue(s)"
$active | ForEach-Object { Write-Output "- $($_.tool_id): $($_.status) - $($_.blocker)" }
