# Supercoder

Supercoder 是从 Superpowers 提炼出的个人 Codex 软件工程插件。它通过统一入口 `using-supercoder` 判断任务类型、复杂度和风险：复杂工作执行设计、计划、分支实施、进度记录、验证和代码审查，简单、明确、低风险的修改走快速路径。

> **Supercoder 不是工作流引擎。**
>
> **它是一套面向 AI 编程 Agent 的行为规范、文档协议和执行门禁。**

它不提供任务调度服务、状态数据库或自动合并能力。Codex 通过插件中的 `SKILL.md` 执行流程，通过项目内 Markdown 文档保存设计、计划、进度、调试证据和审查结论。SessionStart Hook 只负责注入统一入口规则，不替代执行 Skill，也不会自动修改代码或 Git 状态。

第一次使用或希望获得最佳提示词模板时，请阅读 [Supercoder 使用指南](docs/usage-guide.md)。

## 核心原则

```text
复杂功能先设计。
设计完成再计划。
按照计划分步执行。
通过文档记录进度。
通过测试证明结果。
验证和审查通过后再合并。
```

没有最新验证证据，不得声称任务完成。Supercoder 不采用“只要有 1% 可能适用就必须调用 Skill”的规则：复杂、高风险、跨模块任务必须使用完整流程；简单、明确、低风险且容易验证的任务允许直接执行。

## 与完整版 Superpowers 的区别

| 维度 | 完整版 Superpowers | Supercoder |
| --- | --- | --- |
| 定位 | 完整、强约束的软件开发方法论 | 日常开发可采用的行为规范和门禁 |
| Skill 触发 | 会话开始强制检查，极低适用概率也调用 | 按任务类型、复杂度和风险路由 |
| 需求设计 | 所有创作性工作先 brainstorming | 复杂或有歧义的工作必须设计；简单修改可跳过 |
| Git 隔离 | 优先 Git Worktree | 默认普通 Git Branch；已有隔离环境也可用 |
| 执行 | 推荐逐任务子 Agent 或批次执行 | 同一 Agent 按计划执行；子 Agent 可选 |
| TDD | 所有功能和修复严格测试先行 | 核心规则和 Bug 回归优先测试先行 |
| 代码审查 | 逐任务与整分支多级审查 | 默认一次合并前审查；高风险可增加独立审查 |
| 收尾 | 独立分支收尾 Skill | 合并门禁合入验证 Skill 和本 README |
| 用户确认 | 多个强制审批点 | 只在核心设计歧义、权限扩张或外部动作前请求决策 |
| 统一入口 | `using-superpowers`，强制优先检查 Skill | `using-supercoder`，按类型、复杂度和风险路由 |
| 运行时 | 包含多平台 hook、适配和部分脚本 | 仅 Codex 插件清单和轻量 SessionStart Hook |

Supercoder 不修改或替换仓库根目录 `../skills/`、`../hooks/` 或根插件清单中的完整版内容。

## 目录结构

```text
supercoder/
├── .codex-plugin/
│   └── plugin.json
├── README.md
├── hooks/
│   ├── hooks.json
│   └── session-start.js
├── skills/
│   ├── using-supercoder/
│   │   ├── SKILL.md
│   │   └── agents/openai.yaml
│   ├── brainstorming/
│   │   ├── SKILL.md
│   │   └── agents/openai.yaml
│   ├── writing-plans/
│   │   ├── SKILL.md
│   │   └── agents/openai.yaml
│   ├── feature-development/
│   │   ├── SKILL.md
│   │   └── agents/openai.yaml
│   ├── systematic-debugging/
│   │   ├── SKILL.md
│   │   └── agents/openai.yaml
│   ├── code-review/
│   │   ├── SKILL.md
│   │   └── agents/openai.yaml
│   ├── direct-execution/
│   │   ├── SKILL.md
│   │   └── agents/openai.yaml
│   └── verification-before-completion/
│       ├── SKILL.md
│       └── agents/openai.yaml
├── templates/
│   ├── design-template.md
│   ├── plan-template.md
│   ├── debug-template.md
│   └── review-template.md
└── examples/
    ├── feature-development-example.md
    └── bug-fix-example.md
```

`agents/openai.yaml` 只提供 Codex Skill 列表和默认提示的 UI 元数据，不实现流程逻辑。Codex 会自动发现插件默认位置的 `hooks/hooks.json`；`session-start.js` 读取 `using-supercoder/SKILL.md` 并将其作为会话上下文注入。

## 安装或使用

### 从当前源码仓库安装到个人 Codex

开发源位于本仓库 `supercoder/`。个人安装使用本机 marketplace 中的 `supercoder@personal`：

```powershell
codex plugin add supercoder@personal
```

安装完成后新开 Codex 会话。首次加载 SessionStart Hook 时，在 Codex 的 `/hooks` 界面审阅命令并信任本插件。Hook 只运行本插件内的 `hooks/session-start.js`，读取统一入口 Skill 并输出上下文 JSON。

个人 marketplace 和安装副本由安装过程维护；修改本仓库开发源后，需要同步安装副本、更新插件版本或缓存标识，再重新安装/刷新插件。不要直接修改 Codex 缓存目录中的副本。

### 不安装时显式使用

可以直接让 Codex 读取 `supercoder/skills/using-supercoder/SKILL.md`，但此方式不会自动启用 SessionStart Hook。它适合开发和排查插件本身，不是日常使用的推荐方式。

### 与完整版并存

完整版和 Supercoder 可以在同一仓库、同一机器上保存。它们是独立插件；同名执行 Skill 通过插件来源区分。为避免两个统一入口同时争夺路由：

- 日常会话只启用一套统一入口，或在提示中明确指定 `$using-supercoder`。
- 不要把 `supercoder/skills/` 覆盖到完整版根 `skills/`。
- Supercoder 的安装和更新不得修改完整版插件目录或根 Hook。

## Skills 列表

| Skill | 主要职责 | 主要输出 |
| --- | --- | --- |
| `using-supercoder` | 统一入口；恢复计划并按类型、复杂度和风险路由 | 唯一主要执行路径与下一 Skill |
| `brainstorming` | 分析复杂需求，比较 2～3 个方案 | `docs/designs/<feature-name>.md` |
| `writing-plans` | 把设计拆成可执行、可恢复任务 | `docs/plans/<feature-name>-plan.md` |
| `feature-development` | 在普通 Branch 上按计划逐任务实现 | 持续更新计划状态和验证证据 |
| `systematic-debugging` | 复现、收集证据、验证根因、最小修复 | `docs/debug/<bug-name>.md`（复杂 Bug） |
| `code-review` | 审查需求、正确性、安全、维护性和测试 | `docs/reviews/<feature-name>-review.md`（可选） |
| `direct-execution` | 快速完成简单低风险修改 | 修改结果和最小验证证据 |
| `verification-before-completion` | 运行最新验证并执行合并门禁 | 计划中的“最终验证”和最终状态 |

## 任务路由规则

`using-supercoder` 是统一入口。SessionStart Hook 已经注入它时，不需要重复加载；收到软件开发任务后，由它先检查进行中的计划，再完成以下分类：

```text
新功能开发 → feature-development
Bug 修复   → systematic-debugging
代码审查   → code-review
普通小修改 → direct-execution
```

路由时先判断“问题类型”，再判断“复杂度”：

1. 行为异常、失败或数据问题始终先进入 `systematic-debugging`，不要假装是普通修改。
2. 新能力、重构或结构调整先判断复杂度；复杂时先 `brainstorming` 和 `writing-plans`。
3. 纯审查不实施代码，进入 `code-review`。
4. 只有明确、低风险、易验证且不触发复杂度条件时使用 `direct-execution`。

## 复杂度判断规则

满足以下任意条件即视为复杂任务：

- 涉及多个文件或多个模块。
- 修改数据库结构或需要迁移历史数据。
- 修改公共接口或可能影响向后兼容。
- 修改核心业务规则。
- 存在多个可选技术方案。
- 预计包含三个以上实施步骤。
- 修改失败可能造成明显业务风险。
- 涉及权限、金额、状态机、并发、幂等或数据一致性。

复杂任务必须经过：

```text
brainstorming → writing-plans → 对应执行 Skill
→ verification-before-completion
```

简单任务允许：

```text
direct-execution → 最小必要验证 → 完成
```

执行快速路径时发现任何复杂度条件，立即升级流程，不要把复杂工作拆成多个“小修改”规避门禁。

## 新功能完整执行流程

```text
理解需求
→ brainstorming
→ 保存 docs/designs/<feature-name>.md
→ writing-plans
→ 保存 docs/plans/<feature-name>-plan.md
→ 创建或确认 feature/<feature-name> Branch
→ feature-development
→ 每个任务局部验证并回写证据
→ verification-before-completion
→ code-review
→ 修复审查问题
→ 再次 verification-before-completion
→ READY_TO_MERGE
→ 用户明确要求后才合并
```

设计存在影响核心方案的歧义时使用 `NEEDS_USER_DECISION`；实施发现设计根本错误时使用 `NEEDS_REDESIGN` 并返回 brainstorming。

## Bug 修复完整执行流程

```text
明确预期与实际行为
→ systematic-debugging
→ 稳定复现、收集证据、分析调用链
→ 验证单一根因假设
→ 复杂 Bug 保存 docs/debug/<bug-name>.md
→ 必要时 writing-plans
→ 添加失败的回归测试
→ 最小修复
→ 局部和全面验证
→ verification-before-completion
→ code-review
→ 修复审查问题并再次验证
→ READY_TO_MERGE
```

连续三次修复尝试失败时停止叠加补丁，重新检查根因或架构。

## 普通小修改流程

```text
理解修改目标
→ 定位文件
→ direct-execution
→ 复查 diff
→ 执行最小必要验证
→ 报告修改、命令、结果和限制
```

简单任务不强制设计、计划、正式审查或独立分支，但项目规范或用户要求优先。

## 代码审查流程

```text
code-review
→ 需求符合度
→ 正确性
→ 安全性
→ 可维护性
→ 测试质量
→ blocking / major / minor / suggestion
→ APPROVED 或 CHANGES_REQUIRED
```

存在 `blocking`、未处理的 `major`、测试失败、构建失败、验收标准未满足或数据库迁移未经验证时，不得合并。第一版允许同一 Agent 自检，但高风险改动使用独立 Reviewer 更可靠。

## Git Branch 使用方式

Supercoder 默认使用普通 Git Branch，不强制 Worktree：

```text
新功能：feature/<feature-name>
Bug 修复：fix/<bug-name>
重构：refactor/<module-name>
普通任务：chore/<task-name>
文档：docs/<document-name>
```

复杂开发开始前：

```bash
git branch --show-current
git status --short
git switch -c feature/<feature-name>
```

只有尚未在正确分支时才运行 `git switch -c`。不要覆盖用户已有修改，不要自动提交、推送、删除或合并分支。

合并前检查：

- 当前分支与计划一致，且不是主分支。
- 已检查工作区是否干净；若不干净，所有未提交变更均已识别为当前任务内容，且不会夹带无关修改。
- 所有必需计划任务完成。
- 相关测试和项目要求的构建通过。
- 迁移已验证（如适用）。
- 审查没有 `blocking` 或未处理的 `major`。
- 计划最终状态为 `READY_TO_MERGE`。

即使全部通过，也等待用户明确要求后再合并。

## 文档目录约定

| 文档 | 默认路径 | 模板 |
| --- | --- | --- |
| 功能设计 | `docs/designs/<feature-name>.md` | [`templates/design-template.md`](templates/design-template.md) |
| 实施计划 | `docs/plans/<feature-name>-plan.md` | [`templates/plan-template.md`](templates/plan-template.md) |
| 复杂 Bug | `docs/debug/<bug-name>.md` | [`templates/debug-template.md`](templates/debug-template.md) |
| 代码审查 | `docs/reviews/<feature-name>-review.md` | [`templates/review-template.md`](templates/review-template.md) |

计划文档是任务状态、实际进度、计划变化和验证证据的单一事实来源。对话中的 todo 不能替代计划文档。

## 任务状态说明

### 单个计划任务

```text
pending → in_progress → completed
                     ↘ blocked
                     ↘ skipped（必须记录原因）
```

只使用：`pending`、`in_progress`、`blocked`、`completed`、`skipped`。同一时间通常只有一个任务为 `in_progress`。

### 整体状态

```text
PENDING
→ BRAINSTORMING
→ DESIGN_READY
→ PLANNING
→ PLAN_READY
→ EXECUTING
→ VERIFYING
→ REVIEWING
→ READY_TO_MERGE
→ COMPLETED
```

异常状态：

- `BLOCKED`：缺少外部条件或决策，当前无法继续。
- `FAILED`：实际验证已执行并失败。
- `NEEDS_USER_DECISION`：核心设计取舍需要用户决定。
- `NEEDS_REDESIGN`：现有设计无法安全或正确实施。

`READY_TO_MERGE` 表示门禁满足但尚未合并；只有实际合并或用户定义的交付动作完成后才使用 `COMPLETED`。

## 验证证据规则

每项证据至少记录：实际命令或手工步骤、退出状态、关键结果、执行时间和适用范围。根据项目选择单元测试、集成测试、API 测试、迁移、静态检查、类型检查、构建、页面操作、日志、性能、安全或回归测试。

以下内容不是证据：

- “代码看起来正确”。
- “理论上应该没问题”。
- “之前测试通过”。
- “Agent 说已经完成”。
- 用局部测试外推所有测试通过。

只有“验收满足 + 任务完成 + 相关测试通过 + 构建通过 + 审查通过”才能标记 `READY_TO_MERGE`。

## 示例提示词

复杂新功能：

```text
使用 $using-supercoder。先判断复杂度；如果是复杂功能，使用 brainstorming
分析现有代码、比较方案并保存设计，再用 writing-plans 创建状态计划。
确认普通 Git Branch 后按 feature-development 执行，每个任务回写验证证据。
最后验证、代码审查，但不要自动合并。
```

复杂 Bug：

```text
使用 $using-supercoder 路由到 systematic-debugging。先稳定复现并收集证据，
一次验证一个根因假设，为 Bug 添加回归测试并做最小修复。
把复杂问题记录到 docs/debug，完成验证和代码审查，不要自动合并。
```

简单修改：

```text
先用 $using-supercoder 判断复杂度。如果这是明确、低风险、单文件且容易验证的修改，
使用 direct-execution 直接修改并运行最小必要验证；发现复杂度升级就停止快速路径。
```

代码审查：

```text
使用 $using-supercoder 路由到 code-review，审查当前分支相对目标分支的完整 diff。
按 blocking、major、minor、suggestion 分级，先列问题，再判断是否允许合并。
```

## 完整示例

- [`examples/feature-development-example.md`](examples/feature-development-example.md)：从用户需求到 `READY_TO_MERGE` 的新功能流程。
- [`examples/bug-fix-example.md`](examples/bug-fix-example.md)：从复现与根因假设到最小修复、验证和审查。

## 不适用场景

- 需要可视化编排、审批流、定时任务或跨系统状态同步的工作流平台。
- 生产发布自动化、变更管理系统或合规签名系统。
- 需要完整版逐任务子 Agent、双重审查、强制 Worktree 或全量严格 TDD 的团队。
- 非软件工程任务，或没有文件、代码、配置、测试和交付门禁的纯咨询任务。
- 依赖特定业务域知识但尚未提供组织规则、架构或数据契约的任务。

这些场景可以在 Supercoder 之上增加工具或专用 Skill，但不要把 Supercoder 描述为它没有实现的运行时系统。

## 如何扩展新的 Skill

1. 确认新能力不能由现有八个 Skill 的职责覆盖，避免把流程拆得过细。
2. 使用小写连字符目录名，在 `skills/<skill-name>/SKILL.md` 创建 Skill。
3. frontmatter 只包含 `name` 和 `description`；description 同时写明能力和触发时机。
4. 正文至少包含使用场景、跳过条件、工作流程、强制规则、输出要求、完成条件和衔接。
5. 把公共路由和状态规则留在 README；把详细、按需加载的知识放到 `references/`，确定性重复操作才放到 `scripts/`。
6. 如面向 Codex UI，生成并校验 `agents/openai.yaml`。
7. 运行 Skill frontmatter 校验、路径检查和真实任务前向测试。
8. 更新 Skills 列表、路由、目录树和至少一个示例。

Skill 应短而明确，只包含 Agent 执行该职责所需的非显然信息。扩展后仍要保持一个任务类型只有一个主要入口。
