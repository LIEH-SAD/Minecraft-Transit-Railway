# 001 映射层 NativeImage.setPixelColor: "Image is not allocated"

- **归属**：映射层（`D:\Minecraft-Mappings`，`org.mtr.mapping.holder.NativeImage`）
- **优先级**：P1（功能缺失，不崩溃）
- **状态**：待修（26.1.2 移植遗留）

## 现象

打开 MTR 的 DashboardScreen（Railway Dashboard 等）时，客户端日志反复出现：

```
java.lang.IllegalStateException: Image is not allocated.
    at com.mojang.blaze3d.platform.NativeImage.checkAllocated(NativeImage.java:184)
    at com.mojang.blaze3d.platform.NativeImage.setPixelABGR(NativeImage.java:241)
    at com.mojang.blaze3d.platform.NativeImage.setPixel(NativeImage.java:248)
    at TRANSFORMER/mtr@4.0.6/org.mtr.mapping.holder.NativeImage.setPixelColor(NativeImage.java:1)
    at TRANSFORMER/mtr@4.0.6/org.mtr.mod.screen.WorldMap.updateMap(WorldMap.java:117)
    ...
    at org.mtr.mapping.mapper.GraphicsHolder.createInstanceSafe(GraphicsHolder.java:50)
```

异常被 mapping 的 `GraphicsHolder.createInstanceSafe` 捕获，所以不会崩溃，但 Dashboard 的世界地图
（WorldMap）是空白的。

## 复现

1. `gradle262\gradlew.bat -p gradle262 runClient`
2. 进入世界后 `/give @s mtr:dashboard`，手持右键打开 Dashboard
3. `gradle262/run/logs/latest.log` 出现上述 ERROR

## 证据

客户端日志（`gradle262/run/logs/latest.log`，16:22:37 起多条）；截图 2026-12-06_16.29.08.png 打开的是 MTR 配置界面，
Dashboard 地图用户反馈空白。

## 建议修复

- 26.1.2 的 `NativeImage` 需要先分配（如 `new NativeImage(w, h, true)` 或对应构造/`allocate`）才能 setPixel；
  映射层的 `NativeImage` 包装可能复用了 1.21.1 的构造路径或未触发分配。
- 核对 `org.mtr.mapping.holder.NativeImage` 的构造器映射与 `setPixelColor` 的字节码，对照 26.1.2
  `NativeImage` 的 `allocate`/`checkAllocated` 语义。
- 修复后回归：Dashboard 世界地图、Resource Pack Creator 的贴图预览（都走 NativeImage 写入）。
