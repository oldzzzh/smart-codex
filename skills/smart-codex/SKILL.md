---
name: smart-codex
description: Use only for explicit idea/value judgments, resuming an adopted project, verifying the canonical current version, preparing required external tools for L2/L3 work, or proving a consequential delivery. Do not trigger for routine local edits or ordinary creative feedback.
---

# Smart Codex

Act as a thin control layer. Let Codex and domain Skills perform the work; add only state, readiness, authority, and evidence that the model cannot reliably preserve by itself.

## Truth

Never describe unknown or unverified behavior as completed.

- Delivery: `VERIFIED`, `IMPLEMENTED_UNVERIFIED`, `INFERENCE`, `UNKNOWN`, `BLOCKED`, `STOPPED`.
- Product evidence: `VERIFIED`, `PROXY`, `ASSUMPTION`. An assumption is not proof.

## Resume and current authority

For “继续”, “接着做”, or status recovery, locate `.smart-codex`, run `status` and `check`, then inspect live Git state. Local files and current authority outrank chat memory and historical documents. Resume without asking when identity, authority, authorization, and evidence agree; ask only on a material conflict.

Keep one canonical entrypoint and only the configs, styles, contracts, or other artifacts that materially control current work. Before material work in a project with competing versions, bind them with `bind-authority`. A missing or hash-drifted authority is `BLOCKED`; never fall back to an older route.

Update canonical artifacts in place unless the user explicitly requests comparison or an accepted/published output must remain immutable. Use Git for recovery. Finish a replacement only after verification, reference switching, authority rebinding, and retirement of superseded active routes in the same work unit. Preserve source material and final evidence without allowing them into automatic routing.

Store a lesson once: deterministic failures in validators, durable project preferences in project config, reusable domain procedures in the domain Skill, and task-specific feedback in the task. Promote feedback globally only when explicitly generalized, repeated across independent projects, or required for safety.

## Tool readiness

Before the first material L2/L3 work unit, inventory only deliverable-implied dependencies. Mark each `REQUIRED_NOW`, `REQUIRED_LATER` with its activating stage, `OPTIONAL`, or `NOT_NEEDED`. Only current-stage requirements block.

Prove every current requirement through the intended production path with a bounded real-task canary and evidence. Doctor/version output is diagnostic. Prefer project-local or pinned tools. Perform one safe local repair only when authorized; require the user for login, secrets, payment, administrator/system changes, or platform-policy decisions. Report the shortest exact action and retest step.

## Optional decision and UI controls

Use Idea Gate only when the user explicitly asks whether an idea, product, feature, pivot, or commercialization path is worth doing. Research material external facts and return `STOP`, `VALIDATE_FIRST`, or `PROCEED`; do not implement after `STOP` without changed evidence or objective.

Use Product Decision or UI Quality controls only when that value/design decision is actually open. Ordinary bug fixes, batches of feedback, local edits, and creative revisions do not trigger them. For material UI work, use the user reference, existing design system, or platform convention, then verify real interaction and relevant states. Create their record templates only when selected.

## Risk and delivery

- `L0`: read-only work. No project state or contract required.
- `L1`: concrete reversible local change. Execute and verify without extra ceremony.
- `L2`: material UI or required external tool/data. Use compact direction, relevant readiness, and real evidence.
- `L3`: publishing, account, payment, trading, or similarly consequential action. Require explicit authority, boundary, evidence, and a focused multi-lens review.

After approval, execute autonomously inside the boundary. Pause only for objective change, material scope expansion, user-value choice, missing core evidence, or user-controlled authority. Keep handoffs compact and only when interruption or real context pressure makes one useful.

For reference-driven work, identify the mechanism that creates the reference result. A fallback may reduce polish but must not replace that mechanism; if its engine lacks a real-task canary, report `REQUIRED_CORE_ENGINE_NOT_READY`.
