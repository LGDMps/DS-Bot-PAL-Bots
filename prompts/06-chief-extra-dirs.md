# 给 `Chief` 的分仓授权 Prompt：配置 / 增删额外工作目录（`extra_dirs`）

> 适用场景：项目将「云端主仓（如 OneDrive 代码/文档仓）」与「本地存储仓（如实验数据、产物与结果输出仓）」或「跨机器挂载目录」分离，需要让执行层 Bot（主要是 `L3` / `L3-Heavy`，可选 `L3-Eco`）能直接写入这些分仓路径。
> 前置说明：依赖 DS-Bot `v0.4.0+` 的 `extra_dirs` 能力；**仅授权给执行层（`L3` / `L3-Heavy` / 可选 `L3-Eco`）**，**严禁**挂载给 `L1`、`L2a`、`L2b`（`L2a` 仅需在 `instructions` 中保留只读路径感知）。

---

```markdown
请为项目「<PROJECT>」的 PAL 团队配置/调整关联分仓的 `extra_dirs` 权限。

## 操作配置（请严格按此执行）
- **操作模式**：`<追加挂载（默认，保留已有 extraDirs） | 全量覆盖 | 移除指定路径>`
- **项目名称**：`<PROJECT>`
- **目标挂载范围**：`<L3 + L3-Heavy（默认） | L3 + L3-Heavy + L3-Eco>`（**严禁**包含 `L1`、`L2a`、`L2b`）
- **分仓路径清单**（每行格式：`绝对路径 ｜ 用途说明`，最多 8 个）：
  - `<本地存储仓绝对路径> ｜ 本地实验数据与结果输出仓`
  - `<跨机器挂载目录绝对路径> ｜ 跨机器共享数据/归档目录`
- **是否同步更新 `instructions` 中的 `<EXTRA_REPO_DIRS>` 路径感知**：`<是（推荐：同步给 L2a 只读感知 + 目标执行层） | 否（仅改 extra_dirs）>`

## 执行步骤
1. **只读预检**：
   - 调用 `list_bots` 获取「<PROJECT>」团队全部 PAL Bot 的 `name`、`role`、`workDir`、`extraDirs` 与运行引擎（识别是否标注 `runs on the local agent` 或隐私模式）。
   - 核验上述每个待挂载路径在本机**真实存在且为文件夹**、不与对应 Bot 的主 `workDir` 重复、且不含 DS-Bot / DSH 数据目录；若跨机器目录尚未在本机挂载或路径不存在，**立即停下并向我报告缺失路径**，不要半途失败。
   - 识别运行在本地 Agent CLI（`runs on the local agent`）或隐私模式下的 Bot：DS-Bot `v0.4.0+` 不支持为其配置 `extra_dirs`，请单独记录到跳过清单。
   - 按操作模式计算每个目标 API Bot 的最终 `extra_dirs` 列表：
     - `追加挂载`：将新路径与该 Bot 现有 `extraDirs` 合并去重；
     - `全量覆盖`：直接采用本次清单（若为空列表则清空）；
     - `移除指定路径`：从现有 `extraDirs` 中剔除本次清单路径。
     确认每个 Bot 合并后的 `extraDirs` 数量 **≤ 8**（超出上限则停下报错）。
   - 检查 `L1`、`L2a`、`L2b`：绝不向其挂载任何 `extra_dirs`；若发现它们当前已有越界 `extraDirs`，在汇报中顺便告警。
2. **逐台执行 `update_bot` 挂载 `extra_dirs`**：
   - 对目标范围中每个合法的 API 模型 Bot，调用 `update_bot(bot=..., extra_dirs=[计算后的完整列表])`（注意：`extra_dirs` 为整表替换，务必传入合并后的完整列表；**严禁**改动 `name`、`role`、`model`、`effort`、`work_dir`、`section`）。
   - 每台 Bot 新增目录时 DS-Bot 会弹出审批卡，请提示我在界面中逐一确认。
3. **可选同步路径感知到 `instructions`**：
   - 若开启同步，将最新的分仓路径与用途说明更新到：
     - 全部 `L2a` 的 `instructions` 中 `关联分仓 / 本地存储目录` 一栏（明确保持只读调研、严禁修改，可在 `spec` 白名单中授权 `L3` 写入）；
     - 目标 `L3` / `L3-Heavy`（及适用时的 `L3-Eco`）的 `instructions` 中 `关联分仓 / 本地存储目录` 一栏（不动其他任何段落）。
4. **收尾汇报与边界提醒**：
   - 输出最终各 Bot 的 `workDir` 与 `extraDirs` 对照表，以及被跳过的本地 CLI Bot 清单（如有）。
   - 提醒两条 DS-Bot `v0.4.0+` 运行边界：
     1. 文件工具（`write` / `edit` / `apply_patch`）在 `Workspace` 模式下写入 `extra_dirs` 会自动放行，但 **Shell 脚本/命令行（如运行训练或数据处理脚本写出实验结果）往 `extra_dirs` 写入时仍会弹出审批卡**（可按需人工确认或结合 Auto Review）；
     2. `L3` 在 `extra_dirs` 内仍须严格遵守 `L2a` 下发的 `spec` 白名单，不得越权读写。
```
