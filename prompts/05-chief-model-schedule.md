# 给 `Chief` 的排班 Prompt：分时段自动切换 Bot 模型

> 适用场景：不同模型服务各有错峰/低价时段，由 **`Chief`** 统一维护一份本地排班表（`MODEL-SCHEDULE.local.md`，被 `.gitignore` 忽略）并建立 **5 条每日定时任务**，到点自动比对并按需调用 `update_bot` 切换各 Bot 的 `model` 与 `effort`（不动 `instructions`、`workDir`、`extra_dirs`、`role`、`section`）。

---

## 第一步：让 `Chief` 列出全员与可用模型，生成待填排班表

把下面这段发给 **`Chief`**（如需只针对某个项目排班，把 `<筛选范围>` 改为 `<PROJECT>-` 前缀；全局全员排班填 `全部 Bot`）：

```markdown
我要配置「每日分时段模型自动排班」，筛选范围：`<全部 Bot 或 项目前缀>`。

请先做只读准备，不要修改任何 Bot：
1. 调用 `list_bots` 列出范围内所有普通 Bot 的当前名称、角色、当前模型与思考强度（排除你 Chief 自己，也标记出标注为「runs on the local agent」的本地 CLI Bot——它们不能通过 update_bot 跨 CLI 切换）。
2. 调用 `list_bot_models` 列出当前全部可用模型的 `provider/model` 引用与支持的 `effort` 档位。
3. 为我输出一张**待填排班表**，列固定为以下 5 个时段：
   - `08:00~12:00`
   - `12:00~14:00`
   - `14:00~18:00`
   - `18:00~23:00`
   - `23:00~次日08:00`
   每个单元格先用 `-` 占位；我填好后发回给你落地并创建定时任务。
```

---

## 第二步：填好排班表后发回 `Chief` 落地并建 5 条每日定时任务

将 `Chief` 生成的表格填好（每格写 `provider/model (effort)`，例如 `provider/model-a (medium)`；某时段不需要切换或保持上一段则填 `-`），连同下方指令一并发给 **`Chief`**：

```markdown
下面是我填好的每日分时段模型排班表（排班文件保存路径：`<填写：<REPO_DIR>\.pal\MODEL-SCHEDULE.local.md 或你自己的工作目录\MODEL-SCHEDULE.local.md>`）：

<在此粘贴填好的 5 时段 Markdown 排班表>

请按以下步骤完成配置（只更新排班表与定时任务，先核对合法性）：
1. **校验模型与思考强度**：对照 `list_bot_models`，确认表中每个非 `-` 的 `provider/model` 与 `effort` 均合法可用；若有本地 Agent CLI Bot 被填了跨引擎模型，立即提示我修正，不要强行下发。
2. **落盘排班表**：将确认无误的排班表写入上述 `MODEL-SCHEDULE.local.md`（若在项目 `.pal\` 下，确认 `.pal\.gitignore` 已包含 `MODEL-SCHEDULE.local.md`）。
3. **创建 5 条每日定时任务**（全部投递到你自己的会话 `target: "this_session"`，使用本机时区）：
   - 每天 `08:00`：`pal-schedule-0800` → 对应时段 `08:00~12:00`
   - 每天 `12:00`：`pal-schedule-1200` → 对应时段 `12:00~14:00`
   - 每天 `14:00`：`pal-schedule-1400` → 对应时段 `14:00~18:00`
   - 每天 `18:00`：`pal-schedule-1800` → 对应时段 `18:00~23:00`
   - 每天 `23:00`：`pal-schedule-2300` → 对应时段 `23:00~次日08:00`
   每条定时任务的执行指令统一要求你：
   > 读取 `<排班文件绝对路径>` 对应时段列，并调用 `list_bots` 核对现场模型与 effort；**仅对目标非 `-` 且与当前实际模型/effort 不同的 Bot** 调用 `update_bot(bot=..., model=..., effort=...)`（严禁改动 `instructions`、`work_dir`、`extra_dirs`、`role`、`section`），最后用一行简要汇报本次切换结果（无变化则简短写「无需切换」）。
4. **立即生效当前时段**：按当前本地时间所属时段，立刻执行一次核对与按需切换，并将最终排班表路径、5 条定时任务状态与本次切换结果汇报给我。
```

---

## 日常微调 / 暂停排班（短指令）

- **只改某个 Bot 的某个时段配置**：直接修改 `MODEL-SCHEDULE.local.md`（或让 `Chief` 改该文件），5 条定时任务会自动读取最新表格，**无需重建定时任务**。
- **暂停 / 恢复 / 取消排班**：DS-Bot v0.3.9+ 支持在设置页或手机端对定时任务一键暂停/恢复；也可直接告诉 `Chief`：「请暂停（或恢复/删除）标题以 `pal-schedule-` 开头的 5 条模型排班定时任务」。
