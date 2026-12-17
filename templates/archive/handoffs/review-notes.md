# 独立审校意见 (`review-notes`) — `<TASK_ID>`

> **交接方向**：`L1b → L1`。
> **归档归属**：完整长文由 `L1` 永久归档；`L1b` 仅保留轻量台账与指针；`L0` 不可见。
> **更新模式**：按审校轮次追加（Append-Only），不得覆盖历史轮次。

---

## Review Round 1 — `<YYYY-MM-DD HH:mm>`

- **类型**：`review-notes`
- **Task-ID**：`<TASK_ID>`
- **Phase**：`1`
- **Review-Round**：`1`
- **发送层**：`L1b`
- **接收层**：`L1`
- **审校结论（`Verdict`）**：`APPROVED` <!-- 严格三态：APPROVED | CHANGES_REQUIRED | BLOCKED_NEEDS_MORE -->
- **流程状态（`Status`）**：`APPROVED` <!-- APPROVED | CHANGES_REQUIRED | BLOCKED_NEEDS_MORE | BLOCKED_NEEDS_UPPER -->

---

### 1. 过度设计与可删减项检查（优先做减法，严禁加码）
- **冗余与越界排查**：`<无；或直接列出超出 mandate 范围、把试跑做成发版、在首跑前自造离线模拟/限次账本/脱敏/故障注入等须删除项>`
- **反加码核对**：未新增 `mandate` 未要求的测试、容错转接、环境隔离或加固项；对冗余组件仅要求删除，不要求补强。

### 2. 针对目标与约束的一致性核查
- `<核查说明>`

### 3. 分级审校意见（按严重度；无硬伤默认 1 轮直接 APPROVED）
- **`[Blocker]`**：`<无，或列出导致目标不可达/不可逆风险/严重过度设计阻塞主线的项>`
- **`[Major]`**：`<无，或列出重大项>`
- **`[Minor]`**：`<无，或列出次要项>`
- **`[Nit]`**：`<无，或列出边缘细节（严禁因此阻断 APPROVED）>`

### 4. 缺证补材料清单（仅 `BLOCKED_NEEDS_MORE` 时填写）
1. `<须由 L1 补充的源码摘录或命令输出说明>`

---

### 5. `L1` 逐条处置记录（由 `L1` 在收到本意见后追加，不得直接改写上述 `Verdict`）
- `<处置说明；若为 CHANGES_REQUIRED，修改或有据驳回后须送下一轮再审，不得自行放行>`
