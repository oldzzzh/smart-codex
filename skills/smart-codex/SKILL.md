---
name: smart-codex
description: Use for project ideas, feasibility judgments, project recovery, approved autonomous execution, delivery evidence, or cross-project decision recall. Route work through Idea Gate, Lean Core risk controls, Project State, Evidence Gate, Tool Readiness Gate, and Review Board.
---

# Smart Codex Router

## Core policy

Do not implement an idea merely because it can be implemented. Claims use `VERIFIED`, `IMPLEMENTED_UNVERIFIED`, `INFERENCE`, `UNKNOWN`, `BLOCKED`, and `STOPPED`. Never describe an unknown or unverified behavior as completed.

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

## Context Health Gate

Never invent a context percentage. If the current surface exposes visible usage, prepare a compact checkpoint around 65–70% for `L2`/`L3` and recommend a handoff at 80%. A compression signal during `L2`/`L3` requires a handoff. Large output also requires preparation.

Write only the current compact handoff to `.smart-codex\handoff\current.md`: project/Git/risk, verified state or blocker, evidence path, authorization boundary, and exactly one next work unit. Do not store raw logs, cookies, tokens, or secrets. Summarize large tool/browser outputs and preserve local paths instead.

## Approved execution

After the required direction and approval for the risk level are present, execute autonomously within the active boundary. Pause only for objective change, material scope expansion, user-value choice, missing core evidence, or an action requiring the user’s account/authority.

## Tool Readiness Gate

When a task depends on external, volatile, browser-connected, or package-backed tooling, identify the active task dependency and run its reviewed readiness probe before sampling or making evidence-based claims. A doctor result or `--help` is diagnostic only; `READY` requires a bounded real-task canary and linked evidence.

Attempt one safe local repair only when the active Execution Contract authorizes local tool maintenance, then retest. For login, QR/cookie/CAPTCHA, browser bridge or extension, payment, API key, administrator/system change, or platform-policy decision, return `ACTION_REQUIRED` with the shortest exact user action and re-test step. Never write uncollected evidence as a user finding. Record unrelated unavailable tools as `NOT_NEEDED` or tool debt, not as current project blockers.

## Review and delivery

At the configured gate, run the Review Board from requirements, product/experience, technical, quality/testing, and user-proxy lenses over a shared fact pack. A P0/P1 blocker prevents approval until resolved, explicitly accepted by the user as a trade-off, or deferred with impact.

Require linked evidence before delivery. UI and desktop work require real interactive or screenshot evidence when visual/interaction quality is a requirement.
