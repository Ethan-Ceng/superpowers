---
name: using-supercoder
description: Use as the unified entry for software development work in Supercoder. Classifies coding tasks by type, complexity, and risk; resumes active plans; and routes to brainstorming, planning, feature development, systematic debugging, code review, direct execution, or verification.
---

# Using Supercoder

Supercoder 的统一入口。先确认任务是否属于软件开发，再选择最小但足够安全的流程。不要把所有任务强制升级为完整工程流程。

## 使用场景

- Codex 会话开始、恢复、清空或上下文压缩后收到编码任务。
- 用户只描述了目标，尚未指定应该使用哪个 Supercoder Skill。
- 需要从计划文档恢复之前中断的复杂开发。

## 跳过条件

- 任务不是软件开发、代码审查、调试或相关工程文档工作。
- 上级指令已经明确指定一个更具体的 Skill；直接读取并遵循该 Skill。
- 子任务由上级 Agent 明确限定了范围和执行方式；完成该子任务，不重新规划整个项目。

## 工作流程

1. 检查仓库说明、当前分支、工作区状态，以及 `docs/plans/` 中是否存在 `in_progress` 或 `blocked` 的关联计划。若存在，优先从计划记录的恢复点继续。
2. 识别任务类型：新功能/重构、Bug/异常、代码审查、普通小修改。
3. 判断复杂度。满足任一条件即视为复杂或高风险：多文件、多模块、数据库、公共接口、核心业务规则、多种技术方案、兼容性、历史数据迁移、三个以上实施步骤、明显业务风险，或权限、金额、状态机、并发、幂等、数据一致性。
4. 按下列规则路由，并在采取对应动作前读取目标 Skill：

```text
复杂新功能/重构
→ brainstorming → writing-plans → 普通 Git Branch
→ feature-development → verification-before-completion
→ code-review → 修复问题 → 再次验证 → READY_TO_MERGE

复杂 Bug/异常
→ systematic-debugging → 必要时 writing-plans
→ 回归测试与最小修复 → verification-before-completion
→ code-review → 再次验证 → READY_TO_MERGE

仅代码审查
→ code-review → 问题分级 → 合并判断

简单、明确、低风险且易验证的修改
→ direct-execution → 最小必要验证 → 完成
```

5. 执行中若发现复杂度判断不成立，立即停止快速路径并升级到对应流程。计划或设计存在重大问题时回退到 `writing-plans` 或 `brainstorming`。

## 强制规则

- 不采用“有 1% 可能适用就必须调用 Skill”的规则；以任务类型、复杂度和风险为依据。
- 复杂开发必须有设计文档、实施计划和独立普通 Git Branch。不要强制 Git Worktree。
- 计划文档是复杂任务进度、阻塞、执行结果和验证证据的事实来源；状态变化后立即更新。
- 没有最新验证证据，不得声称完成、修复或可合并。
- 不自动提交、推送、创建 PR 或合并，除非用户明确授权。
- 用户指令优先，但不能用用户的完成期望替代实际验证结果。

## 输出要求

- 明确本次任务的类型、复杂度结论和选定的下一 Skill；明显的简单任务可以一句话说明后直接执行。
- 复杂度来自非显然条件时，列出触发完整流程的条件。
- 恢复任务时，说明读取的计划文档、当前任务和阻塞状态。

## 完成条件

- 已选择唯一主要执行路径，或已确认不属于 Supercoder 范围。
- 下一 Skill 获得了完成工作所需的上下文，且没有绕过适用的设计、计划、分支或验证门禁。

## 衔接

入口只负责分类与路由，不代替各执行 Skill。路由后读取并遵循 `brainstorming`、`writing-plans`、`feature-development`、`systematic-debugging`、`code-review`、`direct-execution` 或 `verification-before-completion`。
