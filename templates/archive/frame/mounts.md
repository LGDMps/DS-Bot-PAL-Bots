# 子架构挂载登记表 (`mounts.md`)

> **归属**：仅存在于耦合了子架构的父/组合架构（由父架构 `L_top` 维护）。
> **约束**：每条有效挂载必须满足 `level(Parent_Caller) > level(Child_L_top)`；不得将子架构 `.pal/` 合并或软链进父仓。采用各查各表校验：父架构发起跨架构请求前查本表为 `ACTIVE`，子架构受理前仅查自己 `.pal\topology.md` 的 `Upstream`（严禁 `child:L0` 跨仓读父仓本表）；解耦时须先改子架构 `Upstream` 为 `Human`，再将本表状态改为 `UNMOUNTED`。

---

| Child-Arch-ID | Child `L_top` | 挂载状态 (`ACTIVE`/`UNMOUNTED`) | 管辖范围摘要 | 变更主入口 | 只读 `L0` 探查权限 | 子架构 `.pal/` 指针 | 最后更新 |
|---|---|---|---|---|---|---|---|
| `<child-id>` | `L2` | `ACTIVE` | `<业务域或仓库范围>` | `<child-id>:L2` (`mandate`) | 允许父架构 `L3` 直调 `probe-spec` | `<path/to/child/.pal>` | `<YYYY-MM-DD>` |
