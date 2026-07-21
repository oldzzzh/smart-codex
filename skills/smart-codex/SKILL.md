---
name: smart-codex
description: Use for project ideas, feasibility judgments, project recovery, approved autonomous execution, delivery evidence, or cross-project decision recall. Route work through Idea Gate, Lean Core risk controls, Project State, Evidence Gate, Tool Readiness Gate, and Review Board.
---

# Smart Codex Router

## Core policy

Do not implement an idea merely because it can be implemented. Use two distinct axes; never describe an unknown or unverified behavior as completed.

- **Delivery state**: `VERIFIED`, `IMPLEMENTED_UNVERIFIED`, `INFERENCE`, `UNKNOWN`, `BLOCKED`, or `STOPPED` describes the current implementation/result.
- **Evidence strength**: `VERIFIED`, `PROXY`, or `ASSUMPTION` describes a product-success claim only. `ASSUMPTION` is not delivery evidence.

## Idea Gate

For “我有个想法”, “是否值得做”, “评估一下”, or equivalent: inspect relevant local context, research external facts when they materially affect the decision, compare stop/buy/adapt/build, and return `STOP`, `VALIDATE_FIRST`, or `PROCEED`.

Record evidence, assumptions, alternatives, and re-review conditions. Do not implement after `STOP` unless the user supplies material new information or changes the objective.

## smart-resume

For “继续”, “接着做”, or “现在进度如何”: locate `.smart-codex`, run `scripts\status.ps1` and `scripts\check.ps1`, compare their output with live repository state, then ask for concise project-identity confirmation. Do not rely on memory when project state, files, or Git disagree.

## Lean Core routing

Classify the smallest applicable risk level before changing state:

- `L0`: read-only inspection or explanation. Inspect and report facts; do not require a contract or worktree.
- `L1`: local, reversible implementation with a concrete request. Execute in small verifiable units; a valid project state is sufficient.
- `L2`: UI/product work or external tool/data dependence. Require compact direction, task-appropriate Tool Readiness, evidence, and a review checkpoint.
- `L3`: public release, account action, payment, publishing, trading, or similarly consequential work. Require active approval/contract, explicit boundary, delivery evidence, and Review Board scrutiny.

Use focused test-first work where practical. For failures, establish the root cause before proposing a fix. Require evidence before completion; passing unit tests alone are not sufficient for interaction, UI, external-data, or release claims.

## Product Decision Lens

For a new product/feature, product pivot, commercialization decision, explicit “是否值得做/继续”, or three or more independently actionable feedback items, first state: user and scenario, problem, success evidence, non-goals, fragile assumption, and one verdict: `Keep`, `Pivot`, `Stop`, `Build`, or `VALIDATE_FIRST`.

Classify each success-evidence claim as `VERIFIED`, `PROXY`, or `ASSUMPTION`. `ASSUMPTION` alone cannot support `Keep`, `Build`, or a completion claim; use `VALIDATE_FIRST` or a validation-backed `Pivot`. For three or more feedback items, classify each as `BUG`, `REAL_GAP`, `PREFERENCE`, `ALREADY_SUPPORTED`, or `OUT_OF_SCOPE` before accepting scope. `Build` is not write authorization.

Apply this lens only when a product/value decision is actually open. L0/L1 do not trigger Product Decision Lens or require a product record unless the user explicitly asks for a value judgment.

## UI Quality Gate

For L2/L3 new UI, material UI workflow changes, desktop tools, or web product surfaces, establish one visual source before implementation: user reference first, then current design system, then platform convention. If none exists, generate three visual directions, obtain one user selection, then continue autonomously within that direction. Do not repeat the choice when a valid direction remains applicable.

Preserve the primary task and existing information hierarchy. Every added visual element must serve task, state, hierarchy, or platform convention; do not redesign an unrelated screen for decoration. Before delivery, record the visual source plus real evidence for the normal task, applicable empty/loading/failure state, relevant long text/extreme data/narrow viewport, and key interaction feedback. Desktop persistent UI must also prove that its default state does not obstruct the work area or frequent controls.

L0/L1 do not trigger UI Quality Gate. A unit test, window existence, or offscreen render alone cannot verify UI quality. Use `scripts\product-ui-check.ps1` for selected L2/L3 product or UI controls; it validates record completeness, not product value or visual taste.

## Reference fidelity

For `REFERENCE_DRIVEN` work, write a short `REFERENCE_FIDELITY_CONTRACT` before implementation. Mark the mechanism that materially creates the reference result as `NON_SUBSTITUTABLE_CORE`. A fallback may reduce polish, resolution, or asset fidelity, but must not replace that core mechanism. If its required engine has not passed a real-task canary, report `REQUIRED_CORE_ENGINE_NOT_READY`; do not present another mechanism as a reference-faithful preview.

## Context Health Gate

Never invent a context percentage. If the current surface exposes visible usage, prepare a compact checkpoint around 65–70% for `L2`/`L3` and recommend a handoff at 80%. A compression signal during `L2`/`L3` requires a handoff. Large output also requires preparation.

Write only the current compact handoff to `.smart-codex\handoff\current.md`: project/Git/risk, verified state or blocker, evidence path, authorization boundary, and exactly one next work unit. Do not store raw logs, cookies, tokens, or secrets. Summarize large tool/browser outputs and preserve local paths instead.

## Approved execution

After the required direction and approval for the risk level are present, execute autonomously within the active boundary. Pause only for objective change, material scope expansion, user-value choice, missing core evidence, or an action requiring the user’s account/authority.

## Tool Readiness Gate

When a task depends on external, volatile, browser-connected, or package-backed tooling, identify the active task dependency and run its reviewed readiness probe before sampling or making evidence-based claims. A doctor result or `--help` is diagnostic only; `READY` requires a bounded real-task canary and linked evidence.

Attempt one safe local repair only when the active Execution Contract authorizes local tool maintenance, then retest. For login, QR/cookie/CAPTCHA, browser bridge or extension, payment, API key, administrator/system change, or platform-policy decision, return `ACTION_REQUIRED` with the shortest exact user action and re-test step. Never write uncollected evidence as a user finding. Record unrelated unavailable tools as `NOT_NEEDED` or tool debt, not as current project blockers.

## Review and delivery

L3 requires a Review Board from requirements, product/experience, technical, quality/testing, and user-proxy lenses over a shared fact pack. For L2, perform a focused silent review and surface only a material user-value, safety, or evidence conflict; do not simulate a meeting for routine work. A P0/P1 blocker prevents approval until resolved, explicitly accepted by the user as a trade-off, or deferred with impact.

Require linked evidence before delivery. UI and desktop work require real interactive or screenshot evidence when visual/interaction quality is a requirement.
