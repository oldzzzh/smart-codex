$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\TestHarness.ps1"

$modulePath = Join-Path $PSScriptRoot '..\src\SmartCodex.Core.psm1'
Import-Module $modulePath -Force

$root = Join-Path $env:TEMP ("smart-codex-test-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $root | Out-Null

try {
    $result = Initialize-SmartProject -ProjectRoot $root -ProjectName 'Test Project' -ProjectType 'tool'
    Assert-True $result.Created 'Initialize-SmartProject should create a new state directory.'
    Assert-True (Test-Path (Join-Path $root '.smart-codex\state.json')) 'state.json should exist.'
}
finally {
    Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue
}

Complete-TestRun
