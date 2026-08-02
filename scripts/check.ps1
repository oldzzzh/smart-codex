param([Parameter(Mandatory)][string]$ProjectRoot)

Import-Module "$PSScriptRoot\..\src\SmartCodex.Core.psm1" -Force
Import-Module "$PSScriptRoot\..\src\ToolReadiness.psm1" -Force
$result = Test-SmartProject -ProjectRoot $ProjectRoot
$result.Errors | ForEach-Object { Write-Error $_ }
$result.Warnings | ForEach-Object { Write-Warning $_ }

if (-not $result.Ok) {
    exit 1
}

$readinessPath = Join-Path $ProjectRoot '.smart-codex\tool-readiness.json'
if (Test-Path -LiteralPath $readinessPath) {
    $readinessResult = Test-ToolReadinessState -State (Get-ToolReadinessState -ProjectRoot $ProjectRoot)
    $readinessResult.Errors | ForEach-Object { Write-Error $_ }
    if (-not $readinessResult.Ok) { exit 1 }
}
else {
    Write-Warning 'No tool readiness record exists (project adopted before v1.1).'
}

Write-Output 'PASS: Smart Codex project state is valid.'
