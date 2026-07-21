$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\TestHarness.ps1"

$modulePath = Join-Path $PSScriptRoot '..\src\SmartCodex.Core.psm1'
Import-Module $modulePath -Force

$policy = Get-Content -LiteralPath "$PSScriptRoot\..\constitution\smart-codex-policy.md" -Raw
Assert-True ($policy -match 'STOP') 'Policy must make STOP a valid successful outcome.'
Assert-True ($policy -match 'Review Board') 'Policy must define the Review Board.'
Assert-True ($policy -match 'VERIFIED') 'Policy must define truth labels.'

$skill = Get-Content -LiteralPath "$PSScriptRoot\..\skills\smart-codex\SKILL.md" -Raw
Assert-True ($skill -match 'Idea Gate') 'Skill must route idea assessment.'
Assert-True ($skill -match 'smart-resume') 'Skill must route project recovery.'
Assert-True ($skill -match 'L0') 'Router must define risk levels.'
Assert-True ($skill -match 'Context Health Gate') 'Router must define context health.'
Assert-True ($skill -match 'evidence before completion') 'Router must retain verification.'
Assert-True (-not ($skill -match 'Route design/planning/testing/debugging/verification to the relevant Superpowers skill')) 'Router must not require Superpowers.'
Assert-True ($skill -match 'Review Board') 'Skill must invoke review at configured gates.'
Assert-True ($skill -match 'Tool Readiness Gate') 'Skill must name the Tool Readiness Gate.'
Assert-True ($skill -match 'canary') 'Skill must require a real task canary.'
Assert-True ($skill -match 'ACTION_REQUIRED') 'Skill must distinguish user-controlled blockers.'
Assert-True ($skill -match 'Product Decision Lens') 'Skill must define the Product Decision Lens.'
Assert-True ($skill -match 'UI Quality Gate') 'Skill must define the UI Quality Gate.'
Assert-True ($skill -match 'VERIFIED.*PROXY.*ASSUMPTION') 'Skill must distinguish product evidence labels.'
Assert-True ($skill -match 'three visual directions') 'Skill must require one visual choice when no source exists.'
Assert-True ($skill -match 'L0/L1.*do not trigger') 'Skill must protect L0/L1 from added gates.'
Assert-True ($skill -match 'Delivery state') 'Skill must distinguish delivery state from evidence strength.'
Assert-True ($skill -match 'Evidence strength') 'Skill must name the product evidence-strength axis.'
Assert-True ($skill -match 'REFERENCE_FIDELITY_CONTRACT') 'Skill must preserve reference-driven core fidelity.'
Assert-True ($skill -match 'L3.*Review Board') 'Skill must limit mandatory Review Board use to L3.'

$usage = Get-Content -LiteralPath "$PSScriptRoot\..\docs\TOOL_READINESS.md" -Raw
Assert-True ($usage -match 'safe scoped self-repair') 'Usage guide must explain the repair boundary.'

$hudCase = Get-Content -LiteralPath "$PSScriptRoot\..\cases\codex-usage-hud.md" -Raw
foreach ($term in @('reader', 'tray', 'refresh', 'single-instance', 'real-desktop')) {
    Assert-True ($hudCase -match $term) "HUD regression case must include $term."
}

$root = Join-Path $env:TEMP ("smart-codex-test-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $root | Out-Null

try {
    $result = Initialize-SmartProject -ProjectRoot $root -ProjectName 'Test Project' -ProjectType 'tool'
    Assert-True $result.Created 'Initialize-SmartProject should create a new state directory.'
    Assert-True (Test-Path (Join-Path $root '.smart-codex\state.json')) 'state.json should exist.'
    Assert-True (Test-Path (Join-Path $root '.smart-codex\tool-readiness.json')) 'New projects must include readiness state.'
    Assert-True (Test-Path (Join-Path $root '.smart-codex\handoff\current.md')) 'New projects must include a compact handoff file.'
    Assert-True (Test-Path (Join-Path $root '.smart-codex\decisions\product-decision-record.md')) 'New projects must include a product decision template.'
    Assert-True (Test-Path (Join-Path $root '.smart-codex\evidence\ui-evidence-record.md')) 'New projects must include a UI evidence template.'
    Assert-True (Test-Path (Join-Path $root '.smart-codex\evidence\pilot-review.md')) 'New projects must include a compact pilot review template.'

    $again = Initialize-SmartProject -ProjectRoot $root -ProjectName 'Test Project' -ProjectType 'tool'
    Assert-True (-not $again.Created) 'Second initialization must not overwrite project state.'

    $check = Test-SmartProject -ProjectRoot $root
    Assert-True $check.Ok 'Fresh project must pass Smart Codex validation.'

    $statusScript = Join-Path $PSScriptRoot '..\scripts\status.ps1'
    $statusOutput = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $statusScript -ProjectRoot $root
    Assert-True ([bool]($statusOutput -match 'Stage: ADOPTED')) 'status.ps1 should expose the current stage.'
    Assert-True ([bool]($statusOutput -match 'Handoff: none')) 'status.ps1 must distinguish a template from a checkpoint.'

    $checkScript = Join-Path $PSScriptRoot '..\scripts\check.ps1'
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $checkScript -ProjectRoot $root
    Assert-Equal 0 $LASTEXITCODE 'check.ps1 should pass a fresh adopted project.'

    Remove-Item -LiteralPath (Join-Path $root '.smart-codex\state.json') -Force
    $broken = Test-SmartProject -ProjectRoot $root
    Assert-True (-not $broken.Ok) 'Missing state.json must be reported as invalid.'
}
finally {
    Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue
}

Complete-TestRun
