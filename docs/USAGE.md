# Smart Codex v1 使用说明 / Usage Guide

1. 说“我有个想法，帮我判断是否值得做”以进入想法闸门（Idea Gate）。

   Say “我有个想法，帮我判断是否值得做” to enter Idea Gate.
2. 得到 `PROCEED` 结论后，先批准需求与设计，再进入实施。

   After a `PROCEED` decision, approve requirements and design before implementation.
3. 在已接入项目的窗口中说“继续”，确认简短的状态恢复摘要。

   Say “继续” in an adopted project window; confirm the concise state recovery.
4. 交付前，检查证据记录与项目评审会（Review Board）结论。

   Before delivery, review the evidence record and Review Board result.

仅在完成只读项目审计并获得确认后，才使用 `scripts\init-project.ps1`。在声明项目状态有效前，先运行 `scripts\check.ps1`。

Use `scripts\init-project.ps1` only after a read-only project audit and confirmation. Use `scripts\check.ps1` before claiming the project state is valid.

## Portable global command / 可携带全局命令

After global installation, use the installed command instead of depending on the source-repository path:

```powershell
& "$env:USERPROFILE\.codex\skills\smart-codex\smart-codex.ps1" status -ProjectRoot 'C:\path\to\project'
& "$env:USERPROFILE\.codex\skills\smart-codex\smart-codex.ps1" check -ProjectRoot 'C:\path\to\project'
```

The command bundles Smart Codex runtime modules and templates. It supports `init`, `status`, `check`, `lean-check`, and `product-ui-check`.

## Lean Core v1.2 / 精简核心 v1.2

Smart Codex now uses the smallest applicable control set: L0 for read-only work, L1 for concrete local reversible work, L2 for UI or external-tool/data work, and L3 for releases or account/consequential actions. Use `scripts\lean-check.ps1` to validate the current level without forcing heavyweight workflow for L0/L1.

当界面明确显示上下文使用率时，L2/L3 在约 65–70% 先准备交接、80% 建议交接；发生压缩时必须交接。交接保存在 `.smart-codex\handoff\current.md`，只保留可恢复的摘要和一个下一步，不保存秘密或原始大日志。

## Product and UI gates / 产品与 UI 闸门

For product decisions, use `.smart-codex\decisions\product-decision-record.md`. Label every success-evidence item `VERIFIED`, `PROXY`, or `ASSUMPTION`; an assumption is a validation target, not proof that the product succeeded.

For L2/L3 UI work, use `.smart-codex\evidence\ui-evidence-record.md`, then run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\product-ui-check.ps1 `
  -ProjectRoot 'C:\path\to\project' `
  -RiskLevel L2 `
  -IsUiWork
```

The command checks that selected records are complete. It does not replace real screenshots, interaction checks, user research, or design judgment. L0/L1 do not need either record.

## Five-pilot review / 五次试点复盘

For the next five material work units, complete `.smart-codex\evidence\pilot-review.md` with the controls triggered, user interruptions, prevented rework/false-completion risk, evidence path, recovery result, and a keep/simplify/remove decision. Do not add another Smart Codex gate before reviewing those five records.

## V1 试点 / V1 Pilots

### 试点 A：想法决策 / Pilot A: Idea Decision

使用一个真实想法并请求 Idea Gate。当决策记录包含证据、替代方案、假设、重新评估条件，以及 `STOP`、`VALIDATE_FIRST` 或 `PROCEED` 之一的明确结论时，即为通过。

Use a real idea and request an Idea Gate. Pass when the decision record contains evidence, alternatives, assumptions, re-review conditions, and one explicit outcome: `STOP`, `VALIDATE_FIRST`, or `PROCEED`.

### 试点 B：恢复一个小型项目改动 / Pilot B: Resumed Small Project Change

只在完成只读审计并确认后接入低风险真实项目。批准一个简短执行授权，中断工作后再说“继续”。当恢复流程能在重新执行前识别正确项目、状态、授权、Git 证据、阻塞项与下一工作单元时，即为通过。

Adopt a low-risk real project only after a read-only audit and confirmation. Approve a compact contract, interrupt work, then say “继续”. Pass when recovery identifies the correct project, state, contract, Git evidence, blocker, and next work unit before execution resumes.
