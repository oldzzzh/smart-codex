# Tool Readiness Gate v1.1 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a Windows-first, task-level Tool Readiness Gate that proves a real minimum tool path, performs one safe scoped repair when authorized, and truthfully records `READY`, `REPAIRING`, `ACTION_REQUIRED`, `BLOCKED`, or `NOT_NEEDED`.

**Architecture:** A `ToolReadiness.psm1` module owns state, redaction, reviewed adapter dispatch, and the one-repair state machine. JSON definitions under `registry/tools/` name only reviewed handlers; project state never contains arbitrary executable commands. Project-local state and Markdown evidence are consumed by Smart Codex routing, status, and checks.

**Tech Stack:** Windows PowerShell 5.1+, standard JSON/Markdown, repository test harness, existing local `uv` MediaCrawler, optional OpenCLI/Agent Reach runtime.

## Global Constraints

- Support Windows PowerShell 5.1+ with no new package, cloud, database, or API-key dependency.
- Never store or print passwords, tokens, cookies, raw browser-profile paths, or unredacted authentication output.
- A `READY` claim requires a bounded real-task canary and linked evidence; `--help` and `agent-reach doctor` are diagnostic input only.
- Run at most one automatic repair/retest, only if the active contract authorizes local tool maintenance and the repair is free, reversible, credential-free, and within reviewed paths.
- Pause for login/QR/cookies/CAPTCHA, browser extension, payment/API key, administrator/system changes, WSL/Docker, or platform/privacy decisions.
- Do not install alternative tools automatically in v1.1.
- Old projects without readiness files remain valid, with a warning that no readiness history exists.

---

## File map

| File | Responsibility |
|---|---|
| `src/ToolReadiness.psm1` | State schema, redaction, reviewed handlers, one-repair state machine, evidence record writer. |
| `src/SmartCodex.Core.psm1` | Initializes and validates optional readiness artifacts. |
| `registry/tools/mediacrawler-xiaohongshu.json` | Metadata for reviewed MediaCrawler handler. |
| `registry/tools/opencli-reddit.json` | Metadata for reviewed OpenCLI/Reddit handler. |
| `templates/project/tool-readiness.json` | Initial machine-readable readiness state. |
| `templates/project/evidence/tool-readiness-record.md` | Redacted human-readable evidence template. |
| `scripts/tool-readiness.ps1` | Bounded command-line readiness entry point. |
| `scripts/check.ps1`, `scripts/status.ps1` | Project check/status integration. |
| `skills/smart-codex/SKILL.md` | Requires readiness before tool-dependent evidence claims. |
| `tests/ToolReadiness.Tests.ps1` | State, redaction, adapter, and repair-bound tests. |

### Task 1: Add readiness state, templates, and validation

**Files:**
- Create: `src/ToolReadiness.psm1`
- Create: `templates/project/tool-readiness.json`
- Create: `templates/project/evidence/tool-readiness-record.md`
- Modify: `src/SmartCodex.Core.psm1`
- Create: `tests/ToolReadiness.Tests.ps1`
- Modify: `tests/SmartCodex.Core.Tests.ps1`

**Interfaces:**
- Produces `Initialize-ToolReadiness`, `Get-ToolReadinessState`, `Set-ToolReadinessEntry`, `Test-ToolReadinessState`.
- Entry fields: `tool_id`, `task_need`, `status`, `checked_at_utc`, `expires_at_utc`, `evidence_path`, `blocker`, `user_action`, `repair_attempted`.

- [ ] **Step 1: Write failing tests**

```powershell
$state = Initialize-ToolReadiness -ProjectRoot $root
Assert-True (Test-Path (Join-Path $root '.smart-codex\tool-readiness.json')) 'Readiness state must be created.'
Assert-True (Test-ToolReadinessState -State $state).Ok 'Fresh readiness state must validate.'

$invalid = [pscustomobject]@{ schema_version = 1; entries = @([pscustomobject]@{ tool_id = 'x'; status = 'READY' }) }
Assert-True (-not (Test-ToolReadinessState -State $invalid).Ok) 'READY without evidence and expiry must be invalid.'
```

Also assert new projects contain `.smart-codex\tool-readiness.json`.

- [ ] **Step 2: Verify failure**

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\ToolReadiness.Tests.ps1`

Expected: FAIL because the module and functions do not exist.

- [ ] **Step 3: Implement minimal state model**

Create the initial template:

```json
{ "schema_version": 1, "entries": [] }
```

Implement these state rules:

```powershell
$validStatuses = @('READY', 'REPAIRING', 'ACTION_REQUIRED', 'BLOCKED', 'NOT_NEEDED')
if ($entry.status -notin $validStatuses) { $errors.Add("Unsupported readiness status: $($entry.status)") }
if ($entry.status -eq 'READY' -and ([string]::IsNullOrWhiteSpace($entry.evidence_path) -or [string]::IsNullOrWhiteSpace($entry.expires_at_utc))) {
    $errors.Add("READY entry $($entry.tool_id) requires evidence_path and expires_at_utc.")
}
```

Update `Initialize-SmartProject` to create the template without overwriting existing readiness state.

- [ ] **Step 4: Add redaction at every write boundary**

```powershell
function Protect-ReadinessText {
    param([AllowNull()][string]$Text)
    if ($null -eq $Text) { return $null }
    $redacted = $Text -replace '(?i)(token|password|cookie|authorization)\s*[:=]\s*\S+', '$1=[REDACTED]'
    $redacted -replace '(?i)(--profile|user-data-dir)\s+\S+', '$1 [REDACTED]'
}
```

All diagnostic, blocker, action, and evidence text passes through this helper before JSON or Markdown output.

- [ ] **Step 5: Run focused tests**

Run:
```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\ToolReadiness.Tests.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\SmartCodex.Core.Tests.ps1
```

Expected: both report `PASS: all assertions succeeded.`

- [ ] **Step 6: Commit**

```powershell
git add src/ToolReadiness.psm1 templates/project/tool-readiness.json templates/project/evidence/tool-readiness-record.md src/SmartCodex.Core.psm1 tests/ToolReadiness.Tests.ps1 tests/SmartCodex.Core.Tests.ps1
git commit -m "feat: add tool readiness state model"
```

### Task 2: Add reviewed adapters and one-repair state machine

**Files:**
- Create: `registry/tools/mediacrawler-xiaohongshu.json`
- Create: `registry/tools/opencli-reddit.json`
- Modify: `src/ToolReadiness.psm1`
- Modify: `tests/ToolReadiness.Tests.ps1`

**Interfaces:**
- Produces `Get-ToolAdapter`, `Invoke-ToolReadinessProbe`, `Invoke-ReadinessRepair`, `Invoke-MediaCrawlerCompatibilityProbe`, and `Invoke-OpenCliRedditAccessProbe`.
- The registry can select only fixed code-owned handlers.

- [ ] **Step 1: Write failing tests**

```powershell
Assert-Equal 'mediacrawler-xiaohongshu' (Get-ToolAdapter -ToolId 'mediacrawler-xiaohongshu').tool_id 'MediaCrawler adapter must be registered.'
Assert-Equal 'opencli-reddit' (Get-ToolAdapter -ToolId 'opencli-reddit').tool_id 'OpenCLI adapter must be registered.'
$repair = Invoke-ReadinessRepair -RepairAction { param($attempt) $false } -MaximumAttempts 1
Assert-Equal 1 $repair.Attempts 'Safe repair must run at most once.'
Assert-True (-not $repair.Succeeded) 'Failed repair must not be marked ready.'
```

Wrap the unknown-adapter test in explicit try/catch and assert it throws.

- [ ] **Step 2: Verify failure**

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\ToolReadiness.Tests.ps1`

Expected: FAIL because no reviewed registry or repair handler exists.

- [ ] **Step 3: Add declarative metadata and fixed dispatch**

`registry/tools/mediacrawler-xiaohongshu.json`:

```json
{ "tool_id": "mediacrawler-xiaohongshu", "capability": "bounded public Xiaohongshu search and comment evidence", "handler": "MediaCrawler", "freshness_hours": 24, "user_action_categories": ["LOGIN", "QR", "CAPTCHA", "TERMS"], "safe_repair": "OWNED_WRAPPER_ARGUMENT_COMPATIBILITY" }
```

`registry/tools/opencli-reddit.json`:

```json
{ "tool_id": "opencli-reddit", "capability": "bounded public Reddit search evidence", "handler": "OpenCliReddit", "freshness_hours": 4, "user_action_categories": ["BROWSER_BRIDGE", "LOGIN", "TERMS"], "safe_repair": "WINDOWS_CMD_LAUNCHER" }
```

Dispatch only through:

```powershell
$handlers = @{ MediaCrawler = 'Invoke-MediaCrawlerCompatibilityProbe'; OpenCliReddit = 'Invoke-OpenCliRedditAccessProbe' }
if (-not $handlers.ContainsKey($adapter.handler)) { throw "Unreviewed adapter handler: $($adapter.handler)" }
```

- [ ] **Step 4: Implement deterministic classifications**

For MediaCrawler, invoke the actual tool runtime, `uv run main.py --help`, at the configured local root and test for `--max_comments_count_singlenotes`; system Python is not authoritative.

For OpenCLI, use existing `opencli.cmd` when the PowerShell shim is blocked; preserve the child exit code. Classify bridge failure exactly:

```powershell
if ($output -match 'BROWSER_CONNECT') {
    return @{ Status = 'ACTION_REQUIRED'; Blocker = 'Browser Bridge is not connected.'; UserAction = 'Open Chrome or Chromium, enable/connect the OpenCLI Browser Bridge extension, then rerun the readiness probe.' }
}
```

- [ ] **Step 5: Implement contract-gated repair and retest**

```powershell
if (-not $AllowLocalToolMaintenance) {
    return @{ Status = 'ACTION_REQUIRED'; Blocker = 'A compatible safe repair is available but local tool maintenance is not authorized.'; UserAction = 'Approve local tool maintenance in the active Execution Contract, then rerun the probe.' }
}
$repairResult = Invoke-ReadinessRepair -RepairAction $repairAction -MaximumAttempts 1
```

The MediaCrawler repair may change only the owned `search-social-content` wrapper argument after recording exact before/after text. The OpenCLI repair only chooses an existing `.cmd` launcher and never changes execution policy.

- [ ] **Step 6: Run tests and commit**

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\ToolReadiness.Tests.ps1`

Expected: `PASS: all assertions succeeded.`

```powershell
git add registry/tools/mediacrawler-xiaohongshu.json registry/tools/opencli-reddit.json src/ToolReadiness.psm1 tests/ToolReadiness.Tests.ps1
git commit -m "feat: add reviewed readiness adapters"
```

### Task 3: Add CLI, status/check integration, and durable evidence

**Files:**
- Create: `scripts/tool-readiness.ps1`
- Modify: `scripts/check.ps1`
- Modify: `scripts/status.ps1`
- Modify: `src/ToolReadiness.psm1`
- Modify: `tests/ToolReadiness.Tests.ps1`

**Interfaces:**
- CLI inputs: `-ProjectRoot`, `-ToolId`, `-TaskNeed`, `-CanaryQuery`, `-AllowLocalToolMaintenance`.
- Outputs: console summary, state record, and timestamped redacted evidence Markdown.

- [ ] **Step 1: Write failing integration tests**

```powershell
$statusOutput = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $statusScript -ProjectRoot $root
Assert-True ([bool]($statusOutput -match 'Tool readiness:')) 'Status must show readiness summary.'
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $checkScript -ProjectRoot $root
Assert-Equal 0 $LASTEXITCODE 'Optional valid readiness state must not break check.ps1.'
Assert-True (Test-Path $entry.evidence_path) 'Probe result must create durable evidence.'
```

- [ ] **Step 2: Verify failure**

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\ToolReadiness.Tests.ps1`

Expected: FAIL because CLI/status/check integration does not exist.

- [ ] **Step 3: Implement bounded CLI**

```powershell
param(
    [Parameter(Mandatory)][string]$ProjectRoot,
    [Parameter(Mandatory)][ValidateSet('mediacrawler-xiaohongshu', 'opencli-reddit')][string]$ToolId,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$TaskNeed,
    [Parameter()][string]$CanaryQuery,
    [switch]$AllowLocalToolMaintenance
)
```

Import the module, invoke the reviewed adapter, write state/evidence, print tool/status/evidence/blocker/action, and exit nonzero only for `BLOCKED` or `ACTION_REQUIRED`.

- [ ] **Step 4: Integrate checks**

```powershell
$readiness = Get-ToolReadinessState -ProjectRoot $ProjectRoot
$active = @($readiness.entries | Where-Object { $_.status -in @('ACTION_REQUIRED', 'BLOCKED', 'REPAIRING') })
Write-Output "Tool readiness: $($active.Count) active issue(s)"
$active | ForEach-Object { Write-Output "- $($_.tool_id): $($_.status) - $($_.blocker)" }
```

Missing readiness state is a v1-compatibility warning; an existing invalid file is a project-check error.

- [ ] **Step 5: Run tests and smoke test**

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\ToolReadiness.Tests.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\SmartCodex.Core.Tests.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\tool-readiness.ps1 -ProjectRoot "$env:TEMP\smart-codex-readiness-smoke" -ToolId opencli-reddit -TaskNeed 'Smoke-test only' -CanaryQuery 'test'
```

Expected: tests pass; smoke output creates a redacted result or explains that the temporary project must first be initialized, without running arbitrary project-supplied commands.

- [ ] **Step 6: Commit**

```powershell
git add scripts/tool-readiness.ps1 scripts/check.ps1 scripts/status.ps1 src/ToolReadiness.psm1 tests/ToolReadiness.Tests.ps1 tests/SmartCodex.Core.Tests.ps1
git commit -m "feat: add readiness command and evidence records"
```

### Task 4: Route Smart Codex and document boundaries

**Files:**
- Modify: `skills/smart-codex/SKILL.md`
- Modify: `docs/USAGE.md`
- Modify: `README.md`
- Modify: `tests/SmartCodex.Core.Tests.ps1`
- Modify: `tests/GlobalInstall.Tests.ps1`

- [ ] **Step 1: Write failing route/doc tests**

```powershell
Assert-True ($skill -match 'Tool Readiness Gate') 'Skill must name the Tool Readiness Gate.'
Assert-True ($skill -match 'canary') 'Skill must require a real task canary.'
Assert-True ($skill -match 'ACTION_REQUIRED') 'Skill must distinguish user-controlled blockers.'
Assert-True ($usage -match 'safe scoped self-repair') 'Usage guide must explain the repair boundary.'
```

- [ ] **Step 2: Verify failure**

Run:
```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\SmartCodex.Core.Tests.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\GlobalInstall.Tests.ps1
```

Expected: FAIL because the router and docs do not contain readiness policy.

- [ ] **Step 3: Add router rule**

Add a `## Tool Readiness Gate` section requiring: identify active task dependency; probe before sampling; use doctor/help only as diagnostics; require bounded canary and evidence for `READY`; attempt one contract-authorized safe repair and retest; report `ACTION_REQUIRED` for user-controlled access; never write uncollected evidence as user findings.

- [ ] **Step 4: Update bilingual guidance**

Add English/Chinese guidance explaining doctor vs readiness, automatic-repair scope, user-required actions, `BLOCKED` evidence implications, and commands for the initial probes.

- [ ] **Step 5: Run and commit**

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\SmartCodex.Core.Tests.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\GlobalInstall.Tests.ps1
git add skills/smart-codex/SKILL.md docs/USAGE.md README.md tests/SmartCodex.Core.Tests.ps1 tests/GlobalInstall.Tests.ps1
git commit -m "docs: route tool readiness before evidence work"
```

Expected: both tests report `PASS: all assertions succeeded.`

### Task 5: Real mini-program pilot and controlled wrapper repair

**Files:**
- Modify: `C:\Users\18579\.codex\skills\search-social-content\scripts\run_media_crawler.ps1` (only under valid maintenance authorization)
- Create: `C:\Users\18579\Documents\小程序开发\.smart-codex\tool-readiness.json`
- Create: `C:\Users\18579\Documents\小程序开发\.smart-codex\evidence\tool-readiness-<UTC>.md`
- Create when relevant: `C:\Users\18579\Documents\小程序开发\.smart-codex\decisions\tool-debt-<UTC>.md`

- [ ] **Step 1: Reconstruct the pilot project read-only**

```powershell
git -C 'C:\Users\18579\Documents\小程序开发' status --short
git -C 'C:\Users\18579\Documents\小程序开发' log --oneline -5
Get-ChildItem -Force 'C:\Users\18579\Documents\小程序开发\docs\superpowers\specs'
```

Expected: project identity and active task are confirmed before any project write.

- [ ] **Step 2: Establish MediaCrawler compatibility baseline**

```powershell
Push-Location 'C:\Users\18579\Documents\tools\MediaCrawler'
uv run main.py --help
Pop-Location
```

Expected: live help contains `--max_comments_count_singlenotes`; record that the owned wrapper contains the obsolete singular option.

- [ ] **Step 3: Write and run failing wrapper regression**

Add deterministic assertions:

```powershell
Assert-True ($wrapper -match '--max_comments_count_singlenotes') 'MediaCrawler wrapper must use installed plural option.'
Assert-True (-not ($wrapper -match '--max_comments_count_single_note\b')) 'MediaCrawler wrapper must not use obsolete singular option.'
```

Expected: FAIL before repair.

- [ ] **Step 4: Apply one scoped repair and retest**

Change only the owned wrapper argument to:

```powershell
'--max_comments_count_singlenotes', $CommentsPerContent,
```

Record exact file/old/new values. Re-run live help and regression test. If a login/QR/CAPTCHA boundary appears, mark `ACTION_REQUIRED`; do not enter a session or infer evidence.

- [ ] **Step 5: Run actual Reddit canary**

```powershell
& "$env:APPDATA\npm\opencli.cmd" reddit search 'mobile game retention' -f yaml
```

Expected: `BROWSER_CONNECT` becomes `ACTION_REQUIRED` with the exact Chrome/Chromium Browser Bridge action. A success records only bounded result location/count, never session data.

- [ ] **Step 6: Check project state**

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File 'C:\Users\18579\Documents\smart codex\scripts\status.ps1' -ProjectRoot 'C:\Users\18579\Documents\小程序开发'
powershell.exe -NoProfile -ExecutionPolicy Bypass -File 'C:\Users\18579\Documents\smart codex\scripts\check.ps1' -ProjectRoot 'C:\Users\18579\Documents\小程序开发'
```

Expected: active social blockers are visible. Unrelated Agent Reach connectors are `NOT_NEEDED` or tool debt, not active project blockers.

- [ ] **Step 7: Commit scoped source changes**

```powershell
git add tests/ToolReadiness.Tests.ps1
git commit -m "test: cover MediaCrawler argument drift"
```

Do not commit the global `search-social-content` skill into Smart Codex; report the isolated global-skill change and package it only through that skill's owner workflow.

### Task 6: Verify, install globally, and deliver truthfully

**Files:**
- Modify source only if verification exposes a tested defect.
- Update the installed global skill via `scripts/install-global.ps1`.

- [ ] **Step 1: Run all deterministic tests**

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\SmartCodex.Core.Tests.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\ToolReadiness.Tests.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\GlobalInstall.Tests.ps1
```

Expected: every command ends with `PASS: all assertions succeeded.`

- [ ] **Step 2: Inspect scope**

```powershell
git status --short
git diff --check
git log --oneline --decorate -8
```

Expected: no whitespace error and no unapproved source path.

- [ ] **Step 3: Run full Review Board**

Record: requirements (no fabricated social feedback); product (one precise bridge action); technical (live interface wins over stale wrapper); quality (tests plus Windows probes); user proxy (a beginner can see status, reason, and next action). Any P0/P1 failure remains blocking.

- [ ] **Step 4: Update installed global router only after all verification**

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\install-global.ps1
Select-String -LiteralPath "$env:USERPROFILE\.codex\skills\smart-codex\SKILL.md" -Pattern 'Tool Readiness Gate'
```

Expected: the installer affects only the Smart-Codex-owned skill path and marked AGENTS.md block; installed router contains the new rule.

- [ ] **Step 5: Deliver by truth label**

Report separately: source/tests; MediaCrawler live state and whether sample canary reached `READY`; Reddit live state and exact user action if `ACTION_REQUIRED`; global installation; every remaining `BLOCKED`/ `UNKNOWN` limitation and re-entry command. Do not call social evidence complete without a successful bounded canary.

## Plan self-review

**Spec coverage:** Tasks 1-3 implement state, safe repair, reviewed adapters, durable evidence, and CLI integration. Task 4 creates global routing/documentation. Task 5 exercises both real failures. Task 6 verifies, installs, and holds delivery to evidence.

**Placeholder scan:** No implementation step is deferred. Timestamped evidence names intentionally use `<UTC>` because a real current timestamp must be generated during the pilot.

**Consistency:** All tasks use the same entry fields and the five approved statuses; `READY` always requires both a real canary and evidence.

