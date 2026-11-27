# 给 `Chief` 的运维 Prompt：团队状态巡检 / 安全下线冗余实例

> 使用方式：按需选用下面的 **场景 A（只读巡检）** 或 **场景 B（安全缩编）** 发给 **`Chief`**。

---

## 场景 A：团队与 `.pal/` 档案只读巡检

```markdown
请对项目「<PROJECT>」的 PAL 团队做一次只读健康巡检（不要修改任何文件或 Bot 配置）：
1. 调用 `list_bots`，列出「<PROJECT>」全部 PAL Bot 的当前状态（空闲 / 运行中 / 卡死）、模型、思考强度、`workDir` 与 `extraDirs`，检查是否存在异常路径或配置漂移。
2. 只读检查 `<REPO_DIR>\.pal\` 目录：
   - 核对 `.pal\L1\roadmap.md` 中处于 `doing` 状态的任务，对比 `.pal\L2a\tasks\`、`.pal\L2b\rounds\`、`.pal\L3\tasks\` 是否存在孤儿半成品或长期停滞任务；
   - 运行只读命令 `git -C "<REPO_DIR>\.pal" status --porcelain`（若为独立档案仓）与 `git -C "<REPO_DIR>" status --porcelain`，检查是否有未归档改动或越界文件。
3. 输出一份简洁体检报告（异常项 + 建议动作）。
```

---

## 场景 B：安全下线冗余 Bot 实例

```markdown
我准备从项目「<PROJECT>」的 PAL 团队中下线以下 Bot：`<要下线的 Bot 名称列表>`。

请按以下安全顺序处理：
1. 调用 `list_bots` 检查目标 Bot 当前必须处于 `idle` 状态，并提醒我确认 `.pal\` 中没有该 Bot 正在承办的在途任务；若仍在运行中，先停下来告诉我，不要直接动手。
2. 确认安全后，从名册中剔除目标 Bot，使用 `update_bot` **仅更新**其余受影响 Bot 的 `instructions`（同步移除对已下线 Bot 的引用，不动模型/目录/权限）。
3. 完成后汇报已更新名册的 Bot 清单，并提醒我可在 DS-Bot 界面中手动删除已下线的 Bot（删除前确认无未留痕记忆）。
```
