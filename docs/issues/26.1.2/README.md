# MTR 26.1.2 移植遗留问题 / 下一步计划

本目录记录 `port-26.1.2` 支线上 MTR 4.0.6 → Minecraft 26.1.2（NeoForge 26.1.2.130 / Java 25）移植后
仍然存在的问题与后续计划。每条 issue 都带复现方式与证据，方便分配到「映射层 / 资源 / 运行层 / 渲染」。

当前基线（2026-12-06 验证）：

- `.\gradle262\gradlew.bat -p gradle262 compileJava`：0 错误。
- `runClient`：可到主菜单；`-PquickPlayMultiplayer=127.0.0.1:25565` 可进入 `runServer` 世界；mod 资源包
  `mod/mtr` 加载无 pack 格式错误；MTR 自定义资源（423 vehicles / 142 signs / 3 rails / 1 object / 1 lift）
  与 288 个物品模型正常。
- 证据截图：`gradle262/run/screenshots/`（在本地 run 目录，不入 git）。

## Issues

| # | 标题 | 归属 | 优先级 |
|---|------|------|--------|
| 001 | [映射层 NativeImage.setPixelColor: "Image is not allocated"](001-mapping-nativeimage-not-allocated.md) | mapping | P1（Dashboard 地图空白） |
| 002 | [方块物品显示名使用未翻译的 item.mtr.*](002-blockitem-translation-key.md) | mapping | P2 |
| 003 | [27 个 block model 引用未定义的 #particle](003-missing-particle-texture-references.md) | resources | P2（对应面可能缺失） |
| 004 | [models/item 的 overrides 在 26.1.2 失效（selected 高亮）](004-item-model-overrides.md) | resources | P3 |
| 005 | [force_translucent 对象让 MTR 玻璃模型不可见（需定位机理并定最终透明方案）](005-force-translucent-invisible-investigation.md) | mapping/render | P0（透明方块视觉） |
| 006 | [缺失 minecart 循环音效文件](006-missing-sounds.md) | resources | P3 |
| 007 | [mods.toml logoFile/banner 资源废弃警告](007-mods-toml-banner-logo.md) | resources | P3 |
| 008 | [fabric 子工程仍是 1.21.1，未加 26.1.2 pack.mcmeta](008-fabric-26.1.2-pack-and-build.md) | build | P2 |
| 009 | [正式 jar 打包：mapping 类必须 shade 进 mod jar](009-production-jar-packaging.md) | build | P1（发布前置） |
| 010 | [下一步计划 / 验收清单](010-next-steps.md) | - | - |

> 说明：本环境没有 `gh` CLI/远端凭据，issue 以仓库内 Markdown 形式提交，可直接复制标题/正文到 GitHub issue。
