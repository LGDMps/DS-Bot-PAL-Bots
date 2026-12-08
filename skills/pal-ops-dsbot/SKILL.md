---
name: pal-ops-dsbot
description: DS-Bot Chief 运维 Skill：按 PAL v0.3.0 协议执行弹性建队、扩编、刷新 instructions、巡检下线、5 时段模型排班、分仓 extra_dirs、架构扩缩/耦合解耦/专属 L0 按需创建及 v0.2→v0.3 迁移。仅由用户或合法高层显式触发。
disable-model-invocation: true
---

# `pal-ops-dsbot` — DS-Bot `Chief` 团队运维指南（PAL v0.3.0）

本 Skill 专供 **DS-Bot 唯一 Main Bot（`Chief`）** 按 **PAL `v0.3.0`** 协议管理各 PAL 架构使用；**严禁挂载给任何业务层 Bot（`L3`、`L2`、`L1`、`L1b`、`L0`、`L0-Heavy`、`L0-Eco`）**。

## 1. 按需路由表（渐进式披露）

收到人类或合法高层请求后，**只读取与当前意图匹配的 1 份参考文档**，若缺少必要参数先一次性补齐，不要一次加载全部文档：

| 运维意图 | 读取参考文档 | 适用场景 |
|---|---|---|
| 从零新建团队 | [`references/01-bootstrap-team.md`](references/01-bootstrap-team.md) | 按 `2-layer` / `3-layer` / `4-layer-hq` 拉起 `L3 / L2 / L1 / L1b / L0 / L0-Heavy / L0-Eco` 团队 |
| 现有团队扩编 | [`references/02-scale-team.md`](references/02-scale-team.md) | 向已有 PAL 架构新增同级实例并增量刷新关联名册 |
| 批量刷新指令 | [`references/03-sync-instructions.md`](references/03-sync-instructions.md) | `templates/instructions/*.md` 更新后，不动模型/目录/记忆全员刷新 `instructions` |
| 巡检 / 下线实例 | [`references/04-retire-or-audit.md`](references/04-retire-or-audit.md) | 只读健康巡检（含 `topology.md`、`mounts.md`、`direct-log.md` 与 `extraDirs` 核查），或安全下线 |
| 5 时段模型排班 | [`references/05-model-schedule.md`](references/05-model-schedule.md) | 按每天 5 个时段生成排班表、落盘 `MODEL-SCHEDULE.local.md` 并建每日定时换模任务 |
| 分仓 / 本地存储授权 | [`references/06-extra-dirs.md`](references/06-extra-dirs.md) | 为云端主仓与本地实验数据仓/跨机器仓分离的项目，给执行层增删 `extra_dirs` |
| 扩缩层 / 耦合解耦 / 专属 `L0` | [`references/07-scale-topology-and-mount.md`](references/07-scale-topology-and-mount.md) | `2层 ↔ 3层` 纵向扩缩、父子架构耦合/解耦（Fail-Closed）、响应高层按需新建隔离专属 `L0` |
| `v0.2.0` → `v0.3.0` 迁移 | [`references/08-migrate-v0.2-to-v0.3.md`](references/08-migrate-v0.2-to-v0.3.md) | 存量 `v0.2.0` DS-Bot 团队（`L1/L2a/L2b/L3`）无损升级至 `v0.3.0`（`L2/L1/L1b/L0`） |

## 2. 共有红线与 DS-Bot `v0.4.2+` 运维要点

1. **不动未授权字段**：执行扩编、刷新 `instructions` 或定时换模时，严禁改动无关字段（如 `name`、`role`、`work_dir`、`extra_dirs`、`section` 或 Bot 记忆）。
2. **`extra_dirs` 隔离铁律**：仅挂载给 API 模型的执行层（`L0` / `L0-Heavy`，可选 `L0-Eco`），**严禁挂载给 `L3`、`L2`、`L1`、`L1b`**；本地 Agent CLI Bot 与隐私 Bot 不支持 `extra_dirs`，需自动跳过并列出。
3. **DS-Bot `v0.4.2+` 实操提示**：
   - **Feature Packs 与邮箱连接器精简**：建议提示用户在界面将 `L1b`、`L0-Eco` 用不到的 MCP/Skill 设为 `Off` 或 `Catalog`（按需 `use_pack`），并关闭不用的 Mailbox 连接器以卸载 `mail_*` 工具、节省上下文。
   - **定时任务与订阅档位**：`v0.4.2` 修复了桌面端定时任务入口并支持 ChatGPT 订阅档 `effort` 保留与提示词缓存优化，`05-model-schedule.md` 可直接稳定切换与一键暂停/恢复。
   - **失控循环暂停守卫**：`v0.4.2` 新增工具死循环/重复重试自动可见暂停；若执行层触发暂停，先核查是否已命中 PAL 熔断条件，勿盲目继续。

## 3. 一次性安装到 DS-Bot `Chief`（`Catalog` 按需模式）

将以下短指令发给 DS-Bot 里的 **`Chief`**（把 `<DS_BOT_PAL_DIR>` 替换为本仓本地绝对路径）：

> 请读取 `<DS_BOT_PAL_DIR>\skills\pal-ops-dsbot\SKILL.md`，调用 `save_capability` 注册一条共享 Skill（`kind: "skill"`、`name: "pal-ops-dsbot"`，内容使用该 `SKILL.md` 并保留本地 `<DS_BOT_PAL_DIR>\skills\pal-ops-dsbot\references\` 路径指引），然后调用 `attach_capability` **仅挂载给你自己（`Chief`）**；最后提醒我在 **Settings → Tools → Capabilities** 中将 `pal-ops-dsbot` 设为 **`Catalog`**（按需加载）模式。
