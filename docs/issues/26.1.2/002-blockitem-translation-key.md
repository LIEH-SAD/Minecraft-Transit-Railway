# 002 方块物品显示名使用未翻译的 item.mtr.*

- **归属**：映射层（`org.mtr.mapping.mapper.BlockItemExtension` 或 `Registry.createItemSettings`）
- **优先级**：P2
- **状态**：待修

## 现象

`/give @s mtr:glass_fence_plain` 等**方块物品**的显示名是原始翻译键：

```
Gave 1 [item.mtr.glass_fence_plain] to Dev
Gave 1 [item.mtr.station_color_stained_glass] to Dev
```

而普通物品（`mtr:brush` → "Brush"）正常，方块本身（F3 准星/`block.mtr.glass_fence_plain`）也正常。
MTR 的语言文件只有 `block.mtr.glass_fence_plain` 等 block key，没有对应的 `item.mtr.*`（1.21.1 版本行为）。

## 复现

1. dev 客户端进世界
2. RCON 或聊天框 `/give Dev mtr:glass_fence_plain`
3. 观察 give 返回的悬浮名称 / 物品栏 tooltip 显示 `item.mtr.glass_fence_plain`

## 建议修复

- 26.1.2 里 `BlockItem` 的 `getDescriptionId()` 应委托给对应 block（vanilla 行为是 `block.<ns>.<id>`）。
  检查映射层 `BlockItemExtension` 是否在 26.1.2 里继承了正确的原版基类/重写了 description id。
- 若映射层选择保留 `item.*` 键，则需要在资源侧为所有 block item 生成 `item.mtr.<id>` 语言键（不推荐，重复 175 条）。
