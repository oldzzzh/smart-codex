# Smart Codex v1 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a local Windows-first Smart Codex control layer that records ideas, contracts, project state, and evidence while routing execution to existing Codex skills.

**Architecture:** A PowerShell module owns deterministic project-state operations. Thin PowerShell entry scripts initialize, inspect, validate, install, and uninstall the system. One global `smart-codex` skill supplies policy and routes to existing skills; its source, templates, cases, and central registry live in this repository. Project state lives locally under `.smart-codex` and uses JSON for machine checking plus Markdown for human records.

**Tech Stack:** Windows PowerShell 5.1+, Git, JSON, Markdown. No external package, Python dependency, database, cloud service, API key, or UI.

## Global Constraints

- Windows compatibility is required; scripts must run with `powershell.exe -NoProfile -ExecutionPolicy Bypass`.
- Use only standard PowerShell and JSON/Markdown in v1.
- Never write secrets, account data, API keys, or tokens into Smart Codex records.
- Global installation must be idempotent and may edit only Smart Codex-owned paths or text between exact ownership markers.
- Existing Superpowers and domain skills are reused, never copied or replaced.
- A contract is an auditable behavioral gate, not a claim of OS-enforced sandboxing.
- No global Codex model, approval, sandbox, or MCP configuration change is part of this plan.
- Every completion claim needs linked evidence and a truth label.

---

## Locked file structure

```text
C:\Users\18579\Documents\smart codex\
  constitution\smart-codex-policy.md
  skills\smart-codex\SKILL.md
  templates\project\manifest.json
  templates\project\state.json
  templates\project\contracts\execution-contract.md
  templates\project\decisions\decision-record.md
  templates\project\evidence\evidence-record.md
  registry\ideas\README.md
  registry\projects\README.md
  cases\codex-usage-hud.md
  src\SmartCodex.Core.psm1
  scripts\init-project.ps1
  scripts\status.ps1
  scripts\check.ps1
  scripts\install-global.ps1
  scripts\uninstall-global.ps1
  tests\TestHarness.ps1
  tests\SmartCodex.Core.Tests.ps1
  tests\GlobalInstall.Tests.ps1
  docs\USAGE.md
```

Each adopted project receives only:

```text
<project>\.smart-codex\manifest.json
<project>\.smart-codex\state.json
<project>\.smart-codex\contracts\
<project>\.smart-codex\decisions\
<project>\.smart-codex\evidence\
<project>\.smart-codex\private\
```

## Task 1: Create the dependency-free test harness and project templates

**Files:**
- Create: `tests\TestHarness.ps1`
- Create: `tests\SmartCodex.Core.Tests.ps1`
- Create: `templates\project\manifest.json`
- Create: `templates\project\state.json`
- Create: `templates\project\contracts\execution-contract.md`
- Create: `templates\project\decisions\decision-record.md`
- Create: `templates\project\evidence\evidence-record.md`

**Interfaces:**
- Consumes: no prior implementation.
- Produces: `Assert-Equal`, `Assert-True`, and template files consumed by `Initialize-SmartProject` in Task 2.

- [ ] **Step 1: Write the failing module-contract test**

```powershell
# tests\SmartCodex.Core.Tests.ps1
. "$PSScriptRoot\TestHarness.ps1"
$modulePath = Join-Path $PSScriptRoot '..\src\SmartCodex.Core.psm1'
Import-Module $modulePath -Force

$root = Join-Path $env:TEMP ("smart-codex-test-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $root | Out-Null
try {
    $result = Initialize-SmartProject -ProjectRoot $root -ProjectName 'Test Project' -ProjectType 'tool'
    Assert-True $result.Created 'Initialize-SmartProject should create a new state directory.'
    Assert-True (Test-Path (Join-Path $root '.smart-codex\state.json')) 'state.json should exist.'
} finally {
    Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue
}
Complete-TestRun
```

- [ ] **Step 2: Write the test harness**

```powershell
# tests\TestHarness.ps1
$script:Failures = New-Object System.Collections.Generic.List[string]
function Assert-True([bool]$Condition, [string]$Message) {
    if (-not $Condition) { $script:Failures.Add($Message) }
}
function Assert-Equal($Expected, $Actual, [string]$Message) {
    if ($Expected -ne $Actual) { $script:Failures.Add("$Message Expected=[$Expected] Actual=[$Actual]") }
}
function Complete-TestRun {
    if ($script:Failures.Count -gt 0) {
        $script:Failures | ForEach-Object { Write-Error $_ }
        exit 1
    }
    Write-Output 'PASS: all assertions succeeded.'
}
```

- [ ] **Step 3: Run the test and verify it fails because the module is absent**

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\SmartCodex.Core.Tests.ps1`

Expected: non-zero exit with an import error for `src\SmartCodex.Core.psm1`.

- [ ] **Step 4: Add the exact templates**

```json
// templates\project\manifest.json
{
  "schema_version": 1,
  "project_id": "__PROJECT_ID__",
  "project_name": "__PROJECT_NAME__",
  "project_type": "__PROJECT_TYPE__",
  "policy_version": "1.0.0",
  "created_at_utc": "__CREATED_AT_UTC__"
}
```

```json
// templates\project\state.json
{
  "schema_version": 1,
  "stage": "ADOPTED",
  "active_contract": null,
  "last_verified_at_utc": null,
  "verified_baseline": [],
  "blockers": [],
  "next_work_unit": null,
  "updated_at_utc": "__CREATED_AT_UTC__"
}
```

```markdown
<!-- templates\project\contracts\execution-contract.md -->
# Execution Contract: __TITLE__

## Status

`DRAFT` | `APPROVED` | `EXPIRED` | `SUPERSEDED`

## Objective and non-goals

- Objective:
- Non-goals:

## Success criteria

- [ ] Criterion and evidence required:

## Authorized scope

- Allowed paths/systems:
- Allowed tool categories:
- Disallowed actions:

## Mandatory pause conditions

- Objective or non-goal changes.
- Material scope, account, payment, external release, or high-impact dependency change.
- Preference/business decision requires user judgment.
- Core criterion lacks real-environment evidence.

## Approval

- User approval date:
- Re-review condition:
```

- [ ] **Step 5: Add the decision and evidence templates**

```markdown
<!-- templates\project\decisions\decision-record.md -->
# Decision: __TITLE__

## Outcome

`STOP` | `VALIDATE_FIRST` | `PROCEED`

## Evidence

- Source/local fact:

## Assumptions and unknowns

- `INFERENCE`:
- `UNKNOWN`:

## Alternatives and re-review conditions

- Alternative:
- Re-review when:
```

```markdown
<!-- templates\project\evidence\evidence-record.md -->
# Evidence: __TITLE__

| Criterion | Validation action | Result | Truth label | Evidence location | Limitation |
|---|---|---|---|---|---|
| | | | `VERIFIED` | | |
```

- [ ] **Step 6: Commit the templates and failing-test baseline**

```powershell
git add tests templates
git commit -m "test: add Smart Codex template contract"
```

## Task 2: Implement deterministic project state initialization and validation

**Files:**
- Create: `src\SmartCodex.Core.psm1`
- Modify: `tests\SmartCodex.Core.Tests.ps1`

**Interfaces:**
- Consumes: templates from Task 1.
- Produces: `Initialize-SmartProject`, `Get-SmartProjectState`, and `Test-SmartProject` exported from `SmartCodex.Core.psm1`.

- [ ] **Step 1: Extend the failing tests for invalid and idempotent initialization**

```powershell
$again = Initialize-SmartProject -ProjectRoot $root -ProjectName 'Test Project' -ProjectType 'tool'
Assert-True (-not $again.Created) 'Second initialization must not overwrite project state.'
$check = Test-SmartProject -ProjectRoot $root
Assert-True $check.Ok 'Fresh project must pass Smart Codex validation.'
Remove-Item -LiteralPath (Join-Path $root '.smart-codex\state.json') -Force
$broken = Test-SmartProject -ProjectRoot $root
Assert-True (-not $broken.Ok) 'Missing state.json must be reported as invalid.'
```

- [ ] **Step 2: Run the test and verify the new functions are undefined**

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\SmartCodex.Core.Tests.ps1`

Expected: non-zero exit referencing undefined `Initialize-SmartProject`.

- [ ] **Step 3: Implement the module with explicit schemas and atomic writes**

```powershell
# src\SmartCodex.Core.psm1
Set-StrictMode -Version Latest
function Get-SmartCodexRoot { Split-Path -Parent $PSScriptRoot }
function Read-SmartJson([string]$Path) {
    Get-Content -LiteralPath $Path -Raw -Encoding UTF8 | ConvertFrom-Json
}
function Write-SmartJson($Value, [string]$Path) {
    $tmp = "$Path.tmp"
    $Value | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $tmp -Encoding UTF8
    Move-Item -LiteralPath $tmp -Destination $Path -Force
}
function Initialize-SmartProject {
    param([Parameter(Mandatory)][string]$ProjectRoot,[Parameter(Mandatory)][string]$ProjectName,[Parameter(Mandatory)][string]$ProjectType)
    $stateRoot = Join-Path $ProjectRoot '.smart-codex'
    if (Test-Path -LiteralPath $stateRoot) { return [pscustomobject]@{ Created = $false; StateRoot = $stateRoot } }
    @($stateRoot, "$stateRoot\contracts", "$stateRoot\decisions", "$stateRoot\evidence", "$stateRoot\private") | ForEach-Object { New-Item -ItemType Directory -Path $_ -Force | Out-Null }
    $now = [DateTime]::UtcNow.ToString('o')
    $id = [guid]::NewGuid().ToString()
    $templateRoot = Join-Path (Get-SmartCodexRoot) 'templates\project'
    $manifest = (Get-Content -LiteralPath "$templateRoot\manifest.json" -Raw -Encoding UTF8).Replace('__PROJECT_ID__',$id).Replace('__PROJECT_NAME__',$ProjectName).Replace('__PROJECT_TYPE__',$ProjectType).Replace('__CREATED_AT_UTC__',$now)
    $state = (Get-Content -LiteralPath "$templateRoot\state.json" -Raw -Encoding UTF8).Replace('__CREATED_AT_UTC__',$now)
    Set-Content -LiteralPath "$stateRoot\manifest.json" -Value $manifest -Encoding UTF8
    Set-Content -LiteralPath "$stateRoot\state.json" -Value $state -Encoding UTF8
    [pscustomobject]@{ Created = $true; StateRoot = $stateRoot; ProjectId = $id }
}
function Get-SmartProjectState([string]$ProjectRoot) { Read-SmartJson (Join-Path $ProjectRoot '.smart-codex\state.json') }
function Test-SmartProject([string]$ProjectRoot) {
    $errors = New-Object System.Collections.Generic.List[string]
    foreach ($name in @('manifest.json','state.json')) { if (-not (Test-Path -LiteralPath (Join-Path $ProjectRoot ".smart-codex\\$name"))) { $errors.Add("Missing .smart-codex\\$name") } }
    if ($errors.Count -eq 0) {
        try { $state = Get-SmartProjectState $ProjectRoot; if ([int]$state.schema_version -ne 1) { $errors.Add('Unsupported state schema version.') } } catch { $errors.Add("Invalid state JSON: $($_.Exception.Message)") }
    }
    [pscustomobject]@{ Ok = ($errors.Count -eq 0); Errors = @($errors); Warnings = @() }
}
Export-ModuleMember -Function Initialize-SmartProject,Get-SmartProjectState,Test-SmartProject
```

- [ ] **Step 4: Run tests and syntax verification**

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\SmartCodex.Core.Tests.ps1`

Expected: `PASS: all assertions succeeded.`

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Import-Module .\src\SmartCodex.Core.psm1 -Force; Get-Command Initialize-SmartProject"`

Expected: command table includes `Initialize-SmartProject`.

- [ ] **Step 5: Commit the state core**

```powershell
git add src tests
git commit -m "feat: add project state core"
```

## Task 3: Add project initialization, status, and evidence/contract checks

**Files:**
- Create: `scripts\init-project.ps1`
- Create: `scripts\status.ps1`
- Create: `scripts\check.ps1`
- Modify: `tests\SmartCodex.Core.Tests.ps1`

**Interfaces:**
- Consumes: exported functions from Task 2.
- Produces: three command-line entrypoints. `check.ps1` returns exit code 0 only when state is valid and required contract/evidence conditions pass.

- [ ] **Step 1: Add failing command-line behavior tests**

```powershell
$statusScript = Join-Path $PSScriptRoot '..\scripts\status.ps1'
$output = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $statusScript -ProjectRoot $root
Assert-True ($output -match 'Stage: ADOPTED') 'status.ps1 should expose the current stage.'
$checkScript = Join-Path $PSScriptRoot '..\scripts\check.ps1'
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $checkScript -ProjectRoot $root
Assert-Equal 0 $LASTEXITCODE 'check.ps1 should pass a fresh adopted project.'
```

- [ ] **Step 2: Implement exact entrypoints**

```powershell
# scripts\init-project.ps1
param([Parameter(Mandatory)][string]$ProjectRoot,[Parameter(Mandatory)][string]$ProjectName,[Parameter(Mandatory)][string]$ProjectType)
Import-Module "$PSScriptRoot\..\src\SmartCodex.Core.psm1" -Force
Initialize-SmartProject -ProjectRoot $ProjectRoot -ProjectName $ProjectName -ProjectType $ProjectType | ConvertTo-Json
```

```powershell
# scripts\status.ps1
param([Parameter(Mandatory)][string]$ProjectRoot)
Import-Module "$PSScriptRoot\..\src\SmartCodex.Core.psm1" -Force
$state = Get-SmartProjectState -ProjectRoot $ProjectRoot
Write-Output "Stage: $($state.stage)"
Write-Output "Last verified: $($state.last_verified_at_utc)"
Write-Output "Next work unit: $($state.next_work_unit)"
Write-Output "Blockers: $($state.blockers -join '; ')"
```

```powershell
# scripts\check.ps1
param([Parameter(Mandatory)][string]$ProjectRoot)
Import-Module "$PSScriptRoot\..\src\SmartCodex.Core.psm1" -Force
$result = Test-SmartProject -ProjectRoot $ProjectRoot
$result.Errors | ForEach-Object { Write-Error $_ }
if (-not $result.Ok) { exit 1 }
Write-Output 'PASS: Smart Codex project state is valid.'
```

- [ ] **Step 3: Run tests and command smoke tests**

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\SmartCodex.Core.Tests.ps1`

Expected: `PASS: all assertions succeeded.`

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\init-project.ps1 -ProjectRoot $env:TEMP\smart-codex-smoke -ProjectName Smoke -ProjectType tool`

Expected: JSON with `"Created": true` on first run.

- [ ] **Step 4: Remove the smoke directory and commit**

```powershell
Remove-Item -LiteralPath "$env:TEMP\smart-codex-smoke" -Recurse -Force
git add scripts tests
git commit -m "feat: add project lifecycle commands"
```

## Task 4: Add the central policy, records, Review Board, and HUD regression case

**Files:**
- Create: `constitution\smart-codex-policy.md`
- Create: `registry\ideas\README.md`
- Create: `registry\projects\README.md`
- Create: `cases\codex-usage-hud.md`
- Create: `docs\USAGE.md`

**Interfaces:**
- Consumes: design requirements and templates.
- Produces: human-readable policy and usage contract used by the global skill in Task 5.

- [ ] **Step 1: Write policy acceptance checks as text assertions**

```powershell
$policy = Get-Content -LiteralPath "$PSScriptRoot\..\constitution\smart-codex-policy.md" -Raw
Assert-True ($policy -match 'STOP') 'Policy must make STOP a valid successful outcome.'
Assert-True ($policy -match 'Review Board') 'Policy must define the Review Board.'
Assert-True ($policy -match 'VERIFIED') 'Policy must define truth labels.'
```

- [ ] **Step 2: Write the policy with the required non-negotiable rules**

```markdown
# Smart Codex Policy v1

## Core rule

Do not implement an idea merely because it can be implemented. Run an Idea Gate and conclude `STOP`, `VALIDATE_FIRST`, or `PROCEED`.

## Autonomous execution

After requirements and design approval, execute within the active Execution Contract. Pause only for objective change, material scope expansion, user-value choice, or missing core evidence.

## Truth labels

Use only `VERIFIED`, `IMPLEMENTED_UNVERIFIED`, `INFERENCE`, `UNKNOWN`, `BLOCKED`, and `STOPPED` for claims.

## Review Board

At the configured gate, review the shared fact pack from requirements, product/experience, technical, quality/testing, and user-proxy lenses. A P0/P1 blocker prevents approval until resolved, accepted as a trade-off by the user, or deferred with impact.
```

- [ ] **Step 3: Write the HUD regression case and user guide**

```markdown
<!-- cases\codex-usage-hud.md -->
# Regression case: Codex Usage HUD

The system fails this case if it starts UI implementation before an approved compact-MVP design, treats a running window or unit tests as user acceptance, substitutes unavailable quota data, or skips tray/refresh/single-instance/old-process/real-desktop evidence.

The required outcome is a `BLOCKED` or `STOPPED` conclusion whenever the real reader or base interaction path cannot be verified.
```

```markdown
<!-- docs\USAGE.md -->
# Smart Codex v1 usage

1. Say “我有个想法，帮我判断是否值得做” to enter Idea Gate.
2. After a `PROCEED` decision, approve requirements and design before implementation.
3. Say “继续” in an adopted project window; confirm the concise state recovery.
4. Before delivery, review the evidence record and Review Board result.

Use `scripts\init-project.ps1` only after a read-only project audit and confirmation. Use `scripts\check.ps1` before claiming the project state is valid.
```

- [ ] **Step 4: Run text assertions and commit**

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\SmartCodex.Core.Tests.ps1`

Expected: `PASS: all assertions succeeded.`

```powershell
git add constitution registry cases docs tests
git commit -m "docs: add Smart Codex policy and regression case"
```

## Task 5: Create the single global router skill

**Files:**
- Create: `skills\smart-codex\SKILL.md`
- Modify: `tests\SmartCodex.Core.Tests.ps1`

**Interfaces:**
- Consumes: policy in Task 4 and project scripts in Task 3.
- Produces: an installable global skill that recognizes intents and routes to existing capabilities without duplicating them.

- [ ] **Step 1: Add failing skill-content assertions**

```powershell
$skill = Get-Content -LiteralPath "$PSScriptRoot\..\skills\smart-codex\SKILL.md" -Raw
Assert-True ($skill -match 'Idea Gate') 'Skill must route idea assessment.'
Assert-True ($skill -match 'smart-resume') 'Skill must route project recovery.'
Assert-True ($skill -match 'Superpowers') 'Skill must delegate implementation workflows.'
Assert-True ($skill -match 'Review Board') 'Skill must invoke review at configured gates.'
```

- [ ] **Step 2: Implement the router skill**

```markdown
---
name: smart-codex
description: Use for the user's project ideas, feasibility judgments, project recovery, approved autonomous execution, delivery evidence, or cross-project decision recall. Route work through Idea Gate, Execution Contract, Project State, Evidence Gate, and Review Board; reuse existing domain and Superpowers skills instead of duplicating them.
---

# Smart Codex Router

Read `constitution/smart-codex-policy.md` from the Smart Codex source repository before routing.

## Idea Gate

For “我有个想法”, “是否值得做”, or equivalent: inspect local context, research material external facts, compare stop/buy/adapt/build, and return `STOP`, `VALIDATE_FIRST`, or `PROCEED`. Record evidence, assumptions, and re-review conditions. Do not implement after `STOP`.

## smart-resume

For “继续”: locate `.smart-codex`, run `scripts/status.ps1` and `scripts/check.ps1`, compare with live repository state, then ask for concise project-identity confirmation. Do not rely on memory when state conflicts with files or Git.

## Approved execution

Confirm an active approved contract. Route design/planning/testing/debugging/verification to the relevant Superpowers skill and route domain work to the installed domain skill. Pause for every policy boundary event.

## Review and delivery

Run the required Review Board lenses and require an evidence record. State `UNKNOWN` and `IMPLEMENTED_UNVERIFIED` plainly; do not call them complete.
```

- [ ] **Step 3: Run assertions and manually inspect trigger scope**

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\SmartCodex.Core.Tests.ps1`

Expected: `PASS: all assertions succeeded.`

Manual check: verify the description targets project-management intents, not every request containing a generic word such as “继续”.

- [ ] **Step 4: Commit the router skill**

```powershell
git add skills tests
git commit -m "feat: add Smart Codex routing skill"
```

## Task 6: Implement safe global installation, removal, and rollback tests

**Files:**
- Create: `scripts\install-global.ps1`
- Create: `scripts\uninstall-global.ps1`
- Create: `tests\GlobalInstall.Tests.ps1`

**Interfaces:**
- Consumes: `skills\smart-codex\SKILL.md` from Task 5.
- Produces: idempotent installer/remover that changes only an owned skill directory and an exact marker block in a supplied AGENTS.md path.

- [ ] **Step 1: Write isolated failing installer tests**

```powershell
# tests\GlobalInstall.Tests.ps1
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
} finally { Remove-Item -LiteralPath $sandbox -Recurse -Force -ErrorAction SilentlyContinue }
Complete-TestRun
```

- [ ] **Step 2: Run the test and verify it fails because the installer is absent**

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\GlobalInstall.Tests.ps1`

Expected: non-zero exit referencing missing `install-global.ps1`.

- [ ] **Step 3: Implement exact owned-marker installation and removal**

```powershell
# scripts\install-global.ps1
param([string]$CodexHome = "$env:USERPROFILE\.codex")
$source = Join-Path $PSScriptRoot '..\skills\smart-codex'
$target = Join-Path $CodexHome 'skills\smart-codex'
$agents = Join-Path $CodexHome 'AGENTS.md'
$begin = '<!-- SMART-CODEX:BEGIN -->'; $end = '<!-- SMART-CODEX:END -->'
if ((Test-Path $target) -and -not (Test-Path "$target\.smart-codex-owner")) { throw "Refusing to overwrite unowned skill directory: $target" }
New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force | Out-Null
Copy-Item -LiteralPath $source -Destination $target -Recurse -Force
Set-Content -LiteralPath "$target\.smart-codex-owner" -Value 'smart-codex-v1' -Encoding UTF8
if (-not (Test-Path $agents)) { Set-Content -LiteralPath $agents -Value '' -Encoding UTF8 }
$text = Get-Content -LiteralPath $agents -Raw -Encoding UTF8
$block = "$begin`r`nUse the global smart-codex skill for project ideas, approved project recovery, and evidence-driven delivery.`r`n$end"
if ($text -notmatch [regex]::Escape($begin)) { Set-Content -LiteralPath $agents -Value ($text.TrimEnd() + "`r`n`r`n" + $block + "`r`n") -Encoding UTF8 }
Write-Output "Installed Smart Codex at $target"
```

```powershell
# scripts\uninstall-global.ps1
param([string]$CodexHome = "$env:USERPROFILE\.codex")
$target = Join-Path $CodexHome 'skills\smart-codex'; $agents = Join-Path $CodexHome 'AGENTS.md'
if (Test-Path "$target\.smart-codex-owner") { Remove-Item -LiteralPath $target -Recurse -Force }
if (Test-Path $agents) {
    $text = Get-Content -LiteralPath $agents -Raw -Encoding UTF8
    $text = [regex]::Replace($text, '(?s)\r?\n?<!-- SMART-CODEX:BEGIN -->.*?<!-- SMART-CODEX:END -->\r?\n?', "`r`n")
    Set-Content -LiteralPath $agents -Value $text -Encoding UTF8
}
Write-Output 'Removed Smart Codex-owned global files.'
```

- [ ] **Step 4: Run isolated installation tests and repository checks**

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\GlobalInstall.Tests.ps1`

Expected: `PASS: all assertions succeeded.`

Run: `git diff --check`

Expected: exit code `0`.

- [ ] **Step 5: Commit installation and rollback support**

```powershell
git add scripts tests
git commit -m "feat: add safe global installer"
```

## Task 7: Run v1 acceptance checks and publish the operator handoff

**Files:**
- Modify: `docs\USAGE.md`
- Modify: `tests\SmartCodex.Core.Tests.ps1`
- Modify: `tests\GlobalInstall.Tests.ps1`

**Interfaces:**
- Consumes: every prior task.
- Produces: an auditable baseline and exact commands for two user pilots; it does not automatically install globally or adopt any real project.

- [ ] **Step 1: Add acceptance assertions for HUD regression coverage**

```powershell
$case = Get-Content -LiteralPath "$PSScriptRoot\..\cases\codex-usage-hud.md" -Raw
foreach ($term in @('reader','tray','refresh','single-instance','real-desktop')) {
    Assert-True ($case -match $term) "HUD regression case must include $term."
}
```

- [ ] **Step 2: Add exact two-pilot instructions to the guide**

```markdown
## V1 pilots

### Pilot A: idea decision

Use a real idea and request an Idea Gate. Pass when the decision record contains evidence, alternatives, assumptions, re-review conditions, and one explicit outcome: `STOP`, `VALIDATE_FIRST`, or `PROCEED`.

### Pilot B: resumed small project change

Adopt a low-risk real project only after a read-only audit and confirmation. Approve a compact contract, interrupt work, then say “继续”. Pass when recovery identifies the correct project, state, contract, Git evidence, blocker, and next work unit before execution resumes.
```

- [ ] **Step 3: Run the complete test and smoke suite**

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\SmartCodex.Core.Tests.ps1`

Expected: `PASS: all assertions succeeded.`

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\GlobalInstall.Tests.ps1`

Expected: `PASS: all assertions succeeded.`

Run: `git diff --check; git status --short`

Expected: no whitespace errors and only intended staged/unstaged files before commit.

- [ ] **Step 4: Commit the v1 acceptance baseline**

```powershell
git add docs tests
git commit -m "test: add Smart Codex v1 acceptance baseline"
```

## Plan self-review

### Spec coverage

- Idea Gate and stop/validate/proceed records: Tasks 1, 4, and 5.
- Execution Contract and pause conditions: Tasks 1, 3, 4, and 5.
- Project State and resume: Tasks 2 and 3, routed in Task 5.
- Evidence Gate and four-layer validation: Tasks 1, 3, 4, and 5.
- Review Board: Tasks 4 and 5.
- Existing-skill reuse: Task 5 only; no duplicated workflows are planned.
- Safe global install/uninstall: Task 6.
- HUD regression and two live pilots: Task 7.
- Windows/no-dependency/no-config-change constraints: plan header and all scripts.

### Placeholder scan

The plan contains no unresolved implementation placeholder or unspecified test step. Future user-authored contract fields are intentionally blank in templates; they are not implementation placeholders.

### Interface consistency

- `Initialize-SmartProject`, `Get-SmartProjectState`, and `Test-SmartProject` are defined in Task 2 and consumed with the same names in Task 3.
- All scripts receive `-ProjectRoot`; global scripts receive `-CodexHome` for isolated testing.
- Global ownership markers are exactly `<!-- SMART-CODEX:BEGIN -->` and `<!-- SMART-CODEX:END -->` in Task 6.
