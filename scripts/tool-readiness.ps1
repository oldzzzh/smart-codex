param(
    [Parameter(Mandatory)][string]$ProjectRoot,
    [Parameter(Mandatory)][ValidateSet('mediacrawler-xiaohongshu', 'opencli-reddit')][string]$ToolId,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$TaskNeed,
    [Parameter()][string]$CanaryQuery,
    [switch]$AllowLocalToolMaintenance
)

Import-Module "$PSScriptRoot\..\src\ToolReadiness.psm1" -Force
$entry = Invoke-ToolReadinessProbe -ProjectRoot $ProjectRoot -ToolId $ToolId -TaskNeed $TaskNeed -CanaryQuery $CanaryQuery -AllowLocalToolMaintenance:$AllowLocalToolMaintenance
Write-Output "Tool: $($entry.tool_id)"
Write-Output "Status: $($entry.status)"
Write-Output "Evidence: $($entry.evidence_path)"
if ($entry.blocker) { Write-Output "Blocker: $($entry.blocker)" }
if ($entry.user_action) { Write-Output "User action: $($entry.user_action)" }
if ($entry.status -in @('BLOCKED', 'ACTION_REQUIRED')) { exit 1 }
