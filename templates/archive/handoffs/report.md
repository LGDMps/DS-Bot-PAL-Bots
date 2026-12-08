# 执行 / 探查报告 (`report`) — `<TASK_OR_PROBE_ID>` / `<SLICE_ID>`

> **交接方向**：`L0 → 调用层 Lk`
> **归档归属**：`MUTATING` 写至 `<REPO_DIR>\.pal\L0\tasks\<TASK-ID>\<SLICE_ID>-attempt-<n>-report.md` 并由派发层归档；`READ_ONLY` 写至 `<REPO_DIR>\.pal\L0\probes\<PROBE-ID>-report.md`。
> **证据铁律**：没有真实命令输出与退出码的「已完成」一律退回。

---

## 1. 元信息与状态

- **类型**：`report`
- **Auth-Mode**：`MUTATING` <!-- MUTATING | READ_ONLY -->
- **Arch-ID**：`<ARCH_ID>`
- **Task-ID / Probe-ID**：`<TASK_OR_PROBE_ID>`
- **Phase**：`1` <!-- 探查可填 N/A -->
- **Slice-ID**：`main` <!-- 探查填 probe -->
- **Attempt**：`1`
- **发送层**：`L0`
- **接收层**：`<CALLER_ARCH_ID:Lk>`
- **Execution-Tier**：`L0-Standard`
- **Status**：`COMPLETED` <!-- COMPLETED | BLOCKED -->
- **日期**：`<YYYY-MM-DD HH:mm>`

---

## 2. 分步执行 / 探查核对

- [x] Step 1：`<完成情况或探查发现摘要>`

---

## 3. 实际改动文件清单（`READ_ONLY` 时须实证相对基线零增量）

- `MUTATING`：`<path/to/file1>` — `<实际改动的函数/行摘要>`
- `READ_ONLY`：`NONE（相对探查前基线零新增改动/未跟踪文件/缓存残留；若存在探查前既有未提交改动，可在此简注）`

---

## 4. 真实验证 / 探查命令输出与退出码

```text
$ <实际运行的命令>
<粘贴完整真实输出>
Exit Code: 0
```

---

## 5. 本地低成本组件（`L0-Eco`）使用与回退说明（若适用）

- `未使用` / `已用于 Step X；或因不可用已回退本档主力模型`

---

## 6. 阻塞详情（仅 `Status: BLOCKED` 时填写）

- **触发熔断原因**：`<缺规约 / 需越出白名单 / 同一命令自修超限 / 限流 / 非法跨架构调用 / UNMOUNTED_OR_MISMATCH>`
- **现场与报错**：`<真实报错>`
