# 05 · 分时段自动切换 Bot 模型（Model Schedule）

> 适用场景：不同模型服务各有错峰/低价时段，由 **`Chief`** 统一维护一份本地排班表（`MODEL-SCHEDULE.local.md`，被 `.gitignore` 忽略）并建立 **5 条每日定时任务**，到点自动比对并按需调用 `update_bot` 切换各 Bot 的 `model` 与 `effort`（不动 `instructions`、`workDir`、`extra_dirs`、`role`、`section`）。

## 第一步：列出全员与可用模型，生成待填排班表（只读）
1. 调用 `list_bots` 列出目标范围（`<全部 Bot 或 项目前缀>`）内所有普通 Bot 的当前名称、角色、当前模型与思考强度（排除 `Chief` 自己，并标记出标注为 `runs on the local agent` 的本地 CLI Bot——它们不能通过 `update_bot` 跨 CLI 切换）。
2. 调用 `list_bot_models` 列出当前全部可用模型的 `provider/model` 引用与支持的 `effort` 档位（DS-Bot `v0.4.2+` 已完整保留 ChatGPT 订阅档的思考强度选项）。
3. 输出一张**待填排班表**，列固定为以下 5 个时段：
   - `08:00~12:00`
   - `12:00~14:00`
   - `14:00~18:00`
   - `18:00~23:00`
   - `23:00~次日08:00`
   每个单元格先用 `-` 占位，请用户填写（每格写 `provider/model (effort)`，保持上一段或无需切换填 `-`）后发回落地。

## 第二步：校验、落盘排班表并建 5 条每日定时任务
收到用户填好的表格及 `<排班文件绝对路径>`（如 `<REPO_DIR>\.pal\MODEL-SCHEDULE.local.md` 或 `Chief` 自身工作目录下的 `MODEL-SCHEDULE.local.md`）：
1. **校验模型与思考强度**：对照 `list_bot_models`，确认表中每个非 `-` 的 `provider/model` 与 `effort` 均合法可用；若有本地 Agent CLI Bot 被填了跨引擎模型，立即提示修正，不要强行下发。
2. **落盘排班表**：将确认无误的排班表写入 `MODEL-SCHEDULE.local.md`（若在项目 `.pal\` 下，确认 `.pal\.gitignore` 已包含 `MODEL-SCHEDULE.local.md`）。
3. **创建 5 条每日定时任务**（全部投递到 `Chief` 自己的会话 `target: "this_session"`，使用本机时区）：
   - 每天 `08:00`：`pal-schedule-0800` → 对应时段 `08:00~12:00`
   - 每天 `12:00`：`pal-schedule-1200` → 对应时段 `12:00~14:00`
   - 每天 `14:00`：`pal-schedule-1400` → 对应时段 `14:00~18:00`
   - 每天 `18:00`：`pal-schedule-1800` → 对应时段 `18:00~23:00`
   - 每天 `23:00`：`pal-schedule-2300` → 对应时段 `23:00~次日08:00`
   每条定时任务的执行指令统一要求 `Chief`：
   > 读取 `<排班文件绝对路径>` 对应时段列，并调用 `list_bots` 核对现场模型与 effort；**仅对目标非 `-` 且与当前实际模型/effort 不同的 Bot** 调用 `update_bot(bot=..., model=..., effort=...)`（严禁改动 `instructions`、`work_dir`、`extra_dirs`、`role`、`section`），最后用一行简要汇报本次切换结果（无变化则简短写「无需切换」）。
4. **立即生效当前时段**：按当前本地时间所属时段，立刻执行一次核对与按需切换，并汇报最终排班表路径、5 条定时任务状态与本次切换结果。

## 日常微调 / 暂停排班
- **只改某个 Bot 的某个时段配置**：直接修改 `MODEL-SCHEDULE.local.md`，5 条定时任务会自动读取最新表格，**无需重建定时任务**。
- **暂停 / 恢复 / 取消排班**：DS-Bot `v0.3.9+`（`v0.4.2` 已修复桌面端入口）支持在设置页或手机端一键暂停/恢复；也可直接由 `Chief` 暂停、恢复或删除标题以 `pal-schedule-` 开头的 5 条定时任务。
