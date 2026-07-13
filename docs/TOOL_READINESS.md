# Tool Readiness Gate / 工具就绪闸门

Before a task relies on social research, browser automation, a connector, or another volatile external tool, Smart Codex proves a bounded real-task canary. A green doctor result or a successful `--help` command is diagnostic, not evidence readiness.

Smart Codex uses **safe scoped self-repair** for its own wrapper argument drift, Windows launcher selection, and credential-free tool-local repairs. It stops with `ACTION_REQUIRED` for login, QR/cookie/CAPTCHA, Browser Bridge/extension work, payment/API keys, administrator/system changes, or platform-policy decisions. `BLOCKED` means the dependent evidence was not collected and cannot be presented as a finding.

在任务依赖社交调研、浏览器自动化、连接器或其他易变外部工具前，Smart Codex 会先执行有边界的真实任务探针。doctor 绿灯或 `--help` 成功只能用于诊断，不能证明数据已可用。

对于自身包装脚本参数漂移、Windows 启动器选择和无需凭据的工具局部修复，Smart Codex 默认采用 **safe scoped self-repair（安全范围内自动修复）**。登录、扫码、Cookie、验证码、浏览器桥接/扩展、付费/API Key、管理员或系统级改动、平台规则判断会显示 `ACTION_REQUIRED`。`BLOCKED` 表示所依赖的证据没有采集到，不能写成结论。

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\tool-readiness.ps1 -ProjectRoot 'C:\path\to\project' -ToolId opencli-reddit -TaskNeed 'Bounded Reddit evidence' -CanaryQuery 'mobile game retention'
```
