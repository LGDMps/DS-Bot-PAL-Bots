# 07 · 纵向扩缩层、架构耦合/解耦与按需新建专属 `L0`

> 适用场景：基于 `PAL v0.3.0` 协议执行单架构 `2层 ↔ 3层` 伸缩、父子 PAL 架构挂载/解耦，以及响应高层（如总管 `L3`）请求按需新建隔离的专属 `L0`。

---

## 场景 A：单架构纵向扩缩层（`2层 L1–L0 ↔ 3层 L2–L1–L0`，不重编号）

### A1. 升层（2 层 → 3 层）
1. 核对现存 `L1`、`L0` 处于 `idle` 且在途任务已收口；创建 `.pal\L2\{tasks,probes}`，将现行 `L1\{charter.md, charter-changelog.md, roadmap.md}` 移交 `L2` 维护（保留历史档案，不动 `L0`）。
2. 更新 `<REPO_DIR>\.pal\topology.md`：`L_top: L2`、`Active-Layers: L0, L1, [L1b,] L2`、`Review-Policy`（推荐 `risk_gated`，由 `L2` 按任务在 `mandate` 中定级；高严管项目可设 `mandatory`）。
3. 调用 `create_bot` 新建 `<PROJECT>-L2`（`role: 决策`，`work_dir: <REPO_DIR>\.pal\L2`，模板 `pal-l2-decision.md`）；调用 `update_bot` 将原 `L1` 的 `instructions` 从 `pal-l1-lead.md` 切换为 `pal-l1-drafter.md`（同步更新 `L1b` / `L0` 名册，**绝不改 `L0` 的编号与 `work_dir`**）。

### A2. 缩层（3 层 → 2 层）
1. 确认 `L2` 在途 `mandate` 已结项，将现行 `charter.md` 与 `roadmap.md` 移回 `.pal\L1\`，保留 `.pal\L2\` 历史只读归档不删。
2. 更新 `.pal\topology.md`：`L_top: L1`、`Active-Layers: L0, L1[, L1b]`（按需调整 `Review-Policy` 如 `risk_gated`）。
3. 调用 `update_bot` 将 `L1` 的 `instructions` 切回 `pal-l1-lead.md`（同步刷新 `L1b` / `L0` 名册），并提示用户在界面安全下线原 `L2` Bot。

---

## 场景 B：父子架构耦合（挂载）与分解（解耦）

### B1. 耦合挂载（如 `hq:L3` 挂载 `ssr:L2` 或 `pal:L1`）
1. **校验层级递减**：确认 `level(父调用层) > level(子 L_top)`（如 `L3 > L2`、`L3 > L1`）。
2. **登记父表与改子表**：
   - 在父架构 `<PARENT_DIR>\.pal\mounts.md` 登记子架构条目（状态 `ACTIVE`）；
   - 修改子架构 `<CHILD_DIR>\.pal\topology.md` 的 `Upstream` 为 `<parent_arch_id>:<L3_BOT>`。
3. **刷新名册（保持隔离）**：
   - 更新父 `L3` 的 `instructions`（加入 `<CHILD_ARCH_TOPS>` 与 `<CHILD_L0_BOTS>`）；
   - 更新子 `L_top` 的 `<UPSTREAM>` 与子 `L0` / `L0-Heavy` 的 `<ANCESTOR_CALLERS>`；
   - **严禁将父仓或他项目路径作为 `extra_dirs` 挂载给 `child:L0`**（跨架构校验遵循各查各表，子 `L0` 绝不读父仓 `mounts.md`）。

### B2. 分解解耦（必须严格按序保证中断安全 Fail-Closed）
1. **先改子架构上游**：先修改子架构 `<CHILD_DIR>\.pal\topology.md` 的 `Upstream` 为 `Human`，第一时间撤销子架构对原父架构新请求的受理资格；
2. **再标父表解耦**：随后将父架构 `<PARENT_DIR>\.pal\mounts.md` 中该子架构状态改为 `UNMOUNTED`；
3. **刷新名册**：更新父 `L3`、子 `L_top` 与子 `L0` 的 `instructions`（移除 `<ANCESTOR_CALLERS>`，恢复 `Upstream: 人类`）。

---

## 场景 C：响应高层请求按需新建隔离的专属 `L0`

当高层（如总管 `L3`）接到与任何子项目无关的简单杂务且当前无专属 `L0` 时，向 `Chief` 申请新建：
1. **向用户/调用方确认三项参数**：
   - 专属工作区目录 `<DEDICATED_L0_DIR>`（必须与所有子项目代码仓物理隔离，严禁设为任何子项目 `<REPO_DIR>`）；
   - 新 Bot 名称（如 `<HQ>-L0-001`）、模型与 `effort`。
2. **初始化并创建**：
   - 若 `<DEDICATED_L0_DIR>\.pal\L0` 未初始化，提示先运行 `init-pal-archive.ps1` 或在总管 `.pal\L0\` 落盘；
   - 用 `pal-l0-worker.md` 渲染 `instructions`（`<TOP_DEDICATED_CALLER>` 设为总管 `L3`，`<L1_BOTS>` 填 `无`，`<EXTRA_REPO_DIRS>` 按需填隔离目录或 `无`），调用 `create_bot` 创建（`role: 执行`，`work_dir: <DEDICATED_L0_DIR>`）；
   - 同步更新总管 `L3` `instructions` 中的 `<L0_BOTS>` 名册。
3. **收尾提醒**：提醒用户到新建专属 `L0` 详情页确认权限预设为 **`Workspace`**，并确认其未挂载任何子项目路径。
