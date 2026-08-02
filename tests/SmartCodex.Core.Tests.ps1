$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\TestHarness.ps1"

$modulePath = Join-Path $PSScriptRoot '..\src\SmartCodex.Core.psm1'
Import-Module $modulePath -Force

$skill = Get-Content -LiteralPath "$PSScriptRoot\..\skills\smart-codex\SKILL.md" -Raw -Encoding UTF8
Assert-True ($skill -match 'Do not trigger for routine local edits') 'Skill metadata must exclude routine local edits.'
Assert-True ($skill -match 'bind-authority') 'Skill must route deterministic current-authority binding.'
Assert-True ($skill -match 'Ordinary bug fixes.*do not trigger') 'Routine feedback must not trigger product/UI ceremony.'
Assert-True (-not ($skill -match 'Superpowers')) 'Skill must not route through Superpowers.'

$root = Join-Path $env:TEMP ("smart-codex-test-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $root | Out-Null

try {
    $result = Initialize-SmartProject -ProjectRoot $root -ProjectName 'Test Project' -ProjectType 'tool'
    Assert-True $result.Created 'Initialize-SmartProject should create a new state directory.'
    Assert-True (Test-Path (Join-Path $root '.smart-codex\state.json')) 'state.json should exist.'
    Assert-True (Test-Path (Join-Path $root '.smart-codex\tool-readiness.json')) 'New projects must include readiness state.'
    Assert-True (Test-Path (Join-Path $root '.smart-codex\handoff\current.md')) 'New projects must include a compact handoff file.'
    Assert-True (-not (Test-Path (Join-Path $root '.smart-codex\decisions\product-decision-record.md'))) 'Product records must be lazy.'
    Assert-True (-not (Test-Path (Join-Path $root '.smart-codex\evidence\ui-evidence-record.md'))) 'UI records must be lazy.'
    Assert-True (-not (Test-Path (Join-Path $root '.smart-codex\evidence\pilot-review.md'))) 'Expired pilot records must not be created.'

    $freshState = Get-SmartProjectState -ProjectRoot $root
    $freshAuthority = Test-SmartCurrentAuthority -ProjectRoot $root -State $freshState
    Assert-True ($freshAuthority.Ok -and -not $freshAuthority.Bound) 'A fresh project must disclose an unbound authority without failing.'

    $again = Initialize-SmartProject -ProjectRoot $root -ProjectName 'Test Project' -ProjectType 'tool'
    Assert-True (-not $again.Created) 'Second initialization must not overwrite project state.'

    $src = Join-Path $root 'src'
    $config = Join-Path $root 'config'
    New-Item -ItemType Directory -Path $src, $config | Out-Null
    Set-Content -LiteralPath (Join-Path $src 'main.ps1') -Value "'v1'" -Encoding UTF8
    Set-Content -LiteralPath (Join-Path $config 'production.json') -Value '{"mode":"current"}' -Encoding UTF8

    $authority = Set-SmartCurrentAuthority -ProjectRoot $root -Entrypoint 'src\main.ps1' -Artifacts 'config\production.json'
    Assert-Equal 'src/main.ps1' $authority.entrypoint 'Authority must store a project-relative canonical entrypoint.'
    Assert-Equal 1 @($authority.artifacts).Count 'Authority must bind only declared controlling artifacts.'
    Assert-True (Test-SmartProject -ProjectRoot $root).Ok 'A newly bound authority must validate.'

    $statusScript = Join-Path $PSScriptRoot '..\scripts\status.ps1'
    $statusOutput = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $statusScript -ProjectRoot $root
    Assert-True ([bool]($statusOutput -match 'Current authority: VALID')) 'status.ps1 must report valid bound authority.'

    Set-Content -LiteralPath (Join-Path $src 'main.ps1') -Value "'changed'" -Encoding UTF8
    $drifted = Test-SmartProject -ProjectRoot $root
    Assert-True (-not $drifted.Ok) 'An intentional file change must be drift until authority is rebound after verification.'
    Assert-True ([bool]($drifted.Errors -match 'drift detected')) 'Hash drift must identify the affected authority path.'

    $bindScript = Join-Path $PSScriptRoot '..\scripts\bind-authority.ps1'
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $bindScript -ProjectRoot $root -Entrypoint 'src\main.ps1' -Artifact 'config\production.json'
    Assert-Equal 0 $LASTEXITCODE 'The bind command must allow a verified intentional change to replace stale hashes.'
    Assert-True (Test-SmartProject -ProjectRoot $root).Ok 'Rebinding after verification must accept the intentional change.'

    Remove-Item -LiteralPath (Join-Path $config 'production.json') -Force
    $missing = Test-SmartProject -ProjectRoot $root
    Assert-True (-not $missing.Ok) 'A missing controlling artifact must block validation.'
    Assert-True ([bool]($missing.Errors -match 'does not exist')) 'Missing authority must name the failure.'

    $outsideRejected = $false
    try { Set-SmartCurrentAuthority -ProjectRoot $root -Entrypoint "$env:TEMP\outside.ps1" | Out-Null } catch { $outsideRejected = $true }
    Assert-True $outsideRejected 'Authority must reject paths outside the project root.'
}
finally {
    Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue
}

Complete-TestRun
