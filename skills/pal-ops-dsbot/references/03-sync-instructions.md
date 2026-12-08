# 03 · 批量刷新全员 `instructions`（Sync）

> 适用场景：当模板仓中的 `templates/instructions/*.md` 规则更新后，在不重跑建队、不动模型/目录/权限的前提下全员刷新 `instructions`。

## 需向用户确认的输入
- **项目名称**：`<PROJECT>`
- **PAL 模板仓目录（`<TEMPLATE_DIR>`）**：`<DS-Bot-PAL-Bots 绝对路径>`

## 执行步骤
1. **只读核对（先出清单给用户确认，再动手）**：
   - 调用 `list_bots` 识别属于「`<PROJECT>`」团队的所有 PAL Bot，按名称与 `workDir` 自动归类为 `L3`、`L2`、`L1`、`L1b`、`L0`、`L0-Heavy`、`L0-Eco`。
   - 读取真实的 `<REPO_DIR>`（从现有 `L0` 的 `workDir` 获取；若无 `L0` 则从顶层 Bot 的 `workDir` 去掉 `\.pal\L<top>` 获取），并只读 `<REPO_DIR>\.pal\topology.md` 判断架构深度（2 层用 `pal-l1-lead.md`，3 层用 `pal-l1-drafter.md`）、`Review-Policy` 与 `Upstream`（如已挂载于 `L3`，同步识别 `<ANCESTOR_CALLERS>`），以及现有 `extraDirs` / `<EXTRA_REPO_DIRS>`。
   - 读取 `<TEMPLATE_DIR>\templates\instructions\` 下对应模板。
   - 先向用户汇报「待更新的 Bot 清单 + 识别出的拓扑、`Review-Policy`、`<REPO_DIR>`、`<EXTRA_REPO_DIRS>` 与各层级名册」，**等用户确认后**再执行第 2 步。
2. **批量更新（仅改 `instructions`）**：
   - 为每个 Bot 渲染对应模板的所有占位符后，调用 `update_bot` **仅传入 `bot` 和 `instructions`**。
   - 严禁修改任何 Bot 的 `name`、`role`、`model`、`effort`、`work_dir`、`extra_dirs`、`section` 或隐私设置。
3. **输出更新结果**：逐个报告更新成功/失败状态。
