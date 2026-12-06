# 003 27 个 block model 引用未定义的 #particle

- **归属**：资源（`neoforge/src/main/resources/assets/mtr/models/block/`）
- **优先级**：P2（对应面可能不渲染，视觉缺失）
- **状态**：待修

## 现象

26.1.2 资源加载时对 27 个模型输出：

```
[ModelManager]: Missing texture references in model mtr:block/<name>:
    particle
```

涉及的模型（日志完整列表）：

- `apg_glass_end_top`、`apg_glass_end_bottom`
- `psd_top_left_end`、`psd_top_right_end`
- `platform_arrow_1` ~ `platform_arrow_4`
- `platform_arrow_slab_1` ~ `platform_arrow_slab_4`
- `rubbish_level_1` ~ `rubbish_level_15`
- `ceiling_light`

这些模型的 elements 里有 `"texture": "#particle"`（1.21.1 的旧写法，靠模型自己或父模型定义
`particle` 槽位），但 26.1.2 会检查所有被引用的纹理槽；找不到 `particle` 时对应面可能被丢弃，
表现为方块部分几何缺失。

## 复现

1. `gradle262\gradlew.bat -p gradle262 runClient`
2. 看 `gradle262/run/logs/latest.log` 里 `Missing texture references` 警告

## 证据

`gradle262/run/logs/latest.log`（资源加载阶段；1.21.1 下这些模型不报警，因为旧模型系统忽略未定义槽位）。

## 建议修复

- 给每个模型（或其 base 父模型）的 `textures` 补一个合理的 `"particle": "<对应贴图>"`；
  或把 face 的 `"texture": "#particle"` 改成实际存在的槽位。
- 修改后重载资源（F3+T）确认警告消失，并在游戏内目视检查这些方块（APG 玻璃端部、PSD 顶部、站台箭头、
  垃圾桶、吊灯）的几何完整。
