param([Parameter(Mandatory)][string]$ProjectRoot)

Import-Module "$PSScriptRoot\..\src\SmartCodex.Core.psm1" -Force
$result = Test-SmartProject -ProjectRoot $ProjectRoot
$result.Errors | ForEach-Object { Write-Error $_ }

if (-not $result.Ok) {
    exit 1
}

Write-Output 'PASS: Smart Codex project state is valid.'
