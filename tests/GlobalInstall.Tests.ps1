$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\TestHarness.ps1"

$sandbox = Join-Path $env:TEMP ("smart-codex-install-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $sandbox | Out-Null

try {
    $agents = Join-Path $sandbox 'AGENTS.md'
    Set-Content -LiteralPath $agents -Value '# Existing guidance' -Encoding UTF8

    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\..\scripts\install-global.ps1" -CodexHome $sandbox
    Assert-True (Test-Path "$sandbox\skills\smart-codex\SKILL.md") 'Installer must copy the owned skill.'

    $first = Get-Content -LiteralPath $agents -Raw
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\..\scripts\install-global.ps1" -CodexHome $sandbox
    Assert-Equal $first (Get-Content -LiteralPath $agents -Raw) 'Second install must be idempotent.'

    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\..\scripts\uninstall-global.ps1" -CodexHome $sandbox
    Assert-True (-not (Test-Path "$sandbox\skills\smart-codex")) 'Uninstall must remove only the owned skill.'
    Assert-True ((Get-Content -LiteralPath $agents -Raw) -match 'Existing guidance') 'Uninstall must retain unrelated guidance.'
}
finally {
    Remove-Item -LiteralPath $sandbox -Recurse -Force -ErrorAction SilentlyContinue
}

Complete-TestRun
