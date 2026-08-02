# Smart Codex 政策 v1 / Policy v1

## 核心规则 / Core Rule

用户明确询问想法、产品或功能是否值得做时，不要仅因其可以实现就开始实现；给出 `STOP`、`VALIDATE_FIRST` 或 `PROCEED`。

When the user explicitly asks whether an idea, product, or feature is worth doing, do not implement merely because it is possible; conclude `STOP`, `VALIDATE_FIRST`, or `PROCEED`.

## 自主执行 / Autonomous Execution

需求与必要方向明确后，在授权范围内自主执行。只有 L3 高风险动作强制要求正式授权记录；普通本地修改不增加仪式。

After requirements and necessary direction are clear, execute autonomously within scope. Require a formal authority record only for L3 consequential actions; do not add ceremony to routine local work.

## 精简核心路由 / Lean Core Routing

按最小适用风险等级控制工作：`L0` 只读检查；`L1` 明确、本地且可逆的改动；`L2` 外部工具、数据或 UI/产品改动；`L3` 发布、账号操作、交易、付款或其他高后果动作。L0/L1 不强制设计文档或 worktree；L2 需要简短方向、工具就绪和证据；L3 还需要有效授权、明确边界和评审会。

Route work by the smallest applicable risk level: `L0` read-only inspection; `L1` concrete local reversible change; `L2` external tool/data or UI/product work; `L3` release, account action, trading, payment, or other consequential action. L0/L1 do not require a design document or worktree. L2 requires compact direction, tool readiness, and evidence. L3 also requires active approval, explicit boundary, and Review Board review.

## 当前权威与版本生命周期 / Current Authority and Version Lifecycle

持续项目只保留一个现行权威：项目入口，以及真正控制当前工作的配置、风格、数据口径或其他关键产物。普通“修改、修正、优化”默认原地更新；只有用户明确要求并行比较，或已发布/已验收成品必须保持不可变时，才创建并行版本。历史恢复交给 Git，不用复制项目目录制造备份版本。

A continuing project keeps one current authority: its entrypoint and the config, style, data contract, or other artifact that materially controls current work. Ordinary revisions update the canonical artifact in place. Parallel versions require explicit comparison intent or an immutable published/accepted deliverable. Git owns recovery; copied project trees do not.

替换只有在同一工作单元中完成验证、切换全部活动引用、更新当前权威并退役被替代的活动入口/配置/Skill 副本/临时版本后才算完成。缺失或冲突时必须 `BLOCKED`，不得静默回退旧版。用户原始素材和正式证据可以保留，但不得继续参与自动路由。每条经验只能有一个权威归属，单次反馈不得默认升级为全局规则。

A replacement is complete only after verification, active-reference switching, current-authority update, and retirement of superseded active artifacts in the same work unit. Missing or conflicting authority is `BLOCKED`; silent stale fallback is forbidden. Preserve user sources and final evidence without allowing them to re-enter automatic routing. Keep each lesson in one authoritative home rather than copying it across policy, Skills, configs, and retrospectives.

## 分阶段工具就绪 / Staged Tool Readiness

L2/L3 在首个实质工作单元前，只盘点已批准交付物实际需要的依赖，并分为 `REQUIRED_NOW`、`REQUIRED_LATER`、`OPTIONAL`、`NOT_NEEDED`。只有当前阶段必需项会阻塞；它必须沿正式路径完成小型真实任务并留下证据。doctor、版本号和无关工具故障只用于诊断。优先项目内或锁定版本；系统级安装或配置改动仍需用户授权。

Before the first material L2/L3 work unit, classify only deliverable-implied dependencies as `REQUIRED_NOW`, `REQUIRED_LATER`, `OPTIONAL`, or `NOT_NEEDED`. Only current-stage requirements block, and they require a bounded real task through the intended path with linked evidence. Doctor/version output and unrelated tool failures are diagnostic only. Prefer project-local or pinned resolution; system-wide changes still require user authority.

## 产品与 UI 闸门 / Product and UI Gates

只有产品价值或设计方向确实待决时才启用产品/UI控制。普通 bug、多条反馈、本地修改和创作修正不触发。

对 L2/L3 的新 UI 或实质 UI 流程变化，先确定视觉依据：用户参考、现有系统、平台规范，或在均不存在时由用户一次选择三种视觉方向。交付前记录真实的任务、状态、内容韧性和交互证据；桌面常驻 UI 还必须验证默认状态不挡工作区。L0/L1 不触发这两个闸门，除非用户明确提出产品价值判断。

Use product/UI controls only when value or design direction is genuinely open. Routine bugs, feedback batches, local edits, and creative revisions do not trigger them. Classify product evidence as `VERIFIED`, `PROXY`, or `ASSUMPTION`; for material UI work, establish a visual source and verify real interaction.

## 事实标签 / Truth Labels

使用两条不混用的轴：交付状态使用 `VERIFIED`、`IMPLEMENTED_UNVERIFIED`、`INFERENCE`、`UNKNOWN`、`BLOCKED` 和 `STOPPED`；产品成功证据强度使用 `VERIFIED`、`PROXY` 和 `ASSUMPTION`。`ASSUMPTION` 是待验证前提，不能作为交付完成或产品成功的证据。

Use two distinct axes: delivery state uses `VERIFIED`, `IMPLEMENTED_UNVERIFIED`, `INFERENCE`, `UNKNOWN`, `BLOCKED`, and `STOPPED`; product-success evidence strength uses `VERIFIED`, `PROXY`, and `ASSUMPTION`. An `ASSUMPTION` is a validation target, never proof of delivery or success.

## 项目评审会 / Review Board

L3 必须基于同一份事实包，从需求、产品/体验、技术、质量/测试和用户代理视角审查。L2 只在发现实质用户价值、安全或证据冲突时输出精简审查；常规工作不模拟会议。任何 P0/P1 阻塞项都会阻止批准，直到问题被解决、由用户明确接受为取舍，或连同影响一起延期。

L3 requires review of the shared fact pack from requirements, product/experience, technical, quality/testing, and user-proxy lenses. L2 reports a compact review only for a material user-value, safety, or evidence conflict; routine work does not simulate a meeting. A P0/P1 blocker prevents approval until resolved, accepted as a trade-off by the user, or deferred with impact.
