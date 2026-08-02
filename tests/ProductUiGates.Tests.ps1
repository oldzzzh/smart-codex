$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\TestHarness.ps1"

$modulePath = Join-Path $PSScriptRoot '..\src\ProductUiGates.psm1'
Import-Module $modulePath -Force
$coreModulePath = Join-Path $PSScriptRoot '..\src\SmartCodex.Core.psm1'
Import-Module $coreModulePath -Force

Assert-Equal 'VERIFIED' (Get-ProductEvidenceLabel -HasDirectEvidence $true) 'Direct evidence must be VERIFIED.'
Assert-Equal 'PROXY' (Get-ProductEvidenceLabel -HasObservableProxy $true) 'Observable indirect evidence must be PROXY.'
Assert-Equal 'ASSUMPTION' (Get-ProductEvidenceLabel) 'Absent observable evidence must be ASSUMPTION.'

$root = Join-Path $env:TEMP ("smart-codex-product-ui-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $root | Out-Null

try {
    Initialize-SmartProject -ProjectRoot $root -ProjectName 'Product UI Test' -ProjectType 'tool' | Out-Null
    Assert-True (-not (Test-Path (Join-Path $root '.smart-codex\decisions\product-decision-record.md'))) 'New projects must not create an unused product decision template.'
    Assert-True (-not (Test-Path (Join-Path $root '.smart-codex\evidence\ui-evidence-record.md'))) 'New projects must not create an unused UI evidence template.'

    $decisionPath = Join-Path $root 'product-decision.md'
    @'
# Product Decision

## User and scenario
Creators reviewing a rough product idea.

## Problem
They cannot distinguish value from implementation effort.

## Success evidence
- [PROXY] A representative user completes the decision flow.

## Non-goals
No automatic public release.

## Fragile assumption
The representative task reflects future use.

## Verdict
Build
'@ | Set-Content -LiteralPath $decisionPath -Encoding UTF8
    Assert-True (Test-ProductDecisionRecord -Path $decisionPath).Ok 'A complete labelled decision must pass.'

    @'
# Product Decision

## User and scenario
Creators reviewing a rough product idea.

## Problem
They cannot distinguish value from implementation effort.

## Success evidence
Users will love it.

## Non-goals
No automatic public release.

## Fragile assumption
The representative task reflects future use.

## Verdict
Build
'@ | Set-Content -LiteralPath $decisionPath -Encoding UTF8
    Assert-True (-not (Test-ProductDecisionRecord -Path $decisionPath).Ok) 'An unlabelled success claim must fail.'

    $uiPath = Join-Path $root 'ui-evidence.md'
    @'
# UI Evidence

## Visual source
Existing project design system.

## Normal task evidence
Screenshot: evidence/normal.png

## State coverage
Empty state screenshot: evidence/empty.png

## Content resilience
Long Chinese label screenshot: evidence/long-text.png

## Key interaction
Disabled submit state is visible and explained.
'@ | Set-Content -LiteralPath $uiPath -Encoding UTF8
    Assert-True (Test-UiEvidenceRecord -Path $uiPath).Ok 'A complete UI evidence record must pass.'

    (Get-Content -LiteralPath $uiPath -Raw -Encoding UTF8).Replace('Existing project design system.', '') | Set-Content -LiteralPath $uiPath -Encoding UTF8
    Assert-True (-not (Test-UiEvidenceRecord -Path $uiPath).Ok) 'A UI record without visual source must fail.'

    $productUiCheck = Join-Path $PSScriptRoot '..\scripts\product-ui-check.ps1'
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $productUiCheck -ProjectRoot $root -RiskLevel L1
    Assert-Equal 0 $LASTEXITCODE 'L1 must succeed without product or UI controls.'

    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $productUiCheck -ProjectRoot $root -RiskLevel L2 -IsUiWork
    Assert-Equal 1 $LASTEXITCODE 'L2 UI work must fail with a template-only UI record.'
    Assert-True (Test-Path (Join-Path $root '.smart-codex\evidence\ui-evidence-record.md')) 'Selecting the UI control must create its record lazily.'
}
finally {
    Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue
}

Complete-TestRun
