# gradle262 — MTR NeoForge 26.1.2 编译工程

这是一个**独立的嵌套 Gradle 工程**，用于在 `D:\MTR-26.1.2` 下把 `neoforge/src/main/java`
编译到 Minecraft 26.1.2 / NeoForge 26.1.2.130 / NeoForge ModDev 2.0.149 / Java 25。

为什么不直接用仓库根目录的 `gradlew.bat`：根工程是 1.21.1（gradle 8.14 + Java 21），
而 moddev 在 26.1.2 上需要 Java 25 toolchain，gradle 8.14 无法在 JDK 25 上运行，
因此本目录带自己的 gradle 9.9.3 wrapper，不修改、也不影响根工程的 1.21.1 构建。

## 命令

在 `D:\MTR-26.1.2` 下运行：

```bat
.\gradle262\gradlew.bat -p gradle262 compileJava
```

或进入本目录：

```bat
cd D:\MTR-26.1.2\gradle262
.\gradlew.bat compileJava
```

可选参数：

- `-PnoAT`：不应用 26.1.2 的 access transformer（默认应用
  `D:\Minecraft-Mappings\neoforge\26.1.2-mapping\src\main\resources\accesstransformer.cfg`）。
- `-PmappingReleaseDir=...`：改用其它目录下的映射 jar（默认 `D:/Minecraft-Mappings/build/release`）。
- `-PexcludeInit`：排除 `org/mtr/init/**`（默认全量编译 neoforge 源码，含 init）。

## 依赖

- 映射 jar：`D:\Minecraft-Mappings\build\release\Minecraft-Mappings-neoforge-26.1.2-0.0.1.jar`
  + `Minecraft-Mappings-common-0.0.1.jar`（映射代理 rebuild 后同名覆盖，本工程直接引用，无需拷贝）。
- `..\libs\Shadow-Libraries-net-0.0.1.jar`、`Shadow-Libraries-util-0.0.1.jar`、`Transport-Simulation-Core-0.0.1.jar`。
- `com.google.code.findbugs:jsr305`、sponge-mixin、occlusionculling（compileOnly，均来自本地
  `~/.gradle/caches/modules-2`）。
- Java 25：`org.gradle.java.home=C:/Users/Sadli/.jdks/openjdk-25.0.2`（见 `gradle.properties`）。
- 首次运行会执行 moddev 的 `createMinecraftArtifacts`（本机已有 NFRT/neoform 缓存时约 2 分钟，
  之后增量编译约 20-40 秒）。

## 当前状态（2026-12-06，已验证通过）

- `compileJava` **BUILD SUCCESSFUL，0 错误**（含 `org/mtr/init`），使用映射 jar
  `Minecraft-Mappings-neoforge-26.1.2-0.0.1.jar`（709907 字节，2026-12-06 15:49:47）；
  `jar` task 也能打出 `gradle262/build/libs/MTR-262.jar`。
- MTR 源码里为 26.1.2 只改了两处（其余源码保持 4.0.6 原样，映射层负责旧 API 兼容）：
  1. `org/mtr/mod/client/IDrawing.java`：`Narrator.say(String, boolean)` → `say(String, boolean, float)`（text2speech 1.18.11）。
  2. `org/mtr/init/MTR.java`：`FMLEnvironment.dist` → `FMLEnvironment.getDist()`。
- 运行（而非编译）还需要：
  - `neoforge.mods.toml`：`loaderVersion` 改 `[11,)`（FML 11.0.15）、neoforge versionRange 改 `[26.1.2,)`、minecraft 改 `[26.1.2]`。
  - `mtr.mixins.json`：`compatibilityLevel` 改 `JAVA_25`（混入改为 Java 25 字节码；NeoForge 26.1.2 的 sponge-mixin 0.17.4 支持 JAVA_25）。
  - `pack.mcmeta`：26.1.2 资源包格式 84 / 数据包格式 101（新格式需 `min_format`/`max_format`）。
  - 数据包目录改名：`recipes`→`recipe`、`tags/blocks`→`tags/block`、`tags/items`→`tags/item`（`loot_tables`→`loot_table`，若存在）。
  - 把 26.1.2 映射仓库的 `accesstransformer.cfg` 落到 `neoforge/src/main/resources/META-INF/`（当前还是 1.21.1 生成内容；
    编译/开发运行由本工程直接引用映射仓库的 AT，正式 jar 需要打进资源）。
  - 生成类资源（`assets/mtr/font/mtr.json`、`mtr_custom_resources.json`、车辆模板、语言文件、loot table 等）目前
    neoforge 子工程没有生成任务，正式打包前需要补（fabric 子工程由 `setupFiles` + `BuildTools` 生成）。


## Dev run 集成（2026-12-06 验证）

`runClient` 能进入主菜单、`-PquickPlayMultiplayer=host:port` 能自动进入世界；`runServer` 使用独立的
`gradle262/run-server` 游戏目录（`server.properties` 已开启 RCON，端口 25575 / 密码 mtrtest，用于自动化验证）。

为此在 build.gradle 里做了两处 dev 运行层修正：

1. **映射库必须放进 game content class loader**：映射层类继承了 Minecraft 类
   （`org.mtr.mapping.holder.BlockAbstractMapping extends net.minecraft.world.level.block.Block`），
   而 FML 11 会把普通 classpath 库放在父加载器、MC 类放在 game content 加载器，导致同一个
   `net.minecraft.world.level.block.Block` 出现两份、`Blocks` 静态初始化时
   `VerifyError: Bad type on operand stack`。现在映射 jar 是 `compileOnly`，其 `org/mtr/**` 类由
   `extractMappingClasses` 任务解压到 `build/mapping-classes`，作为额外的 `mappingLayer` source set
   注册到 `neoForge { mods { mtr { sourceSet mappingLayerSourceSet } } }`，即和 mod 一起进入 game content。
   正式打包时应把这些类 shade 进 mod jar（等价效果）。
2. `com.logisticscraft:occlusionculling` 从 `compileOnly` 改为 `implementation`：`MainRenderer.<clinit>`
   在客户端运行时需要它（之前资源重载会因 `NoClassDefFoundError: DataLoader` 失败并卸载 resource pack）。

辅助脚本（都在 `gradle262/tools/`）：
- `migrate-resources-26.1.2.ps1`：资源迁移 + 拷贝 4.0.6 工作区的生成资源（幂等）。
- `send-rcon.ps1` / `send-key.ps1` / `capture-screenshot.ps1`：无人工介入的进世界验证（RCON 命令、
  发送按键、F2 截图）。

## 资源/运行状态（2026-12-06）

- `compileJava` 0 错误（含 org/mtr/init）；`runClient` 到主菜单、进世界正常，mod 资源包
  `mod/mtr` 加载时没有任何 pack format / pack.mcmeta 警告；MTR 自定义资源加载
  （423 vehicles / 142 signs / 3 rails / 1 object / 1 lift）。
- 资源迁移：pack.mcmeta 新 schema（min_format [84,0] / max_format [101,1]）、mtr.mixins.json JAVA_25、
  mods.toml loaderVersion `[11,)` / neoforge `[26.1.2,)` / minecraft `[26.1.2]`、26.1.2 AT、
  data 目录单数化（recipe / loot_table / tags/block / tags/item）、308 个 recipe 转 26.1.2 schema
  （`result.item→result.id`、`{"item":..}/{"tag":..}` → `"ns:id"/"#tag"`）、288 个
  `assets/<ns>/items/<id>.json`、生成资源（font/mtr.json、mtr_custom_resources.json、42 lang、191 loot_table）。
- 已知问题：
  - **不使用 `force_translucent` 纹理对象**：实测给 MTR 玻璃模型（station_color_stained_glass、glass_fence_*）
    加 `{"sprite":..,"force_translucent":true}` 会让这些面在 26.1.2.130 下不可见；用普通 sprite 字符串时
    26.1.2 会按纹理 alpha 自动判定透明并正常渲染（vanilla glass/white_stained_glass 对照正常）。
    迁移脚本第 5 步因此改为“保持模型原样”。
  - `org.mtr.mod.screen.WorldMap.updateMap`（WorldMap.java:117 → 映射 `NativeImage.setPixelColor`）在
    DashboardScreen 渲染时抛 `IllegalStateException: Image is not allocated`（被 mapping 的
    `GraphicsHolder.createInstanceSafe` 捕获，不崩溃但地图空白）→ 映射层 `org.mtr.mapping.holder.NativeImage` 待修。
  - 27 个 block model 有 `Missing texture references: particle` 警告（apg_glass_end_top/bottom、
    psd_top_*_end、platform_arrow_*、rubbish_level_*、ceiling_light 等，模型引用了未定义的 `#particle`）。
  - 方块物品的显示名是未翻译的 `item.mtr.*` 键（如 `item.mtr.glass_fence_plain`），1.21.1 用 `block.mtr.*`。
  - `minecraft:chain` 在 26.1.2 已改名为 `minecraft:iron_chain`（driver_key_dispenser recipe 已修）。
  - 无 item 的技术方块（train_cargo_loader/unloader）loot table 在 26.1.2 会因 item 注册键不存在报错，已删除。
