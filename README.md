# DS-Bot-PAL-Bots

将 **PAL（Personal Agent Layers v0.2.0）** 的分层协作协议落成 **DS-Bot（v0.4.2+）** 的角色指令模板、项目侧标准 `.pal/` 工作区、初始化脚本与 `Chief` 运维 Skill（[`pal-ops-dsbot`](skills/pal-ops-dsbot/SKILL.md)）。

> 本仓库继承 [`personal-agent-layers`](../../framework/protocol/07-project-archive-layout.md) 定义的通用项目侧 `.pal/` 工作区规范；DS-Bot 平台机制映射与能力边界见 [`FRAMEWORK-BINDING.md`](FRAMEWORK-BINDING.md)。

---

## 一、角色体系与模板清单

团队保持 DS-Bot 默认的 **`Chief` 为唯一 Main Bot**（仅负责建队、换模排班、变更与紧急叫停，不参与业务流转）；PAL 业务成员全部建为**普通公开 Bot**：

| 模板文件 | 层级 / 角色 | `workDir` | 权限预设 | 核心定位 |
|---|---|---|---|---|
| [`templates/instructions/pal-l1-decision.md`](templates/instructions/pal-l1-decision.md) | `L1` · 决策 | `<REPO_DIR>\.pal\L1` | `Workspace` | 人类唯一日常主接口；维护章程与路线图、下发 `mandate`、审批 `Heavy`、内裁与归档简报 |
| [`templates/instructions/pal-l2a-drafter.md`](templates/instructions/pal-l2a-drafter.md) | `L2a` · 主笔 | `<REPO_DIR>\.pal\L2a` | `Workspace` | 只读调研业务仓、起草草案、送审 `L2b`、定稿 `spec`、调度并验收 `L3`/`L3-Heavy`、归档长文 |
| [`templates/instructions/pal-l2b-reviewer.md`](templates/instructions/pal-l2b-reviewer.md) | `L2b` · 审校 | `<REPO_DIR>\.pal\L2b` | `Workspace` | 独立审校 `L2a` 的自包含送审包；严禁读业务源码补证，严禁写 `spec` 或验收 `L3` |
| [`templates/instructions/pal-l3-worker.md`](templates/instructions/pal-l3-worker.md) | `L3` · 执行 | `<REPO_DIR>` | `Workspace` | 按 `spec` 白名单施工、跑真实命令验证、写报告到 `.pal\L3\`；可按授权调用 `L3-Eco` |
| [`templates/instructions/pal-l3-heavy.md`](templates/instructions/pal-l3-heavy.md) | `L3-Heavy` · 执行 | `<REPO_DIR>` | `Workspace` | 承接须 `L1` 书面预批的高复杂度 `spec`；可下放机械子步骤给 `L3-Eco` 并承担总责 |
| [`templates/instructions/pal-l3-eco.md`](templates/instructions/pal-l3-eco.md) | `L3-Eco` · 执行 | `<REPO_DIR>` | `Workspace` | 执行层内部低成本本地组件；**只接受 `L3`/`L3-Heavy` 调用**，硬拒绝 `L2a`/`L1`/`L2b` 直派 |

> 不设常驻 Watch Dog Bot；违规约束通过 `Workspace` 写边界、角色红线与 `L2a` 验收核查（`.pal/` 改动检查 + 源码 `git diff` 白名单核对）落实。

---

## 二、统一项目侧 `.pal/` 工作区（跨平台共用标准）

无论团队运行在 `DS-Bot`、`Tobs` 还是其他 Bot 产品上，均在 `<REPO_DIR>\.pal\` 维护同一套标准工作区：

```text
<REPO_DIR>\                     ← 业务代码仓（仅 L3 / L3-Heavy / L3-Eco 可写）
├── (业务源码...)
└── .pal\                       ← 统一项目级 PAL 工作区（.git/info/exclude 排除，内部独立 git init）
    ├── .gitignore              ← 忽略 AGENT-LAYERS.local.md、MODEL-SCHEDULE.local.md、*.local.md
    ├── AGENT-LAYERS.md         ← 项目模型配档推荐表
    ├── templates\              ← 只读标准模板与审校指南（7 类交接物模板 + gpt-defense-review.md）
    ├── L1\                     ← L1 专属写区：charter.md / roadmap.md / tasks\<TASK-ID>\
    ├── L2a\                    ← L2a 专属写区：_dispatch-<Bot>.md / tasks\<TASK-ID>\
    ├── L2b\                    ← L2b 专属写区：review-log.md / rounds\<TASK-ID>-round-<n>.md
    └── L3\                     ← L3 / L3-Heavy 专属报告写区：tasks\<TASK-ID>\<slice>-attempt-<n>-report.md
```

- **默认模式（Mode A）**：脚本自动将 `/.pal/` 写入业务仓 `.git/info/exclude` 并在 `.pal/` 内部 `git init`，业务仓完全纯净。
- **历史旧仓保护（Mode B）**：若检测到业务仓曾提交过 `.pal/` 文件，脚本自动跳过嵌套 `git init` 并仅排除 `/.pal/{L1,L2a,L2b,L3}`，绝不覆盖既有 `AGENT-LAYERS.md` 与 `.gitignore`。

---

## 三、快速上手（4 步跑通）

### Step 1：初始化项目 `.pal/` 工作区

```powershell
pwsh .\scripts\init-pal-archive.ps1 -ProjectPath "C:\path\to\your-repo" -ProjectName "<PROJECT>"
```

### Step 2：让 `Chief` 挂载运维 Skill 并一键拉起团队

1. **挂载 `pal-ops-dsbot` Skill（一次性）**：按 [`skills/pal-ops-dsbot/SKILL.md`](skills/pal-ops-dsbot/SKILL.md) 末尾的一次性短指令让 `Chief` 注册并**仅挂载给自己**，并在设置中设为 `Catalog`（按需加载）模式（`SKILL.md` 声明了 `disable-model-invocation: true`，平时不占上下文）。
2. **拉起团队**：对 `Chief` 说「用 `pal-ops-dsbot` 为项目 `<PROJECT>` 建队」，按 [`references/01-bootstrap-team.md`](skills/pal-ops-dsbot/references/01-bootstrap-team.md) 填入变量（`<PROJECT>`、`<REPO_DIR>`、可选 `<EXTRA_REPO_DIRS>`、`<TEMPLATE_DIR>`、各层实例数与模型）即可自动创建。

### Step 3：在 DS-Bot 界面人工核对三项设置

1. **权限预设**：进入每个新建 Bot 的详情页，确认权限预设为 **`Workspace`**（严禁给 `L3` 开 `Full access`）。
2. **模型与思考强度**：核对各 Bot 的模型和 `effort` 与预期一致。
3. **Feature Packs 与邮箱连接器精简（v0.3.10+ / v0.4.1+，可选省上下文）**：按需将 `L2b`、`L3-Eco` 用不到的 MCP 服务或 Skill 设为 `Off` 或 `In catalog`（按需加载），并关闭不用的 Mailbox 连接器以卸载 `mail_*` 工具。

### Step 4：向 `<PROJECT>-L1` 下达首个任务

直接打开 `<PROJECT>-L1` 的私聊窗口，给出目标与验收标准明确的小任务即可开始流转。

---

## 四、DS-Bot 运行关键机制与避坑

1. **单 Bot 持久化模型**：`instructions` 永远注入系统提示词，不会被 Context Steward 分段压缩或记忆整理改掉；`MEMORY.md` 会被自动整理改写合并，**严禁把硬规程或模型表存进 `MEMORY.md`**（记忆工具为 `bot_remember` / `bot_forget` / `bot_recall`）。
2. **Call & Return 委派生命周期（`v0.4.0+`）**：上游通过 `delegate_work` 发起带 `#W…` 编号的委派并等待；**下游绝对不能再调 `delegate_work` 或 `note_bot` 发回给上游**，直接把结果作为本轮最终回复输出即可自动关闭 `#W…` 并送回。仅当 `L2a` 需在途中申请 `L1` 预批等阻塞性裁决时，使用 `ask_back` / `answer_work` 暂停与恢复。
3. **多目录授权（`extra_dirs`，`v0.4.0+`）边界**：每个公开 API Bot 可通过 `update_bot` 或设置页额外挂载最多 8 个可写目录（在 `Workspace` 模式下自动批准 `write`/`edit`/`apply_patch`），**但** Shell 命令仍需审批、本地 Agent CLI Bot 与隐私 Bot 不支持 `extra_dirs`，且无「排除子目录」能力——因此单仓 PAL 默认保持 `.pal/` 在 `<REPO_DIR>` 内且 `extra_dirs` 留空；仅跨仓协作或纯 API `L3` 挂外置归档时按需配置 `extra_dirs`。
4. **只读外部目录禁切 `working_directory`**：`L1`/`L2a`/`L2b` 读业务源码或 `.pal\templates\` 时直接向 `read`/`glob`/`grep` 传绝对路径，**严禁调用 `working_directory`**（即便配置了 `extra_dirs` 也一样）。
5. **云同步盘避坑**：DS-Bot 运行时数据目录必须留在本地非同步盘；**`.pal/` 目录禁止做成指向云同步盘的 Junction / 符号链接**（DSH `realpath()` 穿透到 `<REPO_DIR>` 之外会拒写 `.pal\L3\`）。

---

## 五、`Chief` 运维 Skill（[`skills/pal-ops-dsbot/`](skills/pal-ops-dsbot/SKILL.md)）

所有原 `Chief` 长 Prompt 已整合为渐进式披露 Skill **`pal-ops-dsbot`**（含 `disable-model-invocation: true`，平时不占上下文），按需读取对应子手册：

- 首次建队：[`references/01-bootstrap-team.md`](skills/pal-ops-dsbot/references/01-bootstrap-team.md)
- 扩容加人：[`references/02-scale-team.md`](skills/pal-ops-dsbot/references/02-scale-team.md)
- 批量刷新 `instructions`：[`references/03-sync-instructions.md`](skills/pal-ops-dsbot/references/03-sync-instructions.md)
- 团队巡检 / 安全下线：[`references/04-retire-or-audit.md`](skills/pal-ops-dsbot/references/04-retire-or-audit.md)
- **分时段模型排班**：[`references/05-model-schedule.md`](skills/pal-ops-dsbot/references/05-model-schedule.md)（按每天 5 个时段自动切换各 Bot 模型，错峰避开高峰与峰价）
- **分仓 / 本地存储挂载（`extra_dirs`）**：[`references/06-extra-dirs.md`](skills/pal-ops-dsbot/references/06-extra-dirs.md)（云端主仓与本地实验数据仓/跨机器仓分离时，为 `L3` 层批量追加/调整 `extra_dirs` 写权限并同步 `L2a` 只读路径感知）
