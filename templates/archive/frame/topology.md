# PAL 架构拓扑清单 (`topology.md`)

> **归属**：本 PAL 架构的 `L_top` 维护（其余层只读；跨架构校验时子架构仅查自身本文件）。
> **作用**：声明本 PAL 架构的层级深度、活跃角色、`L0` 授权模式、独立审校政策与上游绑定。

---

- **Protocol-Version**：`v0.3.0`
- **Arch-ID**：`<ARCH_ID>`
- **Project-Name**：`<PROJECT_NAME>`
- **L_top**：`<L_TOP>` <!-- L1 (2层) | L2 (3层) | L3 (4层组合) -->
- **Active-Layers**：`<ACTIVE_LAYERS>` <!-- 如 L0, L1, L1b, L2 -->
- **L0-Mode**：`<L0_MODE>` <!-- MUTATING_AND_PROBE | READ_ONLY_ONLY -->
- **Review-Policy**：`<REVIEW_POLICY>` <!-- mandatory | risk_gated | none -->
- **Upstream**：`<UPSTREAM>` <!-- 独立运行填 Human；耦合挂载填 <parent_arch_id>:<Lm> -->
- **Target-Workspace**：`<TARGET_WORKSPACE>`
- **Mounts-Manifest**：`<MOUNTS_MANIFEST>` <!-- NONE 或 .pal/mounts.md -->
- **Updated-At**：`<YYYY-MM-DD>`
