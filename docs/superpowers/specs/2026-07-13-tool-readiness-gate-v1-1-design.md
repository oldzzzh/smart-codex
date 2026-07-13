# Smart Codex v1.1 Tool Readiness Gate design

## 1. Decision

Smart Codex v1.1 adds a **Tool Readiness Gate**. It makes tool usability a
task-level, evidence-backed requirement rather than assuming that an installed
command, a green doctor result, or a README example proves the tool can do the
current job.

The default policy is **safe scoped self-repair**:

- Codex automatically repairs a Smart-Codex-owned wrapper, a discovered
  command-path issue, a tool-local dependency, or a documented compatible
  invocation when the repair is reversible, free, and does not expose or create
  account credentials.
- Codex asks the user for a short, exact action when the path needs a login,
  QR scan, cookie, browser extension, CAPTCHA, paid service, administrator
  privilege, WSL/Docker, a system-wide install, API key, or a platform/legal
  decision.
- Codex never fabricates research evidence when the readiness gate is blocked.

This is a v1.1 extension of Smart Codex, not a new crawler platform or a
promise that every external site can be accessed.

## 2. Problem and regression evidence

The mini-program validation pilot exposed two distinct failures:

1. The global `search-social-content` wrapper passed MediaCrawler the obsolete
   option `--max_comments_count_single_note`. The installed upstream CLI exposes
   `--max_comments_count_singlenotes`; the wrapper therefore could not collect
   a real Xiaohongshu sample.
2. Agent Reach's capability doctor did not prove that Reddit research was
   usable for this task. A real minimal Reddit search through OpenCLI reached
   `BROWSER_CONNECT`: the Browser Bridge extension was not connected.

The existing system correctly refused to present uncollected user feedback as
evidence. That is necessary, but insufficient: it did not turn the failures
into a structured readiness diagnosis, bounded self-repair, user action, or
candidate-replacement decision.

## 3. Goals

1. Before an approved task relies on an external or volatile tool, prove the
   smallest real task path is usable.
2. Distinguish installation, interface compatibility, runtime dependencies,
   account/bridge state, and a minimal real result; no one layer substitutes
   for another.
3. Repair safe, in-scope local failures once, retest them, and record what
   changed.
4. Turn user-required blockers into one concise action with a precise reason
   and re-test command.
5. If no verified path works, research replacement candidates, sandbox-test
   them before adoption, and preserve the truth label `BLOCKED` until a real
   sample succeeds.
6. Keep dormant, unrelated tool problems out of the active project blocker
   list while retaining them as visible tool debt.
7. Protect secrets, login sessions, account data, and platform compliance
   boundaries.

## 4. Non-goals

- No blanket automatic repair of every failing line in `agent-reach doctor`.
- No automatic login, QR scan, cookie export, CAPTCHA handling, extension
  enablement, paid subscription, or third-party account creation.
- No automatic installation of a random GitHub scraper merely because a first
  tool failed.
- No bypass of website terms, access controls, rate limits, or privacy rules.
- No assertion that a successful `--help` command proves data collection.
- No cloud telemetry, credential store, permanent daemon, or new database.

## 5. Readiness model

### 5.1 Scope selection

The router applies the gate only when the task materially depends on a tool
whose behavior can drift or whose environment is stateful: external-data
collection, browser bridge, platform connector, local runtime, package-backed
CLI, UI automation, deployment, or hardware/device integration.

It first records the task need in plain language, for example:

> Collect a bounded, reproducible sample of public Xiaohongshu comments for
> the current game-validation question.

Only tools that could satisfy that need become **active dependencies**. A
failing but unrelated connector is recorded as `NOT_NEEDED` for this task and
may be added to a separate tool-debt record; it must not stop delivery.

### 5.2 Readiness states

Each active dependency has exactly one current state:

| State | Meaning | Delivery consequence |
|---|---|---|
| `READY` | The declared minimal real-task probe succeeded and produced the required bounded evidence. | The tool may be used within the contract. |
| `REPAIRING` | A safe, scoped repair is being attempted. | Do not treat it as evidence yet. |
| `ACTION_REQUIRED` | The shortest viable path needs a user-controlled account, browser, security, system, cost, or policy action. | Stop only the dependent work item and show the exact action. |
| `BLOCKED` | No verified path currently satisfies the need. | Do not make the dependent claim or synthesize missing evidence. |
| `NOT_NEEDED` | The tool is not required by the active task. | It is not a current delivery blocker. |

`READY` expires when the declared freshness period ends, the wrapper/upstream
interface changes, the user changes the task need, or the last successful
probe used a stateful account/bridge that may no longer be available.

### 5.3 Required probe layers

A readiness record contains all applicable layers. Passing a lower layer does
not waive a higher one.

1. **Presence:** the selected executable, path, or local source exists.
2. **Invocation:** the real runtime can launch the selected tool. For a
   `uv`-managed MediaCrawler, the probe is `uv run main.py --help`, not an
   unrelated system Python command.
3. **Compatibility:** the wrapper parameters and expected outputs match the
   installed tool's live CLI/source interface.
4. **Access:** bridge, login, extension, account, or network state permits the
   declared operation without exposing credentials in records.
5. **Canary:** a low-impact real query creates a bounded, inspectable result
   appropriate to the current task.

The canary is the readiness authority. A doctor command is useful diagnostic
input, never the authority by itself.

## 6. Repair and escalation policy

### 6.1 Automatic safe repairs

Within a valid Execution Contract that allows local tool maintenance, Codex may
perform one repair-and-retest cycle for:

- Smart-Codex-owned or user-owned wrapper argument drift after inspecting the
  live tool interface;
- Windows command resolution issues, including using a documented `.cmd`
  launcher when PowerShell blocks a generated `.ps1` shim;
- missing project- or tool-local free dependencies using the tool's existing
  environment manager;
- documented path/configuration corrections that do not contain credentials;
- adding or updating deterministic regression tests for the discovered issue.

Before a write, Codex states affected files and repair hypothesis. It records
the before/after probe output, then marks the tool `READY` only if the canary
succeeds. If the repair fails, it does not loop indefinitely: it becomes
`BLOCKED` or `ACTION_REQUIRED` with the evidence.

### 6.2 User-controlled actions

Codex must pause for the dependent work item and ask the user before any of:

- account login, QR code scan, cookie/session import, browser-extension
  installation or enablement, CAPTCHA, or two-factor confirmation;
- API keys, payment, subscription, third-party account creation, or a service
  with material cost;
- administrator privilege, system-wide package installation, firewall/network
  changes, WSL/Docker/virtualization enablement, or changes with broad machine
  impact;
- a platform terms, privacy, consent, or data-retention judgment.

The request must contain: why it is necessary, the exact shortest action, what
will be re-tested afterwards, and a no-action alternative. It must not ask the
user for raw tokens, passwords, or cookies in chat.

### 6.3 Candidate replacement workflow

When a tool is `BLOCKED` and the task still needs that capability, Smart Codex
may research official documentation, GitHub repositories, maintained issues,
and real user reports to create a short candidate list. Candidates are labelled
`UNVERIFIED` until a sandboxed, minimal task probe succeeds.

Adopting a replacement requires normal dependency scope review. Codex may not
silently install it globally, add credentials, or claim its public description
is proof of compatibility.

## 7. Architecture and artifacts

### 7.1 Declarative tool definitions

The Smart Codex source repository will add small, reviewed definitions for
high-value tools. Each definition states:

- tool identifier and capability;
- Windows runtime/working-directory requirements;
- allowlisted presence, invocation, compatibility, access, and canary probes;
- probe timeout and evidence fields;
- safe repair recipes and their write scope;
- user-action categories;
- replacement research query hints and freshness policy.

Definitions are declarative data, not arbitrary commands supplied by a project
state file. The PowerShell runner owns execution and only invokes reviewed
probe/repair handlers. This prevents project-local data from becoming an
uncontrolled command-execution mechanism.

### 7.2 Project records

An adopted project receives these additional plain, inspectable records:

```text
<project>/.smart-codex/
  tool-readiness.json             # current machine-readable active state
  evidence/tool-readiness-<UTC>.md # human-readable probe and conclusion
  decisions/tool-debt-<UTC>.md    # unrelated or deferred tool issues
```

`tool-readiness.json` stores no credentials, cookies, raw browser profiles, or
unredacted sensitive command output. The evidence record includes: task need,
tool/version or revision when available, probe layers, command class (not
secrets), elapsed time, bounded result location, state, limitation, freshness,
repair attempted, and re-entry action.

### 7.3 Router behavior

For a task needing external evidence, the global `smart-codex` skill will:

1. identify the task's evidence requirement and active dependencies;
2. invoke readiness before sampling or making evidence-based claims;
3. use `READY` tools only for the declared contract scope;
4. attempt one permitted safe repair and retest;
5. surface `ACTION_REQUIRED` immediately with the exact user action;
6. use the candidate workflow only for a true `BLOCKED` dependency;
7. attach the record to the Evidence Gate and Review Board fact pack.

The router must say **"data collection is blocked"**, not merely **"the tool
is unavailable"**, when the failed tool prevents a user-facing conclusion.

## 8. Initial adapters and regression cases

### 8.1 MediaCrawler / Xiaohongshu

The first adapter targets the installed Windows MediaCrawler workflow used by
the `search-social-content` skill.

The compatibility probe invokes the actual runtime, inspects its live help or
source argument surface, and verifies wrapper flags before a collection run.
The regression test must catch the singular obsolete form
`--max_comments_count_single_note` and require the installed compatible form
`--max_comments_count_singlenotes`.

The canary uses an approved, bounded public query and records only its saved
result path and count. If a login/QR/CAPTCHA is required, the result is
`ACTION_REQUIRED`; it does not attempt account intervention.

### 8.2 Agent Reach / Reddit via OpenCLI

The second adapter treats `agent-reach doctor` as presence/diagnostic evidence
only. It runs the actual bounded Reddit search path. On Windows it resolves a
usable `opencli.cmd` launcher when the PowerShell `.ps1` shim is blocked by
execution policy, while preserving the tool's own exit code and output.

If the result is `BROWSER_CONNECT`, the record becomes `ACTION_REQUIRED` with
the exact instruction to open Chrome/Chromium and connect/enable the Browser
Bridge extension. It is not labelled `READY` until the minimal search succeeds.

### 8.3 Pilot acceptance

The v1.1 pilot is the mini-program project's real social-evidence task. It
passes only if it demonstrates all of the following:

1. detects the MediaCrawler parameter mismatch before claiming a sample;
2. applies the scoped wrapper repair once and proves the repaired invocation
   reaches the next real readiness layer;
3. detects the Reddit bridge failure through a canary, not a doctor summary;
4. presents the precise user action rather than vague tool advice;
5. keeps uncollected social feedback out of the project evidence;
6. produces a durable project-local readiness record and a tool-debt record
   for any unrelated unavailable connector.

## 9. Testing and acceptance evidence

Implementation will use PowerShell tests without adding a package dependency.
Required coverage includes:

- state transitions and freshness expiry;
- secret-redaction rules in generated records;
- only reviewed adapter handlers may be selected from declarative definitions;
- MediaCrawler old/new argument compatibility regression;
- OpenCLI `.cmd` resolution and `BROWSER_CONNECT` classification;
- safe-repair boundary: one attempt, explicit before/after record, no retry
  loop;
- no canary result means no `READY` status;
- unrelated tool failure is `NOT_NEEDED` rather than an active blocker.

Delivery evidence must include static tests plus real Windows probes for both
initial adapters. A test double alone cannot establish readiness.

## 10. Rollout and rollback

This is a focused v1.1 increment: first MediaCrawler and Reddit/OpenCLI, then
generalize only after these adapters work in the real mini-program pilot.

It does not modify other global skills until their adapter and regression
coverage exist. The installer updates the global Smart Codex routing skill only
after the source tests pass. Existing project state remains valid; projects
without `tool-readiness.json` simply have no historical readiness claim.

Rollback removes the v1.1 router guidance and source artifacts without deleting
project evidence. A project may retain `.smart-codex/tool-readiness.json` and
Markdown evidence as readable historical records.

## 11. Explicit trade-offs

- A canary consumes some time and may create a small bounded platform request;
  this is deliberate because a green doctor result is too weak for evidence
  work.
- The system will occasionally interrupt a dependent task for a browser login
  or extension action; it will not interrupt for unrelated tool debt.
- Candidate research is proactive, but candidate adoption remains conservative
  because social-platform tools drift, may collect sensitive data, and often
  have access constraints.
- This reduces avoidable tool surprises; it cannot guarantee that a third-party
  platform will remain accessible after a successful probe.
