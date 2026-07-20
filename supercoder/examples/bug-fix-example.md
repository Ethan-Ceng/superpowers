# 示例：支付 Webhook 被并发重复消费

> 本文展示 Supercoder 的统一入口与复杂 Bug 流程。命令输出是虚构示例项目的演示数据，不是本仓库的测试结果。

## 1. 问题描述

```text
支付供应商偶尔会同时重试同一个 webhook。系统产生了两条入账记录，
但两个请求都返回 200。请定位并修复，不能只在控制器里加一个内存锁。
```

`using-supercoder` 识别到金额、并发、幂等和数据一致性风险，将其路由为复杂 Bug：

```text
using-supercoder → systematic-debugging → writing-plans（因为包含迁移和多文件修改）
→ 回归测试 → 最小修复 → verification-before-completion
→ code-review → 再次验证 → READY_TO_MERGE
```

## 2. systematic-debugging：调试记录

保存到 `docs/debug/duplicate-payment-webhook.md`。

### 问题描述

同一供应商事件 ID 在极短时间内到达两个应用实例时，两个请求都创建入账记录。过去 30 天出现 7 次，涉及 4 个租户。

### 预期行为

同一租户、同一供应商、同一事件 ID 最多产生一条入账记录；重复请求返回 200 并报告已经处理，不能重复改变余额。

### 实际行为

日志显示两个实例在 8 ms 内处理事件 `evt_42`，都记录“idempotency key not found”，随后分别插入不同 `ledger_entry.id`。

### 复现步骤

1. 创建同一租户的已签名 webhook 请求，事件 ID 为 `evt_concurrent_1`。
2. 使用并发屏障同时向两个应用实例发送请求。
3. 查询该租户对应事件的入账记录。
4. 实际得到 2 条记录；复现 20 次均发生。

### 日志和证据

```text
10:00:00.101 instance-a lookup evt_concurrent_1 -> none
10:00:00.104 instance-b lookup evt_concurrent_1 -> none
10:00:00.112 instance-a insert ledger_entry 901
10:00:00.115 instance-b insert ledger_entry 902
```

数据库检查：

```sql
SELECT tenant_id, provider, provider_event_id, COUNT(*)
FROM ledger_entries
GROUP BY tenant_id, provider, provider_event_id
HAVING COUNT(*) > 1;
```

示例结果：7 组重复；表上只有普通索引，没有唯一约束。

### 调用链

```text
POST /webhooks/payments
→ verifySignature
→ PaymentWebhookService.handle
→ findByProviderEventId
→ createLedgerEntry
→ updateBalance
```

最早偏差发生在“先查后写”：两个事务都能在对方提交前查到不存在。

### 根因假设

#### 假设 1：供应商发送了不同事件 ID

- 验证：比较原始签名载荷和持久化事件 ID。
- 结果：两个请求载荷和事件 ID 完全相同。
- 结论：不成立。

#### 假设 2：应用级先查后写缺少数据库唯一性保证

- 验证：在测试中使用两个独立连接和屏障，让两个事务都在查询后再插入。
- 预期：当前实现产生两条记录；增加复合唯一约束后一个插入冲突。
- 结果：当前实现稳定产生两条记录。
- 结论：成立。

### 最终根因

幂等性只由应用层 `SELECT` 后 `INSERT` 实现。多个实例并发时，检查和写入不是原子操作；数据库缺少 `(tenant_id, provider, provider_event_id)` 唯一约束，因此两个事务都可提交并更新余额。

### 修复方案

1. 先检查并清理历史重复数据；保留最早入账，生成需人工确认的余额校正报告。
2. 添加复合唯一约束，把数据库作为最终幂等门禁。
3. 捕获该约束的唯一冲突，把重复事件作为成功幂等响应处理，不再次更新余额。
4. 保留快速查询用于常见重复请求，但不再把它当并发保证。

该修复涉及迁移、服务和测试，先进入 `writing-plans`。

## 3. writing-plans：修复计划

保存到 `docs/plans/duplicate-payment-webhook-plan.md`，分支为 `fix/duplicate-payment-webhook`。

### Task 1：增加并发回归测试

状态：pending

- 目标：用两个独立数据库连接稳定复现同一事件并发提交。
- 文件：`tests/payments/paymentWebhookConcurrency.test.ts`。
- 步骤：建立屏障；并发发送相同事件；断言只有一条入账和一次余额变化。
- 验证：`pnpm test tests/payments/paymentWebhookConcurrency.test.ts`。
- 完成条件：修复前测试以“得到 2 条入账”失败，失败原因与根因一致。

### Task 2：迁移历史重复并添加唯一约束

状态：pending

- 目标：安全处理历史重复，创建复合唯一约束。
- 文件：`migrations/20260716_payment_event_idempotency.sql`、`tests/migrations/paymentEventIdempotency.test.ts`。
- 步骤：迁移前检测重复；输出校正表；阻止未确认数据直接删除；在干净数据上添加唯一约束。
- 验证：在重复数据副本和干净数据库分别执行迁移测试。
- 完成条件：未确认重复数据时迁移安全停止；确认校正后约束存在且重复插入失败。

### Task 3：处理唯一冲突并保证只更新一次余额

状态：pending

- 目标：并发冲突返回幂等成功，只有成功插入者更新余额。
- 文件：`src/payments/PaymentWebhookService.ts`、`tests/payments/paymentWebhookConcurrency.test.ts`。
- 步骤：在同一事务内插入事件与更新余额；仅捕获目标唯一约束；其他数据库错误继续抛出。
- 验证：并发回归、顺序重复、无关数据库错误测试。
- 完成条件：相同事件始终一条入账、一次余额变化；非幂等错误不被吞掉。

## 4. 创建修复 Branch

```bash
git branch --show-current
git status --short
git switch -c fix/duplicate-payment-webhook
```

整体状态更新为 `EXECUTING`。

## 5. 回归测试 RED

Task 1：`pending → in_progress → completed`。

```bash
pnpm test tests/payments/paymentWebhookConcurrency.test.ts
```

示例结果：退出码 1；断言期望 1 条入账，实际 2 条；余额增加两次。测试失败原因与根因一致，记录到调试文档和计划。

## 6. 最小修复与局部验证

Task 2：`pending → in_progress → completed`。

- 在生产数据副本上首次迁移检测到 7 组重复并安全停止，没有删除数据。
- 人工确认校正报告后，在测试副本执行清理并添加唯一约束。
- `pnpm test tests/migrations/paymentEventIdempotency.test.ts`：`5 passed`，退出码 0。

Task 3：`pending → in_progress → completed`。

- 插入事件和余额更新置于同一事务。
- 只把命名约束 `uq_ledger_tenant_provider_event` 的冲突解释为重复成功。
- 其他唯一冲突和数据库异常继续返回失败。

GREEN 验证：

```bash
pnpm test tests/payments/paymentWebhookConcurrency.test.ts
pnpm test tests/payments/paymentWebhookService.test.ts
```

示例结果：并发测试 `4 passed`，服务测试 `26 passed`，全部退出码 0。重复事件只有一条入账，余额只增加一次。

相同模式检查：搜索其他 `find...then create` 幂等实现，发现退款 webhook 也依赖应用层检查，记录为一个 `major` 审查项并纳入当前修复，因为它使用同一公共入账函数和约束。

计划进度更新为 3 / 3，整体状态改为 `VERIFYING`。

## 7. verification-before-completion

执行命令：

```bash
pnpm test
pnpm lint
pnpm type-check
pnpm build
pnpm test:migrations
```

示例结果：

- 单元与集成测试：`386 passed, 0 failed`。
- 并发回归：连续运行 100 次，无重复入账。
- 静态检查、类型检查、构建：退出码 0。
- 迁移：空库、干净升级库通过；带未确认重复数据的升级安全停止并输出报告。
- 手工验证：供应商重复请求均返回 200，第二个响应标记 `duplicate: true`。
- 未通过项目：无。

状态进入 `REVIEWING`，尚不标记可合并。

## 8. code-review

审查发现：

### [major] 退款 webhook 仍在唯一冲突前更新外部缓存

位置：`src/payments/RefundWebhookService.ts:118`

问题：退款路径先更新缓存，之后才通过公共入账函数触发数据库唯一约束。重复请求不会重复入账，但可能重复增加缓存计数。

影响：缓存与数据库不一致，运营页面可能暂时显示错误退款次数。

建议：把缓存失效移动到事务成功之后，并让重复结果跳过缓存更新；增加并发退款回归测试。

审查结论：`CHANGES_REQUIRED`，不得合并。

## 9. 审查整改与再次验证

返回 `systematic-debugging` 的已确认同类模式修复：新增退款并发回归测试，修复前稳定出现缓存计数 2；移动缓存失效后为 1。

局部验证：

```bash
pnpm test tests/payments/refundWebhookConcurrency.test.ts
```

示例结果：`3 passed`，退出码 0。复审结论：`APPROVED`，没有 `blocking` 或未处理 `major`。

因为审查后修改了代码，再次运行：

```bash
pnpm test
pnpm lint
pnpm type-check
pnpm build
pnpm test:migrations
```

示例结果：`389 passed, 0 failed`，其余命令退出码 0，迁移场景全部符合预期。

最终门禁：

- [x] 根因有复现和证据支持。
- [x] 回归测试验证 RED 和 GREEN。
- [x] 修复范围集中并检查同类模式。
- [x] 所有计划任务完成。
- [x] 测试、构建和迁移通过。
- [x] 代码审查 `APPROVED`。
- [x] 无未处理 `blocking` 或 `major`。

历史余额校正报告已由业务负责人签字并作为迁移证据归档。计划和调试文档最终状态更新为 `READY_TO_MERGE`。Agent 不自动合并，等待用户明确要求。
