# 给 `Chief` 的建队 Prompt：从零拉起 PAL 团队

> 使用方式：填写下方「项目预设变量」后，整段复制发给 DS-Bot 里的 **`Chief`**。
> 前置条件：请先在本机对业务仓执行 `scripts/init-pal-archive.ps1`，确保 `<REPO_DIR>\.pal\{L1,L2a,L2b,L3}` 已就绪。

---

```markdown
请为项目「<PROJECT>」搭建一套 DS-Bot PAL 分层协作团队，全部归入侧边栏分组「<PROJECT>-PAL」。

## 项目预设变量（请严格按此执行）
- **项目名称**：`<PROJECT>`
- **业务源码目录（`<REPO_DIR>`）**：`<填业务仓绝对路径>`
- **PAL 模板仓目录（`<TEMPLATE_DIR>`）**：`<填 DS-Bot-PAL-Bots 绝对路径>`
- **实例规模与模型配置**（如某项数量为 0 可跳过不建）：
  - `L1`（1 台）：`<PROJECT>-L1` ｜ 模型：`<旗舰模型>` ｜ effort：`<medium|high>`
  - `L2a`（`<N>` 台）：`<PROJECT>-L2a-001..00N` ｜ 模型：`<强推理模型>` ｜ effort：`<medium|high>`
  - `L2b`（1 台）：`<PROJECT>-L2b` ｜ 模型：`<高阶审校模型>` ｜ effort：`high`
  - `L3`（`<M>` 台）：`<PROJECT>-L3-001..00M` ｜ 模型：`<执行模型>` ｜ effort：`<low|medium>`
  - `L3-Heavy`（`<H>` 台）：`<PROJECT>-L3-Heavy-001..00H` ｜ 模型：`<重型执行模型>` ｜ effort：`<medium|high>`
  - `L3-Eco`（`<E>` 台）：`<PROJECT>-L3-Eco-001..00E` ｜ 模型：`<本地低成本模型>` ｜ effort：`<low|default>`

## 执行步骤
1. **预检（只读）**：
   - 检查 `<REPO_DIR>\.pal\L1`、`.pal\L2a`、`.pal\L2b`、`.pal\L3` 是否存在；若缺失请立即停下并提示我先运行 `init-pal-archive.ps1`。
   - 调用 `list_bot_models` 核对上述模型名均可用；调用 `list_bots` 确认团队内没有重名 Bot。
   - 读取 `<TEMPLATE_DIR>\templates\instructions\` 下的 6 份模板文件：
     `pal-l1-decision.md`、`pal-l2a-drafter.md`、`pal-l2b-reviewer.md`、`pal-l3-worker.md`、`pal-l3-heavy.md`、`pal-l3-eco.md`。
2. **渲染并创建全部普通 Bot**（不要将任何新建 Bot 设为 Main Bot，也不要把它们拉进群聊）：
   - 按本次实际创建的完整名册，替换模板中的所有占位符：
     `<PROJECT>`、`<BOT_NAME>`、`<REPO_DIR>`、`<L1_BOT>`、`<L2A_BOTS>`、`<L2B_BOT>`、`<L3_BOTS>`、`<L3_HEAVY_BOTS>`（无则填「无」）、`<L3_ECO_BOTS>`（无则填「无」）。
   - 调用 `create_bot` 逐个创建：
     - `L1`：`role` = `决策`，`work_dir` = `<REPO_DIR>\.pal\L1`
     - `L2a`：`role` = `主笔`，`work_dir` = `<REPO_DIR>\.pal\L2a`
     - `L2b`：`role` = `审校`，`work_dir` = `<REPO_DIR>\.pal\L2b`
     - `L3` / `L3-Heavy` / `L3-Eco`：`role` = `执行`，`work_dir` = `<REPO_DIR>`
     - 全部传入 `section` = `<PROJECT>-PAL` 以及对应的 `model`、`effort` 和渲染后的 `instructions`（`create_bot` 不含 `extra_dirs` 参数；单仓 PAL 默认不额外挂载 `extra_dirs`，仅当明确需要让纯 API Bot 跨仓写入时再在创建后调用 `update_bot(..., extra_dirs: [...])`）。
3. **收尾汇报**：
   - 输出建好的完整名册表（名称、role、model、effort、workDir、section）。
   - 提醒我手动进入每个新建 Bot 的详情页确认权限预设为 **`Workspace`**（严禁 `Full access`），并可按需通过 Feature Packs（v0.3.10+）关闭 `L2b`/`L3-Eco` 用不到的 MCP/Skill 以节省上下文。
```
