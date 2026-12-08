# 06 · 分仓授权与额外工作目录配置（`extra_dirs`）

> 适用场景：项目将「云端主仓（如 OneDrive 代码/文档仓）」与「本地存储仓（如实验数据、产物与结果输出仓）」或「跨机器挂载目录」分离，需要让执行层 Bot（主要是 `L0` / `L0-Heavy`，可选 `L0-Eco`）能直接写入这些分仓路径。
> 前置说明：依赖 DS-Bot `v0.4.0+` 的 `extra_dirs` 能力；**仅授权给执行层（`L0` / `L0-Heavy` / 可选 `L0-Eco`）**，**严禁**挂载给 `L3`、`L2`、`L1`、`L1b`（`L1` 仅需在 `instructions` 中保留只读路径感知）。

## 需向用户确认的配置
- **操作模式**：`追加挂载（默认，保留已有 extraDirs）` / `全量覆盖` / `移除指定路径`
- **项目名称**：`<PROJECT>`
- **目标挂载范围**：`L0 + L0-Heavy（默认）` / `L0 + L0-Heavy + L0-Eco`（**严禁**包含 `L3`、`L2`、`L1`、`L1b`）
- **分仓路径清单**（每行格式：`绝对路径 ｜ 用途说明`，最多 8 个）
- **是否同步更新 `instructions` 中的 `<EXTRA_REPO_DIRS>` 路径感知**：`是（推荐：同步给 L1 只读感知 + 目标执行层）` / `否（仅改 extra_dirs）`

## 执行步骤
1. **只读预检**：
   - 调用 `list_bots` 获取「`<PROJECT>`」团队全部 PAL Bot 的 `name`、`role`、`workDir`、`extraDirs` 与运行引擎（识别是否标注 `runs on the local agent` 或隐私模式）。
   - 核验上述每个待挂载路径在本机**真实存在且为文件夹**、不与对应 Bot 的主 `workDir` 重复、且不含 DS-Bot / DSH 数据目录；若路径不存在，**立即停下并向用户报告缺失路径**。
   - 识别运行在本地 Agent CLI（`runs on the local agent`）或隐私模式下的 Bot：DS-Bot `v0.4.0+` 不支持为其配置 `extra_dirs`，请单独记录到跳过清单。
   - 按操作模式计算每个目标 API Bot 的最终 `extra_dirs` 列表（确认数量 **≤ 8**）。
   - 检查 `L3`、`L2`、`L1`、`L1b`：绝不向其挂载任何 `extra_dirs`；若发现它们当前已有越界 `extraDirs`，在汇报中顺便告警。
2. **逐台执行 `update_bot` 挂载 `extra_dirs`**：
   - 对目标范围中每个合法的 API 模型 Bot，调用 `update_bot(bot=..., extra_dirs=[计算后的完整列表])`（**严禁**改动 `name`、`role`、`model`、`effort`、`work_dir`、`section`）。
   - 每台 Bot 新增目录时 DS-Bot 会弹出审批卡，请提示用户在界面中逐一确认。
3. **可选同步路径感知到 `instructions`**：
   - 若开启同步，将最新的分仓路径与用途说明更新到全部 `L1` 的 `instructions` 中 `关联分仓 / 本地存储目录` 一栏（保持只读调研、严禁修改）以及目标 `L0` / `L0-Heavy`（及适用时的 `L0-Eco`）的 `instructions` 中。
4. **收尾汇报与边界提醒**：
   - 输出最终各 Bot 的 `workDir` 与 `extraDirs` 对照表，以及被跳过的本地 CLI Bot 清单（如有）。
   - 提醒两条运行边界：① 文件工具在 `Workspace` 模式下写入 `extra_dirs` 自动放行，但 **Shell 脚本/命令行往 `extra_dirs` 写入时仍会弹出审批卡**；② `L0` 在 `extra_dirs` 内仍须严格遵守 `spec` 白名单。
