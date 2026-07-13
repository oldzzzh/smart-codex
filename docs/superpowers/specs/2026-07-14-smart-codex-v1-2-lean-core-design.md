# Smart Codex v1.2 Lean Core design

## Decision

Smart Codex v1.2 becomes the single default control layer for the user's Codex work. It replaces the default reliance on the full Superpowers workflow with a short, risk-based policy. It preserves the useful safety properties—test intent, root-cause debugging, and evidence before delivery—without requiring every task to load a long chain of planning, worktree, review, and finishing instructions.

The model is expected to use GPT-5.6-level reasoning for normal planning and implementation. Lean Core supplies durable boundaries and state that model capability alone does not provide: project identity, user authorization, tool readiness, evidence records, and explicit stop conditions.

## Problem

The installed Superpowers set is strong but over-broad for this user's workflow. Its default rules can turn small changes into repeated design confirmations, long documents, worktree setup, staged commits, and closing menus. That increases latency and token use, while duplicating Smart Codex v1 controls such as Idea Gate, Execution Contract, Evidence Gate, Review Board, and Tool Readiness.

Removing all process discipline would repeat earlier failure modes: premature implementation, unverified external tools, and claims of completion based only on tests. The required change is selective compression, not abandoning verification.

## Goals

1. Make Smart Codex the only default workflow router for projects, recovery, research-dependent work, and delivery.
2. Use the smallest control level that matches task risk and reversibility.
3. Preserve three non-negotiable engineering behaviors in short form:
   - write or update a focused regression test before a behavior-changing fix when practical;
   - diagnose unexpected failures from evidence before changing code or configuration;
   - run current verification before claiming a result works or is complete.
4. Keep high-risk work evidence-driven: external data, browser/account state, UI quality, new projects, release actions, and material architecture changes still receive explicit gates.
5. Reduce automatic document creation, approval prompts, tool calls, and context load for routine work.
6. Avoid silently removing external capabilities or user-created skills.

## Non-goals

- No claim that GPT-5.6 makes tests, source inspection, or real-environment verification unnecessary.
- No removal of domain skills, external-tool skills, or project-local instructions merely because they use prompt text.
- No automatic uninstall of Superpowers during v1.2 implementation.
- No loss of existing `.smart-codex` state, readiness records, or evidence.
- No change to account, browser, deployment, payment, or publishing authorization boundaries.

## Risk levels

| Level | Examples | Required control | User interruption |
|---|---|---|---|
| L0: routine | Read-only inspection, explanation, formatting, a plainly reversible local correction | State intent, inspect relevant context, verify result proportionately | Never, unless ambiguity changes the objective |
| L1: bounded implementation | Isolated bug fix, small feature in an existing project, deterministic local refactor | State files to change, focused test/verification, concise delivery evidence | Only for objective or scope change |
| L2: material change | New workflow, external dependency, data source, UI behavior, schema, cross-project change | Compact requirements/design record, execution contract, readiness when applicable, light Review Board | Before implementation direction is locked |
| L3: high impact | New project, public release, payments/accounts, trading, destructive operation, complex UI product surface | Full Idea Gate or design approval, full Review Board, real-environment evidence, explicit release acceptance | Required at defined decision boundaries |

Risk is determined by user impact and reversibility, not by code size. A one-line change to an account flow can be L3; a 200-line internal refactor can be L1.

## Lean Core lifecycle

### 1. Route

Smart Codex classifies the task as L0–L3 after reading the active repository/context. It explains the selected level in one sentence only when the level changes user interaction or authorization.

### 2. Authorize

- L0 and L1 work may proceed from the user's concrete request.
- L2 requires a compact approved direction: outcome, non-goals, acceptance evidence, allowed write scope, and stop conditions.
- L3 uses the current requirements/design approval model and a full Execution Contract.

An existing valid contract may cover multiple L1/L2 work units until its stated expiry or a material scope change.

### 3. Execute

Within scope, Codex works autonomously. It does not ask for approval before every file edit, test, or safe local repair. It stops only for objective change, material scope expansion, user-value choice, user-controlled access/security action, or missing core evidence.

### 4. Verify

Every changed behavior receives proportionate evidence. L1 requires the nearest relevant test or direct behavior check. L2/L3 must map stated acceptance criteria to evidence. UI work requires real interactive or screenshot evidence; external evidence work requires a `READY` Tool Readiness canary.

### 5. Record and resume

For adopted projects, Smart Codex updates compact state/evidence records. On “继续”, it reconstructs the project from local state, Git, and recent evidence, then confirms identity only when more than one plausible project or conflicting state exists. It must not force a confirmation for an unambiguous active project.

## Context Health Gate

Smart Codex does not claim to know an exact context percentage when the active
Codex surface does not expose one. It uses a visible usage estimate when
available and otherwise treats repeated large tool output, a long multi-step
history, or an observed compression/reset as context-health signals.

| State | Trigger | Required behavior |
|---|---|---|
| Normal | Context is healthy. | Continue normally. |
| Prepare | Visible usage is approximately 65–70%, or the task has accumulated substantial tool output. | Quietly prepare a compact project checkpoint; do not interrupt L0/L1 work. |
| Handoff recommended | Visible usage is approximately 80%, or context quality is at risk. | Finish the current atomic step, write/update the handoff record, and tell the user to open the corresponding project task and say “继续”. |
| Handoff required | Compression/reset occurred, or a high-risk L2/L3 action would begin without reliable context. | Do not begin the new high-risk action. Produce a copy-pasteable handoff and wait for the user to continue in the new project task. |

Smart Codex must not automatically create or switch the user's Codex task. It
may prepare the record autonomously, but task navigation remains visible and
user-controlled.

The handoff is deliberately small and must contain only:

1. project path, Git branch/status, and current risk level;
2. verified completed work and current blocker/truth label;
3. latest verification command/result or evidence path;
4. active authorization boundary and any required user action;
5. exactly one intended next work unit.

It must not duplicate full chat history, raw logs, cookies, tokens, or large
research outputs. For L0/L1 work, Smart Codex may complete the current small
task rather than forcing a window change. For L2/L3 work, the Prepare and
Handoff thresholds are mandatory when their signals are available.

### Context preservation before the threshold

The gate also controls preventable context growth. For L2/L3 work, Codex must:

- cap terminal and browser output to the task-relevant excerpt, save full
  machine-local logs by path when needed, and report counts/paths rather than
  pasting raw output into the conversation;
- read long documents, web pages, and repository output in targeted sections
  rather than loading them wholesale;
- checkpoint before an unusually expensive action such as broad repository
  search, multi-source research, large browser extraction, image-heavy review,
  or bulk test output;
- define an atomic step as one independently verifiable code change, probe, or
  decision record. It may not keep extending the step merely to avoid handoff.

These are context-saving defaults, not a reason to omit evidence. Full output
remains available locally at the recorded path when inspection is required.

### Handoff storage and recovery

For an adopted project, the checkpoint is written to
`.smart-codex\handoff\current.md` and atomically replaces the prior current
handoff. It is a durable project record, but must remain small enough to read
in a fresh task. Sensitive operational details belong only in ignored
`.smart-codex\private\` records and are referenced, never copied into the
handoff.

For non-project work, Codex emits the same compact handoff directly in the
conversation. The user starts the corresponding task and says “继续”; Smart
Codex reads the project handoff first, then verifies it against Git and live
state before resuming.

## Replacement for Superpowers defaults

| Previous default behavior | Lean Core replacement |
|---|---|
| Always invoke a broad meta-skill before responding | Smart Codex routes only project/research/implementation work; simple questions receive direct answers. |
| Mandatory brainstorming for every modification | L2/L3 only; L0/L1 use a concise execution intent. |
| Separate long implementation plan for every multi-step task | L2/L3 only; L1 uses a short checklist in the response or project state. |
| Mandatory worktree for every feature | Use isolated worktrees for material/risky work or dirty main branches; do not create one for every safe L1 fix. |
| Multiple end-of-task menus | Deliver verified result and next action directly; ask only when a real choice remains. |
| Separate long skills for test/debug/verify | Embed short, testable Lean Core rules and keep the full documents as optional archived references. |

## Essential safeguards

### Test-first intent

For a behavior-changing bug fix or new feature, create the smallest focused failing test before the production change where a deterministic test is practical. Exceptions—generated assets, pure documentation, one-off environment diagnosis, or unavailable test harness—must be stated and replaced with the nearest reproducible verification.

### Root-cause first

For an unexpected failure, capture the error, reproduce it, inspect the relevant environment/configuration boundary, state one hypothesis, then change one variable. Do not stack speculative fixes.

### Evidence before completion

Before a completion claim, run the command or real-environment check that proves it. If it cannot be run, use `IMPLEMENTED_UNVERIFIED`, `BLOCKED`, or `UNKNOWN` rather than completion language.

## Skill policy after v1.2

### Keep as active capabilities

- Smart Codex, Agent Reach, search-social-content, OpenAI Docs, Playwright, screenshot, speech, transcribe;
- the stock-research skills; and
- one canonical copy of HyperFrames/media-use when the user has an active HTML video/motion-graphics need.

These skills expose tools, scripts, domain contracts, or external integration rather than merely prescribing generic reasoning.

### Archive or disable from default routing

- `web-project-workflow` remains archived because Lean Core + project-specific UX/testing instructions cover its role.
- The duplicate `.agents\skills` HyperFrames/media-use mirror remains archived; `.codex\skills` is canonical.
- Superpowers remains installed but is treated as optional reference material during v1.2 pilot. Smart Codex must remove wording that requires it as a dependency before any uninstall decision.

### Retirement decision

After three successful Lean Core pilots—one L1 local implementation, one L2
external-tool/data task, and one L3 UI/product task—review whether the three
essential safeguards were actually applied and whether any failure would have
been prevented by the full Superpowers chain. Only then may the user authorize
plugin-level Superpowers removal. Before removal, identify whether the plugin
is user-managed, bundled, or cache-managed; do not delete Codex-managed cache
or bundled content as a cleanup shortcut. The archived copy is retained until
that decision.

## Implementation outline

1. Update Smart Codex router and policy with the L0–L3 routing table and the three short safeguards.
2. Add tests that assert L1 does not require a design document, while L2/L3 still require their respective records.
3. Update project templates/state to carry a current risk level and compact next-work verification fields.
4. Add a `lean-check.ps1` command that reports missing authorization, readiness, and evidence for the selected risk level.
5. Run three pilots: an L1 local maintenance task, an L2 external-tool/data task, and an L3 UI/product task. Record friction, number of user interruptions, handoff/recovery success, large-output avoidance, token/tool-overhead proxies, and delivery evidence.
6. Review results with the user before deactivating the full Superpowers plugin.

## Acceptance criteria

v1.2 Lean Core is accepted only if:

1. A routine L1 task can be completed without a design document, worktree, or repeated approval prompts while still producing a focused verification result.
2. An L2 task with an external tool runs Tool Readiness before using collected data.
3. An L3 UI/product task retains requirements/design approval, Review Board, and real visual evidence.
4. A deliberately introduced failing test is detected by the L1 flow before a completion claim.
5. A project resume with unambiguous state proceeds without redundant identity confirmation, while conflicting state still requires clarification.
6. The current Smart Codex test suite and new Lean Core tests pass on Windows PowerShell.
7. A simulated near-limit L2/L3 state writes a compact handoff record before a new high-risk action; an L1 task can finish its current atomic verification without an unnecessary interruption.
8. A resume test proves that `handoff\current.md` plus live Git/project state is enough to continue one L2/L3 work unit without relying on full chat history.
9. Pilot records show bounded output summaries and local evidence paths for large external/tool results instead of raw transcript dumps.

## Rollback

Lean Core changes are versioned in the Smart Codex repository. If a pilot reveals lower quality or unsafe autonomy, restore the v1.1 router/policy and retain all project state/evidence. Archived skills are not deleted during v1.2, so re-enabling a prior workflow is reversible.
