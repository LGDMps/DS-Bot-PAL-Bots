# DS-Bot-PAL-Bots

将 **PAL（Personal Agent Layers `v0.3.0`）** 的可伸缩、可耦合分层协作协议落成 **DS-Bot（`v0.4.7+`，兼容 `v0.4.2+`）** 的角色指令模板、弹性 `.pal/` 工作区、初始化脚本与 `Chief` 运维 Skill（[`pal-ops-dsbot`](skills/pal-ops-dsbot/SKILL.md)）。

> 本仓库继承 [`personal-agent-layers`](../../framework/protocol/00-overview-and-invariants.md) 定义的 `v0.3.0` 协议内核与弹性 `.pal/` 布局规范；DS-Bot 平台机制映射与能力边界见 [`FRAMEWORK-BINDING.md`](FRAMEWORK-BINDING.md)。

---

## 一、角色体系与模板清单（`v0.3.0` 自底向上编号）

团队保持 DS-Bot 默认的 **`Chief` 为唯一 Main Bot**（负责建队、扩缩层、耦合解耦、按需新建专属 `L0` 与换模排班，不跑业务）；PAL 业务成员全部建为**普通公开 Bot**：

| 模板文件 | 层级 / 角色 | `workDir` | 适用拓扑 | 核心定位 |
|---|---|---|---|---|
| [`templates/instructions/pal-l3-portfolio.md`](templates/instructions/pal-l3-portfolio.md) | `L3` · 总管 | `<HQ_DIR>\.pal\L3` | 4 层组合架构 | 最高层 Personal Hub：不绑定具体项目、统筹工作与待办（可选 NextTodo）、向子架构 `L_top` 发 `mandate`、只读探查与隔离杂务 |
| [`templates/instructions/pal-l2-decision.md`](templates/instructions/pal-l2-decision.md) | `L2` · 决策 | `<REPO_DIR>\.pal\L2` | 3 层研发架构 | 维护章程与路线图、按 `Task-Mode`/`Review-Gate` 分级派单、`BLOCKED_NEEDS_UPPER` 裁决与**对人视图降噪** |
| [`templates/instructions/pal-l1-lead.md`](templates/instructions/pal-l1-lead.md) | `L1` · 主责 | `<REPO_DIR>\.pal\L1` | 2 层轻量架构 | 兼对上接口与方案主笔/调度/验收；最小闭环优先，按 `review_policy` 送审 `L1b` |
| [`templates/instructions/pal-l1-drafter.md`](templates/instructions/pal-l1-drafter.md) | `L1` · 主笔 | `<REPO_DIR>\.pal\L1` | 3 层研发架构 | 最小闭环优先、按 `Review-Gate` 免审直通或送审 `L1b`、定稿 `spec`、调度验收 `L0` 并归档 |
| [`templates/instructions/pal-l1b-reviewer.md`](templates/instructions/pal-l1b-reviewer.md) | `L1b` · 审校 | `<REPO_DIR>\.pal\L1b` | 2 层(可选)/3 层 | 仅挂载于 `L1`；**只减不加、严禁加码**（砍过度设计、加速最小闭环）；严禁读源码 |
| [`templates/instructions/pal-l0-worker.md`](templates/instructions/pal-l0-worker.md) | `L0` · 执行 | `<REPO_DIR>` | 通用 / 专属 `L0` | 双模接单：`MUTATING spec` 与 `READ_ONLY probe-spec`（仅查己方 `topology.md`、基线零增量）；可调 `L0-Eco` |
| [`templates/instructions/pal-l0-heavy.md`](templates/instructions/pal-l0-heavy.md) | `L0-Heavy` | `<REPO_DIR>` | 按需启用 | 承接须直接上级书面预批的高复杂度 `spec`；可下放机械子步骤给 `L0-Eco` |
| [`templates/instructions/pal-l0-eco.md`](templates/instructions/pal-l0-eco.md) | `L0-Eco` | `<REPO_DIR>` | 按需启用 | 执行层内部低成本本地组件；**只接受 `L0`/`L0-Heavy` 调用**，硬拒绝上层直派 |

> 不设常驻 Watch Dog Bot；违规约束通过 `Workspace` 写边界、角色红线与验收核查落实。

---

## 二、统一弹性 `.pal/` 工作区（跨平台共用标准）

脚本根据 `-Topology`（`2-layer` / `3-layer` / `4-layer-hq`）在 `<REPO_DIR>\.pal\` 只创建当前活跃层级目录：

```text
<REPO_DIR>\                     ← 业务代码仓（仅 L0 / L0-Heavy / L0-Eco 可写）
├── (业务源码...)
└── .pal\                       ← 统一 PAL 工作区（.git/info/exclude 排除，内部独立 git init）
    ├── .gitignore              ← 忽略 AGENT-LAYERS.local.md、MODEL-SCHEDULE.local.md、*.local.md
    ├── topology.md             ← 架构拓扑清单：Arch-ID、L_top、Active-Layers、L0-Mode、Review-Policy、Upstream
    ├── mounts.md               ← [仅 4-layer-hq] 子架构挂载登记表
    ├── AGENT-LAYERS.md         ← 模型配档推荐表（继承主仓基线 + effort 扩展）
    ├── templates\              ← 只读标准模板（9 类交接物 + direct-log + gpt-defense-review）
    ├── L<top>\                 ← 顶层决策区：charter.md / roadmap.md / direct-log.md / probes\ / tasks\
    ├── L1\                     ← 最底管理区（2 层时与 L<top> 合并）
    ├── L1b\                    ← [可选] 独立审校区：review-log.md / direct-log.md / rounds\
    └── L0\                     ← 执行与探查落盘区：direct-log.md / tasks\ / probes\
```

- **Mode A（默认）**：自动将 `/.pal/` 写入业务仓 `.git/info/exclude` 并在 `.pal/` 内部 `git init`。
- **Mode B（历史旧仓保护）**：检测到主仓已跟踪 `.pal/` 文件时跳过嵌套 `git init` 并仅排除 `/.pal/{L0,L1,L1b,L2,L3}`，绝不覆盖既有配置。

---

## 三、快速上手（4 步跑通）

### Step 1：按拓扑初始化项目 `.pal/` 工作区

```powershell
# 3 层研发架构（默认）
pwsh .\scripts\init-pal-archive.ps1 -ProjectPath "C:\path\to\ssr" -ProjectName "ssr" -Topology "3-layer"

# 2 层轻量架构（如文档/工具仓）
pwsh .\scripts\init-pal-archive.ps1 -ProjectPath "C:\path\to\pal" -ProjectName "pal" -Topology "2-layer" -ReviewPolicy "risk_gated"

# 4 层组合总管架构
pwsh .\scripts\init-pal-archive.ps1 -ProjectPath "C:\path\to\hq" -ProjectName "hq" -Topology "4-layer-hq"
```

### Step 2：让 `Chief` 挂载运维 Skill 并一键拉起团队

1. **挂载 `pal-ops-dsbot` Skill（一次性）**：按 [`skills/pal-ops-dsbot/SKILL.md`](skills/pal-ops-dsbot/SKILL.md) 末尾短指令让 `Chief` 注册并**仅挂载给自己**，在设置中设为 `Catalog`（按需加载）模式。
2. **拉起团队**：对 `Chief` 说「用 `pal-ops-dsbot` 为项目 `<PROJECT>` 建队」，按 [`references/01-bootstrap-team.md`](skills/pal-ops-dsbot/references/01-bootstrap-team.md) 传入拓扑、`<REPO_DIR>`、各层实例与模型即可自动创建。

### Step 3：在 DS-Bot 界面人工核对三项设置

1. **权限预设**：确认每个新建 Bot 的权限预设均为 **`Workspace`**（严禁给 `L0` 开 `Full access`）。
2. **模型与思考强度**：核对各 Bot 的模型和 `effort` 与预期一致。
3. **Feature Packs 与邮箱连接器精简（可选省上下文）**：按需将 `L1b`、`L0-Eco` 用不到的 MCP 服务或 Skill 设为 `Off` 或 `In catalog`，并关闭不用的 Mailbox 连接器。

### Step 4：向顶层 Bot（`<PROJECT>-L<top>`）下达首个任务

直接打开顶层 Bot（`L1` / `L2` / `L3`）私聊窗口下达任务；人类作为最高权限层也可随时直连任意层（承接层会自动归档至 `.pal\<layer>\direct-log.md`）。

---

## 四、DS-Bot 运行关键机制与避坑

1. **单 Bot 持久化模型**：`instructions` 永远注入系统提示词，不会被 Context Steward 改掉；**严禁把硬规程或模型表存进 `MEMORY.md`**。
2. **Call & Return 委派生命周期（`v0.4.0+`）**：上游调 `delegate_work` 发起 `#W…` 并等待；**下游绝对不能再调 `delegate_work` 或 `note_bot` 发回给上游**，直接输出最终回复自动关闭 `#W…` 并送回。阻塞请示走 `ask_back` / `answer_work`。
3. **多目录授权（`extra_dirs`，`v0.4.0+`）边界**：仅 API 执行层（`L0`/`L0-Heavy`，可选 `L0-Eco`）可按需挂载最多 8 个目录；**严禁**挂载给 `L3`/`L2`/`L1`/`L1b` 或跨架构 `child:L0`。
4. **只读外部目录禁切 `working_directory`**：`L3`/`L2`/`L1`/`L1b` 读外部文件直接传绝对路径，**严禁调用 `working_directory`**。
5. **云同步盘避坑**：`.pal/` 禁止做成指向云同步盘的 Junction / 符号链接。
6. **Local Agent 与原生 DSH 插件穿透**：非主力外部模型推荐通过 Local Agent（官方 CLI）接入，而 `L0-Standard` 优先用 DSH 原生高性价比执行模型以享用完整 DSH 插件生态。注意能力库自定义 MCP 不会透传给 Local Agent，跨底座工具须通过原生 DSH 插件（`ctx.dsBotPlugins` → `rt.teamTools` + `supportsPerBot: true`）接入。
7. **群聊适用边界**：3 层严谨研发架构**严禁**在群聊中跑 PAL 业务交接（仅点对点 `delegate_work`）；2 层轻量协作、调研或头脑风暴场景可按需启用 DS-Bot 群聊（`L1` 任群管理员 + `group_task` + `/goal`）。
8. **双层可视化控制面**：总管层（`L3`）可配合个人待办工具（如 NextTodo）管理日常与跨项目关键节点，具体项目层（`L2`/`L1`）可配合项目任务图谱插件（如 `dsh-task-dag`）同步 `roadmap.md` 五态依赖。

---

## 五、`Chief` 运维 Skill（[`skills/pal-ops-dsbot/`](skills/pal-ops-dsbot/SKILL.md)）

- 从零建队（`2-layer` / `3-layer` / `4-layer-hq`）：[`references/01-bootstrap-team.md`](skills/pal-ops-dsbot/references/01-bootstrap-team.md)
- 现有团队扩编：[`references/02-scale-team.md`](skills/pal-ops-dsbot/references/02-scale-team.md)
- 批量刷新 `instructions`：[`references/03-sync-instructions.md`](skills/pal-ops-dsbot/references/03-sync-instructions.md)
- 团队巡检 / 安全下线：[`references/04-retire-or-audit.md`](skills/pal-ops-dsbot/references/04-retire-or-audit.md)
- 分时段模型排班：[`references/05-model-schedule.md`](skills/pal-ops-dsbot/references/05-model-schedule.md)
- 分仓 / 本地存储挂载（`extra_dirs`）：[`references/06-extra-dirs.md`](skills/pal-ops-dsbot/references/06-extra-dirs.md)
- **纵向扩缩层、耦合/解耦与按需新建专属 `L0`**：[`references/07-scale-topology-and-mount.md`](skills/pal-ops-dsbot/references/07-scale-topology-and-mount.md)
- **存量 `v0.2.0` 团队无损迁移至 `v0.3.0`**：[`references/08-migrate-v0.2-to-v0.3.md`](skills/pal-ops-dsbot/references/08-migrate-v0.2-to-v0.3.md)
