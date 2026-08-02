$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\TestHarness.ps1"

$sandbox = Join-Path $env:TEMP ("smart-codex-install-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $sandbox | Out-Null

try {
    $agents = Join-Path $sandbox 'AGENTS.md'
    Set-Content -LiteralPath $agents -Value '# Existing guidance' -Encoding UTF8

    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\..\scripts\install-global.ps1" -CodexHome $sandbox
    Assert-True (Test-Path "$sandbox\skills\smart-codex\SKILL.md") 'Installer must copy the owned skill.'
    Assert-True ((Get-Content -LiteralPath $agents -Raw) -match 'current-authority recovery') 'Installer must refresh the lean Smart Codex-owned AGENTS marker.'
    $globalCommand = "$sandbox\skills\smart-codex\smart-codex.ps1"
    Assert-True (Test-Path $globalCommand) 'Installer must provide a portable global command.'
    Assert-True (Test-Path "$sandbox\skills\smart-codex\runtime\src\SmartCodex.Core.psm1") 'Global command must include its runtime modules.'

    $project = Join-Path $sandbox 'portable-project'
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $globalCommand init -ProjectRoot $project -ProjectName 'Portable Project' -ProjectType tool
    Assert-Equal 0 $LASTEXITCODE 'Portable global command must initialize a project without the source repo path.'
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $globalCommand status -ProjectRoot $project
    Assert-Equal 0 $LASTEXITCODE 'Portable global command must report project status.'
    New-Item -ItemType Directory -Path (Join-Path $project 'src') | Out-Null
    Set-Content -LiteralPath (Join-Path $project 'src\main.ps1') -Value "'portable'" -Encoding UTF8
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $globalCommand bind-authority -ProjectRoot $project -Entrypoint 'src\main.ps1'
    Assert-Equal 0 $LASTEXITCODE 'Portable global command must bind current authority.'
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $globalCommand check -ProjectRoot $project
    Assert-Equal 0 $LASTEXITCODE 'Portable global command must validate bound current authority.'

    $first = Get-Content -LiteralPath $agents -Raw
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\..\scripts\install-global.ps1" -CodexHome $sandbox
    Assert-Equal $first (Get-Content -LiteralPath $agents -Raw) 'Second install must be idempotent.'
    Assert-True (-not (Test-Path "$sandbox\skills\smart-codex\runtime\src\src")) 'Second install must not nest a stale runtime source directory.'
    Assert-True (-not (Test-Path "$sandbox\skills\smart-codex\runtime\scripts\scripts")) 'Second install must not nest a stale runtime scripts directory.'
    $sourceReadinessHash = (Get-FileHash -LiteralPath "$PSScriptRoot\..\src\ToolReadiness.psm1" -Algorithm SHA256).Hash
    $installedReadinessHash = (Get-FileHash -LiteralPath "$sandbox\skills\smart-codex\runtime\src\ToolReadiness.psm1" -Algorithm SHA256).Hash
    Assert-Equal $sourceReadinessHash $installedReadinessHash 'Second install must refresh the active runtime module.'

    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\..\scripts\uninstall-global.ps1" -CodexHome $sandbox
    Assert-True (-not (Test-Path "$sandbox\skills\smart-codex")) 'Uninstall must remove only the owned skill.'
    Assert-True ((Get-Content -LiteralPath $agents -Raw) -match 'Existing guidance') 'Uninstall must retain unrelated guidance.'
}
finally {
    Remove-Item -LiteralPath $sandbox -Recurse -Force -ErrorAction SilentlyContinue
}

Complete-TestRun
