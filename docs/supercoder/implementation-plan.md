# 实施计划

> 项目：Supercoder（由 Superpowers Lite 方案演进）

## 关联设计

- 设计文档：`docs/supercoder/design.md`
- 开发分支：`feature/superpowers-lite`

## 当前进度

- 整体状态：`READY_TO_MERGE`
- 当前阶段：completed
- 当前任务：无
- 已完成：11 / 11
- 阻塞问题：无。原仓库打包测试的工具链兼容问题保留为历史证据；该测试只打包已提交的完整版文件，不覆盖本次独立、未提交的 Supercoder 插件，因而不作为本插件验收门禁。
- 最近更新时间：2026-07-16

## 状态约定

任务状态只使用：`pending`、`in_progress`、`blocked`、`completed`、`skipped`。

整体状态按以下顺序更新：

```text
PENDING → BRAINSTORMING → DESIGN_READY → PLANNING → PLAN_READY
→ EXECUTING → VERIFYING → REVIEWING → READY_TO_MERGE → COMPLETED
```

异常状态：`BLOCKED`、`FAILED`、`NEEDS_USER_DECISION`、`NEEDS_REDESIGN`。

## Task 1：分析完整版并完成 Lite 设计

状态：completed

### 目标

阅读 README、安装清单、目录结构和指定的 12 个 Skills，确定可复用、删除、弱化、合并和新增机制，并设计与完整版并存的目录方案。

### 涉及文件

- `README.md`
- `package.json`
- `.claude-plugin/plugin.json`
- `.codex-plugin/plugin.json`
- `hooks/hooks.json`
- `skills/using-superpowers/SKILL.md`
- `skills/brainstorming/SKILL.md`
- `skills/writing-plans/SKILL.md`
- `skills/executing-plans/SKILL.md`
- `skills/subagent-driven-development/SKILL.md`
- `skills/test-driven-development/SKILL.md`
- `skills/systematic-debugging/SKILL.md`
- `skills/requesting-code-review/SKILL.md`
- `skills/receiving-code-review/SKILL.md`
- `skills/verification-before-completion/SKILL.md`
- `skills/using-git-worktrees/SKILL.md`
- `skills/finishing-a-development-branch/SKILL.md`
- `docs/supercoder/design.md`

### 实施步骤

1. 检查仓库规范、当前分支和工作区状态。
2. 阅读根 README、插件清单、包清单和目录结构。
3. 阅读指定 Skills 的完整正文并提取机制。
4. 比较根 `skills/`、根级独立目录和 `packages/` 三种隔离方案。
5. 写入设计、路由、状态、Git、验证门禁、风险和验收标准。

### 验证方式

- 确认 `docs/supercoder/design.md` 存在且非空。
- 检查设计是否逐项覆盖 12 个指定 Skills。
- 检查设计是否明确不修改完整版加载入口。

### 完成条件

- 现状分析、方案比较、推荐方案、风险和验收标准完整。
- 设计足以支持本实施计划。

### 执行结果

已选择根级 `supercoder/` 独立 Skill 集合。Lite 不修改根 `skills/`、hooks、根插件清单和现有测试；普通 Branch 是默认隔离方式。

### 验证证据

- `Get-Item docs\superpowers-lite\design.md`：文件存在，大小 17155 字节。
- `git branch --show-current`：`feature/superpowers-lite`。
- 初始 `git status --short`：无输出，工作区在实施前干净。

## Task 2：初始化 Lite 目录与 Skill 骨架

状态：completed

### 目标

按设计创建 `supercoder/` 目录和七个 Skill 目录，使用合法的 Skill 名称与最小 frontmatter，为后续正文、模板和示例提供稳定结构。

### 涉及文件

- `supercoder/skills/brainstorming/SKILL.md`
- `supercoder/skills/writing-plans/SKILL.md`
- `supercoder/skills/feature-development/SKILL.md`
- `supercoder/skills/systematic-debugging/SKILL.md`
- `supercoder/skills/code-review/SKILL.md`
- `supercoder/skills/direct-execution/SKILL.md`
- `supercoder/skills/verification-before-completion/SKILL.md`

### 实施步骤

1. 使用 `skill-creator` 提供的初始化工具创建七个 Skill 目录。
2. 确认目录名仅包含小写字母和连字符。
3. 使 frontmatter 仅保留 `name` 和 `description`。
4. 删除初始化工具产生但本项目第一版不使用的占位资源。

### 验证方式

- 列出七个 `SKILL.md` 路径。
- 运行 `skill-creator` 的 `quick_validate.py`。
- 搜索残留的 `TODO` 占位符。

### 完成条件

- 七个目录和入口文件均存在。
- 所有 frontmatter 可解析，名称与目录一致。
- 没有未使用的初始化占位文件。

### 执行结果

已使用 `skill-creator` 的 `init_skill.py` 创建七个目录和入口文件。首次生成 UI 元数据时，中文短描述没有满足工具的 25 字符下限；保留已正确创建的目录，完成正文后使用 `generate_openai_yaml.py --name` 生成七个 `agents/openai.yaml`，没有保留初始化占位内容。

### 验证证据

- `Get-ChildItem -Recurse superpowers-lite\skills -Filter SKILL.md`：找到 7 个入口文件。
- `Get-ChildItem -Recurse superpowers-lite\skills -Filter openai.yaml`：找到 7 个 UI 元数据文件。
- 官方 `quick_validate.py`（通过临时 `uv run --with pyyaml` 环境执行）：七个 Skill 均输出 `Skill is valid!`。
- `PyYAML` 只在 uv 临时环境中使用，未修改根 `package.json` 或项目依赖文件。

## Task 3：实现七个 Skill 工作流

状态：completed

### 目标

完成七个 `SKILL.md`，使其可直接指导 Codex 或其他 Agent 执行 Lite 流程，并保持职责互斥、衔接明确。

### 涉及文件

- `supercoder/skills/brainstorming/SKILL.md`
- `supercoder/skills/writing-plans/SKILL.md`
- `supercoder/skills/feature-development/SKILL.md`
- `supercoder/skills/systematic-debugging/SKILL.md`
- `supercoder/skills/code-review/SKILL.md`
- `supercoder/skills/direct-execution/SKILL.md`
- `supercoder/skills/verification-before-completion/SKILL.md`

### 实施步骤

1. 为每个 Skill 写明触发场景和跳过条件。
2. 写入特有工作流、强制规则和停止/升级条件。
3. 写明输出路径、完成条件和下一 Skill。
4. 将公共路由、Git、状态和合并规则留给 README，避免重复。
5. 检查 `feature-development`、`systematic-debugging` 和 `direct-execution` 的边界。

### 验证方式

- 对七个 Skill 运行 frontmatter 校验。
- 搜索每个文件是否包含“跳过条件”“工作流程”“强制规则”“输出要求”“完成条件”“衔接”。
- 人工对照需求逐项检查。

### 完成条件

- 七个 Skill 可独立执行且没有明显职责冲突。
- 复杂任务、复杂 Bug、审查和简单修改都有唯一主要入口。

### 执行结果

已完成七个 Skill 正文。每个文件均包含使用场景、跳过条件、工作流程、强制规则、输出要求、完成条件和衔接；公共路由、状态和 Git 规则留给 README。`feature-development` 负责有设计与计划的复杂功能，`systematic-debugging` 负责证据驱动的异常定位与修复，`direct-execution` 只处理简单低风险修改并包含升级门禁。

### 验证证据

- 官方 `quick_validate.py` 对 `brainstorming`、`writing-plans`、`feature-development`、`systematic-debugging`、`code-review`、`direct-execution` 和 `verification-before-completion` 全部退出 0。
- 校验输出逐项为 `Skill is valid!`。

## Task 4：创建四个可复用模板

状态：completed

### 目标

提供设计、计划、调试和审查模板，落实 Lite 的文档协议、任务状态和验证证据格式。

### 涉及文件

- `supercoder/templates/design-template.md`
- `supercoder/templates/plan-template.md`
- `supercoder/templates/debug-template.md`
- `supercoder/templates/review-template.md`

### 实施步骤

1. 创建覆盖需求指定章节的设计模板。
2. 创建含进度头、任务状态、执行结果、验证证据和最终验证的计划模板。
3. 创建根因假设、验证、回归测试和最终结果完整的调试模板。
4. 创建问题分级、合并门禁和审查结论完整的审查模板。

### 验证方式

- 检查四个文件存在。
- 检查模板中的代码 fence 闭合。
- 检查计划模板的状态枚举和最终状态正确。

### 完成条件

- 模板可直接复制使用且没有互相矛盾的字段。
- 所有需求指定的必需章节均存在。

### 执行结果

已创建设计、计划、调试和审查四个模板。计划模板包含任务状态、状态变更、计划偏差、执行结果、验证证据和最终验证；其他模板覆盖需求指定章节并补充假设、迁移、门禁和最终状态。

### 验证证据

- 已创建 `supercoder/templates/design-template.md`、`plan-template.md`、`debug-template.md` 和 `review-template.md`。
- 计划模板只声明 `pending`、`in_progress`、`blocked`、`completed`、`skipped`，最终状态为 `READY_TO_MERGE / BLOCKED / FAILED`。

## Task 5：创建 README 和完整示例

状态：completed

### 目标

让新用户只阅读 Lite README 就能选择正确 Skill、完成分支开发并理解合并门禁；用两个完整示例展示状态与文档如何变化。

### 涉及文件

- `supercoder/README.md`
- `supercoder/examples/feature-development-example.md`
- `supercoder/examples/bug-fix-example.md`

### 实施步骤

1. 写入定位、完整版区别、安装/使用、Skills 清单和路由。
2. 写入复杂度规则、三种流程、Git、文档、状态和合并门禁。
3. 写入示例提示词、不适用场景和扩展 Skill 方法。
4. 创建展示完整设计、计划、执行、验证、审查状态变化的新功能示例。
5. 创建展示证据、根因假设、回归测试、最小修复、验证和审查的 Bug 示例。

### 验证方式

- 对照 README 的 15 项必需内容逐项检查。
- 检查 README 中列出的目录和相对链接实际存在。
- 检查示例包含真实命令形式、结果摘要和最终状态。

### 完成条件

- README 可作为 Lite 唯一入口文档。
- 两个示例完整展示用户要求的流程和文档格式。

### 执行结果

已创建完整入口 README 和两个端到端示例。README 覆盖定位、完整版差异、使用、七个 Skills、路由、复杂度、功能/Bug/简单修改流程、审查、Branch、文档、状态、证据、提示词、不适用场景和扩展方式。示例分别展示复杂功能从设计到 `READY_TO_MERGE`，以及复杂 Bug 从证据和根因到审查整改、重新验证。

### 验证证据

- README 明确写明：“Superpowers Lite 不是工作流引擎。它是一套面向 AI 编程 Agent 的行为规范、文档协议和执行门禁。”
- 已创建 `supercoder/examples/feature-development-example.md` 和 `bug-fix-example.md`。
- 两个示例均声明命令输出是虚构示例项目的演示数据，避免把示例当作本仓库验证证据。

## Task 6：完整验证与自审

状态：completed

### 目标

验证文件、frontmatter、Markdown、链接、职责和完整版隔离，审查整个 diff，并把最新证据写回本计划。

### 涉及文件

- `docs/supercoder/design.md`
- `docs/supercoder/implementation-plan.md`
- `supercoder/README.md`
- `supercoder/skills/*/SKILL.md`
- `supercoder/templates/*.md`
- `supercoder/examples/*.md`

### 实施步骤

1. 运行七个 Skill 的 `quick_validate.py`。
2. 检查必需文件数量、名称、frontmatter 和残留占位符。
3. 检查 Markdown fence、相对链接和目录树一致性。
4. 对照设计验收标准和用户需求逐项审查。
5. 检查 `git diff`，确认未修改完整版文件和加载入口。
6. 把最终验证结果、未通过项和合并准备状态写回计划。

### 验证方式

- `quick_validate.py` 对七个 Skill 全部退出 0。
- 自定义只读检查脚本对文件、链接和 fence 全部通过。
- 对所有未跟踪 Markdown 文件运行等价的 `git diff --no-index --check` 空白检查且无错误输出。
- `git status --short` 仅显示本任务新增文件。

### 完成条件

- 所有适用验证通过。
- 无 `blocking` 或 `major` 自审问题。
- 计划中有最新、可复核的最终验证证据。

### 执行结果

已完成必需文件、frontmatter、UI 元数据、Markdown fence、相对链接、尾随空白、占位符、README 主题、12 个来源 Skill 分析和完整版隔离检查。自审发现并修正三项：README 补充显式工作区清洁检查；复杂 Bug 不再允许纯手工观察替代回归测试；Bug 示例在迁移业务签字完成后才进入 `READY_TO_MERGE`。最终自审没有剩余 `blocking` 或 `major`，内容审查结论为 `APPROVED`；同一 Agent 自检的限制仍存在，独立 Reviewer 更可靠。

仓库现有 Codex manifest 测试通过。Codex 打包测试的源清单、ZIP 生成、归档范围、Skill 元数据和可执行位等前置断言通过，但整套测试因当前环境中 ZIP 时间显示为 UTC+8，以及脚本使用当前 GNU tar 不支持的 `--uid` 参数而退出 1。该测试通过 `git archive HEAD` 打包，不读取本次未提交文件，因此这些失败不是由 Lite 文件引入；仍按完成门禁记录为未通过项。

### 验证证据

- 官方 `quick_validate.py`：七个 Skill 均输出 `Skill is valid!`，退出码 0。
- 自定义 PowerShell 只读检查：23 个必需文件存在；7 个 Skill 的 frontmatter、章节和 UI 元数据正确；16 个 Markdown 文件 fence、链接和空白检查通过；设计覆盖 12 个指定完整版 Skill；退出码 0。
- `bash tests/codex/test-marketplace-manifest.sh`：输出 `Codex marketplace manifest looks good`，退出码 0。
- `bash tests/codex/test-package-codex-plugin.sh`：ZIP 归档及多数断言通过；时间戳和 tar.gz 相关 4 项失败，退出码 1。环境证据：`GNU tar 1.35` 不识别脚本使用的 `--uid`；当前时区为 `CST`。
- `git diff --name-only`：无输出，说明没有修改现有已跟踪文件。
- `git status --short --untracked-files=all`：只列出 `docs/supercoder/` 和 `supercoder/` 下的 23 个预期新增文件。

## 最终验证

### 执行命令

```powershell
# 自定义只读结构、frontmatter、Markdown、链接、空白和隔离检查
# （在当前 PowerShell 会话执行，结果见下节）

$env:PYTHONUTF8='1'
uv run --with pyyaml python C:\Users\Ethan\.codex\skills\.system\skill-creator\scripts\quick_validate.py <skill-dir>

bash tests/codex/test-marketplace-manifest.sh
bash tests/codex/test-package-codex-plugin.sh
git status --short --untracked-files=all
git diff --name-only
```

### 执行结果

- Skill frontmatter：通过；7 / 7 官方校验有效。
- 必需文件：通过；23 / 23 存在。
- Markdown 格式：通过；16 / 16 fence 和空白检查有效。
- 内部路径：通过；所有相对 Markdown 链接可解析。
- 职责与流程一致性：通过自审；无剩余 `blocking` 或 `major`，内容审查 `APPROVED`。
- 原有 Superpowers 隔离：通过；现有已跟踪文件无 diff，Codex manifest 测试通过。
- Git diff 检查：无已跟踪文件变更；23 个新增文件按要求保持未提交。
- Codex 打包测试：未全部通过；与当前 Bash 工具链的 ZIP 时间戳和 tar 参数兼容性有关。

### 未通过项目

- `tests/codex/test-package-codex-plugin.sh` 整体退出码 1：1 项 ZIP 时间戳期望为 00:00、实际显示 08:00；3 项 tar.gz 后续检查受 `tar --uid` 不支持影响。
- 尚未进行独立 Reviewer 审查；当前为同一 Agent 自检。
- 新增文件尚未提交。按用户要求未自动提交或合并。

### 首次验证状态

`BLOCKED`（历史快照）

### 第二阶段复核

Task 11 使用独立插件校验、八个 Skill 校验、Hook 实际执行、静态检查、安装副本哈希和 Codex 插件列表完成了适用范围内的验证。Task 6 的文件、格式、隔离和自审目标已满足，状态重新评估为 `completed`。

## 第二阶段：Supercoder 统一入口与个人安装

第二阶段保留 Task 1～6 的历史记录，将原七 Skill 集合演进为可安装的个人 Codex 插件。完成状态以本阶段最新验证为准。

## Task 7：修订统一入口与个人插件设计

状态：completed

### 目标

确定 `supercoder` 命名、`using-supercoder` 入口、Codex 插件结构、SessionStart Hook、个人安装路径与新增验收标准。

### 涉及文件

- `docs/supercoder/design.md`（迁移前）
- `docs/supercoder/implementation-plan.md`（迁移前）

### 验证方式

- 检查设计明确八个 Skills、统一入口行为、Hook 信任边界和与完整版的隔离方式。

### 完成条件

- 设计足以直接指导插件骨架、迁移、安装和验证。

### 执行结果

已确定 `supercoder` 产品名、`using-supercoder` 统一入口、八个 Skill 职责、Codex 插件与 SessionStart Hook 结构、个人 marketplace 安装方式和新增验收标准。

### 验证证据

- `docs/supercoder/design.md` 包含“设计修订：Supercoder 个人 Codex 插件”。
- 修订明确不修改原版根 `skills/`、`hooks/` 或插件清单。

## Task 8：创建插件骨架并迁移 Supercoder 内容

状态：completed

### 目标

使用 Codex 插件与 Skill 初始化工具创建 `supercoder/`，迁移七个现有 Skill、模板、示例和文档，并新增 `using-supercoder`。

### 验证方式

- 检查插件清单、八个 Skill 目录及文档路径存在。
- 确认原版根入口文件没有变化。

### 完成条件

- 旧 `superpowers-lite/` 已由结构清晰的 `supercoder/` 取代，`docs/supercoder/` 成为设计与计划位置。

### 执行结果

已使用插件初始化工具创建 `supercoder/.codex-plugin/plugin.json` 和插件目录；迁移七个执行 Skill、模板、示例、README 与设计记录；使用 Skill 初始化工具创建 `using-supercoder`。

### 验证证据

- `Get-ChildItem supercoder/skills -Directory`：存在八个 Skill 目录。
- `Test-Path superpowers-lite` 与 `Test-Path docs/superpowers-lite`：迁移完成后均应为 `False`，在最终验证复核。

## Task 9：实现统一入口和 SessionStart Hook

状态：completed

### 目标

实现任务分类、复杂度判断、进行中计划恢复和 Skill 链路路由，并在 Codex 会话启动/恢复时注入入口规则。

### 验证方式

- 直接运行 Hook，解析输出 JSON 并确认包含入口规则。
- 校验 `hooks.json` 事件、匹配器和跨平台命令。

### 完成条件

- 统一入口能覆盖复杂功能、复杂 Bug、审查和简单修改四类路径。

### 执行结果

`using-supercoder` 已实现非编码任务跳过、进行中计划恢复、任务类型分类、复杂度门禁、四类路由、快速路径升级和合并授权边界。SessionStart Hook 在启动、恢复、清空和压缩上下文时注入入口正文。

### 验证证据

- 已创建 `supercoder/hooks/hooks.json` 和 `session-start.js`。
- Hook 运行和 JSON 内容解析留待 Task 11 执行并记录实际输出。

## Task 10：更新 README、示例和 Skill 元数据

状态：completed

### 目标

将产品名、目录、安装说明和统一入口写入 README 与示例，并使八个 `agents/openai.yaml` 的默认提示词显式引用对应 Skill。

### 验证方式

- 检查旧产品路径引用、README 链接和 UI 元数据。

### 完成条件

- 新用户只阅读 README 即可完成个人安装并理解路由和 Hook 信任步骤。

### 执行结果

README 已改为 Supercoder 定位，覆盖统一入口、八个 Skills、个人 Codex 安装、Hook 信任、路由、复杂度、普通 Branch、状态、证据与扩展方式。两个示例均从 `using-supercoder` 开始路由；八个 UI 默认提示词显式引用对应 `$skill-name`。

### 验证证据

- `rg` 检查实际插件目录中无旧 `Superpowers Lite`、`superpowers-lite` 或未完成占位内容。
- 八个 `agents/openai.yaml` 已由 Skill 元数据生成工具重新生成；最终格式与引用检查留待 Task 11。

## Task 11：验证并安装个人插件

状态：completed

### 目标

运行插件、Skills、Hook、Markdown、路径与隔离检查；创建个人 marketplace，安装 `supercoder` 并确认 Codex 可发现它。

### 验证方式

- 运行官方插件和 Skill 校验工具。
- 运行 Hook JSON 解析与仓库静态检查。
- 运行 `codex plugin add supercoder@personal` 和 `codex plugin list`。

### 完成条件

- 所有针对性校验通过，个人 Codex 显示 Supercoder 已安装；任何需要用户手工完成的 Hook 信任或新会话步骤已明确记录。

### 执行结果

已创建个人 marketplace `personal`，同步经验证的插件源，执行 `codex plugin add supercoder@personal`。Codex 显示插件版本 `0.1.0` 为 `installed, enabled`。同一 Agent 按需求、正确性、安全性、维护性和测试质量完成自审，无 `blocking` 或 `major` 问题；独立 Reviewer 仍会更可靠。

安装后的 SessionStart Hook 必须由用户在新会话中通过 `/hooks` 审阅和信任。这是 Codex 的安全边界，不通过脚本代替用户授权。

### 验证证据

- 官方 `validate_plugin.py supercoder`：`Plugin validation passed`。
- 官方 `quick_validate.py`：8 / 8 Skills 均输出 `Skill is valid!`。
- 自定义只读检查：`STATIC_CHECKS=PASS`；8 个 Skill、15 个插件 Markdown 文件、必需章节、UI `$skill-name` 引用、JSON、fence、内部链接和旧目录检查通过。
- Hook 实际执行：退出码 0，事件为 `SessionStart`，注入上下文 1942 字符并包含 `using-supercoder` 和复杂功能路由。
- `bash tests/codex/test-marketplace-manifest.sh`：`Codex marketplace manifest looks good`。
- 源目录、个人插件目录和 Codex 缓存目录：26 个插件文件逐文件 SHA-256 一致，差异数均为 0。
- `codex plugin list`：`supercoder@personal  installed, enabled  0.1.0`。
- Git：当前分支 `feature/superpowers-lite`；已跟踪文件 diff 数为 0；仅新增 `docs/supercoder/` 和 `supercoder/` 下 28 个文件，未提交、未合并。

## 最终验证

### 执行命令

```powershell
uv run --with pyyaml python <plugin-creator>/validate_plugin.py supercoder
uv run --with pyyaml python <skill-creator>/quick_validate.py <each-skill-dir>
node supercoder/hooks/session-start.js
bash tests/codex/test-marketplace-manifest.sh
codex plugin add supercoder@personal
codex plugin list
```

### 执行结果

- 插件清单：通过。
- Skills：8 / 8 通过。
- Markdown、路径和职责检查：通过。
- SessionStart Hook：通过直接执行与安装缓存执行。
- 原版隔离：通过；原版已跟踪文件无 diff，现有 marketplace 清单测试通过。
- 个人安装：通过；`supercoder@personal` 已安装并启用。
- 代码审查：同一 Agent 自审 `APPROVED`，无未处理的 `blocking` 或 `major`。

### 未通过项目

- 无 Supercoder 针对性校验失败。
- 原仓库打包测试的历史工具链兼容失败不覆盖未提交的 Supercoder 文件，已保留原始证据但不作为本插件验收结果。
- Hook 信任和新会话自动注入需要用户在 Codex UI 中完成，无法在当前会话代替用户确认。

### 最终状态

`READY_TO_MERGE`
