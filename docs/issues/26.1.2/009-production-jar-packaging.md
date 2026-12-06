# 009 正式 jar 打包：mapping 类必须 shade 进 mod jar

- **归属**：构建（gradle262 / 正式打包流程）
- **优先级**：P1（发布前置）
- **状态**：待办（dev run 已有等价方案）

## 背景

映射库（`Minecraft-Mappings-neoforge-26.1.2-0.0.1.jar` / `-common-`）里的类**继承 Minecraft 类**
（例如 `org.mtr.mapping.holder.BlockAbstractMapping extends net.minecraft.world.level.block.Block`）。

FML 11（NeoForge 26.1.2）的 dev 运行把普通 classpath 库放在父加载器、把 Minecraft + mod 放在
game content 加载器，于是同一个 `net.minecraft.world.level.block.Block` 出现两份，`Blocks` 静态初始化时
直接：

```
java.lang.VerifyError: Bad type on operand stack
  Type 'org/mtr/mod/block/BlockNode' is not assignable to 'net.minecraft.world.level.block.Block'
```

## dev 侧当前方案（gradle262/build.gradle，已验证）

1. 映射 jar 改成 `compileOnly`（不进入父加载器）；
2. `extractMappingClasses` 任务把 jar 里的 `org/mtr/**` 解压到 `build/mapping-classes`；
3. 新增 `mappingLayer` source set（`resources.srcDir` 指向该目录）并注册为 mtr 的 mod source set：
   `neoForge { mods { mtr { sourceSet sourceSets.main; sourceSet mappingLayerSourceSet } } }`。
   这样映射类与 MC、MTR 类一起进入 game content 加载器，`BlockNode` 与 `Block` 用同一份类，VerifyError 消失。
4. 另外 `com.logisticscraft:occlusionculling` 从 `compileOnly` 改为 `implementation`
   （`MainRenderer.<clinit>` 运行时需要）。

## 正式 jar 待办

- 正式构建必须把 mapping 类（以及 mapping 依赖的类）**shade 进 mod jar**，与 dev 的 `mappingLayer` 等价；
  同时把 `occlusionculling` 作为运行时依赖打进 jar（或声明为必需依赖）。
- 参考上游 MTR 的 shadow/JarJar 打包方式；确认 `neoforge.mods.toml`、`mtr.mixins.json`、
  `META-INF/accesstransformer.cfg`（本次已换成 26.1.2 映射版）与 mapping 类一起进 jar。
- 验收：产物 jar 放到干净 26.1.2 NeoForge 客户端里能注册全部 194 blocks / 288 items、进入世界；
  dev 环境的 `mappingLayer` hack 在正式构建中不需要。
