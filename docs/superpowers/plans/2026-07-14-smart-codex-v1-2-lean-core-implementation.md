# Smart Codex Lean Core v1.2 Implementation Plan

> For agentic workers: use executing-plans task-by-task.

Goal: Replace the default Superpowers dependency with L0-L3 Lean Core routing, compact project handoffs, and proportionate verification.

Architecture: LeanCore.psm1 owns risk/context/handoff behavior. SmartCodex.Core creates compatible project artifacts. The global smart-codex skill routes work without requiring Superpowers. Tool Readiness remains the external-tool authority.

Tech Stack: Windows PowerShell 5.1+, JSON, Markdown, existing test harness.

## Constraints

- Do not uninstall Superpowers in this plan.
- Do not require a design document or worktree for L0/L1.
- L2/L3 keep approval, Tool Readiness, evidence, and Review Board requirements.
- Handoffs never contain secrets or raw logs.
- Never invent a context percentage when the surface does not expose one.

## File map

- Create src/LeanCore.psm1: risk/context classifiers and handoff writer.
- Create tests/LeanCore.Tests.ps1: deterministic behavior tests.
- Create templates/project/handoff/current.md: compact handoff template.
- Modify templates/project/state.json and src/SmartCodex.Core.psm1: risk state and handoff directory.
- Create scripts/lean-check.ps1; modify scripts/status.ps1.
- Modify skills/smart-codex/SKILL.md and constitution/smart-codex-policy.md.
- Modify tests/SmartCodex.Core.Tests.ps1, docs/USAGE.md, README.md.

### Task 1: Risk and context primitives

Files:
- Create src/LeanCore.psm1
- Create tests/LeanCore.Tests.ps1

Interfaces:
- Get-LeanRiskLevel accepts IsReadOnly, HasExternalTool, HasUiSurface, HasPublicRelease, HasAccountAction and returns L0, L1, L2, or L3.
- Get-ContextHealth accepts VisibleUsagePercent, HasCompressionSignal, HasLargeOutputSignal, RiskLevel and returns NORMAL, PREPARE, HANDOFF_RECOMMENDED, or HANDOFF_REQUIRED.

- [ ] Step 1: Write failing tests.

Add these assertions:

    Assert-Equal 'L0' (Get-LeanRiskLevel -IsReadOnly $true) 'Read-only work must be L0.'
    Assert-Equal 'L1' (Get-LeanRiskLevel) 'Default implementation must be L1.'
    Assert-Equal 'L2' (Get-LeanRiskLevel -HasExternalTool $true) 'External tool work must be L2.'
    Assert-Equal 'L3' (Get-LeanRiskLevel -HasPublicRelease $true) 'Public release must be L3.'
    Assert-Equal 'PREPARE' (Get-ContextHealth -VisibleUsagePercent 70 -RiskLevel 'L2').State 'L2 at 70 percent must prepare.'
    Assert-Equal 'HANDOFF_REQUIRED' (Get-ContextHealth -HasCompressionSignal $true -RiskLevel 'L3').State 'Compressed L3 work must hand off.'

- [ ] Step 2: Run tests.

Run: powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\LeanCore.Tests.ps1
Expected: failure because the module does not exist.

- [ ] Step 3: Implement minimal classifiers.

Implement L3 for public release/account action, L2 for external tool/UI, L0 for read-only, else L1. Implement HANDOFF_REQUIRED for compression at L2/L3, HANDOFF_RECOMMENDED at 80 percent, PREPARE at 65 percent for L2/L3 or large-output signal, else NORMAL.

- [ ] Step 4: Verify and commit.

Run: powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\LeanCore.Tests.ps1
Expected: PASS: all assertions succeeded.

Commit:

    git add src/LeanCore.psm1 tests/LeanCore.Tests.ps1
    git commit -m "feat: add lean core risk primitives"

### Task 2: Durable handoffs and compatible project state

Files:
- Create templates/project/handoff/current.md
- Modify templates/project/state.json
- Modify src/SmartCodex.Core.psm1
- Modify src/LeanCore.psm1
- Modify tests/LeanCore.Tests.ps1 and tests/SmartCodex.Core.Tests.ps1

Interfaces:
- Write-LeanHandoff takes ProjectRoot, RiskLevel, GitStatus, VerifiedState, EvidencePath, AuthorizationBoundary, and NextWorkUnit.
- Read-LeanHandoff takes ProjectRoot.
- The only durable handoff path is .smart-codex\handoff\current.md.

- [ ] Step 1: Write failing tests.

    $handoff = Write-LeanHandoff -ProjectRoot $root -RiskLevel 'L2' -GitStatus 'M src/example.ps1' -VerifiedState 'Probe passed.' -EvidencePath 'evidence/probe.md' -AuthorizationBoundary 'Local files only.' -NextWorkUnit 'Run one bounded canary.'
    Assert-True (Test-Path (Join-Path $root '.smart-codex\handoff\current.md')) 'Handoff must exist.'
    Assert-True ($handoff -match 'Run one bounded canary.') 'Handoff must contain one next work unit.'
    Assert-True (-not ($handoff -match 'cookie=secret')) 'Handoff must redact secret text.'

- [ ] Step 2: Run test and observe function-missing failure.

- [ ] Step 3: Implement writer.

Add nullable risk_level and last_verification_summary to the state template. Initialize-SmartProject creates handoff directory and template without overwriting an existing one. Writer uses temporary current.md.tmp then Move-Item -Force. It records project/Git/risk, verified state, evidence path, authorization boundary, blocker, and exactly one next action.

- [ ] Step 4: Verify and commit.

Run both LeanCore and SmartCodex.Core tests.
Expected: both pass.

Commit:

    git add templates/project/state.json templates/project/handoff/current.md src/LeanCore.psm1 src/SmartCodex.Core.psm1 tests/LeanCore.Tests.ps1 tests/SmartCodex.Core.Tests.ps1
    git commit -m "feat: add compact project handoffs"

### Task 3: Proportionate Lean Core checks

Files:
- Create scripts/lean-check.ps1
- Modify scripts/status.ps1
- Modify tests/LeanCore.Tests.ps1

Interface:
- lean-check accepts ProjectRoot, RiskLevel, and ContextHealth.
- L1 requires valid state only.
- L2 requires compact direction/contract and readiness when external evidence applies.
- L3 requires active contract and current handoff when ContextHealth is HANDOFF_REQUIRED.

- [ ] Step 1: Write failing CLI tests.

    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $leanCheck -ProjectRoot $root -RiskLevel L1 -ContextHealth NORMAL
    Assert-Equal 0 $LASTEXITCODE 'L1 must not require a design document.'
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $leanCheck -ProjectRoot $root -RiskLevel L3 -ContextHealth HANDOFF_REQUIRED
    Assert-Equal 1 $LASTEXITCODE 'L3 must fail without required handoff.'

- [ ] Step 2: Run test and observe missing-script failure.

- [ ] Step 3: Implement and verify.

The script imports SmartCodex.Core and LeanCore, prints risk level, context health, required controls, and result. status.ps1 prints risk level and handoff available or none.

Run: powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\LeanCore.Tests.ps1
Expected: PASS.

Commit:

    git add scripts/lean-check.ps1 scripts/status.ps1 tests/LeanCore.Tests.ps1
    git commit -m "feat: add lean core checks"

### Task 4: Replace default Superpowers routing

Files:
- Modify skills/smart-codex/SKILL.md
- Modify constitution/smart-codex-policy.md
- Modify docs/USAGE.md and README.md
- Modify tests/SmartCodex.Core.Tests.ps1

- [ ] Step 1: Write failing policy tests.

    Assert-True ($skill -match 'L0') 'Router must define risk levels.'
    Assert-True ($skill -match 'Context Health Gate') 'Router must define context health.'
    Assert-True ($skill -match 'evidence before completion') 'Router must retain verification.'
    Assert-True (-not ($skill -match 'Route design/planning/testing/debugging/verification to the relevant Superpowers skill')) 'Router must not require Superpowers.'

- [ ] Step 2: Run Core test and observe failure.

- [ ] Step 3: Implement router/policy/docs.

Replace mandatory Superpowers delegation with L0-L3 routing and the three safeguards: focused test-first where practical, root-cause-first for failures, evidence before completion. L0/L1 execute from concrete request; L2 needs compact direction; L3 needs full approval. Context health writes a compact handoff; large outputs are summarized with local paths.

- [ ] Step 4: Verify and commit.

Run:

    powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\SmartCodex.Core.Tests.ps1
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\GlobalInstall.Tests.ps1

Expected: both pass.

Commit:

    git add skills/smart-codex/SKILL.md constitution/smart-codex-policy.md docs/USAGE.md README.md tests/SmartCodex.Core.Tests.ps1
    git commit -m "feat: route work through lean core"

### Task 5: Verify, install, and pilot without uninstalling Superpowers

Files:
- Modify only project-local Smart Codex evidence/state records during pilots.
- Do not remove Superpowers or alter Codex-managed plugin/cache content.

- [ ] Step 1: Run full suite.

    powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\SmartCodex.Core.Tests.ps1
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\ToolReadiness.Tests.ps1
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\LeanCore.Tests.ps1
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\GlobalInstall.Tests.ps1
    git diff --check

Expected: all test commands report PASS.

- [ ] Step 2: Install global source after tests pass.

    powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\install-global.ps1
    Select-String -LiteralPath "$env:USERPROFILE\.codex\skills\smart-codex\SKILL.md" -Pattern 'Context Health Gate'

Expected: installer affects only owned Smart Codex paths.

- [ ] Step 3: Run three pilots.

Record one L1 local maintenance task, one L2 external-tool/data task, and one L3 UI/product task. Measure user interruptions, handoff recovery, output-path summaries, verification result, and evidence quality.

- [ ] Step 4: Deliver the pilot review.

Do not uninstall Superpowers. After three pilots, inspect plugin ownership and ask the user before any plugin-level removal.

## Plan self-review

Coverage: Tasks 1-3 implement risk, context, handoff, compatibility, and checks. Task 4 removes default Superpowers dependency. Task 5 verifies Windows behavior and requires L1/L2/L3 pilots before any removal.

No placeholders: paths, APIs, assertions, commands, outcomes, and commit scopes are specified. Pilots remain selected from live approved project work because preselecting them now would risk using stale state.

Consistency: all tasks use L0-L3 and NORMAL, PREPARE, HANDOFF_RECOMMENDED, HANDOFF_REQUIRED.

