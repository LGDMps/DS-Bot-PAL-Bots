# 给 `Chief` 的扩编 Prompt：向现有团队新增实例

> 使用方式：填写要新增的实例列表与模板仓路径后，发给 DS-Bot 里的 **`Chief`**。

---

```markdown
请为现有项目「<PROJECT>」的 PAL 团队扩编以下新 Bot 实例，并同步更新现有受影响成员 `instructions` 中的同事名册。

## 新增实例清单
- **PAL 模板仓目录（`<TEMPLATE_DIR>`）**：`<填 DS-Bot-PAL-Bots 绝对路径>`
- **要新增的 Bot**（按需保留/增删）：
  - `<PROJECT>-L2a-00N` ｜ 层级：`L2a` ｜ 模型：`<强推理模型>` ｜ effort：`<medium|high>`
  - `<PROJECT>-L3-00N` ｜ 层级：`L3` ｜ 模型：`<执行模型>` ｜ effort：`<low|medium>`
  - `<PROJECT>-L3-Heavy-00N` ｜ 层级：`L3-Heavy` ｜ 模型：`<重型执行模型>` ｜ effort：`<medium|high>`
  - `<PROJECT>-L3-Eco-00N` ｜ 层级：`L3-Eco` ｜ 模型：`<本地低成本模型>` ｜ effort：`<low|default>`

## 执行步骤
1. **自动读取现场状态**：
   - 调用 `list_bots`，从现有 `<PROJECT>-L1`、`<PROJECT>-L2a-*`、`<PROJECT>-L2b`、`<PROJECT>-L3-*` 读取真实的 `<REPO_DIR>`、现有 `extraDirs`（以及现有 `L2a`/`L3` `instructions` 中的 `<EXTRA_REPO_DIRS>` 文本，无则记为「无」）、侧边栏 `section`（`<PROJECT>-PAL`）以及当前完整名册。
   - 调用 `list_bot_models` 确认新增实例的模型可用，且新名称不与现有 Bot 冲突。
2. **创建新 Bot**：
   - 读取 `<TEMPLATE_DIR>\templates\instructions\` 对应模板，用**包含新成员在内的完整名册**及 `<EXTRA_REPO_DIRS>` 渲染占位符，调用 `create_bot` 创建新实例（`work_dir` 按层级规则：`L2a` 用 `<REPO_DIR>\.pal\L2a`，`L3`/`L3-Heavy`/`L3-Eco` 用 `<REPO_DIR>`；不要设为 Main Bot，不要拉进群聊）。
   - 若现有同类执行层（`L3`/`L3-Heavy` 或已挂载的 `L3-Eco`）配置了 `extraDirs`，对新建的 API 模型执行层实例补充调用 `update_bot(bot=..., extra_dirs=[...])` 对齐（本地 CLI Bot 跳过，绝不挂载给 `L2a`）。
3. **增量同步现有成员的名册**：
   - 根据最新完整名册，对需要知晓新成员的现有 Bot（例如 `L1`、全部 `L2a`、`L2b`、以及当新增 `L3`/`L3-Heavy` 时同步更新全部 `L3-Eco` 的合法调用方清单，当新增 `L3-Eco` 时同步更新全部 `L3`/`L3-Heavy`）调用 `update_bot` **仅更新 `instructions`**。
   - 绝对不要改动任何现有 Bot 的 `name`、`role`、`model`、`effort`、`work_dir`、`extra_dirs`、`section` 或记忆。
4. **收尾汇报**：
   - 列出新增 Bot 清单与已更新 `instructions` 的现有 Bot 清单。
   - 提醒我手动到新增 Bot 的详情页将权限预设设为 **`Workspace`**。
```
