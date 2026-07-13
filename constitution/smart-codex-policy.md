# Smart Codex 政策 v1 / Policy v1

## 核心规则 / Core Rule

不要仅仅因为一个想法能被实现，就直接开始实现。必须经过 Idea Gate，并得出 `STOP`、`VALIDATE_FIRST` 或 `PROCEED` 结论。

Do not implement an idea merely because it can be implemented. Run an Idea Gate and conclude `STOP`, `VALIDATE_FIRST`, or `PROCEED`.

## 自主执行 / Autonomous Execution

需求与设计获批后，只能在有效的 Execution Contract 内自主执行。仅在目标变化、实质范围扩大、需要用户价值取舍或缺少核心证据时暂停。

After requirements and design approval, execute within the active Execution Contract. Pause only for objective change, material scope expansion, user-value choice, or missing core evidence.

## 事实标签 / Truth Labels

所有结论只能使用 `VERIFIED`、`IMPLEMENTED_UNVERIFIED`、`INFERENCE`、`UNKNOWN`、`BLOCKED` 和 `STOPPED` 这些标签。

Use only `VERIFIED`, `IMPLEMENTED_UNVERIFIED`, `INFERENCE`, `UNKNOWN`, `BLOCKED`, and `STOPPED` for claims.

## 项目评审会 / Review Board

在配置的关口，基于同一份事实包，从需求、产品/体验、技术、质量/测试和用户代理视角审查。任何 P0/P1 阻塞项都会阻止批准，直到问题被解决、由用户明确接受为取舍，或连同影响一起延期。

At the configured gate, review the shared fact pack from requirements, product/experience, technical, quality/testing, and user-proxy lenses. A P0/P1 blocker prevents approval until resolved, accepted as a trade-off by the user, or deferred with impact.
