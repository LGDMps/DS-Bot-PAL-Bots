# 任务级结项简报 (`briefing`) — `<TASK_ID>`

> **交接方向**：`L2a → L1`
> **停层铁律**：停在路线可行性与执行状态，**严禁夹带工艺细节**（违者由 `L1` 退回压缩）。多名 `L3` 时仍只交一份任务级简报，不按执行方拆成工艺进度表。
> **归档归属**：`L2a` 留存副本，`L1` 归档至 `<REPO_DIR>\.pal\L1\tasks\<TASK_ID>\briefing.md`。

---

## 1. 元信息与状态

- **类型**：`briefing`
- **Task-ID**：`<TASK_ID>`
- **Phase**：`1`
- **发送层**：`L2a`
- **接收层**：`L1`
- **Status**：`AWAITING_L1_ARCHIVE` <!-- AWAITING_L1_ARCHIVE | BLOCKED_NEEDS_L1 | AWAITING_L1_HEAVY_APPROVAL -->
- **日期**：`<YYYY-MM-DD HH:mm>`

---

## 2. 路线可行性、初始条件与目标达成（管理者视角）

- **已授权路线是否可行**：`完全可行` / `部分可行（适用边界与缩水说明：...；严禁将削弱验收标准代表性的妥协报为完全可行）` / `不可行（被证伪段：...）`
- **初始条件是否完备**：`完备` / `缺口说明：...`
- **任务目标是否达成**：`已达成` / `未达成（说明：...）`
- **多切片总成验收结论（若拆分）**：`<任务级集成结果摘要，不列工艺过程细节>`

---

## 3. 验收标准达成核对

| 验收项 | 结果 (`PASS`/`FAIL`/`PARTIAL`) | 核对依据摘要 |
|---|---|---|
| `AC-1` | `PASS` | `<摘要>` |

---

## 4. 章程增量（OpenSpec Deltas — 供 L1 合并）

- **`[ADDED]`**：`<NONE 或新增规范>`
- **`[MODIFIED]`**：`<NONE 或变更规范>`
- **`[REMOVED]`**：`<NONE 或移除规范>`

---

## 5. L2a 永久档案指针（细证据不进简报正文）

- **审校意见档案**：`<REPO_DIR>\.pal\L2a\tasks\<TASK_ID>\review-notes.md`
- **执行契约档案**：`<REPO_DIR>\.pal\L2a\tasks\<TASK_ID>\spec-main-attempt-1.md`
- **执行报告档案**：`<REPO_DIR>\.pal\L2a\tasks\<TASK_ID>\report-main-attempt-1.md`

---

## 6. 待决上浮事项（仅限价值取舍 / 路线改变 / 超总预算 / 不可逆风险）

- `NONE`（工艺选择、限流改派、指南分歧等不得写入本节）
