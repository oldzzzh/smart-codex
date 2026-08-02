# Smart Codex

Smart Codex is a local, Windows-first control layer for using Codex across long-running personal projects. Its Lean Core provides the default workflow controls without requiring a separate general-purpose methodology plugin. It routes browser and domain skills when needed, records decisions, and requires evidence before calling a result complete.

Smart Codex 是一个面向 Windows 本地项目的 Codex 控制层。Lean Core 自身承担默认流程控制，不再依赖额外的通用方法论插件；它按需路由浏览器和领域 skill、记录决策，并要求以证据而非“看起来完成”作为交付标准。

> Status / 状态：v1 is an early local workflow. It has automated state and installer tests, but still needs real project pilots before broader claims of usefulness.

## Why / 为什么

AI-assisted projects can fail even when code and unit tests exist: the idea may not be worth building, the scope can drift, a project can lose its true state after interruption, or a UI can pass tests while failing its real daily-use purpose.

Smart Codex keeps four durable controls:

1. **Current authority / 当前权威** — bind and verify the canonical entrypoint and controlling artifacts instead of trusting chat memory.
2. **Staged tool readiness / 分阶段工具就绪** — prove only current-stage dependencies through the real path.
3. **Evidence truth / 证据诚实** — distinguish implemented, verified, assumed, and blocked work.
4. **Consequential boundaries / 高风险边界** — require explicit authority for publishing, accounts, payment, trading, and similar actions.

Idea, product, and UI controls are optional and load only when that decision is genuinely open. Routine local edits and creative feedback stay with Codex and the relevant domain Skill.

## What it is not / 它不是什么

- Not a replacement for Codex or existing skills / 不替代 Codex 或现有 skill。
- Not a multi-agent swarm / 不是多 agent 编队。
- Not a dashboard, cloud service, or telemetry product / 不是面板、云服务或遥测产品。
- Not an automatic publishing, trading, payment, or account-action tool / 不自动执行发布、交易、付款或账号操作。
- Not a guarantee that an LLM cannot make mistakes / 不承诺消除模型错误。

## Requirements / 环境要求

- Windows PowerShell 5.1 or newer / Windows PowerShell 5.1 或更高版本。
- Git / Git。
- A local Codex installation using `%USERPROFILE%\.codex` / 使用 `%USERPROFILE%\.codex` 的本地 Codex 安装。
- No Python package, database, cloud account, or API key is required / 无需 Python 依赖、数据库、云账号或 API Key。

## Install globally / 全局安装

Clone the repository, then run the installer from the repository root:

```powershell
git clone https://github.com/oldzzzh/smart-codex.git
cd smart-codex
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\install-global.ps1
```

The installer only adds:

- `%USERPROFILE%\.codex\skills\smart-codex\`;
- an owned `SMART-CODEX` marker block in `%USERPROFILE%\.codex\AGENTS.md`.

It refuses to overwrite an unowned skill directory. To remove only Smart Codex-owned global files:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\uninstall-global.ps1
```

Open a new Codex task or restart Codex after installation so the new global skill can be discovered.

## Quick start / 快速开始

### Assess an idea / 评估想法

Say:

```text
我有个想法，帮我判断是否值得做。
```

The expected result is not always implementation. A useful result can be `STOP` with evidence and re-review conditions.

### Adopt a project / 接入项目

After a read-only audit and explicit confirmation, create local project state:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\init-project.ps1 `
  -ProjectRoot 'C:\path\to\project' `
  -ProjectName 'Example Project' `
  -ProjectType 'tool'
```

This creates a small `.smart-codex\` directory inside the project. It contains JSON state for deterministic checks and Markdown records for human review. Never store secrets in it.

The global installation also provides a portable command, so an adopted project does not depend on the original source-repository path:

```powershell
& "$env:USERPROFILE\.codex\skills\smart-codex\smart-codex.ps1" status -ProjectRoot 'C:\path\to\project'
```

Bind the current entrypoint and only the artifacts that materially control the work:

```powershell
& "$env:USERPROFILE\.codex\skills\smart-codex\smart-codex.ps1" bind-authority `
  -ProjectRoot 'C:\path\to\project' `
  -Entrypoint 'src\main.ps1' `
  -Artifact 'config\production.json'
```

Re-run the same command after an intentional, verified change. `check` fails when a bound file is missing or its SHA-256 has drifted.

### Resume / 恢复项目

In the corresponding project task, say “继续”. Smart Codex inspects project state, current authority, Git state, and the latest evidence. It resumes directly when they agree and asks for project identity only when local facts conflict or remain ambiguous.

Ordinary revisions update the canonical artifact in place. Git keeps recoverable history; the active project tree should not accumulate competing `v2`, `final-new`, or copied Skill/config variants unless the user explicitly requests a comparison. A replacement is complete only after verification, reference switching, current-authority update, and retirement of the superseded active artifact in the same work unit.

## Verify the local installation / 验证本地安装

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\SmartCodex.Core.Tests.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\GlobalInstall.Tests.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\LeanCore.Tests.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\ProductUiGates.Tests.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\ToolReadiness.Tests.ps1
```

All commands should finish with a `PASS` result. The installer test uses a temporary sandbox and does not modify your real Codex home.

## Documentation / 文档

- [Usage guide / 使用说明](docs/USAGE.md)
- [Policy / 政策](constitution/smart-codex-policy.md)
- [Codex Usage HUD regression case / HUD 回归案例](cases/codex-usage-hud.md)

## Contributing and feedback / 贡献与反馈

This project is most useful when it is tested against real failures, not just polished demos. Please open an issue with:

- the original request / 原始需求；
- expected user outcome / 预期用户结果；
- what Smart Codex did / Smart Codex 实际行为；
- evidence, screenshots, logs, or a minimal reproduction / 证据、截图、日志或最小复现；
- what should have stopped or changed earlier / 本应更早停止或改变的地方。

## License / 许可证

This project is licensed under the [MIT License](LICENSE). You may use, copy, modify, distribute, sublicense, and sell the software, provided that the copyright and license notice are retained. The software is provided without warranty.

本项目采用 [MIT License](LICENSE)。你可以使用、复制、修改、发布、再许可和销售本软件，但必须保留版权与许可证声明；软件按“现状”提供，不附带担保。
