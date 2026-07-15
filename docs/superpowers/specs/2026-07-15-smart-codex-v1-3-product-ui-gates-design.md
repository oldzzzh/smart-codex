# Smart Codex v1.3 产品决策与 UI 质量闸门设计 / Product Decision and UI Quality Gates Design

## 决策 / Decision

Smart Codex v1.3 增加两个仅在高价值产品工作中触发的内部闸门：`Product Decision Lens`（产品决策透镜）和 `UI Quality Gate`（UI 质量闸门）。它们扩展现有 Idea Gate、Lean Core、Evidence Gate 和 Review Board；不新增 agent、不安装或复制 Waza，也不改变 L0/L1 的轻量自主执行。

Smart Codex v1.3 adds two internal gates for higher-value product work: Product Decision Lens and UI Quality Gate. They extend the existing Idea Gate, Lean Core, Evidence Gate, and Review Board. They do not add an agent, install or copy Waza, or change lightweight L0/L1 autonomous work.

## 问题 / Problem

Smart Codex 已能判断可行性、记录授权、检查工具和要求证据，但产品/UI 工作仍有两个不足：

1. Idea Gate 没有固定要求说清目标用户、成功证据、非目标与最脆弱前提，容易把“可以做”误当成“值得做”。
2. UI 验收虽要求截图或交互证据，却没有要求视觉依据、真实状态覆盖和工作区干扰检查。模型在缺少约束时容易做出通用的“大卡片、装饰、标题和空白”界面，而不是适配产品任务的界面。

The existing gates do not consistently force product framing or a visual source of truth. As a result, a technically complete feature can still be unnecessary, or a UI can pass code checks while being generic, disruptive, or unusable in its real work context.

## 目标 / Goals

1. 在产品选择前，形成可执行且可反驳的产品判断。
2. 在 UI 实现前，建立可追溯的视觉依据；在 UI 交付前，建立真实的可用性证据。
3. 只在必要时增加一次用户选择，不把“懒人式交付”退化为逐项审批。
4. 保持 Smart Codex 是决策与验收层；视觉探索和具体实现仍由适用的 Product Design、平台或领域能力完成。
5. 用可测试的触发边界，保证 L0/L1 不增加文档、视觉选择或额外批准。

## 非目标 / Non-goals

- 不把 Smart Codex 变成统一视觉风格指南或“审美模型”。
- 不禁止渐变、卡片、动效或人格化视觉；只有在它们没有任务、状态或层级价值时才拒绝默认加入。
- 不要求每一个局部 UI 修复重新探索三种视觉方向。
- 不自动安装 Waza、复制 Waza 文字/脚本，或把 Waza 的 `/think`、`/ui`、`/check` 作为默认依赖。
- 不代替无障碍、品牌、平台设计系统或真实用户研究。

## 闸门一：产品决策透镜 / Product Decision Lens

### 触发 / Trigger

只在以下情况触发：

- 新产品、新功能、产品转向、商业化/是否收费判断；
- 用户明确询问“值不值得做、是否保留、是否继续”；
- 三条或以上可独立接受或拒绝的用户反馈；
- L2/L3 的产品或 UI 工作，且没有已批准且仍适用的产品方向。

不在以下情况触发：L0 阅读/解释、明确且可逆的 L1 小改动、单一已知 bug 修复、或已有有效 Execution Contract 内不改变产品方向的工作单元。

### 最小输出 / Minimal output

输出不得扩展为长 PRD；应包含且仅包含以下六项：

```text
用户与场景 / User and scenario:
要解决的问题 / Problem:
成功证据 / Success evidence:
明确不做 / Non-goals:
最脆弱前提 / Fragile assumption:
结论 / Verdict: Keep | Pivot | Stop | Build | VALIDATE_FIRST
```

`Build` 表示值得进入实现方向，不等于自动授权 L2/L3 写入。既有 Idea Gate 的 `STOP`、`VALIDATE_FIRST`、`PROCEED` 事实标签继续适用；本透镜提供产品取舍，不取代授权。

### 成功证据真实性 / Success-evidence integrity

每项“成功证据”必须带一个等级，不能把愿望、代理指标和已观测结果混写：

| 标签 / Label | 含义 / Meaning | 可接受例子 / Acceptable example |
|---|---|---|
| `VERIFIED` | 当前任务已直接观测或可复现 | 真实用户完成任务的记录、已验证的转化/留存数据、可复现的任务完成证据 |
| `PROXY` | 可观察但只间接代表目标结果 | 完成关键流程、减少步骤、可用性测试通过、明确的代表性反馈样本 |
| `ASSUMPTION` | 尚未验证的前提或预期 | “用户会更愿意使用”“转化应当提高” |

`ASSUMPTION` 可以用于设计假设，但不能单独作为 Keep、Build 或交付成功的证据。缺乏 `VERIFIED` 或明确 `PROXY` 时，结论必须是 `VALIDATE_FIRST` 或带验证步骤的 `Pivot`，不得把预期表述为已取得的产品结果。

### 用户反馈分类 / Feedback triage

当有三条或以上反馈时，先用一张紧凑表分类为：`BUG`、`REAL_GAP`、`PREFERENCE`、`ALREADY_SUPPORTED`、`OUT_OF_SCOPE`。只有 `BUG` 和获接受的 `REAL_GAP` 进入实施范围；`PREFERENCE` 和 `OUT_OF_SCOPE` 必须说明与产品方向的关系，而不是静默实现。

### 研究与方案约束 / Research and solution constraints

对会引入新依赖、平台行为或已有成熟方案的 L2/L3 产品决定，先核验官方能力、已有设计系统或成熟实现。只在该事实可能改变结论时联网/调研；不为普通 L1 改动强制竞争分析。

## 闸门二：UI 质量闸门 / UI Quality Gate

### 触发 / Trigger

仅对 L2/L3 的新 UI、实质 UI 工作流变化、桌面工具界面或网页产品界面触发。视觉纯修复、样式 token 修正、明确参考图的局部等比例实现可沿用既有视觉依据，不重新启动探索。

### 视觉依据 / Visual source of truth

实施前按下列优先级确定一个视觉依据，并把来源写入紧凑方向记录：

1. 用户提供的截图、Figma、链接或明确参考；
2. 项目当前的设计系统、现有界面与品牌资产；
3. 目标平台的原生规范；
4. 若以上均不存在，生成三个有明显差异的视觉方向，用户只选择一次，之后在该方向内自主完成。

“无参考直接生成最终 UI”不是有效路径。用户选择一次方向是 L2/L3 的产品价值选择；选择后，常规布局、文案、组件和测试不需逐项确认。若已有批准方向仍适用，不要求重复选择。

### 实施约束 / Implementation constraints

- 维持已有信息层级和产品任务，局部需求不应无授权地重做整页或改写主要工作流。
- 每个新视觉元素应服务于任务、状态、层级或平台习惯；不能只以“看起来更酷”作为理由。
- 先确保用户能在约三秒内辨认主要任务、核心状态和下一步操作，再增加装饰、动效或人格化元素。
- 有现有设计系统时优先复用其 token、组件和交互模式；没有时，记录最小的颜色、字体、间距、层级和状态选择，不创建跨项目的全局审美规范。
- UI 产品决策与视觉方向由 Smart Codex 守门；实际视觉探索、截图驱动迭代与实现可路由到适用的 Product Design 能力。

### 真实验收证据 / Real acceptance evidence

所有触发 UI 质量闸门的交付必须记录：

| 验收项 / Criterion | 最低证据 / Minimum evidence |
|---|---|
| 视觉依据符合度 / Fidelity | 与参考或已选方向的具体差异说明及截图/交互证据 |
| 正常任务 / Normal task | 主要用户路径的真实截图或可交互验证 |
| 状态覆盖 / State coverage | 空、加载、失败/不可用中的适用状态；不适用时说明原因 |
| 内容韧性 / Content resilience | 长中文文本、极端数据或窄窗口中至少一个相关状态 |
| 关键交互 / Key interaction | 主要操作的可发现性与反馈；含必要 hover/focus/disabled 状态 |

桌面悬浮窗、工具条或常驻 UI 额外验证：默认状态不遮挡主要工作区、窗口按钮或高频操作；默认信息密度优先于装饰；展开状态必须由用户主动触发并可轻易关闭。

“测试通过”“窗口存在”或离屏渲染图单独都不构成 UI 已验收证据。

## 与现有 Lean Core 的关系 / Lean Core integration

| 风险级别 / Level | 产品决策透镜 | UI 质量闸门 | 用户中断 |
|---|---|---|---|
| L0 | 不触发 | 不触发 | 无 |
| L1 | 不触发，除非用户明确要求价值判断 | 不触发；沿用现有局部样式 | 无 |
| L2 | 在缺少已批准方向或涉及产品取舍时触发 | 触发；有参考时无额外选择，无参考时一次方向选择 | 一次必要选择 |
| L3 | 作为完整方向/设计批准的一部分 | 触发并进入 Review Board 的产品/体验检查 | 既有批准边界 |

这两个闸门不能降低 Tool Readiness、账户授权、真实证据和 Review Board 的要求。它们也不能因为“设计好看”而让不可靠的数据或未完成的核心功能通过。

## 项目记录 / Project records

不新增状态 JSON 字段或新的常驻目录。为了避免项目档案膨胀：

- 产品判断写入已有 `decisions/` 记录，只有影响范围或授权时才保留；
- L2/L3 视觉依据与验收写入已有 `evidence/` 记录；
- 一次性视觉方向选择可以写入 Execution Contract 的方向部分；
- 交接文件只引用这些记录路径和下一工作单元，不复制截图、原始反馈或长设计说明。

产品记录与 UI 证据各使用一个固定的紧凑模板。检查命令验证必要字段、证据等级和视觉依据存在；它不把模板通过误称为产品或视觉质量已验证。

## 路由文本的长度预算 / Router budget

`SKILL.md` 只增加两个触发段与最小输出/验收约束，目标不超过约 90 行新增文本。详细原则放入政策和使用说明，不建立新的独立 skill，避免每次加载更多规则。

## 验收标准 / Acceptance criteria

1. L0/L1 测试证明不会要求产品记录、视觉依据、三方向选择或 UI 证据。
2. 产品判断触发时，输出包含六个字段与一个明确结论，且不会擅自将 `Build` 解释为写入授权。
3. 每项产品成功证据都标为 `VERIFIED`、`PROXY` 或 `ASSUMPTION`；只有前两者能支持完成或继续构建的主张。
4. 三条以上反馈时，先完成分类，再决定可实施范围。
5. L2 UI 没有现有视觉依据时，路由要求一次三方向选择；有有效依据时不得要求重复选择。
6. UI 交付检查会拒绝仅凭单元测试、窗口存在或离屏图宣称视觉验收完成。
7. 桌面 UI 证据要求检查工作区遮挡和默认低干扰状态。
8. 现有 Smart Codex、Tool Readiness、Lean Core 和全局安装测试在 Windows PowerShell 5.1 上通过。
9. 一个真实 L2 UI 项目和一个真实产品判断项目作为试点，记录用户中断次数、方向是否稳定、真实截图/交互证据与返工情况。

## 回滚 / Rollback

v1.3 仅修改 Smart Codex 自有路由、模板/文档和测试。若试点证明它增加了不必要的中断或无法改善验收质量，移除两段路由文本和相关检查即可；现有项目状态、Tool Readiness 与 Lean Core 不受影响。

## 设计自审 / Design self-review

- 无占位符：触发、例外、记录位置、证据标准和回滚均已明确。
- 成功证据不再可被空泛结果替代：`VERIFIED`、`PROXY` 与 `ASSUMPTION` 的边界和错误结论处理已明确。
- 不与 Lean Core 冲突：L0/L1 明确不触发；L2 只有无视觉依据时才增加一次选择；L3 保持既有批准。
- 不与 Product Design 重复：Smart Codex 只守门和验收，视觉探索/实现仍委派给适当能力。
- 不复制 Waza：只使用通用产品/工程原则，未复制其脚本或规则文本。
