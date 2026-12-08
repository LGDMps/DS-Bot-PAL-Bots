# 02 · 向现有 PAL 架构扩编实例（Scale）

## 需向用户确认的输入
- **项目名称**：`<PROJECT>`
- **PAL 模板仓目录（`<TEMPLATE_DIR>`）**：`<DS-Bot-PAL-Bots 绝对路径>`
- **要新增的 Bot 清单**（名称、层级 `L1 / L0 / L0-Heavy / L0-Eco`、模型与 `effort`）

## 执行步骤
1. **自动读取现场状态**：
   - 调用 `list_bots`，从现有 `<PROJECT>-*` Bot 读取真实的 `<REPO_DIR>`、现有 `extraDirs`（以及现有 `L1`/`L0` `instructions` 中的 `<EXTRA_REPO_DIRS>`、`L_top` / `<UPSTREAM>` / `<ANCESTOR_CALLERS>` 等）、侧边栏 `section`（`<PROJECT>-PAL`）以及当前完整名册；同时只读核对 `<REPO_DIR>\.pal\topology.md`。
   - 调用 `list_bot_models` 确认新增实例的模型可用，且新名称不与现有 Bot 冲突。
2. **创建新 Bot**：
   - 读取 `<TEMPLATE_DIR>\templates\instructions\` 对应模板（注意 3 层 `L1` 用 `pal-l1-drafter.md`；`L0` 用 `pal-l0-worker.md`；`L0-Heavy` 用 `pal-l0-heavy.md`；`L0-Eco` 用 `pal-l0-eco.md`），用**包含新成员在内的完整名册**及 `<EXTRA_REPO_DIRS>` 渲染占位符，调用 `create_bot` 创建新实例（`work_dir` 按层级规则：`L1` 用 `<REPO_DIR>\.pal\L1`，`L0`/`L0-Heavy`/`L0-Eco` 用 `<REPO_DIR>`；不要设为 Main Bot，不要拉进群聊）。
   - 若现有同类执行层（`L0`/`L0-Heavy` 或已挂载的 `L0-Eco`）配置了 `extraDirs`，对新建的 API 模型执行层实例补充调用 `update_bot(bot=..., extra_dirs=[...])` 对齐（本地 CLI Bot 跳过，绝不挂载给 `L1`）。
3. **增量同步现有成员的名册**：
   - 根据最新完整名册，对需要知晓新成员的现有 Bot（例如 `L2`、全部 `L1`、`L1b`、以及当新增 `L0`/`L0-Heavy` 时同步更新全部 `L0-Eco` 的合法调用方清单，当新增 `L0-Eco` 时同步更新全部 `L0`/`L0-Heavy`）调用 `update_bot` **仅更新 `instructions`**。
   - 绝对不要改动任何现有 Bot 的 `name`、`role`、`model`、`effort`、`work_dir`、`extra_dirs`、`section` 或记忆。
4. **收尾汇报**：
   - 列出新增 Bot 清单与已更新 `instructions` 的现有 Bot 清单。
   - 提醒用户手动到新增 Bot 的详情页将权限预设设为 **`Workspace`**（及按需关闭 `L1b`/`L0-Eco` 不需要的 Feature Packs / Mailbox 连接器）。
