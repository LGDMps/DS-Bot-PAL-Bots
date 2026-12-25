# DS-Bot-PAL-Bots 平台绑定说明 (`FRAMEWORK-BINDING.md`)

> **定位声明**：本文档依据 [PAL 抽象协议内核 `v0.3.0`](../../framework/protocol/00-overview-and-invariants.md)、[`.pal/` 弹性工作区规范](../../framework/protocol/07-project-archive-layout.md) 与 [架构耦合/分解规范](../../framework/protocol/08-composition-and-scaling.md) 编写，说明如何将 `PAL v0.3.0` 落到 **DS-Bot（`v0.4.7+`，兼容 `v0.4.2+`）** 平台上，并明确区分运行时硬拦截与角色软约定。

---

## 1. 平台机制映射

| PAL `v0.3.0` 协议机制 | DS-Bot 对应实现 | 说明 |
|---|---|---|
| **一层一个身份 & 弹性层级** | 按 `.pal\topology.md` 声明的活跃层建为独立普通公开 Bot（`L3` / `L2` / `L1` / `L1b` / `L0` / `L0-Heavy` / `L0-Eco`） | `Chief` 保留为唯一 Main Bot（管建队、扩缩层、耦合解耦、按需新建专属 `L0` 与换模排班，不跑业务）；各 Bot 拥有独立的 `instructions`、私聊 Session 链与 `bots/<id>/` 记忆目录 |
| **工作区与读写授权** | Bot 级 `workDir` + DSH `Workspace`（`workspace-write`）预设 + 可选 `extra_dirs`（最多 8 个） | DSH 原生 Bot 默认 `L3`→`.pal\L3`、`L2`→`.pal\L2`、`L1`→`.pal\L1`、`L1b`→`.pal\L1b`、`L0*`→`<REPO_DIR>`；**Local Agent CLI 管理层特化**：若 `L2`/`L1`/`L1b` 使用 Local Agent CLI 且因读取 `.pal\` 公共文件或合法交接契约频繁触发审批卡，可特化将其 `workDir` 设为 `<REPO_DIR>\.pal`（业务源码仍在沙箱之外，`.pal\` 内部各写各层与禁下钻由 `instructions` 硬红线及 `git -C .pal status` 约束）；单仓默认 `extra_dirs` 留空，跨架构 `child:L0` 绝不挂父仓 |
| **层间交接通道** | Call & Return 生命周期（`delegate_work` / `ask_back` / `answer_work` / `cancel_work` / `note_bot`，`coordination.sqlite` 账本） + `.pal\` 落盘文件 | 上游调 `delegate_work` 发起 `#W…` 并等待；下游落盘后直接以最终回复关闭 `#W…` 自动送回上游（阻塞请示走 `ask_back` / `answer_work`）；严禁群聊跑业务交接 |
| **`L0` 双模授权 & 专属 `L0`** | `L0` `instructions` 分流 `MUTATING spec` 与 `READ_ONLY probe-spec`；`Chief` 按需新建隔离专属 `L0` | `READ_ONLY probe-spec` 仅写 `.pal\L0\probes\` 且保证工作区相对基线零增量；无 `L1` 的顶层架构（如 `L3`）处理无关杂务可直管隔离的专属 `L0`（缺时联系 `Chief` 新建） |
| **各查各表与人类直连** | 父查己方 `.pal\mounts.md`、子仅查己方 `.pal\topology.md`；人类直连必写 `.pal\<layer>\direct-log.md` + `sync-notice` | 解耦先改子 `topology.md`（`Upstream: Human`）再标父 `mounts.md`（`UNMOUNTED`）；`child:L0` 无需也严禁跨仓读父仓 `mounts.md` |
| **模型配档与上下文保鲜** | 单 Bot 独立配置 `model` + `effort` + Context Steward 自动分段 + `/new-part` 手动清零 + `task_start` 后台任务 | 支持 `Chief` 5 时段自动换模排班；`L0-Eco` 仅接收 `L0`/`L0-Heavy` 子步骤委托 |
| **异构底座与插件生态** | 管理/审校/重型层可接入官方 CLI **Local Agent** 底座；`L0-Standard` 优先用 **DSH 原生高性价比执行模型** | `L0-Standard` 兼顾详细指令执行力与 DSH 丰富插件生态；`L1b` 在 DS-Bot 直接以高阶单 Bot 运行，无需强拆「低+高」两段式 |
| **跨底座扩展（原生插件穿透）** | DS-Bot 原生 DSH 插件（`ctx.dsBotPlugins` → `host.registerTool` 注入 `rt.teamTools` + `supportsPerBot: true`） | 能力库自定义 `stdio`/`http` MCP **不透传给 Local Agent**；跨底座免审批卡工具（如跨软件桥接、待办/图谱工具）须通过原生 DSH 插件注入 `rt.teamTools` |
| **群聊边界与可视化控制面** | 3 层研发禁走群聊；2 层轻量协作可选群聊（`L1` 管理员 + `group_task` + `/goal`）；`L3` 运营个人待办、`L2/L1` 运营项目图谱 | `L3`（Personal Hub）可配合 NextTodo 统筹跨项目节点与日常待办；`L2/L1` 可配合 `dsh-task-dag` 维护项目五态依赖路线图 |
| **人类拍板独立通知** | DS-Bot 原生交互卡片（`ask_user` 选项卡 / `show_view` 视图卡 / `request_secret` 安全卡） | 凡需人类决策/审批/凭据，严禁混入常规汇报长文，必须调用独立卡片单独通知并等待人类明确回应 |

---

## 2. 硬拦截 vs 软约定边界（对照 `06-conformance-matrix.md` 8 项清单）

| 规范边界 | 强制方式 | 说明 |
|---|---|---|
| **1. 身份与私聊会话隔离** | **硬拦截**（私聊）+ **软约定**（禁 `bot_recall`） | DS-Bot 中不同 Bot 的私聊记录互相不可见；公开 Bot 可主动调 `bot_recall` 只读其他公开 Bot 的 `MEMORY.md`，由 `instructions` 硬禁止（不可设为隐私 Bot，否则发消息/跨目录写入需审批且不支持 `extra_dirs`） |
| **2. 层级伸缩与各查各表校验** | **硬拦截**（工作区边界）+ **软约定**（规程校验） | `child:L0` 无父仓写权限且默认不挂父仓；跨架构请求前父查自己 `.pal\mounts.md`、子只查自己 `.pal\topology.md`（Fail-Closed `BLOCKED (UNMOUNTED_OR_MISMATCH)`） |
| **3. 业务源码只读 vs 可写** | **硬拦截**（`Workspace` 预设） | `L3`/`L2`/`L1`/`L1b` 的 `workDir` 均在 `.pal\`（子目录或 Local Agent 特化 `.pal\` 根）内且严禁挂 `extra_dirs`，在 `Workspace` 预设下物理无法修改业务源码；`.pal\` 内按层写边界与禁改 `.pal\templates\` 由 `workDir`（原生）或 `instructions` 硬红线 + `git -C .pal status`（Local Agent 特化）保障 |
| **4. `L1b` 与业务源码隔离** | **软约定**（规程 + 缺证退回） | DSH 的 `read` / `glob` / `grep` 不拦截外部绝对路径读取，靠 `L1b` `instructions` 严禁读取 `<REPO_DIR>` 源码并直接以 `BLOCKED_NEEDS_MORE` 退回 |
| **5. 人类直连留痕与 `sync-notice`** | **软约定**（`instructions` + 巡检核查） | DS-Bot 无会话结束写文件强制钩子，靠各层 `instructions` 强制落盘 `direct-log.md` 并按需发 `sync-notice`，配合 `Chief` 巡检核对 |
| **6. `L0` 不碰管理区 & 过程文档隔离** | **硬拦截**（`.git/info/exclude`）+ **软约定** | `.git/info/exclude` 排除 `.pal\`；`L0` 不碰 `.pal\{L3,L2,L1,L1b,templates}` 与 `topology.md` 靠 `instructions` 禁止并由派发层验收 `git -C .pal status` 核查 |
| **7. 审校、裁决上报与重型档闸门** | **软约定**（规程与接单硬门禁） | `L1` 按 `review_policy` 过闸门（`risk_gated` 下可凭 `L2` 在 `mandate` 中签署的 `MANDATE_EXEMPT` 直通），无独立上级 `L_top` 严禁自裁；`L1b` 严禁加码、只减不加；`L2` 以 `UPPER_ARBITRATED` 放行必上报人类；`L0-Heavy` 缺 `Heavy-Approval` 即拒单；`L0-Eco` 非 `L0`/`L0-Heavy` 调用即拒单 |
| **8. 公私边界与脱敏** | **硬拦截**（`.pal\.gitignore`）+ **软约定** | `AGENT-LAYERS.local.md`、`MODEL-SCHEDULE.local.md` 与 `*.local.md` 均由 `.pal\.gitignore` 排除 |

---

## 3. 已知能力缺口与泄漏面处置

1. **缺口一：DSH 文件工具不拦截跨目录只读、`extra_dirs` 无子目录拒绝列表**：`extra_dirs` 仅在 `Workspace` 模式下对 `write`/`edit`/`apply_patch` 自动放行额外根目录，**不自动放行 Shell 命令**，且不支持本地 Agent CLI Bot 与隐私 Bot；因此单仓默认将 `.pal/` 放在 `<REPO_DIR>` 内，严禁给 `L3`/`L2`/`L1`/`L1b` 或跨架构 `child:L0` 挂载非授权目录，靠 `instructions` 与验收核查兜底（后续可通过插件钩子 `ctx.on('tools/execute', ...)` 升级为运行时硬拦截）。
2. **缺口二：普通 Bot 可调 `update_bot` 或 `working_directory`**：所有角色 `instructions` 明令禁止自调 `update_bot` 与 `working_directory`；读取外部文件一律直接传绝对路径。
3. **缺口三：无 `Assignment` 自动一次性执行会话**：依赖 Context Steward 分段、`/new-part`（`v0.4.7+`）手动开干净新段与自包含交接物；不把硬规程或一次性任务状态放进会被自动整理的 `MEMORY.md`（`v0.4.2+` 的 `TURN_PAUSED_LOOP` / `TURN_PAUSED_SWITCH_LIMIT` 暂停守卫触发后先核查 PAL 熔断条件，勿盲目点 Continue）。
4. **缺口四：`.pal\` 不可做成指向网盘同步目录的 Junction / 符号链接**：DSH `realpath()` 穿透到 `<REPO_DIR>` 外部会导致 `Workspace` 沙箱拒绝 `L0` 写入 `.pal\L0\`。
5. **缺口五：Local Agent CLI 不继承 DS-Bot 能力库自定义 MCP、部分引擎不支持 `extra_dirs` 且严控 `cwd` 外读访问**：DS-Bot 给 Local Agent 注入的 `dsbot` loopback MCP 仅转发 `rt.teamTools` 与调度工具，不透传能力库（`state.capabilities`）中的自定义 MCP；且部分 Local Agent CLI 严格限制读取 `workDir` 之外路径并弹出阻塞审批卡。因此：① 跨底座免审批卡工具应封装为 **DS-Bot 原生 DSH 插件**（`ctx.dsBotPlugins` → `host.registerTool` 注入 `rt.teamTools` 并设 `supportsPerBot: true`）；② 管理层 Local Agent Bot 可采用 DS-Bot 特化方案，将 `workDir` 设为 `<REPO_DIR>\.pal` 消除 `.pal\` 内合法读弹窗，同时叠加「向上精炼 `briefing` 内联回传 + 硬红线严禁 `L2` 翻阅 `.pal\L1\` 与 `.pal\L0\tasks\`」，仍将业务源码物理挡在沙箱之外。

---

## 4. 启动与模型策略

- **模型选用与思考强度**：由人类或 `Chief` 按 Bot 显式绑定 `model` 与 `effort`，并在 `<REPO_DIR>\.pal\AGENT-LAYERS.md` 维护项目推荐表；各 Bot 启动时做非阻断核对。可用 Feature Packs（`v0.3.10+`）关掉 `L1b`/`L0-Eco` 不需要的 MCP/Skill，并关闭不用的 Mailbox 连接器（`v0.4.1+` 卸载 `mail_*` 工具）以节省上下文。
- **分时段自动换模排班**：通过 `Chief` 运维 Skill [`pal-ops-dsbot`](skills/pal-ops-dsbot/SKILL.md)（[`references/05-model-schedule.md`](skills/pal-ops-dsbot/references/05-model-schedule.md)）维护 `MODEL-SCHEDULE.local.md` 与 5 条每日定时任务自动换模。
- **`L0-Heavy` 与 `L0-Eco` 边界**：`L0-Heavy` 须直接上级（或 `Human`）书面预批 `Heavy-Approval`；`L0-Eco` 仅作执行层内部机械子步骤助手，严禁接收 `L3`/`L2`/`L1`/`L1b` 直接派单。
