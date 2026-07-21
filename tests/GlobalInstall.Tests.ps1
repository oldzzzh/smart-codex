$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\TestHarness.ps1"

$sandbox = Join-Path $env:TEMP ("smart-codex-install-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $sandbox | Out-Null

try {
    $agents = Join-Path $sandbox 'AGENTS.md'
    Set-Content -LiteralPath $agents -Value '# Existing guidance' -Encoding UTF8

    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\..\scripts\install-global.ps1" -CodexHome $sandbox
    Assert-True (Test-Path "$sandbox\skills\smart-codex\SKILL.md") 'Installer must copy the owned skill.'
    Assert-True ((Get-Content -LiteralPath $agents -Raw) -match 'proportionate product/UI controls') 'Installer must refresh the Smart Codex-owned AGENTS marker.'
    $globalCommand = "$sandbox\skills\smart-codex\smart-codex.ps1"
    Assert-True (Test-Path $globalCommand) 'Installer must provide a portable global command.'
    Assert-True (Test-Path "$sandbox\skills\smart-codex\runtime\src\SmartCodex.Core.psm1") 'Global command must include its runtime modules.'

    $project = Join-Path $sandbox 'portable-project'
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $globalCommand init -ProjectRoot $project -ProjectName 'Portable Project' -ProjectType tool
    Assert-Equal 0 $LASTEXITCODE 'Portable global command must initialize a project without the source repo path.'
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $globalCommand status -ProjectRoot $project
    Assert-Equal 0 $LASTEXITCODE 'Portable global command must report project status.'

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
