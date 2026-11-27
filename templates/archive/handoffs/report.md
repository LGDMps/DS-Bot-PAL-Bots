# 单切片执行报告 (`report`) — `<TASK_ID>` / `<SLICE_ID>`

> **交接方向**：`L3 → L2a`
> **落盘与归档**：`L3` 写入 `<REPO_DIR>\.pal\L3\tasks\<TASK_ID>\<SLICE_ID>-attempt-<n>-report.md`；`L2a` 读取并永久归档至 `<REPO_DIR>\.pal\L2a\tasks\<TASK_ID>\report-<SLICE_ID>-attempt-<n>.md`。
> **证据铁律**：没有真实命令输出与退出码的「已完成」一律退回。

---

## 1. 元信息与状态

- **类型**：`report`
- **Task-ID**：`<TASK_ID>`
- **Phase**：`1`
- **Slice-ID**：`main`
- **Attempt**：`1`
- **发送层**：`L3`
- **接收层**：`L2a`
- **Execution-Tier**：`L3-Standard`
- **Status**：`COMPLETED` <!-- COMPLETED | BLOCKED -->
- **日期**：`<YYYY-MM-DD HH:mm>`

---

## 2. 分步执行核对

- [x] Step 1：`<完成情况>`

---

## 3. 实际改动文件清单（对照白名单）

- `<path/to/file1>`：`<实际改动的函数/行摘要>`

---

## 4. 真实验证命令输出与退出码

```text
$ <实际运行的命令>
<粘贴完整真实输出>
Exit Code: 0
```

---

## 5. L3-Eco 下放与回退说明（若适用）

- `未使用` / `已下放 Step X 给 <L3-Eco-Bot>，主责 L3 已复核改动并亲自跑完验证；或因不可用/不达标已由主责 L3 兜底完成`

---

## 6. 阻塞详情（仅 `Status: BLOCKED` 时填写）

- **触发熔断原因**：`<缺规约 / 缺 Heavy-Approval / 需越出白名单 / 同一命令自修超限 / 限流>`
- **现场与报错**：`<真实报错>`
