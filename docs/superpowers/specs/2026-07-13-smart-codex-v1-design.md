# Smart Codex v1 design

## 1. Decision

Smart Codex v1 is a local, Windows-first control layer for the user's Codex work. It is not a new coding agent, dashboard, or multi-agent framework. It coordinates existing Codex capabilities so that a project can be assessed, approved, executed, verified, stopped, and resumed with evidence.

The system is intentionally small:

- one global `smart-codex` routing skill;
- a central source repository at `C:\Users\18579\Documents\smart codex`;
- small, project-local state under `.smart-codex\`;
- PowerShell-based bootstrap and health-check scripts with no new runtime dependencies.

## 2. Problem

The user works across local Windows projects in quantitative research, video production, independent sites, and Codex automation. Current Codex capabilities and installed skills are strong but fragmented. A task can start too quickly, drift from the original intent, rely on chat memory rather than project facts, or be called complete based on code/tests while real product behavior remains unverified.

The Codex Usage HUD failure is the primary regression case. It showed that an implementation can have a reader, UI, tests, and a running window while still failing the actual product need: non-intrusive daily use with reliable data, tray interaction, single-instance behavior, and visual fit.

## 3. Goals

1. Accept a natural-language idea such as “我有个想法，帮我判断是否值得做”, actively research it, and return one of: stop, validate cheaply first, or proceed.
2. Give Codex a duty to recommend stopping when evidence does not support a project; implementation must not begin until the user changes the premises or approves a viable direction.
3. Support lazy delivery: after normal requirements and design approval, Codex executes autonomously within an explicit contract and interrupts only for defined boundary events.
4. Restore work reliably when the user says “继续” in a project window, using local state plus live repository evidence rather than chat memory alone.
5. Require evidence for completion, including real-environment checks when the task needs them.
6. Reuse existing skills and tools instead of recreating research, planning, test, browser, or domain workflows.
7. Keep all v1 artifacts local, readable, Windows-compatible, and free of secrets.

## 4. Non-goals

- No desktop/web dashboard or HUD.
- No general multi-agent swarm or permanent background agents.
- No replacement for Superpowers, domain skills, Codex memory, or existing browser/research tools.
- No automatic publishing, payments, trading, account actions, or destructive cleanup.
- No claim that instructions or state files provide absolute technical prevention of every bad tool call.
- No global model/configuration change in v1.

## 5. Operating principles

### 5.1 Approval model

For normal or high-risk work, there are two pre-execution approvals:

1. **Requirements approval:** objective, non-goals, success criteria, and research conclusion are accepted.
2. **Design approval:** solution direction, scope, risks, validation method, and execution contract are accepted.

After that, Codex works autonomously within the contract. It must pause only when a boundary event occurs:

- the objective or non-goals need to change;
- implementation requires material scope expansion, a paid service, an account, an external release, or a new high-impact dependency;
- a decision depends primarily on user preference or business judgment;
- a core requirement cannot be verified in the real environment;
- the contract is missing, expired, or contradicted by live project evidence.

Low-risk tasks may combine the two approvals into a single compact contract. High-risk work may add a release/acceptance checkpoint.

### 5.2 Truth labels

Every decision and delivery uses exactly one of these labels for a claim:

- `VERIFIED`: supported by command output, screenshot, runtime evidence, source material, or direct user confirmation.
- `IMPLEMENTED_UNVERIFIED`: code or configuration exists but real behavior is not yet proven.
- `INFERENCE`: reasoned conclusion from evidence; its assumptions are named.
- `UNKNOWN`: not established; it cannot be presented as completion.
- `BLOCKED` or `STOPPED`: work is paused or rejected with the reason and re-entry condition.

### 5.3 Memory hierarchy

Generated Codex memories are useful context, but never the source of truth for a project. The order of authority is:

1. explicit current user instruction;
2. approved contract and current project state;
3. live repository/runtime evidence;
4. project documentation and decision records;
5. generated memories and chat history.

## 6. Architecture

```text
Global Codex guidance
        |
global smart-codex skill (route and policy)
        |
        +-- central source repo: templates, registry, cases, scripts
        |
        +-- project-local .smart-codex: contract, state, decisions, evidence
        |
        +-- existing skills/tools: research, Superpowers, browser, test, domain skills
```

### 6.1 Global layer

The global layer adds a small routing rule to the existing global Codex guidance and installs one global skill named `smart-codex`.

The skill recognizes these intents:

- idea assessment: “我有个想法”, “是否值得做”, “评估一下”;
- project recovery: “继续”, “接着做”, “现在进度如何”;
- approved execution: “开始做”, “按设计实现”, “继续执行”;
- delivery/review: “验收”, “完成了吗”, “帮我检查”.

It does not implement every workflow itself. It selects and invokes existing capability when appropriate, then records the required Smart Codex state.

### 6.2 Central source repository

The Smart Codex repository is the source for versioned templates, scripts, instructions, regression cases, and the cross-project index. It contains no project source code or secrets.

Proposed layout:

```text
smart codex/
  constitution/
  skills/smart-codex/
  templates/
  registry/ideas/
  registry/projects/
  cases/
  scripts/
  docs/
```

`registry/ideas/` stores one Markdown decision record per idea. A compact index can be regenerated, rather than making one shared JSON file the only source of truth.

### 6.3 Project-local layer

An adopted project receives this small directory:

```text
<project>/.smart-codex/
  manifest.json
  state.json
  contracts/
  decisions/
  evidence/
  private/             # ignored; never committed
```

JSON is used for machine-checked state because PowerShell can read it without new dependencies. Human-facing design, decision, and evidence records remain Markdown.

`manifest.json` identifies the project and policy version. `state.json` records only current facts: stage, verified baseline, active contract, blockers, next intended work unit, and last verification timestamp. It must not contain tokens, passwords, API keys, or raw account data.

## 7. Lifecycle

### 7.1 Idea Gate

The idea workflow produces a decision record before a project is opened or expanded:

1. Restate the underlying problem, desired outcome, constraints, and unknowns.
2. Inspect relevant local context.
3. Research relevant products, GitHub projects, official documentation, and public user feedback when external facts materially affect the decision.
4. Compare build, buy, adapt, and stop options.
5. Return `STOP`, `VALIDATE_FIRST`, or `PROCEED` with evidence, assumptions, costs, alternatives, and conditions that would trigger a re-review.
6. Write the decision record to the central registry after the user sees the conclusion.

`STOP` is a valid successful outcome. It prohibits implementation unless the user offers material new information or explicitly changes the objective.

### 7.2 Requirements and design

For `PROCEED`, the skill creates a compact requirements record and design record. The user approves both before implementation unless the task qualifies as low-risk.

The design record must state:

- intended user outcome and non-goals;
- alternatives considered and why the selected option wins;
- expected files or systems affected;
- dependency, Windows, data, account, and rollback risks;
- acceptance evidence for code, behavior, environment, and user outcome;
- the execution contract.

### 7.3 Execution Contract

The contract is the authorization boundary. It contains:

- allowed write paths and systems;
- allowed tool categories: local read/write, internet research, local process, dependency install, browser automation;
- explicitly disallowed actions;
- success criteria;
- stop conditions;
- whether a review board is mandatory;
- expiry or re-review condition after material scope change.

The current Codex environment is configured with broad filesystem access and no per-command approval. Therefore v1 treats the contract as an auditable behavioral gate, enforced through a required preflight check and instructions. It does not falsely claim an OS-enforced sandbox.

### 7.4 Execution and tool routing

Within a valid contract, Smart Codex routes rather than duplicates:

| Need | Preferred existing capability |
|---|---|
| feature design or creative change | Superpowers brainstorming, then writing-plans |
| implementation tests | Superpowers test-driven-development |
| failures or regressions | Superpowers systematic-debugging |
| completion claim | Superpowers verification-before-completion |
| official OpenAI/Codex facts | openai-docs |
| GitHub/public-web research | agent-reach and web tooling |
| browser and UI testing | Chrome, Browser, Playwright, screenshot, Computer Use |
| videos, stocks, documents, sheets | the existing domain skill selected by task type |

Each important tool choice is briefly recorded as: question -> selected tool -> evidence produced -> remaining uncertainty.

### 7.5 Evidence Gate

Completion requires a linked evidence record, not merely a summary. Every applicable success criterion must map to:

- the validation action;
- result and time;
- evidence location;
- conclusion label;
- unresolved limitation.

Verification has four applicable layers:

1. static: code, structure, tests;
2. behavior: feature path performs the required action;
3. environment: it works in the user's real Windows/runtime context;
4. outcome: it satisfies the user-facing objective.

UI and desktop work require real screenshots or direct interactive evidence where visual/interaction quality is a requirement. Offscreen rendering and a passing unit test are insufficient by themselves.

### 7.6 Resume

When the user says “继续” inside a project window, Smart Codex:

1. identifies the working directory and project manifest;
2. reads local state and active contract;
3. checks Git status and the latest relevant evidence;
4. reports project, last verified state, blocker, and intended next work in a concise confirmation;
5. proceeds autonomously only if the contract still applies and the user confirms the project identity.

Conflicting state is reported as a conflict, not silently resolved from memory.

## 8. Review Board

The Review Board is a structured, evidence-driven project meeting. It is not a claim that several real people or real users were consulted.

It reviews a shared fact pack: user requirements, non-goals, research sources, project state, designs, runtime evidence, and known unknowns. Every observation is tagged with a truth label.

### 8.1 Review lenses

| Lens | Mandatory question |
|---|---|
| requirements | Did the proposal preserve the actual user need and non-goals? |
| product/experience | Is the workflow understandable, low-friction, and faithful to explicit references? |
| technical | Is it feasible, maintainable, compatible, and grounded in real data/dependencies? |
| quality/testing | What could look complete while still failing, and what evidence is missing? |
| user proxy | Would the intended user receive daily value at an acceptable effort cost? |

The user proxy may use real feedback, comments, tests, or research when available. Without that evidence it is explicitly a proxy and may not be presented as actual user validation.

### 8.2 Trigger levels

- no board: obvious, low-risk correction inside a valid contract;
- light board: requirements, technical, and quality lenses for ordinary features;
- full board: new projects, UI/desktop tools, external dependencies, data sources, material architecture, and final delivery;
- evidence-enhanced full board: commercial/user-value questions require external research before the user-proxy review.

A P0/P1 blocker raised by any lens blocks approval until resolved, accepted by the user as a trade-off, or explicitly deferred with impact.

V1 runs these lenses sequentially within the router skill to control cost and maintain a common fact base. Independent subagents are a later option only after v1 produces reliable records and a measured need for additional independence.

## 9. Tooling and installation

V1 uses Windows PowerShell 5.1+ and standard JSON/Markdown handling. It introduces no package manager, Python dependency, database service, cloud service, or API key.

Planned scripts:

- `install-global.ps1`: installs or updates the one global skill and minimal global guidance integration after showing the exact target files;
- `init-project.ps1`: performs a read-only audit first, then creates `.smart-codex\` only after confirmation;
- `status.ps1`: prints the concise recoverable project state;
- `check.ps1`: checks state schema, contract status, evidence coverage, and policy version;
- `uninstall-global.ps1`: removes only Smart Codex-owned global files and guidance markers.

No script may overwrite an existing `AGENTS.md`, unrelated skill, project configuration, or user state silently. All installation and removal actions must be idempotent and print the paths affected.

## 10. Regression cases and acceptance criteria

The first regression case is the Codex Usage HUD failure. The v1 control layer must demonstrate that it would have caught:

- lack of approved design before implementation;
- expansion from compact HUD to unrequested robot mode;
- unverified reader data;
- missing tray, refresh, single-instance, old-process, and real-desktop checks;
- confusing “test passed” with user acceptance;
- failure to stop when the core product direction was rejected.

V1 is accepted only when it can pass two live pilots:

1. an idea assessment that ends in either a justified stop or a low-cost validation plan;
2. a small approved project change that is resumed after interruption and delivered with a complete evidence record.

Success means the pilot records are useful enough for the user to identify the decision, authorization, current truth, and next action without reading the full chat. It does not mean the system has eliminated all user judgment or agent failure.

## 11. Deferred work

- Hard lifecycle hooks, only after exact Codex hook semantics are verified and a safe prototype proves they do not block normal work incorrectly.
- Model-reasoning configuration changes, only after the first pilots establish that workflow evidence is insufficient at the current setting.
- A UI dashboard, only after the text/state workflow is used successfully and a real retrieval problem remains.
- Parallel review agents, only after sequential review proves insufficient on high-risk work.
- External database, sync service, or cloud collaboration.

## 12. Rollback

Smart Codex can be removed without affecting project source code:

1. uninstall the global `smart-codex` skill and its marked global guidance block;
2. retain or remove each project's `.smart-codex\` folder by explicit user choice;
3. keep central decision records as plain Markdown, readable without the skill;
4. do not modify existing domain skills, Superpowers, global permissions, or model configuration in v1.

