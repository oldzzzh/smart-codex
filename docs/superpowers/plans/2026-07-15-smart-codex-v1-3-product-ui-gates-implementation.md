# Smart Codex v1.3 Product and UI Gates Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add compact, testable product-decision and UI-quality controls without adding friction to L0/L1 work.

**Architecture:** `ProductUiGates.psm1` validates the two reusable Markdown records and exposes the evidence-label classifier. `product-ui-check.ps1` composes those checks for an explicitly classified L2/L3 task. The router tells Codex when to create/run them; templates make records consistent; Core initialization copies the templates into an adopted project.

**Tech Stack:** Windows PowerShell 5.1+, Markdown templates, existing PowerShell test harness, existing global installer.

## Global Constraints

- Preserve Lean Core: L0/L1 must never require product or UI records.
- `VERIFIED`, `PROXY`, and `ASSUMPTION` are evidence classes; `ASSUMPTION` cannot support a completion claim.
- UI work needs a visual source and real acceptance evidence; a template alone is not evidence.
- Do not install Waza, add a new agent, or create new `.smart-codex` state directories.
- Use `apply_patch` for edits, run tests on Windows PowerShell, and install globally only after the full suite passes.

---

### Task 1: Product/UI record primitives and templates

**Files:**
- Create: `src/ProductUiGates.psm1`
- Create: `tests/ProductUiGates.Tests.ps1`
- Create: `templates/project/decisions/product-decision-record.md`
- Create: `templates/project/evidence/ui-evidence-record.md`

**Interfaces:**
- `Get-ProductEvidenceLabel -HasDirectEvidence -HasObservableProxy` returns `VERIFIED`, `PROXY`, or `ASSUMPTION`.
- `Test-ProductDecisionRecord -Path` and `Test-UiEvidenceRecord -Path` return `{ Ok; Errors }`.

- [ ] **Step 1: Write failing tests** for label precedence, a complete temporary product record, a product record with an unlabelled success result, a complete temporary UI record, and a UI record missing visual source.
- [ ] **Step 2: Run** `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\ProductUiGates.Tests.ps1`; expect missing-module failure.
- [ ] **Step 3: Implement** the smallest PowerShell module that checks mandatory Markdown headings and accepts only `VERIFIED`, `PROXY`, or `ASSUMPTION` beside success evidence. Add templates with all required headings but no falsely completed evidence.
- [ ] **Step 4: Re-run** the test; expect `PASS: all assertions succeeded.`
- [ ] **Step 5: Commit** `src/ProductUiGates.psm1`, templates, and test as `feat: add product and UI evidence records`.

### Task 2: Project initialization and proportionate command gate

**Files:**
- Modify: `src/SmartCodex.Core.psm1`
- Create: `scripts/product-ui-check.ps1`
- Modify: `tests/SmartCodex.Core.Tests.ps1`
- Modify: `tests/ProductUiGates.Tests.ps1`

**Interfaces:**
- `Initialize-SmartProject` copies both new templates without overwriting an adopted project.
- `product-ui-check.ps1 -ProjectRoot <path> -RiskLevel L0|L1|L2|L3 [-RequiresProductDecision] [-IsUiWork] [-ProductDecisionPath <path>] [-UiEvidencePath <path>]` exits 0 only when selected controls pass.

- [ ] **Step 1: Write failing tests** that a new project has both templates, L1 succeeds without product/UI flags, and L2 UI fails when its evidence record lacks a visual source.
- [ ] **Step 2: Run** the two test files; expect template/script-related failure.
- [ ] **Step 3: Implement** template copying and the command gate. The script must reject L0/L1 flag escalation, validate selected L2/L3 record paths, and print selected risk/control status. It must not infer task type or silently manufacture evidence.
- [ ] **Step 4: Re-run** both tests; expect PASS.
- [ ] **Step 5: Commit** as `feat: add product and UI quality check`.

### Task 3: Router, policy, documentation, and regression guards

**Files:**
- Modify: `skills/smart-codex/SKILL.md`
- Modify: `constitution/smart-codex-policy.md`
- Modify: `docs/USAGE.md`
- Modify: `README.md`
- Modify: `tests/SmartCodex.Core.Tests.ps1`

- [ ] **Step 1: Write failing text assertions** for `Product Decision Lens`, `UI Quality Gate`, all three evidence labels, `three visual directions`, and an L0/L1 no-extra-gate statement.
- [ ] **Step 2: Run** Core test; expect failed assertions.
- [ ] **Step 3: Implement** concise routing: Product Decision Lens only for stated product/value triggers; UI Quality Gate only for L2/L3 material UI; source priority; one visual choice only if no source; real acceptance evidence; `ASSUMPTION` cannot prove success. Keep detailed checklists in templates/docs.
- [ ] **Step 4: Run** Core and global installer tests; expect PASS.
- [ ] **Step 5: Commit** as `feat: route product and UI quality gates`.

### Task 4: Verify, globally install, and record pilot boundary

**Files:**
- No additional production files unless a verification failure requires a scoped repair.

- [ ] **Step 1: Run** SmartCodex Core, Tool Readiness, Lean Core, ProductUiGates, and GlobalInstall test scripts plus `git diff --check`; expect all PASS.
- [ ] **Step 2: Run** `powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\install-global.ps1`, then verify global `SKILL.md` contains `UI Quality Gate`.
- [ ] **Step 3: Merge and push** only after the suite and installation verification pass.
- [ ] **Step 4: Record** that real product-decision and L2 UI pilots remain required before claiming the gates reduce rework.

## Plan self-review

Coverage: Task 1 makes evidence classes and record shape testable. Task 2 makes them available in adopted projects and enforces selected L2/L3 controls while proving L1 remains light. Task 3 exposes the routing rules. Task 4 validates and globally applies the update without claiming unrun pilots.

No placeholders: interfaces, commands, inputs, failure conditions, files, commits, and post-install verification are specified. No task adds a new agent, Waza dependency, or project-state directory.
