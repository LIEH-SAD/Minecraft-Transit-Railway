# 010 下一步计划 / 验收清单

- **归属**：MTR 26.1.2 移植
- **状态**：进行中（资源与 dev 启动基线已完成）

## 已完成基线（2026-12-06）

- [x] `gradle262` 对 26.1.2 映射 jar `compileJava` 0 错误。
- [x] 资源/数据包 26.1.2 迁移：pack.mcmeta 新 schema、`JAVA_25` mixins、neoforge.mods.toml/AT、
      data 目录单数化、308 recipes 转 schema、288 个 `items/*.json`、生成资源补齐（font/lang/custom
      resources/loot_table）。
- [x] dev 运行层：映射类进 game content 加载器（修复 VerifyError）、occlusionculling 运行时依赖、
      quick-play + RCON 自动化验证链。
- [x] `runClient` 到主菜单、进入 `runServer` 世界；方块放置/物品渲染/自定义资源加载正常。
- [x] 映射层缺陷 A（Slab 等 ResourceKey 未设置）与 B（`MinecraftClient.getRunDirectoryMapped` NPE）
      复验通过。

## 下一步（按优先级）

### P0 — 透明方块视觉（issue 005）

1. 定位 `force_translucent` 对象让 MTR 模型不可见的机理（对照 vanilla cube_all 与 MTR 的父模型/纹理引用结构、
   `tintindex`、MainRenderer/occlusion-culling 路径）。
2. 定最终透明方案并回归下列方块：`mtr:glass_fence_*`（10 种）、`mtr:station_color_stained_glass`、
   `mtr:station_color_stained_glass_slab`；对照 vanilla glass 观感（透明、可透出背景、无面缺失）。

### P1 — 功能缺陷

3. issue 001：映射层 `NativeImage.setPixelColor` "Image is not allocated"（Dashboard 世界地图空白）。
4. issue 009：正式 jar 打包（mapping 类 shade 进 jar + occlusionculling 运行时依赖）。

### P2 — 资源/构建

5. issue 003：27 个模型补 `particle` 纹理引用（APG/PSD/站台箭头/垃圾桶/吊灯）。
6. issue 002：方块物品名改用 `block.mtr.*`（映射层 BlockItem descriptionId）。
7. issue 008：fabric 子工程升级 26.1.2 + `pack.mcmeta`。

### P3 — 打磨

8. issue 004：物品 `overrides` → 26.1.2 `select`/`condition`（工具选中态）。
9. issue 006：补 minecart ogg。
10. issue 007：`logoFile` → `bannerFile`/`iconFile` + banner 图。

## 验收清单（每轮迭代）

- [ ] `gradle262\gradlew.bat -p gradle262 compileJava` 0 错误。
- [ ] `runClient` 日志：无 pack 格式警告、无 `Unable to load model`/`Missing model`、无
      `Missing texture references`、无注册异常。
- [ ] 进世界（`-PquickPlayMultiplayer=127.0.0.1:25565` + `runServer`）：方块放置/破坏、掉落物、
      物品栏图标、创造模式标签页、合成配方可用。
- [ ] UI：Dashboard（世界地图、线路/站点列表、资源包创建器）、PIDS、电梯面板、票据系统不崩溃/不空白。
- [ ] 视觉：玻璃/PSD/APG/站台/标志渲染正确；列车可生成并渲染（MTR 自定义资源 423 vehicles）。
- [ ] 资源/数据包：`/reload` 与全新世界加载均无错误。
- [ ] 映射 jar 更新后：`gradle262` 会自动重解压（`inputs.files`），重跑 compileJava + runClient 回归。

## 复现/验证工具（均已入库）

- `gradle262/tools/migrate-resources-26.1.2.ps1`：资源迁移（幂等，含校验日志）。
- `gradle262/tools/send-rcon.ps1`：向 dev server 发 RCON 命令（`gradle262/run-server`，端口 25575，密码 mtrtest）。
- `gradle262/tools/send-key.ps1` / `capture-screenshot.ps1`：向 Minecraft 窗口注入按键/F2 截图，用于无人工验收。
- `gradle262/README.md`：dev 运行集成与当前状态说明。
