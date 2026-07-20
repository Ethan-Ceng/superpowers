# Supercoder 设计文档

## 背景

Superpowers 当前是一套完整的软件开发方法论和可组合 Skills 集合。它通过根目录 `skills/`、会话启动 hook 与不同 Agent 平台的插件清单加载，强调强制 Skill 路由、设计审批、细粒度计划、严格 TDD、Git Worktree、逐任务子 Agent、分阶段代码审查和完成前验证。

完整版适合高自治、长时间、具备子 Agent 能力的开发会话，但日常 Codex 开发和企业 Agent 还需要一套更轻的协议：复杂工作保留工程门禁，简单工作允许低成本直接执行，执行状态通过文档持久化，并以普通 Git Branch 作为默认隔离方式。

本方案最初以 “Superpowers Lite” 独立 Skill 集合进行分析，随后根据个人 Codex 安装与统一入口需求，正式演进为独立插件 `supercoder`。Supercoder 不是对完整版目录的删减或替换。

## 目标

- 提取完整版最有价值的软件工程机制：先设计、再计划、分步执行、持续记录、证据验证、审查后合并。
- 为复杂、高风险、跨模块任务提供明确且可恢复的完整流程。
- 为简单、明确、低风险且容易验证的修改提供快速路径。
- 将执行状态、验证命令和结果持久化到 Markdown 文档，支持中断后恢复。
- 默认使用普通 Git Branch 隔离开发，不要求 Git Worktree。
- 保持零运行时依赖，以现有 `SKILL.md` 机制和 Markdown 模板实现。
- 与完整版并存，不修改完整版 Skill、hook、测试或根插件加载配置。

## 非目标

- 不实现工作流引擎、任务调度器或状态数据库。
- 不复制完整版的自动触发 hook、可视化 brainstorming 服务或子 Agent 调度脚本。
- 不替换根目录 `skills/` 中的同名 Skill。
- 不要求所有修改严格 TDD，不要求每个任务都由独立子 Agent 执行。
- 不自动提交、推送、创建 PR、合并或删除分支。
- 不为所有 Agent 平台增加新的运行时代码或安装适配器。

## 现有工程分析

### README、安装方式与目录结构

根 `README.md` 将 Superpowers 定义为由 Skills 与初始指令组成的完整软件开发方法论。它为 Claude Code、Antigravity、Codex App/CLI、Cursor、Factory Droid、GitHub Copilot CLI、Kimi Code、OpenCode 和 Pi 提供安装方式。

当前关键目录如下：

- `skills/`：完整版 Skills；每个 Skill 至少包含 `SKILL.md`，部分 Skill 附带脚本、参考文档和提示词。
- `hooks/`：在启动、清理和上下文压缩时注入 `using-superpowers` 的会话 hook。
- `.claude-plugin/`、`.codex-plugin/`、`.cursor-plugin/`、`.kimi-plugin/`、`.opencode/`、`.pi/`：不同 Agent 平台的插件元数据或加载适配。
- `docs/superpowers/specs/` 与 `docs/superpowers/plans/`：完整版的设计和实施计划。
- `tests/`：插件加载、hook、平台集成、显式 Skill 请求和脚本测试。
- `scripts/`：打包、同步、版本和 shell 校验脚本。

根 `package.json` 将 `./skills` 暴露给 Pi；根 `.codex-plugin/plugin.json` 同样指向 `./skills/`。因此把 Lite 放在独立的 `supercoder/` 下，不会被完整版根清单意外加载，也不会改变现有运行行为。

### 现有 SKILL.md 格式

现有 Skill 以目录名作为 Skill 名，入口文件为 `SKILL.md`，frontmatter 的核心字段为：

```yaml
---
name: skill-name
description: 描述能力及触发时机
---
```

正文使用命令式流程、硬性门禁、检查表、反例、停止条件和与其他 Skills 的衔接。复杂 Skill 会把辅助技术放在同目录参考文档，把确定性操作放在脚本中。Lite 保留最小 frontmatter 和命令式正文，但减少反复的说服性内容与过度细分。

## 指定 Skills 分析

### `using-superpowers`

可复用：统一入口、Skill 优先级、路由意识、用户指令优先于 Skill。

需要删除或弱化：删除“只要有 1% 可能适用就必须调用”和“每次回复前必须检查 Skill”；Lite 改为按复杂度、风险和任务类型路由。Lite 第一版不单独实现该 Skill，入口规则放入 README。

### `brainstorming`

可复用：先理解现状和目标；提出 2～3 个方案；比较取舍；坚持 YAGNI；形成设计文档；设计问题需要回退处理。

需要弱化：不要求所有小修改都设计；不强制逐节等待用户确认；不自动提交设计文档；不依赖可视化 companion。核心歧义必须请求决策，次要歧义允许记录假设后继续。

### `writing-plans`

可复用：准确文件路径、可独立验证的任务、明确步骤与预期结果、执行前自检、计划偏离必须显式更新。

需要弱化：不要求每个步骤都细化为 2～5 分钟；不要求在计划中粘贴完整实现代码；不要求频繁提交；不强制选择子 Agent 执行。Lite 计划更强调任务状态、恢复点、实际执行结果和验证证据。

### `executing-plans`

可复用：先审阅计划；逐任务更新状态；严格执行指定验证；遇到真正阻塞时停止；不在主分支直接实施复杂工作。

合并方式：并入 `feature-development`，避免单独保留一个通用执行 Skill。

### `subagent-driven-development`

可复用：任务上下文要集中；每个任务有局部验证；进度必须持久化；最终进行整分支审查。

需要删除或弱化：删除每个任务强制新子 Agent、逐任务双阶段审查、模型选择、任务 brief/report 脚本和 SDD ledger。子 Agent 只作为可选的独立审查或复杂任务协作手段，不是 Lite 核心。

### `test-driven-development`

可复用：Bug 回归测试先失败再修复；核心业务规则应测试先行；测试验证真实行为；保持修复最小。

需要弱化：删除“任何生产代码都必须先有失败测试”和“代码先写就必须删除重来”的全局铁律。金额、状态机、权限、数据转换、算法、并发、幂等和 Bug 回归仍优先 TDD；简单 CRUD、配置、样式和文案允许实现后做最小必要验证。

### `systematic-debugging`

可复用：稳定复现、收集证据、调用链追踪、单一根因假设、最小实验、回归测试和最小修复；区分症状与根因。

需要调整：复杂 Bug 使用 `docs/debug/<bug-name>.md` 持久记录；把四阶段流程压缩成适合日常使用的证据链；保留多次失败后重新评估设计的停止条件。

### `requesting-code-review`

可复用：按需求、正确性、安全性、可维护性和测试质量审查；严重问题阻塞合并；审查需基于真实 diff 和要求。

### `receiving-code-review`

可复用：先理解和验证意见，再逐项修改并测试；对不适用于当前代码库的意见进行有证据的反驳；不盲目接受外部反馈。

合并方式：将请求审查与接收反馈合并成一个 `code-review` Skill。第一版允许同一 Agent 自检，但 README 明确独立 Reviewer 更可靠。

### `verification-before-completion`

可直接复用：没有最新验证证据不得声称完成；验证命令必须与声明相匹配；测试、构建和需求符合度是不同证据。

需要扩展：将最终证据写回计划文档，使用 `READY_TO_MERGE`、`BLOCKED`、`FAILED` 三种最终状态，并加入分支、工作区、审查和迁移检查。

### `using-git-worktrees`

可复用：复杂开发必须与主线隔离；实施前确认分支和基线；隔离环境应先做基线检查。

需要删除：不实现 Worktree 创建、目录选择、清理和平台原生 Worktree 适配。Lite 默认使用普通 Git Branch，并允许已由平台提供的隔离环境继续使用。

### `finishing-a-development-branch`

可复用：合并前重新验证；失败时不得进入合并；不擅自丢弃工作；不自动合并。

合并方式：把分支检查与合并门禁并入 README 和 `verification-before-completion`，不保留独立收尾 Skill。

## 可选方案

### 方案 A：在根 `skills/` 中新增带 `lite-` 前缀的 Skills

优点：可以直接被现有插件加载；安装最简单。

缺点：会改变完整版对外暴露的 Skills；同类 Skill 同时触发容易冲突；不满足“独立版本、不要破坏原功能”的隔离目标。

### 方案 B：创建根级 `supercoder/` 独立集合

优点：与完整版物理隔离；目录清楚；零运行时依赖；可单独复制、链接或由 Agent 平台加载；模板、示例和 README 可以围绕 Lite 自洽组织。

缺点：需要单独安装或配置 Skill 搜索路径；与完整版同时启用时需要依靠插件命名空间或显式选择，避免同名 Skill 冲突。

### 方案 C：创建 `packages/supercoder/` 和完整多平台构建包

优点：长期发布和版本化能力最好；可独立进入多个插件市场。

缺点：第一版需要复制或改造打包、hook 和平台适配，显著增加维护面，与“优先 Markdown 和现有 Skill 机制”不符。

## 方案对比

| 维度 | 方案 A | 方案 B | 方案 C |
| --- | --- | --- | --- |
| 与完整版隔离 | 弱 | 强 | 强 |
| 第一版复杂度 | 低 | 低 | 高 |
| 误触发风险 | 高 | 低 | 低 |
| 独立安装 | 弱 | 中 | 强 |
| 零运行时依赖 | 是 | 是 | 可保持 |
| 后续扩展 | 中 | 强 | 强 |

## 第一阶段推荐方案（历史基线）

采用方案 B：创建根级 `supercoder/`，包含 README、七个 Skill、四个模板和两个完整示例。Lite 不修改根 `skills/`、hooks、根清单或现有测试。

第一版将其定义为“独立 Skill 集合”，安装时只把 `supercoder/skills/` 注册到目标 Agent，或者使用目标平台提供的插件命名空间加载。完整版和 Lite 可以存在于同一仓库、同一机器；同一会话不应把两个集合的同名 Skill 作为无命名空间的平级 Skill 同时加载。若平台支持插件命名空间，应分别使用 `superpowers:*` 与 `superpowers-lite:*`；若不支持，则每个会话选择一个集合。

暂不增加运行时 hook 或多平台打包脚本。这样可以在不影响完整版的情况下验证 Lite 的文档协议；未来需要独立发布时，再把 `supercoder/` 作为插件根添加平台清单和行为评测。

## 目录与职责设计

```text
supercoder/
├── README.md
├── skills/
│   ├── brainstorming/SKILL.md
│   ├── writing-plans/SKILL.md
│   ├── feature-development/SKILL.md
│   ├── systematic-debugging/SKILL.md
│   ├── code-review/SKILL.md
│   ├── direct-execution/SKILL.md
│   └── verification-before-completion/SKILL.md
├── templates/
│   ├── design-template.md
│   ├── plan-template.md
│   ├── debug-template.md
│   └── review-template.md
└── examples/
    ├── feature-development-example.md
    └── bug-fix-example.md
```

每个 Skill 还可以包含 `agents/openai.yaml` 作为 Codex UI 元数据。该文件不参与路由或执行逻辑，不属于运行时框架；实施阶段使用 `skill-creator` 初始化工具时生成并纳入校验。

公共的任务路由、复杂度判断、状态模型、Git 策略和文档目录约定只在 README 详细定义。各 Skill 只包含自身触发范围、跳过条件、工作流、硬性规则、输出、完成条件与衔接，避免重复。

## 路由与流程设计

### 任务分类

- 新功能、跨文件改造、大型重构：`feature-development`。
- 行为异常、测试失败、构建失败、数据或性能问题：`systematic-debugging`。
- 审查变更或合并准备度：`code-review`。
- 低风险、明确、易验证的小修改：`direct-execution`。

满足任意复杂度条件时使用完整流程：多文件、多模块、数据库、公共接口、核心业务规则、多方案、兼容性、历史数据迁移、三个以上实施步骤、明显业务风险，或权限、金额、状态机、并发、幂等、数据一致性。

### 复杂功能

```text
brainstorming → writing-plans → 创建/确认普通 Git Branch
→ feature-development → verification-before-completion
→ code-review → 修复问题 → 再次验证 → READY_TO_MERGE
```

### 复杂 Bug

```text
systematic-debugging → 必要时 writing-plans
→ 回归测试与最小修复 → verification-before-completion
→ code-review → 修复问题 → 再次验证 → READY_TO_MERGE
```

### 简单修改

```text
direct-execution → 最小必要验证 → 完成
```

执行中一旦发现复杂度升级条件，停止快速路径并切换到对应完整流程。

## 文档协议

- 设计：`docs/designs/<feature-name>.md`。
- 实施计划：`docs/plans/<feature-name>-plan.md`。
- 复杂 Bug：`docs/debug/<bug-name>.md`。
- 审查记录：`docs/reviews/<feature-name>-review.md`。

计划文档是任务状态和验证证据的单一事实来源。任务状态使用 `pending`、`in_progress`、`blocked`、`completed`、`skipped`。整体状态使用 `PENDING`、`BRAINSTORMING`、`DESIGN_READY`、`PLANNING`、`PLAN_READY`、`EXECUTING`、`VERIFYING`、`REVIEWING`、`READY_TO_MERGE`、`COMPLETED`，异常状态使用 `BLOCKED`、`FAILED`、`NEEDS_USER_DECISION`、`NEEDS_REDESIGN`。

## Git 策略

- 新功能：`feature/<feature-name>`。
- Bug 修复：`fix/<bug-name>`。
- 重构：`refactor/<module-name>`。
- 普通任务：`chore/<task-name>`。
- 文档：`docs/<document-name>`。

复杂实施开始前必须确认不在主分支直接开发。若用户已经准备了正确的普通 Branch（本任务当前为 `feature/superpowers-lite`），直接使用，不重复创建。Skill 只指导创建或检查分支，不自动提交或合并。合并必须由用户明确授权。

## 验证与合并门禁

每个计划任务完成后执行与该任务范围匹配的局部验证，并把实际命令、退出状态和关键结果写回计划。最终验证必须重新执行与声明匹配的测试、静态检查、类型检查、构建、迁移或手工验证。

只有同时满足以下条件才能标记 `READY_TO_MERGE`：

- 所有验收标准满足。
- 所有必需计划任务完成。
- 相关测试通过。
- 项目要求的构建通过。
- 数据迁移已验证（如适用）。
- 代码审查通过且没有未处理的 `blocking` 或 `major`。

没有最新证据时只允许报告“已修改、尚未验证”或实际失败状态，不能声称完成。

## 风险

### 同名 Skill 冲突

完整版与 Lite 都有 `brainstorming`、`writing-plans`、`systematic-debugging` 和 `verification-before-completion`。README 必须明确：通过独立插件命名空间加载，或在单个会话中只激活一套无命名空间集合。

### 规则重复或矛盾

公共规则集中在 README；Skill 仅引用并增加特有门禁。验证时检查七个 Skill 的输入、输出和下一跳，避免功能开发、直接执行和调试之间职责重叠。

### 文档状态失真

要求状态变化与实际动作同时写回计划；完成状态必须附最新验证证据；计划变化必须显式更新，禁止静默偏离。

### 同一 Agent 自审的盲区

第一版允许同一 Agent 运行 `code-review`，但 README 和 Skill 要提示：高风险改动应优先使用独立 Reviewer；无论审查者是谁，审查结论都不能替代实际测试。

### Markdown Skill 缺少自动编排

Lite 明确不是工作流引擎。它通过 Agent 行为规范、文档协议和执行门禁工作；不会保证所有平台自动触发。README 将提供明确的调用示例和路由提示词。

## 第一阶段验收标准（历史基线）

- `docs/supercoder/design.md` 与 `implementation-plan.md` 存在且内容完整。
- `supercoder/` 使用推荐的清晰目录结构。
- 恰好实现七个指定 Skill；每个 `SKILL.md` frontmatter 仅含合法的 `name` 和 `description`。
- 每个 Skill 明确触发场景、跳过条件、工作流、强制规则、输出、完成条件和下一跳。
- README 覆盖定位、与完整版区别、安装/使用、路由、复杂度、三类流程、Git、文档、状态、示例提示词、不适用场景和扩展方式。
- 四个模板与两个示例完整、路径一致、状态可追踪，并展示实际验证证据格式。
- 所有内部相对路径存在，Markdown fence 闭合，frontmatter 可被校验工具解析。
- 不修改根 `skills/`、hooks、根插件清单和完整版测试；现有 Superpowers 行为保持不变。
- 运行可用的 Skill 校验工具和项目相关静态检查，并将结果写入实施计划。

## 第一阶段重要假设与待决策项

### 已采用假设

- “与完整版同时存在”指仓库和安装环境可以同时保存两套集合；实际同会话加载依赖平台命名空间能力。
- 第一版不要求发布到市场，因此不增加版本号、发布流水线或平台 hook。
- 文档和 Skill 正文使用中文，以匹配本次需求；路径和状态枚举使用英文，便于工具处理。
- 示例使用虚构但完整的业务任务，不依赖本仓库真实运行时代码。

### 已由 Supercoder 修订解决的决策

- 目标平台确定为个人 Codex，不公开发布；使用独立 `supercoder` 插件和 `0.1.0` 初始版本。
- 自动路由确定为 `using-supercoder` 入口 Skill 加 SessionStart Hook，详细设计如下。

## 设计修订：Supercoder 个人 Codex 插件

### 决策背景

用户确认该能力只供个人 Codex 安装使用，不准备公开发布，并希望像完整版 Superpowers 一样具备统一入口。原方案仅提供七个并列 Skill 和 README 路由，Agent 需要显式选择 Skill，不能在会话开始时建立一致的任务分类与流程门禁。

### 命名与定位

- 产品与插件名：`supercoder`。
- Codex 显示名：`Supercoder`。
- 统一入口 Skill：`using-supercoder`。
- 其他七个执行 Skill 保持原名，由插件命名空间隔离。
- Supercoder 是从 Superpowers 提炼出的个人编码工作流，不替换或修改完整版 Superpowers。

`supercoder` 比 `supercode` 更适合作为统一入口名称：它指向“执行软件工程工作的 Agent 角色”，与 `using-supercoder` 的自然语言语义一致，也便于将来在同一插件内扩展新的编码 Skill。

### 统一入口机制

采用与原版相同的结构思想，但使用 Codex 原生插件格式实现：

1. `.codex-plugin/plugin.json` 声明独立插件及 `skills/` 目录；
2. `hooks/hooks.json` 注册 `SessionStart` Hook；
3. Hook 在 `startup`、`resume`、`clear` 和 `compact` 时读取并注入 `using-supercoder` 正文；
4. `using-supercoder` 先识别是否属于软件开发任务，再按任务类型与复杂度路由；
5. 被路由的执行 Skill 在采取动作前读取自身规则。

入口不采用完整版“只要有 1% 可能就必须加载 Skill”的规则。非编码任务不强制进入 Supercoder；简单、明确、低风险任务进入 `direct-execution`，复杂或高风险任务才进入完整流程。

### 八个 Skills 的职责

```text
using-supercoder                 统一入口、复杂度判断、任务路由、恢复进行中的计划
brainstorming                    需求分析、方案比较、设计文档
writing-plans                    将设计拆为可执行且可追踪的计划
feature-development              在普通 Git Branch 上逐任务实施并记录进度
systematic-debugging             证据驱动的根因定位、回归测试和最小修复
code-review                      需求、正确性、安全性、维护性和测试审查
direct-execution                 简单低风险改动及升级门禁
verification-before-completion   最新验证证据、审查后复验和合并门禁
```

### 插件目录

```text
supercoder/
├── .codex-plugin/plugin.json
├── README.md
├── hooks/
│   ├── hooks.json
│   └── session-start.js
├── skills/
│   ├── using-supercoder/
│   └── <七个执行 Skills>/
├── templates/
└── examples/
```

设计和实施记录迁移到 `docs/supercoder/`。根目录现有 `.codex-plugin/`、`hooks/` 和 `skills/` 不改动，因此完整版 Superpowers 的安装、Hook 与 Skills 保持原样。

### 个人安装方式

开发源保留在本仓库 `supercoder/`。本机安装副本放在个人插件目录，并通过个人 marketplace 注册后执行：

```text
codex plugin add supercoder@personal
```

安装后新开 Codex 会话。首次启用 SessionStart Hook 时，用户需要在 Codex 中审阅并信任该 Hook；插件不自动扩大 Hook 权限或自动执行 Git 合并。

### 新增验收标准

- `supercoder/.codex-plugin/plugin.json` 可通过插件校验。
- `using-supercoder` 可通过 Skill 校验，且 UI 默认提示词显式引用 `$using-supercoder`。
- 插件包含恰好八个职责清晰的 Skills。
- SessionStart Hook 能在本地执行并输出有效 JSON，注入统一入口正文。
- README 的安装、路由、目录和 Hook 信任说明与实际文件一致。
- 个人 marketplace 可以发现 `supercoder`，`codex plugin list` 显示插件已安装。
- 原版 Superpowers 的已跟踪入口文件保持无修改。
