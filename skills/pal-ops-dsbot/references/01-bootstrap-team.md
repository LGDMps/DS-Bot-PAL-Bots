# 01 · 从零拉起 PAL v0.3.0 团队（Bootstrap）

> 前置条件：请先在本机对业务仓执行 `scripts/init-pal-archive.ps1 -ProjectPath ... -ProjectName ... -Topology <2-layer|3-layer|4-layer-hq>`，确保 `<REPO_DIR>\.pal\topology.md` 及对应活跃层目录已就绪。

## 需向用户确认的预设变量
- **项目名称**：`<PROJECT>`（侧边栏分组固定为 `<PROJECT>-PAL`）
- **架构拓扑（`<TOPOLOGY>`）**：`3-layer`（默认，`L2–L1[⇄L1b]–L0`）/ `2-layer`（`L1[⇄L1b]–L0`）/ `4-layer-hq`（`L3` 组合总管 + 可选专属 `L0`）
- **业务源码目录 / 总管工作区（`<REPO_DIR>` 或 `<HQ_DIR>`）**：`<绝对路径>`（`4-layer-hq` 时填写独立于任何具体业务仓的 `<HQ_DIR>`）
- **个人日常待办工具（`<TODO_TOOL>`，仅 `4-layer-hq` 可选，无则填「无」）**：如 `NextTodo`
- **上游绑定（`<UPSTREAM>`）**：`人类`（默认，独立运行）或 `<父架构:L3_BOT>`（耦合挂载）
- **审校策略（`<REVIEW_POLICY>`）**：`3-layer` 与 `2-layer` 默认均为 `risk_gated`（3 层下由 `L2` 在 `mandate` 中用 `Task-Mode`/`Review-Gate` 按任务决定是否送审 `L1b`；高严管项目可设为 `mandatory`，极轻量可设 `none`）；`4-layer-hq` 默认 `none`
- **可选分仓 / 本地存储路径列表（`<EXTRA_REPO_DIRS>`，单仓填「无」）**：
  - 格式（每行 `绝对路径 ｜ 用途说明`，最多 8 个真实目录）。默认仅挂载为 `L0` 与 `L0-Heavy` 的 `extra_dirs`（如需 `L0-Eco` 写入请注明「含 L0-Eco」）；**严禁**挂载给 `L3`、`L2`、`L1`、`L1b`。
- **PAL 模板仓目录（`<TEMPLATE_DIR>`）**：`<DS-Bot-PAL-Bots 绝对路径>`
- **按所选拓扑填写实例规模与模型配置**（某项为 0 可跳过）：
  - `L3`（仅 `4-layer-hq`，1 台）：`<PROJECT>-L3` ｜ 模型 + `effort`
  - `L2`（仅 `3-layer`，1 台）：`<PROJECT>-L2` ｜ 模型 + `effort`
  - `L1`（`2-layer` 1 台；`3-layer` `<N>` 台）：`<PROJECT>-L1` 或 `<PROJECT>-L1-001..00N` ｜ 模型 + `effort`
  - `L1b`（`ReviewPolicy != none` 时，1 台）：`<PROJECT>-L1b` ｜ 模型 + `effort`（推荐 `high`）
  - `L0`（`<M>` 台）：`<PROJECT>-L0-001..00M` ｜ 模型 + `effort`
  - `L0-Heavy`（`<H>` 台）：`<PROJECT>-L0-Heavy-001..00H` ｜ 模型 + `effort`
  - `L0-Eco`（`<E>` 台）：`<PROJECT>-L0-Eco-001..00E` ｜ 模型 + `effort`

## 执行步骤
1. **预检（只读）**：
   - 读取 `<REPO_DIR>\.pal\topology.md`，核对 `L_top`、`Active-Layers`、`Review-Policy` 与 `Upstream` 是否已就绪；若缺失请提示先运行 `init-pal-archive.ps1`。
   - 若 `<EXTRA_REPO_DIRS>` 不为「无」，校验每个路径真实存在且为文件夹、总数 **≤ 8**。
   - 调用 `list_bot_models` 核对模型可用；调用 `list_bots` 确认无重名 Bot。
   - 按拓扑从 `<TEMPLATE_DIR>\templates\instructions\` 读取所需模板：
     - `4-layer-hq`：`pal-l3-portfolio.md`、可选 `pal-l0-worker.md`
     - `3-layer`：`pal-l2-decision.md`、`pal-l1-drafter.md`、[可选 `pal-l1b-reviewer.md`]、`pal-l0-worker.md`、`pal-l0-heavy.md`、`pal-l0-eco.md`
     - `2-layer`：`pal-l1-lead.md`、[可选 `pal-l1b-reviewer.md`]、`pal-l0-worker.md`、`pal-l0-heavy.md`、`pal-l0-eco.md`
2. **渲染并创建全部普通 Bot**（不要设为 Main Bot，不要拉进群聊）：
   - 替换模板占位符：`<PROJECT>`、`<BOT_NAME>`、`<REPO_DIR>`（`4-layer-hq` 同步替换为 `<HQ_DIR>`）、`<TODO_TOOL>`、`<EXTRA_REPO_DIRS>`、`<UPSTREAM>`、`<REVIEW_POLICY>`、`<L3_BOT>` / `<L2_BOT>` / `<L1_BOTS>` / `<L1B_BOT>` / `<L0_BOTS>` / `<L0_HEAVY_BOTS>` / `<L0_ECO_BOTS>` / `<UPPER_APPROVER>` / `<TOP_DEDICATED_CALLER>` / `<ANCESTOR_CALLERS>` / `<CHILD_ARCH_TOPS>` / `<CHILD_L0_BOTS>` / `<CHIEF_BOT>`（无则填「无」）。
   - 调用 `create_bot` 逐个创建：
     - `L3`：`role` = `总管`，`work_dir` = `<HQ_DIR>\.pal\L3`（即 `4-layer-hq` 的 `<REPO_DIR>\.pal\L3`；Local Agent CLI 可特化为 `<HQ_DIR>\.pal`）
     - `L2`：`role` = `决策`，`work_dir` = `<REPO_DIR>\.pal\L2`（Local Agent CLI 可特化为 `<REPO_DIR>\.pal`）
     - `L1`：`role` = `主责`（2 层）或 `主笔`（3 层），`work_dir` = `<REPO_DIR>\.pal\L1`（Local Agent CLI 可特化为 `<REPO_DIR>\.pal`）
     - `L1b`：`role` = `审校`，`work_dir` = `<REPO_DIR>\.pal\L1b`（Local Agent CLI 可特化为 `<REPO_DIR>\.pal`）
     - `L0` / `L0-Heavy` / `L0-Eco`：`role` = `执行`，`work_dir` = `<REPO_DIR>`
     - > **DS-Bot Local Agent 特化说明**：当管理/审校层使用 Local Agent CLI 底座时，将其 `work_dir` 设为 `<REPO_DIR>\.pal` 可避免读取 `.pal\topology.md`、`.pal\templates\` 或合法跨层交接文件时频繁弹阻塞审批卡，同时仍将业务源码物理挡在沙箱之外；`.pal\` 内部严禁越层写入与日常下钻由对应模板【硬红线】守护。
     - 全部传入 `section` = `<PROJECT>-PAL`、`model`、`effort` 与渲染后的 `instructions`。
   - 若 `<EXTRA_REPO_DIRS>` 不为「无」，紧接着为每个新建的 **API 模型** `L0` / `L0-Heavy`（及注明含 Eco 时的 `L0-Eco`）调用 `update_bot(bot=..., extra_dirs=[...])`；自动跳过本地 Agent CLI Bot，**严禁**向 `L3`/`L2`/`L1`/`L1b` 挂载 `extra_dirs`。
3. **收尾汇报**：
   - 输出建好的完整名册表（名称、role、model、effort、workDir、extraDirs、section）。
   - 提醒用户进入每个新建 Bot 详情页确认权限预设为 **`Workspace`**（严禁 `Full access`），并可按需关闭 `L1b`/`L0-Eco` 不用的 Feature Packs 与 Mailbox 连接器。
