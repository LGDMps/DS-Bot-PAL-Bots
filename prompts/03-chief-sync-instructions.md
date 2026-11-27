# 给 `Chief` 的同步 Prompt：批量刷新全员 `instructions`

> 使用方式：当模板仓中的 `templates/instructions/*.md` 规则更新后，发给 **`Chief`**，在不重跑建队、不动模型/目录/权限的前提下全员刷新 `instructions`。

---

```markdown
请根据最新模板批量刷新项目「<PROJECT>」现有 PAL 团队全部成员的 `instructions`。

## 参数
- **项目名称**：`<PROJECT>`
- **PAL 模板仓目录（`<TEMPLATE_DIR>`）**：`<填 DS-Bot-PAL-Bots 绝对路径>`

## 执行步骤
1. **只读核对（先出清单给我确认，再动手）**：
   - 调用 `list_bots` 识别属于「<PROJECT>」团队的所有 PAL Bot，按名称自动归类为 `L1`、`L2a`、`L2b`、`L3`、`L3-Heavy`、`L3-Eco`，并读取真实的 `<REPO_DIR>`（从现有 `L3` 的 `workDir` 获取；若无 `L3` 则从 `L1` 的 `workDir` 去掉 `\.pal\L1` 获取）以及现有 `L3`/`L2a` 的分仓路径（`extraDirs` 或原 `instructions` 中的关联分仓描述，整理为 `<EXTRA_REPO_DIRS>`，无则填「无」）。
   - 读取 `<TEMPLATE_DIR>\templates\instructions\` 下对应模板。
   - 先向我汇报「待更新的 Bot 清单 + 识别出的 `<REPO_DIR>` 与各层级名册」，**等我确认后**再执行第 2 步。
2. **批量更新（仅改 `instructions`）**：
   - 为每个 Bot 渲染对应模板的所有占位符后，调用 `update_bot` **仅传入 `bot` 和 `instructions`**。
   - 严禁修改任何 Bot 的 `name`、`role`、`model`、`effort`、`work_dir`、`extra_dirs`、`section` 或隐私设置。
3. **输出更新结果**：逐个报告更新成功/失败状态。
```
