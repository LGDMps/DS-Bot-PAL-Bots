# 08 · 存量 `v0.2.0` DS-Bot 团队无损迁移至 `v0.3.0`

> 适用场景：已在运行 `v0.2.0`（`L1 / L2a / L2b / L3`）的 DS-Bot 团队（如 `ssr`），在保留 `.pal/` 历史、Bot 记忆与 `MODEL-SCHEDULE.local.md` 的前提下升级至 `v0.3.0`（`L2 / L1 / L1b / L0`）。

## 编号与目录映射对照

| `v0.2.0` | `v0.3.0` | 对应指令模板 | 新 `workDir` |
|---|---|---|---|
| `L1` | `L2` | `pal-l2-decision.md` | `<REPO_DIR>\.pal\L2` |
| `L2a` | `L1` | `pal-l1-drafter.md` | `<REPO_DIR>\.pal\L1` |
| `L2b` | `L1b` | `pal-l1b-reviewer.md` | `<REPO_DIR>\.pal\L1b` |
| `L3` / `L3-Heavy` / `L3-Eco` | `L0` / `L0-Heavy` / `L0-Eco` | `pal-l0-worker.md` / `pal-l0-heavy.md` / `pal-l0-eco.md` | `<REPO_DIR>`（不变） |

## 迁移步骤

1. **停机预检**：
   - 调用 `list_bots` 确认该项目全部 PAL Bot 均处于 `idle` 状态，无在途 `#W…` 委派。
2. **按无冲突顺序迁移 `<REPO_DIR>\.pal\` 目录**（先腾出 `L1` 目录名，避免 `git mv` 嵌套）：
   ```powershell
   git -C "<REPO_DIR>\.pal" mv L1 L2
   git -C "<REPO_DIR>\.pal" mv L2a L1
   git -C "<REPO_DIR>\.pal" mv L2b L1b
   git -C "<REPO_DIR>\.pal" mv L3 L0
   ```
   - 补齐 `L0\probes\`、`L2\probes\`、`L1\probes\` 及各层 `direct-log.md`；
   - 按 `templates\archive\frame\topology.md` 生成 `<REPO_DIR>\.pal\topology.md`（3 层架构填 `L_top: L2`、`Active-Layers: L0, L1, L1b, L2`、`L0-Mode: MUTATING_AND_PROBE`、`Review-Policy: risk_gated`、`Upstream: Human`）；
   - 将 `templates\archive\` 最新模板同步至 `<REPO_DIR>\.pal\templates\`（含 `probe-spec.md`、`sync-notice.md`、`direct-log.md`），并对照新角色名更新 `.pal\AGENT-LAYERS.md`（保留原实填模型与 `MODEL-SCHEDULE.local.md`）。
3. **更新 Bot 配置与指令**：
   - **安全方式（推荐）**：若允许调整 Bot `name` 与 `work_dir`，逐台同步更新 `name`（如 `<PROJECT>-L2` / `-L1` / `-L1b` / `-L0-*`）、`work_dir`（指向新 `.pal\L2`、`.pal\L1`、`.pal\L1b`；`L0*` 保持 `<REPO_DIR>`）与 `v0.3.0` 渲染后的 `instructions`；**不动 `model`、`effort`、`extra_dirs`（仅 `L0*` 保留）与记忆**。
   - 若旧版 Bot 的 `work_dir` 受限无法直接修改，则按新名册重新 `create_bot` 并在确认就绪后下线旧 Bot（`.pal/` 历史档案完整保留）。
4. **收尾核对**：
   - 提醒用户核对所有 Bot 权限预设均为 **`Workspace`**，执行一次只读巡检（参考 `04-retire-or-audit.md`）确认就绪。
