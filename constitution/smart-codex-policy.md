# Smart Codex 政策 v1 / Policy v1

## 核心规则 / Core Rule

不要仅仅因为一个想法能被实现，就直接开始实现。必须经过 Idea Gate，并得出 `STOP`、`VALIDATE_FIRST` 或 `PROCEED` 结论。

Do not implement an idea merely because it can be implemented. Run an Idea Gate and conclude `STOP`, `VALIDATE_FIRST`, or `PROCEED`.

## 自主执行 / Autonomous Execution

需求与设计获批后，只能在有效的 Execution Contract 内自主执行。仅在目标变化、实质范围扩大、需要用户价值取舍或缺少核心证据时暂停。

After requirements and design approval, execute within the active Execution Contract. Pause only for objective change, material scope expansion, user-value choice, or missing core evidence.

## 精简核心路由 / Lean Core Routing

按最小适用风险等级控制工作：`L0` 只读检查；`L1` 明确、本地且可逆的改动；`L2` 外部工具、数据或 UI/产品改动；`L3` 发布、账号操作、交易、付款或其他高后果动作。L0/L1 不强制设计文档或 worktree；L2 需要简短方向、工具就绪和证据；L3 还需要有效授权、明确边界和评审会。

Route work by the smallest applicable risk level: `L0` read-only inspection; `L1` concrete local reversible change; `L2` external tool/data or UI/product work; `L3` release, account action, trading, payment, or other consequential action. L0/L1 do not require a design document or worktree. L2 requires compact direction, tool readiness, and evidence. L3 also requires active approval, explicit boundary, and Review Board review.

## 上下文健康闸门 / Context Health Gate

只有在界面明确展示使用率时才使用百分比；L2/L3 在约 65–70% 准备交接，80% 建议交接。发生压缩的 L2/L3 必须交接。交接只写入 `.smart-codex\handoff\current.md`，包含项目/Git/风险、已验证状态或阻塞、证据路径、授权边界和一个下一工作单元，不能包含原始日志或秘密。

Only use a percentage when the surface explicitly exposes it. Prepare an L2/L3 handoff around 65–70% and recommend one at 80%; compression during L2/L3 requires a handoff. The sole durable handoff is `.smart-codex\handoff\current.md`, containing project/Git/risk, verified state or blocker, evidence path, authorization boundary, and one next work unit—never raw logs or secrets.

## 产品与 UI 闸门 / Product and UI Gates

对新产品、产品取舍、商业化或三条以上独立反馈，先记录用户与场景、问题、成功证据、非目标、最脆弱前提和明确结论。成功证据必须标为 `VERIFIED`、`PROXY` 或 `ASSUMPTION`；单独的 `ASSUMPTION` 不得支持“已成功”或 `Build`。

对 L2/L3 的新 UI 或实质 UI 流程变化，先确定视觉依据：用户参考、现有系统、平台规范，或在均不存在时由用户一次选择三种视觉方向。交付前记录真实的任务、状态、内容韧性和交互证据；桌面常驻 UI 还必须验证默认状态不挡工作区。L0/L1 不触发这两个闸门，除非用户明确提出产品价值判断。

For product-value decisions, classify success evidence as `VERIFIED`, `PROXY`, or `ASSUMPTION`; an assumption alone cannot prove success or authorize `Build`. For L2/L3 material UI work, establish a visual source or get one choice among three directions, then record real task, state, resilience, and interaction evidence. L0/L1 do not trigger either gate unless the user explicitly requests a value judgment.

## 事实标签 / Truth Labels

使用两条不混用的轴：交付状态使用 `VERIFIED`、`IMPLEMENTED_UNVERIFIED`、`INFERENCE`、`UNKNOWN`、`BLOCKED` 和 `STOPPED`；产品成功证据强度使用 `VERIFIED`、`PROXY` 和 `ASSUMPTION`。`ASSUMPTION` 是待验证前提，不能作为交付完成或产品成功的证据。

Use two distinct axes: delivery state uses `VERIFIED`, `IMPLEMENTED_UNVERIFIED`, `INFERENCE`, `UNKNOWN`, `BLOCKED`, and `STOPPED`; product-success evidence strength uses `VERIFIED`, `PROXY`, and `ASSUMPTION`. An `ASSUMPTION` is a validation target, never proof of delivery or success.

## 项目评审会 / Review Board

L3 必须基于同一份事实包，从需求、产品/体验、技术、质量/测试和用户代理视角审查。L2 只在发现实质用户价值、安全或证据冲突时输出精简审查；常规工作不模拟会议。任何 P0/P1 阻塞项都会阻止批准，直到问题被解决、由用户明确接受为取舍，或连同影响一起延期。

L3 requires review of the shared fact pack from requirements, product/experience, technical, quality/testing, and user-proxy lenses. L2 reports a compact review only for a material user-value, safety, or evidence conflict; routine work does not simulate a meeting. A P0/P1 blocker prevents approval until resolved, accepted as a trade-off by the user, or deferred with impact.
