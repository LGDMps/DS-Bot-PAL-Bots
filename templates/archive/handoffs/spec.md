# 单切片变更执行契约 (`spec`) — `<TASK_ID>` / `<SLICE_ID>`

> **交接方向**：`L1 → L0`（或 `Human → L0`，或无 `L1` 顶层直管专属 `L0`；该台 `L0` 本切片本次尝试的**唯一**输入）。
> **归档归属**：派发层归档至 `<REPO_DIR>\.pal\L1\tasks\<TASK_ID>\spec-<SLICE_ID>-attempt-<n>.md`（或 `.pal\L3\tasks\`）。
> **`L0` 铁律**：严禁自行补设计、严禁越出文件白名单、严禁向同任务其他 `L0` 求援、严禁触碰 `.pal\{L3,L2,L1,L1b,templates}`。

---

## 0. 执行控制头

- **类型**：`spec`
- **Auth-Mode**：`MUTATING`
- **Arch-ID**：`<ARCH_ID>`
- **Task-ID**：`<TASK_ID>`
- **Phase**：`1`
- **Slice-ID**：`main` <!-- 多 L0 并行或串行拆分时填具体切片 ID -->
- **Attempt**：`1` <!-- 单切片最多 2 次尝试：1 | 2 -->
- **Executor**：`<L0_BOT>` <!-- 实际派发的 L0 或 L0-Heavy Bot 名称 -->
- **发送层**：`L1`
- **接收层**：`L0`
- **状态**：`READY_FOR_EXECUTION`
- **日期**：`<YYYY-MM-DD HH:mm>`
- **Execution-Tier**：`L0-Standard` <!-- L0-Standard | L0-Heavy -->
- **Heavy-Approval**：`NONE` <!-- L0-Heavy 时必须内联直接上级或 Human 书面批准摘要 -->
- **Eco-Delegate**：`DENY` <!-- ALLOW | DENY（是否允许主责 L0 将纯机械子步骤下放给 L0-Eco） -->
- **Report-Path**：`<REPO_DIR>\.pal\L0\tasks\<TASK_ID>\<SLICE_ID>-attempt-<n>-report.md`
- **Review-Policy & Gate-Proof**：`APPROVED (Review Round 1)` <!-- 可选：APPROVED (Review Round n) | APPROVED (Targeted Recheck) | MANDATE_EXEMPT (<Upper-Layer>, SPIKE/STANDARD) | RISK_EXEMPT (Low-Risk, risk_gated) | UPPER_ARBITRATED (<Upper-Layer>, <YYYY-MM-DD>, 摘要; 须同步上报人类) | HUMAN_ARBITRATED (<YYYY-MM-DD>, 摘要) | HUMAN_SKIPPED (<YYYY-MM-DD>, 理由) | POLICY_NONE；严禁无独立上级的 L_top 自裁 -->

---

## 1. 文件白名单（Strict Whitelist）

- **只读参考文件（Read-Only）**：
  - `<path/to/context_file>`
- **允许修改或新建的文件（Read/Write，并行切片默认互不重叠）**：
  - `<path/to/target_file>`
  - `<REPO_DIR>\.pal\L0\tasks\<TASK_ID>\<SLICE_ID>-attempt-<n>-report.md`（仅限写入本切片报告）
- **明确禁止触碰**：白名单以外的一切源码、`.pal\{L3,L2,L1,L1b,templates}`、`topology.md`、`mounts.md`、`AGENT-LAYERS.md`。

---

## 2. 内联必备上下文与接口契约

```text
<由派发层内联关键数据结构、函数签名与跨切片接口约定>
```

---

## 3. 零歧义分步执行指令

> 不得出现「建议」「酌情」「方案 A 或 B」等含糊表述。

### Step 1：`<动作名称>`
- **目标位置**：`<文件路径 + 函数/行号>`
- **具体改动**：`<确定性修改说明>`
- **是否允许下放 `L0-Eco`**：`不允许` <!-- 若允许，写明仅限何种机械子步骤与子白名单边界 -->

---

## 4. 可执行验证命令与预期输出

> 仅运行与本任务直接相关的最小验证命令；不因历史无关旧测试失败阻塞本任务。

1. **命令 1**：
   ```text
   <可执行命令>
   ```
   - **通过标准**：退出码为 `0`，输出包含 `<预期内容>`。
- **局部自修上限**：同一验证命令最多局部自修 `2` 次；超限或需越界即刻熔断并提交 `BLOCKED` 报告退回派发层。

---

## 5. 汇报要求

执行结束（`COMPLETED` 或 `BLOCKED`）后，将完整报告写入 `Report-Path`（`<REPO_DIR>\.pal\L0\tasks\<TASK_ID>\<SLICE_ID>-attempt-<n>-report.md`），并在最终回复中输出六字段交接头 + 状态 + 报告路径 + 改动清单 + 真实命令输出摘要与退出码。
