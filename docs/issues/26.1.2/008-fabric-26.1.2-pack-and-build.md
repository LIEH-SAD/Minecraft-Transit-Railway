# 008 fabric 子工程仍是 1.21.1，未加 26.1.2 pack.mcmeta

- **归属**：构建/资源
- **优先级**：P2（26.1.2 fabric 平台尚未开跑）
- **状态**：待办（本次任务只验证了 NeoForge/gradle262）

## 现状

- 仓库根 `gradle.properties` 仍是 `minecraftVersion=1.21.1`；`fabric/`、`forge/` 子工程是 1.21.1 构建。
- `fabric/src/main/resources` 目前**没有** `pack.mcmeta`（fabric 通常也不需要），所以本次没有按 26.1.2
  新 schema 新增，避免影响现有 1.21.1 fabric 构建。
- `gradle262` 独立工程已经用 26.1.2 新 schema（`min_format [84,0]` / `max_format [101,1]`）验证通过。

## 待办

1. 把 fabric 子工程升级到 26.1.2（mappings/loader/fabric-api 版本、Java 25、root gradle 版本）。
2. 那时再给 `fabric/src/main/resources` 增加同一份 26.1.2 `pack.mcmeta`，并与 `neoforge` 的保持一致。
3. fabric 侧的映射 jar 已存在：`build/release/Minecraft-Mappings-fabric-26.1.2-0.0.1.jar`（fabric26 目标）。
4. 验证：`runClient` 到主菜单、资源包加载无 pack 格式警告、`items/*.json` 生效。

## 证据

- `D:\Minecraft-Mappings\build\release\`：fabric/neoforge 26.1.2 映射 jar 均已产出（fabric 718197 B）。
- 本分支 neoforge 侧资源迁移已全部完成，可直接复用 `gradle262/tools/migrate-resources-26.1.2.ps1`。
