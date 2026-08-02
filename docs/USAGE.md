# Smart Codex v1 使用说明 / Usage Guide

1. 说“我有个想法，帮我判断是否值得做”以进入想法闸门（Idea Gate）。

   Say “我有个想法，帮我判断是否值得做” to enter Idea Gate.
2. 得到 `PROCEED` 结论后，先批准需求与设计，再进入实施。

   After a `PROCEED` decision, approve requirements and design before implementation.
3. 在已接入项目的窗口中说“继续”。本地项目、当前权威和 Git 一致时直接恢复；只有发生冲突或身份不明时才需要确认。

   Say “继续” in an adopted project window. Resume directly when local project state, current authority, and Git agree; ask for confirmation only on conflict or ambiguity.
4. 只有 L3 高风险交付才需要明确授权和多视角审查。

   Require explicit authority and multi-lens review only for consequential L3 delivery.

仅在完成只读项目审计并获得确认后，才使用 `scripts\init-project.ps1`。在声明项目状态有效前，先运行 `scripts\check.ps1`。

Use `scripts\init-project.ps1` only after a read-only project audit and confirmation. Use `scripts\check.ps1` before claiming the project state is valid.

普通修改默认原地更新现行文件，历史恢复使用 Git。除非明确要求并行比较，否则不要创建 `v2`、`final-new`、复制 Skill 或配置副本。新版只有在验证、活动引用切换、当前权威更新和旧活动版本退役于同一工作单元完成后才算完成；缺失最新版时不得静默回退旧版。

Ordinary revisions update the canonical artifact in place and use Git for recovery. Do not create parallel versions unless comparison is explicit. Complete replacement, reference switching, current-authority update, and retirement of the superseded active artifact in the same work unit; never silently fall back when current authority is missing.

## Portable global command / 可携带全局命令

After global installation, use the installed command instead of depending on the source-repository path:

```powershell
& "$env:USERPROFILE\.codex\skills\smart-codex\smart-codex.ps1" status -ProjectRoot 'C:\path\to\project'
& "$env:USERPROFILE\.codex\skills\smart-codex\smart-codex.ps1" check -ProjectRoot 'C:\path\to\project'
& "$env:USERPROFILE\.codex\skills\smart-codex\smart-codex.ps1" bind-authority -ProjectRoot 'C:\path\to\project' -Entrypoint 'src\main.ps1' -Artifact 'config\production.json'
```

The command bundles Smart Codex runtime modules and templates. It supports `init`, `status`, `check`, `bind-authority`, `lean-check`, and `product-ui-check`.

## Lean Core v1.2 / 精简核心 v1.2

Smart Codex now uses the smallest applicable control set: L0 for read-only work, L1 for concrete local reversible work, L2 for UI or external-tool/data work, and L3 for releases or account/consequential actions. Use `scripts\lean-check.ps1` to validate the current level without forcing heavyweight workflow for L0/L1.

只有实际中断或上下文压力影响继续执行时才写交接。交接保存在 `.smart-codex\handoff\current.md`，只保留可恢复的摘要和一个下一步，不保存秘密或原始大日志。

## Product and UI gates / 产品与 UI 闸门

Product and UI records are created lazily when their controls are explicitly selected; fresh projects do not receive unused templates. Label every success-evidence item `VERIFIED`, `PROXY`, or `ASSUMPTION`.

For L2/L3 UI work, use `.smart-codex\evidence\ui-evidence-record.md`, then run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\product-ui-check.ps1 `
  -ProjectRoot 'C:\path\to\project' `
  -RiskLevel L2 `
  -IsUiWork
```

The command checks that selected records are complete. It does not replace real screenshots, interaction checks, user research, or design judgment. Routine L0/L1 work does not need either record.
