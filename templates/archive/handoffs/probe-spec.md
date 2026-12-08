# 只读探查契约 (`probe-spec`) — `<PROBE_ID>`

> **交接方向**：合法谱系内任意高层 `Lk (k ≥ 1) → target:L0`（可跳层直调，免 `L1b` 审校，不打扰中间管理层）。
> **归档归属**：报告写回 `<REPO_DIR>\.pal\L0\probes\<PROBE_ID>-report.md`；调用方在己方 `.pal\<Lk>\` 记录索引。
> **零副作用与基线不变性铁律**：`READ_ONLY` 模式**唯一允许写入的持久路径**为下述 `Report-Path`；严禁修改任何业务文件、其他 `.pal\` 文件或触发外部写操作。开始前记录目标工作区基线（容忍既有未提交修改），结束时须实证相对基线**零新增改动、未跟踪文件或缓存残留**；若命令可能产生副产物，须在只读快照或隔离临时目录执行。

---

## 0. 探查控制头

- **类型**：`probe-spec`
- **Auth-Mode**：`READ_ONLY`
- **Target-Arch-ID**：`<TARGET_ARCH_ID>`
- **Probe-ID**：`<PROBE_ID>`
- **发送层（Caller）**：`<CALLER_ARCH_ID:Lk>` <!-- 必须是 Human、同架构 Lk 或合法祖先架构 Lm -->
- **接收层**：`<TARGET_ARCH_ID:L0>`
- **状态**：`READY_FOR_PROBE`
- **日期**：`<YYYY-MM-DD HH:mm>`
- **Execution-Tier**：`L0-Standard`
- **Report-Path**：`<REPO_DIR>\.pal\L0\probes\<PROBE_ID>-report.md`
- **Review-Gate**：`EXEMPT_READ_ONLY`

---

## 1. 只读检索范围（Read-Only Scope）

- **允许读取的路径 / URL / 资源**：
  - `<path/or/glob>`
- **允许执行的零副作用只读命令**：
  - `<如 git status / git log -n 10 / rg ...>`
- **明确禁止**：任何写文件、改配置、状态提交或产生目录残留的动作。

---

## 2. 探查目标与提问清单

1. `<问题 1：需要核实的结构、状态、行数或日志现象>`
2. `<问题 2>`

---

## 3. 预期输出格式与汇报要求

完成后按 `report` 模板（`Auth-Mode: READ_ONLY`）提交压缩后的真实证据摘录（含文件路径、行号与命令输出/退出码），并在报告中确认目标工作区相对基线零新增改动。
