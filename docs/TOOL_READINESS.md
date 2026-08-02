# Tool Readiness Gate / 工具就绪闸门

Before material L2/L3 work starts, Smart Codex inventories only dependencies implied by the approved deliverable:

- `REQUIRED_NOW`: must pass a bounded real-task canary now.
- `REQUIRED_LATER`: checked when its named stage starts, not earlier.
- `OPTIONAL`: may improve the result but cannot block the current stage.
- `NOT_NEEDED`: unrelated diagnostics or tool debt.

`READY` means the intended production path completed a bounded real-task canary and linked evidence exists. A green doctor result, version output, or successful `--help` command is diagnostic only. An unrelated failed diagnostic must not block the active task.

Prefer an existing project-local or pinned dependency. Smart Codex uses one **safe scoped self-repair** for its own wrapper argument drift, Windows launcher selection, and credential-free tool-local repairs, then retests the same canary. It does not make system-wide installations or configuration changes implicitly. It stops with `ACTION_REQUIRED` for login, QR/cookie/CAPTCHA, Browser Bridge/extension work, payment/API keys, administrator/system changes, or platform-policy decisions. `BLOCKED` means a current required dependency was not proved and the dependent work cannot be presented as complete.

在 L2/L3 项目进入实质制作前，Smart Codex 只盘点已批准交付物真正需要的依赖，并分成“现在需要、后续阶段需要、可选、不需要”。当前阶段真正需要的工具必须沿正式使用路径跑通一次小型真实任务并留下证据；后续工具到对应阶段才检查；可选或无关工具不能卡住当前工作。doctor、版本号或 `--help` 只用于诊断。

优先复用项目内已有或锁定版本的工具。对于自身包装脚本参数漂移、Windows 启动器选择和无需凭据的工具局部修复，Smart Codex 只做一次安全范围内自动修复并复测；不会默认改系统配置。登录、扫码、Cookie、验证码、浏览器桥接/扩展、付费/API Key、管理员或系统级改动、平台规则判断会显示 `ACTION_REQUIRED`。

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\tool-readiness.ps1 -ProjectRoot 'C:\path\to\project' -ToolId opencli-reddit -TaskNeed 'Bounded Reddit evidence' -CanaryQuery 'mobile game retention'
```

New projects store the staged plan and evidence links in `.smart-codex\tool-readiness.json` (schema 2). Schema 1 projects remain usable and receive a migration warning rather than a surprise hard stop.
