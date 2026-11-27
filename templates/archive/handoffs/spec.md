# 单切片执行契约 (`spec`) — `<TASK_ID>` / `<SLICE_ID>`

> **交接方向**：`L2a → L3`（该台 `L3` / `L3-Heavy` 本切片本次尝试的**唯一**输入）。
> **归档归属**：`L2a` 归档至 `<REPO_DIR>\.pal\L2a\tasks\<TASK_ID>\spec-<SLICE_ID>-attempt-<n>.md`。
> **L3 铁律**：严禁自行补设计、严禁越出文件白名单、严禁向同任务其他 `L3` 求援、严禁触碰 `.pal\L1` / `.pal\L2a` / `.pal\L2b`。

---

## 0. 执行控制头

- **类型**：`spec`
- **Task-ID**：`<TASK_ID>`
- **Phase**：`1`
- **Slice-ID**：`main` <!-- 多 L3 并行或串行拆分时填具体切片 ID -->
- **Attempt**：`1` <!-- 单切片最多 2 次尝试：1 | 2 -->
- **Executor**：`<L3_BOT>` <!-- 实际派发的 L3 或 L3-Heavy Bot 名称 -->
- **发送层**：`L2a`
- **接收层**：`L3`
- **状态**：`READY_FOR_EXECUTION`
- **日期**：`<YYYY-MM-DD HH:mm>`
- **Execution-Tier**：`L3-Standard` <!-- L3-Standard | L3-Heavy -->
- **Heavy-Approval**：`NONE` <!-- L3-Heavy 时必须内联 L1 书面批准摘要 -->
- **Eco-Delegate**：`DENY` <!-- ALLOW | DENY（是否允许主责 L3 将纯机械子步骤下放给 L3-Eco） -->
- **Report-Path**：`<REPO_DIR>\.pal\L3\tasks\<TASK_ID>\<SLICE_ID>-attempt-<n>-report.md`
- **审校来源 / 跳过记录**：`APPROVED (Review Round 1)` <!-- 或 HUMAN_SKIPPED (<YYYY-MM-DD>, 人类明示跳过理由) -->

---

## 1. 文件白名单（Strict Whitelist）

- **只读参考文件（Read-Only）**：
  - `<path/to/context_file>`
- **允许修改或新建的文件（Read/Write，并行切片默认互不重叠）**：
  - `<path/to/target_file>`
  - `<REPO_DIR>\.pal\L3\tasks\<TASK_ID>\<SLICE_ID>-attempt-<n>-report.md`（仅限写入本切片报告）
- **明确禁止触碰**：白名单以外的一切源码、`.pal\L1`、`.pal\L2a`、`.pal\L2b`。

---

## 2. 内联必备上下文与接口契约

```text
<由 L2a 内联关键数据结构、函数签名与跨切片接口约定>
```

---

## 3. 零歧义分步执行指令

> 不得出现「建议」「酌情」「方案 A 或 B」等含糊表述。

### Step 1：`<动作名称>`
- **目标位置**：`<文件路径 + 函数/行号>`
- **具体改动**：`<确定性修改说明>`
- **是否允许下放 L3-Eco**：`不允许` <!-- 若允许，写明仅限何种机械子步骤与子白名单边界 -->

---

## 4. 可执行验证命令与预期输出

1. **命令 1**：
   ```text
   <可执行命令>
   ```
   - **通过标准**：退出码为 `0`，输出包含 `<预期内容>`。
- **局部自修上限**：同一验证命令最多局部自修 `2` 次；超限或需越界即刻熔断并提交 `BLOCKED` 报告退回 `L2a`。

---

## 5. 汇报要求

执行结束（`COMPLETED` 或 `BLOCKED`）后，将完整报告写入 `Report-Path`（`<REPO_DIR>\.pal\L3\tasks\<TASK_ID>\<SLICE_ID>-attempt-<n>-report.md`），并在最终回复中输出六字段交接头 + 状态 + 报告路径 + 改动清单 + 真实命令输出摘要与退出码。
