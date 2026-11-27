# 独立审校意见 (`review-notes`) — `<TASK_ID>`

> **交接方向**：`L2b → L2a`
> **落盘与归档**：`L2b` 写至 `<REPO_DIR>\.pal\L2b\rounds\<TASK-ID>-round-<n>.md` 并直接回复 `L2a`；`L2a` 原样归档至 `<REPO_DIR>\.pal\L2a\tasks\<TASK-ID>\review-notes.md`。
> **更新模式**：按审校轮次追加（Append-Only），不得覆盖历史轮次。

---

## Review Round 1 — `<YYYY-MM-DD HH:mm>`

- **类型**：`review-notes`
- **Task-ID**：`<TASK_ID>`
- **Phase**：`1`
- **Review-Round**：`1`
- **发送层**：`L2b`
- **接收层**：`L2a`
- **审校结论（`Verdict`）**：`APPROVED` <!-- 严格三态：APPROVED | CHANGES_REQUIRED | BLOCKED_NEEDS_MORE -->
- **流程状态（`Status`）**：`APPROVED` <!-- APPROVED | CHANGES_REQUIRED | BLOCKED_NEEDS_MORE | BLOCKED_NEEDS_L1 -->

---

### 1. 针对目标与约束的一致性核查
- `<核查说明>`

### 2. 分级审校意见（按严重度）
- **`[Blocker]`**：`<无，或列出阻塞项>`
- **`[Major]`**：`<无，或列出重大项>`
- **`[Minor]`**：`<无，或列出次要项>`
- **`[Nit]`**：`<无，或列出吹毛求疵项>`

### 3. 缺证补材料清单（仅 `BLOCKED_NEEDS_MORE` 时填写）
1. `<须由 L2a 补充的源码摘录或命令输出说明>`

---

### 4. L2a 逐条处置记录（由 `L2a` 在收到本意见后追加，不得直接改写上述 `Verdict`）
- `<处置说明；若为 CHANGES_REQUIRED，修改或有据驳回后须送下一轮再审，不得自行放行>`
