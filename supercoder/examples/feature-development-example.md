# 示例：为审计日志增加 CSV 导出

> 本文展示 Supercoder 的统一入口、文档与状态协议。命令输出是虚构示例项目的演示数据，不是本仓库的测试结果。

## 1. 用户需求

```text
管理员需要把筛选后的审计日志导出为 CSV。导出必须沿用页面权限和筛选条件，
单次最多 10,000 条，不能把内部 metadata 字段暴露给用户。
```

## 2. 路由与复杂度判断

`using-supercoder` 发现该任务涉及 API、权限、查询、CSV 编码、前端入口和多个文件，还修改公共接口，因此判定为复杂新功能：

```text
using-supercoder → brainstorming → writing-plans → feature-development
→ verification-before-completion → code-review
→ 再次验证 → READY_TO_MERGE
```

整体状态：`PENDING → BRAINSTORMING`。

## 3. brainstorming：设计文档

保存到 `docs/designs/audit-log-csv-export.md`。

### 背景

管理员目前只能分页查看审计日志，合规调查时需要手工复制。现有 `AuditLogQuery` 已负责租户隔离、权限和筛选，页面每页最多 100 条。

### 目标

- 管理员可以导出当前筛选条件对应的 CSV。
- 导出复用现有权限与租户隔离。
- 单次最多返回 10,000 条，并明确提示截断。
- CSV 不包含内部 `metadata`、数据库 ID 或敏感凭据。

### 功能范围

- 新增 `GET /api/audit-logs/export.csv`。
- 支持现有的时间、操作类型和操作者筛选。
- 前端筛选区新增“导出 CSV”操作。
- 增加 API、权限、编码和截断测试。

### 非功能范围

- 不实现异步大文件导出。
- 不保存导出文件。
- 不新增筛选项，不重构审计日志页面。

### 业务流程

1. 管理员设置筛选条件并点击导出。
2. 前端使用当前 URL 查询参数请求导出接口。
3. API 执行与列表一致的权限、租户和参数校验。
4. 查询最多读取 10,001 条；第 10,001 条只用于判断是否截断。
5. 服务输出 UTF-8 CSV，字段为时间、操作者、操作和目标。
6. 如果截断，响应头 `X-Export-Truncated: true`，文件仍包含前 10,000 条。

### 核心规则

1. 只有具有 `audit_logs:read` 权限的租户管理员可以导出。
2. 所有查询必须包含当前租户 ID，客户端不能指定租户。
3. CSV 以 RFC 4180 规则处理逗号、引号和换行。
4. 公式前缀字符 `= + - @` 必须被转义，防止电子表格公式注入。
5. 不输出 `metadata` 和内部主键。

### 现有实现分析

- `src/audit/AuditLogQuery.ts`：已经统一处理租户、权限和筛选，可新增流式迭代方法。
- `src/http/auditLogRoutes.ts`：现有列表路由和参数解析可复用。
- `web/audit/AuditLogFilters.tsx`：筛选状态已经同步到 URL。
- `tests/audit/auditLogRoutes.test.ts`：已有租户隔离和权限夹具。

### 可选方案

#### 方案 A：前端导出当前页

优点是改动最小。缺点是只能导出 100 条，权限和编码逻辑散落到浏览器，不满足需求。

#### 方案 B：同步导出 API

优点是复用服务端查询和权限，满足 10,000 条规模，实施和验证成本适中。缺点是需要设置同步请求上限。

#### 方案 C：异步导出任务

优点是支持超大数据。缺点是需要任务队列、对象存储、通知和清理，超出当前范围。

### 方案对比

| 维度 | A 前端当前页 | B 同步 API | C 异步任务 |
| --- | --- | --- | --- |
| 满足 10,000 条 | 否 | 是 | 是 |
| 权限复用 | 弱 | 强 | 强 |
| 实施复杂度 | 低 | 中 | 高 |
| 运维成本 | 低 | 低 | 高 |
| 当前推荐 | 否 | 是 | 否 |

### 推荐方案

选择方案 B。它满足当前数量上限，复用已有权限和查询能力，不引入队列和存储。只有未来确认需要超过 10,000 条时再设计异步导出。

### 数据结构

无数据库结构变化。增加内部 `AuditLogExportRow` 投影，只包含 `occurredAt`、`actorLabel`、`action` 和 `targetLabel`。

### 接口设计

- 方法与路径：`GET /api/audit-logs/export.csv`
- 输入：与列表接口相同的 `from`、`to`、`action`、`actorId` 查询参数。
- 输出：`text/csv; charset=utf-8`，附件名包含 UTC 日期。
- 权限：`audit_logs:read`，租户来自认证上下文。
- 限制：最多 10,000 行；截断时设置 `X-Export-Truncated: true`。
- 错误：参数错误返回 400，无权限返回 403。

### 风险

| 风险 | 影响 | 缓解与验证 |
| --- | --- | --- |
| 跨租户数据泄漏 | 高 | 复用 `AuditLogQuery` 并增加双租户集成测试 |
| CSV 公式注入 | 高 | 单元测试四种危险前缀 |
| 大查询拖慢 API | 中 | 10,001 条硬上限和查询耗时测试 |
| 内部字段泄漏 | 高 | 固定投影并断言 CSV 表头 |

### 重要假设

- 10,000 条在当前数据库和 30 秒网关超时内可以同步返回。
- 产品接受通过响应头表达截断，不要求在 CSV 内加入说明行。

### 待决策项

无。

### 验收标准

- [ ] 有权限的管理员可导出与当前筛选一致的 CSV。
- [ ] 无权限用户得到 403，且不能观察到任何日志数据。
- [ ] 不能跨租户导出。
- [ ] CSV 正确处理逗号、引号、换行和公式前缀。
- [ ] 超过 10,000 条时只输出 10,000 条并设置截断头。
- [ ] CSV 不包含 `metadata` 和内部 ID。

设计自检无矛盾后，整体状态更新为 `DESIGN_READY`。

## 4. writing-plans：实施计划

保存到 `docs/plans/audit-log-csv-export-plan.md`。

### 关联设计

- 设计文档：`docs/designs/audit-log-csv-export.md`
- 开发分支：`feature/audit-log-csv-export`

### 当前进度（初始）

- 整体状态：`PLAN_READY`
- 当前阶段：planning
- 当前任务：无
- 已完成：0 / 3
- 阻塞问题：无
- 最近更新时间：2026-07-16

### Task 1：实现安全 CSV 编码器

状态：pending

#### 目标

把固定导出投影编码为安全、符合 RFC 4180 的 CSV。

#### 涉及文件

- `src/audit/auditLogCsv.ts`
- `tests/audit/auditLogCsv.test.ts`

#### 实施步骤

1. 为逗号、引号、换行和四种公式前缀添加失败测试。
2. 实现固定表头、字段转义和公式前缀保护。
3. 运行目标单元测试并复查输出不含内部字段。

#### 验证方式

- `pnpm test tests/audit/auditLogCsv.test.ts`
- 预期：12 个测试通过，退出码 0。

#### 完成条件

- 所有编码边界测试通过，导出类型不接受 `metadata` 或内部 ID。

#### 执行结果

任务执行后填写。

#### 验证证据

任务执行后填写。

### Task 2：实现复用权限与筛选的导出 API

状态：pending

#### 目标

增加同步 CSV API，并正确执行权限、租户、筛选和 10,000 条上限。

#### 涉及文件

- `src/audit/AuditLogQuery.ts`
- `src/http/auditLogRoutes.ts`
- `tests/audit/auditLogRoutes.test.ts`

#### 实施步骤

1. 添加权限、双租户、筛选、表头和截断的失败集成测试。
2. 为查询增加固定投影和 10,001 条读取上限。
3. 添加导出路由、内容类型、附件名和截断头。
4. 运行审计日志 API 测试。

#### 验证方式

- `pnpm test tests/audit/auditLogRoutes.test.ts`
- 预期：18 个测试通过，退出码 0。

#### 完成条件

- 六项设计验收标准中的服务端行为均由集成测试覆盖。

#### 执行结果

任务执行后填写。

#### 验证证据

任务执行后填写。

### Task 3：添加前端导出入口

状态：pending

#### 目标

让管理员使用当前筛选参数下载 CSV，并对截断给出提示。

#### 涉及文件

- `web/audit/AuditLogFilters.tsx`
- `web/audit/AuditLogFilters.test.tsx`

#### 实施步骤

1. 添加当前筛选参数和权限可见性的失败测试。
2. 增加导出操作和截断提示。
3. 运行目标前端测试和类型检查。

#### 验证方式

- `pnpm test web/audit/AuditLogFilters.test.tsx`
- `pnpm type-check`

#### 完成条件

- 有权限用户可以使用当前筛选导出；无权限用户看不到入口。

#### 执行结果

任务执行后填写。

#### 验证证据

任务执行后填写。

## 5. 创建普通 Git Branch

```bash
git branch --show-current
git status --short
git switch -c feature/audit-log-csv-export
```

示例结果：从 `dev` 创建 `feature/audit-log-csv-export`；工作区无未预期修改。整体状态更新为 `EXECUTING`。

## 6. feature-development：按计划执行并更新进度

Task 1 状态变化：`pending → in_progress → completed`。

Task 1 的实际记录：

- 执行结果：新增固定 `AuditLogExportRow` 和 CSV 编码器；危险公式前缀统一添加单引号；无范围外修改。
- 验证证据：`pnpm test tests/audit/auditLogCsv.test.ts`，退出码 0，`12 passed`，2026-07-16 10:20 +08:00。

Task 2 状态变化：`pending → in_progress → completed`。

- 执行结果：复用认证上下文和筛选解析；查询读取 10,001 条并只编码前 10,000 条。
- 验证证据：`pnpm test tests/audit/auditLogRoutes.test.ts`，退出码 0，`18 passed`，2026-07-16 11:05 +08:00。

Task 3 状态变化：`pending → in_progress → completed`。

- 执行结果：新增权限控制的导出按钮，沿用当前 URL 查询参数；截断时显示提示。
- 验证证据：目标前端测试 `8 passed`；`pnpm type-check` 退出码 0，2026-07-16 11:40 +08:00。

计划顶部更新为：

- 整体状态：`VERIFYING`
- 当前阶段：verification
- 当前任务：无
- 已完成：3 / 3
- 阻塞问题：无

## 7. verification-before-completion：首次最终验证

执行命令：

```bash
pnpm test
pnpm lint
pnpm type-check
pnpm build
```

示例结果：

- 单元与集成测试：`214 passed, 0 failed`。
- 静态检查：退出码 0。
- 类型检查：退出码 0。
- 构建：退出码 0。
- 数据库迁移：不适用，设计没有结构变化。
- 手工验证：双租户数据中下载文件只包含当前租户；危险公式单元格带安全前缀。
- 未通过项目：无。

由于尚未审查，整体状态更新为 `REVIEWING`，不能标记 `READY_TO_MERGE`。

## 8. code-review：合并前审查

审查范围：`dev..feature/audit-log-csv-export`，对照设计、计划和完整 diff。

检查结果：

- 需求符合度：六项验收标准均有实现和证据，没有范围扩张。
- 正确性：筛选、上限、错误路径和 CSV 边界已覆盖。
- 安全性：权限、租户隔离、敏感字段和公式注入已覆盖。
- 可维护性：CSV 编码器独立，路由复用现有解析和查询。
- 测试质量：使用真实查询和 HTTP 路由，断言业务输出。
- 问题列表：未发现问题。
- 剩余风险：同一 Agent 自检；高风险租户隔离变更应优先安排独立 Reviewer。
- 结论：`APPROVED`。

审查记录保存到 `docs/reviews/audit-log-csv-export-review.md`。

## 9. 再次验证与最终状态

审查未要求代码修改，仍重新执行合并相关命令：

```bash
pnpm test
pnpm lint
pnpm type-check
pnpm build
git status --short
```

示例结果：所有命令退出码 0；`214 passed, 0 failed`；工作区只包含预期功能和文档变更。

合并门禁：

- [x] 所有验收标准满足。
- [x] 3 / 3 任务完成。
- [x] 相关测试通过。
- [x] 静态检查、类型检查和构建通过。
- [x] 迁移不适用。
- [x] 代码审查 `APPROVED`。
- [x] 无 `blocking` 或未处理 `major`。

计划最终状态更新为 `READY_TO_MERGE`。Agent 报告“已准备合并”，但不自动合并；等待用户明确要求。
