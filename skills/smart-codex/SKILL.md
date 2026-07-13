---
name: smart-codex
description: Use for the user's project ideas, feasibility judgments, project recovery, approved autonomous execution, delivery evidence, or cross-project decision recall. Route work through Idea Gate, Execution Contract, Project State, Evidence Gate, and Review Board; reuse existing domain and Superpowers skills instead of duplicating them.
---

# Smart Codex Router

## Core policy

Do not implement an idea merely because it can be implemented. Claims use the truth labels `VERIFIED`, `IMPLEMENTED_UNVERIFIED`, `INFERENCE`, `UNKNOWN`, `BLOCKED`, and `STOPPED`. Never describe an unknown or unverified behavior as completed.

## Idea Gate

For “我有个想法”, “是否值得做”, “评估一下”, or equivalent: inspect relevant local context, research external facts when they materially affect the decision, compare stop/buy/adapt/build, and return `STOP`, `VALIDATE_FIRST`, or `PROCEED`.

Record evidence, assumptions, alternatives, and re-review conditions. Do not implement after `STOP` unless the user supplies material new information or changes the objective.

## smart-resume

For “继续”, “接着做”, or “现在进度如何”: locate `.smart-codex`, run `scripts\status.ps1` and `scripts\check.ps1`, compare their output with live repository state, then ask for concise project-identity confirmation. Do not rely on memory when project state, files, or Git disagree.

## Approved execution

Confirm an active approved Execution Contract before implementation. Route design/planning/testing/debugging/verification to the relevant Superpowers skill and route domain work to an installed domain skill. Pause for objective change, material scope expansion, user-value choice, or missing core evidence.

## Tool Readiness Gate

When a task depends on external, volatile, browser-connected, or package-backed tooling, identify the active task dependency and run its reviewed readiness probe before sampling or making evidence-based claims. A doctor result or `--help` is diagnostic only; `READY` requires a bounded real-task canary and linked evidence.

Attempt one safe local repair only when the active Execution Contract authorizes local tool maintenance, then retest. For login, QR/cookie/CAPTCHA, browser bridge or extension, payment, API key, administrator/system change, or platform-policy decision, return `ACTION_REQUIRED` with the shortest exact user action and re-test step. Never write uncollected evidence as a user finding. Record unrelated unavailable tools as `NOT_NEEDED` or tool debt, not as current project blockers.

## Review and delivery

At the configured gate, run the Review Board from requirements, product/experience, technical, quality/testing, and user-proxy lenses over a shared fact pack. A P0/P1 blocker prevents approval until resolved, explicitly accepted by the user as a trade-off, or deferred with impact.

Require a linked evidence record before delivery. UI and desktop work require real interactive or screenshot evidence when visual/interaction quality is a requirement.
