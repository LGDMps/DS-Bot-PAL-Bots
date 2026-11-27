# DS-Bot-PAL-Bots 平台绑定说明 (`FRAMEWORK-BINDING.md`)

> **定位声明**：本文档依据 [PAL 抽象协议内核 v0.2.0](../personal-agent-layers/framework/protocol/00-overview-and-invariants.md) 与 [项目侧标准 `.pal/` 工作区规范](../personal-agent-layers/framework/protocol/07-project-archive-layout.md) 编写，说明如何将 PAL 规范落到 **DS-Bot（v0.3.x）** 平台上，并明确区分运行时硬拦截与角色软约定。

---

## 1. 平台机制映射

| PAL 协议机制 | DS-Bot 对应实现 | 说明 |
|---|---|---|
| **一层一个身份** | 每个层级实例建为独立普通公开 Bot（`<PROJECT>-L1` / `-L2a-*` / `-L2b` / `-L3-*` / `-L3-Heavy-*` / `-L3-Eco-*`） | `Chief` 保留为唯一 Main Bot（仅管建队、换模排班与变更，不跑业务）；各 Bot 拥有独立的 `instructions`、私聊 Session 链与 `bots/<id>/` 记忆目录 |
| **工作区与读写授权** | Bot 级 `workDir` + DSH `Workspace`（`workspace-write`）权限预设 | `L1`→`.pal\L1`、`L2a`→`.pal\L2a`、`L2b`→`.pal\L2b`、`L3`/`L3-Heavy`/`L3-Eco`→`<REPO_DIR>`；DSH 不限制传入绝对路径的只读 |
| **层间交接通道** | `message_bot` 嵌套调用树 + `.pal\` 落盘文件 | 上游调用 `message_bot` 派发并等待；下游完成工作后将报告落盘，并把回执作为本轮最终回复输出，由 DS-Bot 自动送回上游；严禁在群聊中跑 PAL 业务交接 |
| **档案归属与模板集中** | `<REPO_DIR>\.pal\{AGENT-LAYERS.md, templates, L1, L2a, L2b, L3}` + `.git/info/exclude` 排除 | `templates\` 集中存放只读交接模板与 `gpt-defense-review.md`；`L3` 仅写 `.pal\L3\tasks\`；`L2a` 归档永久长文至 `.pal\L2a\tasks\`；`L1` 归档任务书与简报至 `.pal\L1\` |
| **模型配档与思考强度** | 单 Bot 独立配置 `model` + `effort`（支持 `Chief` 分时段自动换模排班） | 直接满足 `L1`/`L2a`/`L2b`/`L3`/`L3-Heavy` 的异构配档需求；`L3-Eco` 作为独立低成本本地组件 Bot，仅接收 `L3`/`L3-Heavy` 的子步骤委托 |
| **上下文保鲜与长对话** | Context Steward 自动 Checkpoint / Session Switch + `chat-index.sqlite` | 无 Tobs `Assignment` 物理清零机制，依赖 Steward 在分段点切新 Session，并通过规程要求每单严格以 `.pal\` 落盘交接物为准 |

---

## 2. 硬拦截 vs 软约定边界（对照 `06-conformance-matrix.md`）

| 规范边界 | 强制方式 | 说明 |
|---|---|---|
| **1. 身份与私聊会话隔离** | **硬拦截**（私聊）+ **软约定**（禁 `recall`） | DS-Bot 中不同 Bot 的私聊记录互相不可见；公开 Bot 可主动调 `recall` 只读其他公开 Bot 的 `MEMORY.md`，由 `instructions` 硬禁止（不可设为「隐私 Bot」，否则无法接收 `message_bot`） |
| **2. 层间交接通道（禁止人传话）** | **硬拦截**（调用树方向） | `message_bot` 原生自动路由与回传；下游禁止再对正在等待的上游调用 `message_bot`（DS-Bot 会拦截环路并报错），必须靠最终回复自动返回 |
| **3. 业务源码只读 vs 可写** | **硬拦截**（`Workspace` 预设） | `L1`、`L2a`、`L2b` 的 `workDir` 均在 `.pal\` 子目录内，在 `Workspace` 预设下物理无法修改业务源码或 `.pal\templates\` |
| **4. `L2b` 与业务源码隔离** | **软约定**（规程 + 缺证退回） | DSH 的 `read` / `glob` / `grep` 不拦截外部绝对路径读取，靠 `L2b` `instructions` 严禁读取 `<REPO_DIR>` 源码并退回缺证 |
| **5. `L3` 不碰 `.pal\{L1,L2a,L2b,templates}`** | **软约定**（规程 + `L2a` 验收检查） | 因 `L3` 的 `workDir` 为 `<REPO_DIR>`，技术上可写入 `.pal\`；靠 `L3` `instructions` 禁止并限制只写 `.pal\L3\`，由 `L2a` 验收时用 `git -C .pal status` 核查 |
| **6. 过程文档与业务源码树分离** | **硬拦截**（`.git/info/exclude`）+ **软约定** | `.git/info/exclude` 在本地 Git 层排除 `.pal\`；`L2a` 验收检查业务仓 `git status` 仅含 `spec` 白名单文件 |
| **7. 审校、重型档与 Eco 闸门** | **软约定**（规程与接单硬门禁） | `L2a` 未获 `APPROVED` 不定稿 `spec`；`L3-Heavy` 缺 `Heavy-Approval` 即拒单；`L3-Eco` 校验调用方非 `L3`/`L3-Heavy` 即拒单 |

---

## 3. 已知能力缺口与泄漏面处置

1. **缺口一：DSH 文件工具不拦截跨目录只读 & `L3` 可写 `.pal\` 子目录**：当前靠 `instructions` 红线与 `L2a` 验收检查兜底；后续可在 DSH 旁挂轻量插件通过 `ctx.on('tools/execute', ...)` 按 Bot 名称升级为运行时硬拦截（不修改 DS-Bot 源码）。
2. **缺口二：普通 Bot 可调 `update_bot` 或 `working_directory`**：所有角色 `instructions` 明令禁止自调 `update_bot` 与 `working_directory`；读取外部文件一律直接传绝对路径。
3. **缺口三：无 `Assignment` 物理清零工作会话**：依赖 Context Steward 分段与自包含交接物；不把硬规程或一次性任务状态放进会被自动整理的 `MEMORY.md`。
4. **缺口四：`.pal\` 不可做成指向网盘同步目录的 Junction / 符号链接**：DSH `realpath()` 穿透到 `<REPO_DIR>` 外部会导致 `Workspace` 沙箱拒绝 `L3` 写入 `.pal\L3\`；同步须走独立 Git remote 或离线单向备份。

---

## 4. 启动与模型策略

- **模型选用与思考强度**：由人类或 `Chief` 按 Bot 显式绑定 `model` 与 `effort`，并在 `<REPO_DIR>\.pal\AGENT-LAYERS.md` 维护项目推荐表；各 Bot 启动时做非阻断核对。
- **分时段自动换模排班**：通过 [`prompts/05-chief-model-schedule.md`](prompts/05-chief-model-schedule.md) 由 `Chief` 维护被 `.gitignore` 忽略的 `MODEL-SCHEDULE.local.md` 与 5 条每日定时任务，按 `08:00–12:00` / `12:00–14:00` / `14:00–18:00` / `18:00–23:00` / `23:00–次日08:00` 自动切换模型，错峰避开高峰与峰价。
- **`L3-Heavy` 与 `L3-Eco` 边界**：`L3-Heavy` 仍须 `L1` 书面预批 `Heavy-Approval`；`L3-Eco` 仅作执行层内部机械子步骤助手，严禁接收 `L2a`/`L1`/`L2b` 直接派单。
