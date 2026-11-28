# DS-Bot-PAL-Bots 平台绑定说明 (`FRAMEWORK-BINDING.md`)

> **定位声明**：本文档依据 [PAL 抽象协议内核 v0.2.0](../../framework/protocol/00-overview-and-invariants.md) 与 [项目侧标准 `.pal/` 工作区规范](../../framework/protocol/07-project-archive-layout.md) 编写，说明如何将 PAL 规范落到 **DS-Bot（v0.4.2+，兼容 v0.4.0+）** 平台上，并明确区分运行时硬拦截与角色软约定。

---

## 1. 平台机制映射

| PAL 协议机制 | DS-Bot 对应实现 | 说明 |
|---|---|---|
| **一层一个身份** | 每个层级实例建为独立普通公开 Bot（`<PROJECT>-L1` / `-L2a-*` / `-L2b` / `-L3-*` / `-L3-Heavy-*` / `-L3-Eco-*`） | `Chief` 保留为唯一 Main Bot（仅管建队、换模排班与变更，不跑业务）；各 Bot 拥有独立的 `instructions`、私聊 Session 链与 `bots/<id>/` 记忆目录 |
| **工作区与读写授权** | Bot 级 `workDir` + DSH `Workspace`（`workspace-write`）权限预设 + 可选 `extra_dirs`（最多 8 个） | `L1`→`.pal\L1`、`L2a`→`.pal\L2a`、`L2b`→`.pal\L2b`、`L3`/`L3-Heavy`/`L3-Eco`→`<REPO_DIR>`；DSH 不限制传入绝对路径的只读；单仓 PAL 默认 `extra_dirs` 留空，跨仓 API Bot 可按需通过 `update_bot` 挂载 |
| **层间交接通道** | Call & Return 生命周期（`delegate_work` / `ask_back` / `answer_work` / `cancel_work` / `note_bot`，`coordination.sqlite` 账本） + `.pal\` 落盘文件 | 上游调用 `delegate_work` 发起 `#W…` 任务并等待；下游将报告落盘后，把回执作为本轮最终回复输出即自动关闭 `#W…` 并送回上游（阻塞请示可走 `ask_back` / `answer_work`）；严禁在群聊中跑 PAL 业务交接 |
| **档案归属与模板集中** | `<REPO_DIR>\.pal\{AGENT-LAYERS.md, templates, L1, L2a, L2b, L3}` + `.git/info/exclude` 排除 | `templates\` 集中存放只读交接模板与 `gpt-defense-review.md`；`L3` 仅写 `.pal\L3\tasks\`；`L2a` 归档永久长文至 `.pal\L2a\tasks\`；`L1` 归档任务书与简报至 `.pal\L1\` |
| **模型配档与思考强度** | 单 Bot 独立配置 `model` + `effort`（支持 `Chief` 分时段自动换模排班） | 直接满足 `L1`/`L2a`/`L2b`/`L3`/`L3-Heavy` 的异构配档需求；`L3-Eco` 作为独立低成本本地组件 Bot，仅接收 `L3`/`L3-Heavy` 的子步骤委托 |
| **上下文保鲜与长对话** | 单连续会话 + Context Steward 自动 Checkpoint / 滚动换段 + 后台任务（`task_start`）+ `chat-index.sqlite` | v0.3.10 起回归单连续会话（无 Tobs `Assignment` 物理清零），依赖 Steward 自动分段、并发转后台任务，并通过规程要求每单严格以 `.pal\` 落盘交接物为准 |

---

## 2. 硬拦截 vs 软约定边界（对照 `06-conformance-matrix.md`）

| 规范边界 | 强制方式 | 说明 |
|---|---|---|
| **1. 身份与私聊会话隔离** | **硬拦截**（私聊）+ **软约定**（禁 `bot_recall`） | DS-Bot 中不同 Bot 的私聊记录互相不可见；公开 Bot 可主动调 `bot_recall` 只读其他公开 Bot 的 `MEMORY.md`，由 `instructions` 硬禁止（不可设为「隐私 Bot」，否则发消息/跨目录写入需审批且不支持 `extra_dirs`） |
| **2. 层间交接通道（禁止人传话）** | **硬拦截**（Call & Return 账本） | `delegate_work` 原生路由与自动回传；下游禁止再对正在等待的上游调用 `delegate_work` 或 `note_bot`，必须靠最终回复自动关闭 `#W…` 并返回（阻塞请示走 `ask_back` / `answer_work`） |
| **3. 业务源码只读 vs 可写** | **硬拦截**（`Workspace` 预设） | `L1`、`L2a`、`L2b` 的 `workDir` 均在 `.pal\` 子目录内且未挂业务仓为 `extra_dirs`，在 `Workspace` 预设下物理无法修改业务源码或 `.pal\templates\` |
| **4. `L2b` 与业务源码隔离** | **软约定**（规程 + 缺证退回） | DSH 的 `read` / `glob` / `grep` 不拦截外部绝对路径读取，靠 `L2b` `instructions` 严禁读取 `<REPO_DIR>` 源码并直接以 `BLOCKED_NEEDS_MORE` 结案退回 |
| **5. `L3` 不碰 `.pal\{L1,L2a,L2b,templates}`** | **软约定**（规程 + `L2a` 验收检查） | 因 `L3` 的 `workDir` 为 `<REPO_DIR>`（且 `extra_dirs` 为纯增量追加，无子目录拒绝规则），技术上可写入 `.pal\`；靠 `L3` `instructions` 禁止并限制只写 `.pal\L3\`，由 `L2a` 验收时用 `git -C .pal status` 核查 |
| **6. 过程文档与业务源码树分离** | **硬拦截**（`.git/info/exclude`）+ **软约定** | `.git/info/exclude` 在本地 Git 层排除 `.pal\`；`L2a` 验收检查业务仓 `git status` 仅含 `spec` 白名单文件 |
| **7. 审校、重型档与 Eco 闸门** | **软约定**（规程与接单硬门禁） | `L2a` 未获 `APPROVED` 不定稿 `spec`；`L3-Heavy` 缺 `Heavy-Approval` 即拒单；`L3-Eco` 校验调用方非 `L3`/`L3-Heavy` 即拒单 |

---

## 3. 已知能力缺口与泄漏面处置

1. **缺口一：DSH 文件工具不拦截跨目录只读、`extra_dirs` 无子目录拒绝列表**：`v0.4.0` 的 `extra_dirs` 仅在 `Workspace` 模式下对 `write`/`edit`/`apply_patch` 自动放行额外根目录，**不自动放行 Shell 命令**，且不支持本地 Agent CLI Bot 与隐私 Bot，也无子目录排除能力；因此默认继续将 `.pal/` 放在 `<REPO_DIR>` 内，靠 `instructions` 与 `L2a` 验收检查兜底；后续可通过 DSH / DS-Bot 插件钩子（`ctx.on('tools/execute', ...)`）按 Bot 名称升级为运行时硬拦截（不修改 DS-Bot 源码）。
2. **缺口二：普通 Bot 可调 `update_bot` 或 `working_directory`**：`v0.3.10+` 已对普通 Bot 隐藏 Main 专属管理类工具（`create_bot`、`stop_bot`、`create_group`、`delete_group`），但 `update_bot`（含 `extra_dirs`）与 `working_directory` 仍保留用于自调，因此所有角色 `instructions` 明令禁止自调 `update_bot` 与 `working_directory`；读取外部文件一律直接传绝对路径。
3. **缺口三：无 `Assignment` 物理清零工作会话**：依赖 Context Steward 分段与自包含交接物；不把硬规程或一次性任务状态放进会被自动整理的 `MEMORY.md`。（`v0.4.2+` 新增工具死循环/重复重试**可见暂停守卫** `TURN_PAUSED_LOOP` / `TURN_PAUSED_SWITCH_LIMIT`，可避免空烧 Token；触发后先核查是否已命中 PAL 熔断条件，勿盲目点 Continue。）
4. **缺口四：`.pal\` 不可做成指向网盘同步目录的 Junction / 符号链接**：DSH `realpath()` 穿透到 `<REPO_DIR>` 外部会导致 `Workspace` 沙箱拒绝 `L3` 写入 `.pal\L3\`；同步须走独立 Git remote 或离线单向备份。

---

## 4. 启动与模型策略

- **模型选用与思考强度**：由人类或 `Chief` 按 Bot 显式绑定 `model` 与 `effort`，并在 `<REPO_DIR>\.pal\AGENT-LAYERS.md` 维护项目推荐表；各 Bot 启动时做非阻断核对。支持在 Bot 详情页用 Feature Packs（`v0.3.10+`）关掉 `L2b`/`L3-Eco` 不需要的 MCP/Skill，并关闭不用的 Mailbox 连接器（`v0.4.1+` 卸载 `mail_*` 工具）以节省上下文；`v0.4.2+` 优化了 ChatGPT 订阅档提示词缓存命中率并保留 `effort` 选项。
- **分时段自动换模排班**：通过 `Chief` 运维 Skill [`pal-ops-dsbot`](skills/pal-ops-dsbot/SKILL.md)（[`references/05-model-schedule.md`](skills/pal-ops-dsbot/references/05-model-schedule.md)）维护被 `.gitignore` 忽略的 `MODEL-SCHEDULE.local.md` 与 5 条每日定时任务（`v0.3.9+` 支持暂停/恢复，`v0.4.2` 修复桌面端定时任务入口并支持 DSH 0.2.2 一键开启），按 `08:00–12:00` / `12:00–14:00` / `14:00–18:00` / `18:00–23:00` / `23:00–次日08:00` 自动切换模型，错峰避开高峰与峰价。
- **`L3-Heavy` 与 `L3-Eco` 边界**：`L3-Heavy` 仍须 `L1` 书面预批 `Heavy-Approval`；`L3-Eco` 仅作执行层内部机械子步骤助手，严禁接收 `L2a`/`L1`/`L2b` 直接派单。
